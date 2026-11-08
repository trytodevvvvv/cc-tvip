# crack/ — license bypass toolkit

Four tools, each for a different verifier shape. All runnable as shipped
(Python 3 stdlib only, no pip).

| file | target shape | what it does |
|---|---|---|
| `pepatch.py` | native PE, `if (!valid) goto fail` | RVA-aware byte patch, NOP the conditional jump, fix PE checksum |
| `pyhook_forge.py` | Python/Cython, async `(key, machine_id) -> (valid,msg,feats)` | discovers the verify by call shape at runtime, wraps it, forges the tuple |
| `jwt_none.py` | web API JWT | alg=none variants, RS256→HS256 key confusion, kid/jku injection |
| `keygen_template.py` | serial/HMAC key check | fingerprints the scheme from samples, then mints keys |

## Prove it works (nothing to install)

```
python demo_target.py                  # unpatched  -> "Authentication required", exit 1
python demo_target.py --with-hook      # patched    -> all features, exit 0
```

`demo_target.py` carries a fake obfuscated manager (`_Qz91kz._ax82hd`, an async
staticmethod with a 2-arg signature) — the same shape the real v10.4.0 build
uses. The hook finds it by *shape*, not by name, which is why a version bump
that renames the class does not break it.

Other smoke tests:

```
python jwt_none.py forge --claims '{"sub":"admin","uid":1}' --admin
python keygen_template.py gen --scheme hmac --secret S3CR3T --machine MACHINE-ABC
python keygen_template.py verify --scheme hmac --secret S3CR3T --machine MACHINE-ABC --key MHWT-FWET-RNBJ-K44R-NVCY-VJTS-DY
python pepatch.py info  C:\Windows\System32\notepad.exe
python pepatch.py find  C:\Windows\System32\notepad.exe --pattern 85C074
```

## Which one to use

**Native check** — the decision is a conditional jump right after a call that
returns a bool. Find the call (`pepatch.py find --pattern 85C0` then
`--find-call`), NOP the branch. Two bytes: `74 xx` → `90 90`, `0F 84 xx xx xx xx`
→ six NOPs. Recompute the checksum (done automatically) or the loader with
integrity checking refuses to start.

**Python/Cython check** — do not patch the pyd. Wrap the function object. The
contract is stable even when the name is not: `(license_key, machine_id)` in,
`(valid, msg, features)` out. `pyhook_forge.py gen` emits a bootstrap that
wires every 2-arg callable in the target module and returns a forced tuple; the
real result is used untouched when it is already valid, so feature lists stay
consistent with what the app expects.

**JWT** — three distinct server bugs, not one. Try all variants from `forge`
first; if the server pins `alg`, `confuse` sends HS256 signed with the public
key bytes; if it resolves `kid` into a path, `kid --inject ../../../../dev/null`
selects an empty key.

**Serial key** — `fingerprint` answers "is there a secret at all?" A key that is
a pure function of the machine id (no secret) means the keygen is `gen
--scheme checksum`. A key that needs a secret embedded in the client means grep
the binary and use `--scheme hmac`. A signature-based key is not forgeable —
switch to `pepatch.py` / `pyhook_forge.py`.

## Notes that save time

- `pepatch.py` writes `<file>.bak` once and recomputes the PE checksum after
  every write.
- The hook generator preserves descriptor types: wrapping a `staticmethod` as a
  plain function silently changes the call convention (self arrives) and the
  wrapper then forges on a `TypeError` instead of on a real verdict.
- The hook must load **before** the license manager imports and must not wrap
  the app's boot method — anti-tamper compares that frame on some builds.
- `keygen_template.py` normalizes keys (`-` stripped, upper-cased, base32), so
  grouping differences do not produce false negatives.
- On Windows, `pepatch.py` on a system exe needs admin (write to Program Files);
  work on a copy in a user directory.
