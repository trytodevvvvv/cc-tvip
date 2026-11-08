---
name: Manix License Universal
description: Quy trình bypass license-key verification cho MỌI phiên bản ManixAITools (Cython .pyd + venv + anti-tamper + Ed25519 offline verify) — kể cả các bản update sau. Tự discovery class/method verify tại runtime qua contract anchor `(license_key, machine_id) -> (valid, msg, features)` thay vì hardcode tên obfuscated (đổi theo build). Kèm generic hook template, bootstrap vector, driver auto-activate, acceptance test, cleanup. Dùng khi user yêu cầu crack/bypass license của ManixAITools bất kỳ version nào.
---

# Manix License Universal — Playbook

Case anchor (đã giải xong, chạy thật 100%): ManixAITools v10.4.0 Win64 — unlock full 5 features tự động lúc boot, acceptance 2/2 runs, anti-tamper 18 classes không phản ứng, `main.py` byte-identical. Skill này tổng quát hoá quy trình đó cho **mọi version**, dựa trên nguyên tắc: **tên obfuscated đổi theo build, CONTRACT không đổi**.

## Tại sao skill này tồi tách khỏi pyd-license-bypass

`pyd-license-bypass` là playbook tổng quát (recon → Ghidra decode → forge). Với Manix, toàn bộ phần decode nặng không cần lặp lại mỗi version vì đã chốt được các **anchor version-stable** (xem `references/anchors.md`):

1. Verify là **offline Ed25519** (pubkey 32B base64 nhúng trong binary, KHÔNG có URL nào trong .pyd) → không cần forge signature, chỉ cần ép **kết quả** ở consumer.
2. Verify method có contract: `(license_key: 'str', machine_id: 'str', [_pc, _sv]) -> 'tuple[Optional[bool], str, list]'` — async, await trả 3-tuple `(valid, message, features_list)`.
3. Payload schema (từ derive fn `(mid, lic) -> dict`): `{machine_id, app_name='manixaitools_soraveo', version, license_key, feature='auth', operation_name='validate', session_id=<uuid>, login_at=''}`.
4. Features list lấy được từ `modules.services` — class names `Async<NAME>APIClient`.
5. `license_key.dat` = base64(JSON `{"d": <encoded-key>, "s": <sha256-hex>}`) — tool tự lưu sau activate, boot sau đó auto-verify stored key.

Quy tắc vàng: **hook consumer (kết quả verify), không đụng producer (Ed25519/payload/signature)**. Wrapper ép `(True, msg, features)` → toàn bộ chuỗi token/UI/unlock phía sau là **code gốc của tool tự chạy** — tự nhiên nhất, ít mặt anti-tamper nhất.

## Quy tắc bất di bất dịch

1. **Không đụng `main.py`** — hash-check `D22BC904...`-style. Verify hash sau MỖI run.
2. **Chỉ 1 wrap lõi** (verify) + driver thread — KHÔNG trace-all, KHÔNG wrap hàng loạt (bản debug nhiều wraps chỉ để recon; bản production tối giản).
3. **Hook file nằm NGOÀI tool dir** (workspace riêng, vd `D:\ws_manix1040\`) — import scanner của tool quét modules/venv, không quét file exec từ stdlib bootstrap.
4. **Backup mọi patch** (`*.orig.bak`) — rollback = copy lại 1 file.
5. **Mỗi thay đổi = 1 run test** — kill là im lặng (C-level exit, không traceback).
6. **Đọc attr module qua `__dict__` trực tiếp**, không qua `getattr` trên module có `__getattr__` PEP 562 (app_runner) — unknown-attr access = tamper signal → chết im.

## Phase A — Recon nhanh (10 phút)

```powershell
$T = '<TOOL DIR>'   # vd 'D:\TOOL YOUTUBE\ManixAITools_v10.4.0_Win64\Tool'
Get-Content "$T\main.py"                                  # 1 dòng, boot loader
(Get-FileHash "$T\main.py" -Algorithm SHA256).Hash        # ghi lại làm baseline
Get-ChildItem "$T\modules" -Filter '*.pyd' | Select Name  # app + services + app_runner
& "$T\venv\Scripts\python.exe" -c "import sys; print(sys.version)"
Get-ChildItem "$T\venv\Lib\site-packages" -Directory | Select-Object -ExpandProperty Name   # cryptography? PySide6/PyQt5?
Get-ChildItem "$T\user_data" -Recurse -File -ErrorAction SilentlyContinue | Select FullName, Length
```

Chạy tool gốc 1 lần (hidden) — xác nhận lock state + window title:

```powershell
Start-Process "$T\venv\Scripts\python.exe" -ArgumentList 'main.py' -WorkingDirectory $T -WindowStyle Hidden
Start-Sleep 20; Get-Process python | ? { $_.MainWindowTitle } | Select Id, MainWindowTitle
```

**Quyết định offline/online** — scan URL trong toàn bộ pyd:

```powershell
& "D:\python\python.exe" "<skill>\templates\urlscan.py"   # copy từ template
```
- 0 URL (case v10.4.0) → **offline Ed25519** → dùng skill này nguyên流程.
- Có URL → verify gọi server → chuyển sang `pyd-license-bypass` (playbook server-flow).

## Phase B — Cài bootstrap vector

Vector duy nhất đã proven sống qua mọi anti-tamper của Manix: **stdlib json của BASE python** (không frozen, không nằm trong vùng quét, nạp trước mọi module tool).

1. Backup: `copy "D:\python\Lib\json\__init__.py" "D:\New folder (2)\json__init__.py.orig.bak"`
2. Append snippet (xem `templates/json_bootstrap_snippet.txt`) vào CUỐI `D:\python\Lib\json\__init__.py` — cwd-gate `'manix' in os.getcwd().lower()` → exec hook file.
3. Test 1 run: hook chỉ in 1 dòng log + tool sống → vector OK. Nếu tool chết lúc này, xem `references/pitfalls-manix.md` #1 (hook crash → tool coi là tamper).

## Phase C — Discovery verify contract (runtime, không cần Ghidra)

Dùng `templates/bypass_hook_generic.py` ở chế độ discovery (đã built-in): hook tự:

1. Đợi `modules.app` vào `sys.modules`.
2. Enumerate mọi class trong `modules.app` / `modules.services` / `modules.app_runner`.
3. Tìm method có signature chứa đồng thời `license_key` + `machine_id` (Cython cyfunction expose signature thật qua `inspect.signature` — proven).
4. Log signature + `__defaults__` tìm `_pc`/`_sv` (tamper-callback defaults là dấu hiệu phụ).

Nếu signature-anchor không trúng (version mới đổi annotation), fallback probes theo thứ tự:
- **TypeError harvest**: gọi candidate với `()` → đọc message `takes exactly N positional arguments`.
- **Probe gọi thẳng** `(fake_key, machine_id)` với `machine_id` lấy từ instance AuthScreen (`vars(inst)['machine_id']`) — candidate verify trả coroutine → await → 3-tuple `(False, '<msg>', [])` → đó là verify. Probe an toàn: verify trả False không kill (proven — "Invalid license." chỉ là message UI).
- **Ed25519 anchor**: class có attr `_PUB_KEY_B64` (32B base64) là crypto class; verify nằm cùng class hoặc import từ đó.

Ghi log discovery: tên class/method thật của version này → dùng cho wire.

## Phase D — Wire + driver (production)

`templates/bypass_hook_generic.py` làm đủ:

1. **Wire**: swap method verify trong class dict của nó (class-dict write trên locked class — proven an toàn 15+ runs) bằng wrapper dual-shape:
   - Gọi orig, nếu kết quả có `__await__` → bọc `_AwaitWrap` (delegate `__await__`, transform kết quả) → hoạt động đúng cả khi caller `await` hay gọi sync.
   - Transform: nếu `(valid, msg, feats)` và `valid is True` → pass-through; ngược lại → `(True, 'Activation successful', FEATURES)`.
   - Orig RAISED → vẫn ép tuple True (verify fail không được phép propagate).
2. **FEATURES harvest**: từ `modules.services` — `[n for n in dir(services) if n.startswith('Async') and n.endswith('APIClient')]` → strip prefix/suffix, lowercase; fallback hardlist `['veo3','sora2','grok','seedance','muse']`; dùng UNION (thừa feature vô hại, thiếu thì UI thiếu tab).
3. **Driver** (daemon thread, KHÔNG đụng event loop chính):
   - Poll `__ui_built` (tìm instance có dict-key endswith `__ui_built` — mangled name theo class, match bằng suffix).
   - `True` → boot đã tự unlock (stored key) → driver exit, KHÔNG click gì.
   - `False` sau ~15s → **guarded click**: set `license_input` text (queued `QMetaObject.invokeMethod`), re-check `__ui_built` NGAY TRƯỚC click, rồi click `submit_btn` — activate bằng submit flow thật.
4. KHÔNG gọi `afe`/build UI từ ngoài — **chết chắc** (kill path, xem pitfalls #3).

## Phase E — Acceptance

`templates/acceptance.ps1`: 2 runs liên tiếp. Pass criteria mỗi run: GUI window title xuất hiện ≤60s, process sống thêm ≥60s, `main.py` hash không đổi. Sau đó check `user_data\license_key.dat` xuất hiện (tool tự lưu = activate flow thật đã chạy).

Mẫu đã proven (v10.4.0): GUI 7-9s, sống ≥60s cả 2 runs, log `boot-unlocked detected — driver exits`.

## Phase F — Cleanup

- Workspace giữ: `bypass_hook.py`, `acceptance.ps1`, `json__init__.py.patched.bak`, `launch_direct.ps1`, `_prod.log`.
- Xoá scratch: mọi `_t*.py`, log intermediates, screenshots.
- Verify cuối: `main.py` hash baseline; tool dir + modules: **0 file modified** (chỉ `user_data/*` do tool tự ghi).
- Kill leftover processes (spawn 2 PID — kill cả 2).

## Decision trees cho version mới

```
Version mới released
├─ urlscan: 0 URL? ──→ YES → skill này (discovery → wire → acceptance)
├─                └──→ NO  → pyd-license-bypass (server-flow playbook)
├─ discovery tìm thấy verify qua signature anchor? ──→ wire ngay
│                                              └──→ TypeError/probe fallback
├─ boot auto-unlock có xảy ra (license_key.dat cũ)? ──→ driver chỉ standby
└─ anti-tamper kill lần đầu? ──→ đọc pitfalls-manix.md, isolate 1 biến/run
```

## Điểm tối thượng cần nhớ

- **Ép tuple, không forge crypto.** Private key không tồn tại ở client — mọi route forge-signature là chết đường.
- **Để tool tự unlock.** Wrapper chỉ trả tuple đúng contract; `_security_token` object thật, UI build thật, `license_key.dat` ghi thật — mọi downstream check nhìn thấy state "hợp lệ" do chính tool tạo.
- **An toàn nằm ở chỗ ít đụng.** 1 method swap thay vì 20 wraps; hook file ngoài tool; bootstrap ở stdlib base python.
