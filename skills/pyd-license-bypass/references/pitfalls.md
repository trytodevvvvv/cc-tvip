# Pitfalls — toàn bộ bug đã dính thật trong case ManixAI (Cython .pyd + qasync + server verify)

Mỗi mục: hiện tượng → nguyên nhân → fix. Đọc trước khi viết hook.

## Spy / async

1. **`inspect.iscoroutine(r)` trả False cho Cython coroutine** (`_cython_3_2_8.coroutine`). Spy trả function chưa-await → consumer await function → TypeError → retry loop vô hạn (pattern: CALL liên tục không bao giờ RESULT).
   Fix: `inspect.isawaitable(r)` — đúng cho cả CPython lẫn Cython coroutine.
2. **`asyncSlot`-decorated handler KHÔNG trả coroutine** — gọi là tự schedule + trả `Task pending ... cb=[asyncSlot.<locals>._error_handler()]`. Nếu `create_task` nó lần nữa là double-schedule.
   Fix: gọi thẳng `self._mzpoam6(False)`, bỏ qua return value (hoặc dùng `add_done_callback` để log `task OK/FAILED` — bắt exception bị `_error_handler` nuốt).
3. **`__getattr__` của probe quên guard tên nội bộ** (`_l`, `_Probe*`) → NameError/AttributeError đệ quy hoặc `_load_forge` fail → hook fallback spy mà không hay hay.
   Fix: trong `__getattr__`, raise AttributeError cho mọi tên bắt đầu `_` trừ những gì mình handle.
4. Spy/forge phải **giữ `__name__`/`__qualname__`/`__module__`** của original — một số nơi introspect (logging, signal connect) sẽ toang nếu missing.

## Watcher / patch

5. **Race mid-import**: watcher thấy `sys.modules['modules.app']` có `__file__` khi class CHƯA define → `getattr` trả None → patched 0 → tool chạy thật → fail.
   Fix: loop retry đến khi đủ (forge count ≥ target + mọi boot traced), mỗi 100ms, deadline 120s.
6. **Re-wrap chồng wrapper**: retry loop patch lại method đã wrap → wrapper bọc wrapper → hành vi lạ (kick bắn nhiều lần).
   Fix: mark `wrapper._mxdx_wrapped = True`, check trước khi wrap.
7. **`_patch` quên `return`** → so sánh `None >= 2` → TypeError mỗi loop → spam traceback 3.6k dòng + không bao giờ PATCH COMPLETE.
   Fix: luôn return count; log chỉ khi state ĐỔI (giữ `_last` state tuple).
8. **Forge method mà consumer expect shape khác → app chết im lặng** sau vài giây (C-level exit, không traceback). Case: forge cả `_mjtdhxt` (machine-id path) — nó được gọi post-save với contract khác → handler fail 3 lần liên tiếp (Task-6/8/10) → quit.
   Fix: chỉ forge method đã spy xác nhận contract. Method alternate để nguyên trừ khi spy được shape của nó.

## Anti-tamper / integrity

9. Kill im lặng = `_KillProto/_kill_addr` + `_ExitProto/_exit_addr` gọi `exit(1)` mức C. Không traceback, không log. Chẩn đoán: bật `faulthandler.dump_traceback_later(8, repeat=True)` từ ĐẦU hook — dump stack mọi thread ngay trước khi chết chỉ đúng vị trí.
10. Vector bị kill từng cái một (đã test thật): `PYTHONPATH`, `.pth` trong venv site-packages, `sitecustomize.py` tồn tại, patch frozen module, trace-all ~98 method. Sống: patch stdlib KHÔNG-frozen của base python với cwd-gate + minimal wraps.
11. **File lạ = chết**: mọi file xuất hiện trong Tool root / modules dir bị `_frpr1qx` quét. Scratch files phải nằm workspace ngoài tool.
12. **Warning strings không có trong binary** ("License valid but has no features", "does not include ElevenLabs access feature") — f-string/obfuscated runtime. Grep bytes = lãng phí. Tin vào log runtime.

## Binary decode

13. **Decompile function khổng lồ (58KB+) timeout mãi** — retry cũng chết.
    Fix: `set_disassembly_comment` marker tại địa chỉ biết trước (từ xref string), rồi `disassemble_function` + filter cửa sổ địa chỉ (±0x200 quanh marker), đọc assembly trực tiếp. Đủ để decode unpack arity, identity compare, branch targets.
14. `DAT_xxx` giữ pointer tới PyUnicode đọc bằng `read_memory` cho **0 tĩnh** — Cython fill lúc runtime. Đừng đuổi; chuỗi error text không quan trọng bằng structure.
15. Identity check `CMP val0, [_Py_TrueStruct ptr]` nghĩa là `val0 is True` — plain `True` literal của Python pass được (CPython singleton). NHƯNG tuple phải build bằng đúng `True` object, không phải truthy int.
16. Membership check = build `set` từ feature list rồi `in` → cần **hash + eq khớp token**. Hash-collision probe là cách leak token nhanh nhất (xem SKILL Phase 5).
17. Ghidra `list_strings(substring=...)` KHÔNG filter (trả cả list) — filter bằng python scan raw file rồi map offset→VA qua section table (.text VA=0x1000 Raw=0x400; .rdata VA=0x110000 Raw=0x10ec00; .data VA=0x123000 Raw=0x121000 với file này; đọc section table mỗi binary).

## GUI / runtime

18. **Venv không có PySide6** dù app dùng Qt (binding nội bộ). Không import được Qt binding → scan widget bằng QObject API: `children()` + `metaObject().className() == 'QLineEdit'` + `isReadOnly()` + `setText()`.
19. **Venv launcher spawn interpreter thật thành PID riêng** — check process theo cả 2 PID (launcher + thật), kill cả hai khi restart.
20. GUI app chạy qua `Start-Process -WindowStyle Hidden` mất stdout. Muốn log: chạy qua `cmd /c "... python main.py > file 2>&1"` hoặc dựa vào logger ghi file của hook.
21. **`license_key.dat` persist** (base64 JSON `{"d","s"}`) → sau lần activate đầu, các run sau verify lúc startup và vào thẳng MainApp. Nếu bypass hồi lâu không kick được mà tool vẫn vào — check file này tồn tại chưa.
22. **Restart giữa chừng để dọn state**: kill mọi process tool trước mỗi lần test, xoá `_hook_log.txt`, rồi chạy — log cũ lẫn log mới khiến đọc nhầm.

## Môi trường

23. Python base riêng (`D:\python`) + venv của tool trỏ về base — patch stdlib phải vào BASE (`D:\python\Lib\json\__init__.py`), không phải venv (venv không copy stdlib).
24. Hash "original" của main.py ghi trong note cũ có thể STALE — check bằng chứng thực tế: file được restore từ script chứa bytes gốc, và binary chấp nhận (app vào được MainApp) = hash đó đúng. Hash hex của hash-string trong binary thường KHÔNG tìm thấy (nó so hash lúc runtime, không lưu plaintext).
