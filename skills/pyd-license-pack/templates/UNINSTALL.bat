@echo off
setlocal EnableExtensions
cd /d "%~dp0"

echo ==============================================
echo  ManixAI - Uninstaller
echo ==============================================

echo [*] Restore json + xoa hook dir...
if exist "Tool\venv\Scripts\python.exe" (
    "Tool\venv\Scripts\python.exe" "%~dp0hook\uninstall_patch.py"
) else (
    py -3.13 "%~dp0hook\uninstall_patch.py"
)
if errorlevel 2 (
    echo [!] Can quyen admin - dang yeu cau...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b 0
)

choice /C YN /M "Xoa them Tool\venv (khoi phuc dia chi do)"
if errorlevel 2 exit /b 0
if exist "Tool\venv" rmdir /s /q "Tool\venv"
echo Done.
pause
