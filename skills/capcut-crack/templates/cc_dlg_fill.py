"""Fill the native Win32 file dialog CapCut opens ("Select a media resource").

The dialog is a real #32770, so do not click-pixel it: find the edit control by
ID and send BM_CLICK to the right button.

Control map (CapCut 9.7.1 on Win11):
    dialog class  #32770, title "Select a media resource"
    filename edit id 1148   (fallbacks 1152, 1088)
    "Open" button id 1, text "&Open"
    "Import folder" button id 0  <-- pick by ID, never by "first button with text"

usage:
    python cc_dlg_fill.py <dialog_hwnd> "D:\\clip.mp4"     # set path + Open
    python cc_dlg_fill.py <dialog_hwnd>                     # just list controls
"""
import ctypes
import ctypes.wintypes as wt
import os
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.stdout.reconfigure(encoding="utf-8", errors="replace")

u = ctypes.windll.user32
u.SetProcessDPIAware()
u.SendMessageW.argtypes = [wt.HWND, wt.UINT, wt.WPARAM, wt.LPARAM]
u.SendMessageW.restype = wt.LPARAM
u.SetWindowTextW.argtypes = [wt.HWND, wt.LPCWSTR]
u.SetWindowTextW.restype = wt.BOOL
u.GetDlgItem.argtypes = [wt.HWND, ctypes.c_int]
u.GetDlgItem.restype = wt.HWND
u.EnumChildWindows.argtypes = [wt.HWND, ctypes.c_void_p, wt.LPARAM]

ENUMPROC = ctypes.WINFUNCTYPE(wt.BOOL, wt.HWND, wt.LPARAM)
BM_CLICK = 0x00F5
IDOK = 1


def children(h):
    out = []

    def cb(ch, l):
        cls = ctypes.create_unicode_buffer(64)
        u.GetClassNameW(ch, cls, 64)
        n = u.GetWindowTextLengthW(ch)
        txt = ctypes.create_unicode_buffer(n + 2)
        u.GetWindowTextW(ch, txt, n + 2)
        r = wt.RECT()
        u.GetWindowRect(ch, ctypes.byref(r))
        out.append(dict(h=ch, cls=cls.value, id=u.GetDlgCtrlID(ch),
                        text=txt.value, w=r.right - r.left, hg=r.bottom - r.top))
        return True

    u.EnumChildWindows(h, ENUMPROC(cb), 0)
    return out


def find_dialog(pid):
    """Return the visible #32770 owned by pid, or None."""
    found = []

    def cb(hwnd, l):
        p = wt.DWORD()
        u.GetWindowThreadProcessId(hwnd, ctypes.byref(p))
        if p.value != pid or not u.IsWindowVisible(hwnd):
            return True
        cls = ctypes.create_unicode_buffer(64)
        u.GetClassNameW(hwnd, cls, 64)
        if cls.value == "#32770":
            found.append(hwnd)
        return True

    u.EnumWindows(ENUMPROC(cb), 0)
    return found[-1] if found else None


def fill(dlg, path):
    kids = children(dlg)
    for k in kids:
        if k["cls"] in ("Edit", "Button", "ComboBox", "ComboBoxEx32") and k["w"] > 40:
            print(f"  {k['h']} cls={k['cls']!r} id={k['id']} {k['w']}x{k['hg']} text={k['text']!r}")

    edit = u.GetDlgItem(dlg, 1148)
    if not edit:
        for cand in (1152, 1088):
            edit = u.GetDlgItem(dlg, cand)
            if edit:
                break
    if not edit:
        edits = [k for k in kids if k["cls"] == "Edit" and k["w"] > 100]
        if not edits:
            print("!! no filename edit found")
            return False
        edit = edits[0]["h"]

    u.SetWindowTextW(edit, path)
    time.sleep(0.4)
    u.SendMessageW(dlg, 0x0111, IDOK, 0)          # WM_COMMAND / IDOK
    print(f"set path on {edit}, sent IDOK to {dlg}")
    return True


if __name__ == "__main__":
    if len(sys.argv) > 2 and sys.argv[1].lower() == "--find":
        dlg = find_dialog(int(sys.argv[2]))
        print(dlg)
        sys.exit(0 if dlg else 1)
    dlg = int(sys.argv[1])
    if len(sys.argv) > 2:
        sys.exit(0 if fill(dlg, sys.argv[2]) else 1)
    for k in children(dlg):
        if k["w"] > 40:
            print(f"  {k['h']} cls={k['cls']!r} id={k['id']} {k['w']}x{k['hg']} text={k['text']!r}")
