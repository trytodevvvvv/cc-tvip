# Rediscovery — tìm RVA cho build CapCut khác

RVA trong `spec_all.json` chỉ đúng cho `9.7.1.4203`. Build mới phải tìm lại.
Có hai đường: **byte signature** (nhanh, đã validate) và **Qt metaobject**
(khi signature gãy). Làm theo thứ tự dưới đây.

## 0. Trước khi bắt đầu

```powershell
$APP = "D:\duong\dan\capcut_free"
$T   = "<skill>\templates"
D:\python\python.exe -c "import pefile, capstone; print('ok')"
```

Giữ một bản DLL gốc của build cũ (đã có: `D:\manixmuse\capcut_backup\`) để lấy
signature. Không patch lên bản chưa backup.

## 1. Đường nhanh: byte signature

Build mới thường chỉ dịch code, prologue giữ nguyên. `cc_sigscan.py` có sẵn
preset lấy từ 9.7.1.4203, mỗi preset đã được kiểm tra chỉ cho **đúng 1 hit**
trên bản gốc:

```powershell
D:\python\python.exe $T\cc_sigscan.py "$APP\Apps\<ver>\videoeditor.dll" --preset addWaterMark
D:\python\python.exe $T\cc_sigscan.py ... --preset addWaterMarkFragment
D:\python\python.exe $T\cc_sigscan.py ... --preset IsVipDraftThunk --follow
D:\python\python.exe $T\cc_sigscan.py "$APP\Apps\<ver>\VECreator.dll"  --preset isVipFeature
```

Đọc kết quả:

| Cột | Ý nghĩa |
|---|---|
| `rva` | địa chỉ để patch (nếu hàm bắt đầu đúng chỗ) |
| `size=` | lấy từ `.pdata` — so với bảng ở `anchors.md` (0x4da / 0x741 / 0x13) |
| `call ->` | với `--follow`: thunk gọi hàm impl; patch **cả hai** |

Quy tắc quyết định:

1. Đúng 1 hit + `size` khớp ±20% → dùng.
2. Nhiều hit → so `size` với bảng, hoặc `--disasm 20` xem prologue; chọn hit có
   prologue + kích thước gần nhất.
3. 0 hit → prologue đổi; sang mục 2/3/4.

Tự viết signature mới khi cần: lấy 24–48 byte quanh đầu hàm từ bản gốc, thay
mọi `rel32` / `imm32` / displacement stack-cookie bằng `??`:

```powershell
D:\python\python.exe $T\cc_disasm.py "$OLD\videoeditor.dll" 0x163cda0 --n 25
D:\python\python.exe $T\cc_sigscan.py "$NEW\videoeditor.dll" --sig "48 89 5C 24 20 55 56 57 ... ?? ?? ?? ?? ..."
```

Đừng đưa vào signature: byte đã patch, địa chỉ tuyệt đối, hay vùng `.vmp*`.

## 2. `VECreator.dll` → `VipManager::isVipFeature`

Đây là cổng UI: QML gọi `VipManager.isVipFeature(featureId)`, trả `bool`;
`false` = không khoá.

**Cách A — signature** (mục 1). Nếu trúng, xong.

**Cách B — Qt metaobject** (dùng khi signature gãy):

1. Tìm chuỗi `isVipFeature`:
   `cc_xref.py <dll> --str isVipFeature`.
   Trong 9.7.1.4203 có 5 hit; hit trong `.qtmetad` (file offset `0xc6abbf4`) là
   bảng metaobject của `VipManager`.
2. `VipManager` có **đúng 2 meta-method**, `isVipFeature` là index **1**.
3. `qt_metacall` (9.7.1.4203: `0x4ea5100`) switch theo index rồi `call` hàm thật
   (`0x4f86880`). Disasm 60–80 lệnh, tìm nhánh index 1 → địa chỉ đích.
4. Xác nhận: hàm nằm trong `.text` (không phải `.vmp*`), prologue có stack
   cookie, `mov edx, [rcx+0xb8]` (đọc field), trả `al`.

`VECreator.dll` có `.vmp0/1/2` — **không** patch vào đó. `isVipFeature` nằm trong
`.text`, chưa bị virtualize.

## 3. `videoeditor.dll` → watermark

Hai hàm, patch cả hai (wrapper + fragment):

```powershell
cc_sigscan.py <dll> --preset addWaterMark
cc_sigscan.py <dll> --preset addWaterMarkFragment
```

Cả hai đều dùng stack cookie và có prologue rất riêng (đẩy 7–8 thanh ghi + `lea
rbp,[rsp-imm]`), nên rất bền qua version. `size` tham chiếu: `0x4da`, `0x741`.

Fallback khi signature gãy — tìm qua chuỗi QML/asset trong `VECreator.dll`:
`vecreator\_all_runs.txt` chứa QML đã carve; tìm `pc_watermark_free_btn`,
`removewatermark_pc`, `watermarkHidden`. Từ đó biết cổng UI, rồi lần theo hàm
engine được gọi trong lúc export (attach Frida, breakpoint theo nhóm ứng viên).

## 4. `videoeditor.dll` → `VipDraftManager::IsVipDraft`

```powershell
cc_sigscan.py <dll> --preset IsVipDraftThunk --follow
```

9.7.1.4203 có 2 entry: thunk `0xfb1620` (`sub rsp,0x28; ... call impl; ret`,
size `0x13`) và impl `0xfb1640`. `--follow` in ra địa chỉ impl — patch **cả
hai**, vì đường gọi nào cũng phải trả `false`.

Nếu signature ra 2 hit: chọn hit có `size=0x13` và `call ->` trỏ tới hàm có
prologue `48 89 5C 24 08 48 89 74 24 10` (đúng impl). Hit còn lại là thunk khác
cùng hình dạng.

## 5. Đừng đi sai đường: bảng tên symbol

`videoeditor.dll` chứa ~29.584 tên hàm MSVC đã mangle trong một blob chuỗi đã
sort (file offset `0x3bd7cec` ở 9.7.1.4203), ví dụ:

```
?IsVipDraft@VipDraftManager@lvve@@SA_NAEBV?$basic_string@DU?$char_traits@D@std@@...
?addWaterMark@NewVEWrapper@lvve@@SAXV?$shared_ptr@VIVESequence@vesdk@@@std@@...
```

Đây là **metadata**, không phải code reference. `cc_xref.py` trên các chuỗi này
trả **0 hit** — đúng như thiết kế, không phải tool hỏng. Blob này hữu ích để
biết _tên_ tồn tại, nhưng không cho ra địa chỉ. Đừng mất thời gian ở đây; dùng
signature (mục 1) hoặc Qt metaobject (mục 2).

## 6. Ghi spec mới

```json
{
  "app": "Apps/<version>",
  "files": {
    "videoeditor.dll": [["0x<rva>", "c3", "mo ta"], ...],
    "VECreator.dll":   [["0x<rva>", "32c0c3", "mo ta"]]
  }
}
```

Chạy `--dry` trước, đọc diff, rồi `--kill`, rồi `--verify`. Với hàm `bool` trả
qua `al`: `32 C0 C3`. Với hàm `void`: `C3`.

## 7. Nghiệm thu

1. Boot test: app lên, mở project.
2. Export thật → `cc_export_check.py`, nhìn tile 4 góc (watermark).
3. Mở dialog export xem còn dòng "Remove watermark" bị khoá không.
4. Mở một draft từng là VIP xem còn banner chặn không.

Byte-verify chỉ chứng minh file đã đổi. Test hành vi mới là bằng chứng.

## 8. Nếu build mới chặn mạnh hơn

Dấu hiệu: thêm VMProtect, `VESafeGuard` chặn, app tự khôi phục file, integrity
check trên `.text`.

Thứ tự rẻ → đắt:

1. Patch caller thay vì callee.
2. Patch cờ cấu hình (`Configure.ini`, `ProductInfo.xml`) nếu gate đọc từ đó.
3. Hook runtime (DLL đã patch không bị `VESafeGuard` chặn trên 9.7.1.4203 — đã
   verify), hook trong process con.
4. Chỉ khi bí mới đụng vùng VM — và chấp nhận app chết.

Ghi số mới vào `references/anchors.md` ngay khi tìm được.
