"""Behavioral acceptance check for an exported CapCut file.

Byte-verified patches prove nothing about behavior. The real test: open a
project as guest (no login), export, then look at the produced file.

This script does the mechanical part:
  * ffprobe -> codec / resolution / duration / size
  * grab frames at 3s, 50%, duration-10s
  * cut 320x180 corner tiles (TL/TR/BL/BR) + a center tile at each timestamp,
    because the CapCut watermark sits in a corner and a downscaled full frame
    hides it
  * print a verdict on container/resolution only - the watermark call is visual

ffmpeg/ffprobe ship with CapCut itself, so pass those paths.

usage:
    python cc_export_check.py "out.mp4" --app "D:\\capcut_free"
    python cc_export_check.py "out.mp4" --ffprobe ... --ffmpeg ... --expect 1920x1080
"""
import json
import os
import subprocess
import sys
import tempfile


def opt(argv, name, default=None):
    return argv[argv.index(name) + 1] if name in argv else default


def main(argv):
    if len(argv) < 2:
        print(__doc__)
        return 2
    media = os.path.abspath(argv[1])
    if not os.path.exists(media):
        print("!! file not found:", media)
        return 2

    app = opt(argv, "--app")
    ffprobe = opt(argv, "--ffprobe")
    ffmpeg = opt(argv, "--ffmpeg")
    if app and not ffprobe:
        for ver in sorted(os.listdir(os.path.join(app, "Apps")), reverse=True):
            cand = os.path.join(app, "Apps", ver, "ffprobe.exe")
            if os.path.exists(cand):
                ffprobe = cand
                ffmpeg = os.path.join(os.path.dirname(cand), "ffmpeg.exe")
                break
    ffprobe = ffprobe or "ffprobe"
    ffmpeg = ffmpeg or "ffmpeg"

    out = opt(argv, "--out") or os.path.join(tempfile.gettempdir(), "opencode",
                                             "export_check")
    os.makedirs(out, exist_ok=True)

    p = subprocess.run([ffprobe, "-v", "error", "-print_format", "json",
                        "-show_format", "-show_streams", media],
                       capture_output=True, text=True)
    if p.returncode != 0:
        print("!! ffprobe failed:", p.stderr.strip()[:400])
        return 1
    info = json.loads(p.stdout)
    v = next((s for s in info["streams"] if s["codec_type"] == "video"), None)
    if not v:
        print("!! no video stream")
        return 1

    dur = float(info["format"].get("duration", 0))
    size = int(info["format"].get("size", 0))
    w, h = int(v["width"]), int(v["height"])
    print(f"file    {media}")
    print(f"codec   {v['codec_name']}  {w}x{h}  {v.get('avg_frame_rate')}  "
          f"{v.get('pix_fmt')}")
    print(f"duration {dur:.2f}s   size {size:,} bytes")

    expect = opt(argv, "--expect")
    ok = True
    if expect:
        ew, eh = expect.lower().split("x")
        good = (w == int(ew) and h == int(eh))
        print(f"resolution {'OK' if good else 'MISMATCH'} (expected {expect})")
        ok = ok and good
    if dur < 1.0:
        print("!! duration is ~0 - export produced an empty file")
        ok = False

    stamps = [3.0, dur / 2.0, max(0.0, dur - 10.0)]
    for t in stamps:
        base = os.path.join(out, f"frame_{int(t)}s")
        subprocess.run([ffmpeg, "-y", "-v", "error", "-ss", f"{t:.2f}", "-i", media,
                        "-frames:v", "1", base + ".png"], capture_output=True)
        # corner tiles: watermark lives in a corner and survives downscale badly
        for name, xy in (("tl", "0:0"), ("tr", f"{w - 320}:0"),
                         ("bl", f"0:{h - 180}"), ("br", f"{w - 320}:{h - 180}"),
                         ("cc", f"{w // 2 - 160}:{h // 2 - 90}")):
            subprocess.run([ffmpeg, "-y", "-v", "error", "-ss", f"{t:.2f}",
                            "-i", media, "-frames:v", "1",
                            "-vf", f"crop=320:180:{xy}", f"{base}_{name}.png"],
                           capture_output=True)
        print(f"frames @ {t:.1f}s -> {base}_*.png")

    print(f"\noutput dir: {out}")
    print("VERDICT:", "container OK" if ok else "FAILED",
          "- watermark must be judged on the corner tiles")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
