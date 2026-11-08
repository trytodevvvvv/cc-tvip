# Pack pitfalls — bug thật + bẫy khi đóng gói phân phối

Mỗi mục: hiện tượng → nguyên nhân → fix. Đọc trước khi dựng pack đầu tiên.

## Machine-bound parts

1. **venv không ship được** — `pyvenv.cfg` chứa `home = D:\python` absolute, launcher exe nhúng path cứng. Sang máy khác = chết ngay cả khi path trùng hợp Ngẫu nhiên (version khác → DLL hell).
   Fix: luôn robocopy `/XD venv`, venv được tạo lại bằng INSTALL.
2. **`license_key.dat` là state máy-cũ** — base64 JSON `{"d","s"}` mã hoá theo machine id. Ship đi vô nghĩa, máy đích phải tự activate lần đầu (kick loop lo).
   Fix: `/XF license_key.dat` khi copy + README giải thích first-run.
3. **Hook file nằm trong Tool dir = anti-tamper kill** — quét stray files trong Tool root/modules. Hook dev ở `D:\New folder (2)\` là vì thế.
   Fix bản dist: hook vào `%LOCALAPPDATA%\<Name>_hook\` — ngoài vùng quét, có ghi hành trình, rollback bằng rmtree.
4. **Hook hardcode workspace path** (`D:\New folder (2)\_hook_log.txt`...) — chạy trên máy khác văng exception lúc import json (bootstrap có `except: pass` nuốt → bypass IM LẶNG KHÔNG CHẠY, tool hiện Invalid license và người nhận tưởng pack hỏng).
   Fix: Phase 3 refactor + **bắt buộc Phase 6 test cô lập** — cách duy nhất bắt được dạng lỗi này.

## Orphan dependencies

5. **`pip show X` → `Required-by:` rỗng nhưng X nằm trong venv** = dep trực tiếp của app mà author quên ghi requirements. Case anchor: `capstone` + `pefile` (anti-tamper: parse PE + disasm).
6. **Grep binary không chứng minh được thiếu/thừa** — pyd obfuscated encrypt constants (warning strings cũng 0 hits). Không được kết luận "không cần" từ grep.
   Fix: mặc định include MỌI orphan. Thừa không hại, thiếu = ImportError lúc chạy trên máy đích (mà dev đã test rồi nên không bao giờ thấy).
7. **Đừng quên sub-deps khi fix requirements** — pip tự lo khi install online, nhưng ghi đủ top-level giúp `pip download` cho variant A đầy đủ.

## Installer / json patch

8. **Reinstall đè backup bằng bản đã patch** — chạy INSTALL lần 2, `shutil.copy2(json, bak)` vô tình lưu bản ĐÃ CÓ marker → mất bản original vĩnh viễn, UNINSTALL restore ra bản vẫn còn bootstrap.
   Fix: backup CHỈ khi `.mxdx.bak` chưa tồn tại + check marker trước mọi thao tác (idempotent).
9. **Patch idempotent nhưng bootstrap phải trỏ hook theo `%LOCALAPPDATA%` resolve lúc INSTALL** — đừng viết `%LOCALAPPDATA%` literal vào json (python không expand env var trong open()). install_patch.py f-string path tuyệt đối vào block.
10. **Python trong Program Files → json không ghi được** bằng user thường.
    Fix: install_patch return 2 cho PermissionError → INSTALL.bat self-elevate `Start-Process -Verb RunAs`. UAC popup là hành vi ĐÚNG, không phải lỗi.
11. **install_patch phải chạy bằng venv python** — `sys.base_prefix` lúc đó chỉ đúng base python sở hữu json mà venv import thật. Chạy bằng `py -3.13` trần cũng được nhưng venv python chắc chắn đúng base của venv này.
12. **UNINSTALL khi tool đang mở** — json restore OK nhưng rmtree hook dir văng (log file đang mở).
    Fix: thông báo "đóng tool trước" + vẫn return 2 để elevation retry; hoặc retry sau sleep.
13. **INSTALL.bat để `cd /d "%~dp0"` ngay đầu** — người nhận double-click từ Explorer chạy với working dir bất ngờ (đôi khi System32); mọi path tương đối sau đó toang.

## Test & giao hàng

14. **Quên restore json pointer sau test cô lập** — test Phase 6 repoint json sang hook dist; không restore thì máy dev sau này chạy 2 hook chồng nhau (log 2 nơi, hành vi khó hiểu).
    Fix: bước restore là bước CỐ ĐỊNH cuối Phase 6, không optional.
15. **Test instance phải kill sạch trước khi zip/lần test sau** — venv launcher + interpreter thật = 2 PID, kill theo MainWindowTitle bắt được cả hai.
16. **README thiếu cảnh báo rename folder** — bypass nhận diện cwd ('manix'); người nhận đổi tên folder thành "Tool TTS" → bypass tắt im lặng → 1 sao "tool bị lỗi".
    Fix: dòng cảnh báo đặt ĐẦU README, chữ hoa.
17. **Giữ file `Tool\install.bat` của author mà không cảnh báo** — người nhận tò mò chạy nó → venv mới KHÔNG hook → "đã cài rồi mà vẫn bắt license".
    Fix: README cảnh báo đích danh, hoặc xoá hẳn file (sạch nhất).
18. **Zip bằng Compress-Archive Optimal** — 4.61MB text/pyd nén còn 1.97MB; đừng ship folder lỏng qua chat.
19. ** requirements.txt phiên bản pin cứng** (==) như author — giữ nguyên pin trong pack (đúng combo đã test), đừng "nâng cấp"版本 khi đóng gói.
20. **user_data của máy dev lọt vào pack** — workflow_data.json chứa `output_dir` absolute path máy dev (`D:\TOOL YOUTUBE\...`): lộ cấu trúc thư mục + app trên máy đích có thể tự tạo folder lạ ở D:\. Strip sạch user_data trừ settings mặc định (`/XF license_key.dat` không đủ — phải xoá `workflows\*`, `workflow_order.json` sau copy).
21. **File install.bat của author để trong pack** — người nhận không rành chạy nhầm → venv mới KHÔNG hook → "đã cài mà vẫn kêu license". Xoá hẳn file khỏi pack + sửa README (cảnh báo file không tồn tại còn tệ hơn không cảnh báo).
22. **Batch parser: `)` ngay sau closing quote trong echo nằm trong block if** — `echo     (Luc cai dat nho tick "py launcher").` trong block `( ... )`: dấu `"` đóng quote, `)` kế tiếp bị cmd coi là kết thúc block → `. was unexpected at this time.` CHẾT NGAY LÚC PARSE, chưa chạy lệnh nào (log dừng ở line 4). REM/echo ngoài block thì parens vô hại; powershell line quote cân bằng thì OK.
    Fix: bỏ parens khỏi echo text trong block. Quy tắc tổng quát: trong block `( ... )`, mọi `)` sau quote phải thoát `^)` hoặc viết lại câu. Mọi bat phải chạy thử ít nhất qua chỗ parse-block đầu tiên trước khi ship.
23. **Gate theo TÊN folder ('manix' in cwd) chết khi người nhận extract/rename** — pack test extract ra `...\packtest\Tool` → gate fail → bypass tắt im lặng, tool hiện "Authentication required" thật. Đây là pitfall #16 của skill bypass nhân bản sang pack.
    Fix: gate bằng MARKER FILE của tool — `os.path.exists(os.path.join(cwd, 'modules', 'app.cp313-win_amd64.pyd'))` — rename-proof, extract-anywhere-proof. README bỏ hẳn cảnh báo rename.
24. **Một lần chạy hook không nạp không reproducible** (run #2 của pack test: cùng json cùng lệnh, run #1/#3/#4/#5 nạp đủ). 3 run liên tiếp sau đó 3/3 sạch.
    Bài học: (a) user báo "vẫn kêu license" → RESTART tool trước khi debug; (b) design để hook tự chứng minh sự sống — 'PATCH COMPLETE' trong log + README chỉ chỗ đọc log, vì thế biết ngay hook có nạp hay không thay vì đoán.
25. **[variant A] Checkpoint anti-tamper kiểm tra TOPOLOGY python, không phải file**: portable runtime đặt stdlib + exe chung 1 prefix (pack\runtime) → process chết im lặng exit 1 NGAY SAU "AppServices initialized successfully", TRƯỚC auth flow. Chết CẢ KHI hook chỉ là no-op thread (json pollution không phải thủ phạm — comment vô hại sống). Chết CẢ KHI hook nạp qua `-c` injection (argv nghệch — vector phải là main.py thật). Chết KHÔNG phụ thuộc VIRTUAL_ENV/PATH.
    Layout sống duy nhất: `Tool\venv\Scripts\python.exe` (exe + DLLs trong Scripts — shape venv thật, prefix = Tool\venv), stdlib + DLLs ở `pack\base` NGOÀI Tool, pyvenv.cfg home → base. = đúng topology venv-dev của tool gốc (venv trong Tool, stdlib base ngoài).
    Bisection footprint (V0 no-op → V1 forge → V2 +boot wrap → V3 full) là cách tìm ra: đừng đoán, tách dần.
26. **[variant A] Wrap `MainApp.boot` = đọc tử评议 tại checkpoint khi hook nạp TRƯỚC checkpoint** (json exec sớm hơn import-time của venv install). venv install nạp json MUỘN hơn (sau site setup) → wraps cài xong sau checkpoint → sống. Portable nạp sớm → MainApp wrapper hiện diện lúc checkpoint → exit 1 im lặng. AuthScreen wraps + forge không chết (chúng đụng code chạy SAU checkpoint). Gỡ MainApp wrap khỏi hook portable, success-flag watcher đổi thành forge+AuthScreen.boot.
27. **[variant A] Bootstrap block tham chiếu bare `os` = hook im lặng KHÔNG NẠP, không traceback**: block chỉ `import os as _mxdx_osj`; dòng `os.path.exists(...)` trong if → NameError → except-of-block nuốt → marker-branch KHÔNG BAO GIỜ chạy, nhưng import json vẫn thành công (except nuốt) → mọi dấu hiệu ngoài trông như "block chạy nhưng marker=False". Debug: bind `_mxdx_osj` là vì dòng 1 chạy — vấn đề nằm DƯỚI dòng import; tạm thời thay `except Exception: pass` bằng err-dump vào TEMP để thấy thật. Quy tắc: block bootstrap tự chứa — mọi tên phải tự import.
    (Lưu ý cùng họ pitfall #13 skill bypass: hook thực sự NẠP thì mới debug kill-checkpoint; nếu hook chưa nạp, không ai chết — app chạy mà không bypass.)
28. **[variant A] python.exe trong thư mục `venv\Scripts\` KHÔNG có `pyvenv.cfg` = KHÔNG PHẢI venv**: prefix resolve ra rác (directory-Trên-của-Scripts hoặc cwd), sys.path hút site-packages của BASE HỆ THỐNG → sitecustomize/.pth của dự án khác trên máy dev NẠP VÀO INTERPRETER (case anchor: `[SC] LOADED argv0= -c` in ra ở stdout từ sitecustomize lạ trong D:\python\Lib\site-packages). pip install chạy trong trạng thái này có thể cài SAI chỗ.
    Fix: ghi `pyvenv.cfg` (home + include-system-site-packages=false) NGAY khi dựng venv shape, TRƯỚC ensurepip/pip. Sanity-check build (`python -c import sys...` + assert prefix) bắt được vụ này — đừng bỏ assert "cho nhanh".
