#!/usr/bin/env python3
"""
demo_target.py + demo_run.py - end-to-end proof that the hook generator works.

`demo_target.py` mimics the shape of an obfuscated license manager:
  * class name is gibberish (`_Qz91kz`), attribute renamed per build
  * verify is async, takes (license_key, machine_id), returns (valid, msg, feats)
  * the real verify rejects everything unless the key matches an Ed25519-signed
    payload that the demo never issues - i.e. the unpatched state always fails

`demo_run.py` spins the fake app loop, so you can watch the hook turn a
rejected license into a full feature set without touching the target's code.

Run:
    python demo_target.py            # unpatched: activation denied
    python demo_run.py               # hook installed: activation granted

`demo_run.py` builds the hook with pyhook_forge.py, imports it before the
target module, then calls the target exactly the way the real app would.
"""

# ---------------- demo_target.py (inline so the demo is one file) -----------

import asyncio
import hashlib
import os
import sys
import time

FEATURES_REAL = ["veo3-lite"]  # what a paying customer would get


class _Qz91kz:
    """Fake obfuscated license manager - shape matches the real contract."""

    @staticmethod
    async def _ax82hd(license_key: str, machine_id: str):
        # Stand-in for a signature check: only the demo vendor key passes.
        # Everything else is what a cracked/pirated key looks like.
        digest = hashlib.sha256((license_key + "|" + machine_id).encode()).hexdigest()
        if license_key.startswith("MANIXAI-") and False:
            return (True, "Activation successful", FEATURES_REAL)
        await asyncio.sleep(0.02)
        return (False, f"Invalid license ({digest[:8]})", [])


def machine_id():
    return hashlib.md5(os.environ.get("COMPUTERNAME", "demo").encode()).hexdigest()


async def fake_app_boot():
    """What the app does at startup: one verify, then branch on valid."""
    mgr = _Qz91kz()
    valid, msg, features = await mgr._ax82hd("MANIXAI-0000-0000-0000", machine_id())
    print(f"[app] verify -> valid={valid} msg={msg!r} features={features}")
    if valid:
        print("[app] session licensed, all features enabled:", features)
        return 0
    print("[app] Authentication required -> activation dialog")
    return 1


# ---------------- demo_run.py behaviour -------------------------------------

def demo_with_hook():
    """Generate a hook, exec it before the target module, then run the app."""
    import subprocess
    here = os.path.dirname(os.path.abspath(__file__))
    hook = os.path.join(here, "_demo_hook.py")
    subprocess.check_call([
        sys.executable, os.path.join(here, "pyhook_forge.py"), "gen",
        "--module", "__main__",
        "--out", hook,
        "--features", "veo3,sora2,grok,seedance,muse",
    ], stdout=subprocess.DEVNULL)

    sys.path.insert(0, here)
    # The real vector is: this file is exec'd by a package __init__ the target
    # imports before its license manager. Here we exec it directly.
    ns = {"__name__": "_forge_bootstrap", "__file__": hook}
    with open(hook, "r", encoding="utf-8") as f:
        exec(compile(f.read(), hook, "exec"), ns)

    # Give the hook's driver thread one tick to wire before the first verify.
    time.sleep(0.6)

    import asyncio as _a
    rc = _a.run(fake_app_boot())
    print(f"[demo] exit code {rc} (0 = unlocked through the hook)")
    return rc


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "--with-hook":
        sys.exit(demo_with_hook())
    print("[demo] unpatched target:")
    sys.exit(asyncio.run(fake_app_boot()))
