# Pitfalls — những chỗ đã trả giá

Mỗi mục dưới đây là một lần mất thời gian thật. Đọc trước khi patch, trước khi
viết script UI, trước khi kết luận "patch không ăn".

## 1. Ghi DLL khi app còn chạy → file 0 byte

Triệu chứng:

```
open(path, 'wb')  -> OSError: [Errno 22] Invalid argument   (file còn 0 byte)
os.replace(tmp, path) -> [WinError 5] Access is denied
```

Nguyên nhân: CapCut giữ DLL mapped, và nó spawn ~8 process con (`CapCut.exe` +
helper). Chỉ kill process cha là chưa đủ.

Cách đúng:

```powershell
Get-Process | Where-Object { $_.Path -like "$APP\*" } | Stop-Process -Force
```

rồi ghi ra `<file>.new` (file mới chưa bị map nên ghi được), `os.replace` retry
~10 lần, fallback `shutil.copyfile(tmp, path)` — copy đè **thành công** dù
replace bị từ chối. `cc_patch.py` làm đúng chuỗi này; đừng tự viết lại.

Nếu đã lỡ tạo file 0 byte: `--restore` từ `..\capcut_backup\`, hoặc copy lại DLL
gốc từ bộ cài.

## 2. `PrintWindow` render cửa sổ bị che → ảnh "đẹp" nhưng không phải cửa sổ thật

`PrintWindow(hwnd, hdc, 2)` vẽ nội dung của HWND đó bất kể nó có nằm trên hay
không. Vì vậy:

- Ảnh chụp thành công **không** chứng minh cửa sổ đang nổi.
- Click chuột theo toạ độ có thể rơi vào cửa sổ khác đang che nó.

Kiểm tra thật:

```python
w = user32.WindowFromPoint(POINT(r.left + 60, r.top + 60))
on_top = user32.GetAncestor(w, 2) == hwnd or w == hwnd
```

`cc_act.py` raise → check → mới bấm; nếu `onTop=False` thì thoát, không bấm mù.

Phân biệt cửa sổ thật / decoy bằng size ảnh: UI thật ~780–860 KB, decoy 4–12 KB.

## 3. `SetWindowPos` thiếu `argtypes` → HWND_TOPMOST bị bỏ qua

Không khai báo `argtypes`, ctypes cắt HWND 64-bit và truyền `-1` thành
`0xFFFFFFFF`; hàm trả fail, cửa sổ vẫn buried, và mọi click sau đó đi sai chỗ.
Đây là lý do `cc_ui.py` khai báo signature cho `SetWindowPos`,
`SetForegroundWindow`, `BringWindowToTop`, `SetActiveWindow`,
`AttachThreadInput`, `GetWindowThreadProcessId`, `WindowFromPoint`,
`GetAncestor` ngay đầu file.

Kéo cửa sổ lên foreground giữa các process cần `AttachThreadInput`; chỉ
`SetForegroundWindow` là không đủ khi process gọi không phải foreground.

## 4. Frida

- **Không dùng `frida.spawn()`** với CapCut — app chết hoặc launcher mở nhầm
  bản. Dùng **attach** vào PID đang chạy.
- Attach rồi trace `0x4f86880` trong lúc mở app có thể ra **0 hit**: hàm chỉ
  được gọi khi QML hỏi trạng thái feature (mở panel effect/filter, mở dialog
  export). Muốn thấy hit phải thao tác đúng chỗ, hoặc đặt hook thường trú rồi
  mới bấm.
- 0 hit **không** chứng minh patch sai. Xác nhận bằng hành vi (export sạch
  watermark, không chặn VIP draft), không bằng đếm hit.

## 5. Ngữ nghĩa VIP bị ngược

`VipManager::isVipFeature(featureId)` trả `false` = **không khoá**.
`VipDraftManager::IsVipDraft()` trả `false` = **draft không phải VIP** → không
bị chặn export.

Đừng "sửa" thành `return true`. `32 C0 C3` (`xor al,al; ret`) là đúng.

## 6. File dialog: "Import folder" vs "Open"

Dialog `#32770` "Select a media resource" có nhiều `Button`; nút đầu tiên khớp
chữ "Open" có thể là **Import folder** (id `0`). Chọn theo ID:

- filename edit: `1148` (fallback `1152`, `1088`)
- `Open`: id `1`, text `&Open`

Gửi `WM_COMMAND`/`IDOK` (`0x0111`, wParam `1`) cho chính dialog cũng được, ổn
định hơn `BM_CLICK` trên nút.

## 7. Toạ độ click trôi theo DPI và kích thước cửa sổ

Toạ độ trong `anchors.md` đo trên frame `1400×830` tại `(40,40)`. Đổi scale
(125%/150%), đổi kích thước cửa sổ, hoặc CapCut đổi layout là trượt.

Quy trình đúng: `SetProcessDPIAware()` → ép cửa sổ về đúng `1400×830` tại
`(40,40)` → chụp full-screen → đo lại toạ độ → mới click. Đừng hardcode toạ độ
vào một script sẽ dùng lại nhiều tháng.

## 8. Đừng đuổi theo item VIP trong kho khi máy offline

Effects/Filters/Stickers hiện `No internet connection` dù `www.capcut.com:443`
vẫn mở được: catalog gắn tài khoản + CDN, không phải lỗi mạng máy bạn. Không có
gì để "bật" ở client.

Ba cổng thực sự đáng verify: watermark, `VipDraftManager`, export. Đừng kết luận
patch fail vì tab Effects trống.

## 9. Đừng chạy `Apps\CapCut.exe`

Đó là launcher/updater. Chạy nó có thể đi kiểm tra cập nhật và mở bản khác (hoặc
cài đè, mất patch). Luôn chạy `start_capcut.bat` → `Apps\<version>\CapCut.exe`.

## 10. Windows Defender báo DLL bị sửa

Đúng: DLL gốc của CapCut bị đổi vài byte. Không phải malware, nhưng Defender có
thể cách ly. Thêm ngoại lệ thư mục trước khi test, nếu không sẽ "app không lên"
mà thực ra file đã bị xoá.

## 11. Lần chạy đầu sau patch chậm

CapCut khởi động 8–15 s (lần đầu lâu hơn vì tạo `%LOCALAPPDATA%\CapCut`). Đừng
kết luận "app chết" sau 5 s; chờ tới khi `Get-Process CapCut` có `MainWindowTitle`.

## 12. Backup nằm trong cây ship

`.capcut_orig` cạnh DLL sẽ vào zip: +~350 MB và người nhận có thể copy nhầm bản
chưa patch. `cc_patch.py` mặc định ghi backup ra `..\capcut_backup\`.

## 13. Paywall export KHÔNG đi qua `exportBtnClicked`

Bẫy đắt nhất của build 9.7.1.4203: tên hàm nghe rất đúng —
`ExportVipRightsViewModel::exportBtnClicked` (`VECreator!0x6cf86a0`) — nên rất dễ
patch nó rồi kết luận "paywall vẫn còn, patch sai".

Frida chứng minh: bấm **Export** → `VECreator!0x6cd9ac0` được gọi, `0x6cf86a0`
**không** được gọi. Gate thật là `0x6cd9ac0` — hàm trả `bool` "draft này có VIP
resource", được gọi từ `VECreator+0x440b92f`.

Điểm patch là `0x6cd9f16` (`movzx eax, r12b` → `31 C0 90 90`), không phải đầu hàm:
giữ nguyên phần dựng list + cleanup, chỉ ép kết quả cuối về 0.

Quy tắc: **đừng tin tên hàm**, tin backtrace. Hook entry rồi bấm nút, xem cái nào
thật sự chạy.

## 14. `get_vip_features` trả list `size=1` — nguồn của "Join Pro to export"

Sau khi paywall chết, dialog export vẫn hiện nút xanh **"Join Pro to export"**
thay vì **Export**. Nguyên nhân không phải paywall mà là danh sách feature của
dialog: `lvve::VipFeaturesFetcher::get_vip_features` (`videoeditor!0xfc4230`)
trả về `std::list` **1 phần tử**.

Stub `C3` ở đầu hàm là đủ: list do caller khởi tạo rỗng sẵn, hàm return sớm thì
caller thấy list rỗng. Không cần dựng list, không cần biết layout `FeatureInfo`.

Đừng nhầm với `GetDraftVipResources` (`0x1115e60`) — hàm đó nuôi phần "draft có
VIP resource", còn `get_vip_features` nuôi phần "feature nào bị khoá". Hai nguồn
độc lập, phải diệt cả hai.

## 15. Không zero `std::list` trực tiếp — head là sentinel

Muốn `GetDraftVipResources` trả list rỗng thì đừng `memset` vùng sret về 0.
`std::list` của MSVC có **head sentinel** trỏ vào chính nó (`head->next = head`,
`head->prev = head`); zero hết thì destructor ở caller deref `null` → crash ngay
khi đóng dialog.

Cách đúng đã dùng: để hàm tự dựng list rỗng, rồi nhảy thẳng tới epilogue sau khi
list đã có:

```
0x112eaaa: 48 89 F0              mov rax, rsi        ; rsi = &list rỗng đã dựng
0x112eaad: E9 8A 51 00 00        jmp 0x1133c3c       ; epilogue (security cookie + pop)
```

`0x1133c3c` bắt đầu bằng `mov rcx,[rbp+0xd58] ; xor rcx,rsp ; call
__security_check_cookie`, nên `rsp`/`rbp` phải còn nguyên — tức là phải nhảy từ
**giữa** hàm, sau prologue, không phải từ đầu hàm.

## 16. Frida không hook được stub 3 byte

Sau khi patch `31 C0 C3` / `32 C0 C3` / `C3`, `Interceptor.attach` báo:

```
unable to intercept function at 00007FFC...; please file a bug
```

Đó là bình thường với hàm quá ngắn (Frida cần chỗ đặt trampoline). Không phải
patch hỏng, không phải Frida hỏng. Muốn chắc patch đang sống: đọc byte trong
process (`procmem.py`) hoặc verify bằng hành vi.

## 17. Gate login của "Remove watermark" — không phải check VIP

Triệu chứng: bật toggle **Remove watermark** trong dialog Export rồi bấm **Export**
→ hiện `CapCut` 356×544 (`account::CCAccountLoginDialog`, QML
`qrc:/GeneralBizUI/login/LoginEntranceDialog.qml`). Có lúc dialog bị `vis=0`
nhưng vẫn giữ foreground → click như "không ăn", tưởng click trượt.

Đã loại trừ: không phải check VIP. Ép `isVip`, `isVipOrGroupVip`,
`isStandardVip`, `isUltraVip` = `true` (`0x12560a0`, `0x1235600`, `0x1255f50`,
`0x1256050` → `B0 01 C3`) vẫn còn dialog. Cũng không phải gate lúc bật toggle —
gate chỉ chạy sau khi bấm Export.

Nguyên nhân: key feature `vip_export.remove_watermark_need_login` (rva
`0xdaa0f23`) + state `watermark_hidden` đọc từ
`%LOCALAPPDATA%\CapCut\User Data\Config\commonSetting.ini`
(`watermark_hidden=true`, `watermark_hidden_from_export=true` — do chính lần test
toggle ON trước đó ghi ra). State này restore lúc mở dialog, **không** đi qua
getter QML, nên patch `ExportWatermarkOptionsViewModel` thôi là không đủ.

Cách diệt (3 patch, đã verify):

| RVA | Byte | Tác dụng |
|---|---|---|
| `VECreator 0x43ce31b` | `31 C0 88 03 48 83 C4 20 5B C3` | ReadProperty case1 `isRemoveWatermarkEnable` → `false`; QML `visible: root.viewModel.isRemoveWatermarkEnable` → row toggle biến mất |
| `VECreator 0x65f7de0` | `31 C0 C3` | config getter `watermark_hidden` → `false` |
| `VECreator 0x65f7ea0` | `31 C0 C3` | config getter `watermark_hidden_from_export` → `false` |

Ẩn row không làm mất watermark: watermark đã chết ở engine
(`addWaterMark`/`addWaterMarkFragment` → `ret`), export trạng thái OFF vẫn sạch.
Ẩn row chỉ để user không bật được cái toggle dẫn tới gate.

Lưu ý khi test tự động: sau khi ẩn row, pixel tại toạ độ toggle cũ là nền tối
(~`59,59,59`), khác hẳn switch xám `174,174,174` (OFF) và teal `0,193,205` (ON).
Dùng pixel check này để biết row còn hay mất; đừng click mù rồi kết luận "vẫn
gate" (click vào row khác có thể mở dialog khác).

## 18. Nhãn UI không nằm trong DLL — nó nằm trong `.po`

Triệu chứng: pill Premium ở home vẫn hiện `Join Pro` sau khi đã đổi **toàn bộ** 49
chuỗi ASCII `Join Pro` trong `VECreator.dll` thành `UltraPro`, và sau khi đã
recompress blob QML `b_0949f290.qml` (blob duy nhất có `vipInfoArea` +
`background_pro_152X22`) với nội dung `text: qsTr("Ultra Max Pro")` đúng 4146 byte.
Byte-verify `ALL OK`, UI không đổi.

Nguyên nhân: QML bind `text: viewModel.unLoginBtnText` →
`HomeUserInfoViewModel` → `i18n.tr("join_pro")` → catalog
`Apps\9.7.1.4203\Resources\po\<lang>.po`. Bảng dịch đọc lúc startup, là text UTF-8,
sửa trực tiếp không cần build.

Đúng: `cc_label.py --app $APP --apply` (sửa `msgstr` của `msgid "join_pro"` ở cả 25
ngôn ngữ) rồi restart. Sai (đã thử, đừng lặp): 49 chuỗi ASCII trong DLL, pool i18n
`0xa1d2258`, blob QML nén, `QML_DISABLE_DISK_CACHE=1` (chẳng có `.qmlc` nào trong
`%LOCALAPPDATA%\CapCut`).

Bài học: **byte-verify không chứng minh được UI**. Việc gì hiển thị chữ thì phải
chụp lại màn hình sau khi restart; nếu không đổi, đi tìm catalog/dictionary thay vì
đục thêm vào DLL. Hook `QQuickText::setText` chỉ xác nhận chuỗi được set, không chỉ
ra nguồn — backtrace toàn frame `Qt6Qml.dll` (binding evaluator).

## 19. Blob QML trong DLL là bản "source", không phải bản đang render

`VECreator.dll` chứa 1401 zlib blob QML (`[u32 BE clen+4][u32 BE olen][stream]`,
cách nhau 8 byte header). Sửa nội dung + recompress đúng `clen` thì archive vẫn
hợp lệ, app vẫn chạy — nhưng component đang render có thể **không** phải blob đó:
cùng một màn hình còn có bản compile sẵn (string table ASCII/UTF-16 nằm rời trong
`.rdata`). Trước khi patch blob, xác định đúng component bằng hành vi (sửa thử +
chụp màn hình), đừng suy từ tên id (`vipInfoArea` hoá ra là card profile, còn pill
home lại là chuyện khác).

## 20. QML trong `VECreator.dll` là **compiled QML** — blob zlib chỉ là di tích

`cc_qml.py` sửa/recompress blob `b_09f3910d.qml` (134 002 B, có
`component CCProButton`, thậm chí đã có sẵn 1 chuỗi `Ultra Max Pro`) → verify sạch,
app chạy, **UI không đổi**. Lý do: bản 9.7.1 dùng Qt Quick Compiler; URL
`qrc:/main_window/view/CCProRightInfoView.qml` nằm trong `.rdata` dạng **UTF-16**,
bytecode + string table đã compile sẵn, không có `.qmlc`/cache nào trên đĩa
(`QML_DISABLE_DISK_CACHE` không liên quan). Blob zlib còn trong DLL nhưng runtime
không đọc. **Đừng patch blob QML để đổi chữ.**

Hệ quả: mọi thay đổi text phải làm ở tầng runtime — `.po` (nếu có key i18n), hoặc
patch thẳng hàm Qt/C++ nhận chuỗi.

## 21. Nhãn pill title bar = `QQuickText::setText`, text do C++ compose

Chuỗi runtime bắt được: `'Unlock for -'` và `'Unlock for - | Unlock for -'`.
Không có literal `Unlock for` trên đĩa (UTF-8, UTF-16, mọi `.po` kể cả msgstr
multi-line) → text được ghép từ template + giá `-`.

Chain xác định bằng hook (`probe_text.py` + `hook_pill.py`):
`VimoColorText_QMLTYPE_139` ← `HomeUserSubscribeScrollText_QMLTYPE_142` ←
`AbstractButton_QMLTYPE_94` ← `MainTitleSubscribeView_QMLTYPE_476` ← `CCProButton`.
Text đi qua đúng một cửa: export
`?setText@QQuickText@@QEAAXAEBVQString@@@Z` (RVA `0xA4840`, prologue
`48 89 5C 24 08`). `QQmlEngine::contextForObject` không cho URL (null) → đừng mất
thời gian truy QML source.

Hook đọc QString **phải** dùng export `?utf16@QString@@QEBAPEBGXZ`; đoán layout
kiểu `d+16+offset` cho ra toàn `None` (đã thử, mất 2 vòng).

## 22. ABI `QString` của build Qt này: 24 byte, 3 field

Disassemble `Qt6Core.dll` để chốt thay vì nhớ Qt:

| Hàm | Thân | Suy ra |
|---|---|---|
| `?size@QString@@QEBA_JXZ` | `mov rax,[rcx+0x10] ; ret` | size ở `+0x10` |
| `?utf16@QString@@QEBAPEBGXZ` | `cmp [rcx],0 ; jne → mov rax,[rcx+8]` | d ở `+0`, text ptr ở `+8` |
| `?constData@QByteArray@@QEBAPEBDXZ` | `mov rdx,[rcx+8]` | (đối chiếu) |

Tức `QString = { QArrayData *d; char16_t *ptr; qint64 size; }`.

**SỬA LẠI (đo trên 9.7.1.4203, đúng):** header `QArrayData` là **16 B**:
`{ int ref; int 0; qint64 size; }`, text ở `d+0x10`
(xem `QArrayData::allocate`: ghi `ref=1`, `0 @4`, `size @8`).
Và build này **KHÔNG có static sentinel** — `RefCount` của nhánh Qt 6.2 fork này:

```
copy ctor : if (d) lock inc [d]                       // vô điều kiện
operator= : old=d; if (old) { xadd(old,-1); if (old_was==1) free(old); }
detach    : if (ref <= 1) return;                     // chỉ copy khi ref >= 2
```

Nên `ref=-1` **không phải** "static": nó đi `-1 → 0 → 1` rồi bị `free()` như heap
→ fastfail `int 29h`, cả cây process thoát, **không WER, không EXC**. Đừng bao
giờ tự đúc header. Cách đúng: để Qt tự cấp phát (`QString::fromUtf16` qua IAT)
rồi `~QString`, refcount luôn thật.

## 23. Thêm section vào DLL đã ký: được, nhưng phải sửa đủ 3 header field

Patch tĩnh cho `Qt6Quick.dll` (không có cave ≥ 180 B trong `.text`): thêm section
`.nx` (0x400 B, `0x60000020` = code|exec|read), nhét stub + QString tĩnh, patch
entry `E9 rel32` → stub, stub chạy lại 5 byte prologue rồi `jmp entry+5`.

Ba chỗ dễ sai, đã sai thật:

1. **Vị trí section header**: `e_lfanew + 4 (signature) + 20 (FILE_HEADER) +
   SizeOfOptionalHeader + n*40`. Thiếu `+20` → header ghi đè vào optional header,
   `pefile` parse ra "no .nx" dù file đã to lên và entry đã `E9`.
2. **`SizeOfImage`** ở `e_lfanew + 4 + 20 + 56` = `align(new_va + vsize, 0x1000)`.
3. **Không `open(path,'wb')`**. Ghi `wb` lên file DLL đang bị Defender/AV giữ
   handle sẽ truncate về **0 byte** (đã xảy ra, phải restore từ `.bak`). Dùng
   temp + `os.replace`; nếu `PermissionError [WinError 5]` thì fallback
   `open(path,'r+b')` + `write` + `truncate`.

## 24. Bisect "patch hỏng" bằng chế độ compare-only

Stub đổi nhãn làm app chết `BEX64` / `c0000409` (fastfail code 7, fault offset
trong heap chứ không thuộc module nào) ~2 s sau khi home hiện. Nghi ngờ đầu tiên
(ghi vào QString const) là sai: bản **non-mutating** (chỉ `lea rdx,[rip+staticQString]`,
không ghi byte nào) vẫn chết y hệt.

Cách tách nguyên nhân: build stub **compare-only** (giữ nguyên toàn bộ guard +
so sánh 20 byte, bỏ đúng 7 byte `lea rdx`) → app sống bình thường. Kết luận:
cơ chế (section mới + `E9` + replay prologue) OK, lỗi nằm ở việc **đưa QString
lạ cho `setText`**. Luôn có cờ `--compare-only` trong tool patch kiểu này.

Bước tiếp theo khi đã khoanh vùng: hook `ucrtbase!abort`, `msvcp140!?terminate@@YAXXZ`,
`KernelBase!RaiseFailFastException`, `ntdll!RtlFailFast2` để lấy backtrace của
chỗ chủ động failfast (xem `hook_failfast.py`), và probe layout thật của QString
do QML engine truyền vào (`probe_qstring_abi.py`) trước khi tin vào QString tĩnh.


## 25. Stub setText: sau khi rewrite phải `ret`, không được rơi xuống `jmp thunk`

Đây là con bug đã ngốn nhiều vòng bisect và tạo ra "giới hạn 12 ký tự" giả:

    entry:  E9 -> stub
    stub:   guard ...
            neu khop:
              build tmp QString (fromUtf16)
              call thunk            ; than ham goc chay 1 lan
              ~QString(tmp)
            LABEL back:
              add rsp,0x48
              jmp thunk             ; <-- SAI: chay lai setText lan 2

`back` dùng chung cho 2 nhánh (guard fail / đã rewrite). Nhánh rewrite rơi tiếp
xuống `jmp thunk` với `rcx = &tmp` (vừa bị hủy) và `rdx` = rác sau `~QString`.
`QQuickText::setText` đọc QString từ vùng nhớ đã free → heap fastfail `int 29h`.

Triệu chứng đánh lừa: `"Unlock for X"` (12 ch) sống 75 s, `"Unlock for XY"` (13 ch)
chết <10 s, nên rất dễ kết luận "consumer chỉ chịu 12 ký tự". Thực tế 12/13 chỉ
là may rủi thanh ghi. Test phân biệt: thay 13 chữ bằng **cùng nội dung gốc**
(`--text "Unlock for -"`) — nếu vẫn chết thì lỗi ở stub, không phải độ dài.

Đúng: sau `~QString` → `add rsp,0x48 ; ret`. Chỉ nhánh guard-fail mới `jmp thunk`.
Verify nên kiểm tra stub có `C3` sau `~QString` (IAT `??1QString`).

## 26. Verify stub: `lea`/`call [rip - 0x...]` có disp ÂM

`call qword ptr [rip - 0x203c7b]` là hợp lệ (IAT nằm *sau* stub). Parser kiểu
`op_str.split("+")[1]` sẽ nổ hoặc trả sai, verify báo "no call to QString::fromUtf16"
dù patch đúng. Dùng regex:

```python
m = re.search(r"rip\s*([+-])\s*0x([0-9a-fA-F]+)", i.op_str)
disp = int(m.group(2), 16) * (-1 if m.group(1) == "-" else 1)
target = i.address + i.size + disp
```

## 27. Tắt thông báo "Version update" (updateInfo) bằng static patch

Cơ chế thật (9.7.1.4203): trạng thái nằm ở
`%LOCALAPPDATA%\CapCut\User Data\Config\updateInfo` (INI), các key
`<ver>_lastTimeShow`, `<ver>_checkednotify`, `<ver>_nonotify`,
`need_show_automatic_updates_popup`. Chuỗi key nằm trong `VECreator.dll` `.rdata`:

| key | file off | RVA (.rdata) |
|---|---|---|
| `_lastTimeShow` | 0xa2e31a0 | 0xa2e47a0 |
| `_checkednotify` | 0xa2e31b8 | 0xa2e47b8 |
| `_nonotify` | 0xa2e31c8 | 0xa2e47c8 |

Cửa sổ QML `'Version update'` (Qt622QWindowIcon, ~338x346) được tạo lúc **t≈5.1 s**
sau khi app start, **hidden**, và không tự hiện nếu check version thất bại.
Show gate: hàm `0x13a9xxx` gọi predicate `0x13bd9f0` (throttle `lastTimeShow` +
`checkednotify`):

```
0x13a9faa  call 0x13bd9f0     ; e8 41 3a 01 00
0x13a9faf  test al,al
0x13a9fb1  je  0x13a9fde      ; al==0 -> sil=0 -> return "khong show"
```

Patch: `0x13a9faa` → `31 c0 90 90 90` (`xor eax,eax`) ⇒ nhánh show `0x13aa03b`
không bao giờ chạy, cửa sổ update không được tạo luôn (không chỉ là hidden).
Đây là patch #22 trong `spec_all.json`. Đừng patch `0x13be070` (state sync, có
callback khác) và đừng patch predicate `0x13bd9f0` (dùng chung cho flow check).

Kỹ thuật tìm site nhanh (DLL 281 MB, không có symbol):

1. Tìm string trong file → off; **đừng** cộng hằng số duy nhất: mỗi section có
   delta raw↔RVA riêng (`.text` 0xa00, `.rdata` 0x1600 ở build này). Luôn map
   bằng `PointerToRawData`/`VirtualAddress` của section chứa off đó.
2. Scan `.text` bằng numpy: `(b==0x48)&(b1==0x8D)` rồi lọc `(b2 & 0xC7)==0x05`,
   tính `target = rva + 7 + disp32`, lọc theo cửa sổ quanh string. 736k candidate
   nhưng chạy vài giây, thay vì disassemble 130 MB.
3. Tìm caller: scan `E8`, `target = rva + 5 + disp32`.

## 28. Export phụ đề: gate nằm ở `checkWithHoldingThenStart`, không phải benefit

Triệu chứng: tick **Captions (export .srt)** rồi Export → hộp thoại
`Can't export / Network error. Check your internet connection and try again.`
Không có request mạng nào bị chặn, `hosts`/proxy không liên quan.

Chuỗi thật (đọc từ logger, `VECreator!0x7ec4e28`):

```
[ExportNew] tryExport result: %d, dialog_id: %d      (export_home_bottom_model.cpp:0x59)
[ExportNew] checkWithHolding result: %d              (0x22f)
```

`checkWithHoldingThenStart` = `VECreator!0x44bee77`:

```
0x44bee77  41 0f b6 16   movzx eax, byte ptr [rsi]   ; co the la holding flag
0x44bee7b  ...           test/cmp -> return 0 khi co caption
```

Patch: `41 0f b6 16` → `b2 01 90 90` (`mov dl,1 ; nop ; nop`) ⇒ luôn đi tiếp.
**Gate này chỉ xuất hiện khi captions bật**: captions tắt, Export chạy bình
thường mà không cần patch, nên đừng kết luận "patch vô dụng" khi test với
captions tắt.

Hai patch đi kèm (`checkExportBenefit`):

- `0x74660c3`: `44 0f b6 3a` (`movzx edi,[rdx]`) → `41 b7 01 90`
  (`mov r15b,1 ; nop`) — ép `can_use` = 1.
- `0x6cf1288`: `0f 84 8c 00 00 00` (`je +0x8c`) → 6× `90` — bỏ nhánh
  trial/benefit-missing, không rơi vào return paywall.

Test sau patch (static-only, không Frida, `PROBE_PATCHES=""`): Video untick +
Captions tick + Format `SRT` + UTF-8 → ghi `1107 (2)(11).srt`, 1160 byte, đúng
timing và tiếng Nhật. Writer srt là native → **offline được**.

## 29. Job vừa video vừa phụ đề: service từ chối, đừng patch tiếp

Một lượt Export có cả Video lẫn Captions → không bao giờ ra file. Log:

```
[EXPORT-TASK][GenerateAvCommon] Export start triggered, retry ...
[EXPORT-TASK][GenerateAvCommon] Delegate takeover ...
[EXPORT-TASK][GenerateAvCommon] Export failed with delegate error : 1
Storage location connect error, export path: %s, error type: %lld,
  error code: %lld, error sub code: %lld      ; 0x2717 / 0x2706
```

Đường đi: `VECreator!0x4636500` = `TaskGenerateAvCommon<...>::internalResult`
đọc `[rcx+0x30]` (delegate error), set `[rcx+8]=1`, `[rcx+0x10]=0x2717`,
`[rcx+0x14]=0x2706`; log tại `0x46365a2`; `Storage location connect error` tại
`0x46090fc` (`StagePostCompile::processStorageDiskError`).

Đã kiểm tra và loại trừ:

- Không phải subtitle task: tắt tạo subtitle task vẫn fail ở video task.
- Không phải đường dẫn đích (chuỗi `.../EDIT/1107 (2)(N)` không có extension chỉ
  là base name của batch).
- Không phải disk/bus type: `GetDriveTypeByBus::IOCTL_STORAGE_QUERY_PROPERTY
  Error` cũng xuất hiện trong lần chạy thành công.
- Không phải commerce: body request giống hệt nhau ở cả 2 trường hợp
  (`{"extra":{...},"need_credits":false,"query_list":[{"resource_id":"get_all",
  "resource_type":"normal_func"}]}`).

So sánh tham số export ON vs OFF tại delegate call (`0x463b341`, dump
`[rsi+0x30]+0x90`): khác biệt không-phải-pointer duy nhất là `+0x60` =
`0x41` (ON) vs `0x34` (OFF). Ép `+0x60 = 0x34` → app crash, không phải cờ
"cho phép". `start` = `VECreator+0x6b63300` là VMProtect (rác khi disasm) →
quyết định nằm sau VM, **không patch tĩnh**. Kết luận: xuất 2 lượt.

## 30. `pefile.PE` giữ mmap → `os.replace` ném `PermissionError` dù app đã tắt

`pefile.PE(path)` mmap file và giữ handle. Nếu còn object sống khi
`os.replace(tmp, path)`: `[WinError 5] Access is denied`; `open(path,'wb')` thì
`OSError 22` và để lại file **0 byte**. Triệu chứng giống hệt "CapCut còn chạy",
nên dễ đi sai hướng (kill app, retry, vẫn fail).

Đúng thứ tự:

1. `pe = pefile.PE(path, fast_load=True)` → lấy `sections` + `pe.__data__`.
2. `pe.close(); del pe`.
3. Ghi `<file>.new` (flush + `os.fsync`), rồi `os.replace`.
4. `os.replace` fail vẫn còn đường lùi `shutil.copyfile` (copy được cả khi file
   đang bị map), sau đó `os.remove(tmp)`.

`templates/cc_patch.py` đã làm đúng; script tự viết thì phải copy nguyên tắc này.

## 31. Dialog Export: cuộn không đối xứng, và nút Export disable im lặng

Toạ độ (dialog 720×663, gốc trên-trái, tại scroll **top**): Video `(367,194)`,
Audio `(367,261)`, Export GIF `(361,355)`, Captions `(361,446)` (phải cuộn
xuống mới thấy), nút Export `(598,635)`.

Bẫy:

- `+120×15` (xuống) rồi `-120×12` (lên) **không** quay về cùng offset. Click
  `(367,194)` ở vị trí sai trúng "Color space" → tưởng đã tick Video nhưng
  thực ra không. Luôn cuộn **lên hết** (`+120×30`) rồi đọc pixel checkbox
  (teal) trước khi click.
- Bỏ tick cả Video và Captions ⇒ không còn output ⇒ nút Export **disable**.
  Click vào không có log, không có file, không có dialog lỗi → rất dễ bị đọc
  thành "export fail". Kiểm tra trạng thái checkbox trước khi kết luận.
- Khi export chạy, dialog co lại (720×663 → 720×443). Dialog còn nguyên 663 sau
  khi bấm Export = job không hề start.
- **Sau khi export xong, chính cửa sổ đó biến thành trang Share** ("Video is saved
  to your desktop or laptop…", nút TikTok/YouTube/Share/Close) nhưng **title vẫn
  là `Export-<tên draft>`**. Matcher kiểu `title.lower().startswith("export")`
  sẽ bắt nhầm trang này và click "Export" vào chỗ trống. Trước khi mở lượt export
  tiếp theo: đóng trang Share (nút `Close` ở góc dưới-phải, toạ độ tương đối
  `(dw-62, dh-26)`), rồi mới bấm Export trên title bar.
- Nút Export nằm sát đáy dialog: `y = dh - 28` (không phải hằng số 635) — dialog
  đổi chiều cao theo trạng thái checkbox (663 / 633 / 443).
- Chụp ảnh dialog: `ImageGrab.grab(bbox=dialog rect)` với `SetForegroundWindow`
  trước; `PrintWindow` trả đen với Qt/OpenGL.

## 32. Đọc log message của CapCut: địa chỉ thật nằm ở `[rsp]`, không phải hook site

Log message nằm trong string pool bị obfuscate, **không có xref RIP-relative**
trong file → không tìm được code bằng cách scan string. Cách đúng: hook logger
`VECreator!0x7ec4e28` (gián tiếp qua con trỏ tại `0x7ec4e28`), rồi
`rsp.readPointer()` chính là **return address thật** của hàm đã gọi log.

Tham số: `r9` + `[rsp+0x28]`, `[rsp+0x30]`, ...; 2 tham số đầu là con trỏ
format-file và số line. Đọc chuỗi bằng `readCString` trên từng tham số để lấy
tên hàm / đường dẫn / message — đây là cách nhanh nhất để map một hành vi UI về
đúng hàm mà không cần disasm 130 MB `.text`.

Script mẫu: `templates/probe_strings.py` (env `PROBE_KEYS`, `PROBE_NARGS`,
`PROBE_HOOKS`, `PROBE_FORCE`).


## 33. Effect "lúc có lúc không": path tuyệt đối trong draft, `_tmp` là ZIP

Draft **không** chứa hiệu ứng. `materials.video_effects[]` / `materials.effects[]`
chỉ có `effect_id` + `path` **tuyệt đối** trỏ vào
`C:/Users/<u>/AppData/Local/CapCut/User Data/Cache/effect/<effect_id>/<md5>`.
`<md5>` là thư mục đã giải nén; gói gốc là `<md5>_tmp` — **ZIP thật**
(`50 4b 03 04`), giải nén 1:1 (BW Array: 48 entry ↔ 48 file, 0 lệch).

Đừng chẩn đoán bằng "chắc app chưa load kịp" rồi bỏ qua. Đo trên máy này:

- `effect_audit.py --scan`: 72 effect ref → 65 ok, 1 repairable, 2 partial, 4 gone.
  Tức có project **mất effect vĩnh viễn** vì thư mục chưa từng được giải nén
  (`LONGPHATPHAPP`/Pink Bokeh Dust chỉ có `_tmp`), hoặc chỉ còn `_tmp_dtm.<n>`
  57 KB (tải dở), hoặc không có gì.
- Cùng draft `1107 (2)`, `draft_content.json` **giống nhau từng byte** giữa 2 lần
  export, mà 6 lần export cho 4 lần `SATAVG≈1.1` (BW Array ăn) và 2 lần
  `SATAVG≈17.9` (mất), lệch nhau đúng lúc app ghi lại `<md5>_tmp` (revalidate
  gói): `1107 (2)(8)` 04:24:48 mất → 04:26:57-58 ghi `_tmp` → `(10)` 04:30:56 ăn;
  `capt1` 05:14:46 mất → 05:17:54 ghi `_tmp` → `capt2` 05:18:05 ăn.
- Không có frame nào lưng chừng: hoặc cả 26 giây có, hoặc cả 26 giây không →
  quyết định **một lần** lúc dựng render graph (`VideoEffectPathCorrector`,
  `TemplateEffectPathFetcher`), không phải lỗi từng frame và không phải lỗi
  timeline.

Nghiệm thu: **không** dùng "file xuất ra thành công" (cả 6 lần đều thành công).
Dùng `effect_audit.py --check-video <mp4> --expect desat` (`signalstats` →
`SATAVG`, exit 3 khi sai). Đừng bao giờ kết luận effect còn/hỏng bằng mắt trên
frame đã resize.

Sửa: `--repair` (giải nén `_tmp` qua `.xtmp` + `os.replace`), `--repath` (draft
copy từ máy khác thì `path` vẫn trỏ profile cũ → effect chết dù gói có sẵn).
Chi tiết: `references/effects.md`.

## 34. "Đã tải hết hiệu ứng" ≠ card hết xoay (3 hệ thống khác nhau)

Triệu chứng: `Cache\effect\` có 282 gói đã giải nén, bấm effect lên timeline
render ngay, nhưng lưới `Effects` / `Transitions` vẫn xoay vòng ở từng ô.

Ba thứ tách biệt:

| | vị trí | tải khi |
|---|---|---|
| gói effect (shader/Lua/scene) | `Cache\effect\<effect_id>\<md5>\` | bấm card |
| ảnh bìa card (webp **động**) | `Cache\image\` | cuộn tới card |
| catalog (card + URL cover) | `Cache\ressdk_db\<hash>\rp.db` | mở panel / phân trang |

Bằng chứng đo được (2026-11-08, build 9.7.1.4203):

- Gói `BW Array` giải nén 48 file, **0 file ảnh**; `config.json` không có field
  cover/thumb → ảnh bìa **không** nằm trong gói effect.
- `ressdk_db` = 5 DB, ~911 MB, 46 bảng, **chỉ `http_cache` có row**
  (304/615/163/445/238). 527 trang × 50 card = 26.350 card, 7.003 effect unique.
- `md5` trong JSON là md5 **gói tải về**, **không** phải tên file ảnh; khớp
  `effect_id`/`md5` trong `Cache\image` = **0/7003** → không đặt trước ảnh bìa được.
- 120 card mẫu: ảnh động median **361 KB** (max 2.448 KB), poster `static_img`
  median **7 KB**. 50 card ảnh động ≈ **18,5 MB**.
- Tuần tự, cache lạnh, 20 card: 7,4 s (poster) / 33,6 s (động) → 1 trang 50 card
  ≈ 18 s / 84 s. Cùng 24 card, 24 thread: **373 ms** → trần là hàng đợi, không phải
  băng thông.
- Cùng 1 URL đo 2 lần: 138 ms và **21.900 ms** → mạng VN → CDN SG chập chờn, kèm retry.
- `x-expires` = 1822229030 (**2027-09-29**) → không phải catalog hết hạn.

Đừng đi sai đường:

- Đừng patch thêm gì cho panel. 26 patch không chạm `ressdk_db`/`Cache\image`.
- Đừng xoá `Cache\ressdk_db` (~911 MB) cho "nhẹ" — mất catalog, tải lại 527 trang.
- Đừng xoá `Cache\image` — mất 1.042 ảnh bìa, xoay lại từ đầu.
- Đừng chặn `*.ibyteimg.com` — panel trắng ảnh, tệ hơn xoay.
- Đừng chờ có cờ "dùng poster tĩnh": `static_img` có trong JSON nhưng client luôn
  chọn `small`; đổi được là phải hook Qt image loader, ngoài phạm vi static patch.

Trả lời user: card xoay là mạng + CDN, **không** ảnh hưởng clip trên timeline
(preview đúng → export đúng). Gói đã có thì bấm là lên ngay.
Chi tiết + lệnh kiểm tra: `references/catalog.md`.

## 35. Sửa URL ảnh bìa của panel → chết ở chữ ký CDN (0/40)

Ý tưởng nghe rất gọn: `cover_url.small` (webp động, median 254 KB) và
`cover_url.static_img` (poster, median 12,7 KB) chia sẻ **cùng object key**, chỉ khác
`.awebp`/`.webp` và một tham số. Vậy chỉ cần hook `QQuickPixmap::load` để sửa
chuỗi là xong — nghe đúng, làm thì hỏng.

Bảy phép thử thật trên cặp URL của cùng một effect:

| URL | kết quả |
|---|---|
| `static_img` nguyên bản | 200, 27.924 B |
| `small` nguyên bản | 200, 914.382 B |
| `small` bỏ `&x-signature=` | **403** |
| `small` đổi `.awebp`→`.webp`, giữ chữ ký của `small` | **403**, 0/40 mẫu |
| `static` bỏ chữ ký | **403** |
| template của `small` + chữ ký của `static` | 200, 27.924 B |
| key trần (bỏ `~tplv-...`) + chữ ký | **403** |

Ba điều học được:

1. Không được bỏ chữ ký (Volcengine TOS từ chối unsigned).
2. **Chữ ký ký trên URL đầy đủ**, không phải trên key — sửa một ký tự là 403.
   Đây là dòng đóng hồ sơ: rewrite mù **không thể**.
3. Chữ ký chỉ hợp lệ khi đi kèm đúng template đã ký → muốn poster phải **tra catalog**.

Vì sao dừng dù biết đường: stub phải đọc `ressdk_db\*\rp.db` (SQLite ~911 MB,
**WAL đang mở, có writer**) ngay trong process CapCut → lock contention, mang theo
engine SQLite vào section mới, crash trong image loader = treo cả app. Đó là
**subsystem có state**, không phải patch tĩnh — trái luật cứng số 1 của skill.

**Đừng thử lại.** Ghi ở đây để lần sau khỏi mất 40 phút đo CDN.

Bẫy đo lường kèm theo: HEAD bị một số node CDN trả **405 Method Not Allowed**
dù GET vẫn 200. Khi đo kích thước ảnh bìa, dùng GET hoặc HEAD rồi fallback GET;
đừng kết luận "ảnh không tồn tại" từ 405.

Chi tiết: `references/catalog.md` mục 7b.

## 36. `Network error` trong panel KHÔNG phải lỗi mạng — là `ret 2009/2010` vì thiếu token

Triệu chứng người dùng báo: panel Effects hiện **"Network error. Try again
later."**, timeline kẹt `Downloading effect...`. Kết luận vội: "mạng yếu" hoặc
"bản crack hỏng". Cả hai đều sai.

Đo thật bằng POST + JSON body (GET cùng path trả 404/TLB):

```
POST api-heycan-pc-sg.capcut.com/artist/v1/panel/get_panel_info
  -> HTTP 200 trong 329 ms, body {"ret":"2009","errmsg":"get categories error"}
POST .../effect/get_resources_by_category_id
  -> HTTP 200 trong 271 ms, body {"ret":"2010",...}
```

**200 trong 329 ms không phải timeout.** Server nhận request, trả lời, và từ
chối ở tầng nghiệp vụ vì thân request thiếu danh tính. TLS vẫn `TLSv1.3`,
DNS 57–260 ms.

Bẫy suy luận để tránh:

1. **"200 là thành công"** — sai. CapCut trả HTTP 200 cho cả response lỗi;
   phải đọc `ret` trong JSON. `ret != "0"` là lỗi.
2. **"Gọi GET để xem endpoint có sống không"** — sai. Endpoint này chỉ nhận
   POST; GET trả `404 page not found` khiến ta tưởng server chết.
3. **"Patch `isLogin -> true` là đã đăng nhập"** — sai. Nó chỉ đổi biến QML
   để vẽ UI. Không tạo token, không `user_id`, không `session_id`. Server đọc
   thân request, không đọc biến QML.
4. **"Đi tìm link tải trong `download_info.url`"** — sai. 96.235 effect chỉ có
   **562** có url, và tất cả là `effect_type: 5` = material video TikTok. 95.673
   còn lại `{"url":"","format":""}`, kể cả gói miễn phí.
5. **"Sửa `is_vip` trong `business_info.json_str`"** — sai. Có `sign` đi kèm,
   server ký trên `json_str`. Sửa json mà không có sign mới = vô dụng.

### Đừng thử patch vào vùng `.vmp2`

Hàm dựng request `panel_info` nằm trong `.vmp2` (**VMProtect, 11 MB**). Ba xref tới
chuỗi endpoint ở RVA `0xcbedc7`, `0xcbff17`, `0x10e7e6b` — **không cái nào có
`RUNTIME_FUNCTION` trong `.pdata`**, tức không có unwind info. Patch vào là crash
không debug được, không stack trace.

### Đừng chặn host bằng hosts file

`api-heycan-pc-sg.capcut.com` vừa phục vụ `panel_info` **vừa phục vụ tải gói
effect**. Chặn host là mất luôn khả năng tải gói mới — hỏng nặng hơn.

### Cách kiểm tra đúng: đếm gói đã giải nén, đừng tin panel

Chạy khi bị báo "effect không dùng được":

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
print('render được:', ok)
```

Đo trên máy build: **289 giải nén / 281 có Link hợp lệ**, trong đó **121 gói VIP
thật** (`business_info.is_vip = true`). Nếu patch hỏng thì con số VIP phải là 0.

### Kẹt `Downloading effect...` — cách chữa thật

Tìm `Cache\effect\<id>\` chỉ chứa `<md5>_tmp_dtm.<số>` (file tải dở), **xoá cả
thư mục**. Đo được 2 cái: `7571426366906813749` (0,05 MB) và
`7667911177824931090` (3,53 MB). Bấm lại sẽ tải mới từ đầu.

Chi tiết đầy đủ: `references/catalog.md` mục 8b.


## 37. "Bấm layer rồi Delete không ăn" — modal `Create duplicate frames for transition`

Triệu chứng: chọn layer/transition trên timeline, bấm Delete, không có gì xảy ra.
Không log, `draft_content.json` không đổi.

Thực tế phím Delete **có** tới app. Nó mở modal:

```
Create duplicate frames for transition
Clips are too short for a transition. Create duplicate frames to add transition
and maintain the original length of clips.
[ ] Don't remind me again before exiting editing        [OK]
```

Modal này chặn mọi thao tác tiếp theo tới khi bấm OK. Modal mở chồng lên editor nên
nếu người dùng không thấy, cảm giác đúng là "Delete chết".

Nguyên nhân gốc: transition đặt ở junction mà clip sau bắt đầu từ `source start = 0`
→ không có handle frame trước cut. Đo trên `1107 (2)`: transition `Autumn Leaves`
3,7 s; segment sau `source_timerange = {start: 0, duration: 4,81 s}`, speed 0,7 →
thiếu đúng 3,7 s handle.

Xử lý: tick "Don't remind me again" + OK (lưu theo user, một lần), rồi Delete lại là
ăn. Hoặc xoá transition / giảm duration ≤ handle có thật.

Bẫy khi verify: gửi key bằng `SendKeys` (global, cần app ở foreground), **không**
`PostMessage` `WM_KEYDOWN` vào HWND top-level — Qt bỏ qua. Và luôn chụp màn hình
ngay sau khi gửi, đừng kết luận từ việc "không thấy file đổi".

## 38. Clear cache xoá sạch gói effect của MỌI draft (mất im lặng)

Đo thật 2026-11-08: `Cache\effect` **365 thư mục / 596,3 MB → 29 / 97,6 MB** sau một
lần dọn cache. 70/72 tham chiếu effect trong 12 draft trỏ vào gói không còn tồn tại;
effect **biến mất im lặng** khi render, không hộp thoại (xem `effects.md`).

Luật vận hành: đừng bấm Clear cache trong Settings. Dọn có chọn lọc `SmartCrop`,
`program`, `prerender`, `segmentPrerenderCache`, `frameThumbnail`. **Không** dọn
`effect`, `ressdk_db`, `artistEffect`.

Quy trình phục hồi: `effect_audit.py --scan` → danh sách `gone` → `cc_effect_fetch.py
--id <effect_id>` cho từng cái. Đo thật: 16 `effect_id` mất, fetch lại được **8**;
8 cái còn lại là effect đời cũ (id `7395*`, `7399*`, `7570*`, `7571*`, `7576*`,
`7616*`, `7629*`, `7672*`) **không còn trong catalog** — `http_cache` 0 row, hoặc có
row nhưng `common_attr.item_urls: []` và `md5: null`. Không cứu được bằng bất kỳ
request nào (search/detail đều 404 hoặc `ret 1000`). Nói thẳng với user.

Đo lại lần hai trên timeline: trong 8 id mất, **6 gói** thật sự còn được
`draft_content.json` trỏ tới (rải trên 4 draft `1031`, `KINH TE HAN`, `TAMLYKR`,
`LONGPHATPHAPP`); 2 id còn lại (`7576895689188330753`, `7616230442911436050`) chỉ
nằm trong `key_value.json`, timeline không tham chiếu → không ảnh hưởng render.
`LONGPHATPHAPP` còn 1 entry path `##_material_placeholder_…_##` (effect thêm vào
khi gói chưa tải xong) — cũng là mất, không có id để fetch.

## 39. `pc_push.dll` là hard dependency — đừng rename

Thử tắt phone-home bằng cách đổi đuôi (đo trên 9.7.1.4203, portable):

| file | rename `.disabled` | kết quả |
|---|---|---|
| `parfait_crash_handler.exe` | được | app lên bình thường |
| `VECrashHandler.exe` | được | app lên bình thường |
| `push_detect.exe` | được | app lên bình thường |
| `pc_push.dll` | **KHÔNG** | app thoát ngay, không cửa sổ, không event log |

Tắt cả 4 cùng lúc cũng làm app chết → thủ phạm là `pc_push.dll`.
Kết luận: chỉ disable 3 file đầu; giữ `pc_push.dll`. Đã disable trên máy build:
`parfait_crash_handler.exe`, `VECrashHandler.exe`, `push_detect.exe`
(+ 4 file updater/detector cũ).

## 40. `item_urls[0]` có thể là ảnh preview, không phải ZIP

Batch `cc_effect_fetch --all` báo `unzip_fail: File is not a zip file` cho 28 id
`7340086*`. Kiểm tra thật: URL trả `Content-Type: image/jpeg`, magic
`ff d8 ff e0`, kích thước 1920×1920, ~1 MB.

Đây **không phải gói hỏng** — catalog để `item_urls[0]` trỏ vào preview cho
những effect dạng ảnh. Tool đã sửa: nhận diện JPEG/PNG/WEBP và in
`IMG <id> image_skip(...)`, không tạo thư mục, không tính là FAIL.
Magic lạ khác → `not_zip(magic ...)` để còn điều tra.

## 41. Clear cache lần 2 — mất 4.754 gói vừa tải (bài học backup)

2026-11-08 15:56: sau khi export xong, `Cache\effect` bị dọn từ **1.591 gói**
xuống **12 thư mục / 89 MB**; `Cache\image` và `Cache\heycan` cũng bị dọn cùng
lúc. `ressdk_db` (và 1.784 row `http_cache`) **không** bị đụng — nên catalog
vẫn còn, chỉ mất file đã tải.

Dấu hiệu nhận biết: mtime của `effect`, `image`, `heycan` trùng nhau trong 1–2
phút, trong khi `ressdk_db` giữ mtime cũ. Không có file trong Recycle Bin
(app xoá thẳng).

Chi phí: 4.754 gói ≈ 2,1 GB ≈ 23 phút tải lại. Vì vậy **luôn mirror ra ngoài**
sau khi tải xong:

```powershell
D:\python\python.exe <skill>\templates\cc_effect_backup.py --backup
D:\python\python.exe <skill>\templates\cc_effect_backup.py --status   # so cache vs backup
D:\python\python.exe <skill>\templates\cc_effect_backup.py --restore  # sau khi bị dọn
```

Mặc định mirror `D:\manixmuse\capcut_effect_backup`, robocopy `/E /XO` nên chạy
lại chỉ copy phần mới. Quy tắc: **không bấm Clear cache** trong Settings; nếu
buộc phải dọn thì dọn `SmartCrop`, `program`, `prerender`, `frameThumbnail`,
tuyệt đối không dọn `effect` / `image` / `ressdk_db`.

## 42. Caption "Identify filler words" — gate nằm ở setter, getter dùng chung 121 chỗ

Toggle này **không** đi qua `VipManager::isVipFeature` (patch 12), nên 25 patch
đầu vẫn hiện popup "You're using a Pro feature". Đường thật:

```
QML property dispatcher 0x1d3ca37
  -> setter 0x1f71c10 (rcx=this, dl=bool)
       0x1f71d0c  al = feature_flag(obj+0x101)          ; 0 -> bỏ dialog
       0x1f71d12  singleton -> vtable[+0x60](1) -> bl   ; bl != 0 -> bỏ dialog
       0x1f71d38  call 0x186e7ad00 -> rcx
       0x1f71d40  call 0x1817cfa40                      ; byte [rcx+0x60] = cờ khoá
       0x1f71d45  test al,al ; je 0x1f7207f             ; al==0 -> bỏ dialog
       0x1f72034  call 0x181d1b460                      ; hiện dialog (56 caller)
```

Bẫy: `0x1817cfa40` chỉ là getter `movzx eax,[rcx+0x60]; ret` nhưng có **121
caller**. Patch thân hàm là đổi hành vi toàn bộ các tính năng khác. Đúng phải
patch **call site** `0x1f71d40` → `31 C0 90 90 90` (xor eax,eax; nop), để
`je` luôn nhảy qua dialog.

Sau patch: switch vẫn ghi `[this+0x40]=1` và emit Qt signal index 6
(`0x1d76570` = thunk `QMetaObject::activate`). Tức là **UI thật**, không phải
nút giả.

**Nhưng đừng hứa là tính năng đã chạy**: nhận diện filler nằm ở pipeline caption
(`/lv/v1/audio_subtitle/submit`, `/query`, `/process_subtitle`,
`TranscriptRecognize::handleFillerResultDirectly`) và còn cờ cấu hình từ xa
`filler_word_using_matrix.enable`. Muốn khẳng định phải Generate 2 lượt
(bật/tắt) trên cùng clip có từ đệm rồi so dấu trên transcript. Xem thêm
`SKILL.md` mục 1 (patch 26).

## 43. Popup "CapCut Pro — first month" lúc mở app — KHÔNG tắt được bằng patch tĩnh

Popup splash (`commerce_splash_modal`, 356×486, nút *Purchase*) hiện lúc mở
app, **thỉnh thoảng** mới thấy. Đã đo đủ để kết luận: đừng thử lại.

### Nó là gì

```
lynx_config.json:
  "image_lynx_videocutpc_modal":
    "videofusion://main/lynx?channel=image_lynx_videocutpc_modal
     &bundle=pages/commerce_splash_modal/template.js&&window_width=356&&window_height=486"

VECreator.dll strings:
  commerce_splash_modal
  cc_free_trial.enable_splash_dialog
  splash_screen_config.banners
  splash_screen_test_config.{allow_popup,max_popup_times,popup_time_interval}
  splash_screen_{popup_times,last_popup_time}
  [StartUpFeatureIntroDialogModel] splash popup requested
```

Template lynx được **tải từ CDN** (`sf-fe.capcut.com/obj/capcut-static-sg/...`),
không phải file tĩnh trong cây cài → sửa file vô nghĩa.

### Vì sao không tắt được

| hướng | kết quả đo |
|---|---|
| Sửa `MMKV\settings_json`: `max_popup_times:5` → `0` (26 chỗ, cùng độ dài) | app **ghi đè lại `5`** sau mỗi lần mở (3 lần mở → 3 bản mới) |
| Sửa `allow_popup:true` → `null` và `enable_splash_dialog:true` → `null` (52 chỗ, 4B→4B) | app **ghi đè lại `true`** — 3 lần mở sinh 3 entry mới |
| Patch DLL | gate nằm trong **VMProtect** (`.vmp0/.vmp1/.vmp2`) |
| Chặn hosts | ăn nhưng **mất luôn CDN tải gói effect** (xem #44) |

Chi tiết patch DLL: `StartUpFeatureIntroDialogModel` VA `0x18d13d540` **có đúng
1 xref** `0x184eaa93e`, nhưng disasm cho thấy đó là **thunk `strcmp` dùng chung**
(so class-name cho RTTI). Patch chỗ đó = phá RTTI toàn app. Ba chuỗi còn lại
(`splash popup requested`, `cc_free_trial.enable_splash_dialog`,
`ReportGlobalLynxPopupEvent close commerce_splash_modal`) có **0 xref** — nằm
trong vùng virtualize.

Kết luận: `SplashScreenConfig` là **server-controlled** (Gecko/abtest). Sửa local
bị đồng bộ đè mỗi lần start.

### Cái làm nó "thỉnh thoảng" — throttle của server

```json
"splash_screen_test_config": {"allow_popup": true, "max_popup_times": 5,
                              "popup_time_interval": 5}
```

Tối đa **5 lần**, cách nhau **5 đơn vị**, sau đó tự im. Đây cũng là cách duy
nhất "tắt" nó: để nó hết quota.

### Bẫy phụ: `settings_json` là MMKV, sửa byte rất dễ hỏng

File 16 MB, header `d4 ed 4d 00`, **một key duy nhất** `key_settings_json`, value
là JSON blob 636 KB / 917 khoá. Blob đó **hiện diện 26–28 lần** trong file (MMKV
ghi append). Sửa chuỗi **khác độ dài** (`true`→`false`) là lệch con trỏ → hỏng
store. Chỉ sửa được khi độ dài không đổi (`5`→`0`, `true`→`null`).
Backup: `capcut_backup_localappdata\mmkv\settings_json.bak_*`.

## 44. Tải gói effect mới VẪN hoạt động sau toàn bộ patch (đo 2026-11-11)

Nhầm tưởng dễ mắc: "panel_info trả 2009 → chắc không tải được gói". Sai — hai
host khác nhau:

| host | phục vụ | trạng thái |
|---|---|---|
| `api-heycan-pc-sg.capcut.com` `/artist/v1/panel/get_panel_info` | danh mục panel | `ret 2009` khi không token — nhưng **catalog đã nằm trong `rp.db`**, đọc local |
| `p16-heycan-img-sign-sg.ibyteimg.com` (CDN) | **file gói** (`item_urls`) | **200 OK, md5 khớp, không cần token** |

Đo thật: catalog **24.081 effect** (tăng từ 20.316 → app vẫn cập nhật `rp.db`),
đĩa 249 gói → tải thử 3 gói chưa có → **cả 3 `ok`**, đĩa thành 252.

Hệ quả: **đừng chặn hosts để diệt popup Pro** — mất luôn CDN, không tải được gói.
