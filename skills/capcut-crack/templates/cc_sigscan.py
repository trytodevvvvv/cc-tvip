"""Find a function in a DIFFERENT CapCut build by byte signature.

Symbols are useless here: the DLLs ship no COFF symbol table, and the mangled
names that survive (e.g. `?IsVipDraft@VipDraftManager@lvve@@SA_N...`) live in a
sorted string blob that code does not reference - xref'ing them yields 0 hits by
design. What does survive a version bump is the prologue.

So: take 24-48 bytes from the known build, wildcard every rel32/imm/rsp-cookie
displacement, and scan the new DLL. A hit is a candidate - confirm with
cc_disasm.py before patching.

usage:
    python cc_sigscan.py <dll> --preset addWaterMark
    python cc_sigscan.py <dll> --preset addWaterMarkFragment --disasm 12
    python cc_sigscan.py <dll> --sig "48 89 5C 24 18 ?? 56 57 48 83 EC 60"
    python cc_sigscan.py <dll> --preset IsVipDraftThunk --expect 0xfb1620

Presets are built from 9.7.1.4203 originals. `??` = any byte.
"""
import re
import struct
import sys

import pefile
from capstone import CS_ARCH_X86, CS_MODE_64, Cs

PRESETS = {
    # lvve::NewVEWrapper::addWaterMark  (0x163cda0 @ 9.7.1.4203)
    "addWaterMark": (
        "48 89 5C 24 20 55 56 57 41 54 41 55 41 56 41 57 "
        "48 8D AC 24 40 FF FF FF 48 81 EC C0 01 00 00 "
        "0F 29 B4 24 B0 01 00 00 48 8B 05 ?? ?? ?? ?? 48 33 C4",
        0x163CDA0,
    ),
    # addWaterMarkFragment  (0x163d280 @ 9.7.1.4203)
    "addWaterMarkFragment": (
        "40 55 53 56 57 41 54 41 55 41 56 41 57 "
        "48 8D AC 24 68 FE FF FF 48 81 EC 98 02 00 00 "
        "48 8B 05 ?? ?? ?? ?? 48 33 C4 "
        "48 89 85 80 01 00 00 4C 89 4C 24 60",
        0x163D280,
    ),
    # VipDraftManager::IsVipDraft thunk  (0xfb1620 @ 9.7.1.4203)
    "IsVipDraftThunk": (
        "48 83 EC 28 48 8D 54 24 38 E8 ?? ?? ?? ?? 48 83 C4 28 C3",
        0xFB1620,
    ),
    # VipManager::isVipFeature  (0x4f86880 @ 9.7.1.4203, VECreator.dll)
    "isVipFeature": (
        "48 89 5C 24 18 55 56 57 48 83 EC 60 "
        "48 8B 05 ?? ?? ?? ?? 48 33 C4 48 89 44 24 50 "
        "48 8B EA 40 32 F6 8B 91 B8 00 00 00",
        0x4F86880,
    ),
}


def build_regex(sig):
    toks = sig.split()
    parts = []
    for t in toks:
        if t in ("??", "?", "**"):
            parts.append(b".")
        else:
            if len(t) != 2:
                raise SystemExit(f"bad token {t!r} (use two hex digits or ??)")
            parts.append(re.escape(bytes([int(t, 16)])))
    return re.compile(b"".join(parts), re.DOTALL)


def load(path):
    pe = pefile.PE(path, fast_load=True)
    secs = [(s.Name.rstrip(b"\x00").decode("latin-1"), s.VirtualAddress,
             max(s.Misc_VirtualSize, s.SizeOfRawData), s.PointerToRawData,
             s.SizeOfRawData) for s in pe.sections]
    return pe, secs, pe.__data__


def off2rva(secs, off):
    for name, va, vs, praw, rsz in secs:
        if praw <= off < praw + rsz:
            return name, va + (off - praw)
    return None, None


def pdata_sizes(pe, data, secs):
    """rva -> function size, from the x64 exception directory."""
    pd = next((s for s in secs if s[0] == ".pdata"), None)
    if not pd:
        return {}
    _n, _va, _vs, praw, rsz = pd
    blob = data[praw:praw + rsz]
    out = {}
    for i in range(0, len(blob) - 12, 12):
        begin, end = struct.unpack_from("<II", blob, i)
        if begin:
            out[begin] = end - begin
    return out


def follow_calls(data, rva, off, secs, limit=24):
    """Print direct call targets inside the first bytes of a hit."""
    text = next((s for s in secs if s[0] == ".text"), None)
    if not text:
        return
    tlo, thi = text[1], text[1] + text[4]
    for k in range(0, min(limit, 21)):
        if data[off + k] != 0xE8:
            continue
        rel = struct.unpack_from("<i", data, off + k + 1)[0]
        tgt = rva + k + 5 + rel
        if tlo <= tgt < thi:
            o2 = off + (tgt - rva)
            print(f"      call -> rva {tgt:#x}  {data[o2:o2 + 10].hex()}")


def main(argv):
    if len(argv) < 2:
        print(__doc__)
        return 2
    path = argv[1]

    def opt(name, default=None):
        return argv[argv.index(name) + 1] if name in argv else default

    preset = opt("--preset")
    sig = opt("--sig")
    if preset:
        if preset not in PRESETS:
            print("unknown preset; available:", ", ".join(PRESETS))
            return 2
        sig, known = PRESETS[preset]
        print(f"preset {preset}: known RVA in 9.7.1.4203 = {known:#x}")
    elif not sig:
        print(__doc__)
        return 2

    expect = opt("--expect")
    expect = int(expect, 0) if expect else None
    ndis = int(opt("--disasm", "0"))

    pe, secs, data = load(path)
    base = pe.OPTIONAL_HEADER.ImageBase
    sizes = pdata_sizes(pe, data, secs)
    follow = "--follow" in argv
    rx = build_regex(sig)
    hits = []
    for m in rx.finditer(data):
        name, rva = off2rva(secs, m.start())
        if name:
            hits.append((m.start(), rva, name))
        if len(hits) > 64:
            break

    print(f"\n{path}\nimage base {base:#x}   signature {len(sig.split())} tokens")
    print(f"hits: {len(hits)}")
    if not hits:
        print("no hit - build changed too much; rebuild the signature from a")
        print("neighbouring function or fall back to dynamic tracing")
        return 1

    ok = False
    for off, rva, name in hits:
        flag = ""
        if expect is not None:
            ok = ok or (rva == expect)
            flag = "  <-- EXPECTED" if rva == expect else ""
        size = sizes.get(rva)
        sz = f"  size={size:#x}" if size else ""
        print(f"  file {off:#x}  rva {rva:#x}  va {base + rva:#x}  [{name}]{sz}{flag}")
        if follow:
            follow_calls(data, rva, off, secs)
        if ndis:
            md = Cs(CS_ARCH_X86, CS_MODE_64)
            left = ndis
            for ins in md.disasm(data[off:off + 240], base + rva):
                print(f"      {ins.address:#012x}: {ins.mnemonic:<8} {ins.op_str}")
                left -= 1
                if ins.mnemonic == "ret" or left <= 0:
                    break

    if expect is not None:
        print("\nEXPECTED RVA:", "FOUND" if ok else "NOT FOUND")
        return 0 if ok else 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
