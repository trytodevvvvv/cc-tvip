r"""Relabel CapCut UI strings stored in Resources/po/*.po (in place).

The home "Join Pro" pill is NOT drawn from any string in VECreator.dll - it is
rendered from the QML binding `text: viewModel.unLoginBtnText`, which resolves
`i18n.tr("join_pro")` through the .po catalogue shipped next to the binaries.
Byte-patching the DLL (49 x "Join Pro" pool, the compressed QML blob, the i18n
pool at 0xa1d2258) never changed the pill; only the .po entry did.

Why msgid "join_pro" and not the QML blob
-----------------------------------------
* `dump_blobs()` on VECreator.dll yields 1401 zlib QML blobs; only
  b_0949f290.qml contains `vipInfoArea` / `background_pro_152X22`, but that
  component is the profile-card popup, not the sidebar pill, and rewriting its
  `text:` binding had zero UI effect.
* The pill's siblings ("Professional video editor", "Get CapCut Pro",
  "Invite friends") exist as msgstr values in en.po, and the QML only carries
  the keys.
* Proven by patching msgstr for msgid "join_pro" -> "Ultra Max Pro" and
  screenshotting the pill.

Usage
-----
    python cc_label.py --app "D:\\manixmuse\\capcut_free" --dry
    python cc_label.py --app "D:\\manixmuse\\capcut_free" --apply
    python cc_label.py --app "D:\\manixmuse\\capcut_free" --verify
    python cc_label.py --app "D:\\manixmuse\\capcut_free" --restore

Defaults to --text "Ultra Max Pro". --only en,vi-VN limits which catalogues are
touched (default: every *.po, so the label survives a language switch).

Notes
-----
* Files are rewritten as UTF-8 with the original bytes preserved outside the
  single msgstr value, so CRLF and BOM survive.
* CapCut reads the catalogues at startup; a running instance keeps the old text
  until it restarts.
* Backups go OUTSIDE the shipped tree (default `<app_root>\..\capcut_backup\po\<version>\`),
  same rule as cc_patch.py - a .bak left in Resources\po would be packed into the zip.  `--restore` copies them back.
"""
import argparse
import glob
import os
import re
import shutil
import sys

MSGID = "join_pro"
DEFAULT_TEXT = "Ultra Max Pro"
BLOCK = re.compile(r'(^msgid\s+"' + re.escape(MSGID) + r'"\s*\r?\nmsgstr\s+)"([^"]*)"', re.M)


def catalogues(app_root, only=None):
    pats = [
        os.path.join(app_root, "Apps", "*", "Resources", "po", "*.po"),
        os.path.join(app_root, "Apps", "Apps", "*", "Resources", "po", "*.po"),
    ]
    out = []
    for p in pats:
        out.extend(glob.glob(p))
    if only:
        keep = {x.strip().lower() for x in only.split(",") if x.strip()}
        out = [p for p in out if os.path.splitext(os.path.basename(p))[0].lower() in keep]
    return sorted(set(out))


def read_text(path):
    raw = open(path, "rb").read()
    return raw, raw.decode("utf-8")


def do_file(path, text, mode, backup_dir):
    raw, txt = read_text(path)
    m = BLOCK.search(txt)
    if not m:
        return "MISS", "no msgid \"%s\"" % MSGID
    cur = m.group(2)

    if mode == "verify":
        return ("OK" if cur == text else "PENDING"), "%r (want %r)" % (cur, text)

    # backups live OUTSIDE the shipped tree, like cc_patch.py: a .bak inside
    # Resources\po would be packed into the portable zip.
    ver = os.path.basename(os.path.dirname(os.path.dirname(os.path.abspath(path))))
    bak = os.path.join(backup_dir, ver, os.path.basename(path))

    if mode == "restore":
        if not os.path.exists(bak):
            return "MISS", "no backup at " + bak
        shutil.copy2(bak, path)
        return "RESTORED", "from " + bak

    if cur == text:
        return "OK", "already %r" % cur

    if mode == "dry":
        return "WOULD", "%r -> %r" % (cur, text)

    os.makedirs(os.path.dirname(bak), exist_ok=True)
    if not os.path.exists(bak):
        shutil.copy2(path, bak)
    new = txt[:m.start()] + m.group(1) + '"' + text + '"' + txt[m.end():]
    with open(path, "wb") as f:
        f.write(new.encode("utf-8"))
        f.flush()
        os.fsync(f.fileno())
    return "WROTE", "%r -> %r" % (cur, text)


def main(argv):
    # po files are full of non-ASCII; cp1252 consoles explode on print()
    try:
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    except Exception:
        pass
    ap = argparse.ArgumentParser(add_help=True)
    ap.add_argument("--app", required=True, help="CapCut root, e.g. D:\\manixmuse\\capcut_free")
    ap.add_argument("--text", default=DEFAULT_TEXT)
    ap.add_argument("--only", default=None, help="comma list, e.g. en,vi-VN")
    ap.add_argument("--backup-dir", default=None, help="default: <app_root>\\..\\capcut_backup\\po")
    g = ap.add_mutually_exclusive_group()
    g.add_argument("--apply", action="store_true")
    g.add_argument("--dry", action="store_true")
    g.add_argument("--verify", action="store_true")
    g.add_argument("--restore", action="store_true")
    a = ap.parse_args(argv[1:])

    mode = "apply" if a.apply else "restore" if a.restore else "verify" if a.verify else "dry"
    backup_dir = a.backup_dir or os.path.join(
        os.path.dirname(os.path.abspath(a.app)), "capcut_backup", "po")
    files = catalogues(a.app, a.only)
    if not files:
        print("!! no .po found under", a.app)
        return 2

    bad = 0
    for p in files:
        st, info = do_file(p, a.text, mode, backup_dir)
        if st in ("MISS", "PENDING"):
            bad += 1
        print("%-9s %-60s %s" % (st, os.path.basename(p), info))

    ok = bad == 0
    print("\nRESULT:", "ALL OK" if ok else "FAILED (%d)" % bad)
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
