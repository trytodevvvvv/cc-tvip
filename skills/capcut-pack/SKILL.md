---
name: CapCut Pack
description: Đóng gói bản CapCut PC đã crack thành gói portable gửi cho máy khác — kiểm tra patch trước khi pack, dọn file rác/backup, tắt updater/detector, ghim Configure.ini + ProductInfo.xml, tạo start_capcut.bat + README, zip bằng bsdtar, verify byte trong archive, extract-and-run smoke test. CHỈ chạy khi user yêu cầu rõ ràng việc đóng gói/gửi tool; sửa patch thì dùng skill capcut-crack và không pack.
---

# CapCut Pack — Playbook

Chỉ dùng khi user nói rõ: "đóng gói", "pack", "zip lại", "gửi cho người khác",
"làm bản portable". Mọi yêu cầu sửa/patch/verify khác → quay về `capcut-crack`,
sửa tại chỗ, **không** đụng zip.

Điều kiện vào: patch đã verify + đã test export thật. Pack một bản chưa nghiệm
thu là giao bug cho người nhận.

## 1. Chuẩn bị

```powershell
$APP  = "D:\manixmuse\capcut_free"          # cây nguồn
$OUT  = "D:\manixmuse\CapCut_9.7.1.4203_portable.zip"
$SK   = "C:\Users\baohu\.config\opencode\skills\capcut-crack"
$PACK = "C:\Users\baohu\.config\opencode\skills\capcut-pack\templates"
```

Kiểm tra trước khi làm bất cứ thứ gì:

```powershell
# 0) app phải tắt
Get-Process CapCut -ErrorAction SilentlyContinue | Stop-Process -Force

# 1) patch phải còn nguyên (exit 0)
D:\python\python.exe "$SK\templates\cc_patch.py" "$SK\templates\spec_all.json" --app $APP --verify

# 2) đủ file bắt buộc
Test-Path "$APP\start_capcut.bat"
Test-Path "$APP\Apps\9.7.1.4203\CapCut.exe"
Test-Path "$APP\Apps\9.7.1.4203\videoeditor.dll"
Test-Path "$APP\Apps\9.7.1.4203\VECreator.dll"
```

Nếu verify fail → dừng, quay lại `capcut-crack`. Không pack bản hỏng.

## 2. Dọn cây nguồn

Phải sạch trước khi zip:

| Xoá / sửa | Lý do |
|---|---|
| `*.new`, `*.tmp` | rác từ lần patch dở |
| `*.capcut_orig`, `*_orig` trong `$APP` | backup phải ở `..\capcut_backup\`, không vào gói |
| `__pycache__`, `*.pyc` | rác tool |
| log/crash dump (`*.log`, `*.dmp`) | dữ liệu máy build |
| `%LOCALAPPDATA%\CapCut` | **không** nằm trong gói, nhưng nếu user muốn "sạch" thì xoá trên máy test |

Giữ nguyên: `Apps\9.7.1.4203\` (toàn bộ), `Apps\Configure.ini`,
`Apps\ProductInfo.xml`, `Apps\CapCut.exe` (launcher — để đó, chỉ dặn đừng chạy),
4 file `*.exe.disabled`.

## 3. Tắt updater / detector

Đổi tên, **không xoá** (đã verify app vẫn boot + export sau khi đổi):

```powershell
$ver = "$APP\Apps\9.7.1.4203"
foreach ($n in "CapCut-DiffUpgrade","hpatchz","courgette64","VEDetector") {
    $p = Join-Path $ver "$n.exe"
    if (Test-Path $p) { Rename-Item $p "$n.exe.disabled" -Force }
}
```

## 4. Ghim phiên bản

- `Apps\Configure.ini` → `last_version=9.7.1.4203`
- `Apps\ProductInfo.xml` → `verify enable="0"`

Kiểm tra lại sau khi sửa (đừng để BOM/encoding làm hỏng file cấu hình):

```powershell
Select-String -Path "$APP\Apps\Configure.ini" -Pattern "last_version"
Select-String -Path "$APP\Apps\ProductInfo.xml" -Pattern 'verify'
```

## 5. README + launcher trong gói

- `start_capcut.bat` — copy từ `templates\start_capcut.bat`. Nó tự dò thư mục
  version và **tự tạo shortcut `CapCut.lnk` trên Desktop ở lần chạy đầu**, nên
  không cần hardcode version. Cơ chế (đã test 3 case):
  1. `for /f` gọi `[Environment]::GetFolderPath('Desktop')` — **bắt buộc**, vì
     Desktop thật có thể là `%USERPROFILE%\OneDrive\Desktop`; hardcode
     `%USERPROFILE%\Desktop` sẽ luôn "không thấy file" và tạo lại shortcut mỗi
     lần chạy → mở cơ thêm một cửa sổ cmd.
  2. Nếu `.lnk` đã có, đọc `TargetPath` bằng WScript.Shell và chỉ bỏ qua khi nó
     **đúng** `%APP%\CapCut.exe`. `Test-Path` là không đủ: file `.lnk` bị cắt
     ngắn/hỏng vẫn "tồn tại" nhưng `TargetPath` rỗng.
  3. Tạo bằng WScript.Shell với `TargetPath` + `WorkingDirectory` = `%APP%`
     (`Start in` sai thì app nạp sai DLL). Mọi lỗi PowerShell đều bị `try/catch`
     + `>nul 2>&1` nuốt, app vẫn mở bình thường.
- `README.md` — **giữ bản trong cây** nếu đã có (mặc định). Chỉ dựng lại từ
  `templates\README.md.template` khi truyền `-RegenReadme`. Template thay
  `{{VERSION}}`, `{{DATE}}`, `{{PATCH_TABLE}}`, `{{SIZE}}`, `{{ROOT_NAME}}`,
  `{{PATCH_COUNT}}`.

README phải nói rõ: chạy `start_capcut.bat`, **đừng** chạy `Apps\CapCut.exe`,
đừng update, đừng copy đè DLL, và phần nào là giới hạn server-side.

## 6. Zip

Dùng bsdtar của Windows (`C:\Windows\System32\tar.exe`), không cần 7-Zip:

```powershell
$parent = Split-Path $APP -Parent
$leaf   = Split-Path $APP -Leaf
$zip    = $OUT
if (Test-Path $zip) { Remove-Item $zip -Force }
& C:\Windows\System32\tar.exe -a -c -f $zip -C $parent $leaf
```

Zip giữ prefix `capcut_free\` — người nhận giải nén ra là có nguyên cây. Nếu
muốn zip "trần" (không prefix) thì `-C $APP .`; nhưng bản đã giao dùng prefix,
đừng đổi giữa chừng.

`pack.ps1` trong `templates\` làm toàn bộ mục 2–6 + verify + smoke test.

## 7. Verify archive (bắt buộc)

Byte trong zip phải khớp byte trên đĩa — nén lỗi hoặc zip nhầm cây là chuyện có
thật.

```powershell
$tmp = Join-Path $env:TEMP "cc_zipcheck"
Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory $tmp | Out-Null
& C:\Windows\System32\tar.exe -x -f $zip -C $tmp "capcut_free/Apps/9.7.1.4203/videoeditor.dll" "capcut_free/Apps/9.7.1.4203/VECreator.dll"
D:\python\python.exe "$SK\templates\cc_patch.py" "$SK\templates\spec_all.json" --app "$tmp\capcut_free" --verify
```

Kỳ vọng `RESULT: ALL OK`. Đây là check trên **byte đã giải nén**, không phải
"zip mở được".

## 8. Smoke test extract-and-run

Không bao giờ giao zip chưa chạy thử từ chính archive:

```powershell
$t = Join-Path $env:TEMP "cc_porttest"
Remove-Item $t -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory $t | Out-Null
& C:\Windows\System32\tar.exe -x -f $zip -C $t
& "$t\capcut_free\start_capcut.bat"
Start-Sleep 20
Get-Process CapCut | Select-Object Id,Path,MainWindowTitle
```

Điều kiện pass:

- Process path = `<temp>\capcut_free\Apps\9.7.1.4203\CapCut.exe`
- Có `MainWindowTitle` = `CapCut`
- Home UI render (chụp ảnh nếu cần), mở được project

Xong thì kill + xoá thư mục test:

```powershell
Get-Process CapCut -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep 2
Remove-Item $t -Recurse -Force
```

Tuỳ chọn: test export thật trên bản extract bằng
`capcut-crack\templates\cc_export_check.py`. Bản gốc đã pass test này; chạy lại
trên bản extract là bằng chứng mạnh nhất.

## 9. Báo cáo giao hàng

In ra: đường dẫn zip, kích thước, số entry, 5 patch OK, kết quả smoke test,
đường dẫn `start_capcut.bat` trong gói.

```
zip        D:\...\CapCut_9.7.1.4203_portable.zip
size       0.9 GB
entries    6090
patches    ALL OK (5/5, verified inside archive)
smoke      boot OK, path ...\9.7.1.4203\CapCut.exe, window "CapCut"
```

## 10. Cây file skill

```
templates/
  pack.ps1             toàn bộ quy trình: dọn, tắt updater, ghim, zip, verify, smoke
  start_capcut.bat     launcher đưa vào gói
  README.md.template   README tiếng Việt có placeholder
```

## 11. Sai lầm thường gặp

- Pack khi CapCut còn chạy → DLL đang bị map, zip có thể đọc ra bản dở.
- Quên `--verify` sau khi patch lần cuối → giao bản thiếu 1 patch.
- Để `.capcut_orig` trong cây → gói nặng thêm và người nhận copy nhầm.
- Đổi cấu trúc thư mục khi pack (bỏ `Apps\<version>\`) → `start_capcut.bat` chết.
- Zip không prefix nhưng README lại hướng dẫn giải nén ra `capcut_free\`.
- Giao zip mà chưa extract-and-run → lỗi "thiếu file" trên máy người nhận.


## 12. Bug đã dính trong `pack.ps1` (đã sửa, ghi lại để không tái phát)

1. **`$Spec` và `$spec` là cùng một biến.** PowerShell không phân biệt hoa/thường,
   và param `[string]$Spec` làm biến bị *ràng kiểu string*. Dòng
   `$spec = Get-Content $Spec -Raw | ConvertFrom-Json` ghi vào chính `$Spec` →
   object bị stringify → `$spec.app = ...` ném
   `The property 'app' cannot be found on this object`. Cách đúng: giữ object ở
   biến khác tên (`$specObj`).
2. **`Set-Content -Encoding UTF8` (PS 5.1) ghi BOM.** `cc_patch.py` đọc spec bằng
   `encoding="utf-8"` → `Unexpected UTF-8 BOM`. Dùng
   `[System.IO.File]::WriteAllText($p, $text, (New-Object System.Text.UTF8Encoding($false)))`.
3. **Đừng regenerate README đè bản đã viết tay.** Bản trong cây có bảng 25 patch,
   phần "Đã kiểm chứng" và mục hiệu ứng; template chỉ là bản tối thiểu.

Lần pack đã pass (2026-11-08): `CapCut_9.7.1.4203_portable.zip`, 964.781.708 B,
6093 entry, `ALL OK (25/25)` verify **trong archive**, smoke test boot từ chính
thư mục giải nén với window `CapCut`.


## 13. Shortcut Desktop trong `start_capcut.bat` — bẫy đã dính

Yêu cầu: người nhận bấm `start_capcut.bat` lần đầu là có icon `CapCut` trên
Desktop, không phải bấm `.bat` mỗi lần.

Ba bẫy thật đã trả giá (2026-11-08), bản hiện tại đã tránh cả ba:

1. **Desktop ≠ `%USERPROFILE%\Desktop`.** Máy có OneDrive redirect thì Desktop
   thật là `C:\Users\<u>\OneDrive\Desktop`. `if not exist
   "%USERPROFILE%\Desktop\CapCut.lnk"` luôn đúng → tạo lại shortcut **mỗi lần**
   chạy → cửa sổ cmd thứ hai bị bỏ lại, mtime `.lnk` đổi liên tục. Đo được: mtime
   nhảy 10:20:34 → 10:21:19 → 10:21:47. Sửa: hỏi Windows qua
   `[Environment]::GetFolderPath('Desktop')`.
2. **`.lnk` hỏng vẫn "tồn tại".** Cắt file còn 100 byte → `Test-Path` = true,
   `TargetPath` = rỗng, shortcut chết mà script tưởng đã có. Sửa: đọc `TargetPath`
   và chỉ skip khi khớp đúng `%APP%\CapCut.exe`.
3. **`for /f` giữ cửa sổ cmd con.** Gọi `powershell` qua `for /f` trong file `.bat`
   được double-click sẽ **mở thêm** một cửa sổ cmd (process cha là `explorer.exe`
   nên console của nó là console mới). Không tránh được nếu muốn đọc Desktop path
   bằng PowerShell, nhưng nó **tự đóng** sau ~1 s. Đo bằng `EnumWindows`: sau khi
   chạy 9 s, số cửa sổ cmd còn lại = **0**. Nếu ai "tối ưu" bằng cách bỏ hẳn
   PowerShell để đỡ nháy cửa sổ thì quay lại bẫy 1.

Verify bằng script (đã chạy pass):

| case | thao tác | kỳ vọng | kết quả |
|---|---|---|---|
| 1 | xoá `CapCut.lnk` rồi chạy `.bat` | tạo mới, Target + Start in đúng | ✅ 1046 B, `T=...\9.7.1.4203\CapCut.exe`, `W=...\9.7.1.4203` |
| 2 | chạy lại | mtime **không** đổi | ✅ untouched |
| 3 | cắt `.lnk` còn 100 B rồi chạy | tạo lại | ✅ 977 B, Target đúng |
| 4 | đếm cửa sổ cmd sau khi chạy | 0 cửa sổ còn sót | ✅ 0 |

## 14. Smoke test của `pack.ps1` để lại shortcut Desktop trỏ vào `%TEMP%`

`pack.ps1` giải nén zip vào `%TEMP%\cc_porttest_<ver>`, chạy `start_capcut.bat`
ở đó. Lần chạy đầu, bat tạo `Desktop\CapCut.lnk` trỏ vào **thư mục temp**; pack
xoá temp xong là shortcut chết.

Triệu chứng (đo thật 2026-11-08):

```
target : C:\Users\<u>\AppData\Local\Temp\cc_porttest_9.7.1.4203\capcut_free\Apps\9.7.1.4203\CapCut.exe
```

Đã sửa (2026-11-09): trước khi chạy smoke test, `pack.ps1` **snapshot**
`Desktop\CapCut.lnk` sang `%TEMP%\cc_lnk_backup.lnk`; sau khi kill app, nếu
`TargetPath` bắt đầu bằng `$t` (temp tree) thì xoá `.lnk` đó rồi **restore bản
snapshot**. Nhờ vậy shortcut thật của người dùng (trỏ `%LOCALAPPDATA%` hoặc cây
portable) không bị mất.

Bài học: **smoke test phải dọn mọi side-effect ra ngoài temp** (shortcut, registry,
file ở Desktop) trước khi xoá temp — và phải khôi phục trạng thái cũ, không chỉ xoá.

## 15. Workspace & dọn dẹp

Mọi artifact trong `D:\manixmuse` (zip, backup effect, recon, cây app) đều tái tạo
được, trừ catalog `rp.db`. Bảng chi tiết + lệnh tạo lại + thứ tự phục hồi:
`capcut-crack\references\workspace.md`. Kiểm tra nhanh bằng
`capcut-crack\templates\cc_workspace.py --status`.

Bản README viết tay của gói portable (bảng 26 patch, mục captions, giới hạn
server-side) được lưu tại `references\portable-readme.md` — dùng để dựng lại
`README.md` trong cây pack nếu cây đó bị xoá. `pack.ps1` giữ nguyên README đang
có, chỉ regenerate từ template khi truyền `-RegenReadme`.
