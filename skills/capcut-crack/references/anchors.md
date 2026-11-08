# Anchors — CapCut PC 9.7.1.4203

Toàn bộ số dưới đây đo trên build `9.7.1.4203` (bản cài mặc định, không obfuscate
thêm). RVA tính từ `ImageBase`; patch theo RVA nên không cần relocate.

## File

| File | Size | Ghi chú |
|---|---|---|
| `Apps\9.7.1.4203\videoeditor.dll` | 72,971,688 | engine `lvve::` — watermark + VIP draft |
| `Apps\9.7.1.4203\VECreator.dll` | 281,056,680 | UI/creator, có `.qtmetad` + VMProtect `.vmp*` |
| `Apps\9.7.1.4203\CapCut.exe` | — | app thật (được `start_capcut.bat` gọi) |
| `Apps\CapCut.exe` | — | launcher/updater — không dùng |

## Patch table

| File | RVA | Byte gốc (đầu) | Byte mới | Hàm |
|---|---|---|---|---|
| `videoeditor.dll` | `0x163cda0` | `48…` | `C3` | `lvve::NewVEWrapper::addWaterMark` |
| `videoeditor.dll` | `0x163d280` | `40…` | `C3` | `addWaterMarkFragment` |
| `videoeditor.dll` | `0xfb1620` | `48 83 EC …` | `32 C0 C3` | `VipDraftManager::IsVipDraft` |
| `videoeditor.dll` | `0xfb1640` | `48 89 5C …` | `32 C0 C3` | `IsVipDraft` impl |
| `videoeditor.dll` | `0xfa47b0` | `48 89 5C …` | `32 C0 C3` | `AttachmentBusinessControl::is_vip_feature` |
| `videoeditor.dll` | `0xfa47c0` | `48 89 5C …` | `32 C0 C3` | `AttachmentBusinessControl::is_vip_material` |
| `videoeditor.dll` | `0xfa00a0` | `40…` | `31 C0 C3` | `AttachmentBusinessControl::get_vip_feature_pay_status` |
| `videoeditor.dll` | `0x112ece0` | `40…` | `31 C0 C3` | `verify::DraftResourcesFetcher::get_draft_vip_feature_list` |
| `videoeditor.dll` | `0x1145ea0` | `40…` | `31 C0 C3` | `verify::DraftResourcesFetcher::get_vip_resources` |
| `videoeditor.dll` | `0x112eaaa` | `8B CB E8 AF A5 FD FE 48` | `48 89 F0 E9 8A 51 00 00` | `GetDraftVipResources` (giữa hàm) |
| `videoeditor.dll` | `0xfc4230` | `40` | `31 C0 C3` | `VipFeaturesFetcher::get_vip_features` (không dùng `C3` trần — EAX rác → home trắng) |
| `VECreator.dll` | `0x4f86880` | `48 89 5C …` | `32 C0 C3` | `VipManager::isVipFeature` |
| `VECreator.dll` | `0x4a2b4f0` | `48 83 EC …` | `31 C0 C3` | WebReview `isVipBlock` |
| `VECreator.dll` | `0x31f44d0` | `0F B6 81 …` | `31 C0 C3` | `ExportVipRightsViewModel::vipBlock` |
| `VECreator.dll` | `0x370d33a` | `01` | `00` | lưu `vipBlock` |
| `VECreator.dll` | `0x48cd80c` | `75` | `EB` | nhánh precheck export |
| `VECreator.dll` | `0x1235560` | `48 83 EC …` | `B0 01 C3` | `AccountQmlContext::isLogin` |
| `VECreator.dll` | `0x43ce31b` | `48 8B 41 48 …` | `31 C0 88 03 48 83 C4 20 5B C3` | `ExportWatermarkOptionsViewModel::ReadProperty` case1 `isRemoveWatermarkEnable` |
| `VECreator.dll` | `0x65f7de0` | `40 53 …` | `31 C0 C3` | config getter `watermark_hidden` |
| `VECreator.dll` | `0x65f7ea0` | `40 53 …` | `31 C0 C3` | config getter `watermark_hidden_from_export` |
| `VECreator.dll` | `0x1348840` | `48 89 54 24 10 55 53 56 57 41 56 41 57 48 8D 6C` | `48 C7 02 00 00 00 00 48 C7 42 08 00 00 00 00 C3` | entry `CCAccountLoginDialog` → stub 16 byte (zero functor + `ret`); file offset `0x1347E40` |
| `VECreator.dll` | `0x13a9faa` | `E8 41 3A 01 00` | `31 C0 90 90 90` | `ShouldNotifyUpdate` gate (update popup) |
| `VECreator.dll` | `0x74660c3` | `44 0F B6 3A` | `41 B7 01 90` | `checkExportBenefit` lambda — ép `r15b`(can_use)=1 |
| `VECreator.dll` | `0x6cf1288` | `0F 84 8C 00 00 00` | `90 90 90 90 90 90` | `checkExportBenefit` — bỏ nhánh trial/paywall |
| `VECreator.dll` | `0x44bee77` | `41 0F B6 16` | `B2 01 90 90` | `ExportHomeBottomModel::checkWithHoldingThenStart` — ép cờ holding=1 (bắt buộc cho export .srt) |
| `VECreator.dll` | `0x1f71d40` | `E8 FB DC 85 FF` | `31 C0 90 90 90` | setter `0x1f71c10` (QML property `0x1d3ca37`): bỏ `call 0x1817cfa40` → `al=0` → `je 0x1f7207f` luôn nhảy, popup Join Pro của "Identify filler words" không hiện. Getter có 121 caller → chỉ patch call site |

`VECreator.dll!0x6cd9f16` (`41 0F B6 C4` → `31 C0 90 90`, export entry
`0x6cd9ac0`) là patch tuỳ chọn, **không** nằm trong spec hiện tại: `0x48cd80c`
(`75`→`EB`) chặn paywall sớm hơn và đã verify end-to-end.

`0xfb1620` và `0xfb1640` là hai entry của cùng logic (wrapper + impl); patch cả
hai vì đường gọi nào cũng phải trả `false`.

## Chuỗi paywall export (thứ tự thật, đã trace bằng Frida)

```
bấm Export
  → VECreator!0x6cd9ac0                 (entry, bool "draft có VIP resource")
      → VECreator!0x6e13740             collector #1  (build list resource)
      → VECreator!0x6e13ba0             collector #2
      → VECreator!0x6cd9b21/0x6cd9b57   gọi 2 collector ở trên
      → quét list: [rbx+0x69] && [rbx+0x90] → r12b = 1 (có VIP)
      → 0x6cd9f16: movzx eax, r12b      (điểm patch)
  → nếu true: mở paywall / đổi nút thành "Join Pro to export"
```

Nguồn dữ liệu của list đó:

| Hàm | RVA | Vai trò |
|---|---|---|
| `lvve::GetDraftVipResources` | `videoeditor 0x1115e60` | trả `std::list` qua **sret ở `rcx`** (head @ +0, size @ +8) |
| `lvve::verify::DraftResourcesFetcher::get_draft_vip_feature_list` | `videoeditor 0x112ece0` | list feature |
| `lvve::verify::DraftResourcesFetcher::get_vip_resources` | `videoeditor 0x1145ea0` | list material |
| `lvve::VipFeaturesFetcher::get_vip_features` | `videoeditor 0xfc4230` | list feature **của dialog export** → nguồn nút "Join Pro to export" |

Stub `GetDraftVipResources` ở `0x112eaaa`:

```
0x112eaaa: mov rax, rsi          ; rax = con trỏ list rỗng đã dựng sẵn
0x112eaad: jmp 0x1133c3c         ; nhảy tới epilogue (bỏ toàn bộ phần fill list)
```

Epilogue `0x1133c3c` bắt đầu bằng `mov rcx,[rbp+0xd58] ; xor rcx,rsp ; call
__security_check_cookie` — stack vẫn nguyên vì hàm chưa `add rsp` trước đó.

Chuỗi (không dùng để xref được, chỉ để nhận diện):

| Chuỗi | VA |
|---|---|
| `join_pro_to_export` | `0x18a24cf18` (file offset `0xa24b918`) — **0 xref**, chỉ là resource id |
| `ExportVipRightsViewModel::exportBtnClicked` | `0x18db69ab8` |
| `...\Commerce\VipBiz\export\export_vip_rights_viewmodel.cpp` | `0x18db68d20` |

## Chuỗi export phụ đề (`Captions` → `.srt`)

```
bấm Export
  → ExportHomeBottomModel::compileClick                 (export_home_bottom_model.cpp:0x59)
      [ExportNew] tryExport result: %d, dialog_id: %d
  → ExportHomeBottomModel::checkWithHoldingThenStart    (0x44bee77, log line 0x22f)
      [ExportNew] checkWithHolding result: %d
      -> trả 0 khi captions bật và thiếu patch 25     => "Network error"
  → StageCompile::probeCreateGenerateVideoTask
      [EXPORT-JOB] Generate video required / task created
  → StageCompile::probeCreateGenerateSubtitleTask
      [EXPORT-JOB] Generate subtitle required / task created
  → export_ns::TaskGenerateAvCommon<TaskGenerateVideoImpl>::exportStart   (0x463af70)
      [EXPORT-TASK][GenerateAvCommon] Export start triggered
      Delegate takeover ... (0x463b1cf)
      call r11  ->  VECreator+0x6b63300      (local export service, VMProtect)
  → internalResult (0x4636500) đọc [rcx+0x30] = delegate error
```

`VECreator+0x6b63300` là service thật nhưng disasm ra rác (VMProtect). Job có cả
video lẫn subtitle bị chính nó từ chối → xem `pitfalls.md` mục 29.

Logger: `VECreator!0x7ec4e28` chứa con trỏ tới hàm log; return address thật đọc
bằng `rsp.readPointer()`; tham số `r9`, `[rsp+0x28]`, `[rsp+0x30]`, ...

## Dialog Export — toạ độ (720×663, gốc trên-trái dialog)

| Control | Toạ độ | Ghi chú |
|---|---|---|
| checkbox Video | `(367,194)` | chỉ đúng khi cuộn **lên hết**; bật = teal trong `x 357..377, y 185..205` |
| checkbox Audio | `(367,261)` | |
| checkbox Export GIF | `(361,355)` | |
| checkbox Captions | `(361,446)` | phải cuộn xuống; bật = teal trong `x 352..372, y 435..458` |
| nút Export | `(598,635)` | disable im lặng nếu không còn output nào |
| Name (đặt tên file) | `(≈580,101)` | 2 lượt phải gõ **cùng một** tên |

Dialog co từ 720×663 xuống 720×443 khi export chạy; vẫn 663 sau khi bấm = job
không start (thường do checkbox sai trạng thái).

## `VECreator.dll` — section map

```
ImageBase  0x180000000
.text      RVA 0x1000        vsize 0x7eb629e
.rdata     RVA 0x7eb8000
.data      RVA 0xeded000
.qtmetad   RVA 0xfa21000
.vmp0      RVA 0xfa26000
.vmp1      RVA 0x1019f000
.vmp2      RVA 0x101b8000
```

`isVipFeature` nằm trong `.text` — **không** bị VMProtect virtualize. Không patch
vào `.vmp*`; code ở đó là bytecode của VM, sửa là chết app.

## `VipManager` (VECreator)

| Mục | Giá trị |
|---|---|
| RTTI type descriptor | `.?AVVipManager@@` |
| vtable | `0xd14f870` |
| metaobject string block | RVA `0xd1407f8` |
| số meta-method | 2 |
| `isVipFeature` | index **1** |
| Qt metacall thunk | `0x4ea5100` → nhảy tới `0x4f86880` |

QML string table (bản carve từ `vecreator`): file offset `0xc6abbf4` — chứa
`isVipFeature`, `featureId`. Đây là chỗ bắt đầu khi build mới đổi RVA.

Chuỗi `isVipFeature` xuất hiện ở file offset:
`0x8e2c634`, `0x8e2c6a6`, `0x8e2c6e8`, `0xc6abbf4`, `0xd10ee00`.

## `videoeditor.dll` — string anchors

| Chuỗi | File offset |
|---|---|
| `VipDraftManager` | `0x32207c3`, `0x3220977`, `0x3222011`, `0x3c694f0`, `0x3c6955a` |
| `IsVipDraft` | `0x32207d4`, `0x3220988`, `0x3222022`, `0x3c694e5`, `0x3c6954f` |
| `addWaterMark` | `0x3ca1c06`, `0x3ca1c99` |

Symbol C++ còn nguyên dạng chuỗi (không có COFF symbol table, không export):
`lvve::AttachmentBusinessControl::is_vip_feature`,
`get_vip_feature_pay_status`, `VipFeaturesFetcher::get_vip_features`,
`GetDraftVipResources`, `VipDraftManager::IsVipDraft`.

Log/asset đáng nhớ:
`Product export entitlement check failed.` (UTF-16),
`(%s:%d,%s) [splash_screen] is_login: %d, is_vip: %d`.

## Nhãn UI (i18n) — `.po`, không phải DLL

| Mục | Giá trị |
|---|---|
| File | `Apps\9.7.1.4203\Resources\po\<lang>.po` (25 file, UTF-8) |
| Entry pill Premium | `msgid "join_pro"` → `msgstr "Join Pro"` |
| Script | `templates\cc_label.py` (`--dry/--apply/--verify/--restore`, `--text`, `--only`) |
| Backup | `..\capcut_backup\po\<version>\<lang>.po` (ngoài cây ship) |

Đường đi: QML `text: viewModel.unLoginBtnText` → `HomeUserInfoViewModel` →
`i18n.tr("join_pro")` → catalog `.po`. App đọc lúc khởi động; sửa xong chỉ cần
restart, không rebuild.

## `res_pool.dll` — panel HTTP cache (9.7.1.4203)

File `Apps\9.7.1.4203\res_pool.dll`, 8.849.832 B, md5 `84598e21e2a523ad31239c0c93d57483`,
image base `0x180000000`, `.text` VA `0x180001000` / raw `0x400`, 13.530 function
(Ghidra đếm 16.018 sau auto-analysis).

| RVA | Vai trò |
|---|---|
| `0x1802752c0` | build cache key: `path` + `_` + `H` + `_` + biz + `_` + platform; append `_<name><value>` |
| `0x180276ff0` | build param map (`nlohmann::json`), merge `strategy_extra` nếu cờ `+0x330` bật |
| `0x180261610` | merge object `+0x310` thành `"strategy_extra"` (feature flag, không dùng cho panel-info) |
| `0x180047070` | `json::dump` compact (`indent<0`) |
| `0x180446470` | `strlen(json)` → hash |
| `0x1804464b0` | **CryptoPP::Weak1::MD5** → hex IN HOA |
| `0x180070730` | `QueryHttpCache(key, ttl)` — `SELECT response_body ... WHERE url = ?1` |
| `0x180070520` | `InsertHttpCache(key, body, version)` |
| `0x1800715b0` | DAO `loki_arithmetic_model` — **không phải** http_cache |

Call site hash trong key builder: `0x1802753ff` (`call 0x180446470`), reg:
`RDX` = json `std::string*`, `RCX` = out string.
Code cave 57 byte zero: `0x18060a5c7` (cuối `.text`, runtime `PAGE_EXECUTE_READ`).

Chi tiết công thức + verify: `references/cache-key.md`.
Script: `templates/cc_key_reveal.py` (patch tạm), `templates/cc_panel_forge.py` (forge).

Bẫy đã trả giá (đừng lặp lại): nhãn **không** nằm ở 49 chuỗi ASCII `Join Pro`
trong `VECreator.dll`, **không** ở pool i18n file offset `0xa1d2258`, **không** ở
blob QML nén `b_0949f290.qml` (`vipInfoArea` + `background_pro_152X22` — đó là card
profile). Byte-verify đúng hết mà UI vẫn `Join Pro`. Hook `QQuickText::setText`
thấy chuỗi nhưng backtrace chỉ có frame `Qt6Qml.dll` (binding evaluator).

## UI automation

Frame chuẩn dùng trong test: `1400×830` tại screen `(40,40)`.

| Việc | Toạ độ client |
|---|---|
| Nút Export trên title bar | `(1244, 17)` |
| Nút Export trong dialog export | `(923, 719)` |
| Vùng an toàn để click/raise | `(60, 60)` — dùng cho `WindowFromPoint` |

Native file dialog:

| Control | Giá trị |
|---|---|
| class / title | `#32770` / `Select a media resource` |
| filename edit | id `1148` (fallback `1152`, `1088`) |
| `Open` | id `1`, text `&Open` |
| `Import folder` | id `0` — **đừng** chọn theo text |

`PrintWindow` size để phân biệt cửa sổ thật: UI thật ~780–860 KB; decoy/helper
4–12 KB. Home và editor là hai top-level riêng; home ẩn khi editor mở.

## Kích thước hàm (`.pdata`) — dùng khi sigscan ra nhiều hit

| Hàm | RVA | size |
|---|---|---|
| `addWaterMark` | `0x163cda0` | `0x4da` |
| `addWaterMarkFragment` | `0x163d280` | `0x741` |
| `IsVipDraft` thunk | `0xfb1620` | `0x13` |
| `isVipFeature` | `0x4f86880` | không có entry riêng |

## Blob tên symbol (metadata, không phải code ref)

`videoeditor.dll` chứa ~29.584 tên MSVC mangle, sort tăng dần, bắt đầu ở file
offset `0x3bd7cec` (9.7.1.4203), kết thúc quanh `0x3bf4b28`. Ví dụ:

```
?IsVipDraft@VipDraftManager@lvve@@SA_NAEBV?$basic_string@DU?$char_traits@D@std@@...
?addWaterMark@NewVEWrapper@lvve@@SAXV?$shared_ptr@VIVESequence@vesdk@@@std@@...
```

Chuỗi nằm trong `.rdata`, **không được code tham chiếu** → `cc_xref.py` trả
0 hit là đúng. Dùng blob này chỉ để biết tên tồn tại; địa chỉ phải lấy bằng
`cc_sigscan.py` hoặc Qt metaobject.

