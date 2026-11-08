"""Apply / verify / restore the CapCut static byte patches (in place).

Usage
-----
    python cc_patch.py spec_all.json --app "D:\\manixmuse\\capcut_free" --verify
    python cc_patch.py spec_all.json --app ... --dry
    python cc_patch.py spec_all.json --app ... --kill          # stop CapCut first
    python cc_patch.py spec_all.json --app ... --restore       # undo from backups
    python cc_patch.py spec_all.json --app ... --backup-dir D:\\manixmuse\\capcut_backup

Spec format (new)
-----------------
{
  "app": "Apps/9.7.1.4203",
  "files": {
    "videoeditor.dll": [["0x163cda0", "c3", "note"], ...],
    "VECreator.dll":   [["0x4f86880", "32c0c3", "note"]]
  }
}

Legacy format (flat dict: "<path>": [[rva, hex, note], ...]) is still accepted.
Relative paths resolve against --app (default: cwd).

Writing rules learned the hard way
----------------------------------
* CapCut keeps the DLL mapped: open(path, 'wb') raises OSError 22 and leaves a
  0-byte file; os.replace(tmp, path) raises [WinError 5] Access is denied.
* So: stop every CapCut process, write "<file>.new", then os.replace with
  retries, then fall back to shutil.copyfile (which does succeed).
* Backups go OUTSIDE the shipped tree by default (sibling "capcut_backup"),
  otherwise the .capcut_orig files end up inside the portable zip.
"""
import json
import os
import shutil
import subprocess
import sys
import time

import pefile


def rva2off(pe, rva):
    for s in pe.sections:
        va = s.VirtualAddress
        vs = max(s.Misc_VirtualSize, s.SizeOfRawData)
        if va <= rva < va + vs:
            return s.PointerToRawData + (rva - va)
    return None


def kill_capcut():
    ps = ("Get-Process CapCut,CapCut-DiffUpgrade,VEDetector -ErrorAction SilentlyContinue "
          "| Stop-Process -Force -ErrorAction SilentlyContinue")
    subprocess.run(["powershell", "-NoProfile", "-Command", ps], capture_output=True)
    time.sleep(2.0)


def write_patched(path, data):
    tmp = path + ".new"
    with open(tmp, "wb") as f:
        f.write(data)
        f.flush()
        os.fsync(f.fileno())
    for attempt in range(10):
        try:
            os.replace(tmp, path)
            return True
        except OSError as e:
            print(f"  replace retry {attempt}: {e}")
            time.sleep(1.5)
    # last resort: plain copy succeeds even when the file is mapped
    shutil.copyfile(tmp, path)
    os.remove(tmp)
    return True


def rva2off_secs(secs, rva):
    for va, vs, praw in secs:
        if va <= rva < va + vs:
            return praw + (rva - va)
    return None


def patch_file(path, patches, backup_dir, dry=False, verify=False):
    pe = pefile.PE(path, fast_load=True)
    # pefile mmaps the file. Keep it open and os.replace() fails with WinError 5
    # and open(path,'wb') with EINVAL - the same symptom as a running process.
    secs = [(s.VirtualAddress, max(s.Misc_VirtualSize, s.SizeOfRawData),
             s.PointerToRawData) for s in pe.sections]
    data = bytearray(pe.__data__)
    pe.close()
    bad = 0
    for rva, hexbytes, note in patches:
        if isinstance(rva, str):
            rva = int(rva, 0)
        off = rva2off_secs(secs, rva)
        if off is None:
            print(f"  !! RVA {rva:#x} not in any section  ({note})")
            bad += 1
            continue
        new = bytes.fromhex(hexbytes)
        cur = bytes(data[off:off + len(new)])
        state = "OK     " if cur == new else "PENDING"
        print(f"  [{state}] RVA {rva:#010x}: {cur.hex()} -> {new.hex()}   ({note})")
        if cur != new:
            if verify:
                bad += 1
            elif not dry:
                data[off:off + len(new)] = new

    if verify or dry:
        return bad == 0
    if bad:
        print("  !! spec does not fit this build - nothing written")
        return False

    os.makedirs(backup_dir, exist_ok=True)
    bak = os.path.join(backup_dir, os.path.basename(path) + ".capcut_orig")
    if not os.path.exists(bak):
        shutil.copy2(path, bak)
        print(f"  backup -> {bak}")
    write_patched(path, data)
    print("  written.")
    return True


def restore_file(path, backup_dir):
    bak = os.path.join(backup_dir, os.path.basename(path) + ".capcut_orig")
    if not os.path.exists(bak):
        print(f"  !! no backup for {path}")
        return False
    shutil.copyfile(bak, path)
    print(f"  restored from {bak}")
    return True


def resolve(base, rel):
    return rel if os.path.isabs(rel) else os.path.normpath(os.path.join(base, rel))


def main(argv):
    if len(argv) < 2:
        print(__doc__)
        return 2
    spec_path = argv[1]
    dry = "--dry" in argv
    verify = "--verify" in argv
    restore = "--restore" in argv

    def opt(name):
        return argv[argv.index(name) + 1] if name in argv else None

    spec = json.load(open(spec_path, encoding="utf-8"))
    base = os.path.abspath(opt("--app") or os.getcwd())
    sub = ""
    if isinstance(spec, dict) and "files" in spec:
        sub = spec.get("app", "")
        base = os.path.join(base, sub) if sub else base
        files = spec["files"]
    else:
        files = spec

    # backups must sit OUTSIDE the shipped tree: capcut_free/Apps/<ver> -> capcut_free/../
    root = base
    for _ in [p for p in sub.replace("\\", "/").split("/") if p]:
        root = os.path.dirname(root)
    backup_dir = os.path.abspath(
        opt("--backup-dir") or os.path.join(root, "..", "capcut_backup"))

    if "--kill" in argv:
        print("== stopping CapCut")
        kill_capcut()

    all_ok = True
    for rel, patches in files.items():
        path = resolve(base, rel)
        print(f"== {path}")
        if not os.path.exists(path):
            print("  !! file not found (wrong --app?)")
            all_ok = False
            continue
        if restore:
            all_ok = restore_file(path, backup_dir) and all_ok
            continue
        plist = [(p[0], p[1], p[2] if len(p) > 2 else "") for p in patches]
        all_ok = patch_file(path, plist, backup_dir, dry=dry, verify=verify) and all_ok

    print("\nRESULT:", "ALL OK" if all_ok else "FAILED")
    return 0 if all_ok else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
