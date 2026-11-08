"""Patch Qt6Quick.dll so QQuickText::setText rewrites "Unlock for *" into a label.

Why it is built this way (all measured on CapCut 9.7.1.4203 / Qt 6.2 fork):

  * QString = { QArrayData *d; char16_t *ptr; qint64 size; } (24 B), text at d+0x10,
    header is { int ref; int zero; qint64 size; } (16 B, see QArrayData::allocate).
  * This fork's RefCount has NO static sentinel: QString's copy ctor does an
    unconditional `lock inc [d]`, and `operator=`/destructor frees when the *old*
    count is exactly 1.  A forged block with ref=-1 therefore walks -1 -> 0 -> 1
    and eventually gets free()d as if it were heap -> fastfail, whole tree exits,
    no WER event (that is exactly the silent death we chased).
  * So the stub does NOT hand over any hand-built buffer.  It builds a genuine
    heap QString through Qt itself (`QString::fromUtf16`, already imported by
    Qt6Quick), calls the original setText body with it, then runs ~QString.
    Refcounts stay honest and every other owner of the string is untouched.

Stub layout (.nx section, RWX-free: code|exec|read):

    entry:  E9 -> stub
    stub:   save this, guard on the incoming QString, build tmp QString,
            call thunk (original prologue + jmp entry+5), destroy tmp, ret
    thunk:  48 89 5C 24 08 ; E9 -> entry+5     (a callable copy of the prologue)

CLI:
    --dll PATH              target dll
    --text "Ultra Max Pro"  replacement label
    --match "Unlock for"    prefix that triggers the rewrite
    --single-only           only rewrite when size < 20 (skip "A | B" composites)
    --compare-only          stub the guards but never rewrite (crash bisect)
    --dry                   print disassembly instead of writing
    --verify                check an already patched file
"""
import argparse
import os
import re
import struct
import sys

import pefile
from capstone import Cs, CS_ARCH_X86, CS_MODE_64

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

SECTION_NAME = b".nx\x00\x00\x00\x00\x00"
SECT_CHAR = 0x60000020  # CNT_CODE | MEM_EXECUTE | MEM_READ (never writable)
SECT_ALIGN = 0x1000
FILE_ALIGN = 0x200
CONTENT_LEN = 0x400

ENTRY_BYTES = bytes.fromhex("48895c2408")   # mov [rsp+8], rbx
IAT_FROM_UTF16 = "?fromUtf16@QString@@SA?AV1@PEB_S_J@Z"
IAT_DTOR = "??1QString@@QEAA@XZ"

TEXT = "Ultra Max Pro"
MATCH = "Unlock for"


def set_text(t):
    global TEXT
    TEXT = t


def set_match(m):
    global MATCH
    MATCH = m


def align(v, a):
    return (v + a - 1) // a * a


def iat_rva(pe, dll_sub, name):
    """RVA of the IAT slot for `dll_sub`!`name` (slot address, not the target)."""
    for d in getattr(pe, "DIRECTORY_ENTRY_IMPORT", []):
        if dll_sub.lower() not in d.dll.decode().lower():
            continue
        for i in d.imports:
            if i.name and i.name.decode() == name:
                return i.address - pe.OPTIONAL_HEADER.ImageBase
    return None


def find_entry_rva(pe):
    for e in getattr(pe, "DIRECTORY_ENTRY_EXPORT", []).symbols:
        if e.name and e.name.decode() == "?setText@QQuickText@@QEAAXAEBVQString@@@Z":
            return e.address
    return None


def assemble(code_rva, thunk_rva, lit_rva, iat_utf16_rva, iat_dtor_rva, entry_rva,
             rewrite=True, single_only=True):
    b = bytearray()
    fixes = []
    back_fix = []

    def e(*bs):
        b.extend(bs)

    def rel32(op, target_rva):
        pos = len(b)
        e(*op, 0, 0, 0, 0)
        fixes.append((pos + len(op), 4, target_rva, code_rva))

    def jmp_back(op):
        pos = len(b)
        e(op, 0)
        back_fix.append((pos + 1, 1))

    # frame: [rsp+0x00..0x1f] shadow | [rsp+0x20] tmp QString | [rsp+0x40] this
    e(0x48, 0x83, 0xEC, 0x48)                 # sub rsp, 0x48
    e(0x48, 0x89, 0x4C, 0x24, 0x40)           # mov [rsp+0x40], rcx   ; this

    e(0x48, 0x8B, 0x02)                       # mov rax,[rdx]         ; d
    e(0x48, 0x85, 0xC0)                       # test rax,rax
    jmp_back(0x74)
    e(0x4C, 0x8B, 0x42, 0x08)                 # mov r8,[rdx+8]        ; utf16 ptr
    e(0x4D, 0x85, 0xC0)                       # test r8,r8
    jmp_back(0x74)
    e(0x4C, 0x8B, 0x52, 0x10)                 # mov r10,[rdx+0x10]    ; size
    e(0x49, 0x83, 0xFA, len(MATCH))           # cmp r10, len(match)
    jmp_back(0x72)                            # jb back
    if single_only:
        e(0x49, 0x83, 0xFA, 0x14)             # cmp r10,20
        jmp_back(0x73)                        # jae back (composite "A | B")

    # byte-exact prefix compare, 8/4/2/1-byte chunks, never reading past the match
    raw = MATCH.encode("utf-16-le") + b"\x00\x00\x00\x00\x00\x00\x00\x00"
    n = len(MATCH) * 2
    off = 0
    while n - off >= 8:
        e(0x49, 0xB9)
        e(*raw[off:off + 8])
        e(0x4D, 0x39, 0x08) if off == 0 else e(0x4D, 0x39, 0x48, off)
        jmp_back(0x75)
        off += 8
    rem = n - off
    if rem >= 4:
        e(0x41, 0x81, 0x78, off)              # cmp dword [r8+off], imm32
        e(*raw[off:off + 4])
        jmp_back(0x75)
    elif rem >= 2:
        e(0x66, 0x41, 0x81, 0x78, off)        # cmp word [r8+off], imm16
        e(*raw[off:off + 2])
        jmp_back(0x75)
    elif rem == 1:
        e(0x41, 0x80, 0x78, off)              # cmp byte [r8+off], imm8
        e(raw[off])
        jmp_back(0x75)

    if rewrite:
        e(0x48, 0x8D, 0x4C, 0x24, 0x20)       # lea rcx,[rsp+0x20]   ; &tmp QString
        rel32([0x48, 0x8D, 0x15], lit_rva)    # lea rdx,[rip+literal]
        e(0x41, 0xB8)                          # mov r8d, len
        e(*struct.pack("<I", len(TEXT)))
        rel32([0xFF, 0x15], iat_utf16_rva)    # call [rip+QString::fromUtf16]
        e(0x48, 0x8B, 0x4C, 0x24, 0x40)       # mov rcx,[rsp+0x40]   ; this
        e(0x48, 0x8D, 0x54, 0x24, 0x20)       # lea rdx,[rsp+0x20]
        pos = len(b)
        e(0xE8, 0, 0, 0, 0)                    # call thunk (original body)
        fixes.append((pos + 1, 4, thunk_rva, code_rva))
        e(0x48, 0x8D, 0x4C, 0x24, 0x20)       # lea rcx,[rsp+0x20]
        rel32([0xFF, 0x15], iat_dtor_rva)     # call [rip+~QString]
        # The original body already ran (via `call thunk`) with the temp string.
        # Falling into the tail below would re-enter setText with rcx=&tmp and a
        # dead rdx -> heap fastfail.  Return instead.
        e(0x48, 0x83, 0xC4, 0x48)              # add rsp,0x48
        e(0xC3)                                # ret

    back = len(b)
    e(0x48, 0x83, 0xC4, 0x48)                  # add rsp,0x48
    pos = len(b)
    e(0xE9, 0, 0, 0, 0)                        # jmp thunk  (guards failed: original args intact)
    fixes.append((pos + 1, 4, thunk_rva, code_rva))

    for pos, size, target, base in fixes:
        rel = target - (base + pos + size)
        b[pos:pos + size] = struct.pack("<i", rel)
    for pos, size in back_fix:
        rel = back - (pos + 1)
        if not -128 <= rel <= 127:
            raise ValueError("back jump out of range: %d" % rel)
        b[pos] = rel & 0xFF
    return bytes(b)


def data_layout(code_rva, stub_len, text):
    thunk = align(code_rva + stub_len, 16)
    lit = align(thunk + len(ENTRY_BYTES) + 5, 16)
    return thunk, lit


def build_all(pe, code_rva, entry_rva, rewrite=True, single_only=True):
    iat_u = iat_rva(pe, "Qt6Core", IAT_FROM_UTF16)
    iat_d = iat_rva(pe, "Qt6Core", IAT_DTOR)
    if iat_u is None or iat_d is None:
        raise SystemExit("  FAIL missing imports (%s / %s)" % (IAT_FROM_UTF16, IAT_DTOR))
    stub = assemble(code_rva, 0, 0, iat_u, iat_d, entry_rva, rewrite, single_only)
    thunk_rva, lit_rva = data_layout(code_rva, len(stub), TEXT)
    stub = assemble(code_rva, thunk_rva, lit_rva, iat_u, iat_d, entry_rva, rewrite, single_only)
    thunk = ENTRY_BYTES + b"\xE9" + struct.pack("<i", (entry_rva + 5) - (thunk_rva + 10))
    lit = TEXT.encode("utf-16-le") + b"\x00\x00"
    return stub, thunk, lit, thunk_rva, lit_rva, iat_u, iat_d


def check_entry(data, pe, entry_rva):
    off = pe.get_offset_from_rva(entry_rva)
    return off, data[off:off + 5]


def apply_one(path, rewrite=True, single_only=True):
    print("== %s" % path)
    pe = pefile.PE(path, fast_load=True)
    pe.parse_data_directories(directories=[pefile.DIRECTORY_ENTRY["IMAGE_DIRECTORY_ENTRY_EXPORT"],
                                           pefile.DIRECTORY_ENTRY["IMAGE_DIRECTORY_ENTRY_IMPORT"]])
    data = open(path, "rb").read()
    entry_rva = find_entry_rva(pe)
    if entry_rva is None:
        print("  FAIL export missing")
        return False
    off, pro = check_entry(data, pe, entry_rva)
    if pro[0] == 0xE9:
        print("  already patched")
        return True
    if pro != ENTRY_BYTES:
        print("  FAIL unexpected prologue %s" % pro.hex())
        return False
    for s in pe.sections:
        if s.Name.rstrip(b"\x00") == b".nx":
            print("  FAIL .nx exists but entry is clean")
            return False

    last = pe.sections[-1]
    new_va = align(last.VirtualAddress + last.Misc_VirtualSize, SECT_ALIGN)
    stub, thunk, lit, thunk_rva, lit_rva, iat_u, iat_d = build_all(
        pe, new_va, entry_rva, rewrite, single_only)

    body = bytearray(stub)
    body += b"\x00" * (thunk_rva - (new_va + len(stub)))
    body += thunk
    body += b"\x00" * (lit_rva - (thunk_rva + len(thunk)))
    body += lit
    body += b"\x00" * (CONTENT_LEN - len(body))

    num = pe.FILE_HEADER.NumberOfSections
    sh_off = pe.DOS_HEADER.e_lfanew + 4 + 20 + pe.FILE_HEADER.SizeOfOptionalHeader + num * 40
    if sh_off + 40 > pe.OPTIONAL_HEADER.SizeOfHeaders:
        print("  FAIL no room for section header")
        return False

    img = bytearray(data)
    # entry -> stub
    img[off] = 0xE9
    img[off + 1:off + 5] = struct.pack("<i", new_va - (entry_rva + 5))
    # new section header
    hdr = struct.pack("<8sIIIIIIHHI", SECTION_NAME, CONTENT_LEN, new_va,
                      CONTENT_LEN, align(len(data), FILE_ALIGN), 0, 0, 0, 0, SECT_CHAR)
    img[sh_off:sh_off + 40] = hdr
    img[pe.DOS_HEADER.e_lfanew + 4 + 2: pe.DOS_HEADER.e_lfanew + 4 + 4] = \
        struct.pack("<H", num + 1)
    soi = pe.DOS_HEADER.e_lfanew + 4 + 20 + 56
    img[soi:soi + 4] = struct.pack("<I", align(new_va + CONTENT_LEN, SECT_ALIGN))
    raw = align(len(data), FILE_ALIGN)
    img[raw:raw] = b"\x00" * (raw - len(img))
    img += body

    tmp = path + ".tmpx"
    with open(tmp, "wb") as f:
        f.write(img)
    try:
        os.replace(tmp, path)
    except PermissionError:
        with open(path, "r+b") as f:
            f.write(img)
            f.truncate()
        os.remove(tmp)
    print("  patched entry=%#x stub=%#x thunk=%#x lit=%#x filesize=%d"
          % (entry_rva, new_va, thunk_rva, lit_rva, len(img)))
    return True


def verify_one(path, single_only=True):
    data = open(path, "rb").read()
    pe = pefile.PE(path, fast_load=True)
    pe.parse_data_directories(directories=[pefile.DIRECTORY_ENTRY["IMAGE_DIRECTORY_ENTRY_EXPORT"],
                                           pefile.DIRECTORY_ENTRY["IMAGE_DIRECTORY_ENTRY_IMPORT"]])
    entry_rva = find_entry_rva(pe)
    if entry_rva is None:
        return False, "export missing"
    off = pe.get_offset_from_rva(entry_rva)
    if data[off] != 0xE9:
        return False, "entry not patched"
    tgt = entry_rva + 5 + struct.unpack("<i", data[off + 1:off + 5])[0]
    sect = None
    for s in pe.sections:
        if s.Name.rstrip(b"\x00") == b".nx":
            sect = s
    if sect is None:
        return False, "no .nx"
    if tgt != sect.VirtualAddress:
        return False, "jmp target mismatch"

    body = data[sect.PointerToRawData:sect.PointerToRawData + sect.Misc_VirtualSize]
    iat_u = iat_rva(pe, "Qt6Core", IAT_FROM_UTF16)
    iat_d = iat_rva(pe, "Qt6Core", IAT_DTOR)
    md = Cs(CS_ARCH_X86, CS_MODE_64)
    lit = None
    thunk_called = False
    calls = []

    def rip_target(i):
        """Resolve '[rip + 0x..]' and '[rip - 0x..]' operand text to an RVA."""
        m = re.search(r"rip\s*([+-])\s*0x([0-9a-fA-F]+)", i.op_str)
        if not m:
            return None
        disp = int(m.group(2), 16)
        if m.group(1) == "-":
            disp = -disp
        return i.address + i.size + disp

    for i in md.disasm(body, sect.VirtualAddress):
        if i.mnemonic == "lea" and i.op_str.startswith("rdx, [rip") and lit is None:
            lit = rip_target(i)
        elif i.mnemonic == "call" and i.op_str.startswith("qword ptr [rip"):
            t = rip_target(i)
            if t is not None:
                calls.append(t)
        elif i.mnemonic == "call" and i.op_str.startswith("0x"):
            thunk_called = True
    if lit is None:
        return False, "no lea rdx,[rip+...] (literal) in stub"
    if not thunk_called:
        return False, "no call to thunk in stub"
    if iat_u not in calls:
        return False, "no call to QString::fromUtf16 IAT slot"
    if iat_d not in calls:
        return False, "no call to ~QString IAT slot"
    lo = pe.get_offset_from_rva(lit)
    want = TEXT.encode("utf-16-le") + b"\x00\x00"
    if data[lo:lo + len(want)] != want:
        return False, "literal mismatch"
    # thunk = original prologue + jmp entry+5
    for s_off in range(0, len(body) - 16, 16):
        if body[s_off:s_off + 5] == ENTRY_BYTES and body[s_off + 5] == 0xE9:
            trva = sect.VirtualAddress + s_off
            dst = trva + 10 + struct.unpack("<i", body[s_off + 6:s_off + 10])[0]
            if dst != entry_rva + 5:
                return False, "thunk jmp target mismatch"
            return True, "ok"
    return False, "thunk missing"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--dll", required=True)
    ap.add_argument("--verify", action="store_true")
    ap.add_argument("--dry", action="store_true")
    ap.add_argument("--compare-only", action="store_true",
                    help="guard-only stub, no rewrite (crash bisect)")
    ap.add_argument("--single-only", action="store_true",
                    help="skip the 'A | B' composite (size >= 20)")
    ap.add_argument("--text", default=TEXT)
    ap.add_argument("--match", default=MATCH)
    a = ap.parse_args()
    set_text(a.text)
    set_match(a.match)

    if a.verify:
        ok, msg = verify_one(a.dll, a.single_only)
        print("%-70s %s %s" % (a.dll, "OK" if ok else "FAIL", msg))
        return 0 if ok else 1
    if a.dry:
        pe = pefile.PE(a.dll, fast_load=True)
        pe.parse_data_directories(directories=[pefile.DIRECTORY_ENTRY["IMAGE_DIRECTORY_ENTRY_EXPORT"],
                                               pefile.DIRECTORY_ENTRY["IMAGE_DIRECTORY_ENTRY_IMPORT"]])
        entry_rva = find_entry_rva(pe)
        last = pe.sections[-1]
        new_va = align(last.VirtualAddress + last.Misc_VirtualSize, SECT_ALIGN)
        stub, thunk, lit, thunk_rva, lit_rva, iat_u, iat_d = build_all(
            pe, new_va, entry_rva, not a.compare_only, a.single_only)
        print("entry=%#x stub=%#x thunk=%#x lit=%#x text=%r"
              % (entry_rva, new_va, thunk_rva, lit_rva, TEXT))
        print("iat fromUtf16=%#x  ~QString=%#x" % (iat_u, iat_d))
        md = Cs(CS_ARCH_X86, CS_MODE_64)
        for i in md.disasm(stub, new_va):
            print("  %#x  %-26s %s %s" % (i.address, i.bytes.hex(), i.mnemonic, i.op_str))
        print("--- thunk @ %#x ---" % thunk_rva)
        for i in md.disasm(thunk, thunk_rva):
            print("  %#x  %-26s %s %s" % (i.address, i.bytes.hex(), i.mnemonic, i.op_str))
        print("--- literal @ %#x %r ---" % (lit_rva, lit))
        return 0
    return 0 if apply_one(a.dll, not a.compare_only, a.single_only) else 1


if __name__ == "__main__":
    sys.exit(main())
