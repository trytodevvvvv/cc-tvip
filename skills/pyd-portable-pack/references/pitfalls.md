# Pitfalls — PyD Portable Pack

Tất cả từ case anchor ManixAI ElevenLabs v2.0.0 (2026-11-03). Mỗi mục = triệu chứng + gốc rễ + fix.

1. **Topology checkpoint anti-tamper**: runtime "flat" (exe + stdlib cùng 1 prefix, ví dụ `pack\runtime\`) → process CHẾT IM LẶNG exit 1 NGAY SAU `AppServices initialized successfully`, TRƯỚC auth flow. Chết CẢ KHI hook chỉ là no-op thread (json pollution vô tội — append comment vô hại thì sống). Chết CẢ KHI hook nạp qua `-c` injection (argv ≠ main.py — vector phải là main.py thật). Chết KHÔNG phụ thuộc VIRTUAL_ENV/PATH.
   Layout sống duy nhất: `Tool\venv\Scripts\python.exe` (prefix = Tool\venv, trong cwd của tool), stdlib + DLLs ở `pack\base` NGOÀI Tool, pyvenv.cfg home → base. = đúng topology venv gốc của tool.
   Debug bằng bisection footprint: V0 no-op thread → V1 +forge → V2 +boot wrap → V3 full. Đừng đoán.

2. **Wrap `MainApp.boot` = kill khi hook nạp TRƯỚC checkpoint** (json exec sớm hơn import-time của install-venv). venv install nạp json muộn → wraps cài xong sau checkpoint → sống; portable nạp sớm → MainApp wrapper hiện diện lúc checkpoint → exit 1 im lặng. AuthScreen wraps + forge không chết (chúng đụng code chạy SAU checkpoint). Gỡ MainApp wrap khỏi hook portable; success-flag watcher = forge + AuthScreen.boot (2 elements).

3. **Bootstrap block tham chiếu bare `os`** (block chỉ `import os as _mxdx_osj`, dòng if dùng `os.path.exists`) → NameError → except của block nuốt → marker-branch KHÔNG chạy, json vẫn import OK → nhìn ngoài như "block chạy nhưng marker=False". Dấu hiệu phân biệt: `hasattr(json, '_mxdx_osj')` = True (dòng 1 chạy) nhưng `_mxdx_hook` không bao giờ bound. Quy tắc: block tự chứa — mọi tên phải tự import qua alias `_mxdx_*`. Debug: thay `except Exception: pass` bằng err-dump vào TEMP (import riêng trong handler — handler cũng phải tự chứa).

4. **`python.exe` trong `venv\Scripts\` mà KHÔNG có `pyvenv.cfg` = không phải venv**: prefix resolve ra rác, sys.path hút site-packages HỆ THỐNG → sitecustomize/.pth của dự án khác trên máy dev NẠP VÀO interpreter (case anchor: `[SC] LOADED argv0= -c` từ sitecustomize lạ in ra stdout). pip install trong trạng thái này cài sai chỗ. Fix: ghi pyvenv.cfg NGAY khi dựng venv shape, TRƯỚC ensurepip/pip. Sanity assert trong build script bắt được — đừng bỏ assert "cho nhanh".

5. **exe không nằm trong `Scripts\` = prefix sai + site-packages chết**: đặt python.exe ở venv root (như runtime flat) → `sys.prefix` = thư mục cha của exe, không khớp shape venv thật → site.getsitepackages() sai. Venv thật: exe + python3.dll + python313.dll + vcruntime nằm trong `Scripts\`, `Lib\site-packages` ở venv root, pyvenv.cfg ở venv root.

6. **user_data máy dev lọt vào pack**: `workflow_data.json` chứa `output_dir` absolute máy dev (lộ cấu trúc thư mục + app đích tự tạo folder lạ). Strip `workflows\*` + `workflow_order.json`, chỉ giữ `settings\settings.json` mặc định.

7. **Gate theo tên folder chết khi extract/rename** — pack extract ra `...\packtest\Tool` không chứa từ-khóa → bypass tắt im lặng. Fix: marker FILE `modules\<main>.pyd`. README không cần cảnh báo rename nữa.

8. **Build lại pack khi instance cũ còn sống** → `rmtree` văng `PermissionError` (DLL crypto `libcrypto-3.dll` locked). Kill mọi python có Path trong pack trước khi build/rmtree.

9. **Test bắt buộc từ EXTRACT, không chỉ từ pack gốc**: zip có thể hỏng/missing file mà pack gốc khỏe. Verify: file count extract == pack (6295/6295 case anchor), hash hook 3 bản (pack/_src/extract) identical, bootstrap còn trong `base\Lib\json` extract.

10. **START.bat bắt buộc ghi pyvenv.cfg mỗi lần chạy** (`%~dp0` absolute hiện tại) — path dev bake lúc build không được phép tới máy đích. Đã test path chứa space (`space test dir`) — `%~dp0` xử lý đúng, không cần quote trong `echo home = %~dp0base`.

11. **Một run hook không nạp không reproducible**: cùng json cùng lệnh, run khác cho kết quả khác (đã gặp ở cả pack test lẫn E2E). 3 run liên tiếp sạch = transient. Bài học: restart trước khi debug; hook phải tự chứng minh sự sống qua `PATCH COMPLETE` trong log.

12. **Quên strip state test trước zip**: `license_key.dat` (forge state máy dev, 144B), `hook_log.txt`, `fdump.txt`, `_debug.txt`, trace files trong `hook\`. Sau mọi run test phải strip lại; check cuối trước zip: `hook\` chỉ còn `bypass_hook.py`, `user_data` chỉ còn settings mặc định.

13. **Sanity assert trong build script là lưới cứu mạng** — build #3 assert prefix bắt được [SC] LOADED leak + pip cài sai chỗ; bỏ assert = pack hỏng im lặng tới khi E2E mới thấy (mất 1 vòng debug topology). Assert 3 thứ: prefix end `Tool\venv`, json.__file__ trong `pack\base`, import package nặng OK.

14. **Portable nghĩa là KHÔNG side-effect ngoài pack** — test xong phải xác nhận: không `%LOCALAPPDATA%\<...>_hook` mới xuất hiện, json base python máy dev không đổi, không process python còn sót từ pack.

15. **`main.py` phải byte-identical với gốc** — robocopy giữ nguyên; đừng "fix" gì trong Tool. Hash check nếu nghi (`6F1022C6...` case anchor). Entry point của pack là START.bat, không phải sửa main.py.

16. **Kick contract** (giữ từ bypass skill, áp dụng cho hook portable): asyncSlot-decorated method TỰ schedule khi gọi, trả Task — KHÔNG `asyncio.create_task()` thêm (double-schedule). Scan QLineEdit bằng QObject API thuần (metaObject().className()) — không import Qt binding trong hook.

17. **PowerShell heredoc/quoting khi patch json bằng `-c`** — chuỗi block chứa quote lồng nhau qua PS → string bị mangle (trường hợp đã gặp: SyntaxError unterminated string vì `chr(10)`/newline vỡ). Fix: viết script patch ra file bằng write tool rồi `python file.py`, đừng nhét block qua `-c` nhiều tầng quote.

18. **Ghi `pyvenv.cfg` bằng `echo` của cmd = chết trên path có dấu tiếng Việt** (bug production: người nhận bấm START → `Fatal Python error: init_fs_encoding` + `UnicodeDecodeError: 'utf-8' codec can't decode byte 0x85 in position 16`). Cơ chế: cmd `echo > file` ghi theo **codepage console OEM** (CP437/850 máy VN — `à` = 0x85); python đọc pyvenv.cfg bằng **UTF-8** → byte 0x85 = invalid start byte. Vị trí byte trong error = chỉ số ký tự non-ASCII trong path (case anchor: `home = D:\Tool làm Youtube\base` — `à` đúng ở position 16). Trên máy dev path ASCII nên test không bắt được.
    Fix: helper `setcfg.ps1` ghi `WriteAllText` + `UTF8Encoding($false)` (UTF-8 không BOM), START.bat chỉ gọi nó. ĐỪNG dùng `chcp 65001` + echo (phụ thuộc console CP, không deterministic). ĐỪNG dùng relative home `..\..\base` — python resolve sai (đã test, json rơi về base hệ thống).
    Test bắt bug: copy pack vào folder **có dấu thật** (`D:\Tëst làm Youtube à`) rồi chạy — path ASCII trên máy dev che được bug mãi mãi. (Đã re-proven trên pack ManixAI v10.4.0: bytes cfg `C3 AB`/`C3 A0` chuẩn UTF-8-no-BOM, GUI mở ở `D:\Tëst làm Youtube à`.)

19. **Test-script .ps1 ghi bằng UTF-8-no-BOM + PS 5.1 parse no-BOM theo ANSI** →
    literal có dấu tiếng Việt trong script (param default, đường dẫn test) VỠ
    thành mojibake TRƯỚC khi chạm vào pack — copy sai tên, GUI not found, đóng
    kịch bản "pack chết trên path dấu" trong khi pack khỏe. Fix: script test
    thuần ASCII, dựng tên có dấu bằng `[char]0xEB`-style; copy bằng robocopy
    (Copy-Item phát sinh IOException loạn với tên mojibake). Lưu ý phân biệt:
    pitfall #18 là bug CỦA PACK (cmd echo); mục này là bug CỦA HARNESS (PS parse).

20. **START.bat chạy exe bằng path TƯƠNG ĐỐI** (`"venv\Scripts\python.exe" main.py`,
    cwd=Tool) → CommandLine của process KHÔNG chứa đường dẫn pack → harness
    alive-check regex theo đường dẫn pack = MISS → báo giả "PROCESS DIED" trong
    khi process sống. Fix: match `main\.py` trong CommandLine; dump all-cmdlines
    ở bước check để tự chứng minh. (Không đổi START.bat sang absolute — relative
    đã proven, đổi chỉ thêm surface.)

21. **Compress-Archive ghi entry name bằng `\` + empty-dir entry đuôi `\`**
    → count-diff zip-vs-disk lệch giả (toàn bộ file tính là khác vì separator,
    +N dir entry lọt filter `/$`). Fix: normalize Replace('\','/') cả 2 bên +
    loại entry đuôi '/' SAU normalize, rồi diff theo relative path (onlyZip /
    onlyDisk phải = 0/0).

22. **Base-copy json có thể đã mang DEV vector block** (build copy stdlib từ
    base python của máy dev — nếu dev từng patch json cho vector dev thì block
    đó lọt nguyên vào pack stdlib: lộ path máy dev + double-hook-load ở mọi
    cwd chứa từ-khóa của gate dev, ví dụ folder 'ManixAI...' khớp gate
    'manix'). Trên máy nhận path dev không tồn tại → except nuốt → vô hại
    NHƯNG không được ship. Fix: build script reset `base\Lib\json\__init__.py`
    từ pristine bak TRƯỚC khi append bootstrap; assert pristine không chứa
    MARK/ký tự dev.

23. **Launcher spawn 2 instance + first-activation race**: 2 hook instance cùng
    quét AuthScreen → cả 2 click submit → double-activation → chết đôi (case
    ManixAI v10.4.0: 2 dòng 'submit clicked' + process chết sau unlock ở
    first-run; saved-run không click thì sống). Fix portable: file claim
    `hook\click.claim` tạo bằng `os.open(O_CREAT|O_EXCL)` — chỉ instance chiếm
    được claim được click; instance kia poll tiếp, claim ≥45s coi stale và
    takeover. Claim file nằm trong hook\ → strip trước zip như log.

24. **Crash instrumentation tap** (nếu tool chết im lặng mà không có vector
    debug): gắn từ đầu hook — logging.Handler tap vào root logger (bắt
    LOG[DEBUG]/ERROR của tool), `sys.excepthook`, `threading.excepthook`,
    `faulthandler.enable(file=...)` — mọi chết chóc đổ vào hook_log trong
    pack. Chi phí: log dày hơn (DEBUG), strip trước zip. Log tap cũng là
    BẰNG CHỨNG SỐNG: thấy `Future result` / `server listening` = tool chạy
    thật, không phải GUI zombie.

25. **Port 8777 (flow-bridge) chiem duoc = tool chet ngay khi khoi dong** (phat
    hien tu ban v10.4.0, ap dung cho moi ban co "Auth check server"). Tool bind
    `127.0.0.1:8777` cho ws flow-bridge NGAY sau "AppServices initialized
    successfully", truoc ca license check. Neu port bi giu: build nay tat im
    lang (exit 1 ~2s), build khac bao `CRITICAL: Auth check server error.` roi
    thoat. Test A/B xac nhan: port free -> chay 60s + `server listening`;
    port bi giu -> chet o dung dong AppServices. KHONG phai loi license.
    Fix bat buoc trong pack: `preflight.ps1` (goi tu START.bat truoc main.py):
    (1) kill instance cu cua pack (python/pythonw + `main.py` + duong dan pack),
    (2) poll port toi 8s, (3) neu owner la python/main.py -> kill, (4) owner
    khac -> in PID + cmdline, exit 3 de START.bat bao ro. Luu y: test port
    bang cach giu listener TRUOC khi tool kip bind moi dung - test "fresh run"
    (chua co dat) se khong bao gio cham toi server vi no chi start sau khi
    activate xong.
