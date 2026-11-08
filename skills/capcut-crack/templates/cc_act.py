"""Drive one specific CapCut window: raise it, prove it is on top, then act.

Unlike cc_ui.py (which picks the biggest window), this targets an HWND you
already know - e.g. the export dialog - and re-raises it before every action
batch. Use it when a second top-level steals focus.

usage:
    python cc_act.py <hwnd> shot:before.png click:800,700 sleep:2
actions: click:x,y  dclick:x,y  rclick:x,y  wheel:delta,x,y  key:vk  sleep:sec  shot:file.png
"""
import ctypes
import ctypes.wintypes as wt
import os
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.stdout.reconfigure(encoding="utf-8", errors="replace")

import cc_ui

u = cc_ui.user32
k = ctypes.windll.kernel32
DX, DY, DW, DH = 40, 40, 1400, 830


def raise_win(h):
    if u.IsIconic(h):
        u.ShowWindow(h, 9)
        time.sleep(0.7)
    u.ShowWindow(h, 5)
    u.SetWindowPos(h, 0, DX, DY, DW, DH, 0x0040)
    time.sleep(0.25)
    fg = u.GetForegroundWindow()
    tid_self = k.GetCurrentThreadId()
    tid_fg = u.GetWindowThreadProcessId(fg, None)
    u.AttachThreadInput(tid_self, tid_fg, True)
    u.SetForegroundWindow(h)
    u.BringWindowToTop(h)
    u.SetActiveWindow(h)
    u.AttachThreadInput(tid_self, tid_fg, False)
    u.SetWindowPos(h, -1, DX, DY, DW, DH, 0x0040)   # HWND_TOPMOST
    u.SetForegroundWindow(h)
    time.sleep(0.5)


def check(h):
    r = wt.RECT()
    u.GetWindowRect(h, ctypes.byref(r))
    w = u.WindowFromPoint(wt.POINT(r.left + 60, r.top + 60))
    ok = u.GetAncestor(w, 2) == h or w == h
    print(f"[win] {r.left},{r.top} {r.right - r.left}x{r.bottom - r.top} onTop={ok}")
    return ok


if __name__ == "__main__":
    HWND = int(sys.argv[1])
    cc_ui.HWND = HWND
    raise_win(HWND)
    if not check(HWND):
        print("!! window is buried - aborting before synthetic input")
        sys.exit(1)
    for a in sys.argv[2:]:
        cmd, _, arg = a.partition(":")
        if cmd == "click":
            x, y = arg.split(",")
            cc_ui.click(int(x), int(y))
        elif cmd == "dclick":
            x, y = arg.split(",")
            cc_ui.dclick(int(x), int(y))
        elif cmd == "rclick":
            x, y = arg.split(",")
            cc_ui.rclick(int(x), int(y))
        elif cmd == "wheel":
            d, x, y = arg.split(",")
            cc_ui.wheel(d, int(x), int(y))
        elif cmd == "key":
            cc_ui.press(int(arg, 0))
        elif cmd == "sleep":
            time.sleep(float(arg))
        elif cmd == "shot":
            cc_ui.shot(arg)
