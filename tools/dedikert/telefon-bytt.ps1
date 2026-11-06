<#
  Bytter telefon på en serverinstans: iFruit (shift_telefon) eller lb-phone.
    powershell -ExecutionPolicy Bypass -File C:\Shift\prod\tools\dedikert\telefon-bytt.ps1 -Til iFruit
    powershell -ExecutionPolicy Bypass -File C:\Shift\prod\tools\dedikert\telefon-bytt.ps1 -Til lb-phone     (vei tilbake)
    -Mappe C:\Shift\dev   gjør det samme på dev

  Endrer fire filer i mappen (lb-tablet: Config.LBPhone av/på i config\config.lua):
    resources\[ox]\ox_inventory\data\items.lua   hvilken telefon gjenstanden åpner
    server.cfg                                    iFruit: bare lb-tablet og lb-tablet-prop (banken er i iFruit, shift-faktura startes ikke)
                                                  lb-phone: hele [lb]-mappen startes igjen
    instans.cfg                                   setr shift_telefon_aktiv true (bare med iFruit)
  Ingen data slettes. Serveren må restartes etterpå (txAdmin).
#>
param(
    [Parameter(Mandatory)][ValidateSet('iFruit', 'lb-phone')][string]$Til,
    [string]$Mappe = 'C:\Shift\prod'
)
$ErrorActionPreference = 'Stop'
$enc = New-Object Text.UTF8Encoding $false

function Edit-File([string]$Path, [scriptblock]$Change) {
    $old = [IO.File]::ReadAllText($Path, $enc)
    $new = & $Change $old
    if ($new -ne $old) { [IO.File]::WriteAllText($Path, $new, $enc); Write-Host "  endret: $Path" }
    else { Write-Host "  uendret: $Path" }
}

$items    = Join-Path $Mappe 'resources\[ox]\ox_inventory\data\items.lua'
$cfg      = Join-Path $Mappe 'server.cfg'
$instans  = Join-Path $Mappe 'instans.cfg'
$tablet   = Join-Path $Mappe 'resources\[lb]\lb-tablet\config\config.lua'
foreach ($f in $items, $cfg, $instans, $tablet) { if (-not (Test-Path -LiteralPath $f)) { throw "Fant ikke $f" } }
# lb-tablet leser lb-phone sine innstillinger når Config.LBPhone er på, og feiler uten lb-phone.
$tabletOn  = 'Config.LBPhone = true'
$tabletOff = 'Config.LBPhone = false'

$lbItem  = 'export = "lb-phone.UsePhoneItem"'
$ifItem  = 'export = "shift_telefon.UsePhoneItem"'
$lbBlock = 'ensure [lb]'
$ifBlock = @(
    '# Telefon: iFruit (shift_telefon) har tatt over for lb-phone. Tilbake: tools\dedikert\telefon-bytt.ps1 -Til lb-phone',
    'ensure lb-tablet',
    'ensure lb-tablet-prop'
) -join "`r`n"
$aktiv = 'setr shift_telefon_aktiv true'

Write-Host "Bytter $Mappe til $Til ..."
if ($Til -eq 'iFruit') {
    Edit-File $items { param($t) $t.Replace($lbItem, $ifItem) }
    Edit-File $tablet { param($t) $t.Replace($tabletOn, $tabletOff) }
    Edit-File $cfg {
        param($t)
        if ($t.Contains($ifBlock)) { return $t }
        if (-not ([regex]::IsMatch($t, '(?m)^ensure \[lb\](?=\r?$)'))) { throw 'Fant ikke linjen "ensure [lb]" i server.cfg' }
        [regex]::Replace($t, '(?m)^ensure \[lb\](?=\r?$)', $ifBlock.Replace('$', '$$'))
    }
    Edit-File $instans {
        param($t)
        if ([regex]::IsMatch($t, '(?m)^setr shift_telefon_aktiv true')) { return $t }
        $t.TrimEnd("`r", "`n") + "`r`n`r`n# iFruit er telefonen på denne serveren (tools\dedikert\telefon-bytt.ps1).`r`n$aktiv`r`n"
    }
} else {
    Edit-File $items { param($t) $t.Replace($ifItem, $lbItem) }
    Edit-File $tablet { param($t) $t.Replace($tabletOff, $tabletOn) }
    Edit-File $cfg { param($t) $t.Replace($ifBlock, $lbBlock) }
    Edit-File $instans {
        param($t)
        $t = $t.Replace("`r`n`r`n# iFruit er telefonen på denne serveren (tools\dedikert\telefon-bytt.ps1).`r`n$aktiv`r`n", "`r`n")
        [regex]::Replace($t, '(?m)^setr shift_telefon_aktiv true\r?\n', '')
    }
}

$i = [IO.File]::ReadAllText($items, $enc); $c = [IO.File]::ReadAllText($cfg, $enc); $s = [IO.File]::ReadAllText($instans, $enc)
Write-Host ''
Write-Host ('  gjenstand:   ' + $(if ($i.Contains($ifItem)) { 'iFruit' } elseif ($i.Contains($lbItem)) { 'lb-phone' } else { '?' }))
Write-Host ('  server.cfg:  ' + $(if ($c.Contains($ifBlock)) { 'lb-phone og shift-faktura av, lb-tablet på' } elseif ([regex]::IsMatch($c, '(?m)^ensure \[lb\]')) { 'hele [lb] på' } else { '?' }))
Write-Host ('  instans.cfg: ' + $(if ([regex]::IsMatch($s, '(?m)^setr shift_telefon_aktiv true')) { 'iFruit på' } else { 'iFruit av' }))
Write-Host ('  lb-tablet:   ' + $(if ([IO.File]::ReadAllText($tablet, $enc).Contains($tabletOff)) { 'uten lb-phone' } else { 'koblet til lb-phone' }))
Write-Host ''
Write-Host 'Ferdig. Restart serveren i txAdmin for at byttet skal gjelde.' -ForegroundColor Green
