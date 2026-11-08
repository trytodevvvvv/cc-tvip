import re, os, glob, sys

# URL scanner — decides offline vs online license verification.
# 0 URLs across all tool .pyd files  -> offline Ed25519 -> this skill applies.
# Any https?:// hit                  -> server-flow -> use pyd-license-bypass instead.
# Usage: python urlscan.py <TOOL DIR>

root = sys.argv[1] if len(sys.argv) > 1 else r'D:\TOOL YOUTUBE\ManixAITools_v10.4.0_Win64\Tool'
targets = sorted(glob.glob(os.path.join(root, 'modules', '*.pyd')))
mainp = os.path.join(root, 'main.py')
if os.path.exists(mainp):
    targets.append(mainp)

total = 0
for p in targets:
    d = open(p, 'rb').read()
    hits = set()
    for m in re.finditer(rb'https?://[\x20-\x7e]{4,140}', d):
        s = m.group().decode()
        s = s.split('\x00')[0].split('"')[0].split("'")[0]
        hits.add(s)
    for m in re.finditer(rb'[a-z0-9][a-z0-9._-]{2,50}\.(?:com|io|net|org|dev|app|ai|me|gg)\b', d):
        hits.add(m.group().decode())
    if hits:
        total += len(hits)
        print('==', os.path.basename(p))
        for s in sorted(hits)[:25]:
            print('  ', s)
print('TOTAL URL/domain hits:', total)
if total == 0:
    print('VERDICT: OFFLINE verify — manix-license-universal applies')
else:
    print('VERDICT: ONLINE verify present — server-flow playbook needed')
