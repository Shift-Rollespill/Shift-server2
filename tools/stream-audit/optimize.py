"""
Finner tunge scripts (statisk) og foreslår lettere kode.  Brukes av audit.py.

Metode: hver `while ... do`-løkke i Lua analyseres. Kostnaden estimeres som
    (kall per sekund løkken kjører) x (sum av vekt for tunge natives inne i løkken)
Vekten er et grovt anslag på relativ kostnad per kall, ikke målt tid. Resultatet er en RANGERING
av hvor det er mest å hente, ikke et fasitsvar. Ekte tall får du med `profiler record` i F8 / konsollen.
"""
import os
import re
from collections import defaultdict

SKIP_DIRS = {"node_modules", ".git", "web", "html", "ui", "dist", "stream", "locales", "locale", "tests", "_backup_original",
             "_backup_newui", "archived-stream"}
MAX_FILE = 1_500_000

# (regex, vekt, navn)
WEIGHTS = [
    (r"\bGetGamePool\s*\(", 10, "GetGamePool"),
    (r"\bGetClosest(?:Vehicle|Ped|Object|ObjectOfType)\w*\s*\(", 8, "GetClosest*"),
    (r"\b(?:FindFirst|FindNext)(?:Ped|Vehicle|Object)\s*\(", 6, "FindFirst/Next*"),
    (r"\b(?:StartShapeTest\w+|StartExpensiveSynchronousShapeTestLosProbe)\s*\(", 6, "ShapeTest"),
    (r"\bGetShapeTestResult\w*\s*\(", 2, "GetShapeTestResult"),
    (r"\bGetStreetNameAtCoord\s*\(", 6, "GetStreetNameAtCoord"),
    (r"\bGetNameOfZone\s*\(", 3, "GetNameOfZone"),
    (r"\blib\.callback\.await\s*\(", 12, "lib.callback.await"),
    (r"\blib\.callback\s*\(", 6, "lib.callback"),
    (r"\bSendNUIMessage\s*\(|\bsendNUIMessage\s*\(|\bSendReactMessage\s*\(", 5, "SendNUIMessage"),
    (r"\bTriggerServerEvent\s*\(", 5, "TriggerServerEvent"),
    (r"\bTriggerClientEvent\s*\(\s*-1", 12, "TriggerClientEvent(-1)"),
    (r"\bTriggerClientEvent\s*\(", 4, "TriggerClientEvent"),
    (r"\bTriggerEvent\s*\(", 1.5, "TriggerEvent"),
    (r"\bMySQL\.\w+(?:\.await)?\s*\(", 15, "MySQL"),
    (r"\bjson\.(?:encode|decode)\s*\(", 4, "json"),
    (r"\bGetActivePlayers\s*\(", 2, "GetActivePlayers"),
    (r"\bGetPlayers\s*\(", 3, "GetPlayers"),
    (r"\bSetEntityCoords\w*\s*\(", 3, "SetEntityCoords"),
    (r"\bGetPedBoneCoords\s*\(|\bGetWorldPositionOfEntityBone\s*\(|\bGetEntityBoneIndexByName\s*\(", 2, "BoneCoords"),
    (r"\bEntity\s*\(", 3, "Entity().state"),
    (r"\bLocalPlayer\.state", 2, "LocalPlayer.state"),
    (r"\bexports(?:\.|\[)", 2, "exports"),
    (r"\bDraw(?:Text|Rect|Sprite|Marker|Line|Poly|Text3D)\w*\s*\(", 1, "Draw*"),
    (r"\bGetEntityCoords\s*\(", 0.5, "GetEntityCoords"),
    (r"\bPlayerPedId\s*\(", 0.4, "PlayerPedId"),
    (r"\bGetPlayerPed\s*\(", 0.5, "GetPlayerPed"),
]
WEIGHTS = [(re.compile(rx), w, n) for rx, w, n in WEIGHTS]
WAIT = re.compile(r"\b(?:Citizen\.)?Wait\s*\(\s*([^)]*?)\s*\)")
WHILE = re.compile(r"^\s*while\s+.+\s+do\s*(?:--.*)?$")
DIST = re.compile(r"#\s*\(|GetDistanceBetweenCoords|\bVdist2?\b|:distance|\bdist\w*\s*[<>]")
DRAW = re.compile(r"\bDraw(?:Text|Rect|Sprite|Marker|Line|Poly|Text3D)\w*\s*\(")

# regel-id -> (tittel, hvorfor, tiltak, kode)
RULES = {
    "adaptiv-sleep": (
        "Løkke som kjører hver frame uansett avstand",
        "Wait(0) i en løkke som sjekker avstand betyr at hele løkken (og alle native-kall) kjøres 60+ ganger i sekundet for hver spiller, også når ingenting er i nærheten.",
        "Sov lenge når spilleren er langt unna, og kjør per frame bare når noe faktisk skal tegnes/brukes. Enda bedre: bruk event-drevne soner (lib.points) som ikke koster noe utenfor radius.",
        '''-- Adaptiv sleep: 1000 ms når langt unna, per frame kun i nærheten
CreateThread(function()
    local target = vec3(0.0, 0.0, 0.0)
    while true do
        local sleep = 1000
        local dist = #(GetEntityCoords(cache.ped) - target)
        if dist < 25.0 then
            sleep = 0
            -- tegning / interaksjon her
        elseif dist < 100.0 then
            sleep = 250
        end
        Wait(sleep)
    end
end)

-- Enda lettere (ingen løkke): ox_lib lib.points
local point = lib.points.new({ coords = target, distance = 25.0 })
function point:nearby() --[[ tegn / bruk her, kalles bare når spilleren er innenfor ]] end''',
    ),
    "tungt-sok": (
        "Tunge søke-natives kjøres ofte",
        "GetGamePool / GetClosest* / FindFirst* går gjennom alle entiteter i verdenen. Per frame er det en av de dyreste tingene et klientscript kan gjøre.",
        "Kjør søket sjeldnere (250-1000 ms), cache resultatet, og bruk det cachede verdien mellom søkene.",
        '''-- Cache søket og oppdater sjelden
local closest, closestAt = nil, 0
local function getClosestVehicle()
    local now = GetGameTimer()
    if now - closestAt > 500 then
        closestAt = now
        closest = lib.getClosestVehicle(GetEntityCoords(cache.ped), 6.0, false)  -- ox_lib
    end
    return closest
end''',
    ),
    "playerpedid": (
        "PlayerPedId()/GetEntityCoords gjentas i løkke",
        "PlayerPedId() og GetEntityCoords(ped) kalles flere ganger per frame når én gang er nok.",
        "Hent ped én gang per iterasjon, eller bruk ox_lib sin cache.ped som oppdateres bare når den endres.",
        '''-- Før:  GetEntityCoords(PlayerPedId()) flere steder per frame
-- Etter:
local ped = cache.ped            -- ox_lib, oppdateres automatisk
local coords = GetEntityCoords(ped)   -- én gang per iterasjon, gjenbruk 'coords' ''',
    ),
    "nui-spam": (
        "NUI-meldinger / server-kall i en rask løkke",
        "SendNUIMessage, TriggerServerEvent og callbacks i en løkke som går ofte, serialiserer data og krysser prosessgrenser hver gang.",
        "Send bare når verdien har endret seg, og ikke oftere enn nødvendig (f.eks. 100-250 ms).",
        '''-- Send bare ved endring, og begrens frekvensen
local last, lastAt = nil, 0
local function push(value)
    local now = GetGameTimer()
    if value ~= last and now - lastAt >= 100 then
        last, lastAt = value, now
        SendNUIMessage({ action = 'update', value = value })
    end
end''',
    ),
    "tegn-uten-grense": (
        "Tegning (Draw*) uten avstandsgrense",
        "Draw*-kall per frame uten at det er sjekket at spilleren er i nærheten tegner alltid, selv der det ikke er synlig.",
        "Sjekk avstand først og tegn bare innenfor en rimelig radius; sov ellers.",
        '''-- Tegn bare nær punktet
local sleep = 500
if #(GetEntityCoords(cache.ped) - coords) < 15.0 then
    sleep = 0
    DrawMarker(1, coords.x, coords.y, coords.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 0.5, 255, 255, 255, 120, false, false, 2, false, nil, nil, false)
end
Wait(sleep)''',
    ),
    "statebag": (
        "State bags / exports leses per frame",
        "Entity(x).state og exports.* kalt hver frame er dyrere enn vanlige variabler.",
        "Lytt på endringer med AddStateBagChangeHandler og lagre verdien lokalt, i stedet for å lese hver frame.",
        '''-- Lagre verdien lokalt og oppdater bare når den endres
local fuel = 100.0
AddStateBagChangeHandler('fuel', nil, function(bagName, _, value)
    local entity = GetEntityFromStateBagName(bagName)
    if entity == cache.vehicle then fuel = value end
end)''',
    ),
    "spillerlister": (
        "GetActivePlayers/GetPlayers per frame",
        "Spillerlisten bygges på nytt hver frame.",
        "Cache listen og oppdater den hvert sekund (eller på playerJoining/Dropped).",
        '''local players, playersAt = {}, 0
local function getPlayers()
    if GetGameTimer() - playersAt > 1000 then
        playersAt, players = GetGameTimer(), GetActivePlayers()
    end
    return players
end''',
    ),
    "shapetest": (
        "Raycast/ShapeTest per frame",
        "Hver ShapeTest er en fysikk-spørring. Per frame, for hver spiller, blir det mye.",
        "Begrens til hvert 50-100. ms, og kjør bare når det trengs (siktet, interaksjon).",
        '''-- Raycast maks 10 ganger i sekundet
local lastCast, hit = 0, false
local function castOften(from, to)
    if GetGameTimer() - lastCast >= 100 then
        lastCast = GetGameTimer()
        local handle = StartShapeTestLosProbe(from.x, from.y, from.z, to.x, to.y, to.z, -1, cache.ped, 4)
        local _, h, _, _, _ = GetShapeTestResult(handle)
        hit = h == 1
    end
    return hit
end''',
    ),
    "server-db": (
        "Databasekall i løkke (server)",
        "Spørringer mot databasen i en løkke belaster både serverens tick og MariaDB.",
        "Samle endringer og skriv i batcher (f.eks. hvert 30.-60. sekund), og les fra minnet i mellomtiden.",
        '''-- Samle og skriv i bunter
local dirty = {}
local function markDirty(id, data) dirty[id] = data end
CreateThread(function()
    while true do
        Wait(30000)
        for id, data in pairs(dirty) do
            MySQL.update('UPDATE tabell SET data = ? WHERE id = ?', { json.encode(data), id })
            dirty[id] = nil
        end
    end
end)''',
    ),
}


def indent(line):
    s = line.expandtabs(4)
    return len(s) - len(s.lstrip())


def lua_files(res_dir):
    for dp, dn, fn in os.walk(res_dir):
        dn[:] = [d for d in dn if d.lower() not in SKIP_DIRS]
        for f in fn:
            if f.lower().endswith(".lua"):
                p = os.path.join(dp, f)
                try:
                    if os.path.getsize(p) <= MAX_FILE:
                        yield p
                except OSError:
                    pass


def side_of(path):
    low = path.replace("\\", "/").lower()
    if "/server/" in low or os.path.basename(low).startswith("server") or low.endswith("_server.lua") or low.endswith("sv.lua"):
        return "server"
    return "client"


def freq_for(waits_literal, waits_var, has_wait):
    if waits_literal:
        w = min(waits_literal)
        return 60.0 if w <= 16 else min(60.0, 1000.0 / w)
    if waits_var:
        return 5.0            # sleep-variabel: antar blanding av rolig og aktiv
    return 1.0 if not has_wait else 1.0


def analyze_file(path):
    try:
        lines = open(path, encoding="utf8", errors="ignore").read().splitlines()
    except OSError:
        return []
    clean = []
    for l in lines:
        i = l.find("--")
        clean.append(l[:i] if i >= 0 and "'" not in l[:i] and '"' not in l[:i] else l)

    loops = []
    for n, l in enumerate(clean):
        if WHILE.match(l):
            base = indent(l)
            end = n + 1
            while end < len(clean):
                cl = clean[end]
                if cl.strip() and indent(cl) <= base:
                    break
                end += 1
            loops.append((n, end))

    claimed = set()
    out = []
    for start, end in sorted(loops, key=lambda x: x[1] - x[0]):
        own = [i for i in range(start + 1, end) if i not in claimed]
        claimed.update(range(start, end))
        if not own:
            continue
        body = [clean[i] for i in own]
        base_indent = min((indent(b) for b in body if b.strip()), default=0)
        lit_all, lit_base, var = [], [], False
        for b in body:
            for m in WAIT.finditer(b):
                arg = m.group(1)
                if re.fullmatch(r"\d+", arg):
                    lit_all.append(int(arg))
                    if indent(b) == base_indent:
                        lit_base.append(int(arg))
                else:
                    var = True
        has_wait = bool(lit_all or var)
        waits = lit_base or lit_all
        f = freq_for(waits, var and not waits, has_wait)
        per_frame = bool(lit_base) and min(lit_base) <= 16

        calls = defaultdict(int)
        cost_calls = 0.0
        text = "\n".join(body)
        # Kall på løkkens toppnivå kjøres hver runde (full vekt). Kall inne i if/for-grener kjøres bare noen ganger
        # (f.eks. ved tastetrykk), så de teller 25 %.
        top_text = "\n".join(b for b in body if indent(b) <= base_indent)
        for rx, w, name in WEIGHTS:
            c_all = len(rx.findall(text))
            if c_all:
                c_top = len(rx.findall(top_text))
                calls[name] += c_all
                cost_calls += w * (c_top + 0.25 * (c_all - c_top))
        if not calls or cost_calls <= 0:
            continue
        has_dist = bool(DIST.search(text))
        has_draw = bool(DRAW.search(text))
        loops_info = {
            "file": path, "line": start + 1, "wait": min(waits) if waits else ("var" if var else None),
            "freq": f, "perFrame": per_frame, "cost": round(f * cost_calls, 1),
            "calls": dict(sorted(calls.items(), key=lambda kv: -kv[1])[:6]), "dist": has_dist, "draw": has_draw,
        }
        out.append(loops_info)
    return out


def rules_for(loop, side):
    r = []
    c = loop["calls"]
    hot = loop["freq"] >= 4
    if side == "server":
        if "MySQL" in c and hot:
            r.append("server-db")
        return r
    if loop["perFrame"] and loop["dist"] and (("GetEntityCoords" in c) or ("PlayerPedId" in c)):
        r.append("adaptiv-sleep")
    if hot and any(k in c for k in ("GetGamePool", "GetClosest*", "FindFirst/Next*")):
        r.append("tungt-sok")
    if hot and (c.get("PlayerPedId", 0) + c.get("GetEntityCoords", 0) >= 3):
        r.append("playerpedid")
    if loop["freq"] >= 8 and any(k in c for k in ("SendNUIMessage", "TriggerServerEvent", "lib.callback.await", "lib.callback")):
        r.append("nui-spam")
    if loop["perFrame"] and loop["draw"] and not loop["dist"]:
        r.append("tegn-uten-grense")
    if loop["perFrame"] and any(k in c for k in ("Entity().state", "LocalPlayer.state", "exports")):
        r.append("statebag")
    if loop["perFrame"] and any(k in c for k in ("GetActivePlayers", "GetPlayers")):
        r.append("spillerlister")
    if loop["perFrame"] and "ShapeTest" in c:
        r.append("shapetest")
    return r


def run(active_resources, res_root):
    """Returnerer {resource: {side: {score, loops, rules}}}-liste sortert."""
    result = {}
    for name, d, _ in active_resources:
        agg = {"client": {"score": 0.0, "loops": [], "rules": defaultdict(int), "perFrameLoops": 0},
               "server": {"score": 0.0, "loops": [], "rules": defaultdict(int), "perFrameLoops": 0}}
        for p in lua_files(d):
            side = side_of(p)
            for lp in analyze_file(p):
                lp["file"] = os.path.relpath(lp["file"], res_root).replace("\\", "/")
                a = agg[side]
                a["score"] += lp["cost"]
                a["loops"].append(lp)
                if lp["perFrame"]:
                    a["perFrameLoops"] += 1
                for rid in rules_for(lp, side):
                    a["rules"][rid] += 1
        for side, a in agg.items():
            if a["score"] > 0:
                a["loops"].sort(key=lambda x: -x["cost"])
                result.setdefault(name, {})[side] = {
                    "score": round(a["score"], 1), "perFrameLoops": a["perFrameLoops"],
                    "loops": a["loops"][:6], "rules": dict(a["rules"]),
                }
    return result


def to_markdown(result, top=25):
    lines = ["# Tunge scripts (statisk estimat)\n",
             "Kostnad = anslått vektet native-kall per sekund per spiller (klient) / per server-tick (server). "
             "Dette er en rangering av hvor det er mest å hente, ikke målt CPU-tid. For ekte tall: `profiler record` i F8.\n"]
    for side, label in (("client", "Klient (belaster hver spillers FPS)"), ("server", "Server")):
        rows = sorted(((n, s[side]) for n, s in result.items() if side in s), key=lambda kv: -kv[1]["score"])[:top]
        lines.append(f"\n## {label}\n")
        lines.append("| Score | Ressurs | Løkker hver frame | Hovedgrunn |\n|---:|---|---:|---|")
        for n, a in rows:
            why = ", ".join(RULES[r][0] for r in list(a["rules"])[:2]) or "mange tunge kall"
            lines.append(f"| {a['score']:.0f} | {n} | {a['perFrameLoops']} | {why} |")
        for n, a in rows[:8]:
            lines.append(f"\n### {n} ({side}, score {a['score']:.0f})\n")
            for lp in a["loops"][:3]:
                calls = ", ".join(f"{k} x{v}" for k, v in lp["calls"].items())
                lines.append(f"- `{lp['file']}:{lp['line']}`  Wait({lp['wait']})  ~{lp['freq']:.0f}/s  kostnad {lp['cost']:.0f}  ({calls})")
            for rid in a["rules"]:
                t, why, fix, _ = RULES[rid]
                lines.append(f"  - **{t}**: {fix}")
    lines.append("\n## Lettvekts-kode (kopier og tilpass)\n")
    for rid, (t, why, fix, code) in RULES.items():
        lines.append(f"### {t}\n{why}\n\n**Tiltak:** {fix}\n\n```lua\n{code}\n```\n")
    return "\n".join(lines)
