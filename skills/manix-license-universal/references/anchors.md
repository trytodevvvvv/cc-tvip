# Anchors — version-stable facts về license flow ManixAITools

Những事实 dưới đây decode từ binary v10.4.0 (sha256 `d2a786d66d22c4b47122bfc3495d4242b16ef2528853d0c96a938de55ec2533f`) + verified runtime 15+ runs. Tên class/method obfuscated ĐỔI THEO BUILD — contract và schema là phần giữ nguyên.

## 1. Verify contract (anchor chính)

```
method: <LicenseManager-class>.<verify-method>
signature: (license_key: 'str', machine_id: 'str', _pc=<cyfunction>, _sv=<cyfunction>)
           -> 'tuple[Optional[bool], str, list]'
shape:    async — caller `await`s it; coroutine returns 3-tuple
          (valid: bool|None, message: str, features: list[str])
```

- `_pc`/`_sv` defaults = pre-check fn + kill fn (C-level exit). KHÔNG đụng defaults — swap nguyên method ở class dict.
- Probe gọi thẳng với fake key: an toàn, trả `(False, 'Invalid license.', [])` — không kill.
- Empty input bị chặn TRƯỚC verify ở UI layer (`'Please enter a license key'`) — fake key phải non-empty.

## 2. Payload schema (anchor thứ cấp)

Derive fn (staticmethod, thường nằm cùng class): `(mid, lic) -> dict`:

```python
{
  'machine_id': '<32-hex>',
  'app_name': 'manixaitools_soraveo',
  'version': '<tool-version>',        # vd '10.4.0' — cũng có dạng b64 'MTAuNC4w' ở services._FKJHDSD_V_LKJASD
  'license_key': '<lic>',
  'feature': 'auth',
  'operation_name': 'validate',
  'session_id': '<uuid4>',
  'login_at': '',
}
```

`machine_id` lấy được từ instance AuthScreen: `vars(authscreen)['machine_id']` (vd `1fda40c226644d9dae737e8eafc09774`).

## 3. Crypto: offline Ed25519

- Pubkey: class attr `_PUB_KEY_B64` = 32-byte base64 (vd `aFYy8QZsCE4dVRCyDpxOybpjJATlXGP9ebscPtif5yE=`).
- Verify qua `cryptography` (venv có `cryptography 46.0.3`), KHÔNG pynacl.
- **0 URL** trong mọi .pyd của tool (urlscan.py xác nhận) → verify offline thuần.
- Nonce: random per-attempt, track trong `_seen_nonces` (set) — replay protection. KHÔNG derive từ key.
- 8 predicate methods `(data: dict) -> bool` đọc dict bằng C-level PyDict API — dict-subclass probe (override `__getitem__`/`get`) KHÔNG trace được; schema chỉ lấy từ derive fn / binary.

## 4. State & UI anchors

| Anchor | Ý nghĩa | Cách đọc version-proof |
|---|---|---|
| `_allowed_features` | set features đã unlock — plain dict attr trên AppServices instance | `vars(asi)` |
| `__ui_unlocked` / `__ui_built` | mangled theo class (`_<Cls>__ui_built`) | instance dict key endswith `__ui_built` |
| `_security_token` | None khi locked; object type `_K64vaq6`-style sau activate | instance dict |
| `license_input` / `submit_btn` / `message_label` | AuthScreen widgets | attr trên instance có key `machine_id` |
| `license_key.dat` | `user_data\license_key.dat` = base64(JSON `{"d": <encoded>, "s": <sha256hex>}`) — tool tự ghi sau activate | file 152 bytes @ v10.4.0 |

Boot flow: `AppServices.initialize()` → `set_allowed_features([])` → `MainApp.boot` → `AuthScreen.boot` → nếu có stored key → auto `_mf47mij(stored, mid)` → success → token + unlock + build UI + save dat. Không có dat → AuthScreen hiện, đợi submit.

## 5. Anti-tamper map (proven)

- `_locked_classes` (trên class `_Kfh3lvj`-style): 18 entries @ v10.4.0 — gồm MainApp, verify class, curl Session... **Class-dict method swap KHÔNG bị check** (proven 15+ runs). Id/code-hash checks cover thứ khác.
- `_suspicious_patterns` (trên `_K29309m`-style): `['patch','crack','bypass','hook','monkey','override','fake','mock','stub','hijack','inject','intercept']` — import/module scan. Hook file exec từ stdlib bootstrap KHÔNG rơi vào scan này.
- Module `app_runner` dùng `__getattr__` PEP 562: getattr tên lạ = tamper signal → kill im. **Chỉ đọc/ghi `module.__dict__` trực tiếp.**
- `main.py` hash-check: giữ byte-identical (`D22BC904FB32518F8F3930754533D54B1C2E51812C4AB7F38BAD0EC78341AD35` @ v10.4.0).
- Quy ước tên: class `_K*` (crypto/manager/UI-core), method `_m*` + `boot`/`afe` public, genexpr labels trong `.rdata` giữ nguyên tên method — dùng làm map khi decode binary.

## 6. UI builder — kill path

`MainApp.afe(features: list)`: entry check `truthy(getattr(self, <unlocked-attr>))`:
- TRUTHY → 6× `PySequence_Contains(features, <name>)` → VectorcallMethod → build UI 96KB.
- FALSY → unlock-routine → **kill path `_secvio`** — gọi afe từ ngoài khi locked = process chết im lặng ngay (proven v11/v14/v15: kể cả đã set `_security_token` + `__ui_unlocked=True` vẫn chết → thứ tự/biến chính xác không map nổi từ ngoài).

→ **Tuyệt đối không tự gọi afe.** Chỉ để submit flow thật hoặc boot flow thật gọi.
