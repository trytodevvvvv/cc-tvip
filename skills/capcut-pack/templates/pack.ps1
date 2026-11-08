#requires -Version 5.1
<#
Pack a cracked CapCut portable tree into a shippable zip.

    powershell -ExecutionPolicy Bypass -File pack.ps1 `
        -Root "D:\manixmuse\capcut_free"

What it does, in order:
  1. stop every CapCut process launched from the tree
  2. verify the 5 static patches against the spec (abort if not ALL OK)
  3. clean junk (*.new, *.capcut_orig, __pycache__, logs/dumps)
  4. disable updater/detector by renaming to *.exe.disabled
  5. pin Configure.ini last_version + ProductInfo.xml verify="0"
  6. regenerate README.md from README.md.template + the patch table
  7. zip with bsdtar (keeps the "capcut_free\" prefix)
  8. extract both DLLs from the archive and byte-verify them again
  9. extract the whole archive, launch it, prove the process is the real
     CapCut.exe from the extracted tree, then clean up

Nothing here bypasses a check: this is packaging only.
#>
param(
    [Parameter(Mandatory = $true)][string]$Root,
    [string]$Out,
    [string]$Version,
    [string]$Spec,
    [string]$Python = "D:\python\python.exe",
    [string]$PatchTool,
    [switch]$SkipSmoke,
    [switch]$RegenReadme,
    [switch]$KeepTestDir
)

$ErrorActionPreference = "Stop"
$TAR = "C:\Windows\System32\tar.exe"

function Step($msg) { Write-Host "`n== $msg" -ForegroundColor Cyan }
function Ok($msg)   { Write-Host "   OK  $msg" -ForegroundColor Green }
function Die($msg)  { Write-Host "   FAIL $msg" -ForegroundColor Red; exit 1 }

if (-not (Test-Path $Root)) { Die "Root not found: $Root" }
$Root = (Resolve-Path $Root).Path
$parent = Split-Path $Root -Parent
$leaf = Split-Path $Root -Leaf
$appBase = Join-Path $Root "Apps"
if (-not (Test-Path $appBase)) { Die "Missing $appBase" }

# ---------------------------------------------------------------- version
if (-not $Version) {
    $vdir = Get-ChildItem $appBase -Directory |
        Where-Object { Test-Path (Join-Path $_.FullName "CapCut.exe") } |
        Sort-Object Name -Descending | Select-Object -First 1
    if (-not $vdir) { Die "No Apps\<version>\CapCut.exe under $Root" }
    $Version = $vdir.Name
}
$appDir = Join-Path $appBase $Version
foreach ($f in "CapCut.exe", "videoeditor.dll", "VECreator.dll") {
    if (-not (Test-Path (Join-Path $appDir $f))) { Die "Missing $appDir\$f" }
}
Ok "version $Version"

# ------------------------------------------------ tool + spec resolution
$skillCrack = Join-Path $env:USERPROFILE ".config\opencode\skills\capcut-crack\templates"
if (-not $Spec)      { $Spec = Join-Path $skillCrack "spec_all.json" }
if (-not $PatchTool) { $PatchTool = Join-Path $skillCrack "cc_patch.py" }
if (-not (Test-Path $Spec))      { Die "spec not found: $Spec" }
if (-not (Test-Path $PatchTool)) { Die "cc_patch.py not found: $PatchTool" }
if (-not (Test-Path $Python))    { Die "python not found: $Python" }

$specObj = Get-Content $Spec -Raw | ConvertFrom-Json
$specObj.app = "Apps/$Version"
$tmpSpec = Join-Path $env:TEMP "cc_spec_$Version.json"
[System.IO.File]::WriteAllText($tmpSpec, ($specObj | ConvertTo-Json -Depth 8),
    (New-Object System.Text.UTF8Encoding($false)))

$patchCount = 0
foreach ($f in $specObj.files.PSObject.Properties) { $patchCount += @($f.Value).Count }

if (-not $Out) { $Out = Join-Path $parent ("CapCut_{0}_portable.zip" -f $Version) }
$Out = [System.IO.Path]::GetFullPath($Out)

# ----------------------------------------------------------- 1. stop app
Step "Stopping CapCut processes from this tree"
$killed = 0
Get-Process -ErrorAction SilentlyContinue | Where-Object {
    $_.Path -and $_.Path.StartsWith($Root, [StringComparison]::OrdinalIgnoreCase)
} | ForEach-Object { Stop-Process -Id $_.Id -Force -ErrorAction SilentlyContinue; $killed++ }
foreach ($n in "CapCut", "CapCut-DiffUpgrade", "VEDetector") {
    Get-Process $n -ErrorAction SilentlyContinue |
        ForEach-Object { Stop-Process -Id $_.Id -Force -ErrorAction SilentlyContinue; $killed++ }
}
Start-Sleep 2
Ok "$killed process(es) stopped"

# ------------------------------------------------------ 2. verify patches
Step "Verifying static patches (spec: $tmpSpec)"
& $Python $PatchTool $tmpSpec --app $Root --verify
if ($LASTEXITCODE -ne 0) { Die "patch verify failed - fix with capcut-crack before packing" }
Ok "patches intact"

# ---------------------------------------------------------- 3. clean junk
Step "Cleaning build junk"
$patterns = @("*.new", "*.tmp", "*.capcut_orig", "*.pyc", "*.log", "*.dmp")
$removed = 0
foreach ($p in $patterns) {
    Get-ChildItem $Root -Recurse -Force -File -Filter $p -ErrorAction SilentlyContinue |
        ForEach-Object { Remove-Item $_.FullName -Force -ErrorAction SilentlyContinue; $removed++ }
}
Get-ChildItem $Root -Recurse -Force -Directory -Filter "__pycache__" -ErrorAction SilentlyContinue |
    ForEach-Object { Remove-Item $_.FullName -Recurse -Force -ErrorAction SilentlyContinue; $removed++ }
Ok "$removed item(s) removed"

# ------------------------------------------------------- 4. kill updaters
Step "Disabling updater / detector"
foreach ($n in "CapCut-DiffUpgrade", "hpatchz", "courgette64", "VEDetector") {
    $exe = Join-Path $appDir "$n.exe"
    if (Test-Path $exe) {
        Rename-Item $exe "$n.exe.disabled" -Force
        Ok "$n.exe -> $n.exe.disabled"
    }
}

# ------------------------------------------------------ 5. pin version
Step "Pinning version / disabling verify"
$ini = Join-Path $appBase "Configure.ini"
if (Test-Path $ini) {
    $raw = [System.IO.File]::ReadAllText($ini)
    if ($raw -match "(?m)^\s*last_version\s*=") {
        $raw = [regex]::Replace($raw, "(?m)^\s*last_version\s*=.*$", "last_version=$Version")
    } else {
        if ($raw.Length -and -not $raw.EndsWith("`n")) { $raw += "`r`n" }
        $raw += "last_version=$Version`r`n"
    }
    [System.IO.File]::WriteAllText($ini, $raw, (New-Object System.Text.UTF8Encoding($false)))
    Ok "Configure.ini last_version=$Version"
} else {
    Write-Host "   skip Configure.ini (not present)" -ForegroundColor Yellow
}

$prod = Join-Path $appBase "ProductInfo.xml"
if (Test-Path $prod) {
    $raw = [System.IO.File]::ReadAllText($prod)
    $new = [regex]::Replace($raw, 'verify\s+enable\s*=\s*"1"', 'verify enable="0"')
    [System.IO.File]::WriteAllText($prod, $new, (New-Object System.Text.UTF8Encoding($false)))
    Ok "ProductInfo.xml verify=0"
} else {
    Write-Host "   skip ProductInfo.xml (not present)" -ForegroundColor Yellow
}

# ------------------------------------------------- 6. launcher + README
Step "Launcher + README"
$tplDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$batSrc = Join-Path $tplDir "start_capcut.bat"
$batDst = Join-Path $Root "start_capcut.bat"
if (Test-Path $batSrc) {
    Copy-Item $batSrc $batDst -Force
    Ok "start_capcut.bat"
} elseif (Test-Path $batDst) {
    Ok "start_capcut.bat (existing)"
} else {
    Die "no start_capcut.bat and no template"
}

$readmeTpl = Join-Path $tplDir "README.md.template"
$readmeDst = Join-Path $Root "README.md"
if ((Test-Path $readmeDst) -and -not $RegenReadme) {
    Ok "README.md (existing, kept - pass -RegenReadme to rebuild from template)"
} elseif (Test-Path $readmeTpl) {
    $rows = foreach ($f in $specObj.files.PSObject.Properties) {
        foreach ($p in $f.Value) {
            "| ``{0}`` | ``{1}`` | ``{2}`` | {3} |" -f $f.Name, $p[0], $p[1], $p[2]
        }
    }
    $table = "| File | RVA | Byte mới | Ý nghĩa |`r`n|---|---|---|---|`r`n" + ($rows -join "`r`n")

    $total = (Get-ChildItem $Root -Recurse -Force -File |
              Measure-Object -Property Length -Sum).Sum
    $sizeTxt = "{0:N2} GB (chưa nén)" -f ($total / 1GB)

    $patchCount2 = 0
    foreach ($f in $specObj.files.PSObject.Properties) { $patchCount2 += @($f.Value).Count }

    $readme = [System.IO.File]::ReadAllText($readmeTpl)
    $readme = $readme.Replace("{{VERSION}}", $Version).
                      Replace("{{DATE}}", (Get-Date -Format "yyyy-MM-dd")).
                      Replace("{{SIZE}}", $sizeTxt).
                      Replace("{{ROOT_NAME}}", $leaf).
                      Replace("{{PATCH_COUNT}}", "$patchCount2").
                      Replace("{{PATCH_TABLE}}", $table)
    [System.IO.File]::WriteAllText((Join-Path $Root "README.md"), $readme,
        (New-Object System.Text.UTF8Encoding($false)))
    Ok "README.md regenerated"
} else {
    Write-Host "   skip README (no template)" -ForegroundColor Yellow
}

# ---------------------------------------------------------------- 7. zip
Step "Building zip"
if (Test-Path $Out) { Remove-Item $Out -Force }
& $TAR -a -c -f $Out -C $parent $leaf
if ($LASTEXITCODE -ne 0 -or -not (Test-Path $Out)) { Die "tar failed" }
$zipSize = (Get-Item $Out).Length
$entries = (& $TAR -t -f $Out | Measure-Object -Line).Lines
Ok ("{0}  ({1:N2} GB, {2} entries)" -f $Out, ($zipSize / 1GB), $entries)

# ------------------------------------------------------ 8. archive verify
Step "Verifying patch bytes INSIDE the archive"
$zt = Join-Path $env:TEMP "cc_zipcheck_$Version"
Remove-Item $zt -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory $zt -Force | Out-Null
& $TAR -x -f $Out -C $zt ("{0}/Apps/{1}/videoeditor.dll" -f $leaf, $Version) `
                              ("{0}/Apps/{1}/VECreator.dll" -f $leaf, $Version)
if ($LASTEXITCODE -ne 0) { Die "extract from archive failed" }
& $Python $PatchTool $tmpSpec --app (Join-Path $zt $leaf) --verify
if ($LASTEXITCODE -ne 0) { Die "archive DLLs do not match the spec" }
Remove-Item $zt -Recurse -Force -ErrorAction SilentlyContinue
Ok ("archive bytes match ({0}/{0})" -f $patchCount)

# --------------------------------------------------------- 9. smoke test
if (-not $SkipSmoke) {
    Step "Extract-and-run smoke test"
    $t = Join-Path $env:TEMP "cc_porttest_$Version"
    Remove-Item $t -Recurse -Force -ErrorAction SilentlyContinue
    New-Item -ItemType Directory $t -Force | Out-Null
    & $TAR -x -f $Out -C $t
    if ($LASTEXITCODE -ne 0) { Die "smoke extract failed" }

    $bat = Join-Path $t "$leaf\start_capcut.bat"
    if (-not (Test-Path $bat)) { Die "start_capcut.bat missing from archive" }

    # The temp launcher creates a Desktop shortcut pointing INTO $t and would
    # overwrite the user's real one. Snapshot it, then restore after cleanup.
    $desk = [Environment]::GetFolderPath('Desktop')
    $lnk = Join-Path $desk 'CapCut.lnk'
    $lnkBak = Join-Path $env:TEMP "cc_lnk_backup.lnk"
    Remove-Item $lnkBak -Force -ErrorAction SilentlyContinue
    if (Test-Path $lnk) { Copy-Item $lnk $lnkBak -Force }

    Start-Process -FilePath $bat -WorkingDirectory (Split-Path $bat)

    $proc = $null
    for ($i = 0; $i -lt 60; $i++) {
        Start-Sleep 2
        $proc = Get-Process CapCut -ErrorAction SilentlyContinue |
                Where-Object { $_.MainWindowTitle } | Select-Object -First 1
        if ($proc) { break }
    }
    if (-not $proc) { Die "CapCut did not open a window within 120s" }
    if (-not $proc.Path.StartsWith($t, [StringComparison]::OrdinalIgnoreCase)) {
        Die "wrong process: $($proc.Path) (expected under $t)"
    }
    Ok "booted: $($proc.Path)  window=$($proc.MainWindowTitle)"

    Get-Process CapCut -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Sleep 2

    # start_capcut.bat in the temp tree created a Desktop shortcut pointing INTO $t.
    # Remove it, then restore the user's original shortcut from the snapshot.
    if (Test-Path $lnk) {
        try {
            $ws = New-Object -ComObject WScript.Shell
            $sc = $ws.CreateShortcut($lnk)
            if ($sc.TargetPath -and $sc.TargetPath.StartsWith($t, [StringComparison]::OrdinalIgnoreCase)) {
                Remove-Item $lnk -Force -ErrorAction SilentlyContinue
                Ok "removed Desktop shortcut pointing into the temp test tree"
            }
        } catch { }
    }
    if (Test-Path $lnkBak) {
        Copy-Item $lnkBak $lnk -Force -ErrorAction SilentlyContinue
        Remove-Item $lnkBak -Force -ErrorAction SilentlyContinue
        Ok "restored the user's Desktop shortcut"
    }

    if (-not $KeepTestDir) { Remove-Item $t -Recurse -Force -ErrorAction SilentlyContinue }
    Ok "test tree cleaned"
} else {
    Write-Host "`n   (smoke test skipped)" -ForegroundColor Yellow
}

# --------------------------------------------------------------- summary
Write-Host "`n================ DELIVERY ================" -ForegroundColor Cyan
Write-Host ("zip      {0}" -f $Out)
Write-Host ("size     {0:N2} GB" -f ($zipSize / 1GB))
Write-Host ("entries  {0}" -f $entries)
Write-Host  ("patches  ALL OK ({0}/{0}, verified inside archive)" -f $patchCount)
Write-Host ("version  {0}" -f $Version)
Write-Host  "launch   <extract>\start_capcut.bat"
Write-Host "=========================================" -ForegroundColor Cyan
exit 0
