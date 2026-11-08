==========================================================
 ManixAI ElevenLabs Unlimited TTS v2.0.0 — Lite Pack
==========================================================

TRONG PACK NÀY
  INSTALL.bat      cài đặt tự động 1 click (chạy cái này trước)
  UNINSTALL.bat    gỡ sạch (restore json, xoá hook, tuỳ chọn xoá venv)
  requirements.txt danh sách thư viện (đã đầy đủ, có capstone + pefile)
  hook\            file hệ thống của installer — đừng xoá
  Tool\            ứng dụng (chạy bằng Tool\run.bat SAU khi cài)

YÊU CẦU MÁY NHẬN
  1. Windows x64
  2. Python 3.13 x64 — tải tại https://www.python.org/downloads/
     lúc cài nhớ tick "py launcher" (mặc định đã tick)
  3. Internet lần cài đầu (~250MB thư viện)
  4. Google Chrome đã cài sẵn

CÀI ĐẶT
  1. Giải nén pack ra ổ đĩa (đặt anywhere, ví dụ Desktop)
  2. Double-click INSTALL.bat
     - Nếu Python nằm trong Program Files, script tự xin quyền
       administrator (bấm Yes)
     - Đợi pip chạy xong (vài phút tuỳ mạng)
  3. Chạy Tool\run.bat

SỬ DỤNG
  - Lần chạy ĐẦU TIÊN: màn hình kích hoạt sẽ tự điền key và tự
    bấm Activate → tự vào màn hình chính. Đừng can thiệp gì cả,
    chờ ~10 giây.
  - Từ lần 2 trở đi: vào thẳng app, không có màn hình kích hoạt.
  - Nếu hiện "Invalid license" hoặc treo ở màn hình kích hoạt:
    tắt tool, chạy lại run.bat (kick loop sẽ thử lại 14 lần).

LƯU Ý QUAN TRỌNG
  - Cài đặt CHỈ bằng INSTALL.bat ở gốc pack. Cần cài lại:
    chạy lại INSTALL.bat.
  - Chạy tool bằng Tool\run.bat (double-click từ Explorer).
    Bypass tự nhận diện tool qua file modules\ — đặt pack ở
    đâu cũng được, đổi tên folder thoải mái.
  - Log bypass: %LOCALAPPDATA%\ManixAI_hook\hook_log.txt
    (mở bằng Notepad nếu cần debug).
  - Muốn bật stack dump để bắt lỗi chết im lặng: tạo file rỗng
    tên _debug.txt trong %LOCALAPPDATA%\ManixAI_hook\ rồi chạy lại
    tool; dump rơi vào fdump.txt cùng thư mục.

GỠ BỎ
  Chạy UNINSTALL.bat ở gốc pack — restore json của Python về
  bản gốc, xoá hook. Muốn xoá cả venv cho đỡ dung lượng thì
  bấm Y khi được hỏi.
