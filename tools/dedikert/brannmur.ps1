#Requires -RunAsAdministrator
<#
  Brannmur for Shift på den dedikerte serveren (srv14243).
  Kjør i PowerShell som administrator:
    powershell -ExecutionPolicy Bypass -File .\brannmur.ps1

  Trygt å kjøre flere ganger: alle Shift-regler slettes og lages på nytt.

  Låst ute (feil IP i $AdminIPs)? Åpne "Konsoll" i Gigahost-panelet og kjør:
    Get-NetFirewallRule -Group Shift | Remove-NetFirewallRule
    Enable-NetFirewallRule -Group '@FirewallAPI.dll,-28752'
#>

# Offentlige IP-er som skal slippe til på RDP, txAdmin og dev-serveren.
# Finn din egen på https://ifconfig.me. Tom liste = åpent for alle (kun passordbeskyttet).
$AdminIPs = @(
    # '84.212.0.10'   # Kennet hjemme
)

$Group    = 'Shift'
$RdpGroup = '@FirewallAPI.dll,-28752'   # Windows sin innebygde "Eksternt skrivebord"-gruppe (språkuavhengig)

$Admin = if ($AdminIPs.Count) { $AdminIPs } else { 'Any' }

function Add-Rule($Name, $Protocol, $Port, $Remote = 'Any', $Action = 'Allow') {
    New-NetFirewallRule -Group $Group -DisplayName "Shift - $Name" -Direction Inbound -Action $Action `
        -Protocol $Protocol -LocalPort $Port -RemoteAddress $Remote -Profile Any | Out-Null
}

# Alt inn er blokkert med mindre en regel sier noe annet.
Set-NetFirewallProfile -All -Enabled True -DefaultInboundAction Block -DefaultOutboundAction Allow

Get-NetFirewallRule -Group $Group -ErrorAction SilentlyContinue | Remove-NetFirewallRule

# Prod: spill og pma-voice (FXServer sin innebygde mumble) går over samme port.
Add-Rule 'FiveM prod TCP 30120' TCP 30120
Add-Rule 'FiveM prod UDP 30120' UDP 30120

# Dev-server (skjult fra serverlista) - kun for utviklerne.
Add-Rule 'FiveM dev TCP 30121' TCP 30121 $Admin
Add-Rule 'FiveM dev UDP 30121' UDP 30121 $Admin

# Database (3307) og txAdmin (40120/40121) styres av tilgang.ps1 (lokal nettside), ikke herfra.

# RDP. Den innebygde regelen slipper inn alle, så den slås av når vi har en IP-liste.
Add-Rule 'RDP 3389' TCP 3389 $Admin
if ($AdminIPs.Count) {
    Disable-NetFirewallRule -Group $RdpGroup -ErrorAction SilentlyContinue
}

# Stenger kontoen i 15 min etter 10 feil passord - bremser passordgjetting mot RDP.
net accounts /lockoutthreshold:10 /lockoutwindow:15 /lockoutduration:15 | Out-Null

Write-Host ''
Write-Host 'Shift-brannmur satt opp:' -ForegroundColor Green
Get-NetFirewallRule -Group $Group | Sort-Object DisplayName | ForEach-Object {
    $remote = ($_ | Get-NetFirewallAddressFilter).RemoteAddress -join ', '
    '  {0,-6} {1,-32} fra {2}' -f $_.Action, $_.DisplayName, $remote
}
if (-not $AdminIPs.Count) {
    Write-Host ''
    Write-Host 'OBS: $AdminIPs er tom, så RDP, txAdmin og dev er åpne for alle. Legg inn IP-ene og kjør skriptet på nytt.' -ForegroundColor Yellow
}
