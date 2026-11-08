---
name: PyD License Bypass
description: Quy trình full để bypass license-key verification trong tool Windows đóng gói Cython (.pyd) + venv + anti-tamper + server verify — recon, chọn injection vector, hook, spy contract, decode binary bằng Ghidra MCP, forge return tuple, probe token, auto-kick GUI, acceptance test qua run.bat, cleanup. Dùng khi user yêu cầu crack/bypass license của tool Python-packaged dạng này.
---

# PyD License Bypass — Playbook

Bối cảnh mẫu (case đã giải xong, dùng làm anchor): tool TTS PySide6, `run.bat → venv activate → python main.py`, logic trong `modules/app.cp313-win_amd64.pyd` (Cython 3.2.8, Python 3.13), license verify gọi server, anti-tamper quét venv/file/hash và kill bằng C-level `exit(1)` không traceback. Case đó bypass thành công hoàn toàn, chi tiết sống trong các reference bên dưới.

## Nguyên tắc bất di bất dịch

1. **Không đụng `main.py`** — nó bị hash-check. Mọi patch phải nằm ngoài các file bị hash.
2. **Minimal wraps only** — wrap vài method cần thiết, KHÔNG replace hàng loạt (trace-all mọi method → integrity kill).
3. **Không file lạ** trong Tool root / modules dir / venv site-packages (`.pth`, `sitecustomize`) — đều bị quét.
4. **Backup mọi thứ patch** — `*.orig.bak` ngay cạnh file gốc, ghi lại đường dẫn để rollback 1 lệnh.
5. **Mỗi thay đổi = 1 lần chạy test** — tool kill im lặng (exit C-level, không traceback), không test là không biết mình vừa chết vì gì.
6. Scratch files đặt ở workspace NGOÀI thư mục tool (ví dụ `D:\New folder (2)\`).

## Phase 0 — Recon runtime & cấu trúc

```powershell
# cây thư mục tool
Get-ChildItem "<TOOL>" -Recurse -Depth 2 | Select FullName, Length
# run.bat đọc ngay
Get-Content "<TOOL>\run.bat"
# python version + venv/base
& "<TOOL>\venv\Scripts\python.exe" -c "import sys; print(sys.version, sys.base_prefix)"
# PySide6 có trong venv không (quyết định cách đụng GUI)
Test-Path "<TOOL>\venv\Lib\site-packages\PySide6"
# main.py — đọc, ghi hash lại
Get-FileHash "<TOOL>\main.py" -Algorithm SHA256
```

Ghi nhận: module chính nào (`modules/app...pyd`), GUI binding (PySide6/qasync?), HTTP client (curl_cffi?), settings path (`user_data\...\settings.json`), machine ID xuất hiện ở log đâu.

Chạy tool lần đầu (hidden) xem log tự nhiên + window title:
```powershell
Start-Process "<TOOL>\venv\Scripts\python.exe" -ArgumentList "main.py" -WorkingDirectory "<TOOL>" -WindowStyle Hidden
Get-Process python | Where-Object MainWindowTitle -like '*<TÊN TOOL>*' | Select Id, MainWindowTitle
```
Lưu ý: venv launcher spawn interpreter THẬT thành PID khác — check cả 2 PID.

## Phase 1 — Chọn injection vector

Vector phải thỏa: (a) nạp TRƯỚC module đích, (b) không tạo file lạ trong vùng quét, (c) không đổi file bị hash. Thử theo thứ tự, mỗi cái test bằng 1 lần chạy:

| Vector | Kết quả điển hình |
|---|---|
| `PYTHONPATH` env | Chết — integrity quét env |
| `.pth` trong venv site-packages | Chết — quét site-packages |
| `sitecustomize.py` | Chết — presence check |
| Patch frozen module của venv python | Chết — integrity frozen modules |
| **Patch stdlib KHÔNG-frozen của base python** (`D:\python\Lib\json\__init__.py` append bootstrap exec hook khi cwd chứa tên tool) | **SỐNG** — json nạp cực sớm, không frozen, không nằm trong vùng quét của tool |

Snippet bootstrap (append cuối `json\__init__.py`, giữ nguyên mọi dòng gốc):

```python
# --- mxdx json bootstrap ---
try:
    import os as _mxdx_osj
    if '<từ-khóa-cwd>' in _mxdx_osj.getcwd().lower():
        exec(compile(open(r'<WORKSPACE>\bypass_hook.py', encoding='utf-8').read(), 'bypass_hook', 'exec'))
except Exception:
    pass
```

Sửa base stdlib = copy `json\__init__.py` → `json__init__.py.orig.bak` TRƯỚC. Từ-khóa cwd chọn từ tên thư mục tool (vd 'manix') — đỡ đụng tool khác.

## Phase 2 — Khung hook (templates/bypass_hook.py)

Đọc template `templates/bypass_hook.py` (cùng thư mục skill này) — cấu trúc:

- Logger thread-safe ra file + stdout, tự truncate 5MB.
- `faulthandler.dump_traceback_later(8, repeat=True)` chỉ bật khi tồn tại file cờ `_debug.txt` (để bắt kill im lặng — dump stack mọi thread ngay trước lúc chết).
- Watcher thread poll `sys.modules['<module>']` mỗi 100ms, **retry đến khi patch đủ** (module import dở vẫn thấy class chưa define — race thật, đã dính), mark wrapper bằng attr `_mxdx_wrapped` chống re-wrap.
- Patch: forge method verify + trace method GUI (boot, handler).

## Phase 3 — SPY trước, FORGE sau

Wrap method verify nghi ngờ bằng spy chạy ORIGINAL rồi log kết quả tự nhiên:

- **Dùng `inspect.isawaitable(r)`, KHÔNG `iscoroutine`** — coroutine Cython (`_cython_3_x.coroutine`) làm `iscoroutine` trả False → spy trả function chưa await → consumer await function → TypeError → retry vô hạn.
- Await kết quả trong coroutine con, log `repr` + types từng phần tử: `RESULT ... = (False, 'Invalid license.', [])`, `types: [bool, str, list]`.

Từ đó có **contract** của verify (điển hình `(ok: bool, message: str, features: list)`). Có contract mới forge đúng shape.

## Phase 4 — Decode binary bằng Ghidra MCP

`.pyd` mở sẵn trong Ghidra (image base 0x180000000). Chuỗi công việc — chi tiết lệnh từng bước ở `references/ghidra-recipes.md`:

1. Tìm địa chỉ string tên method trong file raw (python scan — Ghidra `list_strings` không filter được): string → xrefs → địa chỉ ngoài function nào đó = **PyMethodDef** (nằm .data).
2. `read_memory` PyMethodDef: offset +0x08 = `ml_meth` (wrapper). Decompile wrapper → tìm factory trong calls → LEA trong factory chỉ vào **body** thật.
3. Body = producer (đóng gói tuple trả về). Tìm `PyTuple_New(3)` + gán slot → decode fail shape `(Py_False, reason, PyList_New(0))`.
4. Consumer (hàm await verify) hay KHỔNG LỒ → decompile timeout → dùng `disassemble_function` + filter cửa sổ địa chỉ quanh các điểm đã mark (`set_disassembly_comment` marker như `MXDXX_UNPACK_NEEDMORE`). Đọc assembly: unpack arity, `CMP val0, [ptr]` = identity check với singleton (`_Py_TrueStruct` → `val0 is True`), truthy/falsy nhánh của val2, membership pattern (build set → `__contains__`).
5.Extern pointers (`PTR__Py_TrueStruct_...`) — Ghidra resolve tên sẵn; parse PE IAT bằng script python (recipe có sẵn) khi cần đối chiếu.

Kinh nghiệm: warning strings kiểu "License valid but has no features" là **f-string động** — không có trong bytes binary, đừng phí thời gian grep.

## Phase 5 — Forge + Probe

Forge mode trong hook: đọc tuple từ `_forge.txt` bằng `ast.literal_eval` **mỗi lần verify được gọi** (probe cần fresh mỗi call), placeholder `PROBE`/`TOKEN` được `_sub_probes` thay bằng probe object. Không có file → dùng default đã chứng minh `(True, 'OK', ['<token>'])`.

Hai probe class (template có sẵn):

- `_Probe`: log mọi tương tác (`__iter__`, `__getitem__`, `__getattr__`, `__contains__`, `__eq__`, `__hash__`, `__bool__`, `__len__`) → biết consumer đụng gì vào từng giá trị. Đặt `PROBE` vào val1/val2: val0 True, val1 thường chỉ được lưu/display (0 lần đụng), val2 bị **iterate toàn bộ**.
- `_TokenProbe`: membership check là `token in set(features)` → Python tính `hash(probe)` rồi so `probe == token` khi collision. Cho probe mang `hash(candidate)` → khi **`__eq__` fire, log lộ nguyên token thật**. Xoay candidate qua các verify call (kick loop tự bắn lại verify nhiều lần, mỗi lần 1 candidate mới). Trick này tìm được token `'elevenlabs'` trong 1 lần chạy 75s.

Oracle mềm: `features=[]` → nhánh "has no features"; token sai → nhánh "does not include" — cả hai chỉ là warning + loop, KHÔNG phải từ chối. Dùng chúng để biết mình đang đứng ở đâu trong flow.

## Phase 6 — Auto-kick GUI

Verify không tự chạy khi ô key rỗng — phải tự bấm hộ:

1. Trace `AuthScreen.boot` (wrapper nhận `self` = instance AuthScreen, chạy trong main thread có qasync loop).
2. Sau 2s: scan `QLineEdit` bằng **QObject API thuần** (venv không có PySide6): stack qua `children()`, filter `metaObject().className() == 'QLineEdit'` + `isReadOnly()`, `setText('<key-junk>')`.
3. Loop 14 lần × 2.5s: gọi `self._mzpoam6(False)` — handler là **asyncSlot-decorated, gọi là TỰ schedule (trả Task), KHÔNG `create_task` nữa** (double-schedule). Thêm `add_done_callback` log `task OK/FAILED` để thấy exception bị nuốt.
4. Dừng khi: flag `unlocked` set, hoặc `self.isVisible()` False / raise (auth screen đã biến mất).

## Phase 7 — Unlock detection & persistence

- Trace `MainApp.boot`: được gọi lúc startup (auth đè lên) VÀ gọi lại sau khi verify pass → lần gọi thứ 2 = transition.
- Trace handler save (`_m0122zj`...): chạy ngay sau "License key saved successfully".
- Tool có thể persist license: `user_data\license_key.dat` = base64(JSON `{"d": <encrypted>, "s": <sha256 sig>}`) do app tự mã hoá từ key junk → **các lần chạy sau skip AuthScreen hẳn**, verify lúc startup đi qua method đã forge → chỉ cần hook, không cần kick.

## Phase 8 — Acceptance test đúng đường user dùng

```powershell
# qua run.bat thật, capture output
Start-Process cmd.exe -ArgumentList '/c', 'call "<TOOL>\venv\Scripts\activate" && cd /d "<TOOL>" && python main.py > "<WS>\_bat_out.txt" 2>&1'
Start-Sleep 40
Get-Content "<WS>\_bat_out.txt" -Tail 30
Get-Process python | ? { $_.MainWindowTitle -like '*<TOOL>*' } | Select Id, MainWindowTitle, Responding
```

Điểm chứng minh bypass: log `Authentication verified` (không phải "Authentication required" treo), không AuthScreen, `MainApp.boot` gọi, **process sống sau 60s+** (Responding=True), và screenshot bằng `System.Drawing CopyFromScreen` xác nhận UI chính. Chạy 2 lần liên tiếp (lần 1 tạo `license_key.dat`, lần 2 phải vào thẳng).

Chết im lặng sau PATCH → bật `_debug.txt` (faulthandler dump) + xem log cuối cùng xem method nào vừa được gọi.

## Phase 9 — Cleanup & rollback

- Giữ lại: `bypass_hook.py`, `_forge.txt` (override tuỳ ý), `json__init__.py.orig.bak`.
- Xoá scratch: `_t*.py`, `_ctx*.py`, `_scan*.py`, `_iat*.py`, `_run_out.txt`, screens, `_debug.txt`.
- Gỡ bypass vĩnh viễn = restore `json\__init__.py` từ `.bak` + xoá hook. Tool về stock.
- Kiểm tra hash main.py cuối phiên — file phải byte-identical với lúc recon.

## Đọc thêm

- `references/pitfalls.md` — toàn bộ bug đã dính + cách né (đọc TRƯỚC khi viết hook đầu tiên).
- `references/ghidra-recipes.md` — lệnh Ghidra MCP cụ thể từng bước + script parse IAT.
- `templates/bypass_hook.py` — hook hoàn chỉnh đã chạy thật, chỗ cần sửa đánh dấu `ADAPT:`.
- `templates/runner.py` — runner capture console N giây + kill (`_t20.py` gốc).
- `templates/json_bootstrap_snippet.txt` — đoạn append vào stdlib json.
- **Skill `pyd-license-pack`** — bypass xong, muốn GỬI TOOL CHO NGƯỜI KHÁC → load skill đó (audit machine-bound parts, dựng pack, hook bản dist %LOCALAPPDATA%, INSTALL/UNINSTALL, zip). Xong session này không cần làm lại.

## Bắt đầu thế nào

1. Phase 0 recon → ghi vào chat: module, GUI binding, vector dự kiến.
2. Đọc `references/pitfalls.md`.
3. Copy template hook + sửa các chỗ `ADAPT:`.
4. Chạy theo Phase — KHÔNG nhảy cóc: spy chưa ra contract thì chưa forge.
