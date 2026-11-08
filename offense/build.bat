@echo off
REM Build the native senders. The Python tools need no build.
setlocal
cd /d "%~dp0"

echo [*] building Windows SYN flood
set CSC=C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe
if exist "%CSC%" (
  "%CSC%" /nologo /target:exe /out:synflood.exe synflood_cs.cs
  if errorlevel 1 (echo     C# build FAILED) else (echo     ok: synflood.exe  ^(run as Administrator^))
) else (
  echo     csc.exe not found - falling back to rustc
  where rustc >nul 2>nul
  if errorlevel 1 (
    echo     no compiler found. install .NET Framework or Rust, or use the Linux sender.
  ) else (
    rustc -O -o synflood.exe synflood.rs
    if errorlevel 1 (
      echo     rustc present but link.exe missing ^(no MSVC Build Tools^)
      echo     use the C# path or: rustup target add x86_64-pc-windows-gnu
    ) else (
      echo     ok: synflood.exe  ^(run as Administrator^)
    )
  )
)

echo.
echo [*] synflood_linux.c and amp_linux.c are Linux-only senders:
echo     gcc -O2 -march=native -pthread -o synflood synflood_linux.c
echo     gcc -O2 -pthread -o amp amp_linux.c
echo     (root + IP_HDRINCL; build them on the Linux sender box)

echo.
echo [*] python tools: no build required (stdlib only)
echo     python udpflood.py --help
echo     python httpflood.py --help
echo     python slowloris.py --help

endlocal
