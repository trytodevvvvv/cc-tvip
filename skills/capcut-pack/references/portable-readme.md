# CapCut PC 9.7.1.4203 — bản portable, không cần đăng nhập

Bản CapCut PC **9.7.1.4203** đã được patch để chạy vĩnh viễn, không cần đăng nhập,
không watermark khi xuất video và không bị chặn "bản nháp VIP" khi export.
Form đăng nhập bị vô hiệu hoá toàn cục (bấm avatar / pill Premium / Templates đều
không mở được), và pill Premium ở góc trái home đã đổi nhãn thành **Ultra Max Pro**.

---

## 1. Cách chạy — `start_capcut.bat`, không phải `CapCut.exe`

1. Giải nén cả thư mục ra ổ bất kỳ (nên dùng SSD, đường dẫn không dấu cũng được).
2. Chạy **`start_capcut.bat`** — **chỉ lần đầu**.

Lần chạy đầu, `start_capcut.bat` tự tạo shortcut **`CapCut`** trên Desktop. Từ đó
cứ bấm icon đó mà dùng, không cần vào thư mục nữa.

Shortcut trỏ đúng:
- **Target**: `...\Apps\9.7.1.4203\CapCut.exe`
- **Start in**: `...\Apps\9.7.1.4203` (ô này bắt buộc — thiếu là app nạp sai DLL)

Mẹo:

- Đã có shortcut rồi thì `.bat` không tạo lại, cứ bấm icon.
- **Di chuyển/đổi tên thư mục** đã giải nén → shortcut cũ trỏ vào hư không: xoá
  `CapCut.lnk` trên Desktop rồi chạy `.bat` lại lần nữa.
- Không muốn icon trên Desktop: cứ dùng `.bat`, hoặc xoá `CapCut.lnk` sau khi dùng.
- Máy chặn PowerShell (policy công ty) → không tạo được shortcut, app vẫn mở bình
  thường. Khi đó tự tạo shortcut thủ công với 2 dòng Target / Start in ở trên.

Cây này có **hai** file tên `CapCut.exe`:

| Đường dẫn | Là gì |
|---|---|
| `Apps\CapCut.exe` | **Launcher/updater**. Không phải app. Chạy nó là app đi kiểm tra cập nhật rồi mở bản khác (hoặc mở launcher trắng). |
| `Apps\9.7.1.4203\CapCut.exe` | **App thật**, đã patch cùng 2 DLL bên cạnh. |

`start_capcut.bat` chỉ làm đúng một việc: `pushd` vào `Apps\9.7.1.4203` rồi
`start "" CapCut.exe`, tức là gọi thẳng file ở dòng thứ hai. Nhờ vậy:

- Không đi qua launcher → không có bước kiểm tra/áp bản cập nhật.
- Thư mục làm việc đúng là thư mục version → app nạp `videoeditor.dll` /
  `VECreator.dll` đã patch, không phải DLL ở chỗ khác.

Nếu bạn tự tạo shortcut thì trỏ shortcut vào
`Apps\9.7.1.4203\CapCut.exe` và đặt **Working directory** = `Apps\9.7.1.4203`.
Đừng trỏ vào `Apps\CapCut.exe`.

Yêu cầu tối thiểu: Windows 10/11 64-bit. Lần chạy đầu app sẽ tạo dữ liệu người dùng
ở `%LOCALAPPDATA%\CapCut` (ổ C). Muốn "sạch" thì xoá thư mục đó, app sẽ tạo lại.

---

## 2. Dùng CapCut hằng ngày

**Tạo project**

1. Home → **Create project**.
2. Kéo video/ảnh vào panel *Media* (góc trái trên), hoặc bấm **Import**.
3. Kéo file từ *Media* xuống timeline.

**Cắt / chỉnh cơ bản**

- Cắt: đặt playhead → **Split** (`Ctrl+B`), hoặc kéo mép clip.
- Xoá đoạn: chọn clip → `Delete`.
- Tốc độ: chuột phải clip → **Speed** → *Normal* / *Curve*.
- Tiếng: chọn clip → panel phải → **Audio** (volume, fade in/out).
- Chữ: tab **Text** → chọn mẫu → sửa ở panel phải.
- Hiệu ứng: tab **Effects** → chọn → kéo lên timeline.

**Export**

1. Bấm **Export** góc trên-phải.
2. `1080p`, `Frame rate 30`, `Codec H.264` (tương thích tốt nhất) hoặc `HEVC`
   (nhẹ hơn), `Format MP4`.
3. Bấm **Export** trong dialog, đợi chạy hết.
4. File nằm ở thư mục ghi trong ô đường dẫn của dialog.

> Dialog Export **không** có row "Remove watermark" — đúng thiết kế. Watermark đã
> bị diệt ở tầng engine (`addWaterMark` → `ret`), không cần bật gì.

**Xuất kèm phụ đề `.srt` — bắt buộc 2 lượt, cùng một `Name`**

CapCut từ chối một job vừa video vừa phụ đề (local export service trả delegate
error `1`, `0x2717 / 10007`, UI hiện "Network error"). Không phải lỗi patch.

| Lượt | Video | Captions | Ra file |
|---|---|---|---|
| 1 | ✅ tick | ⬜ bỏ tick | `Ten.mp4` |
| 2 | ⬜ bỏ tick | ✅ tick, Format `SRT`, Encoding `Unicode / UTF-8` | `Ten.srt` |

- Checkbox **Captions** nằm cuối dialog — phải cuộn xuống mới thấy.
- Lượt 2 **phải bỏ tick Video**, nếu không sẽ lại "Network error".
- Export xong, chính cửa sổ đó biến thành trang **Share** (title vẫn
  `Export-<draft>`). Bấm **Close** rồi mới mở lại Export được.
- Tên đã tồn tại thì CapCut thêm `(1)`, `(2)` vào **từng** file → `.mp4` và `.srt`
  lệch tên. Dọn file cũ hoặc đặt tên mới trước khi làm 2 lượt.

**Đừng bấm**: avatar / pill **Ultra Max Pro** / **Templates** để đăng nhập — form
đăng nhập đã bị stub thành no-op, bấm không có tác dụng gì. Đừng bấm Update.

---

## 3. Đã patch những gì

Toàn bộ là patch byte tĩnh trên file, không dùng DLL hook, không cần chạy kèm tool.
**26 patch, 2 DLL** (11 `videoeditor.dll` + 15 `VECreator.dll`), áp theo đúng thứ
tự trong `spec_all.json`.

| # | File | RVA | Byte mới | Ý nghĩa |
|---|---|---|---|---|
| 1 | `videoeditor.dll` | `0x163cda0` | `C3` | `lvve::NewVEWrapper::addWaterMark` → `ret` ngay (bỏ watermark lúc export) |
| 2 | `videoeditor.dll` | `0x163d280` | `C3` | `addWaterMarkFragment` → `ret` ngay (bỏ watermark từng đoạn) |
| 3 | `videoeditor.dll` | `0xfb1620` | `32 C0 C3` | `VipDraftManager::IsVipDraft` → `false` (không coi draft là VIP) |
| 4 | `videoeditor.dll` | `0xfb1640` | `32 C0 C3` | phần impl của `IsVipDraft` → `false` |
| 5 | `videoeditor.dll` | `0xfa47b0` | `32 C0 C3` | `AttachmentBusinessControl::is_vip_feature` → `false` (engine không khoá feature) |
| 6 | `videoeditor.dll` | `0xfa47c0` | `32 C0 C3` | `is_vip_material` → `false` (engine không khoá material) |
| 7 | `videoeditor.dll` | `0xfa00a0` | `31 C0 C3` | `get_vip_feature_pay_status` → `0` (coi như free) |
| 8 | `videoeditor.dll` | `0x112ece0` | `31 C0 C3` | `get_draft_vip_feature_list` → list rỗng |
| 9 | `videoeditor.dll` | `0x1145ea0` | `31 C0 C3` | `get_vip_resources` → list rỗng |
| 10 | `videoeditor.dll` | `0x112eaaa` | `48 89 F0 E9 8A 51 00 00` | `GetDraftVipResources` → trả `std::list` rỗng hợp lệ |
| 11 | `videoeditor.dll` | `0xfc4230` | `31 C0 C3` | `VipFeaturesFetcher::get_vip_features` → `nullptr` (giết nút "Join Pro to export"). **Không dùng `C3` trần**: `ret` trần để lại `EAX` rác → home QML trắng + app tự thoát sau ~90 s |
| 12 | `VECreator.dll` | `0x4f86880` | `32 C0 C3` | `VipManager::isVipFeature` → `false` (UI không khoá tính năng VIP) |
| 13 | `VECreator.dll` | `0x4a2b4f0` | `31 C0 C3` | `WebReview isVipBlock` → `0` |
| 14 | `VECreator.dll` | `0x31f44d0` | `31 C0 C3` | `ExportVipRightsViewModel::vipBlock` → `0` |
| 15 | `VECreator.dll` | `0x370d33a` | `00` | lưu `vipBlock` → `0` |
| 16 | `VECreator.dll` | `0x48cd80c` | `EB` | nhánh precheck lúc export → luôn đi tiếp (không paywall) |
| 17 | `VECreator.dll` | `0x1235560` | `B0 01 C3` | `AccountQmlContext::isLogin` → `true` |
| 18 | `VECreator.dll` | `0x43ce31b` | `31 C0 88 03 48 83 C4 20 5B C3` | `ExportWatermarkOptionsViewModel::ReadProperty` case 1 (`isRemoveWatermarkEnable`) → `false`: ẩn hẳn row "Remove watermark" khỏi dialog Export |
| 19 | `VECreator.dll` | `0x65f7de0` | `31 C0 C3` | config getter `watermark_hidden` → `false` (bỏ qua state cũ đã lưu) |
| 20 | `VECreator.dll` | `0x65f7ea0` | `31 C0 C3` | config getter `watermark_hidden_from_export` → `false` (bỏ qua state cũ đã lưu) |
| 21 | `VECreator.dll` | `0x1348840` | `48 C7 02 00 00 00 00 48 C7 42 08 00 00 00 00 C3` | entry `CCAccountLoginDialog` bị stub: zero 16 byte functor + `ret` → mọi đường mở form đăng nhập thành no-op |
| 22 | `VECreator.dll` | `0x13a9faa` | `31 C0 90 90 90` | `call ShouldNotifyUpdate` → `xor eax,eax`: gate "đến giờ nhắc update" luôn `false`, cửa sổ `'Version update'` không bao giờ được tạo/show |
| 23 | `VECreator.dll` | `0x74660c3` | `41 B7 01 90` | lambda trong `checkExportBenefit`: ép `r15b` (`can_use`) = 1 → benefit check không bao giờ thấy "không có quyền" |
| 24 | `VECreator.dll` | `0x6cf1288` | `90 90 90 90 90 90` | bỏ nhánh `je +0x8c` (trial/benefit-missing) → không rơi vào return paywall |
| 25 | `VECreator.dll` | `0x44bee77` | `B2 01 90 90` | `ExportHomeBottomModel::checkWithHoldingThenStart`: ép cờ holding = 1. **Bắt buộc để export phụ đề (.srt)**; thiếu → hàm trả `0` → dialog "Network error" |
| 26 | `VECreator.dll` | `0x1f71d40` | `31 C0 90 90 90` | trong setter `0x1f71c10`: bỏ `call isLocked` (`e8 fb dc 85 ff`) → `al=0` → `je 0x1f7207f` luôn nhảy, **Captions → Identify filler words** không còn popup "You're using a Pro feature". Getter `0x1817cfa40` có 121 caller nên chỉ patch call site |

Patch 23/24/25 trước đây phải tiêm runtime bằng Frida; nay đã bake thành byte.
Patch 23/24 là **export benefit gate**, patch 25 là **holding gate của caption** —
thiếu bất kỳ cái nào thì tick **Captions** rồi Export sẽ hiện
`Can't export / Network error` và không ghi file nào.

**Vì sao ẩn row "Remove watermark":** watermark đã bị diệt ở tầng engine, nên export
ở trạng thái OFF vẫn ra video sạch. Bật toggle ON chỉ làm app đòi đăng nhập
(`CCAccountLoginDialog`) vì key `vip_export.remove_watermark_need_login`. Vì vậy
patch ẩn row + ép 2 config getter về `false` để dù máy đích còn
`watermark_hidden=true` trong `User Data\Config\commonSetting.ini` thì app vẫn coi
như OFF: **không còn dialog login, export vẫn sạch watermark**.

### Đổi nhãn pill "Join Pro" → "Ultra Max Pro"

Nhãn này **không** nằm trong DLL. Pill home bind `text: viewModel.unLoginBtnText`,
mà `HomeUserInfoViewModel` lấy chuỗi qua `i18n.tr("join_pro")`; bảng dịch nằm ở
`Apps\9.7.1.4203\Resources\po\<lang>.po`. Vì vậy sửa `msgstr` của entry
`msgid "join_pro"` trong toàn bộ 25 file `.po` → nhãn đổi cả khi đổi ngôn ngữ UI.
Script: `cc_label.py --app <root> --apply` / `--verify` / `--restore`.

Các hướng đã thử và **không** ăn (ghi lại để khỏi mất thời gian): 49 chuỗi ASCII
`Join Pro` trong `VECreator.dll`, pool i18n `0xa1d2258`, blob QML nén
`b_0949f290.qml`. Byte-verify đúng mà UI không đổi — nhãn đến từ `.po`.

Ngoài ra:

- `Apps\Configure.ini` — ghim `last_version=9.7.1.4203` để app không tự nâng cấp.
- `Apps\ProductInfo.xml` — `verify enable="0"`.
- Đã vô hiệu hoá bộ cập nhật / bộ dò: `CapCut-DiffUpgrade.exe`, `hpatchz.exe`,
  `courgette64.exe`, `VEDetector.exe` → `*.exe.disabled` (giữ file, chỉ không chạy).
- Đã tắt thêm 3 file gửi crash / dò push: `parfait_crash_handler.exe`,
  `VECrashHandler.exe`, `push_detect.exe` → `*.disabled`. **Không** đổi tên
  `pc_push.dll`: bisect cho thấy thiếu file này app thoát ngay, không cửa sổ,
  không cả event log. Giữ nguyên nó.

### Đã kiểm chứng thực tế

- Mở app ở chế độ khách (guest), **không đăng nhập**.
- Lần verify đầu (5 patch gốc): clip 1:51, Export 1080p/HEVC/30fps → `1107 (2).mp4`,
  1920×1080, HEVC, 110.4 s, ~95 MB, không watermark ở 3 / 55 / 100 s.
- Lần verify đủ 20 patch: project có **hiệu ứng VIP** (Smooth slow-mo), bấm
  **Export** 1080p/HEVC/30fps:
  - Không paywall, không đòi đăng nhập, không báo "VIP draft".
  - Nút trong dialog export là **Export** (xanh), **không** còn "Join Pro to export".
  - File xuất ra: `1107 (2)(1).mp4`, 1920×1080, HEVC, 137.56 s, 121,254,837 byte.
  - Kiểm tra 4 góc tại 3 s / 68 s / 127 s: **sạch watermark**.
- Lần verify gate login (sau 5 patch watermark-config): export `1107 (2)(5).mp4`
  (67,972,996 B) và `1107 (2)(6).mp4` (69,090,842 B) từ chính cây portable này:
  1920×1080, HEVC, 30 fps, 2198 frame; dialog Export **không còn row
  "Remove watermark"**, bấm Export **không hiện dialog đăng nhập**, 4 góc ở 5 s /
  40 s / 72 s sạch watermark.
- Tắt `VEDetector.exe` xong vẫn mở app + mở project + export bình thường.
- Lần verify nhãn + chặn form đăng nhập (bộ 21 patch, cả 2 cây byte-identical):
  pill home hiện **Ultra Max Pro**; bấm pill, bấm `Templates`, bấm avatar →
  **không** cửa sổ `356×544` nào xuất hiện, chỉ còn window `('CapCut', 1400, 830)`.
- Lần verify 25 patch: thêm 3 gate caption/benefit/update; hai lượt export
  `capt2.mp4` (24,524,473 B) + `capt2.srt` (1160 B, UTF-8, timing
  `00:00:00,100 --> 00:00:01,200`, tiếng Nhật đúng) cùng một `Name`.
- Lần verify cuối (2026-11-08, project có filter + text + sticker + transition):
  `1107 (2)(14).mp4` — HEVC 1920×1080 yuv420p bt709, 30 fps, 24,752 s,
  22.720.760 B; audio AAC 44,1 kHz stereo, 172 kbps; tile 4 góc ở 3 s và 12 s
  **sạch watermark**. `cc_patch.py --verify` = `ALL OK` (26/26) trên cả hai cây.
- Patch 26 (2026-11-09): bật **Captions → Identify filler words** trong project
  thật → switch bật, **không còn popup "You're using a Pro feature"**. Switch ghi
  property `[model+0x40]` và emit Qt signal index 6, tức UI thật; phần nhận diện
  filler vẫn phụ thuộc server `audio_subtitle/submit` + cờ matrix
  `filler_word_using_matrix.enable`, nên kết quả cuối phải xem toast
  "<N> filler word found" sau khi bấm **Generate**.
- `cc_patch.py --verify` trên cả `D:\manixmuse\capcut_free` và
  `%LOCALAPPDATA%\CapCut`: `RESULT: ALL OK` (26/26).

---

## 4. Hiệu ứng: "lúc có lúc không"

Draft **không** chứa hiệu ứng. Nó chỉ lưu đường dẫn tuyệt đối tới cache của máy
đã tạo draft:

```
C:\Users\<user>\AppData\Local\CapCut\User Data\Cache\effect\<effect_id>\<md5>\
```

`<md5>` là thư mục **đã giải nén**; gói gốc nằm cạnh nó là `<md5>_tmp` — thật ra
là một file **ZIP** (`50 4b 03 04`), giải nén ra đúng 1:1.

Ba tình huống rất dễ gặp:

1. **Mở project, hiệu ứng không hiện, không báo lỗi.** Gói chưa được giải nén
   trên máy này (chỉ có `_tmp`), hoặc chỉ còn `_tmp_dtm.<số>` (tải dở), hoặc chưa
   từng tải. Project vẫn mở bình thường, chỉ là hiệu ứng mất — mất luôn khi export.
2. **Cùng một project, lần này có, lần sau mất.** CapCut chốt việc "nạp hay không
   nạp hiệu ứng" **một lần** lúc mở project. Nếu lúc đó gói đang được kiểm tra
   lại / tải lại, hiệu ứng bị bỏ **im lặng** cho cả phiên, kể cả lúc export.
   Không phải lỗi project, không phải lỗi patch.
3. **Copy project sang máy khác thì mất sạch hiệu ứng**, dù máy đó có gói — vì
   `path` vẫn trỏ `C:\Users\<user cũ>\...`.

Đo thật trên máy build: cùng draft `1107 (2)`, `draft_content.json` **giống nhau
từng byte**, 6 lần export cho 4 lần hiệu ứng đen-trắng ăn (`SATAVG≈1.1`) và 2 lần
mất (`SATAVG≈17.9`). Không có frame nào lưng chừng — hoặc cả clip có, hoặc cả clip
không. Nên **preview là nguồn sự thật**: preview không thấy thì file xuất cũng
không có.

**Cách xử lý, theo thứ tự**

1. Nhìn preview trước khi bấm Export.
2. Preview thiếu mà project có → **đóng project, mở lại** (phiên mới).
3. Vẫn thiếu → kiểm tra cache bằng `effect_audit.py` (template của skill
   `capcut-crack`):

   ```powershell
   D:\python\python.exe <skill>\templates\effect_audit.py --scan
   D:\python\python.exe <skill>\templates\effect_audit.py --scan --repair
   D:\python\python.exe <skill>\templates\effect_audit.py --scan --repath
   D:\python\python.exe <skill>\templates\effect_audit.py --check-video out.mp4 --expect desat
   ```

   - `--repair`: giải nén `<md5>_tmp` → `<md5>` (qua `.xtmp` + `os.replace`,
     verify zip trước khi swap). Cứu được gói còn `_tmp`.
   - `--repath`: viết lại `path` về cache máy hiện tại — bắt buộc khi copy project
     sang máy/user khác.
   - `--check-video`: nghiệm thu thật bằng `signalstats`/`SATAVG`. "Export xong
     không lỗi" **không** chứng minh hiệu ứng đã ăn.
4. Chỉ còn `_tmp_dtm.<số>` hoặc không có gì → mở project, vào tab **Effects**,
   bấm lại đúng hiệu ứng đó để CapCut tải lại.
5. **Đừng xoá** `%LOCALAPPDATA%\CapCut\User Data\Cache` và đừng bấm "Clear cache":
   mất gói hiệu ứng của mọi project cũ.

Chi tiết số đo + string CapCut tự thừa nhận: skill `capcut-crack`,
`references/effects.md`.

### 4b. Ô hiệu ứng trong panel xoay vòng — **bình thường, không phải lỗi**

Vào tab **Effects** / **Transitions**, nhiều ô hiện vòng xoay rất lâu dù máy đã
có hàng trăm gói hiệu ứng. Đây là **tính chất của app**, không phải hỏng patch và
**không ảnh hưởng gì tới clip trên timeline hay file xuất**.

Ba thứ khác nhau, đừng lẫn:

| Thành phần | Vị trí | Tải khi nào |
|---|---|---|
| gói hiệu ứng (shader/Lua/scene) | `Cache\effect\<effect_id>\<md5>\` | khi **bấm** vào ô |
| ảnh bìa của ô (webp **động**) | `Cache\image\` | khi **cuộn** tới ô |
| danh mục (tên, ảnh, thứ tự) | `Cache\ressdk_db\<hash>\rp.db` | khi **mở** panel |

Gói hiệu ứng **không chứa file ảnh nào** (đã kiểm: 48 file, 0 ảnh). Nên tải xong
gói không làm ảnh bìa hiện ra — ảnh bìa tải riêng, và phần lớn là ảnh **động**
nặng: trung bình ~360 KB, có ô tới **2,4 MB**. Một trang 50 ô ngốn tới **~18 MB**.

Số đo thật trên máy build: một trang 50 ô mất **~81 giây** với ảnh động, ~15 giây
với ảnh tĩnh, và **0,6 giây** nếu tải song song. Máy build đo cùng một URL hai lần
được **138 ms** và **21.900 ms** — độ trễ CDN dao động rất mạnh, không phải máy anh
yếu.

**Nên làm**

1. Ô xoay → **bấm vào ô mình cần**. Hiệu ứng đã có trong cache thì lên ngay, kể cả
   khi ô bên cạnh vẫn xoay.
2. Bấm mà cũng không lên → gói chưa có, xử theo mục 4 ở trên.
3. Để lần sau nhanh: cứ dùng bình thường, ảnh bìa sẽ tích vào cache dần. **Đừng
   xoá** `Cache\image`, `Cache\ressdk_db`, `Cache\effect`.
4. `Cache\ressdk_db` chiếm ~900 MB là **bình thường** — đó là danh mục + bộ nhớ
   đệm HTTP đang hoạt động, không phải rác.

Đã thử và **không** được: sửa URL ảnh bìa để xin ảnh tĩnh thay ảnh động. CDN của
CapCut ký chữ ký trên toàn bộ URL nên đổi một ký tự là trả `403`. Không có tinh
chỉnh cấu hình nào của app cho việc này. Đừng mất thời gian tìm.

Chi tiết số đo: skill `capcut-crack`, `references/catalog.md`.

### 4c. Báo **"Network error. Try again later."** trong panel — đọc kỹ mục này

Đây là câu hỏi dễ gây hiểu lầm nhất. Nhiều người thấy lỗi này rồi kết luận "bản
crack hỏng" hoặc "mạng yếu". **Cả hai đều không đúng.**

**Kết luận trước, cho gọn:** lỗi này **không** làm hiệu ứng hỏng. Hiệu ứng đã có
trên máy vẫn dùng bình thường, vẫn render, vẫn xuất ra file. Nó chỉ làm **danh sách
trong panel** không cập nhật được cái mới.

> **Cập nhật 2026-11-08 — panel đã có danh mục thì mở offline được.** App đọc
> `Cache\ressdk_db\*\rp.db` → bảng `http_cache` **trước**, chỉ khi trượt cache mới
> gọi server (và mới nhận `ret 2009/2010`). Nghĩa là panel từng mở thành công một
> lần sẽ mở lại bình thường, không cần đăng nhập. Đừng xoá `ressdk_db`.
> Chi tiết kỹ thuật + cách tự tạo row cache: skill `capcut-crack`,
> `references/cache-key.md` và `templates/cc_panel_forge.py`.

**Vì sao có lỗi này:** CapCut chỉ cho tải danh mục hiệu ứng khi biết **bạn là ai**
(tài khoản nào, hạng gì). Bản portable này cố tình không đăng nhập, nên khi app hỏi
server, server trả lời kiểu *"tôi cần biết anh là ai"* — app hiển thị thành "Network
error".

Đo thật trên máy: server trả lời trong **329 mili giây**, tức mạng hoàn toàn tốt.
Nó **từ chối nội dung yêu cầu**, không phải đường truyền có vấn đề.

**Vì sao hồi anh đăng nhập Pro thì nhanh:** lúc đó app gửi kèm danh tính, server trả
về một gói danh mục **đã lọc sẵn** đúng những gì tài khoản được dùng — một lần, xong.
Không đăng nhập thì app phải hỏi lại nhiều lần và bị từ chối, nên vừa chậm vừa báo lỗi.

Đây là **giới hạn ở phía server CapCut**, không phải chỗ có thể sửa trong file của
app. Nói thẳng: hai yêu cầu *"không cần đăng nhập"* và *"panel nhanh y như có Pro"*
**loại trừ nhau**. Không có cách nào có cả hai.

**Cách kiểm tra hiệu ứng của anh có thật sự dùng được không** — đếm gói đã giải nén:

```powershell
$E = "$env:LOCALAPPDATA\CapCut\User Data\Cache\effect"
$ok = 0
foreach ($d in Get-ChildItem $E -Directory) {
  foreach ($s in Get-ChildItem $d.FullName -Directory -ErrorAction SilentlyContinue) {
    if (Test-Path (Join-Path $s.FullName "config.json")) { $ok++ }
  }
}
"Goi hieu ung dung duoc: $ok"
```

Máy build đo được **281 gói dùng được**, trong đó **121 gói VIP thật**. Nếu patch
hỏng thì con số VIP phải là **0**. Nó không phải 0 — nên patch đang chạy đúng.

**Kẹt ở `Downloading effect...` trên timeline** — đây mới là thứ cần sửa. Nguyên
nhân là file tải **dở dang**, không phải gói hỏng:

```
C:\Users\<user>\AppData\Local\CapCut\User Data\Cache\effect\<mã>\<mã>_tmp_dtm.<số>
```

Mở đúng thư mục đó, nếu bên trong **chỉ có** file `_tmp_dtm...` thì xoá cả thư mục,
rồi bấm lại hiệu ứng — nó sẽ tải mới từ đầu và chạy.

**Đừng làm** những việc sau, đã thử và hỏng:

- Chặn `capcut.com` bằng file hosts để "cho hết gọi mạng" → mất luôn khả năng tải
  gói hiệu ứng mới. Tệ hơn nhiều.
- Sửa file `.dll` để tắt phần gọi danh mục → vùng code đó bị mã hoá bảo vệ
  (VMProtect) và không có thông tin gỡ lỗi. Sửa vào là app crash, không tìm ra
  nguyên nhân.
- Xoá `Cache\ressdk_db`, `Cache\image`, `Cache\effect` → mất toàn bộ danh mục và
  ảnh bìa đã có, lần sau chậm hơn rất nhiều.

Chi tiết kỹ thuật đầy đủ: skill `capcut-crack`, `references/catalog.md` mục 8b và
`references/pitfalls.md` #36.

### 4d. `Couldn't download effect. Try again.` — **có cách chữa hẳn**

Đây là lỗi khác với `Network error` ở mục 4c. `Network error` là panel không lấy
được danh mục. `Couldn't download effect` là **một gói cụ thể** tải hỏng, hiện
thành dòng đỏ trên timeline.

**Tin tốt: server hoàn toàn không chặn.** Đo thật trên máy build, lấy link tải của
đúng những gói đang báo lỗi:

| gói | loại | kết quả |
|---|---|---|
| Techno Meltdown | miễn phí | **200 OK, 5.703 KB, 214 ms** |
| Wave of Love | VIP | **200 OK, 973 KB, 80 ms** |

Cả hai tải về là file ZIP hợp lệ, và **mã kiểm tra (md5) khớp 100%** với catalog.
Nghĩa là gói tốt, đường truyền tốt — chỉ là app không dùng đúng link đó.

Vì vậy có tool tải thẳng, làm thay việc app bỏ sót.

**Cách dùng**

Mở Command Prompt hoặc PowerShell, chạy (thay `<skill>` bằng đường dẫn thư mục skill
`capcut-crack`):

```powershell
# Xem còn thiếu gói nào
D:\python\python.exe "<skill>\templates\cc_effect_fetch.py" --list

# Tải đúng một gói (effect_id lấy từ tên thư mục trong Cache\effect)
D:\python\python.exe "<skill>\templates\cc_effect_fetch.py" --id 7667916541094120712

# Tải hết những gói đang thiếu (18.525 gói, khoảng 1–2 GB)
D:\python\python.exe "<skill>\templates\cc_effect_fetch.py" --all --jobs 8
```

Tool tự kiểm tra mã md5 trước khi giải nén, nên không cài được gói hỏng. Chạy xong
mở lại CapCut là dùng được.

**Lấy `effect_id` ở đâu:** trong `Cache\effect\`, mỗi thư mục là một `effect_id`.
Thư mục **rỗng** hoặc chỉ có file `_tmp_dtm...` là gói chưa tải xong — đó chính là
gói cần vá.

**Lưu ý:** tool chỉ để **vá chỗ app bỏ sót**. App vẫn tự tải được khi mạng tốt — lúc
chạy thử, app tải thêm 20 gói trong 15 phút. Đừng tải hết 18.525 gói nếu không cần;
chỉ tải cái anh thực sự dùng.

---

## 5. Những gì KHÔNG thể mở client-side

Đây là giới hạn thật của kiến trúc, không phải "patch thiếu":

- **Kho hiệu ứng / filter / sticker / template / nhạc**: danh mục và file tải từ
  server CapCut, gắn với tài khoản. Máy không vào được CDN của họ sẽ hiện
  `No internet connection` — không có gì để bật.
- **Tính năng AIGC**: AI video, AI image, xoá nền bằng AI, digital human, TTS,
  dịch phụ đề AI, cloud render… đều chạy trên server và trừ credit tài khoản.
  Không có credit thì không chạy, patch file cũng không sinh ra credit.
- **Tài khoản**: các mục cần đăng nhập để đồng bộ (cloud, cộng tác, share link)
  vẫn cần đăng nhập thật.
- **Một job vừa video vừa phụ đề** (`.mp4` + `.srt` cùng lượt Export): local
  export service trả delegate error `1` / `10007`. Xuất 2 lượt theo mục 2.

Nói ngắn: phần **chạy trên máy** (dựng, cắt, hiệu ứng có sẵn trong bộ cài, export
không watermark, không chặn VIP draft) đã mở. Phần **chạy trên server** thì không.

---

## 6. Cấu trúc thư mục

```
capcut_free\
├─ start_capcut.bat          ← chạy file này (lần đầu → tạo shortcut Desktop)
├─ README.md
└─ Apps\
   ├─ CapCut.exe             ← launcher/updater (đừng chạy)
   ├─ Configure.ini          ← ghim phiên bản
   ├─ ProductInfo.xml        ← verify=0
   └─ 9.7.1.4203\            ← app thật
      ├─ CapCut.exe          ← file được start_capcut.bat gọi
      ├─ videoeditor.dll     ← đã patch (watermark + VIP draft)
      ├─ VECreator.dll       ← đã patch (isVipFeature + paywall export + caption gate)
      ├─ Resources\po\*.po   ← entry join_pro = "Ultra Max Pro"
      └─ *.exe.disabled      ← 7 file updater / detector / crash / push đã tắt
```

Bản backup DLL gốc (chưa patch) không nằm trong gói, giữ riêng ở
`D:\manixmuse\capcut_backup\` trên máy build. `src\hook\dllmain.cpp` là mã của
hướng hook cũ, **không** được dùng và không cần cho bản này.

---

## 7. Lưu ý khi dùng / khi gửi cho người khác

- **Đừng cập nhật**, đừng chạy installer của CapCut bản mới: cài đè là mất patch.
- Đừng copy đè `videoeditor.dll` / `VECreator.dll` từ nguồn khác vào.
- Nếu Windows Defender báo: đây là file gốc của CapCut bị sửa vài byte, không phải
  malware; thêm ngoại lệ thư mục là được.
- Muốn kiểm tra patch còn nguyên: chạy lại `cc_patch.py --verify` với cùng spec
  (exit 0 = `RESULT: ALL OK`, 26/26). Bảng RVA ở mục 3 dùng để soi bằng hex editor.
- Gói này không kèm tài khoản, không kèm key, không gọi về server nào của bên thứ ba.
- Gói **không** kèm `%LOCALAPPDATA%\CapCut` (draft, cache hiệu ứng, setting của
  máy đóng gói). Người nhận có app sạch, tự tạo project mới. Nếu muốn gửi kèm
  project: copy `Cache\effect\<id>\<md5>` của đúng các `effect_id` draft dùng, rồi
  chạy `effect_audit.py --repath` trên máy nhận.
