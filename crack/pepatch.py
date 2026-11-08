#!/usr/bin/env python3
"""
pepatch.py - PE byte patcher for native license checks.

Build: nothing (stdlib).
Use:   python pepatch.py info    target.exe
       python pepatch.py nop     target.exe --rva 0x1234        (1 conditional jmp -> NOPs)
       python pepatch.py nop     target.exe --find-call 0x140001000
       python pepatch.py write   target.exe --rva 0x1234 --bytes "B801000000C3"
       python pepatch.py find    target.exe --pattern "85C074"   (hex, in .text)
       python pepatch.py strings target.exe --grep "licen"

What it does that a hex editor does not:
  * RVA -> file offset through the real section table (VirtualAddress vs
    PointerToRawData), so you patch the byte the loader maps, not the byte at
    the same decimal offset.
  * PE checksum recompute after every write. Several installers/loaders verify
    it and refuse to start a file with a stale checksum.
  * `nop` on a conditional jump: turns `jz rel8/rel32` (74/0F 84) and
    `jnz` (75/0F 85) into NOPs, which is the standard way to neutralise a
    `if (!licensed) goto fail;` branch without touching the function body.
  * `--find-call` locates `call rel32` targets near a known address, so you can
    walk from a string reference to the check function.

Work on a copy. The tool writes `<name>.bak` once and refuses to overwrite an
existing .bak, so you can always roll back.
"""

import argparse
import os
import struct
import sys


# ---------------------------------------------------------------------------
# PE parsing
# ---------------------------------------------------------------------------

class PE:
    def __init__(self, data):
        self.d = bytearray(data)
        if self.d[:2] != b"MZ":
            raise SystemExit("not a PE (no MZ)")
        e_lfanew = struct.unpack_from("<I", self.d, 0x3C)[0]
        if self.d[e_lfanew:e_lfanew + 4] != b"PE\0\0":
            raise SystemExit("not a PE (no PE signature)")
        self.e_lfanew = e_lfanew
        coff = e_lfanew + 4
        self.machine, self.nsections, _, _, _, self.opt_size, self.chars = \
            struct.unpack_from("<HHIIIHH", self.d, coff)
        opt = coff + 20
        self.opt = opt
        magic = struct.unpack_from("<H", self.d, opt)[0]
        self.pe32plus = magic == 0x20B
        if self.pe32plus:
            self.image_base = struct.unpack_from("<Q", self.d, opt + 24)[0]
            self.size_of_image = struct.unpack_from("<I", self.d, opt + 56)[0]
            self.checksum_off = opt + 64
        else:
            self.image_base = struct.unpack_from("<I", self.d, opt + 28)[0]
            self.size_of_image = struct.unpack_from("<I", self.d, opt + 56)[0]
            self.checksum_off = opt + 64
        self.size_of_headers = struct.unpack_from("<I", self.d, opt + 60)[0]

        sec = opt + self.opt_size
        self.sections = []
        for i in range(self.nsections):
            o = sec + i * 40
            name = bytes(self.d[o:o + 8]).rstrip(b"\0").decode("latin-1")
            vsize, vaddr, rsize, rptr = struct.unpack_from("<IIII", self.d, o + 8)
            chars = struct.unpack_from("<I", self.d, o + 36)[0]
            self.sections.append({
                "name": name, "vsize": vsize, "vaddr": vaddr,
                "rsize": rsize, "rptr": rptr, "chars": chars, "hdr": o,
            })

    # -- mapping ------------------------------------------------------------
    def rva_to_off(self, rva):
        for s in self.sections:
            span = max(s["vsize"], s["rsize"])
            if s["vaddr"] <= rva < s["vaddr"] + span:
                delta = rva - s["vaddr"]
                if delta >= s["rsize"]:
                    raise SystemExit(
                        f"rva 0x{rva:x} is in uninitialised tail of {s['name']}")
                return s["rptr"] + delta
        if rva < self.size_of_headers:
            return rva
        raise SystemExit(f"rva 0x{rva:x} not mapped by any section")

    def off_to_rva(self, off):
        for s in self.sections:
            if s["rptr"] <= off < s["rptr"] + s["rsize"]:
                return s["vaddr"] + (off - s["rptr"])
        return off

    # -- checksum -----------------------------------------------------------
    def fix_checksum(self):
        off = self.checksum_off
        struct.pack_into("<I", self.d, off, 0)
        total = 0
        # sum 16-bit words, folding carries
        n = len(self.d)
        i = 0
        while i + 1 < n:
            total += struct.unpack_from("<H", self.d, i)[0]
            total = (total & 0xFFFF) + (total >> 16)
            i += 2
        if i < n:
            total += self.d[i]
            total = (total & 0xFFFF) + (total >> 16)
        total = (total & 0xFFFF) + (total >> 16)
        checksum = (total + n) & 0xFFFFFFFF
        struct.pack_into("<I", self.d, off, checksum)
        return checksum

    def write(self, path):
        self.fix_checksum()
        with open(path, "wb") as f:
            f.write(self.d)


# ---------------------------------------------------------------------------
# operations
# ---------------------------------------------------------------------------

JCC8 = {0x74: "jz", 0x75: "jnz", 0x7C: "jl", 0x7D: "jge", 0x7E: "jle",
        0x7F: "jg", 0x72: "jb", 0x73: "jae", 0x76: "jbe", 0x77: "ja"}
JCC32 = {0x84: "jz", 0x85: "jnz", 0x8C: "jl", 0x8D: "jge", 0x8E: "jle",
         0x8F: "jg", 0x82: "jb", 0x83: "jae", 0x86: "jbe", 0x87: "ja"}


def cmd_info(pe, args):
    print(f"image base   0x{pe.image_base:x}")
    print(f"size of image 0x{pe.size_of_image:x}")
    print(f"checksum off 0x{pe.checksum_off:x}  current=0x{struct.unpack_from('<I', pe.d, pe.checksum_off)[0]:x}")
    full = (pe.machine == 0x8664)
    print(f"machine      0x{pe.machine:x} ({'x64' if full else 'x86/other'})")
    print(f"{'name':8} {'vaddr':>10} {'vsize':>10} {'rptr':>10} {'rsize':>10}  flags")
    for s in pe.sections:
        fl = []
        if s["chars"] & 0x20000000: fl.append("X")
        if s["chars"] & 0x40000000: fl.append("R")
        if s["chars"] & 0x80000000: fl.append("W")
        print(f"{s['name']:8} {s['vaddr']:>10x} {s['vsize']:>10x} "
              f"{s['rptr']:>10x} {s['rsize']:>10x}  {''.join(fl)}")


def cmd_nop(pe, args):
    targets = []
    if args.rva is not None:
        targets.append(args.rva)
    if args.find_call is not None:
        targets.extend(find_call_sites(pe, args.find_call))
    if not targets:
        raise SystemExit("give --rva or --find-call")

    for rva in targets:
        off = pe.rva_to_off(rva)
        b0 = pe.d[off]
        if b0 in JCC8:
            old = bytes(pe.d[off:off + 2])
            pe.d[off:off + 2] = b"\x90\x90"
            print(f"0x{rva:x}: {JCC8[b0]} rel8  {old.hex()} -> 9090")
        elif b0 == 0x0F and pe.d[off + 1] in JCC32:
            old = bytes(pe.d[off:off + 6])
            pe.d[off:off + 6] = b"\x90" * 6
            print(f"0x{rva:x}: {JCC32[pe.d[off+1]]} rel32 {old.hex()} -> 90*6")
        elif not args.force:
            print(f"0x{rva:x}: 0x{b0:02x} is not a conditional jump "
                  f"(use --force to NOP 2 bytes anyway)")
        else:
            pe.d[off:off + 2] = b"\x90\x90"
            print(f"0x{rva:x}: forced NOP at 0x{b0:02x}")
    return True


def find_call_sites(pe, target_rva):
    """Find every `call rel32` whose destination is target_rva."""
    hits = []
    for s in pe.sections:
        if not (s["chars"] & 0x20000000):
            continue
        base = s["rptr"]
        end = base + s["rsize"] - 5
        off = base
        while off < end:
            if pe.d[off] == 0xE8:
                rel = struct.unpack_from("<i", pe.d, off + 1)[0]
                site_rva = s["vaddr"] + (off - base)
                dest = site_rva + 5 + rel
                if dest == target_rva:
                    hits.append(site_rva)
            off += 1
    return hits


def cmd_write(pe, args):
    if args.rva is None or not args.bytes:
        raise SystemExit("write needs --rva and --bytes")
    blob = bytes.fromhex(args.bytes.replace(" ", ""))
    off = pe.rva_to_off(args.rva)
    old = bytes(pe.d[off:off + len(blob)])
    pe.d[off:off + len(blob)] = blob
    print(f"0x{args.rva:x} (file 0x{off:x}): {old.hex()} -> {blob.hex()}")
    return True


def cmd_find(pe, args):
    pat = bytes.fromhex(args.pattern.replace(" ", ""))
    hits = []
    for s in pe.sections:
        if not (s["chars"] & 0x20000000):
            continue
        data = bytes(pe.d[s["rptr"]:s["rptr"] + s["rsize"]])
        i = data.find(pat)
        while i != -1 and len(hits) < 64:
            hits.append(s["vaddr"] + i)
            i = data.find(pat, i + 1)
    for h in hits:
        print(f"rva 0x{h:x}  file 0x{pe.rva_to_off(h):x}")
    print(f"[{len(hits)} hit(s)]")
    return False


def cmd_strings(pe, args):
    import re
    data = bytes(pe.d)
    pat = re.compile(rb"[\x20-\x7e]{5,}")
    needle = args.grep.lower().encode() if args.grep else None
    n = 0
    for m in pat.finditer(data):
        s = m.group()
        if needle and needle not in s.lower():
            continue
        print(f"0x{pe.off_to_rva(m.start()):08x}  {s.decode('latin-1')}")
        n += 1
        if n >= args.limit:
            break
    print(f"[{n} line(s)]")
    return False


def main(argv=None):
    ap = argparse.ArgumentParser(description="PE byte patcher for license checks")
    sub = ap.add_subparsers(dest="cmd", required=True)

    for name in ("info", "nop", "write", "find", "strings"):
        p = sub.add_parser(name)
        p.add_argument("file")
        if name == "nop":
            p.add_argument("--rva", type=lambda x: int(x, 0))
            p.add_argument("--find-call", type=lambda x: int(x, 0))
            p.add_argument("--force", action="store_true")
        if name == "write":
            p.add_argument("--rva", type=lambda x: int(x, 0), required=True)
            p.add_argument("--bytes", required=True)
        if name == "find":
            p.add_argument("--pattern", required=True)
        if name == "strings":
            p.add_argument("--grep", default=None)
            p.add_argument("--limit", type=int, default=200)

    args = ap.parse_args(argv)
    with open(args.file, "rb") as f:
        pe = PE(f.read())

    changed = False
    if args.cmd == "info":
        cmd_info(pe, args)
    elif args.cmd == "nop":
        changed = cmd_nop(pe, args)
    elif args.cmd == "write":
        changed = cmd_write(pe, args)
    elif args.cmd == "find":
        cmd_find(pe, args)
    elif args.cmd == "strings":
        cmd_strings(pe, args)

    if changed:
        bak = args.file + ".bak"
        if not os.path.exists(bak):
            with open(bak, "wb") as f:
                f.write(open(args.file, "rb").read())
            print(f"[backup] {bak}")
        pe.write(args.file)
        print(f"[written] {args.file}  checksum fixed")
    return 0


if __name__ == "__main__":
    sys.exit(main())
