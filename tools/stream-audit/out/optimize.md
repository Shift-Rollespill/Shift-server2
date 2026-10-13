# Tunge scripts (statisk estimat)

Kostnad = anslått vektet native-kall per sekund per spiller (klient) / per server-tick (server). Dette er en rangering av hvor det er mest å hente, ikke målt CPU-tid. For ekte tall: `profiler record` i F8.


## Klient (belaster hver spillers FPS)

| Score | Ressurs | Løkker hver frame | Hovedgrunn |
|---:|---|---:|---|
| 1954 | nass_carplay | 2 | NUI-meldinger / server-kall i en rask løkke, State bags / exports leses per frame |
| 1763 | sander-test | 3 | PlayerPedId()/GetEntityCoords gjentas i løkke, Løkke som kjører hver frame uansett avstand |
| 1282 | bob74_ipl | 0 | Tunge søke-natives kjøres ofte |
| 825 | scully_emotemenu | 5 | NUI-meldinger / server-kall i en rask løkke, Løkke som kjører hver frame uansett avstand |
| 600 | ultra-keypackhack | 1 | NUI-meldinger / server-kall i en rask løkke |
| 533 | shift_drugs | 2 | Løkke som kjører hver frame uansett avstand, PlayerPedId()/GetEntityCoords gjentas i løkke |
| 525 | ox_lib | 3 | NUI-meldinger / server-kall i en rask løkke, Tegning (Draw*) uten avstandsgrense |
| 487 | shift_evidence | 5 | Tegning (Draw*) uten avstandsgrense, Løkke som kjører hver frame uansett avstand |
| 486 | shift_drugsales | 1 | Løkke som kjører hver frame uansett avstand, Tunge søke-natives kjøres ofte |
| 408 | utility_lib | 10 | Tegning (Draw*) uten avstandsgrense, Løkke som kjører hver frame uansett avstand |
| 397 | shift_police | 3 | Tunge søke-natives kjøres ofte |
| 386 | wasabi_ambulance | 4 | PlayerPedId()/GetEntityCoords gjentas i løkke, NUI-meldinger / server-kall i en rask løkke |
| 381 | shift_properties | 2 | NUI-meldinger / server-kall i en rask løkke |
| 360 | ox_inventory | 2 | NUI-meldinger / server-kall i en rask løkke |
| 324 | safecracker | 3 | Tegning (Draw*) uten avstandsgrense |
| 320 | cdn-fuel | 4 | PlayerPedId()/GetEntityCoords gjentas i løkke, Løkke som kjører hver frame uansett avstand |
| 312 | shift_bilforhandler | 2 | PlayerPedId()/GetEntityCoords gjentas i løkke, Løkke som kjører hver frame uansett avstand |
| 292 | qbx_core | 5 | State bags / exports leses per frame |
| 255 | dolu_tool | 3 | Løkke som kjører hver frame uansett avstand, NUI-meldinger / server-kall i en rask løkke |
| 225 | ultra-voltlab | 1 | NUI-meldinger / server-kall i en rask løkke |
| 220 | shift_multikarakter | 6 | Løkke som kjører hver frame uansett avstand |
| 179 | shift_sit | 4 | Tegning (Draw*) uten avstandsgrense, Løkke som kjører hver frame uansett avstand |
| 177 | lb-tablet | 2 | PlayerPedId()/GetEntityCoords gjentas i løkke, Tegning (Draw*) uten avstandsgrense |
| 161 | illenium-appearance | 0 | NUI-meldinger / server-kall i en rask løkke |
| 152 | shift_smallresources | 1 | NUI-meldinger / server-kall i en rask løkke |

### nass_carplay (client, score 1954)

- `[standalone]/nass_carplay/client/client.lua:161`  Wait(1)  ~60/s  kostnad 976  (exports x4, SendNUIMessage x3, TriggerEvent x1, Entity().state x1, PlayerPedId x1)
- `[standalone]/nass_carplay/client/client.lua:57`  Wait(1)  ~60/s  kostnad 976  (exports x4, SendNUIMessage x3, TriggerEvent x1, Entity().state x1, PlayerPedId x1)
- `[standalone]/nass_carplay/client/client.lua:329`  Wait(300)  ~3/s  kostnad 1  (PlayerPedId x1)
  - **NUI-meldinger / server-kall i en rask løkke**: Send bare når verdien har endret seg, og ikke oftere enn nødvendig (f.eks. 100-250 ms).
  - **State bags / exports leses per frame**: Lytt på endringer med AddStateBagChangeHandler og lagre verdien lokalt, i stedet for å lese hver frame.

### sander-test (client, score 1763)

- `[sanders-ting]/sander-test/client/heli_client.lua:159`  Wait(0)  ~60/s  kostnad 1410  (TriggerServerEvent x18, GetEntityCoords x5)
- `[sanders-ting]/sander-test/client/heli_client.lua:395`  Wait(1)  ~60/s  kostnad 135  (GetEntityCoords x2, TriggerServerEvent x1)
- `[sanders-ting]/sander-test/client/cl_siren.lua:394`  Wait(150)  ~7/s  kostnad 62  (TriggerEvent x8, TriggerServerEvent x5, GetPlayerPed x1)
  - **PlayerPedId()/GetEntityCoords gjentas i løkke**: Hent ped én gang per iterasjon, eller bruk ox_lib sin cache.ped som oppdateres bare når den endres.
  - **Løkke som kjører hver frame uansett avstand**: Sov lenge når spilleren er langt unna, og kjør per frame bare når noe faktisk skal tegnes/brukes. Enda bedre: bruk event-drevne soner (lib.points) som ikke koster noe utenfor radius.
  - **NUI-meldinger / server-kall i en rask løkke**: Send bare når verdien har endret seg, og ikke oftere enn nødvendig (f.eks. 100-250 ms).

### bob74_ipl (client, score 1282)

- `[standalone]/bob74_ipl/dlc_finance/office1.lua:165`  Wait(25)  ~40/s  kostnad 320  (GetClosest* x1)
- `[standalone]/bob74_ipl/dlc_finance/office2.lua:165`  Wait(25)  ~40/s  kostnad 320  (GetClosest* x1)
- `[standalone]/bob74_ipl/dlc_finance/office3.lua:165`  Wait(25)  ~40/s  kostnad 320  (GetClosest* x1)
  - **Tunge søke-natives kjøres ofte**: Kjør søket sjeldnere (250-1000 ms), cache resultatet, og bruk det cachede verdien mellom søkene.

### scully_emotemenu (client, score 825)

- `[standalone]/scully_emotemenu/client/modules/point.lua:18`  Wait(0)  ~60/s  kostnad 480  (ShapeTest x1, GetShapeTestResult x1)
- `[standalone]/scully_emotemenu/client/modules/preview.lua:41`  Wait(0)  ~60/s  kostnad 180  (SetEntityCoords x1)
- `[standalone]/scully_emotemenu/client/main.lua:618`  Wait(0)  ~60/s  kostnad 75  (TriggerServerEvent x1)
  - **NUI-meldinger / server-kall i en rask løkke**: Send bare når verdien har endret seg, og ikke oftere enn nødvendig (f.eks. 100-250 ms).
  - **Løkke som kjører hver frame uansett avstand**: Sov lenge når spilleren er langt unna, og kjør per frame bare når noe faktisk skal tegnes/brukes. Enda bedre: bruk event-drevne soner (lib.points) som ikke koster noe utenfor radius.
  - **Raycast/ShapeTest per frame**: Begrens til hvert 50-100. ms, og kjør bare når det trengs (siktet, interaksjon).

### ultra-keypackhack (client, score 600)

- `[standalone]/ultra-keypackhack/client.lua:392`  Wait(0)  ~60/s  kostnad 600  (SendNUIMessage x8)
  - **NUI-meldinger / server-kall i en rask løkke**: Send bare når verdien har endret seg, og ikke oftere enn nødvendig (f.eks. 100-250 ms).

### shift_drugs (client, score 533)

- `[qbx]/shift_drugs/client/bench_weed.lua:293`  Wait(0)  ~60/s  kostnad 248  (GetEntityCoords x3, lib.callback.await x1, SetEntityCoords x1)
- `[qbx]/shift_drugs/client/growing_weed.lua:69`  Wait(0)  ~60/s  kostnad 225  (lib.callback.await x1, SetEntityCoords x1)
- `[qbx]/shift_drugs/client/growing_weed.lua:595`  Wait(var)  ~5/s  kostnad 60  (lib.callback.await x1)
  - **Løkke som kjører hver frame uansett avstand**: Sov lenge når spilleren er langt unna, og kjør per frame bare når noe faktisk skal tegnes/brukes. Enda bedre: bruk event-drevne soner (lib.points) som ikke koster noe utenfor radius.
  - **PlayerPedId()/GetEntityCoords gjentas i løkke**: Hent ped én gang per iterasjon, eller bruk ox_lib sin cache.ped som oppdateres bare når den endres.
  - **NUI-meldinger / server-kall i en rask løkke**: Send bare når verdien har endret seg, og ikke oftere enn nødvendig (f.eks. 100-250 ms).

### ox_lib (client, score 525)

- `[ox]/ox_lib/resource/interface/client/textui.lua:39`  Wait(0)  ~60/s  kostnad 300  (SendNUIMessage x1)
- `[ox]/ox_lib/imports/raycast/client.lua:51`  Wait(0)  ~60/s  kostnad 120  (GetShapeTestResult x1)
- `[ox]/ox_lib/resource/zoneCreator/client.lua:202`  Wait(0)  ~60/s  kostnad 98  (Draw* x6, GetEntityCoords x1)
  - **NUI-meldinger / server-kall i en rask løkke**: Send bare når verdien har endret seg, og ikke oftere enn nødvendig (f.eks. 100-250 ms).
  - **Tegning (Draw*) uten avstandsgrense**: Sjekk avstand først og tegn bare innenfor en rimelig radius; sov ellers.

### shift_evidence (client, score 487)

- `[qbx]/shift_evidence/client/main.lua:533`  Wait(0)  ~60/s  kostnad 210  (TriggerServerEvent x2, Draw* x2, GetEntityCoords x1)
- `[qbx]/shift_evidence/client/main.lua:3569`  Wait(0)  ~60/s  kostnad 90  (Draw* x4, BoneCoords x1)
- `[qbx]/shift_evidence/client/carwash.lua:81`  Wait(0)  ~60/s  kostnad 62  (TriggerEvent x1, Draw* x1, PlayerPedId x1)
  - **Tegning (Draw*) uten avstandsgrense**: Sjekk avstand først og tegn bare innenfor en rimelig radius; sov ellers.
  - **Løkke som kjører hver frame uansett avstand**: Sov lenge når spilleren er langt unna, og kjør per frame bare når noe faktisk skal tegnes/brukes. Enda bedre: bruk event-drevne soner (lib.points) som ikke koster noe utenfor radius.
  - **NUI-meldinger / server-kall i en rask løkke**: Send bare når verdien har endret seg, og ikke oftere enn nødvendig (f.eks. 100-250 ms).

## Server

| Score | Ressurs | Løkker hver frame | Hovedgrunn |
|---:|---|---:|---|
| 100 | shift_properties | 0 | Databasekall i løkke (server) |
| 46 | shift_evidence | 0 | mange tunge kall |
| 15 | gg_busjob | 0 | mange tunge kall |
| 15 | shift_stress | 0 | mange tunge kall |
| 10 | shift_idcard | 0 | mange tunge kall |
| 5 | shift_drugs | 0 | mange tunge kall |
| 4 | shift_smallresources | 0 | mange tunge kall |
| 3 | shift_moneywash | 0 | mange tunge kall |
| 2 | shift_bilforhandler | 0 | mange tunge kall |
| 2 | shift_fruitos | 0 | mange tunge kall |
| 1 | shift_police | 0 | mange tunge kall |
| 1 | wasabi_ambulance | 0 | mange tunge kall |
| 0 | shift_r68robbery | 0 | mange tunge kall |
| 0 | shift-faktura | 0 | mange tunge kall |
| 0 | shift_banking | 0 | mange tunge kall |
| 0 | utility_lib | 0 | mange tunge kall |
| 0 | ox_target | 0 | mange tunge kall |
| 0 | ps-dispatch | 0 | mange tunge kall |
| 0 | shift_management | 0 | mange tunge kall |

### shift_properties (server, score 100)

- `[qbx]/shift_properties/server/property.lua:351`  Wait(var)  ~5/s  kostnad 100  (exports x4, MySQL x1)
  - **Databasekall i løkke (server)**: Samle endringer og skriv i batcher (f.eks. hvert 30.-60. sekund), og les fra minnet i mellomtiden.

### shift_evidence (server, score 46)

- `[qbx]/shift_evidence/server/main.lua:124`  Wait(None)  ~1/s  kostnad 15  (MySQL x1)
- `[qbx]/shift_evidence/server/main.lua:137`  Wait(None)  ~1/s  kostnad 15  (MySQL x1)
- `[qbx]/shift_evidence/server/main.lua:709`  Wait(300)  ~3/s  kostnad 13  (TriggerClientEvent x1)

### gg_busjob (server, score 15)

- `[qbx]/gg_busjob/core/bridge/framework/es_extended/server.lua:296`  Wait(None)  ~1/s  kostnad 4  (MySQL x1)
- `[qbx]/gg_busjob/core/bridge/framework/qb-core/server.lua:217`  Wait(None)  ~1/s  kostnad 4  (MySQL x1)
- `[qbx]/gg_busjob/core/bridge/framework/qb-core/server.lua:242`  Wait(None)  ~1/s  kostnad 4  (MySQL x1)

### shift_stress (server, score 15)

- `[qbx]/shift_stress/server/hoved.lua:454`  Wait(var)  ~5/s  kostnad 15  (GetPlayers x1)

### shift_idcard (server, score 10)

- `[qbx]/shift_idcard/main/server.lua:362`  Wait(var)  ~5/s  kostnad 10  (exports x1)

### shift_drugs (server, score 5)

- `[qbx]/shift_drugs/server/growing_weed.lua:389`  Wait(var)  ~5/s  kostnad 5  (TriggerClientEvent x1)

### shift_smallresources (server, score 4)

- `[qbx]/shift_smallresources/qbx_afk/server.lua:55`  Wait(1000)  ~1/s  kostnad 4  (exports x2, GetPlayers x1, GetEntityCoords x1, GetPlayerPed x1)

### shift_moneywash (server, score 3)

- `[qbx]/shift_moneywash/server/main.lua:958`  Wait(5000)  ~0/s  kostnad 3  (MySQL x1)

## Lettvekts-kode (kopier og tilpass)

### Løkke som kjører hver frame uansett avstand
Wait(0) i en løkke som sjekker avstand betyr at hele løkken (og alle native-kall) kjøres 60+ ganger i sekundet for hver spiller, også når ingenting er i nærheten.

**Tiltak:** Sov lenge når spilleren er langt unna, og kjør per frame bare når noe faktisk skal tegnes/brukes. Enda bedre: bruk event-drevne soner (lib.points) som ikke koster noe utenfor radius.

```lua
-- Adaptiv sleep: 1000 ms når langt unna, per frame kun i nærheten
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
function point:nearby() --[[ tegn / bruk her, kalles bare når spilleren er innenfor ]] end
```

### Tunge søke-natives kjøres ofte
GetGamePool / GetClosest* / FindFirst* går gjennom alle entiteter i verdenen. Per frame er det en av de dyreste tingene et klientscript kan gjøre.

**Tiltak:** Kjør søket sjeldnere (250-1000 ms), cache resultatet, og bruk det cachede verdien mellom søkene.

```lua
-- Cache søket og oppdater sjelden
local closest, closestAt = nil, 0
local function getClosestVehicle()
    local now = GetGameTimer()
    if now - closestAt > 500 then
        closestAt = now
        closest = lib.getClosestVehicle(GetEntityCoords(cache.ped), 6.0, false)  -- ox_lib
    end
    return closest
end
```

### PlayerPedId()/GetEntityCoords gjentas i løkke
PlayerPedId() og GetEntityCoords(ped) kalles flere ganger per frame når én gang er nok.

**Tiltak:** Hent ped én gang per iterasjon, eller bruk ox_lib sin cache.ped som oppdateres bare når den endres.

```lua
-- Før:  GetEntityCoords(PlayerPedId()) flere steder per frame
-- Etter:
local ped = cache.ped            -- ox_lib, oppdateres automatisk
local coords = GetEntityCoords(ped)   -- én gang per iterasjon, gjenbruk 'coords' 
```

### NUI-meldinger / server-kall i en rask løkke
SendNUIMessage, TriggerServerEvent og callbacks i en løkke som går ofte, serialiserer data og krysser prosessgrenser hver gang.

**Tiltak:** Send bare når verdien har endret seg, og ikke oftere enn nødvendig (f.eks. 100-250 ms).

```lua
-- Send bare ved endring, og begrens frekvensen
local last, lastAt = nil, 0
local function push(value)
    local now = GetGameTimer()
    if value ~= last and now - lastAt >= 100 then
        last, lastAt = value, now
        SendNUIMessage({ action = 'update', value = value })
    end
end
```

### Tegning (Draw*) uten avstandsgrense
Draw*-kall per frame uten at det er sjekket at spilleren er i nærheten tegner alltid, selv der det ikke er synlig.

**Tiltak:** Sjekk avstand først og tegn bare innenfor en rimelig radius; sov ellers.

```lua
-- Tegn bare nær punktet
local sleep = 500
if #(GetEntityCoords(cache.ped) - coords) < 15.0 then
    sleep = 0
    DrawMarker(1, coords.x, coords.y, coords.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 0.5, 255, 255, 255, 120, false, false, 2, false, nil, nil, false)
end
Wait(sleep)
```

### State bags / exports leses per frame
Entity(x).state og exports.* kalt hver frame er dyrere enn vanlige variabler.

**Tiltak:** Lytt på endringer med AddStateBagChangeHandler og lagre verdien lokalt, i stedet for å lese hver frame.

```lua
-- Lagre verdien lokalt og oppdater bare når den endres
local fuel = 100.0
AddStateBagChangeHandler('fuel', nil, function(bagName, _, value)
    local entity = GetEntityFromStateBagName(bagName)
    if entity == cache.vehicle then fuel = value end
end)
```

### GetActivePlayers/GetPlayers per frame
Spillerlisten bygges på nytt hver frame.

**Tiltak:** Cache listen og oppdater den hvert sekund (eller på playerJoining/Dropped).

```lua
local players, playersAt = {}, 0
local function getPlayers()
    if GetGameTimer() - playersAt > 1000 then
        playersAt, players = GetGameTimer(), GetActivePlayers()
    end
    return players
end
```

### Raycast/ShapeTest per frame
Hver ShapeTest er en fysikk-spørring. Per frame, for hver spiller, blir det mye.

**Tiltak:** Begrens til hvert 50-100. ms, og kjør bare når det trengs (siktet, interaksjon).

```lua
-- Raycast maks 10 ganger i sekundet
local lastCast, hit = 0, false
local function castOften(from, to)
    if GetGameTimer() - lastCast >= 100 then
        lastCast = GetGameTimer()
        local handle = StartShapeTestLosProbe(from.x, from.y, from.z, to.x, to.y, to.z, -1, cache.ped, 4)
        local _, h, _, _, _ = GetShapeTestResult(handle)
        hit = h == 1
    end
    return hit
end
```

### Databasekall i løkke (server)
Spørringer mot databasen i en løkke belaster både serverens tick og MariaDB.

**Tiltak:** Samle endringer og skriv i batcher (f.eks. hvert 30.-60. sekund), og les fra minnet i mellomtiden.

```lua
-- Samle og skriv i bunter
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
end)
```
