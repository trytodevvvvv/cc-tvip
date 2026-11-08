@echo off
REM Ghi lai pyvenv.cfg qua setcfg.ps1 (WriteAllText UTF-8-no-BOM).
REM KHONG dung echo cua cmd o day: echo ghi theo codepage console OEM
REM -> path co dau tieng Viet lam pyvenv.cfg vo UTF-8 (pitfall #18).
REM Pack di chuyen dau cung chay — cfg tu cap nhat moi lan khoi dong.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0setcfg.ps1"
cd /d "%~dp0Tool"
"venv\Scripts\python.exe" main.py
pause
