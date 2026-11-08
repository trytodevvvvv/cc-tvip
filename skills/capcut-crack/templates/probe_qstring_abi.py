"""Ground-truth probe for the QString ABI used by QQuickText::setText.

Attaches to a running CapCut (pid on argv), hooks the export
`?setText@QQuickText@@QEAAXAEBVQString@@@Z` and dumps, for the first N calls
(plus every call whose text matches --filter):

    q[0] q[1] q[2]        the three qwords of the QString
    d[0..0x18]            raw QArrayData header of q[0]
    utf16(q[1])           text read through the pointer field
    d+offset              text read through QArrayData::offset

Use it before trusting a hand-built static QString: the layout in this Qt build
is `{ QArrayData *d; char16_t *ptr; qint64 size; }`, where `ptr` is NOT
necessarily `d + offset` for every producer (QStringLiteral vs heap copies).

Pass --filter to log all matches (case-insensitive substring).
"""
import argparse
import json
import sys
import time

import frida

JS = r"""
var ARG_FILTER = __FILTER__;
var MAX_LOG = __MAXLOG__;
var n = 0;

function sym(a) {
  try {
    var m = Process.findModuleByAddress(a);
    if (!m) return a.toString();
    return m.name + '+' + a.sub(m.base).toString(16);
  } catch (e) { return '?'; }
}

function dump(qsp) {
  var rec = { a: qsp.toString() };
  rec.q0 = qsp.add(0).readPointer().toString();
  rec.q1 = qsp.add(8).readPointer().toString();
  rec.q2 = qsp.add(16).readS64().toString();
  if (!qsp.add(0).readPointer().isNull()) {
    var d = qsp.add(0).readPointer();
    rec.d = d.toString();
    var raw = new Uint8Array(d.readByteArray(0x20));
    var hs = [];
    for (var i = 0; i < raw.length; i++) hs.push(('0' + raw[i].toString(16)).slice(-2));
    rec.hex = hs.join(' ');
    try { rec.d_ref = d.add(0).readS32(); } catch (e) { }
    try { rec.d_size = d.add(4).readS32(); } catch (e) { }
    try { rec.d_alloc = d.add(8).readU32(); } catch (e) { }
    try { rec.d_off = d.add(16).readS64(); } catch (e) { }
    try { rec.txt_d_off = d.add(rec.d_off).readUtf16String(rec.d_size); } catch (e) { }
  }
  try { rec.txt_ptr = qsp.add(8).readPointer().readUtf16String(); } catch (e) { }
  return rec;
}

var m = null;
try { m = Process.getModuleByName('Qt6Quick.dll'); } catch (e) { }
if (!m) { send('NO Qt6Quick yet, retrying'); }
var tries = 0;

function tryHook() {
  tries++;
  var mod = null;
  try { mod = Process.getModuleByName('Qt6Quick.dll'); } catch (e) { }
  if (!mod) {
    if (tries > 900) { send('GIVEUP'); return; }
    setTimeout(tryHook, 200);
    return;
  }
  var p = mod.findExportByName('?setText@QQuickText@@QEAAXAEBVQString@@@Z');
  if (!p) { send('MISS export'); return; }
  Interceptor.attach(p, {
    onEnter(args) {
      n++;
      var rec = null;
      try { rec = dump(args[1]); } catch (e) { send('DUMPERR ' + e.message); return; }
      var t = rec.txt_ptr || rec.txt_d_off || '';
      var wanted = n <= MAX_LOG;
      if (ARG_FILTER && String(t).toLowerCase().indexOf(ARG_FILTER.toLowerCase()) >= 0) wanted = true;
      if (!wanted) return;
      rec.n = n;
      var bt = [];
      try { bt = Thread.backtrace(this.context, Backtracer.ACCURATE).slice(0, 8).map(sym); } catch (e) { }
      rec.bt = bt;
      send(JSON.stringify(rec));
    }
  });
  send('HOOKED ' + p);
}

setTimeout(tryHook, 100);
send('READY');
"""


def hexbytes(raw):
    """Frida sends byte buffers as {0:..,1:..} objects or as a list."""
    if not raw:
        return None
    if isinstance(raw, dict):
        try:
            n = len(raw)
            return " ".join("%02x" % raw[str(i)] if str(i) in raw else "%02x" % raw[i]
                            for i in range(min(n, 0x20)))
        except Exception:
            return repr(raw)[:120]
    if isinstance(raw, list):
        return " ".join("%02x" % (b & 0xFF) for b in raw[:0x20])
    return repr(raw)[:120]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("pid", type=int)
    ap.add_argument("--filter", default="")
    ap.add_argument("--max", type=int, default=40)
    ap.add_argument("--out", default=r"C:\Users\baohu\AppData\Local\Temp\opencode\qstring_abi.log")
    a = ap.parse_args()

    js = JS.replace("__FILTER__", json.dumps(a.filter)).replace("__MAXLOG__", str(a.max))

    fh = open(a.out, "a", encoding="utf-8")

    def on_message(msg, data):
        if msg["type"] != "send":
            print("ERR", msg, flush=True)
            return
        p = msg["payload"]
        if isinstance(p, str) and p.startswith("{"):
            r = json.loads(p)
            txt = r.get("txt_ptr") or r.get("txt_d_off") or ""
            line = ("#%-5s %r\n  q=[%s | %s | %s]  d=%s ref=%s size=%s alloc=%s off=%s\n"
                    "  hex=%s\n  txt@d+off=%r"
                    % (r.get("n"), txt, r.get("q0"), r.get("q1"), r.get("q2"),
                       r.get("d"), r.get("d_ref"), r.get("d_size"), r.get("d_alloc"),
                       r.get("d_off"), r.get("hex"), r.get("txt_d_off")))
            print(line, flush=True)
            fh.write(line + "\n")
            if r.get("bt"):
                fh.write("  BT " + " <- ".join(r["bt"]) + "\n")
            fh.flush()
        else:
            print(p, flush=True)
            fh.write(str(p) + "\n")
            fh.flush()

    session = frida.attach(a.pid)
    script = session.create_script(js)
    script.on("message", on_message)
    script.load()
    print("attached %d" % a.pid, flush=True)
    time.sleep(1800)


if __name__ == "__main__":
    sys.exit(main())
