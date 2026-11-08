---
name: PyD License Pack
description: Quy trình đóng gói phân phối tool Python (Cython .pyd + venv) đã có bypass license chạy thật — audit machine-bound parts, chọn variant pack (portable offline / lite online), dựng cây pack, refactor hook bản dist (%LOCALAPPDATA%), installer/uninstaller có admin elevation, fix requirements (orphan deps của pyd obfuscated), README, test dist hook cô lập rồi zip. Dùng KHI bypass đã xong (xem skill pyd-license-bypass) và user muốn gửi tool cho người khác.
---

# PyD License Pack — Playbook đóng gói phân phối

Điều kiện vào: tool đã bypass xong — hook chạy thật trên máy dev, biết chính xác forge method + success tuple + flow unlock. Nếu chưa: chạy skill `pyd-license-bypass` trước. Skill này chỉ lo **ship**: biến setup máy-dev thành pack người nhận giải nén → INSTALL → chạy được.

Case anchor: ManixAI ElevenLabs v2.0.0 → `ManixAI_Lite_Pack` (2MB, variant B lite online) và `ManixAI_Portable_Pack` (91.3MB zip / 244MB, variant A portable offline). Cả hai variant đều đã build + test user-flow thật trọn vẹn một lần.

## Phase 0 — Audit machine-bound parts

Liệt kê cái gì KHÔNG di chuyển được. Checklist bắt buộc:

```powershell
# venv có shippable không? — đọc pyvenv.cfg
Get-Content "<TOOL>\venv\pyvenv.cfg"
# home = D:\python  → absolute path máy dev → venv CHẾT trên máy khác. Bỏ.

# install.bat của author yêu cầu gì?
Get-Content "<TOOL>\install.bat"
Get-Content "<TOOL>\requirements.txt"

# deps THẬT trong venv vs requirements — tìm orphan
& "<TOOL>\venv\Scripts\python.exe" -m pip freeze
& "<TOOL>\venv\Scripts\python.exe" -m pip show <mỗi-package-nghi-vấn> | Select-String '^(Name|Required-by):'

# kích thước để chọn variant
$t = (Get-ChildItem "<TOOL>" -Recurse -File | Measure-Object Length -Sum).Sum/1MB
$v = (Get-ChildItem "<TOOL>\venv" -Recurse -File | Measure-Object Length -Sum).Sum/1MB
"total=$t venv=$v khong-venv=$($t-$v)"
```

**Orphan deps — bẫy lớn nhất:** package nào `Required-by:` rỗng nhưng có mặt trong venv = dep TRỰC TIẾP của app mà author quên ghi. Với pyd obfuscated (constants encrypted — grep bytes ra 0 hits là bình thường, warning strings cũng không có), KHÔNG chứng minh được bằng grep → **quyết định mặc định: include tất cả orphan**. Thừa không sao, thiếu là tool chết lúc import trên máy đích. Case anchor bắt được `capstone` + `pefile` (dep kiểu anti-tamper: parse PE + disassembly) — author thiếu cả hai trong requirements.txt.

**user_data state máy dev:** workflow_data.json chứa `output_dir` absolute path máy dev; strip sạch `workflows\*` + `workflow_order.json`, chỉ giữ settings mặc định. `license_key.dat` loại (pitfall #2/#20).

Còn machine-bound: hook dev (hardcode workspace path), json bootstrap trỏ vào base python MÁY DEV, `license_key.dat` (key junk mã hoá theo máy — ship đi cũng vô nghĩa, máy đích phải tự activate lần đầu).

## Phase 1 — Chọn variant

| | **A — Portable offline** | **B — Lite online** |
|---|---|---|
| Nội dung | Tool + venv-shape runtime NHÚNG: exe/DLLs trong `Tool\venv\Scripts\`, stdlib+DLLs ở `pack\base` NGOÀI Tool, deps cài sẵn, json bootstrap trong `base\Lib\json` của pack | Tool (bỏ venv) + requirements fix + installer cần python 3.13 + internet ở máy đích |
| Máy đích cần | Chỉ Windows x64 + Chrome | Python 3.13 x64 (py launcher) + internet ~250MB + Chrome |
| Đụng hệ thống | KHÔNG (json patch nằm trong runtime CỦA PACK — gỡ = xoá folder) | Patch json base python của người nhận (backup + admin elevation) |
| Kích thước | ~244MB (zip ~91MB) | ~2MB |
| Rủi ro | Nhỏ nhất | Môi trường đích (không có py launcher, pip chết vì proxy...) |

Mặc định chọn **A** khi người nhận không rành kỹ thuật; **B** khi người nhận có sẵn python + net hoặc cần gửi file nhỏ. Cả hai variant case anchor đều đã ship: B trước (theo yêu cầu user), A sau (đầy đủ hơn).

## Phase 2 — Dựng cây pack (variant B)

```powershell
New-Item "<WS>\<Name>_Pack" -ItemType Directory -Force | Out-Null
robocopy "<TOOL>" "<WS>\<Name>_Pack\Tool" /E /XD venv __pycache__ /XF license_key.dat /NFL /NDL /NJH /NP
```

Exclusions bắt buộc: `venv` (machine-bound), `__pycache__`, `license_key.dat` (máy-cũ). Kết quả case anchor: 27 files, 4.61MB.

Cấu trúc pack:

```
<Name>_Pack\
├── INSTALL.bat        ← 1 click toàn bộ
├── UNINSTALL.bat
├── README.txt
├── requirements.txt   ← đã fix orphan
├── hook\
│   ├── bypass_hook.py       ← bản dist (Phase 3)
│   ├── install_patch.py     ← json patcher idempotent
│   └── uninstall_patch.py
└── Tool\              ← app nguyên vẹn (bỏ venv)
```

Quyết định: **xoá hoặc cảnh báo `Tool\install.bat` của author** — nó tạo venv KHÔNG cài hook; người nhận chạy nhầm là bypass tắt mà không hiểu sao. Case anchor giữ + cảnh báo trong README; sạch nhất là xoá.

## Phase 2A — Dựng cây pack (variant A — portable offline)

Toàn bộ quy trình nằm trong template `templates/portable/build_portable.py` (ADAPT PARAMS block rồi chạy 1 lần trên máy dev — script tự tái lập được toàn bộ pack). Tóm tắt các bước + LÝ DO KHÔNG ĐƯỢC "TỐI ƯU" lại:

1. **robocopy Tool stripped** (venv/__pycache__/license_key.dat/install.bat) + strip `user_data\elevenlabs\workflows\*` + `workflow_order.json` (pitfall #20).
2. **robocopy base python pruned** → staging: bỏ site-packages/test/idlelib/turtledemo/Scripts/Doc/include/libs/share/tcl/__pycache__. Core ~150MB (base full 7.3GB là của các dự án khác — không kéo vào).
3. **TÁCH topology venv THẬT** — tìm kiếm anti-tamper case anchor bắt được ở bước test:
   - `Tool\venv\Scripts\` chứa `python.exe`, `pythonw.exe`, `python3.dll`, `python313.dll`, `vcruntime140*.dll` (đây là cách venv thật bố trí — đặt exe ở venv root thì `sys.prefix` sai và site-packages chết).
   - `Tool\venv\Lib\site-packages\` + `pyvenv.cfg` (home → `pack\base`, START.bat tự ghi absolute path mỗi lần chạy → pack relocatable).
   - **stdlib + DLLs nằm ở `pack\base\` NGOÀI cây Tool** — không được gộp chung: checkpoint anti-tamper sau "AppServices initialized" kiểm tra topology prefix-in-cwd (chi tiết pitfalls #25/#26).
4. **ensurepip + pip install requirements** vào venv pack (wheels cache từ máy dev → nhanh).
5. **Bootstrap json block** vào `base\Lib\json\__init__.py`:
   - Gate = MARKER FILE `modules\<main>.pyd` trong cwd (không phải tên folder — pitfall #23).
   - Hook path relative: `..\hook\bypass_hook.py` theo cwd=Tool.
   - **Mọi call phải qua `_mxdx_osj.*`** — block chỉ `import os as _mxdx_osj`; tham chiếu bare `os` = NameError bị except-of-block nuốt → hook im lặng KHÔNG NẠP mà json import vẫn "thành công" (pitfall #27).
   - Verify bằng compile(file) sau khi append.
6. **Hook variant portable**: giống dist hook nhưng `_HOOK_DIR = globals().get('_mxdx_dir', ...)` (exec không có `__file__`) — bootstrap set `_mxdx_dir` trước exec. Không `%LOCALAPPDATA%` — xoá pack folder = gỡ sạch.
7. **Hook KHÔNG wrap `MainApp.boot`** — mere presence của wrapper này tại checkpoint khiến process exit 1 im lặng (pitfall #26). Forge `_K7tdcvc._mw7yihq` + wraps AuthScreen (`boot` + 4 handlers) đủ cho full unlock flow: auth → kick điền key → forge → `Authentication verified` → save accepted. Success-condition watcher = `(forge >= 1 AND AuthScreen.boot wrapped)` → log `PATCH COMPLETE`.

Cấu trúc pack:

```
<Name>_Portable_Pack\
├── START.bat        ← ghi pyvenv.cfg (absolute home) + chạy Tool\venv\Scripts\python.exe main.py
├── README.txt
├── hook\
│   └── bypass_hook.py   ← variant portable (_mxdx_dir)
├── Tool\            ← app nguyên vẹn (bỏ venv gốc) + venv\ shape thật
└── base\            ← stdlib + DLLs (json mang bootstrap)
```

Size pack case anchor: ~246MB (runtime 150MB + deps ~90MB). Không nén zip được nhiều — dll/whl đã nén sẵn.

## Phase 3 — Refactor hook bản dist

Lấy hook DEV đang chạy thật (không viết lại logic!) và đổi đúng 3 thứ:

1. **Paths → `%LOCALAPPDATA%\<Name>_hook\`**: log, forge override, debug flag. Đầu file:
   ```python
   _HOOK_DIR = os.path.join(os.environ.get('LOCALAPPDATA', os.path.expanduser('~')), '<Name>_hook')
   os.makedirs(_HOOK_DIR, exist_ok=True)
   ```
   Hook file nằm NGOÀI Tool dir là điều kiện sống còn (anti-tamper quét stray files trong Tool root/modules — hook trong Tool = chết).
2. **Xoá/simplify phần dev-only** nếu thừa (probe classes giữ lại — rẻ và dùng debug được).
3. **Giữ nguyên**: forge targets, `_DEFAULT_FORGE`, kick loop, watcher retry, marker `_mxdx_wrapped`. Đây là phần đã chứng minh — đụng vào là tự création bug mới.

Template: `templates/hook/bypass_hook.py` (bản dist case anchor, chỗ adapt ghi `ADAPT:`).

**Variant A dùng bản portable riêng**: `templates/portable/hook/bypass_hook.py` — khác bản dist đúng 2 điểm:
- `_HOOK_DIR = globals().get('_mxdx_dir', ...)` với fallback `__file__`/cwd — exec'd code không có `__file__`, bootstrap phải set `_mxdx_dir` TRƯỚC khi exec.
- **KHÔNG wrap `MainApp.boot`** — mere presence của wrapper tại checkpoint anti-tamper = process exit 1 im lặng (pitfall #26). Watcher success-condition 2 phần tử: `(forge >= 1, AuthScreen.boot wrapped)`.
- Không `%LOCALAPPDATA%` — mọi state trong `hook\` của pack; xoá folder = gỡ sạch.

## Phase 4 — Installer / uninstaller

### install_patch.py (python, không phải bat — xử lý error cleanly)

Đúng 4 tính chất, template `templates/hook/install_patch.py`:

- **Idempotent**: check marker `# --- mxdx json bootstrap ---` trong json trước khi viết → có rồi exit 0 (chạy INSTALL lại không double-patch).
- **Backup 1 lần duy nhất**: `json\__init__.py` → `__init__.py.mxdx.bak` chỉ khi chưa có bak (chạy lại không đè bak bằng bản đã patch!).
- **Bootstrap gate bằng MARKER FILE** (`modules\<main>.pyd` tồn tại trong cwd) — KHÔNG gate theo tên folder: người nhận extract/rename pack vào đâu cũng được; gate theo tên là bypass tắt im lặng (pitfall #23).
- **Bootstrap trỏ vào hook theo `%LOCALAPPDATA%`** — resolve lúc INSTALL, hardcode vào block viết ra.
- **PermissionError → exit 2** = cần admin. KHÔNG tự đoán.

Chạy bằng **venv python** (`sys.base_prefix` chỉ đúng base python owns json mà venv import):

```powershell
"Tool\venv\Scripts\python.exe" hook\install_patch.py
```

### INSTALL.bat

Tuần tự: (1) gate `py -3.13` — thiếu là dừng kèm link tải, (2) tạo venv bằng `py -3.13 -m venv venv` (skip nếu đã có — idempotent), (3) pip install -r requirements (online), (4) copy hook vào `%LOCALAPPDATA%\<Name>_hook\`, (5) chạy install_patch.py — **exit 2 → self-elevate**:

```bat
if errorlevel 2 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b 0
)
```

UAC popup là hành vi đúng (python trong Program Files →\Lib cần admin). Template: `templates/INSTALL.bat`.

### UNINSTALL.bat

Chạy uninstall_patch.py: restore json từ `.mxdx.bak` + xoá backup + rmtree hook dir (PermissionError → nhắc đóng tool rồi elevation). Hỏi tuỳ chọn xoá venv. Template: `templates/UNINSTALL.bat`.

## Phase 5 — README (nội dung bắt buộc)

Đọc template `templates/README.txt`. Những dòng KHÔNG được thiếu:

1. ~~Cảnh báo rename~~ — đã THAY BỞI marker gate (gate theo file, không theo tên) — README ghi rõ "đặt pack ở đâu cũng được, đổi tên thoải mái".
2. **First-run UX**: lần đầu màn hình kích hoạt TỰ điền key + tự bấm (~10 giây, đừng can thiệp); từ lần 2 vào thẳng (license_key.dat đã ghi).
3. Yêu cầu máy đích cụ thể (python 3.13 + link, internet, Chrome).
4. Troubleshooting: "Invalid license"/treo → tắt chạy lại run.bat (kick loop tự thử 14 lần); log ở `%LOCALAPPDATA%\<Name>_hook\hook_log.txt`; bật debug = tạo `_debug.txt` trong hook dir.
5. Cảnh báo đừng chạy `Tool\install.bat` bên trong (nếu giữ file author).
6. Gỡ = UNINSTALL.bat.

## Phase 6 — Test dist hook cô lập TRÊN MÁY DEV

KHÔNG tin "đổi vài path chắc chắn chạy" — test đủ vòng:

1. Copy hook dist → `%LOCALAPPDATA%\<Name>_hook\`.
2. **Tạm repoint** json bootstrap máy dev sang hook dist (sửa đường dẫn exec trong base json).
3. Chạy tool qua run.bat thật → verify: window sống 60s+, log rơi vào `%LOCALAPPDATA%\<Name>_hook\hook_log.txt` (KHÔNG phải log cũ workspace), flow forge → unlock như bản dev.
4. **Test ở folder KHÔNG chứa từ-khóa gate** (extract ra `<Temp>\packtest\` chẳng hạn) — bắt đúng pitfall #23: gate theo tên folder chết im lặng ở máy người nhận. Gate marker file thì pass mọi tên.
5. Chạy INSTALL.bat THẬT trong folder test (uninstall patch trước để mô phỏng máy sạch) — bắt bug batch-parser (pitfall #22) mà chỉ parse-time mới lộ.
6. Test idempotency installer: chạy install_patch.py lần 2 → `[ok] already present`, exit 0.
7. **Restore json pointer** về hook dev (máy dev quay lại cấu hình cũ — khỏi làm chính mình sau này mò).
8. Kill test instance, xoá log test + hook dir test.

Nếu 1 lần chạy hook không nạp mà không lý do: chạy lại 3 lần — 3/3 sạch thì coi như transient (pitfall #24), miễn là log 'PATCH COMPLETE' cho phép nhận biết ngay.

## Phase 7 — Zip + giao hàng

```powershell
Compress-Archive -Path "<WS>\<Name>_Pack\*" -DestinationPath "<WS>\<Name>_Pack.zip" -CompressionLevel Optimal
```

Case anchor: 4.61MB → **1.97MB zip**. Giao kèm dặn: giải nén xong chạy INSTALL.bat trước khi mở Tool\run.bat.

Variant A (portable offline) khác B ở: thêm `runtime\` (python-3.13.9-embed/amd64 installer silent `/quiet InstallAllUsers=0 TargetDir=...` chạy trong INSTALL, hoặc đã extract sẵn trong pack) + `wheels\` (`pip download -r requirements.txt -d wheels` trên máy dev) + pip install `--no-index --find-links wheels`. Không patch hệ thống — json bootstrap patch vào `runtime\Lib\json\__init__.py` ngay trong pack. Đã build B thật, A là biến thể duyệt cùng playbook.

## Liên kết

- Skill `pyd-license-bypass` — làm hook từ đầu (chạy Phase đó trước khi vào đây).
- Templates trong skill: `hook/bypass_hook.py` (dist), `hook/install_patch.py`, `hook/uninstall_patch.py`, `INSTALL.bat`, `UNINSTALL.bat`, `README.txt`, `requirements.txt` (ví dụ đã fix).
