"""cc_effect_fetch.py - tai va cai dat goi hieu ung CapCut truc tiep tu CDN.

Dung khi: app khong tai duoc goi nao do (thu muc Cache\\effect\\<id>\\ rong
hoac chi co _tmp_dtm), nhung catalog trong ressdk_db van co item_urls.

App KHONG chan gi ca - server tra 200, md5 khop. Chi la app khong dung
dung link. Tool nay lam thay viec do.

  python cc_effect_fetch.py --list            # liet ke goi dang thieu
  python cc_effect_fetch.py --all             # tai het goi dang thieu
  python cc_effect_fetch.py --id 7667916541094120712
  python cc_effect_fetch.py --id 123 --id 456
  python cc_effect_fetch.py --all --dry-run
  python cc_effect_fetch.py --panel 3DCBCC709250E5786F04C5D5D7959650 --limit 50
  python cc_effect_fetch.py --all --max-mb 3000   # dung khi da tai du 3 GB
"""
import os
import sys
import io
import json
import ssl
import time
import sqlite3
import zipfile
import hashlib
import argparse
import urllib.request
import urllib.error
import concurrent.futures as cf

UA = "CapCut/9.7.1"
CTX = ssl.create_default_context()


def paths():
    root = os.path.join(os.environ["LOCALAPPDATA"], "CapCut", "User Data", "Cache")
    return os.path.join(root, "ressdk_db"), os.path.join(root, "effect")


def _panel_token(url):
    import re
    m = re.search(r"get_panel_info_([0-9A-Fa-f]{32})_", url)
    return m.group(1).upper() if m else "?"


def load_catalog(db_dir):
    """tra ve (cat, panel_of): effect_id -> common_attr, effect_id -> panel token."""
    cat = {}
    panel_of = {}
    for db in sorted(os.listdir(db_dir)):
        p = os.path.join(db_dir, db, "rp.db")
        if not os.path.exists(p):
            continue
        try:
            con = sqlite3.connect("file:%s?mode=ro" % p.replace("\\", "/"), uri=True)
            rows = con.execute(
                "select url, response_body from http_cache where url like '%get_panel_info%'"
            ).fetchall()
            con.close()
        except Exception:
            continue
        for url, b in rows:
            if b is None:
                continue
            try:
                j = json.loads(b if isinstance(b, str) else b.decode("utf-8", "replace"))
            except Exception:
                continue
            if j.get("ret") != "0":
                continue
            tok = _panel_token(url)
            data = j.get("data") or {}
            for _cid, v in (data.get("category_resources") or {}).items():
                for it in (v.get("effect_item_list") or []):
                    ca = it.get("common_attr") or {}
                    eid = str(ca.get("effect_id") or "")
                    if eid:
                        if eid not in cat:
                            cat[eid] = ca
                        panel_of.setdefault(eid, tok)
    return cat, panel_of


def pkg_state(effect_dir, eid):
    """'ok' | 'missing' | 'partial' — dua tren config.json co that hay khong."""
    p = os.path.join(effect_dir, eid)
    if not os.path.isdir(p):
        return "missing", None
    for s in os.listdir(p):
        sp = os.path.join(p, s)
        if os.path.isdir(sp) and not s.startswith("_") and os.path.exists(
            os.path.join(sp, "config.json")
        ):
            return "ok", s
    return "partial", None


def fetch_one(eid, ca, effect_dir, dry_run=False, retries=2):
    url = None
    for u in (ca.get("item_urls") or []):
        if u:
            url = u
            break
    if not url:
        return eid, "no_url", 0
    want_md5 = (ca.get("md5") or "").strip()

    if dry_run:
        return eid, "would_fetch", 0

    last = None
    for attempt in range(retries + 1):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": UA})
            raw = urllib.request.urlopen(req, timeout=45, context=CTX).read()
            break
        except Exception as e:
            last = e
            raw = None
            if attempt < retries:
                time.sleep(1.5 * (attempt + 1))
    if raw is None:
        return eid, "http_fail: %s" % str(last)[:60], 0

    got = hashlib.md5(raw).hexdigest()
    if want_md5 and got != want_md5:
        return eid, "md5_mismatch %s!=%s" % (got[:8], want_md5[:8]), 0

    # Mot so entry catalog tro thang vao anh preview (jpeg/png/webp), khong phai
    # goi ZIP. Chun hat: 28/18.500 id dang 7340086* deu la jpeg 1920x1920.
    # Khong phai loi - bo qua, khong tao thu muc rac.
    head = raw[:12]
    if head[:3] == b"\xff\xd8\xff":
        return eid, "image_skip(jpeg)", len(raw)
    if head[:8] == b"\x89PNG\r\n\x1a\n":
        return eid, "image_skip(png)", len(raw)
    if head[:4] == b"RIFF" and head[8:12] == b"WEBP":
        return eid, "image_skip(webp)", len(raw)
    if head[:4] != b"PK\x03\x04":
        return eid, "not_zip(magic %s)" % head[:4].hex(), 0

    # extract into Cache\effect\<eid>\<md5>\
    parent = os.path.join(effect_dir, eid)
    dest = os.path.join(parent, want_md5 or got)
    os.makedirs(dest, exist_ok=True)
    try:
        zipfile.ZipFile(io.BytesIO(raw)).extractall(dest)
    except Exception as e:
        return eid, "unzip_fail: %s" % str(e)[:50], 0

    # drop dangling partial downloads left by the app
    for s in os.listdir(parent):
        fp = os.path.join(parent, s)
        if os.path.isfile(fp) and ("_tmp_dtm" in s or s.endswith("_tmp")):
            try:
                os.remove(fp)
            except OSError:
                pass
    return eid, "ok", len(raw)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--list", action="store_true", help="liet ke goi dang thieu")
    ap.add_argument("--all", action="store_true", help="tai het goi dang thieu")
    ap.add_argument("--id", action="append", default=[], help="chi dinh effect_id (lap lai duoc)")
    ap.add_argument("--panel", metavar="TOKEN",
                    help="chi lay effect thuoc panel token nay (khop dau chuoi, khong phan biet hoa thuong)")
    ap.add_argument("--limit", type=int, metavar="N", help="toi da N goi")
    ap.add_argument("--max-mb", type=float, metavar="MB", default=0.0,
                    help="dung khi da tai du MB (0 = khong gioi han)")
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--jobs", type=int, default=6)
    a = ap.parse_args()

    db_dir, effect_dir = paths()
    if not os.path.isdir(db_dir):
        print("khong thay %s" % db_dir, file=sys.stderr)
        raise SystemExit(1)

    cat, panel_of = load_catalog(db_dir)
    print("catalog: %d effect / %d panel" % (len(cat), len(set(panel_of.values()))))

    want_panel = (a.panel or "").strip().upper() or None
    if want_panel and not any(p.startswith(want_panel) for p in panel_of.values()):
        print("khong co panel token nao khop %r" % a.panel, file=sys.stderr)
        print("panel co san: %s" % ", ".join(sorted(set(panel_of.values()))[:8]) + " ...", file=sys.stderr)
        raise SystemExit(1)

    if a.id:
        targets = list(a.id)
    else:
        targets = []
        for eid, ca in cat.items():
            if not (ca.get("item_urls") or []):
                continue
            if want_panel and not panel_of.get(eid, "").startswith(want_panel):
                continue
            st, _ = pkg_state(effect_dir, eid)
            if st != "ok":
                targets.append(eid)

    if a.limit and a.limit > 0:
        targets = targets[:a.limit]

    if a.list:
        print("\n%-22s %-36s %-8s %-12s %s" % ("effect_id", "title", "state", "panel", "paid"))
        for eid in targets:
            ca = cat.get(eid, {})
            st, _ = pkg_state(effect_dir, eid)
            bi = (ca.get("business_info") or {}).get("json_str") or "{}"
            paid = "VIP" if '"is_vip":true' in bi else "free"
            print("%-22s %-36s %-8s %-12s %s" % (
                eid, (ca.get("title") or "")[:36], st,
                panel_of.get(eid, "-")[:12], paid))
        print("\ntong thieu: %d" % len(targets))
        return

    if not (a.all or a.id or want_panel or a.limit):
        ap.print_help()
        return

    budget = int(a.max_mb * 1048576) if a.max_mb and a.max_mb > 0 else 0
    pending = [e for e in targets if e in cat]
    print("se tai: %d goi%s" % (len(pending), "  [DRY RUN]" if a.dry_run else ""))
    if want_panel:
        print("panel  : %s" % want_panel)
    if budget:
        print("budget : %.2f MB" % a.max_mb)

    ok = bad = skipped = img = 0
    total_bytes = 0
    t0 = time.time()
    idx = 0
    futs = {}
    stop = False
    window = max(1, a.jobs) * 2

    with cf.ThreadPoolExecutor(max_workers=max(1, a.jobs)) as ex:
        def pump():
            nonlocal idx
            while idx < len(pending) and len(futs) < window:
                eid = pending[idx]
                idx += 1
                futs[ex.submit(fetch_one, eid, cat[eid], effect_dir, a.dry_run)] = eid

        pump()
        done = 0
        while futs:
            finished, _ = cf.wait(list(futs), return_when=cf.FIRST_COMPLETED)
            for f in finished:
                eid = futs.pop(f)
                eid, status, n = f.result()
                done += 1
                if status == "ok":
                    ok += 1
                    total_bytes += n
                    print("  [%d/%d] OK       %-20s %8.0f KB" % (
                        done, len(pending), eid, n / 1024))
                elif status == "would_fetch":
                    ok += 1
                    print("  [%d/%d] WOULD    %-20s" % (done, len(pending), eid))
                elif status.startswith("image_skip"):
                    img += 1
                    print("  [%d/%d] IMG      %-20s %s" % (
                        done, len(pending), eid, status))
                else:
                    bad += 1
                    print("  [%d/%d] FAIL     %-20s %s" % (done, len(pending), eid, status))

            if budget and total_bytes >= budget:
                stop = True
            if stop:
                skipped = (len(pending) - idx) + len(futs)
                for f in list(futs):
                    f.cancel()
                futs.clear()
                break
            pump()

    dt = time.time() - t0
    tail = "  SKIP=%d" % skipped if skipped else ""
    if img:
        tail += "  IMG=%d" % img
    print("\nOK=%d  FAIL=%d%s  %.1f MB  %.1fs" % (ok, bad, tail, total_bytes / 1e6, dt))
    if stop and skipped:
        print("dung vi vuot budget --max-mb %.2f" % a.max_mb)


if __name__ == "__main__":
    main()