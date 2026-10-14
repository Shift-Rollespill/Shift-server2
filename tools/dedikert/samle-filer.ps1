<#
  Samler alt serveren trenger som IKKE følger med en git clone, i én zip:
    - git-ignorerte filer i repoet (web/build-mapper, db/ (server-KVP), nøkkelfiler, utility_lib/stream ...)
    - .claude/launch.json og settings.local.json
    - txData (txAdmin-admins, config, bans/advarsler)
    - Claude-minnet for dette prosjektet
  Kjør på VPS-en (fra repo-roten):
    powershell -ExecutionPolicy Bypass -File tools\dedikert\samle-filer.ps1
  Ved selve byttet: stopp FXServer først, så db/ og txData er ferdigskrevet.
#>
param(
    [string]$OutDir = (Join-Path $env:USERPROFILE 'Desktop\shift-migrering'),
    [string]$TxData = (Join-Path $env:USERPROFILE 'Desktop\txData'),
    [string]$ClaudeMemory = (Join-Path $env:USERPROFILE '.claude\projects\C--Users-Administrator-Desktop-data-Shift-server2\memory')
)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8   # git skriver UTF-8 ([klær] o.l.)

$repo    = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$stamp   = Get-Date -Format 'yyyy-MM-dd_HHmm'
$staging = Join-Path $env:TEMP "shift-ekstra-$PID"
$zip     = Join-Path $OutDir "ekstra-filer_$stamp.zip"

# Gjenskapes av seg selv eller trengs ikke på ny maskin.
$skip = '^(cache/|\.claude/|\.vscode/|\.replxx_history$|scratch/|_?backups/|_resource_backups/)' +
        '|node_modules/|__pycache__/|\.yarn\.installed$|yarn\.lock$|/test-results/' +
        '|^fps_watchdog_.*\.json$|^[^/]+\.sql$|/LOCK$'

$files = git -c core.quotepath=off -C $repo ls-files --others --ignored --exclude-standard |
    Where-Object { $_ -and $_ -notmatch $skip }

$failed = @()
function Copy-One([string]$Src, [string]$Dst) {
    try {
        New-Item -ItemType Directory -Force -Path (Split-Path $Dst) | Out-Null
        Copy-Item -LiteralPath $Src -Destination $Dst -Force
    } catch { $script:failed += $Src }
}

try {
    foreach ($f in $files) {
        Copy-One (Join-Path $repo $f) (Join-Path $staging "Shift-server2\$f")
    }
    foreach ($f in 'launch.json', 'settings.local.json') {
        $src = Join-Path $repo ".claude\$f"
        if (Test-Path -LiteralPath $src) { Copy-One $src (Join-Path $staging "Shift-server2\.claude\$f") }
    }
    if (Test-Path -LiteralPath $TxData) {
        Copy-Item -LiteralPath $TxData -Destination (Join-Path $staging 'txData') -Recurse -Force
    }
    if (Test-Path -LiteralPath $ClaudeMemory) {
        Copy-Item -LiteralPath $ClaudeMemory -Destination (Join-Path $staging 'claude-minne') -Recurse -Force
    }

    New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
    & "$env:WINDIR\System32\tar.exe" -a -c -f $zip -C $staging .
    if ($LASTEXITCODE -ne 0) { throw "tar feilet (exit $LASTEXITCODE)" }
}
finally {
    Remove-Item -LiteralPath $staging -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host ''
Write-Host 'Ekstra-filer samlet:' -ForegroundColor Green
'  Fil:       {0}' -f $zip
'  Størrelse: {0:N1} MB' -f ((Get-Item -LiteralPath $zip).Length / 1MB)
'  Repo-filer: {0}' -f @($files).Count
if ($failed.Count) {
    Write-Host ("  Kunne ikke kopiere {0} fil(er) (i bruk?):" -f $failed.Count) -ForegroundColor Yellow
    $failed | Select-Object -First 15 | ForEach-Object { "    $_" }
}
Write-Host ''
Write-Host 'Pakk ut på den dedikerte: Shift-server2\ oppå git-klonen, txData\ ved siden av, claude-minne\ til'
Write-Host '  %USERPROFILE%\.claude\projects\<prosjektmappe>\memory'
