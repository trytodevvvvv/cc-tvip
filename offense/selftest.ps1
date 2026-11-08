# selftest.ps1 - one command to prove every tool in offense/ works on loopback.
# Nothing leaves this machine: target is 127.0.0.1 only.
$ErrorActionPreference = 'Continue'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$py = 'D:\python\python.exe'
if (-not (Test-Path $py)) { $py = (Get-Command python.exe).Source }

$target = Start-Process $py -ArgumentList "$here\lab_target.py", '--latency', '50' -PassThru -WindowStyle Hidden
Start-Sleep 2
Write-Host "=== lab target PID $($target.Id) ==="

function Show($title, $out) {
    Write-Host ""
    Write-Host "=== $title ==="
    $out | ForEach-Object { Write-Host $_ }
}

Show 'udpflood (4 threads, 512B, 20k pps, 4s)' (
    & $py "$here\udpflood.py" -t 127.0.0.1 -p 9100 --threads 4 --pps 20000 --size 512 --duration 4 2>&1 |
    Select-Object -Last 3)
Show 'httpflood (40 conns, 4s)' (
    & $py "$here\httpflood.py" -u http://127.0.0.1:9101/ --conns 40 --duration 4 2>&1 |
    Select-Object -Last 3)
Show 'slowloris (30 sockets, 2s drip, 6s)' (
    & $py "$here\slowloris.py" -t 127.0.0.1 -p 9101 --sockets 30 --interval 2 --duration 6 2>&1 |
    Select-Object -Last 4)

Stop-Process -Id $target.Id -Force -ErrorAction SilentlyContinue
Write-Host ""
Write-Host "=== done: lab target stopped ==="
