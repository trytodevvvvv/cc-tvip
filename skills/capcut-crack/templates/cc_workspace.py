# -*- coding: utf-8 -*-
"""cc_workspace.py - soi & tai tao cac artifact trong workspace D:\\manixmuse.

Muc dich: moi thu trong workspace deu phai tai tao duoc tu skill + cache/zip.
Tool nay in bang "cai gi, bao nhieu MB, xoa duoc khong, tao lai bang lenh nao"
va co the goi thang lenh tai tao.

    python cc_workspace.py --status
    python cc_workspace.py --restore effect-backup
    python cc_workspace.py --restore recon
    python cc_workspace.py --restore skills-repo

Nguyen tac: KHONG xoa ho. Chi khi ban tu xoa / --clean-safe (chi xoa log rac).
"""
from __future__ import annotations

import argparse
import os
import subprocess
import sys

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

WS = r"D:\manixmuse"
SKILL = os.path.join(os.path.expanduser("~"), ".config", "opencode", "skills",
                     "capcut-crack", "templates")
CACHE = os.path.join(os.environ["LOCALAPPDATA"], "CapCut", "User Data", "Cache")
PY = r"D:\python\python.exe"

ITEMS = [
    # key, path, delete-safety, note
    ("zip", os.path.join(WS, "CapCut_9.7.1.4203_portable.zip"), "KEEP",
     "thanh pham giao; tao lai: capcut-pack\\pack.ps1 -Root capcut_free"),
    ("effect-backup", os.path.join(WS, "capcut_effect_backup"), "SAFE",
     "mirror cache effect; tao lai: cc_effect_backup.py --backup (can cache live)"),
    ("recon", os.path.join(WS, "capcut_recon"), "SAFE",
     "bao cao recon; tao lai: cc_panel_audit.py --json ... + cc_export_check.py"),
    ("ressdk-backup", os.path.join(WS, "_backup_ressdk_db_20261108"), "KEEP",
     "ban sao catalog rp.db - KHONG tai tao offline duoc; mat la mat 20k effect id"),
    ("app-tree", os.path.join(WS, "capcut_free"), "CAUTION",
     "cay portable dang patch; tao lai: giai nen zip hoac capcut-pack"),
    ("dll-backup-1", os.path.join(WS, "capcut_backup"), "CAUTION",
     "DLL goc ban portable; chi can cho cc_patch.py --restore"),
    ("dll-backup-2", os.path.join(WS, "capcut_backup_localappdata"), "CAUTION",
     "DLL goc ban cai; chi can cho --restore"),
    ("skills", os.path.join(WS, "skills"), "KEEP",
     "mirror skill trong repo; dong bo: scripts\\sync_skills.ps1 -Push"),
    ("live-cache", os.path.join(CACHE, "effect"), "NEVER",
     "cache effect app dang dung; xoa la project mat effect, phai tai lai"),
    ("live-db", os.path.join(CACHE, "ressdk_db"), "NEVER",
     "catalog + http_cache; xoa la panel khong render duoc"),
]

RESTORE = {
    "effect-backup": [PY, os.path.join(SKILL, "cc_effect_backup.py"), "--backup"],
    "effect-full": [PY, os.path.join(SKILL, "cc_effect_fetch.py"), "--all",
                    "--jobs", "8", "--max-mb", "2500"],
    "recon": [PY, os.path.join(SKILL, "cc_panel_audit.py"), "--json",
              os.path.join(WS, "capcut_recon", "panel_inventory.json")],
    "skills-repo": ["powershell", "-NoProfile", "-ExecutionPolicy", "Bypass",
                    "-File", os.path.join(WS, "scripts", "sync_skills.ps1"),
                    "-Push"],
}


def size_mb(p: str) -> int | None:
    if not os.path.exists(p):
        return None
    if os.path.isfile(p):
        return int(os.path.getsize(p) / 1048576)
    total = 0
    for r, _d, fs in os.walk(p):
        for f in fs:
            try:
                total += os.path.getsize(os.path.join(r, f))
            except OSError:
                pass
    return int(total / 1048576)


def status() -> int:
    print("%-14s %8s  %-7s %s" % ("item", "MB", "xoa?", "ghi chu"))
    print("-" * 110)
    for key, path, verdict, note in ITEMS:
        mb = size_mb(path)
        print("%-14s %8s  %-7s %s" % (
            key, "-" if mb is None else mb, verdict, note))
    print()
    print("SAFE    = xoa khong anh huong app, tao lai duoc")
    print("CAUTION = xoa duoc nhung mat kha nang restore / phai tai lai")
    print("KEEP    = nen giu (zip giao hang, backup catalog)")
    print("NEVER   = tuyet doi khong xoa (cache live)")
    return 0


def restore(name: str) -> int:
    cmd = RESTORE.get(name)
    if not cmd:
        sys.exit("khong biet tai tao '%s'. Co: %s" % (name, ", ".join(RESTORE)))
    print("chay:", " ".join(cmd))
    return subprocess.call(cmd)


def clean_safe() -> int:
    """Chi xoa log rac trong workspace, khong dung artifact."""
    n = 0
    freed = 0
    for r, _d, fs in os.walk(WS):
        if os.sep + ".git" in r:
            continue
        for f in fs:
            if f.endswith((".log", ".tmp", ".new", ".dmp")):
                p = os.path.join(r, f)
                try:
                    freed += os.path.getsize(p)
                    os.remove(p)
                    n += 1
                except OSError:
                    pass
    print("xoa %d file rac, giai phong %.1f MB" % (n, freed / 1048576))
    return 0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--status", action="store_true")
    ap.add_argument("--restore", metavar="NAME")
    ap.add_argument("--clean-safe", action="store_true")
    a = ap.parse_args()
    if a.restore:
        return restore(a.restore)
    if a.clean_safe:
        return clean_safe()
    return status()


if __name__ == "__main__":
    raise SystemExit(main())
