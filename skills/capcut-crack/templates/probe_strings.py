"""CapCut export probe: launch, open draft, drive the Export dialog, log by string.

Why this exists
---------------
CapCut's log strings live in an obfuscated pool with **no RIP-relative xref**, so
you cannot find the code that prints a message by scanning the DLL. Instead hook
the logger (`VECreator!0x7ec4e28` holds a function pointer) and read the real
return address off the stack: `rsp.readPointer()`. Args are `r9`, `[rsp+0x28]`,
`[rsp+0x30]`, ... where the first two are format-file pointer and line number.

Env vars
--------
  PROBE_APP      CapCut app dir           (default D:\\manixmuse\\capcut_free\\Apps\\9.7.1.4203)
  PROBE_WATCH    dir scanned for new .mp4/.srt   (default D:\\YOUTUBE)
  PROBE_OUT      dir for screenshots             (default %TEMP%\\opencode)
  PROBE_MODE     on|off   captions checkbox target
  PROBE_VIDEO    on|off   video checkbox target   (default on)
  PROBE_WAIT     seconds to wait for the output file after clicking Export
  PROBE_PATCHES  "hex@rva,hex@rva"  live byte patches (leave empty on a static build)
  PROBE_KEYS     comma separated lowercase substrings to capture
  PROBE_NARGS    pointer args to decode (default 8)
  PROBE_STRLEN   max string length printed (default 160)
  PROBE_HOOKS    "rva:nbytes,..." dump rcx/rdx/rsi + strings at rdx
  PROBE_FORCE    "rva:reg:off>off>off:size:value" write through a pointer chain

Hard-won detail: the wheel is not symmetric. Scrolling down then up does NOT
return to the same offset, so always scroll to an end, read the checkbox pixels,
then click. Unticking both Video and Captions leaves no output target and the
Export button silently disables itself (no log, no file).
"""
import ctypes
import glob
import json
import os
import subprocess
import sys
import time
from ctypes import wintypes

import frida
from PIL import ImageGrab

u = ctypes.windll.user32
u.SetProcessDPIAware()
CB = ctypes.WINFUNCTYPE(wintypes.BOOL, wintypes.HWND, wintypes.LPARAM)

APP = os.environ.get("PROBE_APP", r"D:\manixmuse\capcut_free\Apps\9.7.1.4203")
EXE = os.path.join(APP, "CapCut.exe")
OUT = os.environ.get("PROBE_OUT", os.path.join(
    os.environ.get("TEMP", "."), "opencode"))
WATCH = os.environ.get("PROBE_WATCH", r"D:\YOUTUBE")

MODE = os.environ.get("PROBE_MODE", "on")
VIDEO = os.environ.get("PROBE_VIDEO", "on")
WAIT = int(os.environ.get("PROBE_WAIT", "30"))
SPEC = os.environ.get("PROBE_PATCHES", "")
KEYS = [k.strip().lower() for k in os.environ.get("PROBE_KEYS", "subtitle").split(",") if k.strip()]
NARGS = int(os.environ.get("PROBE_NARGS", "8"))
STRLEN = int(os.environ.get("PROBE_STRLEN", "160"))
HOOKS = os.environ.get("PROBE_HOOKS", "")
FORCE = os.environ.get("PROBE_FORCE", "")

LOGGER_PTR = 0x7EC4E28          # VECreator.dll: qword holding the log fn
EXPORT_BTN = (598, 635)         # dialog-relative, bottom-right
CHECK_VIDEO = (367, 194)
CHECK_CAPTIONS = (361, 446)
CAPTION_PIXELS = (352, 372, 435, 458)   # x0, x1, y0, y1
VIDEO_PIXELS = (357, 377, 185, 205)

pairs = []
if SPEC:
    for item in SPEC.split(","):
        hx, rva = item.split("@")
        pairs.append((hx, int(rva, 16)))

hooks = []
if HOOKS:
    for item in HOOKS.split(","):
        a, b = item.split(":")
        hooks.append((int(a, 16), int(b, 16)))

JS = r"""
var t0 = Date.now();
var vv = Process.getModuleByName('VECreator.dll');
var KEYS = __KEYS__;
var NARGS = __NARGS__;
send('BASE ' + vv.base);
__PATCHES__
function ts() { return ((Date.now() - t0) / 1000).toFixed(2); }
function sym(a) { try { var m = Process.findModuleByAddress(a); if (!m) return a.toString(); return m.name + '+' + a.sub(m.base).toString(16); } catch (e) { return '?'; } }

var fn = vv.base.add(__LOGGER__).readPointer();
Interceptor.attach(fn, {
  onEnter(args) {
    var s = null;
    try { s = args[2].readCString(200); } catch (e) { return; }
    if (!s || s.length < 5) return;
    var low = s.toLowerCase();
    var hit = false;
    for (var i = 0; i < KEYS.length; i++) if (low.indexOf(KEYS[i]) >= 0) { hit = true; break; }
    if (!hit) return;
    var ctx = this.context, rsp = ctx.rsp;
    var raw = [ctx.r9];
    for (var k = 0; k < NARGS; k++) {
      try { raw.push(rsp.add(0x28 + k * 8).readPointer()); } catch (e) { raw.push(ptr(0)); }
    }
    var vals = raw.map(function (x) { return x.toString(); });
    var sv = raw.map(function (x) {
      try { var t = x.readCString(__STRLEN__); return t ? t : ''; } catch (e) { return ''; }
    });
    send(JSON.stringify({
      t: ts(), f: s.split('\u0000')[0].slice(0, 180),
      ra: sym(rsp.readPointer()), v: vals, s: sv
    }));
  }
});
__HOOKS__
send('READY');
"""

rows = []


def on_message(msg, data):
    if msg["type"] == "send":
        p = msg["payload"]
        if isinstance(p, str) and p.startswith("{"):
            rows.append(json.loads(p))
        else:
            print(str(p), flush=True)
    elif msg["type"] == "error":
        print("JSERR", msg.get("description"), flush=True)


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


def teal(px):
    r, g, b = px[:3]
    return g > 120 and b > 100 and r < 120


def wheel(dx, dy, notches):
    u.SetCursorPos(dx + 520, dy + 300)
    time.sleep(0.2)
    for _ in range(abs(notches)):
        u.mouse_event(0x0800, 0, 0, 120 if notches > 0 else -120, 0)
        time.sleep(0.07)
    time.sleep(0.8)


def checked(im, box):
    x0, x1, y0, y1 = box
    px = im.load()
    return sum(1 for yy in range(y0, y1) for xx in range(x0, x1) if teal(px[xx, yy])) > 40


patch_js = "\n".join(
    "try{var a=vv.base.add(%d);Memory.protect(a,%d,'rwx');a.writeByteArray([%s]);"
    "send('PATCH %x');}catch(e){send('PATCHFAIL %x '+e.message);}"
    % (rva, len(hx) // 2 + 2, ",".join("0x" + hx[i:i + 2] for i in range(0, len(hx), 2)), rva, rva)
    for hx, rva in pairs
)

hook_js = "\n".join(
    "try{Interceptor.attach(vv.base.add(%d),{onEnter:function(a){"
    "var c=this.context;var s='HOOK %x'"
    "+' rcx='+c.rcx+' rdx='+c.rdx+' r8='+c.r8+' r9='+c.r9+' rsi='+c.rsi"
    "+' ra='+sym(c.rsp.readPointer());"
    "['rcx','rdx','rsi'].forEach(function(r){try{var p=c[r];if(p.isNull())return;"
    "s+='\\n  '+r+'@'+p+': '+hexdump(p,{length:%d,ansi:false,header:false}).replace(/\\n/g,' | ');"
    "}catch(e){}});"
    "try{var base=c.rdx;for(var o=0;o<%d;o+=8){try{var q=base.add(o).readPointer();"
    "if(q.compare(ptr(0x10000))<0)continue;var t=q.readCString(90);"
    "if(!t||t.length<3)continue;var ok=true;for(var k=0;k<t.length;k++){var ch=t.charCodeAt(k);"
    "if(ch<32||ch>126){ok=false;break;}}if(ok)s+='\\n  STR +'+o.toString(16)+' = '+t;}catch(e){}}}catch(e){}"
    "send(s);}});}catch(e){send('HOOKFAIL %x '+e.message);}"
    % (rva, rva, nbytes, nbytes, rva)
    for rva, nbytes in hooks
)

force_js = ""
if FORCE:
    rva_s, reg, chain_s, size_s, val_s = FORCE.split(":")
    chain = [int(x, 16) for x in chain_s.split(">")]
    steps = "".join("p=p.add(%d).readPointer();" % off for off in chain[:-1])
    steps += "p=p.add(%d);" % chain[-1]
    wr = ("p.writeU64(%s);" if size_s == "8" else "p.writeU32(%s);") % val_s
    force_js = (
        "try{Interceptor.attach(vv.base.add(%d),{onEnter:function(a){"
        "var p=this.context.%s;try{%s%s send('FORCE %d ok');}catch(e){send('FORCEFAIL '+e.message);}"
        "}});}catch(e){send('FORCEATTACHFAIL '+e.message);}"
        % (int(rva_s, 16), reg, steps, wr, int(rva_s, 16))
    )

js = (JS.replace("__LOGGER__", hex(LOGGER_PTR))
        .replace("__KEYS__", json.dumps(KEYS))
        .replace("__NARGS__", str(NARGS))
        .replace("__STRLEN__", str(STRLEN))
        .replace("__PATCHES__", patch_js)
        .replace("__HOOKS__", hook_js + force_js))

subprocess.run(["taskkill", "/F", "/IM", "CapCut.exe"], capture_output=True)
time.sleep(3)
proc = subprocess.Popen([EXE], cwd=APP)
pid = proc.pid
print("pid", pid, "video", VIDEO, "captions", MODE,
      "patches", [(h, hex(r)) for h, r in pairs], flush=True)

home = wait_win(lambda w: w[2] == "CapCut" and w[3][2] > 1000 and w[3][3] > 700, 90, pid)
h, p, t, r = home
force_fg(h)
time.sleep(0.8)
click(r[0] + 330, r[1] + 772, dbl=True)          # first draft card in the home grid

ed = wait_win(lambda w: w[2] == "CapCut" and w[3][2] > 1800 and w[3][3] > 950, 120, pid)
time.sleep(9)

dlg = None
for k in range(5):
    force_fg(ed[0])
    time.sleep(0.8)
    click(1745, 16)                              # title-bar Export
    dlg = wait_win(lambda w: w[2].lower().startswith("export"), 8, pid)
    if dlg:
        break
    time.sleep(3)
if not dlg:
    print("NO DIALOG")
    sys.exit(2)

dx, dy, dw, dh = dlg[3]
force_fg(dlg[0])
time.sleep(0.8)

# --- video checkbox: scroll to top, read pixels, click only if wrong ---
wheel(dx, dy, 30)
im = ImageGrab.grab(bbox=(dx, dy, dx + dw, dy + dh))
im.save(os.path.join(OUT, "pre_%s_%s_top.png" % (MODE, VIDEO)))
vid = checked(im, VIDEO_PIXELS)
want_vid = VIDEO != "off"
print("video checked=%s want=%s" % (vid, want_vid), flush=True)
if vid != want_vid:
    click(dx + CHECK_VIDEO[0], dy + CHECK_VIDEO[1])
    time.sleep(1.0)

# --- captions checkbox: scroll to bottom, read pixels ---
wheel(dx, dy, -30)
im = ImageGrab.grab(bbox=(dx, dy, dx + dw, dy + dh))
im.save(os.path.join(OUT, "pre_%s_%s_bottom.png" % (MODE, VIDEO)))
cap = checked(im, CAPTION_PIXELS)
want_cap = MODE == "on"
print("captions checked=%s want=%s" % (cap, want_cap), flush=True)
if cap != want_cap:
    click(dx + CHECK_CAPTIONS[0], dy + CHECK_CAPTIONS[1])
    time.sleep(1.2)

s = frida.attach(pid)
sc = s.create_script(js)
sc.on("message", on_message)
sc.load()
time.sleep(1.0)

before = newest()
force_fg(dlg[0])
time.sleep(0.3)
click(dx + EXPORT_BTN[0], dy + EXPORT_BTN[1])
mark = len(rows)
print("clicked Export mark", mark, flush=True)

t0 = time.time()
while time.time() - t0 < WAIT:
    time.sleep(3)
    cur = newest()
    if cur and before and cur[1] != before[1]:
        print("FILE %s (%d) at t=%ds" % (cur[1], cur[2], int(time.time() - t0)), flush=True)
        break
else:
    print("NO FILE", flush=True)

time.sleep(1.0)
for w in enum(pid):
    print("  WIN %s %r" % (w[3], w[2]), flush=True)

print("--- rows %d" % len(rows), flush=True)
for row in rows:
    print("  [%s] %s" % (row["t"], row["f"]), flush=True)
    print("      ra=%s v=%s" % (row["ra"], row["v"]), flush=True)
    for sv in row.get("s", []):
        if sv and any(32 <= ord(c) < 127 for c in sv[:6]):
            print("      s: %s" % sv[:STRLEN], flush=True)
