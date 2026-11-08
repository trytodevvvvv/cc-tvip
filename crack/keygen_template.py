#!/usr/bin/env python3
"""
keygen_template.py - offline keygen for serial/HMAC license schemes.

Build: nothing (stdlib).
Gen:    python keygen_template.py gen --scheme hmac --secret S3CR3T --machine <id>
Verify: python keygen_template.py verify --scheme hmac --secret S3CR3T --machine <id> --key XXXX
Fingerprint: python keygen_template.py fingerprint --samples samples.txt

The four schemes below cover most commercial serial checkers. Once you have
one valid (key, machine_id) pair, fingerprinting tells you which one it is,
and then `gen` mints any number of keys.

  checksum   key = base32(hash(machine_id)[:n])          no secret -> trivially
                                                          forgeable for any id
  hmac       key = base32(HMAC(secret, machine_id)[:n])  needs the secret,
                                                          which is embedded in
                                                          the client (grep the
                                                          binary / pyd)
  counter    key = base32(HMAC(secret, serial)[:n])      needs a serial too;
                                                          usually leaked in the
                                                          installer or an old key
  rsa/ed25519 signature over the payload                 not forgeable; patch
                                                          verify instead (see
                                                          pepatch.py / pyhook_forge.py)

`samples.txt` format: lines of `machine_id,key`. Fingerprinting compares the
key for known machine ids against each candidate scheme; the scheme that
reproduces every sample wins.
"""

import argparse
import base64
import hashlib
import hmac
import re
import string
import sys

ALPHABET32 = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567"


def b32(data, groups=4):
    s = base64.b32encode(data).decode().rstrip("=")
    if groups:
        s = "-".join(s[i:i + groups] for i in range(0, len(s), groups))
    return s


def machine_hash(machine_id):
    return hashlib.sha256(machine_id.strip().lower().encode()).digest()


def gen_checksum(machine_id, length=16):
    return b32(machine_hash(machine_id)[:length])


def gen_hmac(secret, machine_id, length=16):
    return b32(hmac.new(secret.encode(), machine_id.strip().lower().encode(),
                        hashlib.sha256).digest()[:length])


def gen_counter(secret, counter, length=16):
    return b32(hmac.new(secret.encode(), str(counter).encode(),
                        hashlib.sha256).digest()[:length])


SCHEMES = {
    "checksum": lambda secret, machine, counter: gen_checksum(machine),
    "hmac": lambda secret, machine, counter: gen_hmac(secret, machine),
    "counter": lambda secret, machine, counter: gen_counter(secret, counter),
}


def normalize(key):
    return re.sub(r"[^A-Z2-7]", "", key.upper())


def cmd_gen(args):
    if args.scheme not in SCHEMES:
        raise SystemExit(f"unknown scheme {args.scheme}; pick {list(SCHEMES)}")
    key = SCHEMES[args.scheme](args.secret, args.machine, args.counter)
    print(f"machine : {args.machine}")
    print(f"scheme  : {args.scheme}")
    print(f"key     : {key}")
    return 0


def cmd_verify(args):
    key = normalize(args.key)
    expect = normalize(SCHEMES[args.scheme](args.secret, args.machine, args.counter))
    ok = hmac.compare_digest(key, expect)
    print(f"expected {expect}")
    print(f"given    {key}")
    print("VALID" if ok else "INVALID")
    return 0 if ok else 1


def cmd_fingerprint(args):
    samples = []
    with open(args.samples, "r", encoding="utf-8", errors="ignore") as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith("#") or "," not in line:
                continue
            m, k = line.split(",", 1)
            samples.append((m.strip(), normalize(k)))
    if not samples:
        raise SystemExit("no `machine_id,key` samples parsed")

    lengths = {len(k) for _, k in samples}
    charsets = {"".join(sorted(set(k))) for _, k in samples}
    print(f"samples       {len(samples)}")
    print(f"key length(s) {sorted(lengths)}")
    print(f"charset union {''.join(sorted(set().union(*[set(c) for c in charsets])))}")
    print(f"is base32     {all(set(k) <= set(ALPHABET32) for _, k in samples)}")

    candidates = []
    for scheme, fn in SCHEMES.items():
        if scheme == "counter" and args.secret is None:
            continue
        if scheme != "checksum" and args.secret is None:
            continue
        ok = 0
        for m, k in samples:
            for length in lengths:
                if normalize(fn(args.secret, m, args.counter or 1))[:len(k)] == k:
                    ok += 1
                    break
        if ok == len(samples):
            candidates.append(scheme)

    if candidates:
        print(f"\nMATCH: {candidates}")
        if "checksum" in candidates:
            print("  -> no secret involved; mint keys for any machine id with:")
            print("     python keygen_template.py gen --scheme checksum --machine <id>")
        if "hmac" in candidates:
            print("  -> HMAC with the supplied secret; secret is embedded in the client")
    else:
        if args.secret is None:
            print("\nno match. supply --secret (embedded in the client) and retry,")
            print("or the scheme is signature-based -> patch the verifier instead.")
        else:
            print("\nno match with this secret. key is likely a signature (RSA/Ed25519)")
            print("over the payload -> use pepatch.py / pyhook_forge.py.")
    return 0


def main(argv=None):
    ap = argparse.ArgumentParser(description="offline keygen for serial schemes")
    sub = ap.add_subparsers(dest="cmd", required=True)

    g = sub.add_parser("gen")
    g.add_argument("--scheme", required=True)
    g.add_argument("--secret", default="")
    g.add_argument("--machine", required=True)
    g.add_argument("--counter", type=int, default=1)

    v = sub.add_parser("verify")
    v.add_argument("--scheme", required=True)
    v.add_argument("--secret", default="")
    v.add_argument("--machine", required=True)
    v.add_argument("--counter", type=int, default=1)
    v.add_argument("--key", required=True)

    f = sub.add_parser("fingerprint")
    f.add_argument("--samples", required=True)
    f.add_argument("--secret", default=None)
    f.add_argument("--counter", type=int, default=1)

    args = ap.parse_args(argv)
    if args.cmd == "gen":
        return cmd_gen(args)
    if args.cmd == "verify":
        return cmd_verify(args)
    return cmd_fingerprint(args)


if __name__ == "__main__":
    sys.exit(main())
