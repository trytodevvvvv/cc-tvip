"""crack_pe.py - generic license-check locator + patcher for native Windows PE.

What it does
------------
1. Finds strings that smell like licensing ("license", "trial", "serial",
   "activ", "expire", "register", ...) inside the file.
2. Finds RIP-relative LEA/MOV xrefs to those strings (x86-64 code only).
3. Maps every xref back to its enclosing function via the PE .pdata table
   (IMAGE_DIRECTORY_ENTRY_EXCEPTION), with a byte-backtrack fallback.
4. Lists who calls each candidate and what bool-branch shape it has.
5. Patches the chosen function prologue to `mov al,1 ; ret` (b0 01 c3) or nops
   a conditional jump, so the check can never report "not licensed".

Usage
-----
  python crack_pe.py target.exe --list
  python crack_pe.py target.exe --apply 0
  python crack_pe.py target.exe --patch-fn 0x1230
  python crack_pe.py target.exe --patch-fn 0x1230 --bytes b001c3
  python crack_pe.py target.exe --nop-jcc 0x1250
  python crack_pe.py target.exe --patch-hex 0x1250:9090
  python crack_pe.py target.exe --verify        # nothing pending?
  python crack_pe.py target.exe --restore

Notes
-----
* Only .text is scanned. Packed/VMProtect/Themida targets have no .pdata and a
  garbage .text: the scan will find nothing, which is a real result, not a bug.
* Patches are in place; a `<file>.bak` is written once before the first write.
* x86-64 only (x86 32-bit prologue/return patches differ: `b0 01 c3` works too,
  but .pdata mapping does not exist -> backtrack fallback is used).
"""
import json
import os
import shutil
import struct
import sys

import pefile

KEYWORDS = (
    "license", "licence", "trial", "serial", "activ", "expire",
    "register", "unregistered", "invalid key", "buy", "purchase",
    "subscription", "product key", "account key",
)

BOOL_STUB = "b001c3"          # mov al,1 ; ret
JCC_SHORT = 0x70              # jo..jg ; 0x0f 0x8x = near forms


def u8(b, o):
    return b[o]


def u32(b, o):
    return struct.unpack_from("<I", b, o)[0]


def s32(b, o):
    return struct.unpack_from("<i", b, o)[0]


class PE:
    def __init__(self, path):
        self.path = path
        self.pe = pefile.PE(path, fast_load=True)
        self.pe.parse_data_directories(
            directories=[pefile.DIRECTORY_ENTRY["IMAGE_DIRECTORY_ENTRY_EXCEPTION"]])
        self.data = bytearray(open(path, "rb").read())
        self.imagebase = self.pe.OPTIONAL_HEADER.ImageBase
        self.sections = []
        for s in self.pe.sections:
            self.sections.append({
                "name": s.Name.rstrip(b"\x00").decode("latin-1"),
                "va": s.VirtualAddress,
                "vsize": max(s.Misc_VirtualSize, s.SizeOfRawData),
                "raw": s.PointerToRawData,
                "rawsize": s.SizeOfRawData,
            })
        self.text = next((s for s in self.sections if s["name"] == ".text"), None)
        if self.text is None:
            self.text = max(self.sections, key=lambda s: s["vsize"])
        self.functions = self._load_pdata()
        self.fn_starts = [f[0] for f in self.functions]
        # pefile mmaps the image. Keeping the handle open makes os.replace fail
        # with WinError 5 and open('wb') fail with EINVAL (same symptom as a
        # running process). Everything above is cached, so close it here.
        try:
            self.pe.close()
        except Exception:
            pass
        del self.pe

    # ---------- address helpers ----------
    def rva2off(self, rva):
        for s in self.sections:
            if s["va"] <= rva < s["va"] + s["vsize"]:
                return s["raw"] + (rva - s["va"])
        return None

    def off2rva(self, off):
        for s in self.sections:
            if s["raw"] <= off < s["raw"] + s["rawsize"]:
                return s["va"] + (off - s["raw"])
        return None

    def read_cstr(self, rva, limit=200):
        off = self.rva2off(rva)
        if off is None:
            return None
        end = off
        while end < len(self.data) and end - off < limit and 32 <= self.data[end] < 127:
            end += 1
        if end - off < 4:
            return None
        return bytes(self.data[off:end]).decode("latin-1")

    # ---------- function table ----------
    def _load_pdata(self):
        out = []
        try:
            d = self.pe.OPTIONAL_HEADER.DATA_DIRECTORY[
                pefile.DIRECTORY_ENTRY["IMAGE_DIRECTORY_ENTRY_EXCEPTION"]]
            if d.VirtualAddress and d.Size:
                off = self.rva2off(d.VirtualAddress)
                if off is not None:
                    for i in range(0, d.Size, 12):
                        b, e, u = u32(self.data, off + i), u32(self.data, off + i + 4), \
                            u32(self.data, off + i + 8)
                        if b == 0 or e <= b:
                            continue
                        out.append((b, e, u))
        except Exception:
            pass
        out.sort()
        return out

    def func_start(self, rva):
        if self.fn_starts:
            lo, hi = 0, len(self.functions) - 1
            while lo <= hi:
                mid = (lo + hi) // 2
                b, e, _ = self.functions[mid]
                if rva < b:
                    hi = mid - 1
                elif rva >= e:
                    lo = mid + 1
                else:
                    return b
        # fallback: walk back over int3/jmp padding
        off = self.rva2off(rva)
        if off is None:
            return None
        start = max(self.text["raw"], off - 0x800)
        i = off
        while i > start:
            i -= 1
            if self.data[i] == 0xCC:
                while i < off and self.data[i] == 0xCC:
                    i += 1
                return self.off2rva(i)
        return self.off2rva(start)

    # ---------- scans ----------
    def license_strings(self):
        hits = []
        for sec in self.sections:
            if sec["name"] == ".text":
                continue
            off = sec["raw"]
            end = min(len(self.data), off + sec["rawsize"])
            i = off
            while i < end - 5:
                c = self.data[i]
                if 32 <= c < 127:
                    j = i
                    while j < end and 32 <= self.data[j] < 127:
                        j += 1
                    s = bytes(self.data[i:j]).decode("latin-1")
                    low = s.lower()
                    if len(s) >= 5 and any(k in low for k in KEYWORDS):
                        hits.append((self.off2rva(i), s))
                    i = j
                else:
                    i += 1
        return hits

    def riprel_xrefs(self):
        """Every `lea/mov reg,[rip+disp32]` -> (site_rva, target_rva)."""
        out = []
        d = self.data
        off = self.text["raw"]
        end = min(len(d), off + self.text["rawsize"]) - 8
        for i in range(off, end):
            b0 = d[i]
            if b0 not in (0x48, 0x49, 0x4C, 0x4D):
                continue
            if d[i + 1] not in (0x8D, 0x8B, 0x89, 0x8D):
                continue
            if (d[i + 2] & 0xC7) != 0x05:
                continue
            tgt = self.off2rva(i) + 7 + s32(d, i + 3)
            if tgt is not None:
                out.append((self.off2rva(i), tgt))
        return out

    def call_sites(self):
        out = []
        d = self.data
        off = self.text["raw"]
        end = min(len(d), off + self.text["rawsize"]) - 5
        for i in range(off, end):
            if d[i] != 0xE8:
                continue
            tgt = self.off2rva(i) + 5 + s32(d, i + 1)
            out.append((self.off2rva(i), tgt))
        return out

    def bool_shape(self, start, end):
        """Count cmp/test+jcc inside [start,end) - a licence check lives here."""
        d = self.data
        o = self.rva2off(start)
        e = self.rva2off(end)
        if o is None or e is None:
            return 0
        n = 0
        i = o
        while i < e - 8:
            if d[i] == 0x84 or d[i] == 0x85 or d[i] == 0x38 or d[i] == 0x39 or d[i] == 0x3D:
                for k in range(i + 1, min(i + 12, e)):
                    if 0x70 <= d[k] <= 0x7F or (d[k] == 0x0F and 0x80 <= d[k + 1] <= 0x8F):
                        n += 1
                        break
            i += 1
        return n


def candidates(pe):
    strings = pe.license_strings()
    if not strings:
        return [], strings
    by_rva = {rva: s for rva, s in strings}
    xrefs = pe.riprel_xrefs()
    calls = pe.call_sites()
    buckets = {}
    for site, tgt in xrefs:
        if tgt not in by_rva:
            continue
        fstart = pe.func_start(site)
        if fstart is None:
            continue
        cur = buckets.setdefault(fstart, {"strings": set(), "xrefs": []})
        cur["strings"].add(by_rva[tgt][:80])
        cur["xrefs"].append(site)

    out = []
    for fstart, info in buckets.items():
        end = None
        for b, e, _ in pe.functions:
            if b == fstart:
                end = e
                break
        size = (end - fstart) if end else 0x200
        callers = sorted({site for site, tgt in calls if tgt == fstart})
        score = 0
        joined = " ".join(info["strings"]).lower()
        for k in ("license", "licence", "activ", "serial", "trial", "invalid key"):
            if k in joined:
                score += 10
        if callers:
            score += 5
        shape = pe.bool_shape(fstart, fstart + size)
        score += min(shape, 5)
        out.append({
            "fn": fstart,
            "size": size,
            "strings": sorted(info["strings"]),
            "xrefs": sorted(info["xrefs"])[:8],
            "callers": callers[:8],
            "branches": shape,
            "score": score,
        })
    out.sort(key=lambda c: -c["score"])
    return out, strings


def backup(path):
    bak = path + ".bak"
    if not os.path.exists(bak):
        shutil.copy2(path, bak)
        print("backup ->", bak)
    return bak


def write_rva(path, rva, hexbytes):
    pe = PE(path)
    off = pe.rva2off(rva)
    if off is None:
        print("RVA %#x not mapped" % rva)
        return False
    new = bytes.fromhex(hexbytes)
    data = bytearray(open(path, "rb").read())
    old = bytes(data[off:off + len(new)])
    print("%#x off=%#x %s -> %s" % (rva, off, old.hex(), new.hex()))
    if old == new:
        print("already patched")
        return True
    backup(path)
    data[off:off + len(new)] = new
    tmp = path + ".new"
    with open(tmp, "wb") as f:
        f.write(data)
        f.flush()
        os.fsync(f.fileno())
    try:
        os.replace(tmp, path)
    except OSError:
        shutil.copyfile(tmp, path)
        os.remove(tmp)
    chk = open(path, "rb").read()[off:off + len(new)]
    print("verify:", "OK" if chk == new else "FAIL")
    return chk == new


def nop_jcc(path, rva):
    pe = PE(path)
    off = pe.rva2off(rva)
    d = open(path, "rb").read()
    b0, b1 = d[off], d[off + 1]
    if b0 == 0x0F and 0x80 <= b1 <= 0x8F:
        n = 6
    elif 0x70 <= b0 <= 0x7F:
        n = 2
    elif b0 == 0xE9 or b0 == 0xEB:
        n = 5 if b0 == 0xE9 else 2
    else:
        print("%#x is not a conditional jump (%02x %02x)" % (rva, b0, b1))
        return False
    return write_rva(path, rva, "90" * n)


def main(argv):
    if len(argv) < 2:
        print(__doc__)
        return 2
    path = argv[1]
    if not os.path.exists(path):
        print("no such file:", path)
        return 2

    if "--restore" in argv:
        bak = path + ".bak"
        if not os.path.exists(bak):
            print("no backup")
            return 1
        shutil.copyfile(bak, path)
        print("restored from", bak)
        return 0

    pe = PE(path)

    if "--verify" in argv:
        cands, _ = candidates(pe)
        if not cands:
            print("no candidates (packed? no .pdata? no license strings)")
            return 1
        stubbed = 0
        for i, c in enumerate(cands):
            off = pe.rva2off(c["fn"])
            cur = bytes(pe.data[off:off + 3]).hex()
            if cur == BOOL_STUB:
                stubbed += 1
            print(" [%d] fn=%#x %s (%s)" % (i, c["fn"],
                                            "STUBBED" if cur == BOOL_STUB else "original", cur))
        return 0 if stubbed else 1

    if "--list" in argv:
        cands, strings = candidates(pe)
        print("== image base %#x  .text rva %#x  functions(pdata) %d" %
              (pe.imagebase, pe.text["va"], len(pe.functions)))
        print("== license-ish strings: %d" % len(strings))
        for rva, s in strings[:40]:
            print("   %#08x  %s" % (rva, s[:100]))
        print("== candidate functions: %d" % len(cands))
        for i, c in enumerate(cands):
            print(" [%d] score=%d fn=%#x size=%#x branches=%d" %
                  (i, c["score"], c["fn"], c["size"], c["branches"]))
            for s in c["strings"][:4]:
                print("       str: %s" % s)
            if c["callers"]:
                print("       called from: %s" % ", ".join(hex(x) for x in c["callers"]))
        if "--json" in argv:
            print(json.dumps(cands, indent=2))
        return 0

    if "--apply" in argv:
        idx = int(argv[argv.index("--apply") + 1])
        cands, _ = candidates(pe)
        if idx >= len(cands):
            print("no candidate", idx)
            return 1
        fn = cands[idx]["fn"]
        print("patching candidate %d at %#x with %s" % (idx, fn, BOOL_STUB))
        return 0 if write_rva(path, fn, BOOL_STUB) else 1

    if "--patch-fn" in argv:
        rva = int(argv[argv.index("--patch-fn") + 1], 16)
        hexbytes = BOOL_STUB
        if "--bytes" in argv:
            hexbytes = argv[argv.index("--bytes") + 1]
        return 0 if write_rva(path, rva, hexbytes) else 1

    if "--nop-jcc" in argv:
        rva = int(argv[argv.index("--nop-jcc") + 1], 16)
        return 0 if nop_jcc(path, rva) else 1

    if "--patch-hex" in argv:
        spec = argv[argv.index("--patch-hex") + 1]
        rva_s, hexbytes = spec.split(":")
        return 0 if write_rva(path, int(rva_s, 16), hexbytes) else 1

    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv))
