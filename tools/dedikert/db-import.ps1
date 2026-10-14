<#
  Leser inn en dump fra db-eksport.ps1 på den dedikerte serveren.
  Kjør som administrator:
    powershell -ExecutionPolicy Bypass -File .\db-import.ps1 -DumpFile C:\Shift\migrering\qbox_24f80a_2026-10-13_1800.sql

  -Database qbox_dev    leser inn i en annen database (f.eks. kopi til dev-serveren)
  -AppUser shift        lager en egen MariaDB-bruker for FXServer, så server.cfg slipper å bruke root
  -Force                overskriver en database som allerede har tabeller
#>
param(
    [Parameter(Mandatory)][string]$DumpFile,
    [string]$Database   = 'qbox_24f80a',
    [string]$RootUser   = 'root',
    [int]$Port          = 3307,
    [string]$MariaDbBin,
    [string]$AppUser,
    [switch]$Force
)
$ErrorActionPreference = 'Stop'

# Finn nyeste MariaDB-installasjon (12.2 på VPS-en, 13.0 på den dedikerte) hvis ingen sti er oppgitt.
if (-not $MariaDbBin) {
    $MariaDbBin = Get-ChildItem 'C:\Program Files\MariaDB *\bin' -Directory -ErrorAction SilentlyContinue |
        Sort-Object { [version]($_.Parent.Name -replace '^MariaDB ', '') } -Descending |
        Select-Object -First 1 -ExpandProperty FullName
    if (-not $MariaDbBin) { throw 'Fant ikke MariaDB under C:\Program Files. Oppgi -MariaDbBin.' }
}
$mariadb = Join-Path $MariaDbBin 'mariadb.exe'

$DumpFile = (Resolve-Path $DumpFile).Path
if (Test-Path "$DumpFile.sha256") {
    $expected = ((Get-Content "$DumpFile.sha256") -split '\s+')[0]
    if ((Get-FileHash $DumpFile -Algorithm SHA256).Hash -ne $expected) { throw 'SHA256 stemmer ikke - fila er skadet under kopiering' }
    Write-Host 'SHA256 OK' -ForegroundColor Green
}

$secure = Read-Host "Passord for MariaDB-brukeren $RootUser" -AsSecureString
$plain  = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure))

$cnf = Join-Path $env:TEMP "shift-import-$PID.cnf"
function Invoke-Sql([string]$Sql, [string]$Db) {
    $a = @("--defaults-extra-file=$cnf", '--default-character-set=utf8mb4', '-N', '-B')
    if ($Db) { $a += $Db }
    $r = & $mariadb @a -e $Sql
    if ($LASTEXITCODE -ne 0) { throw "SQL feilet: $Sql" }
    $r
}

try {
    @('[client]', "user=$RootUser", "password=`"$plain`"", 'host=127.0.0.1', "port=$Port") |
        Set-Content -Path $cnf -Encoding ASCII

    $existing = [int](Invoke-Sql "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='$Database'")
    if ($existing -gt 0 -and -not $Force) {
        throw "Databasen $Database har allerede $existing tabeller. Bruk -Force for å overskrive."
    }

    Invoke-Sql "CREATE DATABASE IF NOT EXISTS ``$Database`` CHARACTER SET utf8mb4" | Out-Null

    Write-Host "Leser inn $DumpFile -> $Database ..."
    Invoke-Sql "source $($DumpFile -replace '\\', '/')" $Database | Out-Null

    $expectedTables = (Select-String -Path $DumpFile -Pattern '^CREATE TABLE' | Measure-Object).Count
    $tables = [int](Invoke-Sql "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='$Database' AND table_type='BASE TABLE'")
    $color = if ($tables -eq $expectedTables) { 'Green' } else { 'Yellow' }
    Write-Host ("Tabeller: {0} av {1} fra dumpen" -f $tables, $expectedTables) -ForegroundColor $color

    if ($AppUser) {
        $bytes = New-Object byte[] 18
        [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
        $pw = [Convert]::ToBase64String($bytes) -replace '[+/=]', 'x'
        Invoke-Sql "CREATE USER IF NOT EXISTS '$AppUser'@'localhost' IDENTIFIED BY '$pw'; ALTER USER '$AppUser'@'localhost' IDENTIFIED BY '$pw'; GRANT ALL PRIVILEGES ON ``$Database``.* TO '$AppUser'@'localhost'; FLUSH PRIVILEGES;" | Out-Null
        Write-Host ''
        Write-Host 'Bruker laget. Legg denne linja i secrets.cfg (ikke i server.cfg):' -ForegroundColor Green
        "set mysql_connection_string `"mysql://${AppUser}:$pw@localhost:$Port/$($Database)?charset=utf8mb4`""
    }
}
finally {
    Remove-Item $cnf -Force -ErrorAction SilentlyContinue
}
