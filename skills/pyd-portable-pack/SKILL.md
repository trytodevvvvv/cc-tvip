---
name: PyD Portable Pack
description: Quy trình đóng gói PORTABLE (variant A — zero-install) cho tool Python (Cython .pyd) đã bypass license xong — nhúng python runtime vào pack, topology venv thật + stdlib tách base, json bootstrap nằm trong runtime CỦA pack, hook portable qua _mxdx_dir, START.bat self-heal, test E2E từ extract rồi zip. Người nhận chỉ giải nén + chạy: không python, không internet, không đụng hệ thống. Dùng KHI bypass đã chạy thật (xem pyd-license-bypass) và cần pack portable. Skill này ĐỘC LẬP — không phụ thuộc pyd-license-pack.
---

# PyD Portable Pack — Playbook đóng gói portable (variant A)

Điều kiện vào: bypass ĐÃ XONG và đang chạy thật trên máy dev — biết forge method, success tuple, flow unlock, hook dev hoạt động (`PATCH COMPLETE` xác nhận). Chưa xong: chạy `pyd-license-bypass` trước. Skill này chỉ lo **đóng gói portable**: biến setup máy-dev thành một pack người nhận **giải nén → chạy**, không cài gì.

Case anchor: ManixAI ElevenLabs v2.0.0 → `ManixAI_Portable_Pack.zip` 91.3MB (nguồn 244MB). Đã test trọn vẹn: 2/2 fresh-run unlock từ pack + 1 run từ extract zip + test path-có-space.

## Bản chất variant A (đọc trước khi làm)

| | Portable (skill này) | Lite online (pyd-license-pack variant B) |
|---|---|---|
| Máy đích cần | Chỉ Windows x64 + Chrome | Python 3.13 x64 + internet ~250MB |
| Đụng hệ thống | **KHÔNG** — json patch nằm trong runtime CỦA pack | Patch json base python người nhận (backup + admin) |
| Kích thước | ~90–250MB | ~2MB |
| Gỡ cài | Xoá folder = sạch | Chạy uninstaller |
| Rủi ro chính | Topology runtime (pitfalls #1–#5) | Môi trường đích |

Nguyên tắc sở định: **mọi thứ tool cần phải nằm trong pack; pack không được đụng gì ngoài folder của nó.** Xoá folder = gỡ sạch hoàn toàn.

## Phase 0 — Survey điều kiện

```powershell
# base python 3.13 x64 để làm runtime (khớp phiên bản pyd yêu cầu — .pyd có tag cp3XX)
& "D:\python\python.exe" -V

# kích thước base python — prune được gì
$s = (Get-ChildItem "D:\python" -Recurse -File | Measure-Object Length -Sum).Sum/1MB
"base full: {0:N1} MB" -f $s   # case anchor: 7.3GB (site-packages của dự án khác) → core ~150MB

# tool gốc chạy thật qua hook dev chưa (điều kiện vào)
# → chạy tool, thấy PATCH COMPLETE trong hook log thì mới bắt đầu
```

Phần core runtime cần giữ: `python.exe`, `python*.dll`, `vcruntime*.dll`, `DLLs\`, `Lib\` (đã prune). Phần BỎ khỏi runtime: `Lib\site-packages` (cài riêng vào venv), `Lib\test`, `Lib\idlelib`, `Lib\turtledemo`, `Scripts\`, `Doc\`, `include\`, `libs\`, `share\`, `tcl\`, mọi `__pycache__`.

## Phase 1 — Fix requirements (orphan deps)

Giống Phase 0 của pyd-license-pack: `pip freeze` trong venv dev, đối chiếu `requirements.txt` author, package nào `Required-by:` rỗng nhưng có mặt = dep trực tiếp bị quên → include. pyd obfuscated grep không chứng minh được gì (constants encrypted) — **mặc định include tất cả orphan**. Case anchor: `capstone` + `pefile` (anti-tamper parse PE + disassembly).

Pin cứng `==` đúng combo đã test. Lưu thành `requirements.txt` cạnh build script.

## Phase 2 — Build layout (template `build_portable.py`)

ADAPT block PARAMS rồi chạy **một lần trên máy dev**. Script làm 6 việc — **đừng "tối ưu" lại từng bước**, mỗi cái đều có lý do được máu mua:

1. **robocopy Tool stripped**: loại `venv`, `__pycache__`, `license_key.dat`, `install.bat` của author + xoá `user_data\elevenlabs\workflows\*` + `workflow_order.json` (state máy dev, `output_dir` absolute lộ cấu trúc máy dev — pitfall #6).
2. **robocopy base python pruned** → staging `_rt\`.
3. **TÁCH TOPOLOGY VENV THẬT** — phần quan trọng nhất, pitfalls #1/#5:
   - `Tool\venv\Scripts\` nhận `python.exe`, `pythonw.exe`, `python3.dll`, `python313.dll`, `vcruntime140.dll`, `vcruntime140_1.dll` — đây là cách venv THẬT bố trí; exe ở chỗ khác = `sys.prefix` sai.
   - `Tool\venv\Lib\site-packages\` (rỗng, chờ pip) + `Tool\venv\pyvenv.cfg`.
   - **stdlib (`Lib\`) + `DLLs\` (+ `tcl\` nếu có) → `pack\base\` — NGOÀI cây Tool.** Không gộp. Checkpoint anti-tamper sau init kiểm tra topology: prefix phải nằm trong cwd của tool, stdlib patched phải nằm ngoài (chính xác như venv gốc của tool: venv trong Tool, base ngoài).
4. **pyvenv.cfg TRƯỚC pip** (pitfall #4): `home = <pack>\base` + `include-system-site-packages = false`. Thiếu file này exe KHÔNG phải venv → hút site-packages HỆ THỐNG vào interpreter (sitecustomize/.pth của dự án khác máy dev nạp vào — case anchor bắt qua `[SC] LOADED argv0= -c` in ở stdout), pip cài sai chỗ.
5. **ensurepip + pip install** vào `venv\Scripts\python.exe`. Sau đó **sanity assert** (pitfall #13): prefix phải end `Tool\venv`, `json.__file__` phải nằm trong `pack\base`, import 1 package nặng (PyQt5) phải OK.
6. **Bootstrap json block** vào `base\Lib\json\__init__.py` (Phase 3) + copy hook + START.bat + setcfg.ps1 + README.

## Phase 3 — Bootstrap json block (quy tắc sống còn)

Append vào CUỐI `base\Lib\json\__init__.py` (pristine giữ lại làm backup):

```python
# --- mxdx json bootstrap ---
try:
    import os as _mxdx_osj
    if _mxdx_osj.path.exists(_mxdx_osj.path.join(_mxdx_osj.getcwd(), 'modules', '<main>.pyd')):
        _mxdx_hook = _mxdx_osj.path.abspath(_mxdx_osj.path.join(_mxdx_osj.getcwd(), '..', 'hook', 'bypass_hook.py'))
        _mxdx_dir = _mxdx_osj.path.dirname(_mxdx_hook)
        exec(compile(open(_mxdx_hook, encoding='utf-8').read(), 'bypass_hook', 'exec'))
except Exception:
    pass
```

Quy tắc từng chữ:
- **Gate = MARKER FILE** (`modules\<main>.pyd` trong cwd), KHÔNG tên folder — người nhận extract/rename vào đâu cũng được (pitfall #7).
- **Hook path RELATIVE** theo cwd (`..\hook\bypass_hook.py`) → pack relocatable, không hardcode máy ai cả.
- **`_mxdx_dir` set TRƯỚC exec**: exec'd code không có `__file__` — hook cần thư mục của nó cho log/forge/debug, phải đưa vào qua global.
- **Mọi call qua `_mxdx_osj.*`** — block chỉ import `os as _mxdx_osj`; một dòng `os.path.exists(...)` bare = NameError bị except của block nuốt → hook im lặng KHÔNG NẠP mà json vẫn import "thành công" (pitfall #3).
- Verify: `compile(open(jp).read(), 'x', 'exec')` sau khi append.

## Phase 4 — Hook portable variant

Từ hook dev/dist, đổi đúng 4 thứ (giữ toàn bộ logic — đừng viết lại):

1. `_HOOK_DIR = globals().get('_mxdx_dir', <fallback>)` — không `%LOCALAPPDATA%` nào cả. Log/forge/debug file đều derive từ `_HOOK_DIR`.
2. **GỠ wrap `MainApp.boot`** (pitfall #2): mere presence của wrapper này tại checkpoint anti-tamper làm process exit 1 im lặng khi hook nạp TRƯỚC checkpoint (json exec sớm hơn import-time của install-venv). Forge `_K7tdcvc._mw7yihq` + wraps AuthScreen (`boot` + handlers) đủ full unlock: auth → kick điền key → forge → verified → save accepted.
3. Success-condition watcher = `(forge >= 1 AND AuthScreen.boot wrapped)` → log `PATCH COMPLETE` (2 elements, không phải 3).
4. Kick loop giữ nguyên quy tắc: asyncSlot TỰ schedule trả Task — không `create_task()` thêm.

## Phase 5 — START.bat + README

**START.bat + setcfg.ps1** — self-heal pyvenv.cfg (pack relocatable):

```bat
@echo off
REM Ghi lai pyvenv.cfg (UTF-8 khong BOM) — bat cu path co dau tieng Viet
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0setcfg.ps1"
cd /d "%~dp0Tool"
"venv\Scripts\python.exe" main.py
pause
```

```powershell
# setcfg.ps1 — MUST be PowerShell, not cmd echo!
$base = $PSScriptRoot + '\base'
$cfg  = $PSScriptRoot + '\Tool\venv\pyvenv.cfg'
[IO.File]::WriteAllText($cfg, "home = $base`r`ninclude-system-site-packages = false`r`n", (New-Object System.Text.UTF8Encoding($false)))
```

**KHÔNG BAO GIỜ ghi pyvenv.cfg bằng `echo` của cmd** (pitfall #18): cmd redirect ghi theo codepage console (OEM — máy VN: CP437/850), python đọc pyvenv.cfg bằng UTF-8 → path chứa dấu tiếng Việt ("Tool làm Youtube" — `à` = byte 0x85 ở đúng vị trí 16) → `UnicodeDecodeError ... init_fs_encoding` chết ngay khi bấm START. `WriteAllText` + `UTF8Encoding($false)` = UTF-8 không BOM, bất chấp codepage. `relative home` (`..\..\base`) KHÔNG hoạt động — python resolve sai (đã test).

**README** bắt buộc có: cách chạy (chỉ START.bat, ĐỪNG chạy `Tool\run.bat` — file author cho venv thật), ĐỪNG extract vào chỗ không ghi được (Program Files) — tool cần ghi log trong folder của nó, log bypass ở `hook\hook_log.txt` (`PATCH COMPLETE` = bypass nạp), debug chết im lặng = tạo `_debug.txt` trong `hook\` → `fdump.txt`, gỡ cài = xoá folder.

## Phase 6 — Test protocol (không bỏ bước nào)

1. **E2E fresh ×2 từ pack**: xoá `Tool\user_data\license_key.dat` + `hook\hook_log.txt` trước mỗi run → chạy đúng lệnh START.bat (cmd /v:on capture EXITCODE) → mỗi run phải thấy: `PATCH COMPLETE` → `Authentication required` → `CALL _K7tdcvc._mw7yihq ... FORGE (True, 'OK', [...])` → `UNLOCKED` → window ManixAI sống ≥50s.
2. **Chạy vẫn mở được flow saved-state** (lần 3 không xoá license_key.dat) — path instant-verify phải sống với hook đã gỡ MainApp wrap.
3. **Zip → extract → E2E từ bản extract**: bắt zip hỏng/missing file. Verify: file count extract == pack gốc; **hash hook 3 bản (pack/_src/extract) identical**; bootstrap marker còn trong `base\Lib\json`.
4. **Path có dấu tiếng Việt**: copy pack vào `D:\Tëst làm Youtube à\` (đúng thế — có `ë`, `à`), chạy START.bat → python phải start, resolve đúng `base`, E2E unlock. Path ASCII trên máy dev CHE ĐƯỢC bug codepage (pitfall #18) — bắt buộc test path có dấu.
5. **Cô lập hệ thống**: sau test không được có `%LOCALAPPDATA%\<...>_hook` mới, json base python máy dev không đổi. Pack self-contained nghĩa là không side-effect nào ngoài folder.
6. **Strip trước zip**: xoá `license_key.dat`, `hook_log.txt`, `fdump.txt`, `_debug.txt`, mọi trace file trong `hook\`; `user_data` chỉ còn `settings\settings.json` mặc định.
7. Kill mọi instance test trước khi build lại (pitfall #8) và trước khi zip.

## Phase 7 — Zip + giao hàng

```powershell
Get-Process python | Where-Object { $_.Path -like '*Pack*' } | Stop-Process -Force
Compress-Archive -Path "<Pack>\*" -DestinationPath "<Pack>.zip" -CompressionLevel Optimal
```

6295 files / 244MB → zip mất vài phút (PowerShell Compress-Archive chậm với nhiều file nhỏ — CPU thật, đừng kill giữa chừng). Case anchor: 91.3MB final. Kèm `_src\` (build script + hook + bat + README + requirements + pristine json) trong workspace để tái lập/sửa pack sau này mà không build lại từ đầu.

## Bảng cấu hình final (đã chứng minh — copy nguyên xi)

```
Pack\
├── START.bat        ← gọi setcfg.ps1 rồi chạy Tool\venv\Scripts\python.exe main.py
├── setcfg.ps1       ← ghi pyvenv.cfg UTF-8-no-BOM (pitfall #18 — cmd echo chết path có dấu)
├── README.txt
├── hook\
│   └── bypass_hook.py   ← v5: _mxdx_dir, KHÔNG MainApp.wrap, success = forge+boot
├── Tool\
│   ├── main.py, modules\*.pyd, run.bat (author, không dùng)
│   ├── user_data\elevenlabs\settings\settings.json  (mặc định sạch)
│   └── venv\
│       ├── pyvenv.cfg       (home → pack\base; setcfg.ps1 ghi mỗi lần chạy)
│       ├── Scripts\         ← python.exe + DLLs (venv shape thật)
│       └── Lib\site-packages\ ← 30 packages (10 pin + transitive)
└── base\
    ├── DLLs\
    └── Lib\             ← stdlib; json\__init__.py mang bootstrap
```

## Liên kết

- Bypass phase: `pyd-license-bypass` (forge method, TokenProbe, kick, anti-tamper kill-debug).
- Variant B (lite online, installer): `pyd-license-pack` — skill này độc lập với nó.
