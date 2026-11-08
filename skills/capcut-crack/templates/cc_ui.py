"""Window driver for CapCut (Qt) — pick the real window, raise it, click, shoot.

Why this file exists: synthetic input only lands on the *visual* top-level.
CapCut creates several Qt top-levels (home, editor, hidden helpers); the home
window hides when the editor opens, and PrintWindow happily renders a buried
window - so "it took a screenshot" does NOT mean "it is on screen". Everything
here raises + verifies via WindowFromPoint first.

usage:
    python cc_ui.py <pid> shot:x.png click:100,200 sleep:1
"""
import ctypes
import ctypes.wintypes as wt
import os
import subprocess
import sys
import tempfile
import time

user32 = ctypes.windll.user32
kernel32 = ctypes.windll.kernel32
user32.SetProcessDPIAware()

# --- argtypes are NOT optional -------------------------------------------
# Without them ctypes truncates 64-bit HWNDs and HWND_TOPMOST (-1) is passed
# as 0xFFFFFFFF, so SetWindowPos silently fails and the window stays buried;
# clicks then land on whatever is actually on top.
user32.SetWindowPos.argtypes = [wt.HWND, wt.HWND, ctypes.c_int, ctypes.c_int,
                                ctypes.c_int, ctypes.c_int, wt.UINT]
user32.SetWindowPos.restype = wt.BOOL
user32.SetForegroundWindow.argtypes = [wt.HWND]
user32.SetForegroundWindow.restype = wt.BOOL
user32.BringWindowToTop.argtypes = [wt.HWND]
user32.BringWindowToTop.restype = wt.BOOL
user32.SetActiveWindow.argtypes = [wt.HWND]
user32.SetActiveWindow.restype = wt.HWND
user32.AttachThreadInput.argtypes = [wt.DWORD, wt.DWORD, wt.BOOL]
user32.AttachThreadInput.restype = wt.BOOL
user32.GetWindowThreadProcessId.argtypes = [wt.HWND, ctypes.POINTER(wt.DWORD)]
user32.GetWindowThreadProcessId.restype = wt.DWORD
user32.WindowFromPoint.argtypes = [wt.POINT]
user32.WindowFromPoint.restype = wt.HWND
user32.GetAncestor.argtypes = [wt.HWND, wt.UINT]
user32.GetAncestor.restype = wt.HWND
user32.GetWindowRect.argtypes = [wt.HWND, ctypes.POINTER(wt.RECT)]
user32.GetWindowRect.restype = wt.BOOL

WX, WY, WW, WH = 40, 40, 1400, 830   # window frame used for all coord math
HWND = None
PID = 0
SCRATCH = os.path.join(tempfile.gettempdir(), "opencode")
os.makedirs(SCRATCH, exist_ok=True)

WNDENUMPROC = ctypes.WINFUNCTYPE(wt.BOOL, wt.HWND, wt.LPARAM)

SHOT_PS = r'''param([string]$Out,[long]$H)
Add-Type -AssemblyName System.Drawing
Add-Type @"
using System; using System.Runtime.InteropServices;
public class SH {
 [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
 [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr hdc, uint f);
 [DllImport("user32.dll")] public static extern bool IsWindow(IntPtr h);
 [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L,T,R,B; }
}
"@
$h=[IntPtr]$H
if(-not [SH]::IsWindow($h)){ Write-Output "nowin"; exit 0 }
$r=New-Object SH+RECT; [SH]::GetWindowRect($h,[ref]$r)|Out-Null
$w=$r.R-$r.L; $t=$r.B-$r.T
if($w -le 0 -or $t -le 0){ Write-Output "badrect"; exit 0 }
$bmp=New-Object System.Drawing.Bitmap $w,$t
$g=[System.Drawing.Graphics]::FromImage($bmp); $hdc=$g.GetHdc()
[SH]::PrintWindow($h,$hdc,2)|Out-Null
$g.ReleaseHdc($hdc); $g.Dispose()
$bmp.Save($Out,[System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
Write-Output "ok $w x $t"'''

SHOT_PS_PATH = os.path.join(SCRATCH, "cc_shot.ps1")


def windows_for_pid(pid):
    out = []

    def cb(hwnd, lparam):
        p = wt.DWORD()
        user32.GetWindowThreadProcessId(hwnd, ctypes.byref(p))
        if p.value == pid:
            cls = ctypes.create_unicode_buffer(256)
            user32.GetClassNameW(hwnd, cls, 256)
            ln = user32.GetWindowTextLengthW(hwnd)
            txt = ctypes.create_unicode_buffer(ln + 2)
            user32.GetWindowTextW(hwnd, txt, ln + 2)
            r = wt.RECT()
            user32.GetWindowRect(hwnd, ctypes.byref(r))
            out.append(dict(hwnd=hwnd, cls=cls.value, title=txt.value,
                            vis=bool(user32.IsWindowVisible(hwnd)),
                            icon=bool(user32.IsIconic(hwnd)),
                            l=r.left, t=r.top,
                            w=r.right - r.left, h=r.bottom - r.top))
        return True

    user32.EnumWindows(WNDENUMPROC(cb), 0)
    return out


def _capture(hwnd, out):
    with open(SHOT_PS_PATH, "w", encoding="utf-8") as f:
        f.write(SHOT_PS)
    subprocess.run(["powershell", "-NoProfile", "-ExecutionPolicy", "Bypass",
                    "-File", SHOT_PS_PATH, "-Out", out, "-H", str(hwnd)],
                   capture_output=True, text=True)
    return os.path.getsize(out) if os.path.exists(out) else 0


def pick_main(pid):
    """The real window is the largest Qt top-level titled CapCut.

    Size is measured by PrintWindow output: real UI frames are ~780-860 KB,
    decoy/helper windows are 4-12 KB.
    """
    for w in windows_for_pid(pid):
        if w["icon"] and w["cls"].startswith("Qt") and w["title"] == "CapCut":
            user32.ShowWindow(w["hwnd"], 9)
            time.sleep(0.8)
    best, bestsz = None, -1
    for w in windows_for_pid(pid):
        if not (w["cls"].startswith("Qt") and w["title"] == "CapCut"):
            continue
        if w["w"] < 800 or w["h"] < 600:
            continue
        h = w["hwnd"]
        sz = _capture(h, os.path.join(SCRATCH, f"probe_{h}.png"))
        print(f"  probe {h}: {sz} bytes")
        if sz > bestsz:
            best, bestsz = h, sz
    return best


def force_focus(hwnd):
    fg = user32.GetForegroundWindow()
    t_self = kernel32.GetCurrentThreadId()
    t_fg = user32.GetWindowThreadProcessId(fg, None)
    user32.AttachThreadInput(t_self, t_fg, True)
    user32.SetForegroundWindow(hwnd)
    user32.BringWindowToTop(hwnd)
    user32.SetActiveWindow(hwnd)
    user32.AttachThreadInput(t_self, t_fg, False)


def on_top(hwnd):
    r = wt.RECT()
    user32.GetWindowRect(hwnd, ctypes.byref(r))
    probe = user32.GetAncestor(
        user32.WindowFromPoint(wt.POINT(r.left + 60, r.top + 60)), 2)
    return probe == hwnd or user32.WindowFromPoint(
        wt.POINT(r.left + 60, r.top + 60)) == hwnd


def ensure(pid):
    global HWND
    hwnd = pick_main(pid)
    if not hwnd:
        print("no window")
        return None
    HWND = hwnd
    if user32.IsIconic(hwnd):
        user32.ShowWindow(hwnd, 9)
        time.sleep(0.8)
    user32.ShowWindow(hwnd, 5)                       # SW_SHOW
    user32.SetWindowPos(hwnd, 0, WX, WY, WW, WH, 0x0040)   # SWP_SHOWWINDOW
    time.sleep(0.4)
    force_focus(hwnd)
    time.sleep(0.3)
    user32.SetWindowPos(hwnd, -1, WX, WY, WW, WH, 0x0040)  # HWND_TOPMOST
    user32.SetForegroundWindow(hwnd)
    time.sleep(0.3)
    r = wt.RECT()
    user32.GetWindowRect(hwnd, ctypes.byref(r))
    print(f"hwnd={hwnd} rect={r.left},{r.top} {r.right - r.left}x{r.bottom - r.top} "
          f"onTop={on_top(hwnd)}")
    return hwnd


def untop():
    if HWND:
        user32.SetWindowPos(HWND, -2, 0, 0, 0, 0, 0x0001 | 0x0002)


def shot(name="cc_ui.png"):
    out = name if os.path.isabs(name) else os.path.join(SCRATCH, name)
    sz = _capture(HWND, out)
    print(f"shot: {sz} bytes -> {out}")
    return out


def _screen(ix, iy):
    r = wt.RECT()
    user32.GetWindowRect(HWND, ctypes.byref(r))
    return r.left + ix, r.top + iy


def click(ix, iy):
    sx, sy = _screen(ix, iy)
    user32.SetCursorPos(sx, sy)
    time.sleep(0.2)
    user32.mouse_event(0x0002, 0, 0, 0, 0)
    time.sleep(0.07)
    user32.mouse_event(0x0004, 0, 0, 0, 0)
    print(f"click img({ix},{iy}) -> screen({sx},{sy})")


def dclick(ix, iy):
    sx, sy = _screen(ix, iy)
    user32.SetCursorPos(sx, sy)
    time.sleep(0.15)
    for _ in range(2):
        user32.mouse_event(0x0002, 0, 0, 0, 0)
        user32.mouse_event(0x0004, 0, 0, 0, 0)
        time.sleep(0.03)
    print(f"dclick img({ix},{iy}) -> screen({sx},{sy})")


def rclick(ix, iy):
    sx, sy = _screen(ix, iy)
    user32.SetCursorPos(sx, sy)
    time.sleep(0.2)
    user32.mouse_event(0x0008, 0, 0, 0, 0)
    time.sleep(0.07)
    user32.mouse_event(0x0010, 0, 0, 0, 0)
    print(f"rclick img({ix},{iy}) -> screen({sx},{sy})")


def wheel(delta, ix, iy):
    sx, sy = _screen(ix, iy)
    user32.SetCursorPos(sx, sy)
    time.sleep(0.2)
    user32.mouse_event(0x0800, 0, 0, int(delta), 0)
    time.sleep(0.3)


def press(vk):
    user32.SetForegroundWindow(HWND)
    time.sleep(0.15)
    user32.keybd_event(vk, 0, 0, 0)
    time.sleep(0.05)
    user32.keybd_event(vk, 0, 2, 0)
    print(f"key {vk:#x}")


if __name__ == "__main__":
    PID = int(sys.argv[1])
    ensure(PID)
    for a in sys.argv[2:]:
        cmd, _, arg = a.partition(":")
        if cmd == "sleep":
            time.sleep(float(arg))
        elif cmd == "click":
            x, y = arg.split(",")
            click(int(x), int(y))
        elif cmd == "dclick":
            x, y = arg.split(",")
            dclick(int(x), int(y))
        elif cmd == "rclick":
            x, y = arg.split(",")
            rclick(int(x), int(y))
        elif cmd == "wheel":
            d, x, y = arg.split(",")
            wheel(d, int(x), int(y))
        elif cmd == "key":
            press(int(arg, 0))
        elif cmd == "shot":
            shot(arg)
