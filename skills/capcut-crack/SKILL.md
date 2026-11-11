---
name: CapCut Crack
description: Quy trình patch tĩnh (byte patch tại chỗ, không hook DLL) cho CapCut PC — bỏ watermark khi export, bỏ chặn "VIP draft", mở khoá VipManager::isVipFeature, diệt paywall export + nút "Join Pro to export", mở export phụ đề .srt (gate checkExportBenefit/checkWithHolding + quy trình 2 lượt .mp4/.srt cùng tên), tắt updater/detector, verify bằng byte + test export thật. Kèm quy trình rediscover RVA cho build/version khác và bộ tool UI automation để tự bấm Export. Dùng khi user muốn sửa, patch, verify hoặc chẩn đoán bản CapCut đã crack. TUYỆT ĐỐI không đóng gói zip trong skill này — việc đóng gói là skill capcut-pack và chỉ chạy khi user yêu cầu rõ ràng.
---

# CapCut Crack — Playbook

Anchor sống: **CapCut PC 9.7.1.4203**, cây portable `D:\manixmuse\capcut_free`,
app thật ở `capcut_free\Apps\9.7.1.4203\`. Mọi số RVA dưới đây là của build đó.
Build khác → đọc `references/rediscovery.md` rồi thay spec, **không** đoán RVA.

## 0. Luật cứng (vi phạm là hỏng việc)

1. **Sửa tại chỗ.** Patch byte thẳng trên DLL trong cây đang chạy. Không tạo bản
   song song, không đổi cấu trúc thư mục, không copy sang chỗ khác để "thử".
2. **KHÔNG đóng gói.** Khi user yêu cầu sửa/thêm/bớt patch: chỉ sửa file +
   `spec_all.json` + `README.md`. Không zip lại, không tạo installer, không
   "tiện tay" làm gói mới. Đóng gói là skill `capcut-pack`, chỉ chạy khi user
   nói rõ "đóng gói / pack / gửi cho người khác".
3. **Backup ra ngoài cây ship** (`..\capcut_backup\`). File `.capcut_orig` nằm
   trong `capcut_free\` sẽ bị cuốn vào zip và làm gói nặng thêm ~350 MB.
4. **Tắt app trước khi ghi.** CapCut giữ DLL mapped; ghi trực tiếp làm file bị
   truncate về 0 byte. Xem `references/pitfalls.md` mục 1.
5. **Không đụng file khác.** Chỉ 2 DLL + `Resources\po\*.po` (nhãn UI) +
   `Configure.ini` + `ProductInfo.xml` + 4 file updater bị đổi tên. Không patch
   `CapCut.exe`, không chọt vào section `.vmp*`.
6. **Ngữ nghĩa ngược đời:** `isVipFeature` / `IsVipDraft` trả **`false`** = đã
   mở khoá. `true` = bị khoá. Đừng "sửa lại cho đúng".
7. **Byte-verify không phải bằng chứng.** Luôn chạy test hành vi (mục 4) sau khi
   patch. Patch đúng byte mà app vẫn chặn là chuyện bình thường.
8. **`ret` trần chỉ dùng khi hàm trả `void`.** `videoeditor!0xfc4230`
   (`get_vip_features`) trả con trỏ list: patch `C3` trần để `EAX` rác → caller
   đọc rác, home QML trắng và app tự thoát sau ~90 s. Dùng `31 C0 C3`
   (`xor eax,eax; ret`). Cùng lý do: `addWaterMark`/`addWaterMarkFragment` mới
   được phép `C3` trần.

## 1. Bản đồ patch (9.7.1.4203)

**26 patch, 2 DLL** (11 `videoeditor.dll` + 15 `VECreator.dll`). Bảng dưới là thứ tự áp trong `spec_all.json`.

| # | File | RVA | Byte | Hàm | Tác dụng |
|---|---|---|---|---|---|
| 1 | `videoeditor.dll` | `0x163cda0` | `C3` | `lvve::NewVEWrapper::addWaterMark` | export không watermark |
| 2 | `videoeditor.dll` | `0x163d280` | `C3` | `addWaterMarkFragment` | không watermark từng fragment |
| 3 | `videoeditor.dll` | `0xfb1620` | `32 C0 C3` | `VipDraftManager::IsVipDraft` | draft không bị coi là VIP |
| 4 | `videoeditor.dll` | `0xfb1640` | `32 C0 C3` | `IsVipDraft` (impl) | nhánh impl cũng false |
| 5 | `videoeditor.dll` | `0xfa47b0` | `32 C0 C3` | `AttachmentBusinessControl::is_vip_feature` | engine không khoá feature |
| 6 | `videoeditor.dll` | `0xfa47c0` | `32 C0 C3` | `AttachmentBusinessControl::is_vip_material` | engine không khoá material |
| 7 | `videoeditor.dll` | `0xfa00a0` | `31 C0 C3` | `AttachmentBusinessControl::get_vip_feature_pay_status` | pay status = 0 (free) |
| 8 | `videoeditor.dll` | `0x112ece0` | `31 C0 C3` | `verify::DraftResourcesFetcher::get_draft_vip_feature_list` | list feature export luôn rỗng |
| 9 | `videoeditor.dll` | `0x1145ea0` | `31 C0 C3` | `verify::DraftResourcesFetcher::get_vip_resources` | list material export luôn rỗng |
| 10 | `videoeditor.dll` | `0x112eaaa` | `48 89 F0 E9 8A 51 00 00` | `GetDraftVipResources` (giữa hàm) | draft → `std::list` rỗng hợp lệ |
| 11 | `videoeditor.dll` | `0xfc4230` | `31 C0 C3` | `VipFeaturesFetcher::get_vip_features` | trả `nullptr` → giết nút "Join Pro to export". **Không dùng `C3` trần** (xem mục 0, luật 8) |
| 12 | `VECreator.dll` | `0x4f86880` | `32 C0 C3` | `VipManager::isVipFeature` | UI không khoá tính năng VIP |
| 13 | `VECreator.dll` | `0x4a2b4f0` | `31 C0 C3` | WebReview `isVipBlock` | web-review không khoá |
| 14 | `VECreator.dll` | `0x31f44d0` | `31 C0 C3` | `ExportVipRightsViewModel::vipBlock` | dialog export không thấy block |
| 15 | `VECreator.dll` | `0x370d33a` | `00` | lưu `vipBlock` | luôn lưu `0` |
| 16 | `VECreator.dll` | `0x48cd80c` | `EB` | nhánh precheck export (`75`→`EB`) | luôn đi tiếp, không paywall |
| 17 | `VECreator.dll` | `0x1235560` | `B0 01 C3` | `AccountQmlContext::isLogin` | QML luôn thấy đã đăng nhập |
| 18 | `VECreator.dll` | `0x43ce31b` | `31 C0 88 03 48 83 C4 20 5B C3` | `ExportWatermarkOptionsViewModel::ReadProperty` case 1 (`isRemoveWatermarkEnable`) | trả `false` → ẩn row "Remove watermark" khỏi dialog Export |
| 19 | `VECreator.dll` | `0x65f7de0` | `31 C0 C3` | config getter `watermark_hidden` | luôn `false` (bỏ qua state đã lưu) |
| 20 | `VECreator.dll` | `0x65f7ea0` | `31 C0 C3` | config getter `watermark_hidden_from_export` | luôn `false` (bỏ qua state đã lưu) |
| 21 | `VECreator.dll` | `0x1348840` | `48 C7 02 00 00 00 00 48 C7 42 08 00 00 00 00 C3` | entry `CCAccountLoginDialog` | stub 16 byte: zero functor + `ret` → mọi đường mở form login thành no-op (`C3` rơi vào byte cuối `lea rbp,[rsp-0x2f]` của bản gốc, không bao giờ chạy) |
| 22 | `VECreator.dll` | `0x13a9faa` | `31 C0 90 90 90` | `call ShouldNotifyUpdate` (`0x13bd9f0`) | `xor eax,eax` → gate "đến giờ nhắc update" luôn `false`, cửa sổ `'Version update'` không được tạo/show (trước patch: tạo hidden ở t≈5.1 s) |
| 23 | `VECreator.dll` | `0x74660c3` | `41 B7 01 90` | lambda trong `checkExportBenefit` (`movzx edi,byte ptr [rdx]` → `mov r15b,1 ; nop`) | ép `r15b` (`can_use`) = 1, benefit check không bao giờ thấy "không có quyền" |
| 24 | `VECreator.dll` | `0x6cf1288` | `90 90 90 90 90 90` | `je +0x8c` trong `checkExportBenefit` | bỏ nhánh trial/benefit-missing → không rơi vào return paywall |
| 25 | `VECreator.dll` | `0x44bee77` | `B2 01 90 90` | `ExportHomeBottomModel::checkWithHoldingThenStart` (`movzx eax,byte ptr [rsi]` → `mov dl,1 ; nop ; nop`) | ép cờ holding = 1. **Bắt buộc để export phụ đề (.srt)**: captions bật mà thiếu patch này → hàm trả `0` → dialog "Network error" |
| 26 | `VECreator.dll` | `0x1f71d40` | `31 C0 90 90 90` | trong setter `0x1f71c10` (QML property dispatcher `0x1d3ca37`): `call 0x1817cfa40` (`e8 fb dc 85 ff`, getter `+0x60`) → `xor eax,eax ; nop x3` | bật **Captions → Identify filler words** không còn popup "You're using a Pro feature". `je 0x1f7207f` luôn nhảy nên `call 0x181d1b460` (show dialog, 56 caller) không tới được. Getter `0x1817cfa40` có **121 caller** → chỉ patch call site |

**26 patch tĩnh.** Trước đây 3 patch (#23–25) phải tiêm runtime bằng Frida;
nay đã bake thành byte trong cả hai cây (`capcut_free` và `%LOCALAPPDATA%\CapCut`).
Patch 23/24 là **export benefit gate**, patch 25 là **holding gate của caption** —
thiếu bất kỳ cái nào thì tick **Captions (export .srt)** → Export sẽ hiện hộp
thoại `Can't export / Network error. Check your internet connection and try
again.` và không ghi file nào.

Patch 26 là **UI gate của "Identify filler words"**. Nó chỉ bỏ popup Join Pro:
setter vẫn ghi `[this+0x40] = 1` và vẫn emit Qt signal (`0x1d76570`, signal index 6).
Nhận diện filler thật chạy ở pipeline caption (`/lv/v1/audio_subtitle/submit`,
`TranscriptRecognize::handleFillerResultDirectly`) và còn một cờ cấu hình từ xa
`filler_word_using_matrix.enable`. Vì vậy patch này **mở được công tắc**, nhưng
không bảo đảm server trả kết quả filler — muốn biết phải Generate 2 lượt
(bật/tắt) rồi so dấu trên transcript. Đừng hứa với user là "đã dùng được".

`VECreator.dll!0x6cd9f16` (`41 0F B6 C4` → `31 C0 90 90`, export entry
`0x6cd9ac0`) **đã bỏ khỏi spec**: `0x48cd80c` chặn paywall sớm hơn và đã verify
end-to-end. Thêm lại `0x6cd9f16` là tuỳ chọn, không cần cho bản 9.7.1.4203 này.

**Gate login khi export (đã diệt):** bật toggle "Remove watermark" rồi bấm Export
làm `ExportWatermarkOptionsViewModel` mở `account::CCAccountLoginDialog`
(356×544, QML `qrc:/GeneralBizUI/login/LoginEntranceDialog.qml`), vì key
`vip_export.remove_watermark_need_login` (`rva 0xdaa0f23`) bật. Gate **không**
phải check VIP: ép `isVip`/`isVipOrGroupVip`/`isStandardVip`/`isUltraVip` = true
vẫn còn dialog. Cách diệt đúng: ẩn row (patch 18) + ép 2 config getter về `false`
(patch 19, 20). State cũ nằm ở
`%LOCALAPPDATA%\CapCut\User Data\Config\commonSetting.ini`
(`watermark_hidden=true`, `watermark_hidden_from_export=true`) — patch 19/20 làm
app bỏ qua nó, nên máy đích có sẵn state bẩn vẫn không bị gate.

`32 C0` = `xor al, al` (return false), `31 C0` = `xor eax, eax` (return 0),
`C3` = `ret`. Với hàm trả `bool`/`int` trong `rax`, đây là stub ngắn nhất và
không phá stack. `90` là `nop` để lấp phần lệnh còn lại (`movzx eax, r12b` =
`41 0F B6 C4`, 3 byte → `31 C0 90 90` 4 byte, đè luôn byte đầu lệnh kế).

**Paywall export thật nằm ở `VECreator!0x6cd9ac0`** — hàm trả `bool` "draft có
VIP resource". Nó **không** đi qua `ExportVipRightsViewModel::exportBtnClicked`
(`0x6cf86a0`); đã chứng minh bằng Frida: bấm Export, `0x6cd9ac0` được gọi,
`0x6cf86a0` không. Đừng patch `exportBtnClicked` rồi kết luận "không ăn".

Ngoài DLL:

- `Apps\Configure.ini` — `last_version=9.7.1.4203` (ghim, không tự nâng cấp).
- `Apps\ProductInfo.xml` — `verify enable="0"`.
- `Apps\9.7.1.4203\{CapCut-DiffUpgrade,hpatchz,courgette64,VEDetector}.exe`
  → đổi tên `*.exe.disabled` (giữ file, không xoá).
- `Apps\9.7.1.4203\Resources\po\<lang>.po` — nhãn UI (xem mục 1b).

Chi tiết offset, section map, string offset, vtable: `references/anchors.md`.

## 1b. Nhãn UI lấy từ `.po`, không phải từ DLL

Pill Premium ở home hiển thị `text: viewModel.unLoginBtnText`, và
`HomeUserInfoViewModel` resolve qua `i18n.tr("join_pro")` → tra bảng dịch trong
`Apps\9.7.1.4203\Resources\po\<lang>.po`. Muốn đổi nhãn (ví dụ
`Join Pro` → `Ultra Max Pro`):

```powershell
D:\python\python.exe <skill>\templates\cc_label.py --app $APP --dry
D:\python\python.exe <skill>\templates\cc_label.py --app $APP --apply     # 25 ngôn ngữ
D:\python\python.exe <skill>\templates\cc_label.py --app $APP --verify     # exit 0 = ALL OK
D:\python\python.exe <skill>\templates\cc_label.py --app $APP --restore
```

`--text "..."` đổi chuỗi đích (mặc định `Ultra Max Pro`), `--only en,vi-VN` giới hạn
ngôn ngữ. Backup ghi ra `..\capcut_backup\po\<version>\`, **không** nằm trong cây ship.

Đừng đi tìm nhãn này trong DLL — đã thử và **không** ăn (ghi lại để khỏi mất thời gian):

- 49 chuỗi ASCII `Join Pro` rải trong `VECreator.dll` (đổi hết sang `UltraPro`: UI
  vẫn `Join Pro`).
- Pool i18n tại file offset `0xa1d2258`.
- Blob QML nén `b_0949f290.qml` (`vipInfoArea` + `background_pro_152X22`): đúng là
  component dùng `unLoginBtnText` nhưng là **card profile**, không phải pill; patch
  nội dung rồi nén lại đúng 4146 byte vẫn không đổi UI.
- Hook `QQuickText::setText` thấy đúng chuỗi `Join Pro`, nhưng backtrace chỉ toàn
  frame `Qt6Qml.dll` (binding evaluator) — không truy ra nguồn.

Cách xác nhận nhanh: sửa `msgstr` của `msgid "join_pro"` trong `en.po`, chạy lại
app, chụp vùng pill. Đổi ngay = đúng nguồn.

## 1c. Pill ở title bar editor (`Unlock for -`) — chỉ patch `setText` mới ăn

Nhãn này **không** nằm trên đĩa: quét UTF-8 + UTF-16 toàn bộ cây cài đặt chỉ thấy
literal trong `.nx` của chính mình. Runtime hook cho ra 2 chuỗi:

| Chuỗi | Dài | Nguồn (backtrace) |
|---|---|---|
| `Unlock for -` | 12 | `Qt6Qml+0x19a8e6` (binding `HomeUserSubscribeScrollText` → `VimoColorText`) |
| `Unlock for - | Unlock for -` | 27 | `Qt6Core+0xa89af` (marquee ghép `A | B`) |

Nên patch `.po` / DLL string / QML blob đều vô nghiệm (blob QML trong `VECreator`
là **compiled QML**, sửa zlib payload là inert). Đường duy nhất: thêm section `.nx`
vào `Qt6Quick.dll`, `E9` từ `?setText@QQuickText@@QEAAXAEBVQString@@@Z` (RVA
`0xa4840`) sang stub, stub match prefix `Unlock for` rồi thay bằng
`QString::fromUtf16` (heap thật) → gọi lại thân gốc → `~QString` → `ret`.

```powershell
D:\python\python.exe <skill>\templates\cc_qtquick_label.py --dll $APP\Apps\9.7.1.4203\Qt6Quick.dll --single-only
D:\python\python.exe <skill>\templates\cc_qtquick_label.py --dll ... --verify     # OK ok
# bisect khi nghi stub: --compare-only (guard+so sánh, không rewrite), --match ZZZZ (không match)
```

`--single-only` bắt buộc: chuỗi 27 ký tự (marquee) phải để nguyên, rewrite nó sẽ
đổi cả dòng chạy chữ. `--text` đổi nhãn (mặc định `Ultra Max Pro`).

Trước khi patch, backup `Qt6Quick.dll` sạch ra `..\capcut_backup\qtquick\`
(`.d.bak` cho cây D:, `.c.bak` cho cây C:\\...\CapCut). Restore = copy `.bak` đè
rồi patch lại. Chi tiết ABI/lỗi stub: `references/pitfalls.md` mục 22, 25, 26.

## 2. Quy trình sửa (đúng thứ tự)

```powershell
# 0) xác định cây đang dùng
$APP = "D:\manixmuse\capcut_free"

# 1) xem hiện trạng byte — KHÔNG ghi gì
D:\python\python.exe <skill>\templates\cc_patch.py <skill>\templates\spec_all.json --app $APP --verify

# 2) nếu cần patch: tắt app rồi áp
D:\python\python.exe <skill>\templates\cc_patch.py <skill>\templates\spec_all.json --app $APP --kill

# 3) verify lại (exit 0 = đủ 26 patch)
D:\python\python.exe <skill>\templates\cc_patch.py <skill>\templates\spec_all.json --app $APP --verify

# 4) nhãn UI (nếu có đổi) kiểm tra riêng
D:\python\python.exe <skill>\templates\cc_label.py --app $APP --verify
```

`cc_patch.py` hỗ trợ `--dry` (in diff, không ghi), `--restore` (trả bản gốc từ
backup), `--backup-dir` (mặc định `..\capcut_backup`). Spec mới dùng
`{"app": "...", "files": {...}}`; spec phẳng cũ vẫn chạy.

Sau khi patch đổi (thêm/bớt dòng, đổi byte):

1. Cập nhật `spec_all.json` trong skill (và bản copy ở `capcut_tools\` nếu có).
2. Cập nhật bảng patch trong `capcut_free\README.md`.
3. Nhãn UI đổi qua `.po` thì chỉ cần `cc_label.py --apply` + `--verify`; không có
   byte nào của DLL thay đổi.
4. **Dừng.** Không rebuild zip.
## 3. Boot test sau khi patch

```powershell
Get-Process CapCut -ErrorAction SilentlyContinue | Stop-Process -Force
& "$APP\start_capcut.bat"
Start-Sleep 12
Get-Process CapCut | Select-Object Id,MainWindowTitle
```

Kỳ vọng: process path là `...\Apps\9.7.1.4203\CapCut.exe`, có cửa sổ `CapCut`,
home UI render. Nếu app chết ngay: patch sai offset (đè giữa lệnh) → `--restore`
rồi làm lại từ `references/rediscovery.md`.

## 4. Test hành vi (bắt buộc)

Guest mode, không đăng nhập:

1. Mở project có sẵn (hoặc import clip).
2. Export 1080p, H.264/HEVC, 30fps.
3. Kỳ vọng: không paywall, không đòi login, không hộp thoại "VIP draft".
4. Kiểm tra file xuất:

```powershell
D:\python\python.exe <skill>\templates\cc_export_check.py "D:\out\video.mp4" --app $APP --expect 1920x1080
```

Script in codec/resolution/duration/size, cắt frame ở 3 s / 50% / cuối-10 s và
cắt 5 tile 320×180 (4 góc + giữa). **Watermark phải nhìn tile góc** — frame full
resize xuống làm watermark biến mất khỏi mắt người kiểm tra.

Tiêu chí pass của lần verify gốc (20 patch): `1107 (2)(1).mp4`, 1920×1080,
HEVC, 137.56 s, 121,254,837 byte, không watermark ở 4 góc tại 3 s / 68 s / 127 s,
và nút trong dialog export là **Export** xanh (không phải "Join Pro to export").

## 4b. Export phụ đề (.srt) - bắt buộc 2 lượt

CapCut **từ chối** một job vừa có video vừa có subtitle. Không phải lỗi patch,
không phải lỗi mạng: local export service (VMProtect, `VECreator+0x6b63300`)
trả delegate error `1` với `error code 0x2717 / 10007`, `sub code 0x2706`, rồi
`StagePostCompile::processStorageDiskError` in `Storage location connect error`
→ UI hiện "Network error". Quyết định nằm trong code đã VMProtect, **không patch
tĩnh được** — đừng đốt thời gian vào `exportStart`/`internalResult`.

Kết quả đúng phải xuất **2 lượt, cùng một `Name`**:

| Lượt | Video | Captions | Kết quả |
|---|---|---|---|
| 1 | ✅ tick | ⬜ bỏ tick | `Name.mp4` |
| 2 | ⬜ bỏ tick | ✅ tick (Format `SRT`, Encoding `Unicode / UTF-8`) | `Name.srt` |

Bỏ tick **Video** ở lượt 2 là điều kiện duy nhất để service chấp nhận job phụ đề.
Captions-only chạy **offline hoàn toàn** (writer srt là native, không gọi mạng):
verify thật `1107 (2)(11).srt`, 1160 byte, UTF-8, timing
`00:00:00,100 --> 00:00:01,200`, tiếng Nhật `妻がまだ白い布` đúng.

Điều kiện để 2 file dùng chung base name: gõ **đúng cùng một `Name`** trong cả 2
lượt. Nếu tên đã tồn tại, CapCut tự thêm `(N)` vào **cả hai** file và chúng sẽ
lệch nhau (`Name(11).srt` vs `Name(12).mp4`) — đặt tên mới hoặc dọn file cũ trước.

Verify đã chạy thật trên build tĩnh (không Frida): `capt2.mp4` 24,524,473 byte +
`capt2.srt` 1160 byte, cùng một `Name`, cùng thư mục `EDIT`.

Lưu ý giữa 2 lượt: export xong, **chính cửa sổ Export biến thành trang Share**
(title vẫn `Export-<draft>`). Phải bấm `Close` (góc dưới-phải) rồi mới bấm Export
trên title bar để mở lại. Script mẫu: `templates/two_pass.py <name>`.

Toạ độ dialog Export (gốc = góc trên-trái dialog): Video checkbox `(367,194)`,
Audio `(367,261)`, Export GIF `(361,355)`, Captions `(361,446)` (chỉ thấy khi
cuộn xuống), nút Export `(598, dh-28)` — dùng `dh-28`, đừng hardcode `635` vì
dialog đổi chiều cao 663 / 633 / 443 theo trạng thái. Captions checkbox đang bật
= pixel teal trong hộp `x 352..372, y 435..458` (khi đã cuộn xuống hết).

Bẫy thực tế: cuộn xuống rồi cuộn lên không đối xứng — `+120×15` xuống rồi
`-120×12` lên không quay về đúng vị trí cũ, nên click `(367,194)` có thể trúng
"Color space" thay vì checkbox Video. Muốn chắc: cuộn **lên hết** (`+120×30`),
đọc pixel checkbox Video, rồi mới click nếu trạng thái sai. Bỏ tick cả Video lẫn
Captions → không còn output nào → nút Export **disable**, click không có phản hồi
(không log, không file) — đừng đoán là "export fail".

## 4c. Hiệu ứng "lúc có lúc không" — audit / repair / repath

Draft chỉ lưu **đường dẫn tuyệt đối** vào cache hiệu ứng, không lưu effect:
`C:/Users/<u>/AppData/Local/CapCut/User Data/Cache/effect/<effect_id>/<md5>`.
`<md5>` là thư mục **đã giải nén**; gói gốc nằm cạnh nó là `<md5>_tmp` — **ZIP
thật** (magic `50 4b 03 04`), giải nén ra đúng 1:1.

Hai kiểu hỏng, đừng lẫn:

- **Vĩnh viễn, theo project**: thư mục `<md5>` chưa từng được tạo (chỉ có `_tmp`,
  hoặc chỉ có `_tmp_dtm.<n>` tải dở, hoặc không có gì). Effect mất im lặng ở mọi
  lần render, không hộp thoại, không log user thấy.
- **Theo phiên, cùng một draft**: `draft_content.json` giống nhau từng byte mà
  export lúc ra effect lúc không. Đo thật: 6 lần export draft `1107 (2)` (BW
  Array đen trắng) → 4 lần `SATAVG≈1.1` (có effect), 2 lần `SATAVG≈17.9` (mất).
  Cả 26 giây hoặc có hoặc không → quyết định một lần lúc dựng render graph, khi
  `VideoEffectPathCorrector` / `TemplateEffectPathFetcher` không resolve được gói
  (gói đang stale/đang tải/chưa compile). **Preview là nguồn sự thật**: preview
  không thấy thì file xuất cũng không có.

```powershell
D:\python\python.exe <skill>\templates\effect_audit.py --scan
D:\python\python.exe <skill>\templates\effect_audit.py --scan --repair
D:\python\python.exe <skill>\templates\effect_audit.py --scan --repath   # draft copy từ máy khác
D:\python\python.exe <skill>\templates\effect_audit.py --check-video out.mp4 --expect desat
```

- `--repair`: giải nén `<md5>_tmp` → `<md5>` (qua `.xtmp` + `os.replace`, verify
  `testzip()` và so `namelist()`).
- `--repath`: viết lại `path` về cache máy hiện tại. Bắt buộc khi copy project
  sang máy/user khác, nếu không effect chết dù gói có sẵn.
- `--check-video`: nghiệm thu bằng `signalstats`/`SATAVG`, exit 3 khi sai kỳ vọng.
  "Export xong không lỗi" **không** chứng minh effect đã ăn.

Chi tiết số đo, string CapCut tự thừa nhận, hệ quả khi đóng gói:
`references/effects.md`.

## 4d. Panel "xoay vòng vòng" — catalog ≠ thumbnail ≠ gói effect

Câu hỏi lặp lại nhiều nhất: *"đã tải hết hiệu ứng về máy rồi mà icon vẫn xoay?"*
Ba thứ khác nhau, đừng lẫn:

| Thành phần | Vị trí | Tải khi |
|---|---|---|
| gói effect (shader/Lua/scene) | `Cache\effect\<effect_id>\<md5>\` | bấm card |
| ảnh bìa card (webp động) | `Cache\image\` | cuộn tới card |
| catalog (card + URL cover) | `Cache\ressdk_db\<hash>\rp.db` | mở panel / phân trang |

Số đo trên build này (2026-11-08):

- Gói `BW Array` giải nén 48 file, **0 file ảnh**; `config.json` không có field
  cover/thumb. Ảnh bìa **không** nằm trong gói effect.
- `ressdk_db` = 5 DB SQLite, **~911 MB**, 46 bảng nhưng **chỉ `http_cache` có
  row** (304/615/163/445/238). 527 trang category × 50 card = 26.350 card,
  7.003 effect unique. Mỗi item có `common_attr.cover_url.{small,static_img}`
  (`small` = webp **động**, `static_img` = poster tĩnh) + `md5` của gói.
- Tên file trong `Cache\image` **không** suy ra từ `effect_id`/`md5`
  (khớp 0/7003) → không đặt trước ảnh bìa bằng tay được.
- 120 card mẫu: ảnh động median **361 KB** (max 2.448 KB), poster median **7 KB**.
  50 card ảnh động ≈ **18,5 MB**; tuần tự 20 card lạnh mất 7,4 s (poster) /
  33,6 s (động) → 1 trang ≈ 18 s / 84 s. 24 thread song song: 373 ms.
- `x-expires` trong `cover_url` = **2027-09-29** (còn ~325 ngày) → không phải
  catalog hết hạn. `data:image` inline trong `http_cache` = 0/615.
- Cache gói lúc đo: **282 extracted / 4 tmp_only / 3 empty**; 3 thư mục rỗng có
  mtime 10:49–10:50, tức **sau** ảnh chụp 10:48 → panel đang tải lúc người dùng cuộn.

**Đừng thử "đổi URL sang poster tĩnh"** — đã đo và bị chặn: CDN trả **403** nếu bỏ
`&x-signature=` hoặc nếu sửa template mà giữ chữ ký cũ (0/40 mẫu). Chữ ký ký trên
**URL đầy đủ**, không phải trên key. Muốn có poster thì phải tra cặp URL trong
`rp.db` → thành subsystem có state, không phải patch tĩnh. Chi tiết + bảng 7 phép
thử: `references/catalog.md` mục 7b.

Trả lời cho user: card xoay là mạng + kiến trúc CDN, **không** phải lỗi patch,
**không** ảnh hưởng clip trên timeline. Gói đã có trong `Cache\effect` thì bấm là
render ngay (preview đúng → export đúng). Đừng xoá `Cache\effect`,
`Cache\image`, `Cache\ressdk_db`.

Chi tiết + lệnh kiểm tra: `references/catalog.md`.

## 4e. `Network error` trong panel — thiếu token, KHÔNG phải lỗi mạng

Triệu chứng: panel Effects hiện **"Network error. Try again later."**, timeline kẹt
`Downloading effect...`. Đây là câu hỏi lặp lại và rất dễ chẩn đoán sai thành "mạng
yếu" hoặc "bản crack hỏng".

Đo thật (POST + JSON body, GET cùng path trả 404):

```
POST api-heycan-pc-sg.capcut.com/artist/v1/panel/get_panel_info
  -> HTTP 200 trong 329 ms, {"ret":"2009","errmsg":"get categories error"}
POST .../effect/get_resources_by_category_id
  -> HTTP 200 trong 271 ms, {"ret":"2010",...}
```

200 trong ~300 ms = server trả lời bình thường. Nó từ chối **thân request** vì
thiếu danh tính, không phải vì đường truyền. TLS `TLSv1.3`, DNS 57–260 ms.

Vì sao có login thì nhanh: trong `http_cache` có hai biến thể query —
`_get_all_resource` (bản khách) và `_get_all_resource_filter_paid_type` (bản tài
khoản có hạng, server lọc sẵn đúng quyền). Bản thứ hai chỉ lấy được khi có token.

**Cập nhật 2026-11-08:** cache đứng trước network — có row đúng key là panel
render, không cần token. Công thức key + forge: mục 4f và `references/cache-key.md`.

**Patch `isLogin -> true` (`0x1235560`) không giải quyết được.** Nó đổi biến QML
để vẽ UI, không tạo token. Server đọc thân request, không đọc biến QML. Thứ thiếu là
dữ liệu, không phải logic — không byte nào trong DLL sinh ra token hợp lệ.

**Đừng patch vào `.vmp2`**: hàm dựng request panel nằm trong VMProtect, ba xref
(`0xcbedc7`, `0xcbff17`, `0x10e7e6b`) không có `RUNTIME_FUNCTION` trong `.pdata` →
không unwind info, patch là crash không debug được.

**Đừng chặn host bằng hosts file**: `api-heycan-pc-sg.capcut.com` phục vụ **cả**
`panel_info` **và** tải gói effect. Chặn là mất luôn khả năng tải gói mới.

### Ngoại lệ QUAN TRỌNG: tải gói thì KHÔNG bị chặn

`panel_info` bị từ chối, nhưng **link tải gói trong `item_urls[0]` vẫn 200 bình
thường**, md5 khớp catalog 100%, kể cả gói VIP. Đo thật: gói free 5.703 KB trong
214 ms, gói VIP 973 KB trong 80 ms, cả hai đều là ZIP hợp lệ.

Nghĩa là **server không chặn tải**. App chỉ không dùng đúng link — lỗi của app.
Khắc phục: `templates/cc_effect_fetch.py --id <effect_id>` tải thẳng và cài đúng
chỗ. Chi tiết mục 8c.

```powershell
D:\python\python.exe <skill>\templates\cc_effect_fetch.py --list        # xem thieu gi
D:\python\python.exe <skill>\templates\cc_effect_fetch.py --id <id>     # tai 1 goi
D:\python\python.exe <skill>\templates\cc_effect_fetch.py --panel <TOKEN> --limit 50   # tai theo panel
D:\python\python.exe <skill>\templates\cc_effect_fetch.py --all --max-mb 3000         # tai theo lo
```

Cách kiểm tra đúng: đếm gói trên đĩa, đừng tin panel

```python
import os, json
E = os.path.expandvars(r'%LOCALAPPDATA%\CapCut\User Data\Cache\effect')
ok = 0
for d in os.listdir(E):
    for s in os.listdir(os.path.join(E, d)):
        cfg = os.path.join(E, d, s, 'config.json')
        if os.path.exists(cfg):
            j = json.load(open(cfg, encoding='utf-8', errors='replace'))
            if (j.get('effect') or {}).get('Link'): ok += 1
print('render duoc:', ok)
```

Đo trên build này: **289 giải nén / 281 có Link hợp lệ**, trong đó **121 gói VIP
thật**. Patch hỏng thì con số VIP phải là 0.

Kẹt `Downloading effect...` → thư mục chỉ chứa `<md5>_tmp_dtm.<số>` là file tải dở:
**xoá cả thư mục**, bấm lại sẽ tải mới.

Chi tiết đầy đủ: `references/catalog.md` mục 8b, `references/pitfalls.md` #36.

## 4f. Panel `ret 2009/2010` — cache đứng trước network, forge được

`uniformFetchPanelInfo` đọc `rp.db` → `http_cache` **trước**, chỉ gọi
`checkCategoryUpdate` sau đó. Nghĩa là một row cache đúng key thì panel render
**offline**, không cần token, không đi mạng.

Khoá thật (đã verify 100%, xem `references/cache-key.md`):

```
/artist/v1/panel/get_panel_info_<MD5>__capcutpc_0<suffix>
MD5 = md5_hex_upper(json.dumps(req, separators=(',',':'), sort_keys=True))
```

3 shape + suffix:

| shape | dùng cho | suffix |
|---|---|---|
| A | panel info cơ bản | `` |
| B | full panel (`get_all_resource`) | `_get_all_resource_filter_paid_type_only_commercial0` |
| C | panel dạng danh sách (`get_resource`) | `_get_resource1_get_res_category_count1_resource_count50_filter_paid_type_only_commercial0` |

Bẫy: `pack_optional.image_pack_param.icon_limit` đổi theo panel — hầu hết
`0/0`, riêng **filter** là `89/89`. Sai cặp này là sai MD5.

```powershell
# kiểm tra key app sẽ hỏi, không ghi gì
D:\python\python.exe <skill>\templates\cc_panel_forge.py --list --panel filter --shape C --icon 89
# chèn body (clone từ row có sẵn, hoặc --body file.json) vào cả 5 rp.db
D:\python\python.exe <skill>\templates\cc_panel_forge.py --panel filter --shape C --icon 89 --clone-token <32HEX>
```

Muốn biết JSON thật của build khác: `templates/cc_key_reveal.py --apply`
(patch tạm 5 byte + stub 50 byte để key chứa JSON), mở vài panel, đọc
`http_cache.url LIKE '%{%'`, rồi `--restore`. Script tự backup và từ chối
nếu byte không khớp build.

## 4g. Popup "CapCut Pro — first month" lúc mở app — KHÔNG tắt được

Hiện **thỉnh thoảng**, là `commerce_splash_modal` (lynx template tải từ CDN),
điều khiển bởi `SplashScreenConfig` **lấy từ server mỗi lần start**.

| hướng | kết quả đo |
|---|---|
| sửa `MMKV\settings_json` (`max_popup_times 5→0`, `allow_popup→null`) | app **ghi đè lại từ remote** sau mỗi lần mở |
| patch DLL | gate nằm trong **VMProtect**; string có xref là thunk `strcmp` dùng chung |
| chặn hosts | ăn popup nhưng **mất CDN tải gói effect** |

Throttle của server: `max_popup_times: 5`, `popup_time_interval: 5` → tự im sau
5 lần. Chi tiết + bảng đo đầy đủ: `references/pitfalls.md` #43.
**Đừng thử lại** — đã trả giá 2 tiếng.

## 5. Tự động hoá UI (khi phải tự bấm Export)


CapCut là app Qt nhiều top-level: home ẩn đi khi editor mở, và `PrintWindow`
vẫn render cửa sổ bị che → ảnh chụp "đẹp" không có nghĩa là cửa sổ đang nổi.
Luôn raise + kiểm tra `WindowFromPoint` trước khi bấm.

```powershell
D:\python\python.exe <skill>\templates\cc_ui.py <pid> shot:home.png
D:\python\python.exe <skill>\templates\cc_act.py <hwnd> shot:before.png click:1244,17 sleep:3
```

Toạ độ đã dùng cho frame 1400×830 tại (40,40):

- Export trên title bar: client `(1244, 17)`
- Nút Export trong dialog: client `(923, 719)`
- File dialog native: `#32770` "Select a media resource", edit id `1148`,
  `Open` id `1`; **id `0` là "Import folder"** — chọn theo ID, đừng chọn theo
  text đầu tiên khớp.

Toạ độ phụ thuộc scale/DPI: chụp lại màn hình full-screen rồi đo lại mỗi build,
đừng hardcode vào script dài hạn.

## 6. Rediscover cho build khác

Đường nhanh là **byte signature** (đã validate: mỗi preset chỉ cho đúng 1 hit
trên bản gốc 9.7.1.4203):

```powershell
D:\python\python.exe <skill>\templates\cc_sigscan.py <new dll> --preset addWaterMark
D:\python\python.exe <skill>\templates\cc_sigscan.py <new dll> --preset isVipFeature
```

Preset có sẵn: `addWaterMark`, `addWaterMarkFragment`, `IsVipDraftThunk`,
`isVipFeature`. Không trúng thì mới dùng Qt metaobject / disasm thủ công.
Đầy đủ trong `references/rediscovery.md`. Nguyên tắc: **không dùng RVA cũ cho
build mới**, kể cả bản 9.7.1.4204 — thứ tự hàm đổi là chuyện thường.

Ba gate của paywall export (`0x6cd9f16`, `0x112eaaa`, `0xfc4230`) **không** có
signature preset. Rediscover bằng Frida backtrace: attach, hook các hàm quanh
`VipDraftManager` + export entry, bấm Export, rồi xem hàm nào thật sự trả
list/bool. Chuỗi tên (`join_pro_to_export`, tên mangle) có 0 xref — đừng bám vào.

Đừng xref các chuỗi tên hàm mangle (`?IsVipDraft@VipDraftManager@lvve@@...`):
chúng nằm trong blob metadata đã sort, **0 xref theo thiết kế**, không cho ra
địa chỉ.

## 7. Giới hạn không thể mở client-side

Đừng hứa những thứ này, và đừng patch thêm để "thử":

- Kho effect/filter/sticker/template/nhạc: catalog + file theo tài khoản, tải từ
  CDN. Offline hiện `No internet connection`, không có gì để bật.
- AIGC: AI video/image, xoá nền AI, digital human, TTS, dịch AI, cloud render —
  chạy trên server, trừ credit. Không credit thì không chạy.
- Đồng bộ cloud / cộng tác / share link: cần đăng nhập thật.
- **Một job vừa video vừa phụ đề** (`.mp4` + `.srt` trong cùng lượt Export):
  local export service trả delegate error `1` / `10007` rồi UI báo "Network
  error". Nhánh quyết định nằm trong `VECreator+0x6b63300` (VMProtect) — không
  patch tĩnh, không hook được. Xuất 2 lượt theo mục 4b, đừng "thử thêm patch".

Phần chạy trên máy (dựng, cắt, effect có sẵn trong bộ cài, export sạch
watermark, không chặn VIP draft) là phần đã mở.

## 8. Cây file skill

```
templates/
  cc_patch.py        apply/verify/restore, đọc spec, tự kill app, backup ngoài cây
  spec_all.json      26 patch của 9.7.1.4203 (sửa file này khi patch đổi)
  cc_label.py        đổi nhãn UI qua Resources\po\*.po (verify/restore, backup ngoài cây)
  cc_qtquick_label.py  pill title bar editor: thêm section .nx + stub QQuickText::setText
                       (heap QString qua fromUtf16, --compare-only/--single-only/--verify)
  cc_ui.py           chọn cửa sổ thật, raise, click, wheel, key, screenshot
  cc_act.py          điều khiển 1 HWND cụ thể, raise + verify trước khi bấm
  cc_dlg_fill.py     điền file dialog #32770 bằng control ID + WM_COMMAND IDOK
  cc_disasm.py       disasm quanh RVA, tự lùi về đầu hàm
  cc_xref.py         string/VA → xref RIP-relative → function start
  cc_sigscan.py      tìm hàm ở build khác bằng signature (4 preset đã validate)
  cc_export_check.py ffprobe + frame + tile góc để nghiệm thu export
  cc_panel_audit.py  audit rp.db/http_cache: panel nào có body, 20k effect id, coverage đĩa
  cc_effect_fetch.py tải + cài gói effect từ item_urls (--panel/--limit/--max-mb, IMG= cho entry ảnh)
  cc_effect_backup.py mirror Cache\effect ra ngoài (--backup/--restore/--status) — chống Clear cache
  cc_workspace.py    bảng "cái gì xoá được / tạo lại bằng lệnh nào" cho D:\manixmuse  cc_panel_forge.py  tính key panel-info (shape A/B/C, --icon) + chèn body vào cả 5 rp.db
  cc_key_reveal.py   patch tạm để lộ JSON trong key (--apply/--status/--restore)
  probe_strings.py   chạy app + điều khiển dialog Export + log theo chuỗi (hook logger,
                     đọc return address thật từ [rsp]); env PROBE_*; live patch/force
  two_pass.py        xuất 2 lượt cùng 1 Name: Name.mp4 (video) + Name.srt (captions)
  effect_audit.py    audit/repair/repath cache hiệu ứng + nghiệm thu SATAVG của file xuất
references/
  anchors.md         offset, section, vtable, control ID, toạ độ
  rediscovery.md     quy trình tìm RVA cho build khác
  pitfalls.md        các bẫy đã trả giá (ghi file, focus, Frida, ngữ nghĩa VIP)
  effects.md         effect "lúc có lúc không": path tuyệt đối, _tmp ZIP, số đo 6 lần export
  catalog.md         panel xoay: catalog/thumbnail/gói effect là 3 hệ thống, số đo CDN
  cache-key.md       rp.db http_cache key: JSON thật + MD5 + suffix (verify 38/38)
  workspace.md       D:\manixmuse: cái gì xoá được, tạo lại bằng gì, thứ tự phục hồi
```
