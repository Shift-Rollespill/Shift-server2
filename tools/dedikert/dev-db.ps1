<#
  Kopierer hoveddatabasen (qbox_24f80a) til dev-databasen (qbox_dev).
  Kjør på den dedikerte serveren:
    powershell -ExecutionPolicy Bypass -File C:\Shift\prod\tools\dedikert\dev-db.ps1

  Spør om root-passordet til MariaDB. Hoveddatabasen låses ikke (--single-transaction),
  så hovedserveren kan kjøre som vanlig mens kopien tas.
  Kopien blir også liggende i C:\Shift\backup som en vanlig sikkerhetskopi.

  -Force   lager qbox_dev på nytt fra hoveddatabasen selv om den finnes fra før
#>
param(
    [string]$Source   = 'qbox_24f80a',
    [string]$Target   = 'qbox_dev',
    [string]$AppUser  = 'shift',
    [string]$RootUser = 'root',
    [int]$Port        = 3307,
    [string]$MariaDbBin,
    [switch]$Force
)
$ErrorActionPreference = 'Stop'
if ($Target -eq $Source) { throw 'Kilde og mål kan ikke være samme database.' }

if (-not $MariaDbBin) {
    $MariaDbBin = Get-ChildItem 'C:\Program Files\MariaDB *\bin' -Directory -ErrorAction SilentlyContinue |
        Sort-Object { [version]($_.Parent.Name -replace '^MariaDB ', '') } -Descending |
        Select-Object -First 1 -ExpandProperty FullName
    if (-not $MariaDbBin) { throw 'Fant ikke MariaDB under C:\Program Files. Oppgi -MariaDbBin.' }
}
$mariadb = Join-Path $MariaDbBin 'mariadb.exe'
$dump    = Join-Path $MariaDbBin 'mariadb-dump.exe'

$secure = Read-Host "Passord for MariaDB-brukeren $RootUser" -AsSecureString
$plain  = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure))

New-Item -ItemType Directory -Force C:\Shift\backup | Out-Null
$file = "C:\Shift\backup\{0}_til_dev_{1:yyyy-MM-dd_HHmm}.sql" -f $Source, (Get-Date)
$cnf  = Join-Path $env:TEMP "shift-devdb-$PID.cnf"

function Invoke-Sql([string]$Sql, [string]$Db) {
    $a = @("--defaults-extra-file=$cnf", '--default-character-set=utf8mb4', '-N', '-B')
    if ($Db) { $a += $Db }
    $r = & $mariadb @a -e $Sql
    if ($LASTEXITCODE -ne 0) { throw "SQL feilet: $Sql" }
    $r
}

try {
    @('[client]', "user=$RootUser", "password=$plain", 'host=127.0.0.1', "port=$Port") |
        Set-Content -Path $cnf -Encoding ASCII

    $srcCount = [int](Invoke-Sql "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='$Source'")
    if ($srcCount -eq 0) { throw "Fant ingen tabeller i $Source." }
    $existing = [int](Invoke-Sql "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='$Target'")
    if ($existing -gt 0 -and -not $Force) {
        throw "$Target har allerede $existing tabeller. Kjør med -Force for å lage den på nytt fra $Source."
    }

    Write-Host "Tar kopi av $Source ($srcCount tabeller) ..."
    & $dump "--defaults-extra-file=$cnf" --single-transaction --quick --routines --triggers --events --hex-blob `
        --default-character-set=utf8mb4 "--result-file=$file" $Source
    if ($LASTEXITCODE -ne 0) { throw "mariadb-dump feilet (exit $LASTEXITCODE)" }
    Write-Host ("Kopi: {0} ({1:N0} MB)" -f $file, ((Get-Item $file).Length / 1MB))

    $cs = Invoke-Sql "SELECT CONCAT(DEFAULT_CHARACTER_SET_NAME, ' ', DEFAULT_COLLATION_NAME) FROM information_schema.SCHEMATA WHERE SCHEMA_NAME='$Source'"
    $charset, $collation = "$cs".Trim() -split ' '
    if ($existing -gt 0) { Invoke-Sql "DROP DATABASE ``$Target``" | Out-Null }
    Invoke-Sql "CREATE DATABASE ``$Target`` CHARACTER SET $charset COLLATE $collation" | Out-Null

    Write-Host "Leser inn i $Target ..."
    & $mariadb "--defaults-extra-file=$cnf" --default-character-set=utf8mb4 $Target -e ("source " + ($file -replace '\\', '/'))
    if ($LASTEXITCODE -ne 0) { throw "Innlesingen feilet (exit $LASTEXITCODE)" }

    # Samme MariaDB-bruker som hovedserveren, men med tilgang til dev-databasen.
    $hosts = @(Invoke-Sql "SELECT Host FROM mysql.user WHERE User='$AppUser'")
    if ($hosts.Count -eq 0) { Write-Warning "Fant ingen MariaDB-bruker '$AppUser'. Gi den tilgang til $Target selv." }
    foreach ($h in $hosts) {
        Invoke-Sql "GRANT ALL PRIVILEGES ON ``$Target``.* TO '$AppUser'@'$h'" | Out-Null
        Write-Host "Tilgang til $Target for '$AppUser'@'$h'"
    }

    $dstCount = [int](Invoke-Sql "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='$Target'")
    $color = if ($dstCount -eq $srcCount) { 'Green' } else { 'Yellow' }
    Write-Host "Ferdig: $Target har $dstCount av $srcCount tabeller." -ForegroundColor $color
}
finally {
    Remove-Item $cnf -ErrorAction SilentlyContinue
    $plain = $null
}
