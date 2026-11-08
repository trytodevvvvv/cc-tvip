# Panel hiệu ứng "xoay vòng vòng" — catalog, thumbnail và gói effect là 3 hệ thống khác nhau

Ghi lại từ điều tra thật trên build **9.7.1.4203**, máy `baohu`, 2026-11-08.
Câu hỏi khởi nguồn: *"đã tải hết hiệu ứng về máy rồi mà sao icon trong panel vẫn
xoay lâu?"* Không suy đoán — mọi số dưới đây đo trực tiếp từ file trên đĩa và từ
HTTP request thật tới CDN.

## 1. Ba thứ tách biệt, đừng lẫn

| Thành phần | Nằm ở đâu | Dùng để | Tải khi nào |
|---|---|---|---|
| **Gói effect** (shader/Lua/scene) | `Cache\effect\<effect_id>\<md5>\` | render effect lên timeline + export | khi **bấm** vào card |
| **Ảnh bìa card** (thumbnail, thường là webp động) | `Cache\image\` (1.042 file) | vẽ lưới panel | khi **cuộn** tới card |
| **Catalog** (danh sách category + card + URL cover) | `Cache\ressdk_db\<hash>\rp.db` (5 DB, ~911 MB) | biết có card nào, URL nào | khi **mở** panel / phân trang |

Hệ quả trực tiếp: **gói effect tải xong không làm card hiện ảnh**, vì ảnh bìa
không nằm trong gói.

## 2. Gói effect không chứa một file ảnh nào

Gói `BW Array` (`7676479694740458768`) sau khi giải nén: 48 file,
2.787.861 B. Quét `*.png|jpg|jpeg|webp|gif|bmp` trong đó → **0 kết quả**.
Nội dung chỉ có:

```
config.json      ← {"ae_tool":"AEExporter:1.5.2","effect":{"Link":[...]},"version":"14.8.0"}
extra.json       ← effect_adjust_params (speed)
sticker.info     ← nhị phân
AmazingFeature\  ← content.json, main.scene, graph.dat, rt\*.rt, lua\, xshader\
```

`config.json` **không** có trường cover/thumb/icon. Vậy ảnh card đến từ đâu = từ
catalog (mục 3).

## 3. Catalog: `ressdk_db`, 46 bảng, chỉ `http_cache` có dữ liệu

```
Cache\ressdk_db\
├─ rp_master.db                       12 KB   (bảng ressdk_db_info)
├─ 2026791319586562467\rp.db    120 MB  http_cache=304
├─ 7072663665678296240\rp.db    245 MB  http_cache=615   ← transitions/effects
├─ 7216236821532426744\rp.db     68 MB  http_cache=163
├─ 7515843545638493604\rp.db    215 MB  http_cache=445
└─ 8706356551536006863\rp.db     75 MB  http_cache=238
```

Mỗi DB có `-wal` (tới 48 MB) và `-shm` → đang dùng WAL, đọc read-only
(`?mode=ro`) vẫn thấy dữ liệu đã commit; đừng `VACUUM`/xoá `-wal`.

46 bảng: `panel_info`, `panel_category`, `category_data`, `category_status`,
`category_effect`, `effect`, `effect_origin_video`, `http_cache`… **tất cả 0 row
trừ `http_cache`**. Nghĩa là CapCut không normalize response vào bảng nghiệp vụ;
nó lưu nguyên HTTP body và parse lại mỗi lần.

URL trong `http_cache` (host bị strip, chỉ còn path):

```
/artist/v1/panel/get_panel_info_89D7F993220AFAC479E19EB130B05C10__capcutpc_0
/artist/v1/effect/get_resources_by_category_id_<MD5>_transitions_capcutpc_0
/artist/v1/effect/get_resources_by_category_id_<MD5>_effect_capcutpc_0
/artist/v1/effect/get_resources_by_category_id_<MD5>_filter_capcutpc_0
/artist/v1/effect/get_resources_by_category_id_<MD5>_one_click_beauty_capcutpc_0
/lv/v1/get_collections_<MD5>   /lv/v1/get_collection_songs_<MD5>
```

Trên máy này: **527 trang category** đã cache (× 50 card = 26.350 card),
**7.003 effect unique**. Mỗi trang là 1 body JSON 80–260 KB.

### Cấu trúc 1 item (đây là chỗ chứa URL ảnh)

```json
{"common_attr": {
   "id":"7678263333686005013","effect_id":"7678263333686005013",
   "title":"Fast Food Rush","effect_type":19,"source":1,
   "cover_url":{
      "small":      "…~tplv-…-resize:0:0.awebp?x-expires=1822229030&x-signature=…",
      "static_img": "…~tplv-…-resize:0:0.webp?x-expires=1822229030&x-signature=…"},
   "item_urls":["https://p16-heycan-file-sign-sg…?lk3s=43402efa&x-expires=…"],
   "md5":"18e5ecf854b4ec90884d88a60fa4eccf",
   "business_info":{"json_str":"{\"is_vip\":true,…}","sign":"…"},
   "extra":"{\"effect_duration\":2000,\"is_vip\":true}"},
 "author":{"name":"…","avatar_url":"…"},"template":null}
```

Chốt: **`cover_url.small` là ảnh động (webp có chunk `ANIM`/`ANMF`),
`cover_url.static_img` là poster tĩnh cùng khung**. `md5` ở đây là md5 **gói
tải về** (trùng tên thư mục `<md5>` trong `Cache\effect\`), **không** phải tên
file ảnh.

## 4. Ảnh bìa: không có cache key đoán được

Đo trên toàn bộ 7.003 effect:

```
cover filename == md5 field        : 0
cover filename == effect_id        : 0
md5 field tồn tại trong Cache\image: 0 / 7003
effect_id tồn tại trong Cache\image: 0 / 7003
```

Tên file trong `Cache\image` là hash khác (MD5 của URL/binary, không phải của
`common_attr`). Nên **không thể** "đặt trước" ảnh bìa bằng cách đặt theo
`effect_id`/`md5` — và cũng không có API nội bộ nào để nạp tay.

`Cache\image` thực tế (1.042 file): `webp` 416, `png` 301, `webp-anim` 199,
`gif` 101, `svg` 20, `jpeg` 3, 2 file rác 32 B.
Phân bố kích thước: 488 file < 10 KB, 210 file 10–100 KB, **323 file 100 KB–1 MB**,
21 file 1–10 MB. Tức phần lớn ảnh bìa là **ảnh động nặng**.

## 5. Vì sao xoay lâu — số đo CDN

Lấy 120 card mẫu từ `http_cache`, HEAD cả `small` và `static_img`:

| loại | n | median | mean | payload median | payload max |
|---|---|---|---|---|---|
| animated (`small`, >100 KB) | 68 | 184 ms | 251 ms | **361 KB** | **2.448 KB** |
| poster (`static_img`) | 68 | 82 ms | 227 ms | **7 KB** | 306 KB |
| animated (`small`, <100 KB) | 52 | 89 ms | 160 ms | 27 KB | 90 KB |
| poster (`static_img`) | 52 | 88 ms | 97 ms | 14 KB | 90 KB |

Một trang 50 card: **animated ≈ 18,5 MB**, poster ≈ 0,38 MB (cho nhóm nặng).
Đo tuần tự thật (một kết nối, 20 card lạnh):

```
40 card, gọi tuần tự:
  static_img : ~7,4 s / 20 card   → ~18 s cho 1 trang 50 card
  small      : ~33,6 s / 20 card  → ~84 s cho 1 trang 50 card
Cùng 24 card, 24 thread song song: 373 ms wall   (max 1 request 371 ms)
```

Ba kết luận đo được:

1. **Trần là số request × kích thước, không phải CPU hay ổ đĩa.** Ảnh bìa động
   nặng gấp ~50× poster. Một card 2,4 MB (ví dụ *Text Popup*) trên mạng 30 Mbps
   đã mất > 0,5 s riêng nó.
2. **CapCut chỉ tải ảnh khi card vào viewport**, và mỗi lần đổi category/phân
   trang là một loạt request mới. Card càng nhiều ảnh động → xoay càng lâu.
3. **Request song song thì nhanh** (24 thread: 373 ms). Chỗ chậm là hàng đợi
   tuần tự + retry, không phải băng thông. Gặp mạng VN → CDN Singapore packet
   loss là thấy rõ: cùng một URL đo được 138 ms có lần, **21.900 ms** lần khác.

Bằng chứng "xoay không phải do thiếu gói" (đo cùng lúc):

```
Cache\effect\  : 542.319.904 B, 15.226 file
  extracted 282   ← dùng được ngay
  tmp_only    4   (chỉ có _tmp, chưa giải nén)
  empty       3   (thư mục rỗng hoàn toàn)
```

3 thư mục rỗng có mtime **10:49:29 / 10:50:15 / 10:50:32** — tức 1–2 phút **sau**
ảnh chụp màn hình lúc 10:48. Panel đang tự tải trong lúc cuộn: mỗi card lướt qua
là một `effect_id` mới được tạo thư mục rồi bắt đầu kéo gói (0,5–5 MB).

## 6. Những gì KHÔNG phải nguyên nhân (đã loại trừ)

- **Không phải patch của mình.** 26 patch không đụng gì tới `ressdk_db`,
  `Cache\image`, hay HTTP client. Effect đã có trong 282 gói thì bấm là render
  ngay (xem ảnh: `BW Array` đang chạy đúng trên player).
- **Không phải catalog hết hạn.** `x-expires` trong `cover_url` là
  **1822229030 = 2027-09-29**, tức còn ~325 ngày. Không có chuyện URL chết rồi
  retry. (`systime` cũ nhất trong cache là 2026-08-31, mới nhất 2026-11-08.)
- **Không phải body bị nén/parse lại.** `data:image` inline trong `http_cache`
  = 0/615 — ảnh không nhúng trong JSON, không thể hiện sẵn.
- **Không phải do `_tmp`/giải nén.** Card xoay không liên quan `_tmp`; `_tmp`
  chỉ ảnh hưởng lúc bấm effect (xem `effects.md`).

## 7. Có giảm được không — trung thực

| cách | được gì | mất gì |
|---|---|---|
| Chờ + cuộn chậm một lần cho cache | card đã xem thì lần sau hiện ngay | lần đầu vẫn phải chờ |
| Xoá `Cache\ressdk_db\*` cho nhẹ | gần như không | **mất catalog** → lần sau tải lại 527 trang |
| Xoá `Cache\image` | gần như không | mất toàn bộ ảnh bìa đã có, xoay lại từ đầu |
| Chặn host `*.ibyteimg.com` | không còn ảnh bìa để tải | panel trắng/không ảnh, tệ hơn |
| Thêm host vào hosts → CDN khác | có thể nhanh hơn nếu CDN hiện tại xấu | không có mirror hợp lệ |

Không có cờ config nào của app để "dùng poster tĩnh thay ảnh động" — đã có
`static_img` trong JSON nhưng client chọn `small` cho card. Không patch được
client-side mà không hook Qt image loader (ngoài phạm vi static patch của skill).

**Kết luận đưa cho user**: panel xoay là chuyện mạng + kiến trúc CDN, không phải
lỗi bản crack, không ảnh hưởng clip trên timeline. Effect nào đã có trong
`Cache\effect` thì bấm là ăn ngay, kể cả khi card bên cạnh vẫn xoay.

## 7b. Đường "đổi URL sang poster tĩnh" — ĐÃ THỬ, KHÔNG KHẢ THI

Giả thuyết ban đầu rất hấp dẫn: `small` và `static_img` chia sẻ cùng object key,
chỉ khác `.awebp`/`.webp` + tham số, nên chỉ cần một stub nhỏ hook
`QQuickPixmap::load` để sửa chuỗi URL. Đã đo và **bị chặn bởi chữ ký CDN**.

Cặp thật (effect *Burned Portal*):

```
key    : .../tos-alisg-i-fhsjxsyzit-sg/3bf2b157c4f24877bf3650fe389ee173
small  : <key>~tplv-fhsjxsyzit-resize:0:0.awebp?x-expires=1820852186&x-signature=PDXMJ6lZ...
static : <key>~tplv-fhsjxsyzit-resize:0:0.webp ?x-expires=1820852186&x-signature=pC7qvyfL...
```

Bốn phép thử, tất cả đều thật:

| URL gửi đi | kết quả |
|---|---|
| `static_img` nguyên bản | **200**, 27.924 B |
| `small` nguyên bản | **200**, 914.382 B |
| `small` bỏ `&x-signature=...` | **403** Forbidden |
| `small` đổi `.awebp`→`.webp`, **giữ chữ ký của `small`** | **403**, 0/40 mẫu |
| `static` bỏ chữ ký | **403** |
| template của `small` **+ chữ ký của `static`** | **200**, 27.924 B |
| key trần (bỏ `~tplv-...`) + chữ ký | **403** |

Đọc ra được:

1. **Không được bỏ chữ ký.** CDN (Volcengine TOS) từ chối đọc unsigned.
2. **Chữ ký ký trên URL đầy đủ**, không phải trên key. Sửa một ký tự → 403.
   Đây là dòng đóng hồ sơ: rewrite mù là **không thể**.
3. Chữ ký hợp lệ **chỉ khi đi kèm đúng template đã ký**. Nên muốn có poster thì
   phải biết cặp `small → static_img` — tức phải **tra catalog**.

Vì sao không làm tiếp dù biết đường: stub muốn biết cặp URL phải đọc
`ressdk_db\*\rp.db` (SQLite, 5 file, ~911 MB, **đang mở WAL + có writer**). Trong
process CapCut thì phải mở read-only, chịu lock contention, mang theo engine
SQLite vào section mới — đó là **subsystem có state**, không phải patch tĩnh, và
crash trong image loader là treo cả app. Tỉ lệ lợi/rủi ro không đáng.

Ghi lại để lần sau **không ai mò lại**: mọi hướng "sửa URL ảnh bìa tại chỗ" đều
chết ở bước chữ ký. Đừng thử lại.

Lưu ý phụ khi đo: HEAD bị một số node CDN trả **405 Method Not Allowed** dù GET
vẫn 200. Khi đo kích thước ảnh bìa, dùng GET (hoặc HEAD rồi fallback GET), đừng
kết luận "ảnh không tồn tại" từ 405.

## 8. Lệnh kiểm tra nhanh

Đọc catalog trực tiếp (không cần mở app):

```python
import sqlite3, json, glob, os
ROOT = os.path.expandvars(r'%LOCALAPPDATA%\CapCut\User Data\Cache\ressdk_db')
for p in glob.glob(os.path.join(ROOT, '*', 'rp.db')):
    con = sqlite3.connect('file:%s?mode=ro' % p.replace(' ', '%20').replace('\\', '/'), uri=True)
    n = con.execute('select count(*) from http_cache').fetchone()[0]
    print(os.path.basename(os.path.dirname(p)), os.path.getsize(p), n)
    for url, body in con.execute(
            "select url, response_body from http_cache "
            "where url like '%transitions%' limit 1"):
        j = json.loads(body)
        print(j['data']['effect_item_list'][0]['common_attr']['cover_url'])
```

Đếm trạng thái cache gói (dùng `templates/effect_audit.py` hoặc):

```powershell
$c = "$env:LOCALAPPDATA\CapCut\User Data\Cache\effect"
$ok=0;$t=0;$e=0
foreach ($d in Get-ChildItem $c -Directory) {
  if ((Get-ChildItem $d.FullName -Directory).Count -gt 0) { $ok++ }
  elseif ((Get-ChildItem $d.FullName -File).Count -gt 0) { $t++ } else { $e++ }
}
"extracted=$ok tmp_only=$t empty=$e"
```

Phân loại ảnh bìa trong `Cache\image` (magic bytes, không tin đuôi file):

```powershell
D:\python\python.exe - <<'PY'
import os
IMG = os.path.expandvars(r'%LOCALAPPDATA%\CapCut\User Data\Cache\image')
for f in os.listdir(IMG)[:20]:
    with open(os.path.join(IMG, f), 'rb') as fh: h = fh.read(40)
    kind = 'webp-anim' if (h[:4]==b'RIFF' and (b'ANIM' in h or b'ANMF' in h)) else \
           'webp' if h[:4]==b'RIFF' else 'png' if h[:4]==b'\x89PNG' else 'other'
    print(kind, f)
PY
```

## 8b. `Network error` trong panel — ret 2009/2010, và giới hạn token

Triệu chứng: panel Effects hiện **"Network error. Try again later."**, timeline kẹt
`Downloading effect...`. Người dùng thường kết luận "bản crack hỏng". **Không phải.**

### Đo thật — server trả lời, nó từ chối *nội dung*

```
POST https://api-heycan-pc-sg.capcut.com/artist/v1/panel/get_panel_info
     body {"panel":"effects"}
  -> HTTP 200 trong 329 ms
  -> {"ret":"2009","errmsg":"get categories error"}

POST https://api-heycan-pc-sg.capcut.com/artist/v1/effect/get_resources_by_category_id
  -> HTTP 200 trong 271 ms
  -> {"ret":"2010","errmsg":"get resources by category id error"}
```

TLS tới host: `TLSv1.3`, DNS 57–260 ms, handshake 108–227 ms. **Mạng hoàn toàn tốt.**
200 trong 329 ms không phải timeout. Server nhận request rồi **từ chối ở tầng
nghiệp vụ** vì request thiếu danh tính.

Điểm vào bắt buộc là **POST + JSON body**: GET cùng path trả `404 page not found`
hoặc trang `TLB`. Host phục vụ `/artist/v1/*` chỉ có `api-heycan-pc-sg.capcut.com`
và `edit-api-sg.capcut.com`; `feed-api-sg.capcut.com` 404 toàn bộ tiền tố này.

### Vì sao có login thì nhanh — bằng chứng trong cache

`http_cache` chứa **hai biến thể** query của cùng endpoint:

```
..._get_all_resource                    ← bản khách, 48,0 MB, ghi 2026-11-07 03:09
..._get_all_resource_filter_paid_type   ← bản tài khoản có hạng, 47,2 MB, ghi 2026-11-08 04:28
```

`filter_paid_type` là bản **lọc theo quyền của tài khoản** — server trả một cục đã
lọc sẵn đúng những gì tài khoản được dùng. Bản khách không lọc và **không được cấp**
khi không có token.

Lần cuối app ghi được bản `filter_paid_type`: **04:28**. Bảng `http_cache` đứng im
ở **04:34**; người dùng gặp lỗi lúc **11:30**. Tức hơn 6 giờ app không lấy được gì
mới, chạy bằng catalog cũ và liên tục retry thất bại → panel hiện "Network error".

### Vì sao KHÔNG sửa được bằng static patch

`is_vip` của patch set chỉ là `AccountQmlContext::isLogin -> true` (`0x1235560`).
Nó làm QML **vẽ** giao diện như đã đăng nhập. Nó **không tạo token**: không
`user_id`, không `session_id`, không `device_token` trong thân request. Server đọc
thân request, không đọc biến QML.

Thứ thiếu là **dữ liệu (token)**, không phải **logic**. Không byte nào trong
`VECreator.dll` sinh ra được token hợp lệ. Đây là giới hạn cấu trúc, không phải bug.

Thêm nữa: hàm dựng request `panel_info` nằm trong `.vmp2` (VMProtect, 11 MB) và
**không có `RUNTIME_FUNCTION` trong `.pdata`** — không có unwind info, patch vào là
crash không debug được. Ba xref tới chuỗi endpoint ở RVA `0xcbedc7`, `0xcbff17`,
`0x10e7e6b` đều thuộc vùng này. **Đừng thử.**

### Nhưng effect vẫn dùng được — đây mới là điều cần biết

Đo trên máy đang chạy bản crack:

```
338 thư mục effect trong Cache\effect
289 đã giải nén có nội dung
281 có config.json + effect.Link hợp lệ   ← render được
   trong đó 121 gói là VIP thật (business_info.is_vip = true)
            113 gói miễn phí
```

**121 gói VIP đã tải và giải nén thành công bằng bản crack.** Nếu patch hỏng, con số
đó phải là 0.

Catalog trong `http_cache`: **96.235 effect**, tất cả `ret: "0"`, `status: 102`.
Dữ liệu đầy đủ, không thiếu. Vấn đề không phải quyền.

Phân bố `Link.type` trong 281 gói render được: `AmazingFeature` 257,
`InfoSticker` 22, `TouchGes` 4, `AmazingFilter` 3, `matting` 1, `TextStyle` 1.

### Cái gây kẹt `Downloading effect...` thật sự

File tải dở, không phải gói hỏng:

```
Cache\effect\<id>\<md5>_tmp_dtm.<số>
```

Đo được 2 cái: `7571426366906813749` (0,05 MB, 19:45) và `7667911177824931090`
(3,53 MB, 11:36). Cả hai chỉ có file dở, không có bản giải nén. Bấm vào là app cố
tải lại và kẹt. **Xoá cả thư mục** là hết; lần sau bấm lại sẽ tải mới từ đầu.

### `download_info.url` KHÔNG phải đường tải gói

Trong 96.235 effect, chỉ **562** có `download_info.url`, và tất cả đều
`effect_type: 5` = **material video TikTok** (`v16m-default.tiktokcdn.com`), không
phải effect. 95.673 effect còn lại có `download_info: {"url":"","format":""}` —
kể cả gói miễn phí. Đừng đi tìm link trong field này.

Đường tải thật đi qua **Ressdk** = `ever_cloud_sdk.dll` (Rust, không có host string
nhúng — host inject từ ngoài) với các entry `packages_get_by_keys`,
`entry_get_download_info`, `entry_package_copy`. Hợp tác với
`TTPGeckoCppSDK.dll` (Gecko, CDN SDK ByteDance, DNS riêng).

### `business_info` là chữ ký số — không giả được

```json
"business_info": {
  "json_str": "{\"is_vip\":true,\"is_expired\":false}",
  "sign": "FtCG/UnXYTbodZQs6Iq7w7PYMCifJqiEdNmaP8VMLiBDw6+D03we8maXu/..."
}
```

`sign` là chữ ký server trên `json_str`. Sửa `is_vip` trong `json_str` mà không có
`sign` mới → không dùng được. Cùng họ với bức tường chữ ký CDN ở mục 7b.

### Kết luận cho người dùng

- **Effect trên đĩa = dùng được.** Bấm là render, không phụ thuộc panel.
- **Panel xoay / "Network error" = tải ảnh bìa + gọi API không có token.** Không
  chặn effect, không ảnh hưởng clip trên timeline, không ảnh hưởng file xuất.
- **Muốn panel nhanh đúng như có Pro thì phải có token thật.** Hai yêu cầu
  "không cần đăng nhập" và "panel nhanh như Pro" loại trừ nhau ở tầng server CapCut.

## 8c. Tải thẳng gói từ CDN — khắc phục hoàn toàn "Couldn't download effect"

Phát hiện quan trọng: **server KHÔNG chặn tải gói.** Đo thật hai gói đang fail trên
máy (một `paid_type: "free"`, một VIP):

```
item_urls[0] = https://p16-heycan-file-sign-sg.ibyteimg.com/tos-alisg-i-7k2arxhkn8-sg/<key>
               ?lk3s=43402efa&x-expires=1825649741&x-signature=...

Techno Meltdown (free)  -> HTTP 200, 214 ms, 5.703 KB, head 504b0304 (ZIP)
Wave of Love (VIP)      -> HTTP 200,  80 ms,   973 KB, head 504b0304 (ZIP)

md5(tai ve) == md5(catalog)   KHỚP 100% cho cả hai
```

ZIP hợp lệ 126–127 entry, có `config.json` gốc với
`effect.Link[0] = {"type":"AmazingFeature","path":"AmazingFeature/"}`, kèm
`extra.json` và `sticker.info`. **Gói hoàn toàn tốt.** App không dùng đúng link —
đó là lỗi của app, không phải của server hay patch.

### Trường chứa link tải

`common_attr.item_urls[0]` — **không phải** `download_info.url`. Kiểm lại lần nữa
trên 20.344 effect trong catalog: **18.525 effect có `item_urls` không rỗng**.
`download_info.url` chỉ có 562 và đều là material video TikTok.

### Cấu trúc sau khi cài (khớp cái app tự làm)

```
Cache\effect\<effect_id>\
    <md5>\
        config.json          <- lay tu ZIP
        extra.json
        sticker.info
        AmazingFeature\      <- path trong config.json
            content.json
            main.scene
            graph.dat
            effects\ lua\ resource\ rt\
    <md5>_tmp                <- (app de lai; tool xoa)
```

Giải nén **nguyên ZIP** vào `<md5>\` là đủ. Không cần sinh lại `config.json` —
ZIP đã có sẵn. Windows không phân biệt `AmazingFeature/` và `amazingfeature/`
nên case của root folder không thành vấn đề.

### Tool: `templates/cc_effect_fetch.py`

```powershell
# xem con thieu gi
D:\python\python.exe <skill>\templates\cc_effect_fetch.py --list

# tai mot goi cu the
D:\python\python.exe <skill>\templates\cc_effect_fetch.py --id 7667916541094120712

# tai het goi dang thieu (18.525 goi, uoc ~1-2 GB)
D:\python\python.exe <skill>\templates\cc_effect_fetch.py --all --jobs 8

# chi xem, khong tai
D:\python\python.exe <skill>\templates\cc_effect_fetch.py --all --dry-run

# chi mot panel (token lay tu cc_panel_audit.py), gioi han so goi
D:\python\python.exe <skill>\templates\cc_effect_fetch.py --panel 3DCBCC709250E5786F04C5D5D7959650 --limit 50

# tai theo lo, dung khi da du MB (budget tinh tren byte da tai, khong phai dung luong dia)
D:\python\python.exe <skill>\templates\cc_effect_fetch.py --all --max-mb 3000 --jobs 8
```

Bộ lọc: `--panel <TOKEN>` khớp **đầu chuỗi** token (không phân biệt hoa thường),
`--limit N` cắt sau khi lọc, `--max-mb` dừng giữa chừng: future đang chờ bị
`cancel()`, future đang chạy được để chạy xong, summary in thêm `SKIP=` và
dòng "dung vi vuot budget". `--list` in thêm cột `panel` để biết gói thuộc
panel nào trước khi tải.

Tool tự: đọc catalog từ mọi `rp.db`, kiểm `config.json` để biết gói đã có chưa,
tải qua `item_urls[0]`, **verify md5 khớp catalog** trước khi giải nén, rồi xoá
`_tmp`/`_tmp_dtm` rác do app để lại. Chạy song song (`--jobs`), retry 2 lần.

**Entry ảnh, không phải gói:** một số `effect_id` (`7340086*`…) có
`item_urls[0]` trỏ thẳng vào **JPEG/PNG/WEBP preview**, không phải ZIP. Tool
nhận diện magic và in `IMG  <id>  image_skip(jpeg)` — **không phải lỗi**, không
tạo thư mục rác. Magic lạ khác → `not_zip(magic ...)`.

Đo trên máy build (2026-11-08): batch 1 `--max-mb 600` → **1.313 OK / 28 IMG /
1 FAIL(404)**, 631,5 MB trong 231 s; tổng gói render được 152 → **1.591**.
28 IMG đều là jpeg 1920×1920.

**Vì sao không dùng tool này thay cho app:** app vẫn cần `ressdk_db` để biết hiển
thị card nào, và vẫn tự tải được khi đường mạng tốt. Tool chỉ để **vá chỗ app
bỏ sót** — không thay thế cơ chế tải của app.

## 9. Quy tắc vận hành

1. Card xoay → **không phải lỗi**. Bấm card cần dùng; gói đã có thì lên ngay.
2. Card xoay mãi mà bấm cũng không lên → gói **chưa** có: kiểm tra
   `Cache\effect\<effect_id>\` (rỗng / chỉ `_tmp` / chỉ `_tmp_dtm`) và xử theo
   `effects.md`.
3. **Đừng** xoá `Cache\effect`, `Cache\image`, `Cache\ressdk_db` để "cho nhẹ".
   Xoá là mất 282 gói + 527 trang catalog + 1.042 ảnh, lần sau chậm hơn nhiều.
4. `Cache\ressdk_db` ~911 MB là **bình thường** — đó là 5 DB WAL đang hoạt động,
   không phải rác.
5. Khi export: chỉ tin **preview**, không tin panel. Panel lag không ảnh hưởng
   file xuất.
6. Đừng đi tìm patch cho panel nữa. Hướng "đổi sang poster tĩnh" đã đo và chết ở
   chữ ký CDN (mục 7b). Patch 25 cái không liên quan gì tới tốc độ panel.
7. Cảm giác "lúc nhanh lúc rất chậm" là thật và là của CDN: cùng một URL đo được
   **138 ms** lần này, **21.900 ms** lần khác, cùng máy cùng mạng. Không có
   config nào của app sửa được.
8. `Network error` trong panel = `ret 2009/2010` vì request không có token. Server
   vẫn trả **200 trong ~300 ms** — không phải mạng, không phải patch. Không sửa
   được bằng static patch (hàm dựng request nằm trong `.vmp2` VMProtect, không có
   unwind info). Chi tiết mục 8b.
9. Kẹt `Downloading effect...` → tìm `Cache\effect\<id>\<md5>_tmp_dtm.<số>` và **xoá
   cả thư mục** đó. Đó là file tải dở, không phải gói hỏng.
10. Trước khi kết luận "VIP không dùng được", **đếm gói VIP đã giải nén trên đĩa**:
    quét `Cache\effect\*\*\config.json`, đọc `effect.Link`. Có gói + có Link =
    render được, bất kể panel báo gì.
11. `ressdk_db` có WAL treo nhiều tháng là chuyện thường gặp (đo được 3 cái treo
    29–69 ngày, tổng 189,6 MB). Checkpoint bằng
    `PRAGMA wal_checkpoint(TRUNCATE)` rồi `VACUUM` khi app **đã tắt**. Đo thật:
    870,5 MB → 688,4 MB, `integrity_check = ok`, số dòng `http_cache` không đổi.
12. Gói không tải được → **đừng kết luận server chặn**. Chạy
    `cc_effect_fetch.py --list`, rồi `--id <effect_id>` để tải thẳng. Server trả
    200, md5 khớp 100%, kể cả gói VIP. Xem mục 8c.
13. `item_urls[0]` là link tải thật; `download_info.url` là bẫy (chỉ có ở material
    video TikTok). Đừng đi tìm ở field thứ hai.