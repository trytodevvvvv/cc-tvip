"""Two-pass CapCut export: Name.mp4 (video only) then Name.srt (captions only).

usage: two_pass.py <name> [--keep]
env:   PROBE_APP, PROBE_WATCH, PROBE_OUT

Pass A: Video ticked, Captions unticked  -> <name>.mp4
Pass B: Video unticked, Captions ticked  -> <name>.srt
Both passes use the same Name field value so the pair shares one base name.
"""
import ctypes
import glob
import os
import subprocess
import sys
import time
from ctypes import wintypes

from PIL import ImageGrab

u = ctypes.windll.user32
u.SetProcessDPIAware()
CB = ctypes.WINFUNCTYPE(wintypes.BOOL, wintypes.HWND, wintypes.LPARAM)

APP = os.environ.get("PROBE_APP", r"D:\manixmuse\capcut_free\Apps\9.7.1.4203")
EXE = os.path.join(APP, "CapCut.exe")
OUT = os.environ.get("PROBE_OUT", os.path.join(os.environ.get("TEMP", "."), "opencode"))
WATCH = os.environ.get("PROBE_WATCH", r"D:\YOUTUBE")
NAME = sys.argv[1] if len(sys.argv) > 1 else "capcheck"

VIDEO_PIXELS = (357, 377, 185, 205)
CAPTION_PIXELS = (352, 372, 435, 458)
CHECK_VIDEO = (367, 194)
CHECK_CAPTIONS = (361, 446)
NAME_FIELD = (580, 101)
EXPORT_BTN = (598, 635)


def title(h):
    n = u.GetWindowTextLengthW(h)
    b = ctypes.create_unicode_buffer(n + 2)
    u.GetWindowTextW(h, b, n + 2)
    return b.value


def rect(h):
    r = wintypes.RECT()
    u.GetWindowRect(h, ctypes.byref(r))
    return (r.left, r.top, r.right - r.left, r.bottom - r.top)


def enum(pid=None):
    out = []

    @CB
    def cb(h, l):
        if not u.IsWindowVisible(h):
            return True
        p = wintypes.DWORD()
        u.GetWindowThreadProcessId(h, ctypes.byref(p))
        if pid and p.value != pid:
            return True
        out.append((h, p.value, title(h), rect(h)))
        return True

    u.EnumWindows(cb, 0)
    return out


def wait_win(pred, timeout, pid=None):
    t0 = time.time()
    while time.time() - t0 < timeout:
        for row in enum(pid):
            if pred(row):
                return row
        time.sleep(0.25)
    return None


def force_fg(h):
    for _ in range(20):
        u.keybd_event(0x12, 0, 0, 0)
        u.keybd_event(0x12, 0, 2, 0)
        u.ShowWindow(h, 9)
        u.SetForegroundWindow(h)
        u.BringWindowToTop(h)
        time.sleep(0.15)
        if u.GetForegroundWindow() == h:
            return True
    return False


def click(x, y, dbl=False):
    u.SetCursorPos(x, y)
    time.sleep(0.25)
    u.mouse_event(0x0002, 0, 0, 0, 0)
    time.sleep(0.1)
    u.mouse_event(0x0004, 0, 0, 0, 0)
    if dbl:
        time.sleep(0.09)
        u.mouse_event(0x0002, 0, 0, 0, 0)
        time.sleep(0.08)
        u.mouse_event(0x0004, 0, 0, 0, 0)
    time.sleep(0.8)


def teal(px):
    r, g, b = px[:3]
    return g > 120 and b > 100 and r < 120


def is_checked(im, box):
    x0, x1, y0, y1 = box
    px = im.load()
    return sum(1 for yy in range(y0, y1) for xx in range(x0, x1) if teal(px[xx, yy])) > 40


def wheel(dx, dy, n):
    u.SetCursorPos(dx + 520, dy + 300)
    time.sleep(0.2)
    for _ in range(abs(n)):
        u.mouse_event(0x0800, 0, 0, 120 if n > 0 else -120, 0)
        time.sleep(0.07)
    time.sleep(0.8)


def newest():
    best = None
    for p in glob.glob(os.path.join(WATCH, "**", "*"), recursive=True):
        if not os.path.isfile(p) or not p.lower().endswith((".mp4", ".srt")):
            continue
        try:
            m = os.path.getmtime(p)
        except OSError:
            continue
        if best is None or m > best[0]:
            best = (m, p, os.path.getsize(p))
    return best


def set_name(dlg, text):
    dx, dy = dlg[3][0], dlg[3][1]
    wheel(dx, dy, 30)
    click(dx + NAME_FIELD[0], dy + NAME_FIELD[1])
    u.keybd_event(0x11, 0, 0, 0)       # ctrl
    u.keybd_event(0x41, 0, 0, 0)       # a
    u.keybd_event(0x41, 0, 2, 0)
    u.keybd_event(0x11, 0, 2, 0)
    time.sleep(0.25)
    for ch in text:
        vk = u.VkKeyScanW(ord(ch))
        if vk == -1:
            continue
        vk &= 0xFF
        u.keybd_event(vk, 0, 0, 0)
        u.keybd_event(vk, 0, 2, 0)
        time.sleep(0.04)
    time.sleep(0.5)
    print("  name ->", text, flush=True)


def ensure(dlg, want_video, want_captions):
    dx, dy = dlg[3][0], dlg[3][1]
    wheel(dx, dy, 30)
    im = ImageGrab.grab(bbox=(dx, dy, dx + dlg[3][2], dy + dlg[3][3]))
    v = is_checked(im, VIDEO_PIXELS)
    if v != want_video:
        click(dx + CHECK_VIDEO[0], dy + CHECK_VIDEO[1])
        print("  video ->", want_video, flush=True)
    wheel(dx, dy, -30)
    im = ImageGrab.grab(bbox=(dx, dy, dx + dlg[3][2], dy + dlg[3][3]))
    c = is_checked(im, CAPTION_PIXELS)
    if c != want_captions:
        click(dx + CHECK_CAPTIONS[0], dy + CHECK_CAPTIONS[1])
        print("  captions ->", want_captions, flush=True)
    im.save(os.path.join(OUT, "2p_%s_%d%d.png" % (NAME, want_video, want_captions)))


def open_dialog(ed, pid):
    for _ in range(5):
        force_fg(ed[0])
        time.sleep(0.7)
        click(1745, 16)                            # title-bar Export (absolute)
        dlg = wait_win(lambda w: w[2].lower().startswith("export"), 8, pid)
        if dlg:
            return dlg
        time.sleep(3)
    return None


def wait_file(before, limit=120):
    t0 = time.time()
    while time.time() - t0 < limit:
        time.sleep(2)
        cur = newest()
        if cur and before and cur[1] != before[1]:
            return cur, int(time.time() - t0)
    return None, int(time.time() - t0)


subprocess.run(["taskkill", "/F", "/IM", "CapCut.exe"], capture_output=True)
time.sleep(3)
proc = subprocess.Popen([EXE], cwd=APP)
pid = proc.pid
print("pid", pid, "name", NAME, flush=True)

home = wait_win(lambda w: w[2] == "CapCut" and w[3][2] > 1000 and w[3][3] > 700, 90, pid)
force_fg(home[0])
time.sleep(0.8)
click(home[3][0] + 330, home[3][1] + 772, dbl=True)

ed = wait_win(lambda w: w[2] == "CapCut" and w[3][2] > 1800 and w[3][3] > 950, 120, pid)
if not ed:
    print("NO EDITOR WINDOW")
    sys.exit(2)
time.sleep(10)

def close_share(dlg_before, pid):
    """After a successful export the dialog turns into a share page: close it."""
    time.sleep(2.5)
    cands = [w for w in enum(pid) if w[2].lower().startswith("export")]
    if not cands:
        return True
    h, p, t, (dx, dy, dw, dh) = cands[0]
    ImageGrab.grab(bbox=(dx, dy, dx + dw, dy + dh)).save(
        os.path.join(OUT, "share_%d.png" % dh))
    force_fg(h)
    time.sleep(0.4)
    click(dx + dw - 62, dy + dh - 26)          # "Close" bottom-right
    time.sleep(1.5)
    return not any(w[2].lower().startswith("export") for w in enum(pid))


for label, video, captions in (("A", True, False), ("B", False, True)):
    dlg = open_dialog(ed, pid)
    if not dlg:
        print("NO DIALOG on pass", label)
        sys.exit(3)
    print("pass", label, "dialog", dlg[3], flush=True)
    force_fg(dlg[0])
    time.sleep(0.5)
    ensure(dlg, video, captions)
    set_name(dlg, NAME)
    before = newest()
    click(dlg[3][0] + EXPORT_BTN[0], dlg[3][1] + EXPORT_BTN[1])
    cur, dt = wait_file(before)
    print("pass", label, "->", cur, "after", dt, "s", flush=True)
    if not cur:
        ImageGrab.grab().save(os.path.join(OUT, "2p_fail_%s.png" % label))
    print("  closed share:", close_share(dlg, pid), flush=True)
    time.sleep(2)

print("DONE")
