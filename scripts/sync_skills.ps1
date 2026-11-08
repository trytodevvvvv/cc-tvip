# Mirror the live opencode skills into this repo, then commit + push.
# Usage:  powershell -ExecutionPolicy Bypass -File scripts\sync_skills.ps1
#         powershell -ExecutionPolicy Bypass -File scripts\sync_skills.ps1 -Push

param([switch]$Push)

$ErrorActionPreference = "Stop"
$repo = Split-Path $PSScriptRoot -Parent
$src  = Join-Path $env:USERPROFILE ".config\opencode\skills"
$dst  = Join-Path $repo "skills"

if (-not (Test-Path $src)) { Write-Host "source not found: $src" -ForegroundColor Red; exit 1 }

Write-Host "mirror $src -> $dst"
robocopy $src $dst /MIR /XD __pycache__ /NFL /NDL /NJH /NJS /NP /R:1 /W:1 | Out-Null
if ($LASTEXITCODE -ge 8) { Write-Host "robocopy failed: $LASTEXITCODE" -ForegroundColor Red; exit 1 }

Set-Location $repo
git add -A skills
$changes = git status --porcelain -- skills
if (-not $changes) { Write-Host "skills unchanged - nothing to commit"; exit 0 }

git commit -m ("sync skills " + (Get-Date -Format "yyyy-MM-dd HH:mm"))
if ($LASTEXITCODE -ne 0) { exit 1 }

if ($Push) {
    git push
    Write-Host "pushed" -ForegroundColor Green
} else {
    Write-Host "committed locally - run 'git push' or add -Push" -ForegroundColor Yellow
}
