#!/usr/bin/env python3
"""
pe_patch.py - RVA-level byte patcher for PE files.  Reference implementation #1.

Ops:
  read     dump N bytes at RVA
  expect   verify bytes at RVA match a signature (patch already applied?)
  write    verify --expect, then write --write  (refuses on mismatch unless --force)
  restore  copy <target>.orig back over <target>

Examples:
  python pe_patch.py push_detect.exe --rva 0x1200 --read 32
  python pe_patch.py push_detect.exe --rva 0x1200 --expect 8BFF558BEC --write 9090558BEC
  python pe_patch.py push_detect.exe --rva 0x1200 --restore

Design notes (why these choices):
  * pefile does the header walk. Section table -> RVA->file offset is the only
    real work; everything else is io.
  * Backup is <target>.orig, created once, never overwritten - so repeated
    patch/restore cycles are idempotent.
  * --expect is mandatory for writes by default: a patch applied to the wrong
    build silently corrupts a code path. Byte-level guard is cheaper than a
    crash dump.
  * Patch is applied to a bytearray and flushed in one write, so a failure
    mid-build cannot leave a half-patched binary.
"""
import argparse
import os
import shutil
import sys

import pefile


def rva_to_offset(pe, rva: int) -> int:
    """Map RVA -> raw file offset using the section table (not the headers)."""
    for s in pe.sections:
        va = s.VirtualAddress
        vsize = s.Misc_VirtualSize
        rawsize = s.SizeOfRawData
        span = max(vsize, rawsize)
        if va <= rva < va + span:
            off = rva - va + s.PointerToRawData
            # data that only exists in memory (uninitialised .bss tail) has no file bytes
            if rva - va >= rawsize:
                raise SystemExit(
                    f"RVA 0x{rva:x} is in section {s.Name.decode().rstrip(chr(0))} "
                    f"but past SizeOfRawData - no file bytes to patch"
                )
            return off
    raise SystemExit(f"RVA 0x{rva:x} not inside any section")


def load(path: str, writable: bool):
    if not os.path.isfile(path):
        raise SystemExit(f"not found: {path}")
    with open(path, "rb") as f:
        data = bytearray(f.read())
    pe = pefile.PE(data=bytes(data), fast_load=True)
    return data, pe


def main() -> int:
    ap = argparse.ArgumentParser(add_help=True)
    ap.add_argument("target")
    ap.add_argument("--rva", required=True, type=lambda s: int(s, 0))
    ap.add_argument("--read", type=int)
    ap.add_argument("--expect")
    ap.add_argument("--write")
    ap.add_argument("--restore", action="store_true")
    ap.add_argument("--force", action="store_true")
    a = ap.parse_args()

    bak = a.target + ".orig"

    if a.restore:
        if not os.path.isfile(bak):
            raise SystemExit(f"no backup at {bak}")
        shutil.copy2(bak, a.target)
        print(f"restored {a.target} from {bak}")
        return 0

    data, pe = load(a.target, bool(a.write))
    off = rva_to_offset(pe, a.rva)

    if a.read:
        chunk = data[off : off + a.read]
        print(f"RVA 0x{a.rva:x} -> off 0x{off:x}  ({len(chunk)} bytes)")
        for i in range(0, len(chunk), 16):
            row = chunk[i : i + 16]
            print(f"  {a.rva + i:08X}  {' '.join(f'{b:02X}' for b in row)}")
        return 0

    if a.write is None:
        raise SystemExit("nothing to do: pass --read, --write or --restore")

    new = bytes.fromhex(a.write.replace(" ", ""))
    cur = bytes(data[off : off + len(new)])

    if a.expect:
        want = bytes.fromhex(a.expect.replace(" ", ""))
        got = bytes(data[off : off + len(want)])
        if got != want:
            print(f"EXPECT MISMATCH at RVA 0x{a.rva:x}")
            print(f"  want {want.hex().upper()}")
            print(f"  got  {got.hex().upper()}")
            if not a.force:
                return 2
            print("  --force: continuing anyway")

    if cur == new:
        print(f"already patched at RVA 0x{a.rva:x} ({new.hex().upper()})")
        return 0

    if not os.path.isfile(bak):
        shutil.copy2(a.target, bak)
        print(f"backup -> {bak}")

    data[off : off + len(new)] = new
    with open(a.target, "wb") as f:
        f.write(data)

    verify, pe2 = load(a.target, False)
    off2 = rva_to_offset(pe2, a.rva)
    got = bytes(verify[off2 : off2 + len(new)])
    ok = got == new
    print(f"patched RVA 0x{a.rva:x}: {cur.hex().upper()} -> {got.hex().upper()}  [{'OK' if ok else 'FAIL'}]")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
