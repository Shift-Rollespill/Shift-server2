<#
  Dumper Shift-databasen for flytting til den dedikerte serveren.
  Kjør på VPS-en (fra repo-roten):
    powershell -ExecutionPolicy Bypass -File tools\dedikert\db-eksport.ps1

  Leser tilkoblingen fra server.cfg (mysql_connection_string), så passordet står ikke i skriptet.
  Selve flyttingen: stopp FXServer i txAdmin FØRST, ellers mangler alt som skjer etter dumpen.
#>
param(
    [string]$ServerCfg  = (Join-Path $PSScriptRoot '..\..\server.cfg'),
    [string]$OutDir     = (Join-Path $env:USERPROFILE 'Desktop\shift-migrering'),
    [string]$MariaDbBin
)
$ErrorActionPreference = 'Stop'

# Finn nyeste MariaDB-installasjon (12.2 på VPS-en, 13.0 på den dedikerte) hvis ingen sti er oppgitt.
if (-not $MariaDbBin) {
    $MariaDbBin = Get-ChildItem 'C:\Program Files\MariaDB *\bin' -Directory -ErrorAction SilentlyContinue |
        Sort-Object { [version]($_.Parent.Name -replace '^MariaDB ', '') } -Descending |
        Select-Object -First 1 -ExpandProperty FullName
    if (-not $MariaDbBin) { throw 'Fant ikke MariaDB under C:\Program Files. Oppgi -MariaDbBin.' }
}

$hit = Select-String -Path $ServerCfg -Pattern '^\s*set\s+mysql_connection_string\s+"([^"]+)"' | Select-Object -First 1
if (-not $hit) { throw "Fant ikke mysql_connection_string i $ServerCfg" }
$conn = $hit.Matches[0].Groups[1].Value
if ($conn -notmatch '^mysql://(?<user>[^:@]+)(:(?<pass>[^@]*))?@(?<host>[^:/]+)(:(?<port>\d+))?/(?<db>[^?]+)') {
    throw 'Klarte ikke å lese mysql_connection_string'
}
$db     = $Matches.db
$dbHost = if ($Matches.host -eq 'localhost') { '127.0.0.1' } else { $Matches.host }
$dbPort = if ($Matches.port) { $Matches.port } else { '3306' }

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$stamp = Get-Date -Format 'yyyy-MM-dd_HHmm'
$out   = Join-Path $OutDir ("{0}_{1}.sql" -f $db.ToLower(), $stamp)

# Passordet går via en midlertidig fil i stedet for kommandolinja, og slettes etterpå.
$cnf = Join-Path $env:TEMP "shift-dump-$PID.cnf"
try {
    @(
        '[client]'
        "user=$($Matches.user)"
        "password=`"$([uri]::UnescapeDataString($Matches.pass))`""
        "host=$dbHost"
        "port=$dbPort"
    ) | Set-Content -Path $cnf -Encoding ASCII

    $dumpArgs = @(
        "--defaults-extra-file=$cnf"   # må stå først
        '--single-transaction'         # konsistent dump uten å låse tabellene
        '--quick'
        '--routines', '--triggers', '--events'
        '--hex-blob'
        '--default-character-set=utf8mb4'
        "--result-file=$out"           # ikke > (PowerShell 5.1 ville skrevet UTF-16)
        $db
    )
    & (Join-Path $MariaDbBin 'mariadb-dump.exe') @dumpArgs
    if ($LASTEXITCODE -ne 0) { throw "mariadb-dump feilet (exit $LASTEXITCODE)" }
}
finally {
    Remove-Item $cnf -Force -ErrorAction SilentlyContinue
}

if ((Get-Content $out -Tail 1) -notmatch 'Dump completed') { throw "Dumpen ser avkuttet ut: $out" }

$tables = (Select-String -Path $out -Pattern '^CREATE TABLE' | Measure-Object).Count
$hash   = (Get-FileHash $out -Algorithm SHA256).Hash
"$hash  $(Split-Path $out -Leaf)" | Set-Content -Path "$out.sha256" -Encoding ASCII

Write-Host ''
Write-Host 'Dump ferdig:' -ForegroundColor Green
'  Fil:     {0}' -f $out
'  Størrelse: {0:N1} MB' -f ((Get-Item $out).Length / 1MB)
'  Tabeller: {0}' -f $tables
'  SHA256:  {0}' -f $hash
Write-Host ''
Write-Host 'Kopier .sql og .sha256 til den dedikerte og kjør db-import.ps1 der.'
