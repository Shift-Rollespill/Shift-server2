<#
  Wiper spillerdata og økonomi i hoveddatabasen (qbox_24f80a). Skjemaet blir stående.
  Kjør på den dedikerte serveren MED PROD STOPPET i txAdmin:
    powershell -ExecutionPolicy Bypass -File C:\Shift\prod\tools\dedikert\wipe-prod.ps1

  1. Nekter å kjøre hvis noe lytter på port 30120 (prod kjører).
  2. Tar full sikkerhetskopi til C:\Shift\backup\qbox_24f80a_for_wipe_<tid>.sql.
  3. TRUNCATE på alle tabeller unntatt $Keep (oppsett, kart, priser, staff, bans).
  4. Nullstiller eier/leietaker/nøkler på boligene (properties beholdes).

  Startkapital: tgg_banking_accounts og shift_management_economy blir tomme, så
  shift_management (server/sv_economy.lua) gir alle private bedrifter startkapital fra
  Config.Economy.startCapital ved første oppstart etterpå. Se etter
  "[shift_management:økonomi] ... fikk ... kr i startkapital." i konsollen.

  Tilbake: les inn sikkerhetskopien med db-import.ps1 (eller mariadb ... -e "source fil").
#>
param(
    [string]$Database = 'qbox_24f80a',
    [string]$RootUser = 'root',
    [int]$Port        = 3307,
    [int]$GamePort    = 30120,
    [string]$MariaDbBin,
    [switch]$FromInstans,  # bruk spillserverens DB-bruker fra instans.cfg i stedet for root-passord
    [switch]$SkipBackup,
    [switch]$Yes           # ikke spør om WIPE PROD
)
$ErrorActionPreference = 'Stop'

# Oppsett som IKKE er spillerdata. Alt annet i databasen tømmes.
$Keep = @(
    # Kart og bygg
    'ox_doorlock', 'shift_accesscard_doors',
    'properties', 'properties_doors', 'properties_prices', 'properties_rentprices', 'buildings',
    'shift_bilforhandler_kiosks', 'shift_bilforhandler_showroom', 'shift_bilforhandler_spots',
    'shift_bilutleie_spots', 'dealership_showroom',
    'shift_fruitos_machines', 'shift_fruitos_hidden', 'shift_fruitos_removed',
    'rcore_whiteboard_boards', 'ra_racing_tracks',
    'luxu_admin_blips', 'luxu_admin_zones', 'luxu_admin_props',
    # Menyer, priser og jobboppsett
    'shift_payment_products', 'shift_payment_settings',
    'shift_lienlink_prices', 'lienlink_supply_prices', 'invest_prices',
    'management_outfits', 'lbtablet_mdt_catalog_categories', 'lbtablet_mdt_catalog_items', 'lbtablet_mdt_tags',
    'casino_cache', 'gg_studio_global',
    # Staff, utestengelser og kontoer på lisensnivå
    'luxu_admin_groups', 'luxu_admin_group_members',
    'bans', 'luxu_admin_bans', 'luxu_admin_warnings', 'luxu_admin_player_notes',
    'users', 'multicharacter_slots', 'zsx_multicharacter_slots',
    # Skjemaversjoner (tømmes de, kjører ressursene migreringer på nytt)
    'tgg_banking_metadata', 'telefon_meta'
)

$listening = Get-NetTCPConnection -LocalPort $GamePort -State Listen -ErrorAction SilentlyContinue
if ($listening) {
    $owner = Get-Process -Id $listening[0].OwningProcess -ErrorAction SilentlyContinue
    throw "Noe lytter på port $GamePort ($($owner.ProcessName) pid $($listening[0].OwningProcess)). Stopp prod i txAdmin først."
}

if (-not $MariaDbBin) {
    $MariaDbBin = Get-ChildItem 'C:\Program Files\MariaDB *\bin' -Directory -ErrorAction SilentlyContinue |
        Sort-Object { [version]($_.Parent.Name -replace '^MariaDB ', '') } -Descending |
        Select-Object -First 1 -ExpandProperty FullName
    if (-not $MariaDbBin) { throw 'Fant ikke MariaDB under C:\Program Files. Oppgi -MariaDbBin.' }
}
$mariadb = Join-Path $MariaDbBin 'mariadb.exe'
$dump    = Join-Path $MariaDbBin 'mariadb-dump.exe'

if ($FromInstans) {
    $line = Select-String -Path (Join-Path $PSScriptRoot '..\..\instans.cfg') -Pattern 'mysql_connection_string' | Select-Object -First 1
    if ($line.Line -notmatch 'mysql://([^:@]+):([^@]*)@[^:/]+:(\d+)/([^?"]+)') { throw 'Fant ikke mysql_connection_string i instans.cfg.' }
    $RootUser, $plain, $Port = $Matches[1], [Uri]::UnescapeDataString($Matches[2]), [int]$Matches[3]
    if ($Matches[4] -ne $Database) { throw "instans.cfg peker på $($Matches[4]), ikke $Database." }
} else {
    $secure = Read-Host "Passord for MariaDB-brukeren $RootUser" -AsSecureString
    $plain  = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure))
}

New-Item -ItemType Directory -Force C:\Shift\backup | Out-Null
$file  = "C:\Shift\backup\{0}_for_wipe_{1:yyyy-MM-dd_HHmm}.sql" -f $Database, (Get-Date)
$cnf   = Join-Path $env:TEMP "shift-wipe-$PID.cnf"
$batch = Join-Path $env:TEMP "shift-wipe-$PID.sql"

function Invoke-Sql([string]$Sql) {
    $r = & $mariadb "--defaults-extra-file=$cnf" '--default-character-set=utf8mb4' -N -B $Database -e $Sql
    if ($LASTEXITCODE -ne 0) { throw "SQL feilet: $Sql" }
    $r
}

try {
    @('[client]', "user=$RootUser", "password=$plain", 'host=127.0.0.1', "port=$Port") |
        Set-Content -Path $cnf -Encoding ASCII

    $tables = @(Invoke-Sql "SELECT table_name FROM information_schema.tables WHERE table_schema='$Database' AND table_type='BASE TABLE' ORDER BY table_name")
    if ($tables.Count -eq 0) { throw "Fant ingen tabeller i $Database." }
    $wipe = @($tables | Where-Object { $Keep -notcontains $_ })
    $kept = @($tables | Where-Object { $Keep -contains $_ })

    if ($SkipBackup) { Write-Warning 'Hopper over sikkerhetskopi.'; $file = '(ingen)' } else {
    Write-Host "Tar full sikkerhetskopi av $Database ($($tables.Count) tabeller) ..."
    & $dump "--defaults-extra-file=$cnf" --single-transaction --quick --routines --triggers --events --hex-blob `
        --default-character-set=utf8mb4 "--result-file=$file" $Database
    if ($LASTEXITCODE -ne 0) { throw "mariadb-dump feilet (exit $LASTEXITCODE)" }
    $tail = Get-Content $file -Tail 1
    if ($tail -notmatch 'Dump completed') { throw "Sikkerhetskopien ser ufullstendig ut ($file). Avbryter." }
    Write-Host ("Kopi: {0} ({1:N1} MB)" -f $file, ((Get-Item $file).Length / 1MB)) -ForegroundColor Green
    }

    Write-Host ''
    Write-Host "Beholdes ($($kept.Count)): $($kept -join ', ')" -ForegroundColor Cyan
    Write-Host "Tømmes: $($wipe.Count) tabeller" -ForegroundColor Yellow
    $svar = if ($Yes) { 'WIPE PROD' } else { Read-Host "Skriv WIPE PROD for å tømme $($wipe.Count) tabeller i $Database" }
    if ($svar -cne 'WIPE PROD') { Write-Host 'Avbrutt. Ingenting er slettet.'; return }

    $sql = @('SET FOREIGN_KEY_CHECKS=0;')
    $sql += $wipe | ForEach-Object { "TRUNCATE TABLE ``$_``;" }
    if ($kept -contains 'properties') {
        $sql += "UPDATE properties SET ownerid = NULL, renterid = NULL, keyholders = '[]', last_entered = NULL;"
    }
    $sql += 'SET FOREIGN_KEY_CHECKS=1;'
    $sql | Set-Content -Path $batch -Encoding ASCII  # uten BOM, ellers feiler første linje
    & $mariadb "--defaults-extra-file=$cnf" --default-character-set=utf8mb4 $Database -e ("source " + ($batch -replace '\\', '/'))
    if ($LASTEXITCODE -ne 0) { throw "Wipen feilet (exit $LASTEXITCODE). Sikkerhetskopi: $file" }

    $left = Invoke-Sql ("SELECT table_name, table_rows FROM information_schema.tables WHERE table_schema='$Database' AND table_rows > 0 AND table_name NOT IN ('" + ($Keep -join "','") + "')")
    $bank = [int](Invoke-Sql 'SELECT COUNT(*) FROM tgg_banking_accounts')
    $chars = [int](Invoke-Sql 'SELECT COUNT(*) FROM players')
    Write-Host ''
    Write-Host "Ferdig: $($wipe.Count) tabeller tømt. players=$chars, tgg_banking_accounts=$bank." -ForegroundColor Green
    if ($left) { Write-Host "Statistikken viser fortsatt rader i (kan være utdatert estimat): $($left -join '; ')" -ForegroundColor Yellow }
    Write-Host "Start prod i txAdmin. Bedriftene får startkapital automatisk ved oppstart."
    Write-Host "Sikkerhetskopi: $file"
}
finally {
    Remove-Item $cnf, $batch -ErrorAction SilentlyContinue
    $plain = $null
}
