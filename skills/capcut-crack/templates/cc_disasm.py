"""Disassemble around RVA / VA inside a big DLL, starting at the nearest function.

Needed because the interesting CapCut functions are in the middle of a 70-280 MB
image with no symbol table: you get an RVA from a string xref and want the
prologue (to see what a `ret` patch would skip) plus the bytes you are about to
overwrite.

usage:
    python cc_disasm.py <dll> 0x163cda0
    python cc_disasm.py <dll> 0x163cda0,0xfb1620 --n 40
"""
import sys

import pefile
from capstone import CS_ARCH_X86, CS_MODE_64, Cs


def load(path):
    pe = pefile.PE(path, fast_load=True)
    base = pe.OPTIONAL_HEADER.ImageBase
    secs = [(s.Name.rstrip(b"\x00").decode("latin-1"),
             s.VirtualAddress, max(s.Misc_VirtualSize, s.SizeOfRawData),
             s.PointerToRawData) for s in pe.sections]
    return pe, base, secs, pe.__data__


def rva2off(secs, rva):
    for _name, va, vs, praw in secs:
        if va <= rva < va + vs:
            return praw + (rva - va)
    return None


def main(argv):
    path = argv[1]
    addrs = [int(a, 0) for a in argv[2].split(",")]
    n = int(argv[argv.index("--n") + 1]) if "--n" in argv else 40
    pe, base, secs, data = load(path)
    md = Cs(CS_ARCH_X86, CS_MODE_64)

    for va in addrs:
        rva = va - base if va >= base else va
        off = rva2off(secs, rva)
        if off is None:
            print(f"{va:#x}: not inside any section")
            continue
        # walk back to the previous int3 padding = function boundary
        back = max(0, off - 600)
        chunk = data[back:off]
        start = back
        idx = chunk.rfind(b"\xcc\xcc")
        if idx >= 0:
            start = back + idx + 2
            while start < len(data) and data[start] == 0xCC:
                start += 1
        start_rva = rva - (off - start)
        print(f"\n===== ref {va:#x}  (rva {rva:#x})  func start ~ {base + start_rva:#x} "
              f"(rva {start_rva:#x}) =====")
        count = 0
        for ins in md.disasm(data[start:start + 480], base + start_rva):
            mark = "   <<<" if ins.address == va else ""
            print(f"  {ins.address:#012x}: {ins.mnemonic:<8} {ins.op_str}{mark}")
            count += 1
            if ins.mnemonic == "ret" or count >= n:
                break


if __name__ == "__main__":
    main(sys.argv)
