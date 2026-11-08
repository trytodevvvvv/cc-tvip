$base = $PSScriptRoot + '\base'
$cfg  = $PSScriptRoot + '\Tool\venv\pyvenv.cfg'
[IO.File]::WriteAllText($cfg, "home = $base`r`ninclude-system-site-packages = false`r`n", (New-Object System.Text.UTF8Encoding($false)))
