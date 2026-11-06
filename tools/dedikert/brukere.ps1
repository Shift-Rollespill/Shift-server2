#Requires -RunAsAdministrator
<#
  Egne Windows-brukere for utviklerne på den dedikerte serveren (srv14243).
  Kjør i PowerShell som administrator (som shift):
    powershell -ExecutionPolicy Bypass -File C:\Shift\prod\tools\dedikert\brukere.ps1

  Hvorfor: når alle logger inn som shift, kan bare én økt bruke Edge og Claude-appen om gangen
  (de tillater én kopi per Windows-bruker, og vinduet åpnes i den andre personens økt).

  Gjør dette (trygt å kjøre flere ganger):
    1. Lager brukerne under (spør om passord, som aldri skrives ut) og legger dem i Administrators.
    2. Lager gruppa Shift-utviklere med skrivetilgang til C:\Shift. Admin-brukere kjører med UAC og
       har ellers bare lesetilgang der i vanlige programmer som VS Code og Utforsker.
    3. Lar git godta C:\Shift\prod for alle brukere (safe.directory).
    4. Installerer utviklerverktøyene for HELE maskinen med winget og legger 7-Zip i maskin-PATH.
       Kopiene som bare er installert for shift, fjernes først (ellers hopper winget over), så
       shift bruker også maskin-kopiene etterpå. Node.js og 7-Zip er allerede for hele maskinen.

  Serveren, autostart og txAdmin fortsetter som shift. Maks to samtidige RDP-økter uten RDS-lisenser.
#>

$Users = @(
    @{ Name = 'sander';  FullName = 'Sander' }
    @{ Name = 'oliver';  FullName = 'Oliver' }
    @{ Name = 'nicklas'; FullName = 'Nicklas' }
)
$Group    = 'Shift-utviklere'
$ShiftDir = 'C:\Shift'
$Repos    = @('C:/Shift/prod', 'C:/Shift/dev')   # dev finnes ikke ennå, men da er den klar

$Tools = @(
    'Python.Python.3.14'
    'Microsoft.VisualStudioCode'
    'DEVCOM.Lua'
    'Oven-sh.Bun'
    'Gyan.FFmpeg'
    'yt-dlp.yt-dlp'
)

$ErrorActionPreference = 'Stop'

# ── 1. Brukere ─────────────────────────────────────────────────────────────────────
Write-Host '== Brukere ==' -ForegroundColor Cyan
foreach ($u in $Users) {
    if (Get-LocalUser -Name $u.Name -ErrorAction SilentlyContinue) {
        Write-Host "  $($u.Name) finnes allerede, hopper over passord"
    } else {
        while ($true) {
            $p1 = Read-Host "  Startpassord for $($u.Name) (minst 12 tegn)" -AsSecureString
            $p2 = Read-Host "  Gjenta passordet for $($u.Name)" -AsSecureString
            $a = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($p1))
            $b = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($p2))
            if ($a -ne $b) { Write-Host '  Passordene er ulike, prøv igjen.' -ForegroundColor Yellow; continue }
            if ($a.Length -lt 12) { Write-Host '  For kort, bruk minst 12 tegn.' -ForegroundColor Yellow; continue }
            break
        }
        $a = $null; $b = $null
        New-LocalUser -Name $u.Name -FullName $u.FullName -Password $p1 -PasswordNeverExpires `
            -Description 'Shift-utvikler' | Out-Null
        Write-Host "  $($u.Name) laget" -ForegroundColor Green
    }
    if (-not (Get-LocalGroupMember -Group 'Administrators' -Member $u.Name -ErrorAction SilentlyContinue)) {
        Add-LocalGroupMember -Group 'Administrators' -Member $u.Name
    }
}

# ── 2. Skrivetilgang til C:\Shift ──────────────────────────────────────────────────
Write-Host '== Tilgang til C:\Shift ==' -ForegroundColor Cyan
if (-not (Get-LocalGroup -Name $Group -ErrorAction SilentlyContinue)) {
    New-LocalGroup -Name $Group -Description 'Skrivetilgang til C:\Shift' | Out-Null
}
foreach ($u in $Users) {
    if (-not (Get-LocalGroupMember -Group $Group -Member $u.Name -ErrorAction SilentlyContinue)) {
        Add-LocalGroupMember -Group $Group -Member $u.Name
    }
}
# (OI)(CI)M = endre-rettighet som arves av alle undermapper og filer. Kan ta et par minutter (stort repo).
icacls $ShiftDir /grant "${Group}:(OI)(CI)M" /Q | Out-Null
if ($LASTEXITCODE -ne 0) { throw "icacls feilet (exit $LASTEXITCODE)" }
Write-Host "  $Group har skrivetilgang til $ShiftDir" -ForegroundColor Green

# ── 3. Git ─────────────────────────────────────────────────────────────────────────
Write-Host '== Git ==' -ForegroundColor Cyan
$have = @(git config --system --get-all safe.directory 2>$null)
foreach ($r in $Repos) {
    if ($have -notcontains $r) { git config --system --add safe.directory $r }
}
Write-Host ('  safe.directory: ' + ((git config --system --get-all safe.directory) -join ', ')) -ForegroundColor Green

# ── 4. Verktøy for hele maskinen ───────────────────────────────────────────────────
Write-Host '== Verktøy (hele maskinen) ==' -ForegroundColor Cyan
# --source winget overalt: ellers spør winget også Microsoft Store-kilden, som krever at vilkår godtas.
function Test-Scope([string]$Id, [string]$Scope) {
    $o = winget list --id $Id --exact --source winget --scope $Scope --disable-interactivity 2>&1 | Out-String
    return $o -match [regex]::Escape($Id)
}
# Lua-MSI-en fra første runde er registrert for hele maskinen, men ligger i shift sin profil
# (AppData\Local\Programs\Lua) og står bare i hans PATH, så andre brukere når den ikke.
$luaUserDir = Join-Path $env:LOCALAPPDATA 'Programs\Lua'
$failed = @()
foreach ($id in $Tools) {
    Write-Host "  $id ..." -NoNewline
    $inProfile = ($id -eq 'DEVCOM.Lua') -and (Test-Path -LiteralPath $luaUserDir)
    if ((Test-Scope $id 'machine') -and -not $inProfile) { Write-Host ' allerede for hele maskinen' -ForegroundColor Green; continue }
    # winget hopper over en maskin-installasjon når samme pakke finnes per bruker (shift), så den fjernes først.
    # Innstillinger (f.eks. VS Code-utvidelser i %USERPROFILE%\.vscode) blir liggende.
    if ($inProfile) {
        winget uninstall --id $id --exact --source winget --silent --disable-interactivity 2>&1 | Out-Null
    } elseif (Test-Scope $id 'user') {
        winget uninstall --id $id --exact --source winget --scope user --silent --disable-interactivity 2>&1 | Out-Null
    }
    winget install --id $id --exact --source winget --scope machine --silent --disable-interactivity 2>&1 | Out-Null
    if (Test-Scope $id 'machine') { Write-Host ' OK' -ForegroundColor Green }
    else { Write-Host ' FEILET' -ForegroundColor Yellow; $failed += $id }
}
# 7-Zip og Lua legger seg ikke selv i maskin-PATH.
$machinePath = [Environment]::GetEnvironmentVariable('Path', 'Machine')
$add = @('C:\Program Files\7-Zip', 'C:\Program Files\Lua\bin') |
    Where-Object { (Test-Path -LiteralPath $_) -and (($machinePath -split ';') -notcontains $_) }
if ($add) { [Environment]::SetEnvironmentVariable('Path', ($machinePath.TrimEnd(';') + ';' + ($add -join ';')), 'Machine') }
Write-Host ('  Maskin-PATH: ' + ((@('C:\Program Files\7-Zip', 'C:\Program Files\Lua\bin') | Where-Object { Test-Path -LiteralPath $_ }) -join ', ')) -ForegroundColor Green
if ($failed.Count) {
    Write-Host ''
    Write-Host ('Fikk ikke installert for hele maskinen: ' + ($failed -join ', ')) -ForegroundColor Yellow
    Write-Host 'Pakken støtter kanskje bare installasjon per bruker. Da installerer hver bruker den selv'
    Write-Host '(også shift, hvis brukerkopien ble fjernet over): winget install --id <id>'
}

# ── Oppsummering ───────────────────────────────────────────────────────────────────
Write-Host ''
Write-Host 'Ferdig. Neste steg for hver person:' -ForegroundColor Green
Write-Host '  - Logg inn med RDP som .\sander, .\oliver eller .\nicklas'
Write-Host '  - Bytt passord: Ctrl+Alt+End -> Endre et passord'
Write-Host '  - Installer Claude-appen og logg inn med egen konto'
Write-Host '  - Git-navn: git config --global user.name "Navn"  og  git config --global user.email "epost"'
Write-Host '  NB: maks to samtidige RDP-økter (Windows Server uten RDS-lisenser).'
