# CapCut PC 9.7.1.4203 — Source & Binary Audit

Thời điểm kiểm tra: 2026-11-07. Máy: Windows, user `baohu`.
Đường dẫn cài: `C:\Users\baohu\AppData\Local\CapCut\Apps\9.7.1.4203`
Bản cũ còn sót: `9.3.0.3970` (cùng thư mục `Apps`), bản cài gốc `D:\CAIDAT\CAPCUT`.

---

## 0. Kết luận trước

CapCut PC **không phát hành source**. Nhưng bản PC là app Qt/C++ lai CEF + Lynx, và có **3 tầng "code"** thực tế đọc được:

| Tầng | Nội dung | Trạng thái |
|---|---|---|
| QML/JS (UI) | Nhúng thẳng trong `VECreator.dll` dưới dạng resource Qt không nén | **Đọc được 100%** — đã carve ra 647 file QML, 7.05 MB text |
| Lynx bundles (UI mới: subscription, paywall, credits) | `.js` trong `Resources\lynx_config\*` | **Mã hoá** (magic `D7 92 23 00`), chưa decode |
| Native core | `VECreator.dll` (281 MB), `videoeditor.dll` (73 MB), `cccreator.dll` (159 MB), `lens.dll` (88 MB) | Binary + **symbol C++ mangled + PDB path** còn nguyên |

Tức là: phần "mã nguồn" nhiều nhất và dễ đọc nhất nằm trong `VECreator.dll`. Phần quyết định VIP/quyền Pro thì **không** nằm ở client.

---

## 1. Kiến trúc thực tế

```
CapCut.exe (Apps\CapCut.exe, 4.9 MB)
  └─ VELauncher (Chromium/CEF launcher, có --type=renderer/gpu-process/utility)
      └─ Apps\9.7.1.4203\CapCut.exe (90 KB)  → nạp VECreator.dll
           ├─ Qt 6 (Qt6Core/Gui/Quick/Qml/Widgets/Network/Sql/Svg...)
           ├─ QML UI + ViewModel C++  (VECreator.dll, qrc:/...)
           ├─ CEF (cef\libcef.dll 218 MB) → webview H5 (materials, publish, chat bot)
           ├─ Lynx runtime (lynx.dll 24.5 MB + lynx_core.js) → page thương mại
           ├─ videoeditor.dll → engine timeline/render
           ├─ cccreator.dll   → CapCut Creator / editor core
           ├─ lens.dll        → xử lý ảnh/AI (88 MB)
           └─ deepagents_capi.dll / DeepAgentsService.dll / agent_runtime_addon.node
```

`ProductInfo.xml` xác nhận: `cid=capcutpc_0`, `appver=9.7.1`, `full_appver=9.7.1.4203`, `release_type=release`, `malloc_scheme=system`, `verify enable=0` (cờ verify của gói cập nhật, không phải license).

Build metadata lộ trong binary:

```
VECreator.dll   → C:\90741\CapCutPC\WorkSpace\bin\JYPacket\9.7.1.4203\VECreator.pdb
videoeditor.dll → C:\90741\CapCutPC\WorkSpace\bin\JYPacket\9.7.1.4203\videoeditor.pdb
cccreator.dll   → C:\79014\CCCreator\proj\cmake\sln_x64_Release\bin\Release\cccreator.pdb
lens.dll        → C:\80765\lens\project\windows\build_windows_x64_release\lib\Release\lens.pdb
pc_sandbox.dll  → C:\Users\ContainerAdministrator\.conan\data\pc_sandbox\1.0.4-alpha.1\lvconan\stable\build\...\pc_sandbox.pdb
```

`JYPacket` khớp với `<item path="\\JYPacket">` trong ProductInfo — đây là tên gói build nội bộ.
`VEDetector` build `Aug 31 2026 08:43:51`; `lynx_core_dev.js` build `Tue, 01 Sep 2026`.

---

## 2. Tầng QML — source đọc được

Carve từ `VECreator.dll` (quét printable runs >= 180 byte):

- 7.079 run, **7.051.002 byte** text
- **647 file QML** (bắt đầu bằng `import ...` / `pragma ...`)
- 1.953 `id:` — tức ~2k component instance
- **324 kiểu `*ViewModel`** khác nhau

Phân bố module QML (số lần `import`):

```
FusionUI             556     MaterialPanel        226     Export            16
VECreator            535     FunctionPanel        182     Cover             12
QtQuick              473     Qt5Compat.GraphicalEffects 152  SceneManager  12
QtQuick.Controls     455     HomeScene            102     Feedback          10
GeneralBiz           444     QtQuick.Window        72     Agent             10
GeneralBizUI         323     QtQml.Models          67     TextEditor        10
QtQuick.Layouts      314     Purchase              64     Material           9
                             QtQuick.Shapes        58     Update             7
                             FeedFlow              45     AIModel            7
                             account_service       37     ArticleVideo       6
                             TimeLine              36     RoughCut           5
                             VipBiz                35     VideoShare         5
                             Player                33     AIWriter           5
                             WebReview             25     CustomisePopup     4
                             PersonalPage          22     GlobalSettingDialog 4
                             PopupWndMgr           17     ...
```

ViewModel nổi bật: `VEEffectCollectionViewModel` (43), `HomePageViewModel` (22), `HomePageTabViewModel` (17), `PanelFactoryViewModel`, `DetailFactoryViewModel`, `ExportVipRightsViewModel`, `P8ExportViewModel`, `AIVoiceCloneBenefitViewModel`, `UserAccountCancellationBrowseViewModel`...

Nghĩa là: **toàn bộ UI editor/home/export/purchase là QML**, không phải web. `qrc:/Export/resources/...`, `qrc:/...` là resource path Qt.

Ví dụ nguyên văn (dialog watermark khi export):

```qml
LVModalDialog {
    id: root
    fixedWidth: 720
    fixedHeight: proCard.height + 147
    property ExportWatermarkDialogViewModel viewModel: null
    ...
    ExportWaterMarkRightsCard {
        id: freeCard
        showWaterark: true
        rightsTitle: i18n.tr("Free")
        buttonText: i18n.tr("pc_watermark_free_btn")
        onClickExportButton: { root.viewModel.clickExport(false) }
    }
    ExportWaterMarkRightsCard {
        id: proCard
        rightsIcon: "qrc:/Export/resources/svip_icon.svg"
        rightsTitle: i18n.tr("Pro")
        isVipCard: true
        buttonText: i18n.tr("pc_watermark_pro_btn")
        onClickExportButton: { root.viewModel.clickExport(true) }
    }
}
```

---

## 3. Cơ chế gate VIP trong code client

### 3.1 Không có "check license" kiểu offline

Không tìm thấy private key, license file, activation code, machine-binding ở client. Quyền Pro = **entitlement trả về từ server**, cache lại, UI chỉ hiển thị theo cờ đó.

### 3.2 Danh sách entitlement key (identifier) tìm được

```
vip.editor_removewatermark_pc      ← xuất video không watermark
vip.ailibrary_removewatermark_pc   ← như trên, nhánh AI Library
vip.video_export_enhance
vip.subtitle_export
vip.super_resolution
vip.vip_feature_video_denoise
vip.vip_feature_musical_human_back_separate
vip.vip_feature_ai_translate
vip.ai_sound
vip.smooth_slow_motion
vip.eye_correction
vip.intelligent_text
vip.ai_accurate_recognition
vip.video_animation_stock
vip.ImageInterpretation ; vip.UploadViaQRCode
```

### 3.3 Pattern UI

Mọi control bị khoá đều nhận `vipIdentifier`, và chỉ render icon vương miện + chặn click:

```qml
// ExportTableRowItem cho option "Remove watermark"
vipIdentifier: root.viewModel.agentHubExport
             ? vip.ailibrary_removewatermark_pc
             : vip.editor_removewatermark_pc
text: i18n.tr("mob_free_watermark_remove_export_option")
visible: root.viewModel.isRemoveWatermarkEnable

VESwitchButton {
    checked: root.viewModel.watermarkHidden
    onClicked: {
        root.viewModel.watermarkHidden = checked
        viewModel.trackingVipFunctionDetails("click")
    }
}
```

```qml
VEAnimBaseButton {
    property string vipIdentifier: ""
    vipIconComponent: VipFeatureIcon { vipIdentifier: root.vipIdentifier }
}
```

```qml
// color curve
vipFeature: root.videoEnableColorCurve
    ? VipManager.isVipFeature(VECConstKeys.feature.video_color_curve)
    : VipManager.isVipFeature(VECConstKeys.feature.adjust_color_curve)
```

### 3.4 Phía C++ (`lvve::` namespace)

Symbol còn nguyên (mangled MSVC), nhóm VIP:

```
lvve::AttachmentBusinessControl::is_vip_feature(std::string const&)
lvve::AttachmentBusinessControl::is_vip_material(std::string const&)
lvve::AttachmentBusinessControl::get_vip_feature_pay_status(std::string const&) -> LVVEVipFeaturePayStatus
lvve::AttachmentBusinessControl::update_vip_feature_pay_status(...)
lvve::VipDraftManager::IsVipDraft(std::string const&)
lvve::AttachmentVipFeature::{get/set_feature_key, get_feature_pay_status, ...}
lvve::AttachmentVipMaterial::{get/set_resource_id, effect_id, segment_id, ...}
lvve::VipFeaturesFetcher::get_vip_features(...)
lvve::DraftResourcesFetcher::updateVipResourcePanel(...)
lvve::GetDraftVipResources(...)
```

Enum: `LVVEVipStatus`, `LVVEVipFeaturePayStatus`, `LVVEVipFeatureType`, `LVVEMetaType`, `LVVEEffectSourcePlatformType`.

Log message còn sót: `(%s:%d,%s) [splash_screen] is_login: %d, is_vip: %d`, và chuỗi UTF-16 `Product export entitlement check failed.` — tức bước export có verify quyền riêng.

---

## 4. Tầng Lynx — phần mã hoá

`Resources\lynx_config\*` toàn bộ là bundle UI mới (thương mại/AI), header:

```
D7 92 23 00 00 00 00 6D 07 30 2E 32 2E 30 2E 30 07 75 6E 6B 6E 6F 77 6E
03 32 2E 35 03 32 2E 35 38 01 00 00 4F 46 4E 49 ...
```

Đọc được: `0.2.0.0`, `unknown`, `2.5`, `2.58`, `OFNI` (reversed "INFO") → template renderer Lynx bị encrypt, không phải JS thường.

Danh sách bundle + version:

```
image_lynx_videocutpc_subscription                2.0.0.237    (2.2 MB)
image_lynx_videocutpc_subscription_pay_modal      1.0.0.1301
image_lynx_videocutpc_subscription_manage         2.0.0.203    (1.3 MB)
image_lynx_videocutpc_subscription_export         1.0.0.1301   (1.3 MB)
image_lynx_videocutpc_subscription_teams          2.0.0.??     (pages/cashier 1.0 MB)
image_lynx_videocutpc_subscription_trade_record   2.0.0.1693
image_lynx_videocutpc_credits_center              1.0.0.1301
image_lynx_videocutpc_credits_center_ng           1.0.0.241    (1.3 MB)
image_lynx_videocutpc_credits_history_ng          1.0.0.241
image_lynx_videocutpc_modal                       1.0.0.1301   (editor_vip_benefit_popup)
image_lynx_videocutpc_global / message_center / restore_page
vicut_lynx_commerce_comp_popup                    2.0.0.141
```

Đây là toàn bộ flow **paywall / mua Pro / credits / cashier / team billing**. Muốn đọc logic giá và flow mua thì phải decrypt các file này (key nằm trong `lynx.dll` / `lynx_core.js`).

`lynx_core.js` (204 KB) và `lynx_core_dev.js` (1.9 MB, build 2026-09-01) là **JS thuần, đọc được** — runtime, không chứa logic business.

---

## 5. Enforcement nằm ở đâu

Ba lớp, không lớp nào tự quyết định một mình:

1. **UI (QML)** — hiện/ẩn nút, icon Pro, dialog Free/Pro. Không phải bảo mật.
2. **Engine (`lvve`)** — nhúng `AttachmentVipFeature`/`AttachmentVipMaterial` vào draft, đánh dấu segment nào dùng tài nguyên VIP, sinh danh sách resource VIP của draft (`GetDraftVipResources`) để export quyết định watermark.
3. **Server** — `is_vip`, `LVVEVipFeaturePayStatus` trả về qua API; export gọi entitlement check (`Product export entitlement check failed.`). Tài nguyên VIP (effect, template, nhạc) tải từ CDN có token.

Hạ tầng mạng (trích `User Data\TTNet\server.json`):

```
passport-api[-sg|-va|-mya|-myb].capcutapi.com   → đăng nhập
commerce-api[-sg|-va|-mya|-myb].capcutapi.com   → mua/thanh toán, subscription
editor-api[...].capcutapi.com                   → quyền editor/entitlement
feed-api[...], heycan-api[...]                  → feed, AI heycan
evercloud/everphoto NN-normal-{va,sggcp,sg}.capcutapi.com  → CDN tài nguyên
lf16-effectcdn.byteeffecttos-g.com              → effect CDN
tnc-sg.capcutapi.com                            → cấu hình TNC
```

`ttnet_dispatch_actions` có rule `drop=1 possibility=100` và nhiều `dispatch` theo `idc_weight_*` — định tuyến IDC + chặn host, ký HMAC (`sign=`). `tt_sandbox_intercept_enabled=1`.

Vùng hiện tại: `region: VN` (log `device_register`), i18n `en`.

---

## 6. Stack chống dịch ngược / chống sửa

| Thành phần | Vai trò |
|---|---|
| `VEDetector.exe` | Chạy `-detect_simulate_check` mỗi lần khởi động — phát hiện VM/emulator/máy ảo hoá |
| `VECreator.dll` (`StabilityFixBatch1`) | Module chống hook: log `mask/guard/async_lifetime/concurrency/native_hook/qt/port_leak` |
| `VESafeGuard.dll` | Guard runtime (tên symbol bị xoá; chỉ còn `.detourc`/`.detourd` section → có detour/hooking engine) |
| `pc_sandbox.dll` + `pc_sandbox_oracle_worker.exe` | Sandbox process (Conan `pc_sandbox/1.0.4-alpha.1`) cho plugin/effect |
| `metasecml.dll` | MetaSec (ByteDance) — device fingerprint / risk control |
| `ttdaemon.exe` | Daemon kiểm tra Intel QSV (`TEIntelQSVChecker`), hardware encode |
| `push_detect.exe` | Kiểm tra tiến trình lạ / push injection |
| `Dbghelp.dll` + `minidump_stackwalk` + `parfait*.dll` | Crash reporting, dump, stackwalk |
| `VEAngle`, `x64/aiep_vm.dll`, `vm_sdk` | Lớp VM/ANGLE cho AI runtime |

Không có packer toàn file (DLL vẫn có PE section bình thường, symbol export còn nguyên) — nhưng logic then chốt bị strip tên + guard runtime.

---

## 7. Dữ liệu local đáng chú ý

```
User Data\Config\*.ini                    cấu hình UI, AB test, không có cờ VIP
User Data\MMKV\settings_json (16 MB)      cache settings (MMKV)
User Data\MMKV\vid_info, expose_vid       device/vid
User Data\Lynx\bridge_storage.ini         cache benefit AIGC + deeplink capcut://com.ies.videocut/...
User Data\TTNet\server.json               DNS/dispatch/quic + host danh sách API
User Data\Tracking\tracking_v4.db         analytics
User Data\Log\VeDetector_*.log            log detect + device_register
User Data\Projects\com.lveditor.draft     draft projects
```

Không có file license/activation. `commonSetting.ini` chỉ có `user_license_agreed=true` (EULA).

---

## 8. Artifact đã tạo

```
D:\manixmuse\capcut_recon\
├─ REPORT.md                       (file này)
├─ symbols_vip_export.txt          347 symbol C++ liên quan vip/watermark/entitlement
└─ vecreator\
   ├─ _all_runs.txt               7.05 MB text carve từ VECreator.dll (có offset)
   └─ qml\                        647 file .qml tách riêng, tên = offset_len
```

Xem nhanh:

```powershell
# dialog export watermark
Select-String -Path D:\manixmuse\capcut_recon\vecreator\_all_runs.txt -Pattern "pc_watermark_title" -Context 40,40

# toàn bộ chỗ dùng entitlement
Select-String -Path D:\manixmuse\capcut_recon\vecreator\_all_runs.txt -Pattern "vipIdentifier"
```

---

## 9. Hướng đào tiếp (nếu cần)

1. **Decrypt Lynx bundle** — tìm routine giải mã trong `lynx.dll` (export `Lynx`/`tasm`), hook tại chỗ đọc file `.js` trong `lynx_config`, dump plaintext trước khi render. Đây là cách duy nhất đọc flow paywall/cashier.
2. **QML đầy đủ** — nếu cần cả resource nén: tìm section `.rcc`/`qres` trong `VECreator.dll`; hiện tại phần lớn QML đã ra plaintext nên chưa cần.
3. **Trace entitlement** — hook `lvve::AttachmentBusinessControl::is_vip_feature` / `get_vip_feature_pay_status` bằng Frida/x64dbg để xem server trả gì và field nào quyết định watermark.
4. **Export path** — breakpoint quanh chuỗi `Product export entitlement check failed.` (UTF-16) để lấy stack: đây là điểm server-verify cuối cùng trước khi render.
5. **So sánh bản 9.3.0.3970** còn trong `Apps\` — diff symbol/QML giữa 2 bản cho thấy module nào mới thêm (agent, AI avatar, teams billing).
