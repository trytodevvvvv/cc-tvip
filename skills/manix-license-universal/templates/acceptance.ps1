# ManixAITools acceptance test — 2 consecutive runs with bypass active.
# Pass per run: GUI window <=60s, process alive +60s more, main.py hash unchanged.
# Usage: powershell -ExecutionPolicy Bypass -File acceptance.ps1 [-Tool "<path>"]
param(
    [string]$Tool = 'D:\TOOL YOUTUBE\ManixAITools_v10.4.0_Win64\Tool'
)
$ErrorActionPreference = 'Continue'
$expect = (Get-FileHash "$Tool\main.py" -Algorithm SHA256).Hash   # baseline = current state at test start

function Test-OneRun($idx) {
    Write-Output "=== RUN $idx ==="
    Get-CimInstance Win32_Process -Filter "Name='python.exe'" |
        Where-Object { $_.CommandLine -match 'main\.py' } |
        ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
    Start-Sleep 3
    Start-Process "$Tool\venv\Scripts\python.exe" -ArgumentList 'main.py' -WorkingDirectory $Tool -WindowStyle Hidden
    $found = $null
    for ($i = 0; $i -lt 60; $i++) {
        Start-Sleep 1
        $found = Get-Process | Where-Object { $_.MainWindowTitle -match 'ManixAI' } | Select-Object -First 1
        if ($found) { break }
    }
    if ($found) {
        Write-Output "GUI found at ${i}s PID=$($found.Id) title='$($found.MainWindowTitle)'"
    } else {
        Write-Output 'GUI WINDOW NOT FOUND in 60s'
    }
    Start-Sleep 60
    $alive = Get-CimInstance Win32_Process -Filter "Name='python.exe'" |
        Where-Object { $_.CommandLine -match 'main\.py' }
    if ($alive) {
        Write-Output "alive after +60s: PIDs=$(($alive | ForEach-Object { $_.ProcessId }) -join ',')"
    } else {
        Write-Output 'PROCESS DIED within +60s'
    }
    $h = (Get-FileHash "$Tool\main.py" -Algorithm SHA256).Hash
    if ($h -eq $expect) { Write-Output 'main.py hash OK' } else { Write-Output "main.py hash CHANGED: $h" }
}

Test-OneRun 1
Test-OneRun 2

Write-Output '=== license_key.dat check ==='
Get-ChildItem "$Tool\user_data" -Recurse -Filter 'license_key.dat' -ErrorAction SilentlyContinue |
    ForEach-Object { Write-Output "$($_.FullName) $($_.Length) bytes" }

$hooklog = 'D:\ws_manix1040\_bypass.log'
if (Test-Path $hooklog) {
    Write-Output '=== hook log tail ==='
    Get-Content $hooklog -Tail 12
}
