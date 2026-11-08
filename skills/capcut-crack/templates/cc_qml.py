"""QML-blob patcher for CapCut PC (VECreator.dll style archives).

Archive layout (per entry, contiguous):
    [u32 BE  compressed_len + 4][u32 BE  uncompressed_len][zlib stream]

The patcher finds entries by validating that header, optionally edits the
decompressed QML text, recompresses, and writes the result back *in place*
(keeping the entry's byte span so every later entry keeps its offset).

Usage:
  cc_qml.py --dll <path> --dry --rules rules.json
  cc_qml.py --dll <path> --apply --rules rules.json
  cc_qml.py --dll <path> --verify --rules rules.json
  cc_qml.py --dll <path> --list <substring>

rules.json:
{
  "rules": [
    {"kind": "qml", "marker": "<unique text in the target blob>",
     "old": "<exact text>", "new": "<replacement>"},
    {"kind": "raw", "old": "<ascii>", "new": "<same length ascii>"}
  ]
}
"""
import argparse
import json
import sys
import zlib

MAX_ENTRY = 16 * 1024 * 1024


def best_compress(data):
    """Smallest zlib output across levels/strategies (some blobs have zero slack)."""
    best = None
    for level in (9, 8, 7, 6, 5, 4, 3, 2, 1):
        for strategy in (zlib.Z_DEFAULT_STRATEGY, zlib.Z_FILTERED,
                         zlib.Z_RLE, zlib.Z_HUFFMAN_ONLY, zlib.Z_FIXED):
            try:
                co = zlib.compressobj(level, zlib.DEFLATED, 15, 9, strategy)
                out = co.compress(data) + co.flush()
            except Exception:
                continue
            if best is None or len(out) < len(best):
                best = out
    return best


def find_entries(d):
    n = len(d)
    out = []
    i = 0
    while True:
        i = d.find(b"\x78", i)
        if i < 0 or i + 2 >= n:
            break
        b1 = d[i + 1]
        if ((0x78 << 8) | b1) % 31 != 0 or (b1 & 0x20):
            i += 1
            continue
        if i >= 8:
            v1 = int.from_bytes(d[i - 8:i - 4], "big")
            v2 = int.from_bytes(d[i - 4:i], "big")
            clen = v1 - 4
            if 8 <= clen <= MAX_ENTRY and 0 < v2 <= MAX_ENTRY and i + clen <= n:
                try:
                    dobj = zlib.decompressobj()
                    body = dobj.decompress(d[i:i + clen])
                    if len(body) == v2 and not dobj.unused_data and not dobj.unconsumed_tail:
                        out.append((i, clen, v2, body))
                        i += clen
                        continue
                except zlib.error:
                    pass
        i += 1
    return out


def patch_bytes(d, rules, dry):
    """Apply raw (non-QML) byte rules. Returns (new_bytes, reports)."""
    buf = bytearray(d)
    reports = []
    for r in rules:
        if r.get("kind") != "raw":
            continue
        old = r["old"].encode("ascii")
        new = r["new"].encode("ascii")
        if len(old) != len(new):
            reports.append(("RAW-LEN-MISMATCH", r["old"], 0))
            continue
        hits = []
        start = 0
        while True:
            i = buf.find(old, start)
            if i < 0:
                break
            hits.append(i)
            start = i + 1
        if not hits:
            reports.append(("RAW-MISS", r["old"], 0))
            continue
        for i in hits:
            buf[i:i + len(old)] = new
        reports.append(("RAW-OK", r["old"], len(hits)))
    return bytes(buf), reports


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--dll", required=True)
    ap.add_argument("--rules", required=True)
    ap.add_argument("--apply", action="store_true")
    ap.add_argument("--dry", action="store_true")
    ap.add_argument("--verify", action="store_true")
    ap.add_argument("--list", default=None)
    args = ap.parse_args()

    data = open(args.dll, "rb").read()
    rules = json.load(open(args.rules, encoding="utf-8"))["rules"]

    text_rules = [r for r in rules if r.get("kind") in ("qml", "span")]
    entries = find_entries(data)
    print("entries found: %d" % len(entries), flush=True)

    if args.list:
        for off, clen, olen, body in entries:
            if args.list.encode() in body:
                print("  off=%#x clen=%d olen=%d head=%r" % (off, clen, olen, body[:60]))
        return

    # ---- verify mode: read text straight out of the file (decompress again) ----
    if args.verify:
        ok = True
        for r in rules:
            kind = r.get("kind")
            if kind == "qml":
                found_new = 0
                found_old = 0
                for off, clen, olen, body in entries:
                    if r["marker"].encode() in body:
                        nb = body.replace(r["new"].encode(), b"")
                        found_new += body.count(r["new"].encode())
                        found_old += nb.count(r["old"].encode())
                status = "OK" if found_new and not found_old else "FAIL"
                if status != "OK":
                    ok = False
                print("  %-4s %-52s new=%d old=%d" % (status, r["new"][:52], found_new, found_old))
            elif kind == "span":
                found_new = 0
                found_old = 0
                for off, clen, olen, body in entries:
                    if r["start"].encode() in body:
                        found_old += 1
                    if r["probe"].encode() in body:
                        found_new += 1
                status = "OK" if found_new and not found_old else "FAIL"
                if status != "OK":
                    ok = False
                print("  %-4s %-52s new=%d old=%d" % (status, r.get("probe", "")[:52], found_new, found_old))
        print("VERIFY:", "ALL OK" if ok else "FAIL")
        return

    # ---- patch/apply ----
    buf = bytearray(data)
    report = []

    def adapt(text, body):
        """Match the entry's line endings (QML blobs are CRLF)."""
        if b"\r\n" in body:
            return text.replace("\r\n", "\n").replace("\n", "\r\n").encode()
        return text.replace("\r\n", "\n").encode()

    # group text rules per matching entry so several edits in one blob compose
    per_entry = {}
    for r in text_rules:
        for idx, (off, clen, olen, body) in enumerate(entries):
            if r.get("kind") == "qml":
                nb_new = r["new"].encode()
                if r["marker"].encode() in body and r["old"].encode() in body and nb_new not in body:
                    per_entry.setdefault(idx, []).append(r)
            else:  # span
                s = r["start"].encode()
                e = r["end"].encode()
                i = body.find(s)
                if i >= 0 and body.find(e, i + len(s)) > i:
                    per_entry.setdefault(idx, []).append(r)

    for idx, rs in per_entry.items():
        off, clen, olen, body = entries[idx]
        nb = body
        for r in rs:
            if r.get("kind") == "qml":
                nb = nb.replace(adapt(r["old"], body), adapt(r["new"], body), 1)
            else:
                s = adapt(r["start"], body)
                e = adapt(r["end"], body)
                i = nb.find(s)
                j = nb.find(e, i + len(s))
                if i < 0 or j <= i:
                    continue
                nb = nb[:i] + adapt(r["new"], body) + nb[j:]
        nz = best_compress(nb)
        if len(nz) > clen:
            report.append(("QML-NO-ROOM", rs[0].get("probe", rs[0].get("old", "?"))[:40], len(nz), clen))
            continue
        buf[off:off + clen] = nz + b"\x00" * (clen - len(nz))
        buf[off - 8:off - 4] = (len(nz) + 4).to_bytes(4, "big")
        buf[off - 4:off] = len(nb).to_bytes(4, "big")
        report.append(("QML-OK", rs[0].get("probe", rs[0].get("old", "?"))[:40], len(rs)))

    buf2, rawrep = patch_bytes(bytes(buf), rules, args.dry)
    report.extend(rawrep)

    for item in report:
        print(" ", item)

    if args.apply:
        open(args.dll, "wb").write(buf2)
        print("written:", args.dll, len(buf2), flush=True)
    else:
        print("dry run only (no write)", flush=True)


if __name__ == "__main__":
    main()
