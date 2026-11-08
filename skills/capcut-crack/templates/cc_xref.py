"""Find code references to a string / VA in a CapCut DLL.

Rediscovery starts with a string, because CapCut keeps no symbol table but does
keep ASCII names in log strings, RTTI descriptors and the Qt metaobject tables:

    python cc_xref.py <dll> --str IsVipDraft
    python cc_xref.py <dll> --va 0x184f86880
    python cc_xref.py <dll> --str addWaterMark --in .rdata

For every hit it prints the string VA, then every RIP-relative operand in .text
that resolves to it, plus the nearest preceding int3 padding (function start).
That function start is where you place the patch, not the xref site.
"""
import re
import sys

import pefile

# [optional REX] [opcode with modrm] [modrm mod=00 rm=101]  ->  RIP+disp32
#   opcodes kept: lea, mov r/m, mov m/r, cmp r/m, cmp m/r
#   modrm bytes: 0x05 0x0d 0x15 0x1d 0x25 0x2d 0x35 0x3d
RIP_REF = re.compile(rb"(?:[\x40-\x4f])?[\x8d\x8b\x89\x3b\x39][\x05\x0d\x15\x1d\x25\x2d\x35\x3d]")


def load(path):
    pe = pefile.PE(path, fast_load=True)
    base = pe.OPTIONAL_HEADER.ImageBase
    secs = [(s.Name.rstrip(b"\x00").decode("latin-1"), s.VirtualAddress,
             max(s.Misc_VirtualSize, s.SizeOfRawData), s.PointerToRawData,
             s.SizeOfRawData) for s in pe.sections]
    return base, secs, pe.__data__


def off2rva(secs, off):
    for _name, va, vs, praw, rsz in secs:
        if praw <= off < praw + rsz:
            return va + (off - praw)
    return None


def find_string(data, needle):
    raw = needle.encode("ascii", "ignore")
    hits = []
    for m in re.finditer(re.escape(raw), data):
        hits.append(m.start())
        if len(hits) >= 12:
            break
    return hits


def xrefs_to(base, secs, data, target_va):
    """All RIP-relative operands in a code section that resolve to target_va."""
    out = []
    for name, va, vs, praw, rsz in secs:
        if name not in (".text", ".qtmetad"):
            continue
        blob = data[praw:praw + rsz]
        for m in RIP_REF.finditer(blob):
            i = m.start()
            rex = 1 if blob[i] in range(0x40, 0x50) else 0
            disp = int.from_bytes(blob[i + rex + 2:i + rex + 6], "little", signed=True)
            here_rva = va + i
            tgt = base + here_rva + rex + 6 + disp
            if tgt == target_va:
                out.append(here_rva)
    return sorted(set(out))


def func_start(base, secs, data, rva, back=600):
    off = None
    for _n, va, vs, praw, rsz in secs:
        if va <= rva < va + vs:
            off = praw + (rva - va)
            break
    if off is None:
        return None
    chunk = data[max(0, off - back):off]
    idx = chunk.rfind(b"\xcc\xcc")
    if idx < 0:
        return rva
    s = off - len(chunk) + idx + 2
    while s < len(data) and data[s] == 0xCC:
        s += 1
    return off2rva(secs, s)


def main(argv):
    path = argv[1]
    base, secs, data = load(path)
    print(f"image base {base:#x}")
    targets = []
    if "--str" in argv:
        needle = argv[argv.index("--str") + 1]
        for off in find_string(data, needle):
            rva = off2rva(secs, off)
            va = base + rva if rva else 0
            print(f"\nstr {needle!r} @ file {off:#x}  rva {rva:#x}  va {va:#x}")
            targets.append(va)
    if "--va" in argv:
        for a in argv[argv.index("--va") + 1].split(","):
            targets.append(int(a, 0))
    if not targets:
        print("nothing to look for (use --str or --va)")
        return 2
    for t in targets:
        sites = xrefs_to(base, secs, data, t)
        print(f"\n== {t:#x}: {len(sites)} xref(s)")
        for r in sites:
            fs = func_start(base, secs, data, r)
            print(f"   xref rva {r:#x}   func start ~ {fs:#x}" if fs is not None
                  else f"   xref rva {r:#x}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
