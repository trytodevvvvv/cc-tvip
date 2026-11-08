# -*- coding: utf-8 -*-
"""cc_panel_forge.py - sinh key http_cache cho panel-info va chen body gia vao rp.db.

Cong thuc key (da verify 38/38 tren cache that):

    /artist/v1/panel/get_panel_info_<MD5>__capcutpc_0<suffix>

    <MD5>   = md5_hex_upper( nlohmann::json::dump(compact, key sort) )
    <suffix> phu thuoc shape request:
        A (panel info co ban)   -> ""
        B (get_all_resource)    -> "_get_all_resource_filter_paid_type_only_commercial0"

Shape A JSON:
    {"category_status":1,"full_count":false,"only_commercial":false,"panel":"<name>"}
    (+ "panel_source":"heycan"/"loki", + "enter_from":"..." khi co)

Shape B JSON:
    {"category_status":1,
     "filter_optional":{...},
     "full_count":false,
     "get_all_resource":true,
     "only_commercial":false,
     "pack_optional":{...},
     "panel":"<name>",
     "statistics_optional":{...}}

Dung:
    python cc_panel_forge.py --list
    python cc_panel_forge.py --panel filter --shape B --body body.json
    python cc_panel_forge.py --panel filter --shape B --clone-token 3DCBCC70...
    python cc_panel_forge.py --panel filter --shape B --body body.json --dry-run
    python cc_panel_forge.py --json-file req.json --body body.json   # JSON tuy y
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import sqlite3
import sys

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

PATH = "/artist/v1/panel/get_panel_info"
SUF_A = ""
SUF_B = "_get_all_resource_filter_paid_type_only_commercial0"
SUF_C = ("_get_resource1_get_res_category_count1_resource_count50"
         "_filter_paid_type_only_commercial0")

FILTER_OPT = {
    "filter_paid_type": [],
    "filter_uncommercial": False,
    "no_copyrighted": False,
    "no_tuchong_order": False,
    "only_enterprise_commercial": False,
}
PACK_OPT = {
    "fav_scene": None,
    "image_pack_param": {
        "icon_limit": {"dynamic_format": "awebp", "height": 0,
                       "static_format": "webp", "width": 0},
        "large_limit": None,
        "large_limits": None,
        "tab_icon_limit": None,
    },
    "large_image_formats": [],
    "need_collection_id": False,
    "need_contract": False,
    "need_favorite_info": True,
    "need_operation_tag": False,
    "need_parent_tag": False,
    "need_tag": False,
    "need_thumb": False,
    "only_commercial": False,
    "tag_one_level": None,
}
STAT_OPT = {"need_add_count": False, "need_favorite_count": False,
            "need_usage_count": False}


def db_dirs() -> list[str]:
    root = os.path.join(os.environ["LOCALAPPDATA"], "CapCut", "User Data", "Cache",
                        "ressdk_db")
    out = []
    for name in sorted(os.listdir(root)) if os.path.isdir(root) else []:
        p = os.path.join(root, name, "rp.db")
        if os.path.isfile(p):
            out.append(p)
    return out


def dump(obj) -> str:
    return json.dumps(obj, separators=(",", ":"), sort_keys=True,
                      ensure_ascii=False)


def shape_a(panel: str, panel_source: str | None = None,
            enter_from: str | None = None) -> dict:
    d = {"category_status": 1, "full_count": False, "only_commercial": False,
         "panel": panel}
    if panel_source:
        d["panel_source"] = panel_source
    if enter_from:
        d["enter_from"] = enter_from
    return d


def _pack(icon: int = 0) -> dict:
    d = json.loads(json.dumps(PACK_OPT))
    d["image_pack_param"]["icon_limit"]["width"] = icon
    d["image_pack_param"]["icon_limit"]["height"] = icon
    return d


def shape_b(panel: str, icon: int = 0) -> dict:
    return {
        "category_status": 1,
        "filter_optional": json.loads(json.dumps(FILTER_OPT)),
        "full_count": False,
        "get_all_resource": True,
        "only_commercial": False,
        "pack_optional": json.loads(json.dumps(PACK_OPT)),
        "panel": panel,
        "statistics_optional": json.loads(json.dumps(STAT_OPT)),
    }


def shape_c(panel: str, icon: int = 0) -> dict:
    return {
        "category_status": 1,
        "filter_optional": json.loads(json.dumps(FILTER_OPT)),
        "full_count": False,
        "get_res_category_count": 1,
        "get_resource": True,
        "only_commercial": False,
        "pack_optional": _pack(icon),
        "panel": panel,
        "resource_count": 50,
        "statistics_optional": json.loads(json.dumps(STAT_OPT)),
    }


def make_key(req: dict, suffix: str) -> str:
    body = dump(req)
    h = hashlib.md5(body.encode("utf-8")).hexdigest().upper()
    return "%s_%s__capcutpc_0%s" % (PATH, h, suffix), body


def existing_keys() -> set[str]:
    out = set()
    for p in db_dirs():
        con = sqlite3.connect("file:%s?mode=ro" % p.replace("\\", "/"), uri=True)
        try:
            out |= {u for (u,) in con.execute("select url from http_cache")}
        finally:
            con.close()
    return out


def clone_body_from_token(token: str) -> tuple[str, str, str] | None:
    token = token.upper()
    for p in db_dirs():
        con = sqlite3.connect("file:%s?mode=ro" % p.replace("\\", "/"), uri=True)
        try:
            row = con.execute(
                "select url, response_body, version from http_cache where url like ?",
                ("%" + token + "%",)).fetchone()
        finally:
            con.close()
        if row:
            return row[0], row[1], row[2] or "1"
    return None


def insert_all(key: str, body: str, version: str = "1") -> int:
    n = 0
    for p in db_dirs():
        con = sqlite3.connect(p, timeout=15)
        try:
            con.execute(
                "INSERT OR REPLACE INTO http_cache (url, response_body, version, timestamp) "
                "VALUES (?,?,?,CURRENT_TIMESTAMP)", (key, body, version))
            con.commit()
            n += 1
        finally:
            con.close()
    return n


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--panel", help="ten panel, vd filter / effects2 / transitions")
    ap.add_argument("--shape", choices=["A", "B", "C"], default="B")
    ap.add_argument("--panel-source", help="heycan / loki (shape A)")
    ap.add_argument("--enter-from", help="enter_from (shape A)")
    ap.add_argument("--json-file", help="dung JSON request tuy y (file .json)")
    ap.add_argument("--suffix", help="override suffix (mac dinh theo shape)")
    ap.add_argument("--body", help="file JSON body de chen")
    ap.add_argument("--clone-token", help="lay body tu row da co (token 32 hex)")
    ap.add_argument("--list", action="store_true", help="in key + trang thai co/khong")
    ap.add_argument("--dry-run", action="store_true")
    a = ap.parse_args()

    if a.json_file:
        req = json.load(open(a.json_file, encoding="utf-8"))
    elif a.panel:
        if a.shape == "A":
            req = shape_a(a.panel, a.panel_source, a.enter_from)
        elif a.shape == "C":
            req = shape_c(a.panel)
        else:
            req = shape_b(a.panel)
    else:
        ap.print_help()
        return 2

    suffix = a.suffix if a.suffix is not None else {
        "A": SUF_A, "B": SUF_B, "C": SUF_C}[a.shape]
    key, req_json = make_key(req, suffix)
    have = existing_keys()

    if a.list or not (a.body or a.clone_token):
        print("req   :", req_json[:200])
        print("key   :", key)
        print("exists:", "YES" if key in have else "no")
        return 0

    if a.clone_token:
        got = clone_body_from_token(a.clone_token)
        if not got:
            sys.exit("khong thay body cho token %s" % a.clone_token)
        src_url, body, version = got
        print("clone body tu:", src_url[:110])
    else:
        version = "1"
        body = open(a.body, encoding="utf-8").read()
        try:
            j = json.loads(body)
            if str(j.get("ret")) != "0":
                print("! body ret =", j.get("ret"), "- van chen, nhung app se coi la loi")
        except Exception:
            print("! body khong phai JSON hop le")

    print("key   :", key)
    print("body  : %d bytes" % len(body))
    if a.dry_run:
        print("[DRY RUN] khong ghi")
        return 0
    n = insert_all(key, body, version)
    print("da ghi vao %d rp.db" % n)
    print("mo panel trong app de kiem tra; neu panel van trong thi sai shape/suffix")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
