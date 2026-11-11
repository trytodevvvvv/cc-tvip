# http_cache key — chuỗi hàm thật trong res_pool.dll

Mục tiêu: giải mã khoá `<path>_<32HEX>_<panel>_capcutpc_0[_<params>]` trong
`rp.db` → `http_cache.url`, để có thể tự chèn row cho panel mà server trả
`ret 2009/2010`.

Binary đo trên: `Apps/9.7.1.4203/res_pool.dll`, md5 `84598e21e2a523ad31239c0c93d57483`,
image base `0x180000000`, `.text` VA `0x180001000` / raw `0x400`.

## 1. Chuỗi gọi (đã decompile, không đoán)

| RVA | Vai trò |
|---|---|
| `0x1802752c0` | **Build key**. Ghép `path` + `"_"` + `H` + `"_"` + `<member +0x378>` + `"_"` + `<channel obj +0x40>`, rồi append suffix `_<name><value>` cho từng cờ bật |
| `0x180276ff0` | **Build param map** dưới dạng `nlohmann::json` (không phải query string) |
| `0x180047070` | `json::dump` (nhánh `indent<0` → compact, không space) |
| `0x180446470` | `strlen(json)` rồi gọi hàm băm |
| `0x1804464b0` | **CryptoPP::Weak1::MD5** → hex **IN HOA**, 32 ký tự |
| `0x180070730` | `QueryHttpCache(key, ttl)` — `SELECT response_body FROM http_cache WHERE url = ?1 AND age < ?2` |
| `0x180070520` | `InsertHttpCache(key, body, version)` — `INSERT OR REPLACE INTO http_cache` |
| `0x1800715b0` | **Không phải** http_cache — đây là DAO `loki_arithmetic_model` (dễ nhầm vì string pool nằm sát nhau) |

Điểm nối xác nhận bằng disassembly:

```
1802753f5  MOV RDX,RAX            ; RDX = json (std::string* do 180276ff0 trả về)
1802753f8  LEA RCX,[RBP+0x98]     ; RCX = out string
1802753ff  CALL 180446470         ; -> hex md5
180275404  MOV RSI,RAX
```

## 2. Hình dạng khoá

```
<path>_<MD5(JSON)>_<biz>_capcutpc_0[_<name><value>...]
```

- `<biz>` = member `+0x378` của request object. Panel-info truyền rỗng nên thấy
  `..._<H>__capcutpc_0` (hai gạch dưới liền nhau).
- Effect list truyền tên panel → `..._<H>_video_capcutpc_0`.
- Suffix do chính `0x1802752c0` append: `_get_resource1`, `_get_res_category_count1`,
  `_resource_count50`, `_filter_paid_type`, `_only_commercial0`… tức
  `"_" + tên + giá trị`, không có dấu `=`.

Đo trên 5 `rp.db` (1.780 row): 91 token, 5 kiểu suffix. Cùng một suffix có
nhiều token (14 token cho `get_resource1_get_res_category_count1_resource_count50`)
→ **tên panel nằm trong MD5**, không nằm trong suffix.

## 3. JSON đầu vào gồm những gì

`0x180276ff0` chèn các key sau (mỗi key có cờ bật riêng ở offset tương ứng
trong request object):

`panel`, `full_count`, `category_status`, `only_commercial`, `enter_from`,
`panel_source`, `get_all_resource`, `get_resource`, `resource_count`,
`get_res_category_count`, `pack_optional`, `statistics_optional`, `filter_optional`.

Cuối hàm còn một nhánh merge:

```c
if (*(char *)(param_1 + 0x330) != 0 && *(longlong *)(param_1 + 800) != 0)
    FUN_180261610(local_58, param_1 + 0x310);   // merge thêm một object khác
```

Đây nhiều khả năng là chỗ nhét common params (access_key / device_id / channel…),
nên JSON băm **không** chỉ có 4 field như suffix gợi ý.

## 4. Những gì đã loại trừ

- `md5(response_body)` = 0 hit / 1.780 row. `md5(stored_url)` = 0 hit.
- Brute force `{"panel":"X"}` (và vài biến thể `full_count`/`category_status`)
  trên **1.218.370** chuỗi ASCII lấy từ mọi binary/QML/JSON trong app: 0 hit.
- Thêm **190.228** chuỗi CJK (tên panel tiếng Trung) với JSON 4 key
  `{"get_res_category_count":"1","get_resource":"1","panel":X,"resource_count":"50"}`:
  0 hit.
- Đảo thứ tự key (ordered_json) và value dạng số: 0 hit.

Kết luận: hoặc JSON có thêm field (nhánh merge `+0x310`), hoặc tên panel không
nằm trong corpus đã quét.

## 5. Thử nghiệm instrumentation (đã revert, đừng lặp lại)

Ý tưởng: thay `CALL 0x180446470` bằng stub copy JSON vào key để app tự ghi
JSON vào `http_cache.url`, đọc ra là biết format thật.

Đã thử 3 biến thể, **đều làm app không khởi động được**:

1. Patch thẳng `CALL 0x1804464b0` (bên trong `0x180446470`) → `std::string::assign`
   (`0x18000e150`): app chết, WER ghi `0xc0000409` trong `tt_c2pa_sdk.dll`
   → hàm băm này dùng chung cho cả đường C2PA, không được đụng.
2. Stub 22 byte tại `0x18060a5c7` (vùng zero duy nhất trong `.text`, nằm **ngoài
   VirtualSize**): app tắt, không có event log → vùng đuôi section không dùng
   làm code cave được.
3. Stub 45–53 byte cùng chỗ, có khởi tạo std::string + `sub rsp,0x28` căn stack:
   vẫn tắt.

Đối chứng: đổi 1 byte `0x90` → `0x66` tại `0x1802753f4` (NOP thành prefix vô hại)
thì app chạy bình thường, 8 process, cửa sổ lên.
→ **Không có kiểm tra toàn vẹn `.text`**; lỗi nằm ở stub/đích nhảy, không phải
anti-tamper.

Muốn lấy JSON thật thì đi đường khác: debugger thật (x64dbg) đặt breakpoint
`res_pool+0x180446470`, đọc `RDX` (std::string: `[rdx]` = data, `[+0x10]` = size),
hoặc patch một *log call* đã có sẵn thay vì chèn code mới.

## 6. Hệ quả cho việc forge

- Row lỗi **không bao giờ** được cache: 1.780/1.780 row đều `ret == "0"`.
  Panel fail 2009/2010 không có row nào → không thể "sửa body", phải **tạo row mới
  đúng key**.
- Key phụ thuộc JSON (gồm cả field merge) ⇒ muốn forge phải tái tạo được JSON
  hoặc patch bỏ phần băm.
- Patch bỏ băm (hằng số) là hướng gọn nhất, nhưng phải làm bằng stub chạy được;
  mọi stub đặt ngoài `.text`/trong padding đều đã fail.

## 7. VECreator.dll — đã kiểm tra, không dùng được cho key

`md5 27679acf38ecdcb4e9c578c2d2b10e27`, 366.518 function, có `.vmp0/.vmp1/.vmp2/.detourc`
→ **VMProtect**.

- Bảng export thật: 1.808 tên, nhưng chỉ là ctor/dtor/assign của
  `davinci::effectplatform::{heycan,loki}::*Model` + `*ResourceFetchCallback`.
  Không có `fetchPanelInfo`, `uniformFetch`, `CacheKey`, `Md5`.
- `get_xrefs_to` trả **rỗng** cho `/artist/v1/panel/get_panel_info`,
  `effect_sdk_version`, `category_status`, `get_all_resource`
  → đường dựng request panel đã bị virtualize, không có `lea` tĩnh để bám.
- `?ACCESS_KEY@effectPlatfrom@VEConfig@@3QEBDEB` và `?SP_ACCESS_KEY@…@ 3QEBDEB`
  chỉ tồn tại dưới dạng chuỗi ký hiệu nằm trong blob `.vmp0`, không có trong
  export directory thật → không đọc được giá trị.

Kết luận: VECreator chỉ dùng để lấy **danh sách tên panel**, không lấy được key.

## 8. Bảng tên panel (VECreator .rdata)

Vùng `0x187faa3xx–0x187faa6xx` là registry panel/anchor, chuỗi 16-byte căn lề:

```
effects2      transitions   graffiti      videomask     curvespeed
text-template face-prop     manual-figure voice-change  makeup
matting_stroke text_glow    adjust_collection            curve-hsl
cc4b_gs_edit  gameplay      aigc          video         tone
filter        mix
```

Kèm các anchor point (`AIInPaintingAnchorPoint`, `TextToSpeechAnchorPoint`,
`AutoLyricsAnchorPoint`, `VideoFigureFaceAnchorPoint`…).
Tên panel thật khác khá nhiều so với đoán ban đầu (`videomask` không phải
`complex_video_mask`, `curvespeed` không phải `velocity`, …).

## 9. Đã loại trừ thêm: hash không phải body JSON

Thử `md5` của JSON 3 key với mọi tổ hợp kiểu giá trị
(`true/1/"1"` cho 2 cờ, `50/"50"` cho count) trên 630 tên panel: 11.340 tổ hợp,
**0 hit**. Nên H không phải body `{panel, effect_sdk_version, category_status}`.

## 10. ĐÃ GIẢI — JSON thật và suffix thật (verify 38/38)

Cách lấy: patch tạm 1 call site để key chứa JSON thay vì MD5, cho app tự ghi
JSON vào `http_cache.url`, đọc ra.

Patch (5 byte + stub 50 byte, chỉ portable build, luôn backup trước):

```
VA 0x1802753ff  E8 6C 10 1D 00  ->  E8 <rel tới stub>
stub tại 0x18060a5c7 (vùng zero 57 byte cuối .text, PAGE_EXECUTE_READ):
    mov qword [rcx],0
    mov qword [rcx+0x10],0
    mov qword [rcx+0x18],0xf
    sub rsp,0x28
    mov rax,[rdx+0x10]      ; size
    mov r8,rax
    mov rax,[rdx]           ; data (json)
    mov rdx,rax
    call 0x18000e150        ; std::string::assign
    add rsp,0x28
    ret                     ; KHÔNG mov rax,rcx — assign clobber RCX -> crash
```

Bẫy đã trả giá: thêm `mov rax,rcx` sau call làm RAX rác, caller dùng RSI rác →
`0xc0000005` tại địa chỉ lạ, "faulting module unknown".

### JSON thật

Shape A — panel info cơ bản, suffix rỗng:

```json
{"category_status":1,"full_count":false,"only_commercial":false,"panel":"face_shape"}
```

Biến thể: thêm `"panel_source":"heycan"` / `"loki"`, hoặc
`"enter_from":"digital_human"` (panel digital_human / shuziren2408).

Shape B — full panel (`get_all_resource`), suffix cố định:

```json
{"category_status":1,
 "filter_optional":{"filter_paid_type":[],"filter_uncommercial":false,
   "no_copyrighted":false,"no_tuchong_order":false,"only_enterprise_commercial":false},
 "full_count":false,"get_all_resource":true,"only_commercial":false,
 "pack_optional":{"fav_scene":null,
   "image_pack_param":{"icon_limit":{"dynamic_format":"awebp","height":0,
     "static_format":"webp","width":0},"large_limit":null,"large_limits":null,
     "tab_icon_limit":null},
   "large_image_formats":[],"need_collection_id":false,"need_contract":false,
   "need_favorite_info":true,"need_operation_tag":false,"need_parent_tag":false,
   "need_tag":false,"need_thumb":false,"only_commercial":false,"tag_one_level":null},
 "panel":"video",
 "statistics_optional":{"need_add_count":false,"need_favorite_count":false,
   "need_usage_count":false}}
```

Suffix map:

| shape | suffix |
|---|---|
| A | `` (rỗng) |
| B | `_get_all_resource_filter_paid_type_only_commercial0` |

Khoá cuối:

```
/artist/v1/panel/get_panel_info_<MD5>__capcutpc_0<suffix>
```

MD5 = `hashlib.md5(json.dumps(req, separators=(',',':'), sort_keys=True)).hexdigest().upper()`.
`json.dumps` của Python khớp byte-for-byte với `nlohmann::json::dump()` compact.

### Kết quả verify

- 24/24 row shape B: key tính lại trùng đúng URL cũ trong `http_cache`
- 14/14 row shape A: trùng đúng
- 38/38 tổng

Tool: `templates/cc_panel_forge.py` (`--list`, `--panel`, `--shape A|B|C`,
`--clone-token`, `--body`, `--dry-run`).

## 11. Shape C — đã reveal và verify 3/3

Mở panel Effects / Transitions / Filters trong build patch → app ghi 3 row mới.

JSON (giống shape B nhưng thay `get_all_resource` bằng 2 field số):

```json
{"category_status":1,"filter_optional":{...},"full_count":false,
 "get_res_category_count":1,"get_resource":true,"only_commercial":false,
 "pack_optional":{...},"panel":"effects2","resource_count":50,
 "statistics_optional":{...}}
```

Suffix:

```
_get_resource1_get_res_category_count1_resource_count50_filter_paid_type_only_commercial0
```

Verify: effects2 / transitions / filter → **3/3 trùng đúng URL cũ**.

### Bẫy: `icon_limit` phụ thuộc panel

`pack_optional.image_pack_param.icon_limit` không phải luôn `0/0`:

- hầu hết panel: `{"width":0,"height":0}`
- riêng **filter**: `{"width":89,"height":89,"static_format":"webp","dynamic_format":"awebp"}`

Sai cặp w/h là sai MD5 → sai key. Khi forge phải thử cả `0/0` và `89/89`
(hoặc đọc đúng giá trị UI đang xin). Biến thể `need_operation_tag`/`need_tag`
cũng đổi theo panel (tone bật cả hai).

### Trạng thái coverage (sau khi revert patch)

Các panel có cache: video, effects2, transitions, filter, tone, sticker, text,
fonts, makeup, matting, matting_stroke, videomask, curvespeed, bubble, bubble2,
canvas, mix, smart-relight, keyframe-graph, manual-figure, flower2, voice-change,
face_shape, facial_features, skin_management, velocity, gameplay, Auto_hair,
ai_painting, ai_character_background, aiavatarmask, complex_video_mask,
auto-beauty2/3, adjust_collection, subtitle-templates, digital_human,
shuziren2408, ai_clip_shorts, camera-movement, camera_tracking.

Không có cache (ứng viên của ret 2009/2010): `adjust`, `aigc`, `cc4b_gs_edit`,
`curve-hsl`, `effects`, `graffiti`, `text-template`.

### 12b. Popup "CapCut Pro" lúc mở app — đã điều tra, không tắt được

Thuộc `commerce_splash_modal` (lynx template tải từ CDN), điều khiển bởi
`SplashScreenConfig` **lấy từ server** mỗi lần start. Sửa `MMKV\settings_json`
bị app ghi đè; gate DLL nằm trong VMProtect. Chi tiết đầy đủ + bảng đo:
`references/pitfalls.md` #43.

Throttle của server: `max_popup_times: 5`, `popup_time_interval: 5` → tự im sau
5 lần. Đó là cách duy nhất.

## 12. Nghiệm thu cuối (2026-11-08)

### Forge round-trip — không chỉ so key, mà ghi thật

Lấy row `video` shape B từ `rp.db`, **xoá**, tính lại key, ghi lại qua
`cc_panel_forge.insert_all`, rồi đọc 5/5 db:

```
key  /artist/v1/panel/get_panel_info_6C2EF74E5BAF87013986DC2C5DA02A24__capcutpc_0_get_all_resource_filter_paid_type_only_commercial0
body 1.673.444 B  ->  có ở cả 5 rp.db, đúng key, đúng body
```

Key tính ra trùng **byte-for-byte** với key app dùng → forge an toàn.
`insert_all` ghi `version` gốc khi clone (không hard-code `'1'`).

### `cc_key_reveal.py` — test apply/restore trên bản copy

```
--status  -> clean (md5 84598e21...)
--apply   -> md5 8cad3ae4c466a4a6f2d9ebd99e877475, state reveal
--restore -> md5 84598e21... (khôi phục đúng, xoá backup)
```

Chỉ chạy trên bản copy để test; build thật giữ nguyên.

### Export E2E (sau toàn bộ thay đổi)

File `1107 (2)(14).mp4`, project có filter + text + sticker + transition:

| mục | kết quả |
|---|---|
| container | mp4 |
| video | hevc 1920×1080, yuv420p, bt709, 30 fps, 7,17 Mbps |
| audio | aac 44,1 kHz stereo, 172 kbps |
| duration | 24,752 s / 22,72 MB |
| tile 4 góc @3s và @12s | **không watermark**, không logo |
| patch set | 26/26 `ALL OK` trên cả 2 cây |

### Số liệu cache

- `rp.db`: 5 file, **1.784 row** `http_cache`, tất cả `ret == "0"`.
- Effect: đỉnh **1.591 gói render được** (batch 600 MB + 2.000 MB, ~4.754 gói
  OK/batch 2). Sau đó cache bị app dọn (xem `pitfalls.md` #41) → phải tải lại
  và **mirror bằng `cc_effect_backup.py`**.

### Bẫy vận hành

- `cc_effect_fetch` phải chạy khi app **đang mở hay tắt đều được**, nhưng nếu
  app đang mở và người dùng bấm Clear cache thì mất sạch — backup trước.
- 28 id `7340086*` trả JPEG preview, không phải ZIP → `IMG`, không phải lỗi.
