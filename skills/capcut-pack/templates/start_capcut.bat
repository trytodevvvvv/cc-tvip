@echo off
rem ============================================================
rem  CapCut PC - ban portable, khong can dang nhap
rem  Chay file nay de mo app. Khong chay Apps\CapCut.exe (launcher/updater).
rem
rem  Lan dau chay: tu tao shortcut "CapCut" tren Desktop tro dung
rem  Apps\<version>\CapCut.exe voi "Start in" = thu muc version.
rem  Muon tao lai shortcut: xoa file CapCut.lnk tren Desktop roi chay lai.
rem ============================================================
setlocal enabledelayedexpansion
set "APP="

rem tim thu muc version co CapCut.exe (khong phu thuoc so version)
for /d %%D in ("%~dp0Apps\*") do (
    if exist "%%D\CapCut.exe" set "APP=%%D"
)

if not defined APP (
    echo.
    echo [LOI] Khong tim thay CapCut.exe trong "%~dp0Apps\<version>\"
    echo.
    echo Ban giai nen thieu file, hoac da doi ten/xoa thu muc version.
    echo.
    pause
    exit /b 1
)

rem ------------------------------------------------------------
rem  Shortcut Desktop: chi tao khi CHUA co hoac bi hong.
rem  Desktop thuc te co the la OneDrive\Desktop nen phai hoi Windows,
rem  KHONG duoc hardcode %USERPROFILE%\Desktop (se luon "khong thay file"
rem  va tao lai shortcut moi lan chay -> mo co them mot cua so cmd).
rem  File .lnk bi hong/cut ngan van "ton tai", nen phai kiem tra TargetPath
rem  chu khong chi Test-Path. PowerShell loi thi bo qua, app van mo binh thuong.
rem ------------------------------------------------------------
set "LNK="
set "LNKOK="
for /f "usebackq delims=" %%P in (`powershell -NoProfile -ExecutionPolicy Bypass -Command "[Environment]::GetFolderPath('Desktop')" 2^>nul`) do set "DESK=%%P"

if defined DESK (
    set "LNK=!DESK!\CapCut.lnk"
    if exist "!LNK!" if not "!APP!"=="" (
        for /f "usebackq delims=" %%T in (`powershell -NoProfile -ExecutionPolicy Bypass -Command "try{$s=(New-Object -ComObject WScript.Shell).CreateShortcut('!LNK!'); if($s.TargetPath){[Console]::Out.Write($s.TargetPath)}}catch{}" 2^>nul`) do set "LNKOK=%%T"
    )
    if "!LNKOK!"=="!APP!\CapCut.exe" goto :shortcut_ok
    powershell -NoProfile -ExecutionPolicy Bypass -Command ^
      "try{$d=[Environment]::GetFolderPath('Desktop');" ^
      "$s=(New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path $d 'CapCut.lnk'));" ^
      "$s.TargetPath='%APP%\CapCut.exe';" ^
      "$s.WorkingDirectory='%APP%';" ^
      "$s.IconLocation='%APP%\CapCut.exe,0';" ^
      "$s.Save()}catch{}" >nul 2>&1
)
:shortcut_ok

echo Dang mo: "%APP%\CapCut.exe"
pushd "%APP%"
start "" "CapCut.exe"
popd
endlocal