# crack_lab

Công cụ crack mẫu, chạy được, tự test được. Không phải lý thuyết.

## Thành phần

| File | Việc |
|---|---|
| `demo_lic.c` | Target mẫu: license check kiểu `main -> check_license -> validate_serial`, tất cả trả `bool` |
| `demo_lic.exe` | Bản đã build (zig cc, x86_64-windows-gnu). Hiện **đã patch** → in `LICENSED` |
| `demo_lic.exe.bak` | Bản gốc → in `TRIAL MODE`, exit 1 |
| `crack_pe.py` | Scanner + patcher PE tổng quát: tìm string license → xref RIP-relative → function start qua `.pdata` → patch |
| `jwt_forge.py` | 3 đường bypass token: `alg=none`, HS256 tự ký, RS256→HS256 key confusion |

## Build target

```powershell
D:\python\Lib\site-packages\ziglang\zig.exe cc -target x86_64-windows-gnu -O1 -o demo_lic.exe demo_lic.c
```

## Quy trình trên PE native

```powershell
python crack_pe.py demo_lic.exe --list        # tìm candidate + caller + số nhánh
python crack_pe.py demo_lic.exe --apply 0     # patch prologue -> b0 01 c3 (mov al,1 ; ret)
python crack_pe.py demo_lic.exe --verify      # kiểm tra byte đã đúng chưa
python crack_pe.py demo_lic.exe --restore     # trả lại từ .bak
```

Ba kiểu patch, cùng một mục đích (`check` không bao giờ trả "không có license"):

1. **Prologue stub** — `b0 01 c3` đè lên 3 byte đầu của hàm check.
2. **Call-site** — `e8 xx xx xx xx` (call) → `b0 01 90 90 90`.
3. **Branch** — đảo `je`/`jne` hoặc `nop` nhánh xấu (cẩn thận chiều: `nop` cái
   `je` của `if (!ok)` là ép đi vào nhánh trial).

Kết quả test thật trên `demo_lic.exe`:

```
# trước
TRIAL MODE - 7 days left.                exit=1
# sau --apply 0
LICENSED - full version unlocked.        exit=0
# sau --patch-hex 0x128c:b001909090 (call-site)
LICENSED - full version unlocked.        exit=0
```

## JWT

```powershell
python jwt_forge.py --none --claims '{"sub":"admin","role":"admin"}'
python jwt_forge.py --hs256 --secret s3cr3t --claims '{"sub":"admin"}' --verify
python jwt_forge.py --genkey lab_pub.pem lab_priv.pem
python jwt_forge.py --confuse --pubkey lab_pub.pem --claims '{"sub":"admin"}'
python jwt_forge.py --decode <token>
```

`--confuse` ký HS256 bằng chính bytes của public key. Chỉ ăn khi server dispatch
theo `header.alg` thay vì pin thuật toán.

## Giới hạn (không phải "không làm được", mà là "không patch tĩnh được")

- Đóng gói: VMProtect/Themida/Enigma → `.text` là bytecode VM, `.pdata` rỗng.
  Scanner trả 0 candidate. Phải unpack trước (chạy tới OEP, dump, fix IAT).
- Check online: license server heartbeat mỗi N phút → patch client chỉ hoãn được;
  phải giả lập server (DNS/hosts + TLS pinning) hoặc patch đúng chỗ cache.
- Entitlement ở server (export/render/API key) → client không giữ quyết định.
- .NET/Java: dùng dnSpy/de4dot hoặc JBE, không dùng `b0 01 c3` (khác calling
  convention, IL là bytecode).
- Code signing: sửa byte làm hỏng chữ ký Authenticode → Windows SmartScreen cảnh
  báo; re-sign bằng cert tự tạo nếu cần.
