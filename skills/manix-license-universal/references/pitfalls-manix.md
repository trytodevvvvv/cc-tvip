# Pitfalls — ManixAITools specific (mỗi mục = 1 lần chết thật trong session v10.4.0)

1. **Hook crash = kill.** Nếu hook file raise khi exec, tool coi là tamper và chết im.
   → toàn bộ hook bọc try/except, bootstrap exec cũng có except riêng.

2. **`getattr` trên module có `__getattr__` PEP 562 (app_runner)** — unknown attr = tamper
   signal → chết im trước initialize. → CHỈ đọc/ghi `module.__dict__` trực tiếp.

3. **Gọi UI-builder (`afe`-style) từ ngoài = kill path**, kể cả đã set `_security_token`
   + `__ui_unlocked=True` từ trước (3 runs chứng minh). Entry check của nó không map nổi
   từ ngoài. → KHÔNG TỰ GỌI. Chỉ submit flow / boot flow thật được gọi.

4. **Wrapper sync trên verify async** → caller `await` tuple → TypeError
   `object tuple can't be used in 'await' expression` hiện lên UI, không unlock.
   → probe shape TRƯỚC khi wire; wrapper async def nếu orig trả coroutine.

5. **Stuff `__code__` trên cyfunction** → `AttributeError: __code__ not writable`.
   → swap NGUYÊN method object ở class dict (proven an toàn trên locked class).

6. **Click submit sau khi đã unlock** (boot-unlocked) → invokeMethod trên auth screen
   đã bị thay = crash im (acceptance run 1 của v19). → guard `_built_state()` NGAY
   TRƯỚC mỗi invoke; nếu True → skip.

7. **`set_allowed_features` orig** validate và DROP set forge từ wrapper arg
   (stored vẫn rỗng). → nếu cần state injection: direct-set attr
   `_allowed_features` trên instance. (Route cuối không cần — verify-forced đủ.)

8. **venv launcher spawn 2 PID** — kill cả 2 khi dọn; check alive phải match cả hai.

9. **Launch qua cmd/redirect → tool chết im.** → `Start-Process venv\Scripts\python.exe
   -ArgumentList main.py -WorkingDirectory <TOOL>` trực tiếp.

10. **Log file bị process cũ giữ handle** — delete fail. → tên file mới mỗi hook
    version (`_bypass.log` append-only là đủ cho bản production).

11. **PowerShell inline mangle cú pháp** (quote/brace). → viết .ps1 rồi
    `powershell -ExecutionPolicy Bypass -File`.

12. **`GetModuleHandleW` trả HMODULE bị ctypes đọc thành int ÂM** → slot reads offset
    sai → dump rác. → `.restype = wintypes.HMODULE` hoặc mask `& 0xFFFFFFFFFFFFFFFF`.

13. **String literal trong .pyd KHÔNG nằm trong bảng tĩnh** — pointer build RIP-relative
    hoặc absolute tại runtime (lazy init trong PyInit). Static scan qword = 0 hit.
    → schema lấy qua runtime probe (derive fn `(mid, lic) -> dict`), không quét file.

14. **Dict-subclass probe (PMap/PVal) vô dụng** — 8 predicate đọc dict bằng C-level
    PyDict API, 2560+112 probes = 0 trace. → đừng mất thời gian; dùng derive-fn probe.

15. **Empty license input bị chặn ở UI layer** TRƯỚC khi tới verify
    (`'Please enter a license key'`). → fake key phải non-empty.

16. **`_seen_nonces` random per-attempt** — không derive từ key, không replay được.
    Không liên quan route consumer-forced (nonce chỉ là chi tiết producer).

17. **Class-dict swap trên locked class (`_K3wpcye`-style) AN TOÀN** (proven 15+ runs)
    — `_locked_classes` check id/hash của thứ khác, không check method object identity
    trong class dict. Đây chính là cửa exposure của route này.

18. **verify probe với fake key AN TOÀN** — trả `(False, 'Invalid license.', [])`,
    không kill, không side-effect ngoài `_seen_nonces`.add(nonce).

19. **Boot đọc auth một lần duy nhất lúc start** — state injection SAU boot không được
    poll lại; chỉ submit path build UI. → mọi route phải đi qua verify-forced trong
    submit/boot flow, không injection ngoài luồng.

20. **`__defaults__` của cyfunction WRITABLE** (đổi default `_pc`/`_sv` thành stub
    chạy được) nhưng vẫn chết khi gọi afe → defaults không phải entry-check duy nhất.
    Đừng kỳ vọng nó cứu kill path.
