# -*- coding: utf-8 -*-
"""cc_effect_backup.py - mirror Cache\\effect ra ngoài để chống mất khi Clear cache.

Vì sao có tool này: bấm "Clear cache" trong Settings (hoặc app tự dọn) xoá sạch
`User Data\\Cache\\effect`. Đo thật 2026-11-08: vừa tải 4.754 gói (2,1 GB) xong,
cache bị dọn còn 12 thư mục / 89 MB. Tải lại mất ~20 phút.

Cách dùng:
    python cc_effect_backup.py --status
    python cc_effect_backup.py --backup
    python cc_effect_backup.py --restore

Backup mặc định: D:\\manixmuse\\capcut_effect_backup (đổi bằng --dest).
Dùng robocopy /E /XO: chỉ copy file mới hơn, chạy lại nhiều lần vẫn nhanh.
"""
from __future__ import annotations

import argparse
import os
import subprocess
import sys

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

SRC = os.path.join(os.environ["LOCALAPPDATA"], "CapCut", "User Data",
                   "Cache", "effect")
DEST = r"D:\manixmuse\capcut_effect_backup"


def stats(root: str) -> tuple[int, int]:
    n = 0
    size = 0
    if not os.path.isdir(root):
        return 0, 0
    for name in os.listdir(root):
        p = os.path.join(root, name)
        if not os.path.isdir(p):
            continue
        n += 1
        for r, _d, fs in os.walk(p):
            for f in fs:
                try:
                    size += os.path.getsize(os.path.join(r, f))
                except OSError:
                    pass
    return n, size


def robocopy(src: str, dst: str) -> int:
    os.makedirs(dst, exist_ok=True)
    cmd = ["robocopy", src, dst, "/E", "/XO", "/R:1", "/W:1",
           "/NFL", "/NDL", "/NJH", "/NJS", "/NP"]
    rc = subprocess.call(cmd)
    # robocopy: 0-7 = success-ish, >=8 = error
    return 0 if rc < 8 else rc


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--src", default=SRC)
    ap.add_argument("--dest", default=DEST)
    ap.add_argument("--backup", action="store_true")
    ap.add_argument("--restore", action="store_true")
    ap.add_argument("--status", action="store_true")
    a = ap.parse_args()

    sn, ss = stats(a.src)
    dn, ds = stats(a.dest)
    print("cache : %s" % a.src)
    print("        %d dirs  %.1f MB" % (sn, ss / 1048576))
    print("backup: %s" % a.dest)
    print("        %d dirs  %.1f MB" % (dn, ds / 1048576))

    if a.status or not (a.backup or a.restore):
        if dn > sn:
            print("! backup nhieu hon cache - co the cache vua bi don, chay --restore")
        return 0

    if not os.path.isdir(a.src):
        sys.exit("khong thay cache dir: %s" % a.src)

    if a.backup:
        print("\nbackup (chi copy file moi hon)...")
        rc = robocopy(a.src, a.dest)
        n, s = stats(a.dest)
        print("done rc=%s -> %d dirs %.1f MB" % (rc, n, s / 1048576))
        return rc

    print("\nrestore (chi copy file moi hon)...")
    if not os.path.isdir(a.dest):
        sys.exit("khong thay backup: %s" % a.dest)
    rc = robocopy(a.dest, a.src)
    n, s = stats(a.src)
    print("done rc=%s -> %d dirs %.1f MB" % (rc, n, s / 1048576))
    return rc


if __name__ == "__main__":
    raise SystemExit(main())
