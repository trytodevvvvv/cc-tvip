# Effect (hiệu ứng) — vì sao "lúc có lúc không"

Ghi lại từ điều tra thật trên build **9.7.1.4203**, máy `baohu`, ngày 2026-11-08.
Không suy đoán: mọi con số dưới đây lấy từ file/thời gian thật trên đĩa.

## 1. Draft không chứa effect — nó chứa đường dẫn tuyệt đối

`draft_content.json` → `materials.video_effects[]` / `materials.effects[]`:

```json
{"id":"838E5D38-...","name":"BW Array","effect_id":"7676479694740458768",
 "path":"C:/Users/baohu/AppData/Local/CapCut/User Data/Cache/effect/7676479694740458768/553563916b2047aee8c5d3b763adf39f"}
```

- `effect_id` = id gói hiệu ứng.
- `path` = **thư mục đã giải nén** của gói đó, tuyệt đối, gắn với user profile.
- Gói tải về nằm cạnh nó: `<effect_id>/<md5>_tmp` — đó là **ZIP thật**
  (magic `50 4b 03 04`), không phải file tạm rác.
- Giải nén `_tmp` ra `<effect_id>/<md5>/` thì nội dung **1:1**: BW Array `_tmp`
  48 entry ↔ 48 file trên đĩa, `zip entries missing on disk: 0`.
  Cấu trúc: `config.json`, `extra.json`, `sticker.info`,
  `AmazingFeature/{content.json,main.scene,graph.dat,rt/*.rt,lua/...,xshader/...}`.

Hệ quả: effect có chạy hay không **không** phụ thuộc file project, mà phụ thuộc
trạng thái runtime của cái thư mục `<md5>` kia.

## 2. Có 2 kiểu hỏng, khác nhau hoàn toàn

### (a) Hỏng vĩnh viễn — chưa bao giờ giải nén

Đo trên 12 draft của máy này (`effect_audit.py --scan`):

```
effect refs: 72   ok: 65   repairable: 1   partial: 2   gone: 4
```

- `LONGPHATPHAPP` — *Pink Bokeh Dust* `7672265421256461576`: chỉ có
  `622d4174..._tmp` (5.880.210 B, ZIP nguyên vẹn), **không có** thư mục giải nén.
  Đã repair: 141 file. Sau repair: `ok`.
- `LONGPHATPHAPP` — *ART EN 3D BLUE BACKGROUND* `7571426366906813749`: chỉ còn
  `_tmp_dtm.1085166` (57.344 B) = bản tải dở, **không cứu được tại chỗ**.
- `1027 (3)` — *Lush Forest*, *Retro Cruise*; `KINH TE HAN` + `TAMLYKR` —
  *Khung nhật ký 2*: **không có gì cả**, chưa từng tải về máy này.

Project mở lên vẫn bình thường, không hộp thoại, không lỗi, chỉ là hiệu ứng
không có. Đây là kiểu "dự án này mất effect, dự án kia còn" — tức là **theo
project**, không phải theo thời điểm.

### (b) Hỏng lúc có lúc không — cùng một draft, cùng byte, khác kết quả

Draft `1107 (2)` có `BW Array` (đen trắng) + `color-adjustment`. `draft_content.json`
được ghi lúc 05:17:51; bản `.bak` lúc 05:14:33 — **hai file giống nhau từng byte**
(`equal: True`, 162.748 ký tự). Vậy project không đổi.

Sáu lần export cùng draft đó, đo độ bão hoà màu bằng `ffmpeg signalstats` ở 52
mốc thời gian:

| File | giờ | SATAVG mean | kết luận |
|---|---|---|---|
| `1107 (2)(6).mp4` | 04:01:52 | 1.09 | effect CÓ |
| `1107 (2)(8).mp4` | 04:24:48 | 17.81 | **effect MẤT** |
| `1107 (2)(10).mp4` | 04:30:56 | 1.08 | effect CÓ |
| `1107 (2)(12).mp4` | 05:11:53 | 1.09 | effect CÓ |
| `capt1.mp4` | 05:14:46 | 17.95 | **effect MẤT** |
| `capt2.mp4` | 05:18:05 | 1.10 | effect CÓ |

Video gốc có màu (SATAVG ~18), BW Array kéo về ~1. Không có mốc nào lưng chừng:
**cả 26 giây hoặc có effect, hoặc không** — quyết định một lần lúc dựng render
graph, không phải lỗi từng frame, không phải lỗi đoạn nào của timeline.

Đối chiếu thời điểm ghi cache:

- `BW Array/<md5>_tmp` mtime **05:17:54** — app tải lại gói, 11 giây trước `capt2`
  (effect CÓ).
- `7501974767453474064/<md5>_tmp` mtime **04:26:58**, `7670101377590250773` **04:26:57**
  — ngay sau `1107 (2)(8)` (04:24:48, effect MẤT).
- Trên 275 gói trong cache, **272 gói có cả `_tmp` và thư mục giải nén**, và
  `_tmp` luôn mới hơn thư mục giải nén (ví dụ 11-08 05:18 vs 11-07 10:09). Tức
  app **re-download/revalidate gói theo phiên**, không chỉ tải một lần.

Kết luận: lúc mở draft, engine gọi bộ resolve (`VideoEffectPathCorrector`,
`TemplateEffectPathFetcher`, interface `IEffectResourceFetcher`) để biến mỗi
effect material thành đường dẫn thật. Nếu gói đang bị coi là cũ/đang tải/chưa
compile shader, resolver không trả đường dẫn → material bị **bỏ im lặng** khỏi
render graph của **cả phiên** đó. Mở lại project (phiên mới, gói đã sẵn) thì
effect trở lại. Vì vậy cảm giác "CapCut chưa load kịp" là **đúng bản chất**,
chỉ sai ở chỗ nó không phải "chờ thêm vài giây trong cùng phiên" mà là "phiên
đó đã chốt là không có effect".

Chính CapCut thừa nhận trong string table:

- `Effect missing. One or more effects can't load properly when applied.`
  (`videoeditor.dll` `0xa1d8460`)
- `Effect resources missing. Try using the latest version of CapCut Desktop...`
  (`0xa1c68a0`)
- `It doesn't affect the use of history projects. If you need to use stickers,
  effects, and other materials, you need to download them again.` (`0xa103d20`)
- `Downloading effect...` / `Couldn't download effect. Try again.`
  (`0xa21cb60` / `0xa229af0`)

## 3. Công cụ: `templates/effect_audit.py`

```
D:\python\python.exe <skill>\templates\effect_audit.py --scan
D:\python\python.exe <skill>\templates\effect_audit.py --draft "<draft dir>"
D:\python\python.exe <skill>\templates\effect_audit.py --scan --repair
D:\python\python.exe <skill>\templates\effect_audit.py --scan --repath
D:\python\python.exe <skill>\templates\effect_audit.py --check-video out.mp4 --expect desat
```

Trạng thái mỗi effect ref:

| state | nghĩa | xử lý |
|---|---|---|
| `ok` | thư mục giải nén có, không rỗng | không cần gì |
| `foreign` | `path` trỏ profile/máy khác (draft copy sang) | `--repath` |
| `repairable` | thiếu thư mục, nhưng `_tmp` ZIP còn nguyên | `--repair` |
| `partial` | chỉ còn `_tmp_dtm.<n>` (tải dở) | mở project trong app cho tải lại |
| `gone` | không có gì trên máy | mở project, bấm lại effect để app tải |
| `badpath` | `path` rỗng mà không có `type` | dữ liệu draft hỏng |

`--repair` giải nén ra `<target>.xtmp` rồi `os.replace` (không ghi đè nửa vời),
verify `testzip()` + so tập member với `namelist()` trước khi swap.

`--check-video` là **nghiệm thu thật**: `fps=2,signalstats` rồi đọc `SATAVG`.
`--expect desat` = hiệu ứng đen trắng đã ăn (`max<--max-sat`, mặc định 3.0);
`--expect color` = ngược lại. Exit 3 khi sai kỳ vọng — dùng được trong script.
Đừng nghiệm thu bằng "file xuất ra thành công": cả 6 lần trên đều xuất thành công.

## 4. Quy tắc dùng (đưa cho user)

1. **Nhìn preview trước khi Export.** Effect quyết định một lần cho cả phiên;
   preview không thấy thì file xuất ra cũng không có. Đừng export "rồi xem sau".
2. Preview thiếu effect mà draft có: đóng project, mở lại (phiên mới). Vẫn thiếu
   thì chạy `effect_audit.py --scan` để biết là `repairable` / `partial` / `gone`.
3. Đừng bấm "Clear cache"/xoá `User Data\Cache` — mất luôn gói của mọi draft cũ.
4. Effect đã dùng thì **đừng** đổi tên/xoá thư mục `Cache\effect\<id>`.

## 5. Hệ quả cho việc đóng gói / gửi máy khác

- `path` là tuyệt đối và có tên user → copy project sang máy khác là **mất sạch
  effect**, dù gói có nằm trong cache máy đó. Chạy `--repath` sau khi copy.
- App portable (`capcut_free`) **không** mang theo `User Data` (draft + cache
  effect). Người nhận có app sạch, draft cũ của họ vẫn cần tải lại gói effect.
- Nếu muốn gửi kèm project: copy `Cache\effect\<id>\<md5>` của đúng các
  `effect_id` mà draft dùng, rồi `--repath`, rồi `--repair` nếu chỉ có `_tmp`.
  `effect_audit.py --scan --json` cho danh sách id cần copy.
- Đừng copy `_tmp` (2.6 MB/gói, là ZIP) khi đã có thư mục giải nén — chỉ tốn chỗ.
