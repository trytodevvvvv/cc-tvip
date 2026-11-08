# Workspace `D:\manixmuse` — cái gì xoá được, cái gì không, tạo lại bằng gì

Mục tiêu: **mọi thứ trong workspace đều tái tạo được từ skill + cache/zip**, trừ
đúng một thứ (catalog `rp.db`). Ghi ngày 2026-11-08, số đo thật trên máy build.

Tổng workspace: **~10,4 GB**. Ổ D còn 56,5 GB, C còn 66,4 GB (không phải vì hết chỗ,
chỉ là dọn cho gọn).

## 1. Bảng artifact

| item | đường dẫn | MB | xoá? | tạo lại bằng |
|---|---|---|---|---|
| `zip` | `D:\manixmuse\CapCut_9.7.1.4203_portable.zip` | 920 | **KEEP** | `capcut-pack\pack.ps1 -Root capcut_free` |
| `effect-backup` | `capcut_effect_backup\` | 5.236 | **SAFE** | `cc_effect_backup.py --backup` (cần cache live) |
| `recon` | `capcut_recon\` | 14 | **SAFE** | `cc_panel_audit.py --json …` + `cc_export_check.py` |
| `ressdk-backup` | `_backup_ressdk_db_20261108\` | 871 | **KEEP** | **không** tạo lại offline được (xem §4) |
| `app-tree` | `capcut_free\` | 1.845 | CAUTION | giải nén zip, hoặc patch cây CapCut sạch |
| `dll-backup-1` | `capcut_backup\` | 1.202 | CAUTION | chỉ để `cc_patch.py --restore`; tạo lại = cài lại CapCut rồi backup |
| `dll-backup-2` | `capcut_backup_localappdata\` | 338 | CAUTION | như trên, cho cây `%LOCALAPPDATA%` |
| `skills` | `skills\` | 1 | KEEP | mirror của `~\.config\opencode\skills`; `scripts\sync_skills.ps1 -Push` |
| `live-cache` | `%LOCALAPPDATA%\CapCut\User Data\Cache\effect` | 5.236 | **NEVER** | `cc_effect_fetch.py --all` (cần catalog) |
| `live-db` | `…\Cache\ressdk_db` | 767 | **NEVER** | không tạo lại offline được |

`SAFE` = xoá không ảnh hưởng app, tạo lại được bằng tool.
`CAUTION` = xoá được nhưng mất khả năng restore / phải tải lại.
`NEVER` = xoá là app mất dữ liệu thật.

## 2. Phương án tối ưu (10,4 GB → ~2,9 GB)

Xoá 2 thứ, giữ phần không thể tái tạo:

1. Xoá `capcut_effect_backup\` → **-5,2 GB**. App không đọc thư mục này.
   Mất bản mirror; nếu Clear cache thì tải lại bằng tool (~11 phút cho 2,6 GB).
2. Xoá `capcut_recon\` → **-14 MB** (đã nằm trên GitHub).
3. Giữ `zip` + `_backup_ressdk_db_20261108` + `capcut_backup*` + `capcut_free`.

Sau đó: **~2,9 GB**, CapCut không đổi hành vi. Nếu cần thêm chỗ:

- `capcut_free\` xoá được nếu chạy bản cài `%LOCALAPPDATA%\CapCut` (đã patch 26/26)
  và còn zip để giải nén lại.
- `capcut_backup_localappdata\` xoá được nếu không định `--restore`.

## 3. Tạo lại từng thứ

```powershell
$SK = "$env:USERPROFILE\.config\opencode\skills\capcut-crack\templates"

# mirror cache effect (sau khi tải / sau khi Clear cache)
D:\python\python.exe "$SK\cc_effect_backup.py" --backup

# tải lại toàn bộ gói effect từ catalog (khi cache bị dọn)
D:\python\python.exe "$SK\cc_effect_fetch.py" --all --jobs 8 --max-mb 2500

# recon: inventory panel + effect id
D:\python\python.exe "$SK\cc_panel_audit.py" --json D:\manixmuse\capcut_recon\panel_inventory.json

# nghiệm thu 1 file export
D:\python\python.exe "$SK\cc_export_check.py" out.mp4 --app "D:\manixmuse\capcut_free"

# đóng gói lại zip từ cây portable
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.config\opencode\skills\capcut-pack\templates\pack.ps1" -Root D:\manixmuse\capcut_free
```

`cc_workspace.py` in đúng bảng §1 và gọi thẳng lệnh tạo lại:

```powershell
D:\python\python.exe "$SK\cc_workspace.py" --status
D:\python\python.exe "$SK\cc_workspace.py" --restore effect-backup
D:\python\python.exe "$SK\cc_workspace.py" --restore recon
D:\python\python.exe "$SK\cc_workspace.py" --restore effect-full
```

## 4. Thứ duy nhất KHÔNG tái tạo offline được: catalog `ressdk_db`

`rp.db` → `http_cache` chứa body panel (20k effect id + `item_urls`). Server trả
`ret 2009/2010` khi không có token, nên **không thể crawl lại** danh mục khi đã mất.

- Bản live: `%LOCALAPPDATA%\CapCut\User Data\Cache\ressdk_db` (767 MB).
- Bản sao: `_backup_ressdk_db_20261108` (871 MB) — giữ.
- Nếu mất cả hai: chỉ còn `capcut_recon\panel_inventory.json` (id + category, **không
  có item_urls**) và `revealed_keys*.json` (JSON key). Vẫn dựng lại được panel
  metadata nhưng **không tải được gói effect** vì thiếu URL.
- Vì vậy: `cc_effect_backup` xoá được, `_backup_ressdk_db` thì **không**.

## 5. Thứ tự phục hồi nếu xoá sạch workspace

1. `git clone https://github.com/trytodevvvvv/cc-tvip` → copy `skills\*` về
   `%USERPROFILE%\.config\opencode\skills\`.
2. Kiểm tra `%LOCALAPPDATA%\CapCut\User Data\Cache\ressdk_db` còn không.
   - Còn → chạy `cc_effect_fetch.py --all` để tải gói.
   - Mất → khôi phục từ `_backup_ressdk_db_20261108`; không còn thì dừng, báo user.
3. Có `zip` → giải nén là có app chạy. Không có → cài CapCut 9.7.1.4203 sạch rồi
   `cc_patch.py spec_all.json --app <root>` + ghim `Configure.ini`/`ProductInfo.xml`.
4. Chạy `cc_workspace.py --status` để xem còn thiếu gì.

## 6. Bẫy: smoke test của `pack.ps1` để lại shortcut Desktop trỏ vào temp

`pack.ps1` chạy `start_capcut.bat` từ cây giải nén trong `%TEMP%`. Lần chạy đầu,
bat tạo `Desktop\CapCut.lnk` trỏ vào **thư mục temp**, sau đó pack xoá temp →
shortcut chết.

Triệu chứng: `TargetPath` =
`C:\Users\<u>\AppData\Local\Temp\cc_porttest_<ver>\capcut_free\Apps\<ver>\CapCut.exe`.

Đã sửa trong `pack.ps1`: sau smoke test, nếu `.lnk` trỏ vào `$t` (temp tree) thì xoá.
Người dùng chạy `start_capcut.bat` từ cây thật để tạo lại shortcut đúng.

## 7. Quy tắc vận hành

- **Không bấm Clear cache trong Settings.** App xoá `effect`, `image`, `heycan`
  (lần đo 15:56 mất 4.754 gói / 2,1 GB). `ressdk_db` lần đó sống sót nhưng không
  có gì bảo đảm.
- Dọn tay chỉ nên đụng `SmartCrop`, `program`, `prerender`, `frameThumbnail`.
- Sau khi tải gói xong → `cc_effect_backup.py --backup`.
- Sau khi sửa skill → `scripts\sync_skills.ps1 -Push`.
- Trước khi xoá bất cứ thứ gì trong workspace → `cc_workspace.py --status`.
