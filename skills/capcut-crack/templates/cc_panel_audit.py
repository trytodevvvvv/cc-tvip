# -*- coding: utf-8 -*-
"""cc_panel_audit.py - audit the CapCut res_pool panel cache (rp.db / http_cache).

Reads every ressdk_db/*/rp.db, walks `http_cache` rows whose url is a
panel-info request, and reports what the UI can actually render offline:

  * panel key suffix  (get_all_resource / get_resource1 / ...)
  * categories exposed by the panel body
  * total effect items, how many carry a non-empty item_urls
  * how many of those effect ids already exist as extracted packages
    under User Data/Cache/effect/<id>/

No network. Read-only on the DBs (mode=ro). Writes a JSON inventory if
--json <path> is given.

Usage:
  cc_panel_audit.py                      # console report
  cc_panel_audit.py --json out.json      # + machine-readable inventory
  cc_panel_audit.py --panel-key 37A8D0D36960922767D6E5EAC892DCFB
  cc_panel_audit.py --effects            # only the effect id coverage section
"""
from __future__ import annotations

import argparse
import json
import os
import re
import sqlite3
import sys
from collections import defaultdict

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

KEY_RE = re.compile(r"get_panel_info_([0-9A-Fa-f]{32})_(.*)$")


def cache_root() -> str:
    return os.path.join(os.environ["LOCALAPPDATA"], "CapCut", "User Data", "Cache")


def db_paths() -> list[str]:
    root = os.path.join(cache_root(), "ressdk_db")
    out = []
    if not os.path.isdir(root):
        return out
    for name in sorted(os.listdir(root)):
        p = os.path.join(root, name, "rp.db")
        if os.path.isfile(p):
            out.append(p)
    return out


def on_disk_packages() -> set[str]:
    """Directory names under Cache/effect are the extracted effect packages."""
    d = os.path.join(cache_root(), "effect")
    if not os.path.isdir(d):
        return set()
    return {n for n in os.listdir(d) if os.path.isdir(os.path.join(d, n))}


def walk_effect_items(body: dict):
    """Yield every effect item dict found in a panel-info response body."""
    data = body.get("data") or {}
    # shape A: category_resources -> <cat_id> -> effect_item_list
    for cat in (data.get("category_resources") or {}).values():
        if not isinstance(cat, dict):
            continue
        for it in cat.get("effect_item_list") or []:
            if isinstance(it, dict):
                yield it
        for it in cat.get("specific_item_list") or []:
            if isinstance(it, dict):
                yield it
    # shape B: categories -> [*].effects / .effect_item_list
    for c in data.get("categories") or []:
        if not isinstance(c, dict):
            continue
        for k in ("effects", "effect_item_list", "resources"):
            for it in c.get(k) or []:
                if isinstance(it, dict):
                    yield it


def item_ids(item: dict) -> tuple[str, str, bool, bool]:
    """(effect_id, id, has_item_urls, is_vip) for one panel item."""
    attr = item.get("common_attr") if isinstance(item.get("common_attr"), dict) else item
    eid = str(attr.get("effect_id") or attr.get("id") or "")
    rid = str(attr.get("id") or "")
    urls = attr.get("item_urls")
    has_urls = bool(urls)
    vip = bool(attr.get("is_vip") or attr.get("vip") or attr.get("is_commercial"))
    return eid, rid, has_urls, vip


def audit_panel(url: str, body: dict) -> dict:
    m = KEY_RE.search(url)
    data = body.get("data") or {}
    cats = data.get("categories") or []
    cat_keys = []
    for c in cats:
        if isinstance(c, dict):
            cat_keys.append(c.get("category_key") or c.get("category_name") or "?")
    ids: set[str] = set()
    with_urls = 0
    vip = 0
    total = 0
    for it in walk_effect_items(body):
        eid, rid, has_urls, is_vip = item_ids(it)
        total += 1
        key = eid or rid
        if key:
            ids.add(key)
        if has_urls:
            with_urls += 1
        if is_vip:
            vip += 1
    return {
        "url": url,
        "token": m.group(1).upper() if m else None,
        "suffix": m.group(2) if m else url.rsplit("/", 1)[-1],
        "ret": body.get("ret"),
        "errmsg": body.get("errmsg"),
        "categories": cat_keys,
        "n_categories": len(cat_keys),
        "n_items": total,
        "n_items_with_urls": with_urls,
        "n_vip": vip,
        "effect_ids": ids,
        "bytes": None,
    }


def load_rows(panel_filter: str | None):
    rows = []
    for p in db_paths():
        try:
            con = sqlite3.connect("file:%s?mode=ro" % p.replace("\\", "/"), uri=True)
        except sqlite3.Error as e:
            print("  ! cannot open %s: %s" % (p, e), file=sys.stderr)
            continue
        try:
            sql = ("select url, response_body, length(response_body) from http_cache "
                   "where url like '%/panel/get_panel_info%'")
            for url, body, n in con.execute(sql):
                if panel_filter and panel_filter.upper() not in url.upper():
                    continue
                rows.append((p, url, body, n))
        except sqlite3.Error as e:
            print("  ! %s: %s" % (p, e), file=sys.stderr)
        finally:
            con.close()
    return rows


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--json", metavar="PATH")
    ap.add_argument("--panel-key", metavar="SUBSTR", help="filter by key substring")
    ap.add_argument("--effects", action="store_true", help="print only id coverage")
    args = ap.parse_args()

    rows = load_rows(args.panel_key)
    if not rows:
        print("No panel-info rows found in ressdk_db/*/rp.db")
        return 2

    packages = on_disk_packages()
    panels = []
    all_ids: set[str] = set()
    all_url_ids: set[str] = set()
    per_db = defaultdict(int)

    for path, url, body, n in rows:
        try:
            j = json.loads(body)
        except Exception:
            print("  ! unparsable body  %s  (%d B)" % (url[:80], n))
            continue
        info = audit_panel(url, j)
        info["bytes"] = n
        info["db"] = os.path.basename(os.path.dirname(path))
        panels.append(info)
        per_db[info["db"]] += 1
        all_ids |= info["effect_ids"]
        if info["n_items_with_urls"]:
            all_url_ids |= info["effect_ids"]

    panels.sort(key=lambda x: (-x["bytes"], x["suffix"]))

    if not args.effects:
        print("ressdk_db panel-info cache")
        print("  db files : %d" % len(db_paths()))
        print("  rows     : %d" % len(panels))
        print("  dbs      : %s" % ", ".join("%s=%d" % kv for kv in sorted(per_db.items())))
        print()
        print("%-12s %-42s %6s %4s %7s %5s %4s %9s" %
              ("token", "suffix", "ret", "cats", "items", "urls", "vip", "MB"))
        for p in panels:
            print("%-12s %-42s %6s %4d %7d %5d %4d %9.2f" % (
                (p["token"] or "-")[:12],
                p["suffix"][:42],
                str(p["ret"]),
                p["n_categories"],
                p["n_items"],
                p["n_items_with_urls"],
                p["n_vip"],
                (p["bytes"] or 0) / 1048576.0,
            ))
        print()

    present = all_ids & packages
    missing = all_ids - packages
    print("effect id coverage (unique ids seen in every cached panel body)")
    print("  unique ids        : %d" % len(all_ids))
    print("  with item_urls    : %d" % len(all_url_ids))
    print("  extracted on disk : %d" % len(present))
    print("  not extracted     : %d" % len(missing))
    if missing:
        print("  first 20 missing  : %s" % ", ".join(sorted(missing)[:20]))

    if args.json:
        out = {
            "db_files": db_paths(),
            "panels": [
                {k: (sorted(v) if isinstance(v, set) else v) for k, v in p.items()}
                for p in panels
            ],
            "coverage": {
                "unique_ids": sorted(all_ids),
                "with_item_urls": sorted(all_url_ids),
                "extracted": sorted(present),
                "not_extracted": sorted(missing),
            },
        }
        with open(args.json, "w", encoding="utf-8") as fh:
            json.dump(out, fh, ensure_ascii=False, indent=1)
        print("\nwrote %s" % args.json)

    return 0 if not missing else 1


if __name__ == "__main__":
    raise SystemExit(main())
