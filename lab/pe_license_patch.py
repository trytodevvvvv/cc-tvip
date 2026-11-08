#!/usr/bin/env python3
"""
pe_license_patch.py - static license-check removal for PE files.

Point it at your own copy of a binary you are allowed to modify. It does four
things, all offline:

  find    locate strings (license / trial / invalid / expired ...), their xrefs,
          and the start of the referencing functions
  ret     overwrite a function with `mov al,1; ret` (valid) or `xor eax,eax; ret`
  nop     zero out a byte range (kill an inline check / validation block)
  jmp     force a jump target (bridge an "invalid" branch into the "valid" path)

Examples
--------
  python pe_license_patch.py app.exe find --grep license,trial,invalid,expired
  python pe_license_patch.py app.exe ret --rva 0x1a2b0 --value 1
  python pe_license_patch.py app.exe ret --rva 0x1a2b0 --value 0
  python pe_license_patch.py app.exe nop --rva 0x1c4d0 --len 12
  python pe_license_patch.py app.exe jmp --rva 0x1c4e0 --target 0x1c520

Writes `<name>.licpatch_orig` next to the file the first time, so repeat runs
are reversible with `--restore`. Never run it on a file the process is using.
"""

import argparse
import os
import shutil
import struct
import sys

try:
    import pefile
except ImportError:
    sys.exit("pip install pefile")

try:
    from capstone import Cs, CS_ARCH_X86, CS_MODE_64, CS_MODE_32
except ImportError:
    Cs = None


def load(path):
    pe = pefile.PE(path, fast_load=True)
    return pe


def sec_for_rva(pe, rva):
    for s in pe.sections:
        size = max(s.Misc_VirtualSize, s.SizeOfRawData)
        if s.VirtualAddress <= rva < s.VirtualAddress + size:
            return s
    return None


def rva_to_off(pe, rva):
    s = sec_for_rva(pe, rva)
    if s is None:
        return None
    return s.PointerToRawData + (rva - s.VirtualAddress)


def read_bytes(pe, rva, n):
    off = rva_to_off(pe, rva)
    if off is None:
        return b""
    return bytes(pe.__data__[off:off + n])


def make_backup(path):
    bak = path + ".licpatch_orig"
    if not os.path.exists(bak):
        shutil.copy2(path, bak)
        print(f"[*] backup -> {bak}")
    return bak


def write_rva(path, pe, rva, data):
    off = rva_to_off(pe, rva)
    if off is None:
        sys.exit(f"rva {rva:#x} is not inside a mapped section")
    pe.close()
    with open(path, "r+b") as f:
        f.seek(off)
        f.write(data)


# ---------------------------------------------------------------- find

def find_strings(pe, needles):
    base = pe.OPTIONAL_HEADER.ImageBase
    out = []
    for s in pe.sections:
        data = bytes(pe.__data__[s.PointerToRawData:s.PointerToRawData + s.SizeOfRawData])
        low = data.lower()
        for needle in needles:
            nb = needle.lower().encode()
            i = low.find(nb)
            while i >= 0:
                rva = s.VirtualAddress + i
                out.append((rva, base + rva, data[i:i + 96].split(b"\x00")[0]))
                i = low.find(nb, i + 1)
    return out


def find_xrefs(pe, va):
    """RIP-relative `lea reg,[rip+disp32]` / `mov reg,[rip+disp32]` -> VA."""
    hits = []
    for s in pe.sections:
        if not (s.Characteristics & 0x20000000):  # IMAGE_SCN_MEM_EXECUTE
            continue
        data = bytes(pe.__data__[s.PointerToRawData:s.PointerToRawData + s.SizeOfRawData])
        for i in range(len(data) - 7):
            if data[i] in (0x48, 0x4C) and data[i + 1] in (0x8D, 0x8B) and (data[i + 2] & 0xC7) == 0x05:
                disp = struct.unpack_from("<i", data, i + 3)[0]
                here = pe.OPTIONAL_HEADER.ImageBase + s.VirtualAddress + i
                target = here + 7 + disp
                if target == va:
                    hits.append(s.VirtualAddress + i)
    return hits


def find_func_start(pe, rva, window=0x400):
    """walk back for a prologue: push/sub rsp / int3 padding."""
    start = rva
    lo = max(0, rva - window)
    data = read_bytes(pe, lo, rva - lo)
    for i in range(len(data) - 1, -1, -1):
        if data[i] == 0xCC:
            return lo + i + 1
    for i in range(len(data) - 1, -2, -1):
        if i >= 3 and data[i - 3:i] == b"\x48\x83\xec":  # sub rsp, imm8
            return lo + i - 3
    return start


def cmd_find(args):
    pe = load(args.file)
    needles = [x for x in args.grep.split(",") if x]
    hits = find_strings(pe, needles)
    print(f"[*] {len(hits)} string hit(s)")
    for rva, va, text in hits[:args.limit]:
        print(f"  str  rva={rva:#x} va={va:#x}  {text[:70]!r}")
        if args.xrefs:
            for x in find_xrefs(pe, va)[:8]:
                print(f"        xref rva={x:#x}  func~{find_func_start(pe, x):#x}")
    pe.close()


# ---------------------------------------------------------------- patches

def cmd_ret(args):
    pe = load(args.file)
    if args.value:
        blob = b"\xB0\x01\xC3"          # mov al,1 ; ret
    else:
        blob = b"\x31\xC0\xC3"          # xor eax,eax ; ret
    make_backup(args.file)
    write_rva(args.file, pe, args.rva, blob)
    print(f"[+] ret({args.value}) at rva {args.rva:#x}: {blob.hex()}")


def cmd_nop(args):
    pe = load(args.file)
    make_backup(args.file)
    write_rva(args.file, pe, args.rva, b"\x90" * args.len)
    print(f"[+] nop x{args.len} at rva {args.rva:#x}")


def cmd_jmp(args):
    pe = load(args.file)
    disp = args.target - (args.rva + 5)
    if not -(2**31) <= disp < 2**31:
        sys.exit("target out of range for rel32")
    blob = b"\xE9" + struct.pack("<i", disp)
    make_backup(args.file)
    write_rva(args.file, pe, args.rva, blob)
    print(f"[+] jmp {args.target:#x} at rva {args.rva:#x}: {blob.hex()}")


def cmd_restore(args):
    bak = args.file + ".licpatch_orig"
    if not os.path.exists(bak):
        sys.exit(f"no backup at {bak}")
    shutil.copy2(bak, args.file)
    print(f"[+] restored {args.file} from {bak}")


def cmd_disasm(args):
    pe = load(args.file)
    if Cs is None:
        sys.exit("pip install capstone")
    machine = pe.FILE_HEADER.Machine
    md = Cs(CS_ARCH_X86, CS_MODE_64 if machine == 0x8664 else CS_MODE_32)
    start = find_func_start(pe, args.rva) if args.from_start else args.rva
    data = read_bytes(pe, start, args.len)
    base = pe.OPTIONAL_HEADER.ImageBase + start
    for ins in md.disasm(data, base):
        print(f"{ins.address:#x}: {ins.mnemonic:<8}{ins.op_str}")
    pe.close()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("file")
    sub = ap.add_subparsers(dest="cmd", required=True)

    p = sub.add_parser("find")
    p.add_argument("--grep", default="license,trial,invalid,expired,activate,serial")
    p.add_argument("--xrefs", action="store_true")
    p.add_argument("--limit", type=int, default=40)
    p.set_defaults(func=cmd_find)

    p = sub.add_parser("ret")
    p.add_argument("--rva", type=lambda x: int(x, 0), required=True)
    p.add_argument("--value", type=int, choices=[0, 1], default=1)
    p.set_defaults(func=cmd_ret)

    p = sub.add_parser("nop")
    p.add_argument("--rva", type=lambda x: int(x, 0), required=True)
    p.add_argument("--len", type=int, required=True)
    p.set_defaults(func=cmd_nop)

    p = sub.add_parser("jmp")
    p.add_argument("--rva", type=lambda x: int(x, 0), required=True)
    p.add_argument("--target", type=lambda x: int(x, 0), required=True)
    p.set_defaults(func=cmd_jmp)

    p = sub.add_parser("disasm")
    p.add_argument("--rva", type=lambda x: int(x, 0), required=True)
    p.add_argument("--len", type=int, default=64)
    p.add_argument("--from-start", action="store_true")
    p.set_defaults(func=cmd_disasm)

    p = sub.add_parser("restore")
    p.set_defaults(func=cmd_restore)

    args = ap.parse_args()
    args.func(args)


if __name__ == "__main__":
    main()
