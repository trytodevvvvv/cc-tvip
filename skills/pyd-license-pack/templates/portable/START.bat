@echo off
REM Ghi lai pyvenv.cfg voi duong dan tuyet doi cua base runtime
REM (pack co the bi di chuyen den bat ky dau — file cfg tu cap nhat)
> "%~dp0Tool\venv\pyvenv.cfg" echo home = %~dp0base
>> "%~dp0Tool\venv\pyvenv.cfg" echo include-system-site-packages = false
cd /d "%~dp0Tool"
"venv\Scripts\python.exe" main.py
pause
