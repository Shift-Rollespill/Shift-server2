<#
  Shift tilgang - lokal nettside som styrer hvilke IP-er som når databasen og txAdmin utenfra.
  Kjør på den dedikerte: dobbeltklikk tilgang.cmd (eller powershell -ExecutionPolicy Bypass -File tilgang.ps1).

  - Lytter bare på 127.0.0.1, så siden kan kun åpnes i nettleseren PÅ serveren (via RDP).
  - Lista lagres i %ProgramData%\ShiftTilgang\tilgang.json (ikke i git), endringer i endringer.log.
  - Brannmurreglene ligger i gruppa "Shift Tilgang". Andre innkommende regler som dekker
    3306/3307/40120/40121 (f.eks. MariaDB-installerens) slås av, ellers ville de gått forbi lista.
  - FiveM (30120/30121) og RDP røres ikke.
#>
param(
    [int]$Port = 47800,
    [string]$DataDir = (Join-Path $env:ProgramData 'ShiftTilgang'),
    [switch]$NoBrowser
)
$ErrorActionPreference = 'Stop'

# Brannmuren krever administrator - start på nytt med UAC om nødvendig.
$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Start-Process powershell -Verb RunAs -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"", '-Port', $Port)
    return
}

$Services = @{
    db      = @{ Navn = 'Database'; Ports = @('3307') }
    txadmin = @{ Navn = 'txAdmin';  Ports = @('40120', '40121') }
}
$ManagedPorts = 3306, 3307, 40120, 40121
$RuleGroup    = 'Shift Tilgang'
$StateFile    = Join-Path $DataDir 'tilgang.json'
$LogFile      = Join-Path $DataDir 'endringer.log'
New-Item -ItemType Directory -Force -Path $DataDir | Out-Null

$script:Disabled  = @()
$script:AppliedAt = $null

function Get-State {
    if (Test-Path $StateFile) {
        $s = Get-Content $StateFile -Raw -Encoding UTF8 | ConvertFrom-Json
        $mode = if ($s.txMode -eq 'liste') { 'liste' } else { 'alle' }
        return [pscustomobject]@{ txMode = $mode; entries = @($s.entries | Where-Object { $_ }) }
    }
    [pscustomobject]@{ txMode = 'alle'; entries = @() }
}

function Save-State {
    $json = [pscustomobject]@{ txMode = $State.txMode; entries = @($State.entries) } | ConvertTo-Json -Depth 5
    [IO.File]::WriteAllText($StateFile, $json, (New-Object Text.UTF8Encoding $false))
}

function Write-Log([string]$Text) {
    Add-Content -Path $LogFile -Value ('{0}  {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm'), $Text) -Encoding UTF8
}

# Godtar én IPv4/IPv6-adresse eller et nett (/16 eller mindre for IPv4). Returnerer normalisert tekst eller $null.
function ConvertTo-IpEntry([string]$Text) {
    $t = "$Text".Trim()
    if ($t -notmatch '^(?<ip>[0-9a-fA-F:.]+)(/(?<len>\d{1,3}))?$') { return $null }
    $ipText = $Matches.ip
    $lenText = $Matches.len
    $addr = $null
    if (-not [Net.IPAddress]::TryParse($ipText, [ref]$addr)) { return $null }
    $v4 = $addr.AddressFamily -eq [Net.Sockets.AddressFamily]::InterNetwork
    if ($v4 -and $ipText -notmatch '^\d{1,3}(\.\d{1,3}){3}$') { return $null }   # TryParse godtar "1" som 0.0.0.1
    if ($addr.Equals([Net.IPAddress]::Any) -or $addr.Equals([Net.IPAddress]::IPv6Any)) { return $null }
    if ($lenText) {
        $len = [int]$lenText
        $min = if ($v4) { 16 } else { 32 }
        $max = if ($v4) { 32 } else { 128 }
        if ($len -lt $min -or $len -gt $max) { return $null }
        return "$addr/$len"
    }
    "$addr"
}

function Add-ServiceRule([string]$Key, $Remote) {
    $svc = $Services[$Key]
    New-NetFirewallRule -Group $RuleGroup -DisplayName ("{0} - {1} {2}" -f $RuleGroup, $svc.Navn, ($svc.Ports -join ',')) `
        -Direction Inbound -Action Allow -Protocol TCP -LocalPort $svc.Ports -RemoteAddress $Remote -Profile Any | Out-Null
}

# Slår av andre innkommende regler som dekker portene våre (allow ville gått forbi lista, block ville stengt den).
function Disable-ConflictingRules {
    $filters = @{}
    foreach ($f in Get-NetFirewallPortFilter -All) { $filters[$f.InstanceID] = $f }
    $off = @()
    foreach ($r in Get-NetFirewallRule -Direction Inbound -Enabled True) {
        if ($r.Group -eq $RuleGroup) { continue }
        $hit = $r.DisplayName -match 'MariaDB|MySQL'
        $f = $filters[$r.Name]
        if (-not $hit -and $f -and ($f.Protocol -eq 'TCP' -or $f.Protocol -eq 'Any')) {
            foreach ($p in @($f.LocalPort)) {
                if ($p -match '^(\d+)(-(\d+))?$') {
                    $lo = [int]$Matches[1]
                    $hi = if ($Matches[3]) { [int]$Matches[3] } else { $lo }
                    if ($ManagedPorts | Where-Object { $_ -ge $lo -and $_ -le $hi }) { $hit = $true; break }
                }
            }
        }
        if ($hit) {
            $r | Disable-NetFirewallRule
            $off += $r.DisplayName
            Write-Log "Slo av overlappende brannmurregel: $($r.DisplayName)"
        }
    }
    $off
}

function Invoke-Apply {
    Get-NetFirewallRule -Group $RuleGroup -ErrorAction SilentlyContinue | Remove-NetFirewallRule
    $db = @($State.entries | Where-Object { $_.db } | ForEach-Object { $_.ip })
    if ($db.Count) { Add-ServiceRule 'db' $db }
    if ($State.txMode -eq 'alle') {
        Add-ServiceRule 'txadmin' 'Any'
    } else {
        $tx = @($State.entries | Where-Object { $_.txadmin } | ForEach-Object { $_.ip })
        if ($tx.Count) { Add-ServiceRule 'txadmin' $tx }
    }
    $script:Disabled  = @(@($script:Disabled) + @(Disable-ConflictingRules) | Where-Object { $_ } | Select-Object -Unique)
    $script:AppliedAt = Get-Date
}

function Get-RdpIps {
    @(Get-NetTCPConnection -LocalPort 3389 -State Established -ErrorAction SilentlyContinue |
        ForEach-Object { $_.RemoteAddress -replace '^::ffff:', '' } |
        Where-Object { $_ -notin '127.0.0.1', '::1' } | Select-Object -Unique)
}

function Get-View([string]$Message, [bool]$Ok) {
    [pscustomobject]@{
        txMode    = $State.txMode
        entries   = @($State.entries)
        rdpIps    = @(Get-RdpIps)
        disabled  = @($script:Disabled)
        appliedAt = if ($script:AppliedAt) { $script:AppliedAt.ToString('HH:mm:ss') } else { $null }
        log       = @(if (Test-Path $LogFile) { Get-Content $LogFile -Tail 15 -Encoding UTF8 | ForEach-Object { "$_" } })   # "$_" fjerner PSPath o.l. som ellers blir med i JSON
        message   = $Message
        ok        = $Ok
    }
}

function Send-Response($Ctx, [int]$Status, [string]$Type, [string]$Body) {
    $bytes = [Text.Encoding]::UTF8.GetBytes($Body)
    $res = $Ctx.Response
    $res.StatusCode = $Status
    $res.ContentType = "$Type; charset=utf-8"
    $res.AddHeader('Cache-Control', 'no-store')
    $res.AddHeader('X-Frame-Options', 'DENY')
    $res.AddHeader('X-Content-Type-Options', 'nosniff')
    $res.ContentLength64 = $bytes.Length
    $res.OutputStream.Write($bytes, 0, $bytes.Length)
    $res.OutputStream.Close()
}

function Find-Entry([string]$Ip) { $State.entries | Where-Object { $_.ip -eq $Ip } | Select-Object -First 1 }
function Test-TxEmpty { -not ($State.entries | Where-Object { $_.txadmin }) }

# Returnerer $false når serveren skal stoppe.
function Invoke-Request($Ctx) {
    $req = $Ctx.Request
    $path = $req.Url.AbsolutePath
    if ($req.Url.Host -ne '127.0.0.1') { Send-Response $Ctx 403 'text/plain' 'Nei'; return $true }
    if ($req.HttpMethod -eq 'GET' -and $path -eq '/') { Send-Response $Ctx 200 'text/html' $Html; return $true }
    # Tokenet står bare i siden over; andre nettsider kan ikke lese det og kommer derfor ikke forbi her.
    if ($req.Headers['X-Shift-Token'] -ne $Token) { Send-Response $Ctx 403 'application/json' '{"error":"Ugyldig token - last siden på nytt"}'; return $true }

    $body = $null
    if ($req.HttpMethod -eq 'POST') {
        $reader = New-Object IO.StreamReader($req.InputStream, [Text.Encoding]::UTF8)
        $raw = $reader.ReadToEnd()
        $reader.Close()
        if ($raw) { $body = $raw | ConvertFrom-Json }
    }

    $msg = $null; $ok = $true; $changed = $false; $keepRunning = $true
    switch ("$($req.HttpMethod) $path") {
        'GET /api/state' { }
        'POST /api/add' {
            $ip = ConvertTo-IpEntry $body.ip
            if (-not $ip) { $msg = 'Ugyldig IP-adresse.'; $ok = $false; break }
            if (Find-Entry $ip) { $msg = "$ip står allerede i lista."; $ok = $false; break }
            $navn = "$($body.navn)".Trim()
            if ($navn.Length -gt 40) { $navn = $navn.Substring(0, 40) }
            $State.entries = @($State.entries) + [pscustomobject]@{
                ip = $ip; navn = $navn; db = [bool]$body.db; txadmin = [bool]$body.txadmin; lagtTil = (Get-Date -Format 'yyyy-MM-dd')
            }
            Write-Log "La til $ip ($navn) database=$([bool]$body.db) txadmin=$([bool]$body.txadmin)"
            $msg = "$ip lagt til."; $changed = $true
        }
        'POST /api/set' {
            $e = Find-Entry "$($body.ip)"
            if (-not $e -or $body.field -notin 'db', 'txadmin') { $msg = 'Fant ikke oppføringen.'; $ok = $false; break }
            $old = $e.($body.field)
            $e.($body.field) = [bool]$body.value
            if ($State.txMode -eq 'liste' -and (Test-TxEmpty)) {
                $e.($body.field) = $old
                $msg = 'Minst én IP må ha txAdmin så lenge txAdmin er låst til lista.'; $ok = $false; break
            }
            Write-Log "Endret $($e.ip): $($body.field)=$([bool]$body.value)"
            $msg = 'Lagret.'; $changed = $true
        }
        'POST /api/remove' {
            $e = Find-Entry "$($body.ip)"
            if (-not $e) { $msg = 'Fant ikke oppføringen.'; $ok = $false; break }
            $rest = @($State.entries | Where-Object { $_.ip -ne $e.ip })
            if ($State.txMode -eq 'liste' -and -not ($rest | Where-Object { $_.txadmin })) {
                $msg = 'Kan ikke fjerne den siste txAdmin-IP-en mens txAdmin er låst til lista.'; $ok = $false; break
            }
            $State.entries = $rest
            Write-Log "Fjernet $($e.ip) ($($e.navn))"
            $msg = "$($e.ip) fjernet."; $changed = $true
        }
        'POST /api/txmode' {
            $mode = if ($body.mode -eq 'liste') { 'liste' } else { 'alle' }
            if ($mode -eq 'liste' -and (Test-TxEmpty)) { $msg = 'Huk av txAdmin på minst én IP først.'; $ok = $false; break }
            $State.txMode = $mode
            Write-Log "txAdmin: $(if ($mode -eq 'liste') { 'bare lista' } else { 'åpen for alle' })"
            $msg = 'Lagret.'; $changed = $true
        }
        'POST /api/stop' { $keepRunning = $false }
        default { Send-Response $Ctx 404 'application/json' '{"error":"Ukjent"}'; return $true }
    }

    if ($changed) {
        Save-State
        Invoke-Apply
        $msg = "$msg Brannmuren er oppdatert."
    }
    Send-Response $Ctx 200 'application/json' ((Get-View $msg $ok) | ConvertTo-Json -Depth 5 -Compress)
    $keepRunning
}

$Html = @'
<!doctype html>
<html lang="no">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Shift tilgang</title>
<style>
:root{
  --bg:#0a0d11;--panel:#11151b;--panel-2:#161b22;--line:#222a34;--line-2:#2c3542;
  --text:#e8edf2;--muted:#8794a3;--faint:#5d6875;
  --accent:#22d3ee;--accent-ink:#03222a;--accent-soft:rgba(34,211,238,.12);
  --ok:#34d399;--ok-soft:rgba(52,211,153,.12);--warn:#fbbf24;--warn-soft:rgba(251,191,36,.12);
  --danger:#f87171;--danger-soft:rgba(248,113,113,.12);
  --radius:12px;
}
*{box-sizing:border-box}
html{color-scheme:dark}
body{margin:0;background:var(--bg);color:var(--text);font:14px/1.5 "Segoe UI Variable Text","Segoe UI",system-ui,sans-serif;-webkit-font-smoothing:antialiased}
main{max-width:960px;margin:0 auto;padding:28px 20px 48px}
.mono{font-family:"Cascadia Mono",Consolas,monospace;font-size:13px}
.muted{color:var(--muted)}
svg{flex:none}

/* Topp */
.top{display:flex;align-items:center;justify-content:space-between;gap:16px;margin-bottom:24px;flex-wrap:wrap}
.brand{display:flex;align-items:center;gap:12px}
.logo{width:40px;height:40px;border-radius:10px;display:grid;place-items:center;background:linear-gradient(135deg,#22d3ee,#0e7490);color:var(--accent-ink);font-weight:800;font-size:18px}
.brand h1{margin:0;font-size:18px;font-weight:650;letter-spacing:-.01em}
.brand p{margin:0;color:var(--muted);font-size:12px}
.pill{display:inline-flex;align-items:center;gap:8px;padding:6px 12px;border:1px solid var(--line);border-radius:99px;background:var(--panel);color:var(--muted);font-size:12px}
.dot{width:8px;height:8px;border-radius:50%;background:var(--faint)}
.pill.ok .dot{background:var(--ok);box-shadow:0 0 0 3px var(--ok-soft)}

/* Tjenestekort */
.services{display:grid;grid-template-columns:1fr 1fr;gap:14px;margin-bottom:14px}
.svc{background:var(--panel);border:1px solid var(--line);border-radius:var(--radius);padding:18px;display:flex;flex-direction:column;gap:14px}
.svc-head{display:flex;align-items:center;gap:12px}
.svc-icon{width:36px;height:36px;border-radius:9px;display:grid;place-items:center;background:var(--accent-soft);color:var(--accent)}
.svc-head h2{margin:0;font-size:15px;font-weight:600}
.svc-head .ports{color:var(--muted);font-size:12px}
.svc-state{display:flex;align-items:baseline;gap:8px}
.svc-state b{font-size:28px;font-weight:650;line-height:1;letter-spacing:-.02em}
.badge{display:inline-flex;align-items:center;gap:6px;padding:3px 9px;border-radius:99px;font-size:12px;font-weight:600}
.badge.ok{background:var(--ok-soft);color:var(--ok)}
.badge.warn{background:var(--warn-soft);color:var(--warn)}
.badge.off{background:var(--danger-soft);color:var(--danger)}

.seg{display:grid;grid-template-columns:1fr 1fr;background:var(--panel-2);border:1px solid var(--line);border-radius:9px;padding:3px}
.seg label{position:relative;text-align:center;padding:7px 8px;border-radius:7px;color:var(--muted);cursor:pointer;font-size:13px;user-select:none}
.seg input{position:absolute;opacity:0;pointer-events:none}
.seg label:has(input:checked){background:var(--line-2);color:var(--text);font-weight:600}
.seg label:has(input:focus-visible){outline:2px solid var(--accent);outline-offset:1px}

/* Kort */
.card{background:var(--panel);border:1px solid var(--line);border-radius:var(--radius);padding:18px;margin-bottom:14px}
.card h3{margin:0 0 14px;font-size:14px;font-weight:600;display:flex;align-items:center;gap:8px}
.count{background:var(--panel-2);border:1px solid var(--line);color:var(--muted);border-radius:99px;padding:0 8px;font-size:12px;font-weight:500}

/* Skjema */
.form{display:grid;grid-template-columns:minmax(170px,1.3fr) minmax(130px,1fr) auto auto;gap:10px;align-items:center}
input[type=text]{width:100%;height:38px;padding:0 12px;border:1px solid var(--line-2);border-radius:8px;background:var(--panel-2);color:var(--text);font:inherit;outline:none;transition:border-color .15s}
input[type=text].mono{font-size:13px}
input[type=text]::placeholder{color:var(--faint)}
input[type=text]:focus{border-color:var(--accent);box-shadow:0 0 0 3px var(--accent-soft)}
.toggles{display:flex;gap:6px}
.tog{position:relative;display:inline-flex;align-items:center;gap:6px;height:38px;padding:0 12px;border:1px solid var(--line-2);border-radius:8px;color:var(--muted);cursor:pointer;user-select:none;font-size:13px}
.tog input{position:absolute;opacity:0;pointer-events:none}
.tog .tick{width:14px;height:14px;border-radius:4px;border:1.5px solid var(--faint);display:grid;place-items:center}
.tog:has(input:checked){border-color:var(--accent);color:var(--text);background:var(--accent-soft)}
.tog:has(input:checked) .tick{background:var(--accent);border-color:var(--accent)}
.tog:has(input:checked) .tick::after{content:"";width:6px;height:3px;border:solid var(--accent-ink);border-width:0 0 2px 2px;transform:rotate(-45deg) translate(1px,-1px)}
.tog:has(input:focus-visible){outline:2px solid var(--accent);outline-offset:1px}

button{font:inherit;cursor:pointer}
.btn{height:38px;display:inline-flex;align-items:center;justify-content:center;gap:6px;padding:0 16px;border-radius:8px;border:1px solid var(--line-2);background:var(--panel-2);color:var(--text);font-weight:600;transition:filter .15s,background .15s}
.btn:hover{filter:brightness(1.15)}
.btn.primary{background:var(--accent);border-color:var(--accent);color:var(--accent-ink)}
.btn.ghost{background:transparent}
.btn:focus-visible,.icon-btn:focus-visible,.suggest button:focus-visible{outline:2px solid var(--accent);outline-offset:2px}

.suggest{display:flex;align-items:center;gap:8px;flex-wrap:wrap;margin-top:12px;font-size:12px;color:var(--muted)}
.suggest button{display:inline-flex;align-items:center;gap:6px;padding:4px 10px;border-radius:99px;border:1px dashed var(--line-2);background:transparent;color:var(--text)}
.suggest button:hover{border-color:var(--accent);color:var(--accent)}

/* Liste */
.list{display:flex;flex-direction:column}
.list-head,.item{display:grid;grid-template-columns:minmax(0,1.4fr) minmax(0,1fr) 92px 92px 40px;gap:12px;align-items:center}
.list-head{padding:0 10px 8px;color:var(--faint);font-size:11px;font-weight:600;text-transform:uppercase;letter-spacing:.06em}
.list-head .c,.item .c{justify-self:center}
.item{padding:10px;border-top:1px solid var(--line);border-radius:8px}
.item:hover{background:var(--panel-2)}
.who{display:flex;align-items:center;gap:10px;min-width:0}
.avatar{width:32px;height:32px;border-radius:50%;display:grid;place-items:center;background:var(--line-2);color:var(--text);font-size:12px;font-weight:700;flex:none}
.who-text{min-width:0}
.who-text b{display:block;font-weight:600;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.who-text span{color:var(--faint);font-size:12px}
.switch{appearance:none;width:36px;height:20px;border-radius:99px;background:var(--line-2);position:relative;cursor:pointer;transition:background .15s;margin:0}
.switch::after{content:"";position:absolute;top:2px;left:2px;width:16px;height:16px;border-radius:50%;background:#cfd6de;transition:transform .15s}
.switch:checked{background:var(--accent)}
.switch:checked::after{transform:translateX(16px);background:#fff}
.switch:focus-visible{outline:2px solid var(--accent);outline-offset:2px}
.icon-btn{width:32px;height:32px;display:grid;place-items:center;border-radius:8px;border:1px solid transparent;background:transparent;color:var(--faint)}
.icon-btn:hover{color:var(--danger);background:var(--danger-soft)}
.empty{padding:28px 10px;text-align:center;color:var(--muted);border-top:1px solid var(--line)}
.empty b{display:block;color:var(--text);margin-bottom:2px}

/* Aktivitet */
details.card{padding:0}
details summary{list-style:none;cursor:pointer;padding:14px 18px;font-weight:600;display:flex;align-items:center;justify-content:space-between}
details summary::-webkit-details-marker{display:none}
details summary .chev{transition:transform .15s;color:var(--muted)}
details[open] summary .chev{transform:rotate(90deg)}
.log{list-style:none;margin:0;padding:0 18px 14px}
.log li{display:grid;grid-template-columns:120px 1fr;gap:12px;padding:6px 0;border-top:1px solid var(--line);font-size:13px}
.log time{color:var(--faint)}
.note{margin:0 18px 14px;padding:10px 12px;border-radius:8px;background:var(--warn-soft);color:var(--warn);font-size:12px}

footer{display:flex;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap;color:var(--faint);font-size:12px;margin-top:6px}

/* Melding */
.toast{position:fixed;left:50%;bottom:24px;transform:translate(-50%,20px);opacity:0;pointer-events:none;display:flex;align-items:center;gap:10px;padding:10px 16px;border-radius:10px;background:var(--panel-2);border:1px solid var(--line-2);box-shadow:0 10px 30px rgba(0,0,0,.4);transition:opacity .2s,transform .2s;max-width:calc(100% - 32px)}
.toast.show{opacity:1;transform:translate(-50%,0)}
.toast .dot{background:var(--ok)}
.toast.err .dot{background:var(--danger)}

@media (max-width:760px){
  .services{grid-template-columns:1fr}
  .form{grid-template-columns:1fr 1fr}
  .form .toggles{grid-column:1/-1}
  .form .btn{grid-column:1/-1}
  .list-head{display:none}
  .item{grid-template-columns:1fr auto auto 40px;row-gap:6px}
  .item .ip{grid-column:1/-1;order:5;padding-left:42px}
}
</style>
</head>
<body>
<main>
  <header class="top">
    <div class="brand">
      <div class="logo">S</div>
      <div><h1>Tilgang</h1><p>Shift · hvem som når databasen og txAdmin utenfra</p></div>
    </div>
    <div class="pill" id="status"><span class="dot"></span><span id="statusText">Laster …</span></div>
  </header>

  <div class="services">
    <article class="svc">
      <div class="svc-head">
        <div class="svc-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><ellipse cx="12" cy="5" rx="8" ry="3"/><path d="M4 5v6c0 1.7 3.6 3 8 3s8-1.3 8-3V5"/><path d="M4 11v6c0 1.7 3.6 3 8 3s8-1.3 8-3v-6"/></svg></div>
        <div><h2>Database</h2><div class="ports mono">TCP 3307</div></div>
      </div>
      <div class="svc-state"><b id="dbCount">0</b><span class="muted" id="dbLabel">IP-er har tilgang</span></div>
      <div><span class="badge off" id="dbBadge">Stengt for alle</span></div>
    </article>

    <article class="svc">
      <div class="svc-head">
        <div class="svc-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="4" width="18" height="16" rx="2"/><path d="m7 9 3 3-3 3M13 15h4"/></svg></div>
        <div><h2>txAdmin</h2><div class="ports mono">TCP 40120 · 40121</div></div>
      </div>
      <div class="seg" role="radiogroup" aria-label="txAdmin-tilgang">
        <label><input type="radio" name="tx" value="alle">Åpen for alle</label>
        <label><input type="radio" name="tx" value="liste">Bare lista</label>
      </div>
      <div><span class="badge warn" id="txBadge">Beskyttet kun av passord</span></div>
    </article>
  </div>

  <section class="card">
    <h3>Gi tilgang</h3>
    <div class="form">
      <input id="ip" type="text" class="mono" placeholder="IP-adresse, f.eks. 203.0.113.10" autocomplete="off" spellcheck="false">
      <input id="navn" type="text" placeholder="Navn" autocomplete="off">
      <div class="toggles">
        <label class="tog"><input id="ndb" type="checkbox" checked><span class="tick"></span>Database</label>
        <label class="tog"><input id="ntx" type="checkbox"><span class="tick"></span>txAdmin</label>
      </div>
      <button class="btn primary" id="add"><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round"><path d="M12 5v14M5 12h14"/></svg>Legg til</button>
    </div>
    <div class="suggest" id="rdp"></div>
  </section>

  <section class="card">
    <h3>IP-er med tilgang <span class="count" id="count">0</span></h3>
    <div class="list">
      <div class="list-head"><span>Navn</span><span>IP</span><span class="c">Database</span><span class="c">txAdmin</span><span></span></div>
      <div id="list"></div>
    </div>
  </section>

  <details class="card" id="activity">
    <summary>Aktivitet <svg class="chev" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="m9 6 6 6-6 6"/></svg></summary>
    <p class="note" id="disabled" hidden></p>
    <ul class="log" id="log"></ul>
  </details>

  <footer>
    <span>Siden virker bare mens PowerShell-vinduet er åpent. Brannmurreglene blir stående når du avslutter.</span>
    <button class="btn ghost" id="stop">Avslutt</button>
  </footer>
</main>

<div class="toast" id="toast" role="status" aria-live="polite"><span class="dot"></span><span id="toastText"></span></div>

<script>
const TOKEN = '__TOKEN__';
const $ = id => document.getElementById(id);

function el(tag, props, ...kids) {
  const e = Object.assign(document.createElement(tag), props || {});
  e.append(...kids);
  return e;
}

async function api(path, body) {
  const r = await fetch(path, {
    method: body ? 'POST' : 'GET',
    headers: { 'X-Shift-Token': TOKEN, 'Content-Type': 'application/json' },
    body: body ? JSON.stringify(body) : undefined
  });
  const d = await r.json();
  if (!r.ok) throw new Error(d.error || ('HTTP ' + r.status));
  return d;
}

let toastTimer;
function toast(text, ok) {
  $('toastText').textContent = text;
  $('toast').className = 'toast show' + (ok ? '' : ' err');
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => { $('toast').className = 'toast' + (ok ? '' : ' err'); }, 3500);
}

function initials(name, ip) {
  const n = (name || '').trim();
  if (!n) return ip.split(/[.:]/).filter(Boolean).pop().slice(-2);
  return n.split(/\s+/).map(w => w[0]).join('').slice(0, 2).toUpperCase();
}

function render(s) {
  const dbIps = s.entries.filter(e => e.db).length;
  const txIps = s.entries.filter(e => e.txadmin).length;

  $('dbCount').textContent = dbIps;
  $('dbLabel').textContent = dbIps === 1 ? 'IP har tilgang' : 'IP-er har tilgang';
  $('dbBadge').className = 'badge ' + (dbIps ? 'ok' : 'off');
  $('dbBadge').textContent = dbIps ? 'Stengt for alle andre' : 'Stengt for alle';

  document.querySelectorAll('input[name=tx]').forEach(r => { r.checked = r.value === s.txMode; });
  const txLocked = s.txMode === 'liste';
  $('txBadge').className = 'badge ' + (txLocked ? 'ok' : 'warn');
  $('txBadge').textContent = txLocked ? (txIps === 1 ? '1 IP slipper inn' : txIps + ' IP-er slipper inn') : 'Beskyttet kun av passord';

  $('count').textContent = s.entries.length;
  const list = $('list');
  list.replaceChildren();
  if (!s.entries.length) {
    list.append(el('div', { className: 'empty' },
      el('b', { textContent: 'Ingen IP-er ennå' }),
      'Legg til en adresse over for å slippe noen inn i databasen.'));
  }
  for (const e of s.entries) {
    const sw = (field, label) => {
      const c = el('input', { type: 'checkbox', className: 'switch', checked: !!e[field], title: label });
      c.setAttribute('aria-label', label + ' for ' + e.ip);
      c.onchange = () => run('/api/set', { ip: e.ip, field, value: c.checked });
      return el('div', { className: 'c' }, c);
    };
    const rm = el('button', { className: 'icon-btn', title: 'Fjern ' + e.ip });
    rm.setAttribute('aria-label', 'Fjern ' + e.ip);
    rm.innerHTML = '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M4 7h16M10 11v6M14 11v6M6 7l1 12a2 2 0 0 0 2 2h6a2 2 0 0 0 2-2l1-12M9 7V4h6v3"/></svg>';
    rm.onclick = () => { if (confirm('Fjerne ' + (e.navn ? e.navn + ' (' + e.ip + ')' : e.ip) + '?')) run('/api/remove', { ip: e.ip }); };
    list.append(el('div', { className: 'item' },
      el('div', { className: 'who' },
        el('div', { className: 'avatar', textContent: initials(e.navn, e.ip) }),
        el('div', { className: 'who-text' },
          el('b', { textContent: e.navn || 'Uten navn' }),
          el('span', { textContent: e.lagtTil ? 'Lagt til ' + e.lagtTil : '' }))),
      el('div', { className: 'ip mono', textContent: e.ip }),
      sw('db', 'Database'), sw('txadmin', 'txAdmin'),
      rm));
  }

  const rdp = $('rdp');
  rdp.replaceChildren();
  const fresh = s.rdpIps.filter(ip => !s.entries.some(e => e.ip === ip));
  if (fresh.length) {
    rdp.append(el('span', { textContent: 'Koblet til med RDP nå:' }));
    for (const ip of fresh) {
      const b = el('button', { className: 'mono' }, '+ ' + ip);
      b.onclick = () => { $('ip').value = ip; $('navn').focus(); };
      rdp.append(b);
    }
  }

  $('status').className = 'pill' + (s.appliedAt ? ' ok' : '');
  $('statusText').textContent = s.appliedAt ? 'Brannmur oppdatert kl. ' + s.appliedAt : 'Ikke brukt ennå';

  $('disabled').hidden = !s.disabled.length;
  $('disabled').textContent = 'Slo av andre regler som overlappet: ' + s.disabled.join(', ');
  $('log').replaceChildren(...s.log.slice().reverse().map(l => {
    const m = l.match(/^(\S+ \S+)\s+(.*)$/);
    return el('li', {}, el('time', { textContent: m ? m[1] : '' }), el('span', { textContent: m ? m[2] : l }));
  }));
}

async function run(path, body) {
  try {
    const s = await api(path, body);
    render(s);
    if (s.message) toast(s.message, s.ok);
    return s;
  } catch (e) {
    toast(e.message, false);
    load();
  }
}

async function load() {
  try { render(await api('/api/state')); } catch (e) { toast(e.message, false); }
}

$('add').onclick = async () => {
  const s = await run('/api/add', { ip: $('ip').value, navn: $('navn').value, db: $('ndb').checked, txadmin: $('ntx').checked });
  if (s && s.ok) { $('ip').value = ''; $('navn').value = ''; $('ip').focus(); }
};
$('ip').onkeydown = $('navn').onkeydown = e => { if (e.key === 'Enter') $('add').click(); };
document.querySelectorAll('input[name=tx]').forEach(r => { r.onchange = () => run('/api/txmode', { mode: r.value }); });
$('stop').onclick = async () => {
  try { await api('/api/stop', {}); } catch (e) {}
  document.querySelector('main').replaceChildren(
    el('header', { className: 'top' }, el('div', { className: 'brand' }, el('div', { className: 'logo', textContent: 'S' }),
      el('div', {}, el('h1', { textContent: 'Avsluttet' }), el('p', { textContent: 'Brannmurreglene er lagret. Du kan lukke fanen.' })))));
};
load();
</script>
</body>
</html>
'@

$bytes = New-Object byte[] 16
[Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
$Token = -join ($bytes | ForEach-Object { $_.ToString('x2') })
$Html  = $Html.Replace('__TOKEN__', $Token)

$State = Get-State
Invoke-Apply   # brannmuren skal alltid matche lista, også etter at noen har tuklet med den

$listener = New-Object Net.HttpListener
$listener.Prefixes.Add("http://127.0.0.1:$Port/")
$listener.Start()
$url = "http://127.0.0.1:$Port/"
Write-Host "Shift tilgang kjører på $url" -ForegroundColor Green
Write-Host 'Lukk dette vinduet (eller trykk Avslutt på siden) når du er ferdig. Reglene blir stående.'
if (-not $NoBrowser) { Start-Process $url }

try {
    $running = $true
    while ($running) {
        $pending = $listener.BeginGetContext($null, $null)
        while (-not $pending.AsyncWaitHandle.WaitOne(500)) { }   # korte ventinger så Ctrl+C virker
        $ctx = $listener.EndGetContext($pending)
        try {
            $running = Invoke-Request $ctx
        } catch {
            Write-Host "Feil: $($_.Exception.Message)" -ForegroundColor Red
            try { Send-Response $ctx 500 'application/json' (@{ error = $_.Exception.Message } | ConvertTo-Json -Compress) } catch { }
        }
    }
} finally {
    $listener.Stop()
    $listener.Close()
}
