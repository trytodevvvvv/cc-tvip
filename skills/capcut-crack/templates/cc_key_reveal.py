# -*- coding: utf-8 -*-
"""cc_key_reveal.py - tam thoi lam lo JSON dau vao cua http_cache key (res_pool).

Muc dich: app tinh key = path + "_" + MD5(JSON) + "__capcutpc_0<suffix>".
Muon biet JSON that (de forge row), patch 1 call site de key chua JSON thay vi
MD5; app ghi JSON vao http_cache.url khi request thanh cong; doc ra roi restore.

    python cc_key_reveal.py --status
    python cc_key_reveal.py --apply       # phai tat CapCut truoc
    python cc_key_reveal.py --restore

Chi ap dung cho build 9.7.1.4203, res_pool.dll md5 84598e21e2a523ad31239c0c93d57483.
Build khac: tim lai call site bang cach xref toi ham bam, xem references/cache-key.md.

Sau khi harvest, LUON --restore. Script tu backup .bak_keyreveal va tu choi
--apply neu byte khong khop (tranh patch nham build).
"""
from __future__ import annotations

import argparse
import hashlib
import os
import shutil
import struct
import sys

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

BASE = 0x180000000
TEXT_RAW = 0x400
TEXT_VA = 0x180001000
CALLSITE = 0x1802753FF          # call FUN_180446470 (hash json -> hex)
HASH = 0x180446470
ASSIGN = 0x18000E150            # std::string::assign(char const*, size_t)
STUB = 0x18060A5C7              # 57 byte zero cuoi .text, PAGE_EXECUTE_READ
STUB_ROOM = 57
KNOWN_MD5 = "84598e21e2a523ad31239c0c93d57483"


def foff(va: int) -> int:
    return TEXT_RAW + (va - TEXT_VA)


def build_stub() -> bytes:
    b = bytearray()
    b += bytes.fromhex("48c70100000000")      # mov qword [rcx],0
    b += bytes.fromhex("48c7411000000000")    # mov qword [rcx+0x10],0
    b += bytes.fromhex("48c741180f000000")    # mov qword [rcx+0x18],0xf
    b += bytes.fromhex("4883ec28")            # sub rsp,0x28
    b += bytes.fromhex("488b4210")            # mov rax,[rdx+0x10]  (size)
    b += bytes.fromhex("4989c0")              # mov r8,rax
    b += bytes.fromhex("488b02")              # mov rax,[rdx]      (data)
    b += bytes.fromhex("488bd0")              # mov rdx,rax
    co = len(b)
    b += b"\xe8" + struct.pack("<i", ASSIGN - (STUB + co + 5))
    b += bytes.fromhex("4883c428")            # add rsp,0x28
    b += b"\xc3"                              # ret
    # KHONG duoc them "mov rax,rcx": assign clobber RCX -> caller deref rac.
    return bytes(b)


ORIG_CALL = b"\xe8" + struct.pack("<i", HASH - (CALLSITE + 5))


def patched_call() -> bytes:
    return b"\xe8" + struct.pack("<i", STUB - (CALLSITE + 5))


def state(path: str) -> str:
    d = open(path, "rb").read()
    call = d[foff(CALLSITE):foff(CALLSITE) + 5]
    stub = d[foff(STUB):foff(STUB) + STUB_ROOM]
    if call == ORIG_CALL and set(stub) == {0}:
        return "clean"
    if call == patched_call():
        return "reveal"
    return "unknown(call=%s)" % call.hex()


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--app", default=r"D:\manixmuse\capcut_free\Apps\9.7.1.4203")
    ap.add_argument("--status", action="store_true")
    ap.add_argument("--apply", action="store_true")
    ap.add_argument("--restore", action="store_true")
    a = ap.parse_args()

    path = os.path.join(a.app, "res_pool.dll")
    if not os.path.isfile(path):
        sys.exit("khong thay %s" % path)
    bak = path + ".bak_keyreveal"
    md5 = hashlib.md5(open(path, "rb").read()).hexdigest()

    print("file :", path)
    print("md5  :", md5)
    print("state:", state(path))
    if a.status or not (a.apply or a.restore):
        if md5 != KNOWN_MD5 and state(path) == "clean":
            print("! md5 khac build da do (84598e21...) - kiem tra lai RVA truoc khi --apply")
        return 0

    locked = False
    try:
        with open(path, "r+b"):
            pass
    except OSError:
        locked = True
    if locked:
        sys.exit("res_pool.dll dang bi khoa - tat CapCut truoc")

    if a.restore:
        if os.path.exists(bak):
            shutil.copy2(bak, path)
            os.remove(bak)
            print("restored tu backup, md5:", hashlib.md5(open(path, "rb").read()).hexdigest())
        else:
            d = bytearray(open(path, "rb").read())
            d[foff(CALLSITE):foff(CALLSITE) + 5] = ORIG_CALL
            d[foff(STUB):foff(STUB) + STUB_ROOM] = b"\x00" * STUB_ROOM
            open(path, "wb").write(d)
            print("reverted bang byte goc, md5:", hashlib.md5(bytes(d)).hexdigest())
        return 0

    # --apply
    d = bytearray(open(path, "rb").read())
    if d[foff(CALLSITE):foff(CALLSITE) + 5] != ORIG_CALL:
        sys.exit("call site khong khop build nay - dung lai")
    if set(d[foff(STUB):foff(STUB) + STUB_ROOM]) != {0}:
        sys.exit("vung stub khong con zero (co the da patch) - dung lai")
    stub = build_stub()
    if len(stub) > STUB_ROOM:
        sys.exit("stub qua dai")
    if not os.path.exists(bak):
        shutil.copy2(path, bak)
    d[foff(STUB):foff(STUB) + len(stub)] = stub
    d[foff(CALLSITE):foff(CALLSITE) + 5] = patched_call()
    open(path, "wb").write(d)
    print("applied, md5:", hashlib.md5(bytes(d)).hexdigest())
    print("mo app, bam vai panel, roi doc http_cache.url LIKE '%{%'")
    print("xong nho: cc_key_reveal.py --restore")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
