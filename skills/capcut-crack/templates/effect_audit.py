"""CapCut effect audit / repair / render witness.

Why this exists
---------------
A draft does not store the effect itself. It stores an **absolute path** into the
per-user effect cache:

    C:/Users/<u>/AppData/Local/CapCut/User Data/Cache/effect/<effect_id>/<md5>

That directory is the *extracted* form of the package CapCut downloads as
`<md5>_tmp` (a plain ZIP, magic `50 4b 03 04`). Two independent failure modes
make an applied effect silently disappear from preview and export:

  1. permanent  - the extracted dir was never produced (download finished, or a
                  `.part`ish `<md5>_tmp_dtm.<n>` was left behind, and extraction
                  never ran). Draft path points at nothing -> effect dropped for
                  every render, forever, with no dialog and no log the user sees.
  2. transient  - the dir exists but the engine decides the package is stale
                  (`<md5>_tmp` rewritten by a refresh pass) and drops the effect
                  from the render graph built for that session. Same draft, same
                  bytes on disk, next export keeps the effect again.

So: audit == does every effect path resolve. Repair == unzip `_tmp` next to it.
Witness == measure an exported file, because "export succeeded" says nothing.

Usage
-----
  effect_audit.py --scan
  effect_audit.py --draft "D:\\...\\CapCut Drafts\\1107 (2)"
  effect_audit.py --scan --repair
  effect_audit.py --check-video "D:\\out\\video.mp4" --expect-desat
  effect_audit.py --scan --json report.json

Exit codes: 0 all resolvable, 3 something missing, 2 bad args.
"""
import argparse
import glob
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

LOCAL = os.environ.get("LOCALAPPDATA", "")
DEFAULT_CACHE = os.path.join(LOCAL, "CapCut", "User Data", "Cache", "effect")
DEFAULT_ROOTS = [
    os.path.join(LOCAL, "CapCut", "User Data", "Projects", "com.lveditor.draft"),
    r"D:\CAIDAT\CAPCUT\CapCut Drafts",
]
FFMPEG = os.environ.get("CAPCUT_FFMPEG") or shutil.which("ffmpeg") or "ffmpeg"
ZIP_MAGIC = b"PK\x03\x04"


# ---------------------------------------------------------------- draft scan
def draft_roots():
    env = os.environ.get("CAPCUT_DRAFT_ROOTS")
    if env:
        return [p for p in env.split(os.pathsep) if p]
    return [p for p in DEFAULT_ROOTS if os.path.isdir(p)]


def effect_refs(draft_dir):
    """[(kind, name, effect_id, path)] for every effect material in the draft."""
    dc = os.path.join(draft_dir, "draft_content.json")
    if not os.path.isfile(dc):
        return None
    try:
        with open(dc, encoding="utf-8") as f:
            j = json.load(f)
    except Exception as e:
        print("  ! parse fail: %s" % e)
        return None
    out = []
    mats = j.get("materials") or {}
    for kind in ("video_effects", "effects", "audio_effects"):
        for m in mats.get(kind) or []:
            p = m.get("path") or ""
            if not p and not m.get("effect_id"):
                continue          # bare adjust material, nothing to load
            # empty path + a type == built-in placeholder (e.g. type "lut" on a
            # smart-colour material); nothing is downloaded for it, skip it.
            if not p and m.get("type"):
                continue
            out.append((kind, m.get("name") or "", str(m.get("effect_id") or ""), p))
    return out


def classify(path, cache):
    """ok | foreign | repairable | partial | gone | badpath"""
    if not path:
        return "badpath", None
    p = os.path.normpath(path)
    base = os.path.basename(p)
    pkg = os.path.join(cache, os.path.basename(os.path.dirname(p)))
    foreign = os.path.normpath(os.path.dirname(p)) != os.path.normpath(pkg)
    if os.path.isdir(p):
        try:
            if any(os.scandir(p)):
                return ("foreign" if foreign else "ok"), p
        except OSError:
            pass
        return "gone", p          # exists but empty
    if foreign:
        # path was written by another install/user profile: the package may be
        # right here in this cache, addressed by effect_id. --repath fixes it.
        have = os.path.isdir(os.path.join(pkg, base))
        return "foreign", (os.path.join(pkg, base) if have else pkg)
    if os.path.isfile(p + "_tmp"):
        return "repairable", p + "_tmp"
    if os.path.isdir(pkg):
        # same md5 package under another effect_id dir?
        alt = os.path.join(pkg, base + "_tmp")
        if os.path.isfile(alt):
            return "repairable", alt
        dtm = glob.glob(os.path.join(pkg, base + "_tmp_dtm.*"))
        if dtm:
            return "partial", dtm[0]
        if os.path.isdir(p):
            return "ok", p
    return "gone", None


def audit(roots, cache, only=None):
    rows = []
    for root in roots:
        if not os.path.isdir(root):
            continue
        for d in sorted(os.listdir(root)):
            dd = os.path.join(root, d)
            if not os.path.isdir(dd):
                continue
            if only is not None and os.path.normpath(dd) not in only:
                continue
            refs = effect_refs(dd)
            if not refs:
                continue
            for kind, name, eid, path in refs:
                st, src = classify(path, cache)
                rows.append({
                    "draft": d, "draft_dir": dd, "kind": kind, "name": name,
                    "effect_id": eid, "path": path, "state": st, "src": src,
                })
    return rows


def print_audit(rows):
    by_state = {}
    for r in rows:
        by_state.setdefault(r["state"], []).append(r)
    print("effect refs: %d   ok: %d   foreign: %d   repairable: %d   partial: %d   gone: %d   badpath: %d"
          % (len(rows), len(by_state.get("ok", [])), len(by_state.get("foreign", [])),
             len(by_state.get("repairable", [])),
             len(by_state.get("partial", [])), len(by_state.get("gone", [])),
             len(by_state.get("badpath", []))))
    if by_state.get("foreign"):
        print("  (foreign = draft was written on another machine/profile; run --repath)")
    for st in ("foreign", "repairable", "partial", "gone", "badpath"):
        bad = by_state.get(st)
        if not bad:
            continue
        print("\n-- %s (%d) --" % (st.upper(), len(bad)))
        seen = set()
        for r in bad:
            key = (r["draft"], r["effect_id"], r["name"], r["path"])
            if key in seen:
                continue
            seen.add(key)
            label = r["name"] or "(no name)"
            print("  %-28s %-24s %-19s  %s"
                  % (r["draft"][:28], label[:24], r["effect_id"] or "-", r["path"] or "<empty path>"))
    # group by effect id so a draft with 9 copies of one effect reports once
    if by_state.get("ok"):
        print("\n-- OK effects present on disk --")
        seen = set()
        for r in by_state["ok"]:
            if r["effect_id"] in seen:
                continue
            seen.add(r["effect_id"])
            print("  %-19s %-26s used by: %s"
                  % (r["effect_id"] or "-", (r["name"] or "-")[:26],
                     ", ".join(sorted({x["draft"] for x in by_state["ok"]
                                       if x["effect_id"] == r["effect_id"]}))[:80]))


# ------------------------------------------------------------------- repair
def repair(rows, cache, dry=False):
    """Extract every `_tmp` ZIP whose target dir is missing. Atomic per package."""
    todo = {}
    for r in rows:
        if r["state"] != "repairable" or not r["src"]:
            continue
        target = os.path.normpath(r["path"])
        todo[target] = r["src"]
    done = failed = 0
    for target, src in todo.items():
        with open(src, "rb") as f:
            if f.read(4) != ZIP_MAGIC:
                print("  ! not a zip: %s" % src)
                failed += 1
                continue
        if dry:
            print("  would extract %s -> %s" % (src, target))
            continue
        parent = os.path.dirname(target)
        os.makedirs(parent, exist_ok=True)
        tmp = target + ".xtmp"
        shutil.rmtree(tmp, ignore_errors=True)
        try:
            with zipfile.ZipFile(src) as z:
                bad = z.testzip()
                if bad:
                    raise RuntimeError("corrupt member %s" % bad)
                z.extractall(tmp)
            have = set()
            for r_, _, fs in os.walk(tmp):
                for fn in fs:
                    have.add(os.path.relpath(os.path.join(r_, fn), tmp).replace("\\", "/"))
            with zipfile.ZipFile(src) as z:
                want = {n for n in z.namelist() if not n.endswith("/")}
            miss = want - have
            if miss:
                raise RuntimeError("missing after extract: %s" % sorted(miss)[:3])
            if os.path.isdir(target):
                shutil.rmtree(target, ignore_errors=True)
            os.replace(tmp, target)
            print("  + %s  (%d files)" % (target, len(have)))
            done += 1
        except Exception as e:
            print("  ! %s -> %s" % (src, e))
            shutil.rmtree(tmp, ignore_errors=True)
            failed += 1
    if not dry:
        print("repaired %d, failed %d" % (done, failed))
    return failed


# -------------------------------------------------------------------- repath
def repath(draft_dir, cache, dry=False):
    """Rewrite effect `path` values to this machine's cache.

    draft_content.json stores an ABSOLUTE path. Copy a project to another
    Windows box and every effect dies silently, even if the package is sitting
    in that box's cache, because the path still points at C:/Users/<old>/...
    Rewriting to <cache>/<effect_id>/<basename> keeps the draft working and is
    what makes a project portable. Writes draft_content.json.bak once.
    """
    dc = os.path.join(draft_dir, "draft_content.json")
    if not os.path.isfile(dc):
        print("  ! no draft_content.json in %s" % draft_dir)
        return 0
    with open(dc, encoding="utf-8") as f:
        j = json.load(f)
    changed = 0
    mats = j.get("materials") or {}
    for kind in ("video_effects", "effects", "audio_effects"):
        for m in mats.get(kind) or []:
            p = m.get("path") or ""
            if not p:
                continue
            new = os.path.join(cache, os.path.basename(os.path.dirname(p)),
                               os.path.basename(p))
            new = new.replace("\\", "/")
            if new != p.replace("\\", "/"):
                m["path"] = new
                changed += 1
    if not changed:
        print("  = %s: already local" % os.path.basename(draft_dir))
        return 0
    print("  ~ %s: %d path(s) rewritten" % (os.path.basename(draft_dir), changed))
    if dry:
        return changed
    bak = dc + ".bak"
    if not os.path.isfile(bak):
        shutil.copyfile(dc, bak)
    tmp = dc + ".rtmp"
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump(j, f, ensure_ascii=False, separators=(",", ":"))
    os.replace(tmp, dc)
    return changed


# -------------------------------------------------------- render witness
SAT_RE = re.compile(r"pts_time:([0-9.]+)")
SATV_RE = re.compile(r"SATAVG=([0-9.]+)")


def sat_samples(video, fps=2):
    cmd = [FFMPEG, "-hide_banner", "-nostats", "-i", video,
           "-vf", "fps=%s,signalstats,metadata=print" % fps, "-f", "null", "-"]
    p = subprocess.run(cmd, capture_output=True, text=True, errors="replace")
    cur, out = None, []
    for line in p.stderr.splitlines():
        m = SAT_RE.search(line)
        if m:
            cur = float(m.group(1))
            continue
        m = SATV_RE.search(line)
        if m and cur is not None:
            out.append((cur, float(m.group(1))))
    return out


def check_video(path, expect, thresh):
    if not os.path.isfile(path):
        print("no such file: %s" % path)
        return 2
    s = sat_samples(path)
    if not s:
        print("ffmpeg produced no stats (missing binary?) -> %s" % FFMPEG)
        return 2
    vals = [v for _, v in s]
    lo, hi = min(vals), max(vals)
    mean = sum(vals) / len(vals)
    print("%s" % path)
    print("  samples=%d  SATAVG mean=%.2f min=%.2f max=%.2f" % (len(vals), mean, lo, hi))
    print("  per-second: %s" % " ".join("%.0f" % v for v in vals[::max(1, len(vals) // 26)]))
    if expect == "desat":
        ok = hi < thresh and mean < thresh
        print("  verdict: %s (expected desaturated: max<%.1f)" % ("EFFECT APPLIED" if ok else "EFFECT MISSING", thresh))
    elif expect == "color":
        ok = mean > thresh
        print("  verdict: %s (expected colour: mean>%.1f)" % ("COLOUR CONFIRMED" if ok else "STILL DESATURATED", thresh))
    else:
        ok = True
        print("  verdict: informational")
    return 0 if ok else 3


# --------------------------------------------------------------------- main
def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--draft")
    ap.add_argument("--scan", action="store_true")
    ap.add_argument("--cache", default=os.environ.get("CAPCUT_EFFECT_CACHE", DEFAULT_CACHE))
    ap.add_argument("--repair", action="store_true")
    ap.add_argument("--repath", action="store_true")
    ap.add_argument("--dry", action="store_true")
    ap.add_argument("--json")
    ap.add_argument("--check-video")
    ap.add_argument("--fps", default="2")
    ap.add_argument("--expect", choices=["desat", "color"], default="desat")
    ap.add_argument("--max-sat", type=float, default=3.0)
    a = ap.parse_args()

    if a.check_video:
        return check_video(a.check_video, a.expect, a.max_sat)

    roots = [a.draft] if a.draft else draft_roots()
    only = None
    if a.draft and os.path.isfile(os.path.join(a.draft, "draft_content.json")):
        only = {os.path.normpath(a.draft)}
        roots = [os.path.dirname(os.path.normpath(a.draft))]
    if not roots:
        print("no draft root found; pass --draft or set CAPCUT_DRAFT_ROOTS")
        return 2
    if not os.path.isdir(a.cache):
        print("effect cache not found: %s" % a.cache)
    print("cache: %s" % a.cache)
    print("roots: %s" % ", ".join(roots))
    rows = audit(roots, a.cache, only=only)
    print()
    print_audit(rows)
    if a.json:
        with open(a.json, "w", encoding="utf-8") as f:
            json.dump(rows, f, ensure_ascii=False, indent=1)
        print("\njson -> %s" % a.json)
    failed = 0
    if a.repath:
        print("\n-- repath --")
        for root in roots:
            if not os.path.isdir(root):
                continue
            for d in sorted(os.listdir(root)):
                dd = os.path.join(root, d)
                if only is not None and os.path.normpath(dd) not in only:
                    continue
                if os.path.isdir(dd) and os.path.isfile(os.path.join(dd, "draft_content.json")):
                    repath(dd, a.cache, dry=a.dry)
        if not a.dry:
            rows = audit(roots, a.cache, only=only)   # paths moved: re-classify
    if a.repair:
        print("\n-- repair --")
        failed = repair(rows, a.cache, dry=a.dry)
    bad = sum(1 for r in rows if r["state"] != "ok")
    return 0 if bad == 0 and failed == 0 else 3


if __name__ == "__main__":
    sys.exit(main())
