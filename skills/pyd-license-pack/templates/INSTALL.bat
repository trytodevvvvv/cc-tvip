@echo off
setlocal EnableExtensions
cd /d "%~dp0"

echo ==============================================
echo  ManixAI ElevenLabs v2.0.0 - Installer
echo ==============================================

REM -- 1) Python 3.13 check --
py -3.13 -c "import sys; exit(0 if sys.version_info[:2]==(3,13) else 1)" >nul 2>&1
if errorlevel 1 (
    echo [X] Khong tim thay Python 3.13 x64.
    echo     Cai dat tu https://www.python.org/downloads/
    echo     Luc cai dat nho tick "py launcher".
    pause
    exit /b 1
)

REM -- 2) venv --
if not exist "Tool\venv\Scripts\python.exe" (
    echo [*] Tao venv...
    pushd Tool
    py -3.13 -m venv venv
    if errorlevel 1 (
        popd
        goto :fail
    )
    popd
) else (
    echo [*] venv da ton tai - bo qua buoc tao.
)

REM -- 3) dependencies (online) --
echo [*] Cai dependencies... can internet, khoang 200-300MB, vui long cho.
"Tool\venv\Scripts\python.exe" -m pip install --upgrade pip >nul 2>&1
"Tool\venv\Scripts\python.exe" -m pip install -r "%~dp0requirements.txt"
if errorlevel 1 goto :fail

REM -- 4) hook --
echo [*] Cai bypass hook...
if not exist "%LOCALAPPDATA%\ManixAI_hook" mkdir "%LOCALAPPDATA%\ManixAI_hook"
copy /y "%~dp0hook\bypass_hook.py" "%LOCALAPPDATA%\ManixAI_hook\bypass_hook.py" >nul
if errorlevel 1 goto :fail

REM -- 5) json bootstrap vao base python (idempotent + backup) --
echo [*] Patch json bootstrap...
"Tool\venv\Scripts\python.exe" "%~dp0hook\install_patch.py"
if errorlevel 2 (
    echo [!] Python cua ban nam trong Program Files - can quyen admin.
    echo     Dang yeu cau quyen administrator...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b 0
)
if errorlevel 1 goto :fail

echo.
echo ==============================================
echo  HOAN TAT!
echo  Chay tool bang: Tool\run.bat
echo.
echo  Luu y:
echo   - Giu nguyen ten folder (phai chua chu "Manix").
echo   - Lan dau chay: man hinh kich hoat tu dien key
echo     roi tu vao app. Tu lan 2: vao thang.
echo   - Go bo: dung UNINSTALL.bat.
echo ==============================================
pause
exit /b 0

:fail
echo.
echo [X] Cai dat that bai - doc thong bao o tren.
pause
exit /b 1
