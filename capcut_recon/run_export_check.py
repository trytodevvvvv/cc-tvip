# -*- coding: utf-8 -*-
import os
import subprocess
import sys

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

BASE = r"D:\YOUTUBE"
APP = r"D:\manixmuse\capcut_free\Apps\9.7.1.4203"
SCRIPT = (r"C:\Users\baohu\.config\opencode\skills\capcut-crack\templates"
          r"\cc_export_check.py")

files = []
for root, _dirs, fs in os.walk(BASE):
    for f in fs:
        if f.lower().endswith((".mp4", ".srt")):
            files.append(os.path.join(root, f))
if not files:
    sys.exit("no mp4/srt under " + BASE)

files.sort(key=os.path.getmtime, reverse=True)
print("newest files:")
for p in files[:5]:
    print("  %.2f MB  %s" % (os.path.getsize(p) / 1048576, p))

target = files[0]
print("\nchecking:", target)
rc = subprocess.call([
    sys.executable, SCRIPT, target,
    "--ffprobe", os.path.join(APP, "ffprobe.exe"),
    "--ffmpeg", os.path.join(APP, "ffmpeg.exe"),
    "--expect", "1920x1080",
])
print("rc=", rc)
