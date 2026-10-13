--[[ ============================================================================
    sander-test • EGNE soner + veinavn  (vei.lua)
    ============================================================================
    EGNE SONER (matcher kartet 100 %):
      Du tegner dine egne soner. Navnet vises som en HUD der du står.
      GTA sine faste sonenavn er skjult (se HIDE_GTA_ZONES under).

      Lag en sone:
        /tegnkart                    - åpne kartet, KLIKK hvert hjørne (enklest)
        /tegnpunkt                   - eller gå rundt og sett hjørner til fots
        /tegnferdig <navn>           - lagre polygon-sonen
        /tegnsirkel <radius> <navn>  - rund sone der du står (radius i meter)
        /slettsone                   - slett sonen du står i
        /soner                       - list alle soner (i F8)

    VEIER (uavhengig lag, kan gå på tvers av soner):
        /settvei <navn>              - døp veien du står på
        /fjernvei                    - tilbakestill veien

    (Alt er admin-styrt – se server/vei_server.lua. /minid for din ID.)
============================================================================ ]]--

----------------------------------------------------------------------------
-- 0) INNSTILLINGER
----------------------------------------------------------------------------
-- Skjul GTA sine egne sonenavn helt (anbefalt for eget kart).
-- Blir det store kartet for tomt, sett denne til false så kommer
-- navnene i AreaNames tilbake på selve kartet.
local HIDE_GTA_ZONES = true

-- Egne soner gjelder NØYAKTIG slik du tegner dem – GTA sine soner ignoreres.
-- ALLE GTA-sonenavn blankes ut (også kart-spesifikke koder, via automatisk
-- skanning). Sonenavnene dine vises KUN på pausekartet (hover med pekeren).
-- (true = gammel oppførsel der navn smøres utover hele GTA-soner)
local USE_GTA_ZONES = false

-- Gul fade-tekst nede til venstre når man krysser en tegnet sonegrense.
-- AV etter ønske – ingen tekst på skjermen i det hele tatt.
local VIS_FADENAVN = false

-- Når flere egne soner overlapper, velges den minste sonen først.
-- Det gjør at f.eks. "Lilletøyen" kan ligge inni "Tøyen" uten at Tøyen vinner.
local OVERLAP_PRIORITY = 'smallest' -- 'smallest' eller 'newest'

-- Innstillinger for fade-teksten (brukes kun om VIS_FADENAVN = true)
local FADE_TIME_MS = 4000                          -- hvor lenge navnet vises
local NAME_X, NAME_Y, NAME_SCALE = 0.013, 0.767, 0.65

----------------------------------------------------------------------------
-- 1) STANDARDNAVN (brukes på det store kartet når HIDE_GTA_ZONES = false,
--    og veinavn/motorvei brukes alltid)
----------------------------------------------------------------------------
local AreaNames = {
    -- ====== MOTORVEIER / STORE VEIER (alltid aktive) ======
    ['LA_PUERTA_FWY']   = 'Ring 3',
    ['OLYMPIC_FWY']     = 'Ring 2',
    ['GREAT_OCEAN_HWY'] = 'E-18',
    ['LS_FREEWAY']      = 'E-6',

    -- ====== SONER (kun aktive når HIDE_GTA_ZONES = false) ======
    ['DOWNT']   = 'Oslo Sentrum',
    ['PBOX']    = 'Grønland',
    ['MIRR']    = 'Grünerløkka',
    ['STRAW']   = 'Gamle Oslo',
    ['ELYSIAN'] = 'Ekeberg',
    ['TERMINA'] = 'Oslo Havn',
    ['AIRP']    = 'Oslo Lufthavn',
    ['RICHM']   = 'Røa',
    ['BURTON']  = 'Majorstua',
    ['VCANA']   = 'Frogner',
    ['CHIL']    = 'Holmenkollen',
    ['CMSW']    = 'Sognsvann',
    ['MTCHIL']  = 'Nordmarka',
    ['SANDY']   = 'Hønefoss',
    ['GRAPES2'] = 'Gol',
    ['GRAPES3'] = 'Jevnaker',
    ['GRAPES4'] = 'Tyrifjorden',
    ['GRAPES5'] = 'Ila Fengsel',
    ['DELPE']   = 'Frogner',
    ['MOVIE']   = 'Frogner',
    ['ROCKF']   = 'Frogner',
    ['MORN']    = 'Frogner',
    ['PBLUFF']  = 'Frogner',
    ['RICHM2']  = 'Stabæk',
    ['ARMYB']   = 'Rena Leir',
    ['GOLF']    = 'Frognerparken',
}

-- Alle sone-koder som skal nulles ut når HIDE_GTA_ZONES = true
local ALL_ZONE_CODES = {
    'AIRP','ALAMO','ALTA','ARMYB','BANHAMC','BANNING','BEACH','BHAMCA','BRADP',
    'BRADT','BURTON','CALAFB','CANNY','CCREAK','CHAMH','CHIL','CHU','CMSW','CYPRE',
    'DAVIS','DELBE','DELPE','DELSOL','DESRT','DOWNT','DTVINE','EAST_V','EBURO',
    'ELGORL','ELYSIAN','GALFISH','GOLF','GRAPES','GREATC','HARMO','HAWICK','HORS',
    'HUMLAB','JAIL','KOREAT','LACT','LAGO','LDAM','LEGSQU','LMESA','LOSPUER','MIRR',
    'MORN','MOVIE','MTCHIL','MTGORDO','MTJOSE','MURRI','NCHU','NOOSE','OCEANA',
    'PALCOV','PALETO','PALFOR','PALHIGH','PALMPOW','PBLUFF','PBOX','PROCOB','RANCHO',
    'RGLEN','RICHM','ROCKF','RTRAK','SANAND','SANCHIA','SANDY','SKID','SLAB','STAD',
    'STRAW','TATAMO','TERMINA','TEXTI','TONGVAH','TONGVAV','VCANA','VESP','VINE',
    'WINDF','WVINE','ZANCUDO','ZP_ORD','ZQ_UAR',
    -- kart-spesifikke koder
    'GRAPES2','GRAPES3','GRAPES4','GRAPES5','RICHM2',
}

----------------------------------------------------------------------------
-- 2) MOTOR (du trenger normalt ikke endre noe under her)
----------------------------------------------------------------------------
local Areas = {}                                  -- egne soner (fra server)
local Roads = {}                                  -- egne veier (fra kart-editoren)
local Overrides = { streets = {} }                -- lagrede veinavn
local Originals = { streets = {} }                -- originale veinavn (for nullstill)
local appliedRoadStreets = {}                     -- gate-hash -> navn vi alt har satt
local applyAreaLabels                             -- defineres lenger nede

local function notify(msg, kind)
    if lib and lib.notify then
        lib.notify({ title = 'Kart', description = msg, type = kind or 'inform' })
    else
        print('[kart] ' .. msg)
    end
end

local function setEntry(key, value)
    Citizen.InvokeNative(GetHashKey('ADD_TEXT_ENTRY'), key, value)
end

-- Påfør sone-etiketter på det store kartet (eller skjul dem)
local function applyZoneLabels()
    if HIDE_GTA_ZONES then
        local isZone = {}
        for _, code in ipairs(ALL_ZONE_CODES) do
            isZone[code] = true
            setEntry(code, ' ')                  -- skjul GTA-sonen
        end
        for k, v in pairs(AreaNames) do
            if not isZone[k] then setEntry(k, v) end  -- behold motorvei-navn osv.
        end
    else
        for k, v in pairs(AreaNames) do setEntry(k, v) end
    end
end

-- ---- veier (gatenavn, settes via hash) ----
local function SetStreetName(hash, value)
    local k = tostring(hash)
    if Originals.streets[k] == nil then
        Originals.streets[k] = GetStreetNameFromHashKey(hash)
    end
    AddTextEntryByHash(hash, value)
end

CreateThread(function()
    applyZoneLabels()
    TriggerServerEvent('sander:zone:request')    -- hent lagrede soner + veinavn
end)

-- Skann hele kartet én gang og blank ut ALLE sone-koder som finnes –
-- også kart-spesifikke koder som ikke står i ALL_ZONE_CODES-lista.
-- Da kan ingen GTA-navn "lyse gjennom" noe sted.
CreateThread(function()
    if not HIDE_GTA_ZONES then return end
    Wait(3000)                                   -- la spilleren laste inn først
    local minX, maxX = -4200.0, 4600.0
    local minY, maxY = -4400.0, 8200.0
    local step = 100.0
    local seen = {}
    local y = minY
    while y <= maxY do
        local x = minX
        while x <= maxX do
            local code = GetNameOfZone(x, y, 30.0)
            if code and code ~= '' and not seen[code] then
                seen[code] = true
                setEntry(code, ' ')
            end
            x = x + step
        end
        Wait(0)                                  -- yield hver rad - 8 rader av gangen ga synlige hakk
        y = y + step
    end
end)

-- Serveren sender oppdatert data (ved oppstart og hver endring)
RegisterNetEvent('sander:zone:sync', function(data)
    data = data or {}
    Areas = data.areas or {}
    local newStreets = data.streets or {}

    -- nullstill veier som ikke lenger er overstyrt
    for k, orig in pairs(Originals.streets) do
        if newStreets[k] == nil then
            AddTextEntryByHash(tonumber(k), orig)
        end
    end
    Overrides.streets = newStreets
    for hStr, value in pairs(Overrides.streets) do
        local h = tonumber(hStr)
        if h then SetStreetName(h, value) end
    end

    Roads = data.roads or {}
    appliedRoadStreets = {}                  -- døp vei-bitene på nytt ved endring
    if applyAreaLabels then applyAreaLabels() end
end)

-- /minid : vis license-ID i F8-konsollen
RegisterNetEvent('sander:zone:showid', function(license)
    print('============================================')
    print('  DIN LICENSE-ID:  ' .. tostring(license))
    print('============================================')
    notify('License-ID skrevet i F8-konsollen', 'inform')
end)

-- Meldinger fra serveren (f.eks. "ingen tilgang")
RegisterNetEvent('sander:zone:notify', function(msg, kind)
    notify(msg, kind)
end)

----------------------------------------------------------------------------
-- 3) VEIER  –  /settvei og /fjernvei
----------------------------------------------------------------------------
RegisterCommand('settvei', function(_, args)
    local name = table.concat(args, ' ')
    if name == '' then notify('Bruk: /settvei <navn>', 'error') return end
    local c    = GetEntityCoords(PlayerPedId())
    local hash = GetStreetNameAtCoord(c.x, c.y, c.z)
    if not hash or hash == 0 then notify('Fant ingen vei her', 'error') return end
    TriggerServerEvent('sander:street:set', hash, name)
    notify(('Vei -> %s'):format(name), 'success')
end, false)

RegisterCommand('fjernvei', function()
    local c    = GetEntityCoords(PlayerPedId())
    local hash = GetStreetNameAtCoord(c.x, c.y, c.z)
    if not hash or hash == 0 then notify('Fant ingen vei her', 'error') return end
    TriggerServerEvent('sander:street:reset', hash)
    notify('Vei tilbakestilt', 'inform')
end, false)

----------------------------------------------------------------------------
-- 4) EGNE SONER  –  tegn, lagre, vis, slett
----------------------------------------------------------------------------
local draw = { points = {} }
local drawBlips = {}

local function clearDrawBlips()
    for _, b in ipairs(drawBlips) do
        if DoesBlipExist(b) then RemoveBlip(b) end
    end
    drawBlips = {}
end

-- Punkt-i-polygon (ray casting, 2D)
local function pointInPoly(px, py, poly)
    local inside, n = false, #poly
    local j = n
    for i = 1, n do
        local xi, yi = poly[i].x, poly[i].y
        local xj, yj = poly[j].x, poly[j].y
        if ((yi > py) ~= (yj > py)) and
           (px < (xj - xi) * (py - yi) / (yj - yi) + xi) then
            inside = not inside
        end
        j = i
    end
    return inside
end

local function polygonArea(poly)
    local sum = 0.0
    local n = #poly
    for i = 1, n do
        local p = poly[i]
        local q = poly[(i % n) + 1]
        sum = sum + (p.x * q.y) - (q.x * p.y)
    end
    return math.abs(sum) * 0.5
end

local function areaSize(a)
    if a.poly then return polygonArea(a.poly) end
    if a.r then return math.pi * a.r * a.r end
    return math.huge
end

local function areaContains(a, x, y)
    if a.poly then
        return pointInPoly(x, y, a.poly)
    elseif a.r then
        local dx, dy = x - a.cx, y - a.cy
        return (dx * dx + dy * dy) <= (a.r * a.r)
    end
    return false
end

-- Finn hvilken egen sone et punkt ligger i
local function findArea(x, y)
    local best, bestScore
    for _, a in ipairs(Areas) do
        if areaContains(a, x, y) then
            local score = OVERLAP_PRIORITY == 'newest' and -(a.id or 0) or areaSize(a)
            if not best or score < bestScore then
                best = a
                bestScore = score
            end
        end
    end
    return best
end

-- Lar andre ressurser (f.eks. shift_hud) spørre om det egendefinerte
-- sonenavnet for et sett koordinater, uten å måtte gå via GTA sitt
-- (her bevisst skjulte, se HIDE_GTA_ZONES) sone-tekstsystem.
-- Returnerer nil når punktet ikke ligger i noen tegnet sone.
exports('GetZoneName', function(coords)
    local area = findArea(coords.x, coords.y)
    return area and area.name or nil
end)

----------------------------------------------------------------------------
-- Egne soner -> etiketter på selve kartet.
-- Finner hvilke GTA-soneflater hver egen sone dekker og setter navnet der,
-- slik at navnet vises på de VANLIGE stedene (pausekartet, nederst til
-- venstre når du kjører inn i området, ved minikartet).
----------------------------------------------------------------------------
local labelRun = 0
applyAreaLabels = function()
    labelRun = labelRun + 1
    local run = labelRun
    CreateThread(function()
        applyZoneLabels()                    -- start med blanke/standard etiketter
        if not USE_GTA_ZONES then return end -- egne soner vises eksakt via fade-navn
        for _, a in ipairs(Areas) do
            local minx, miny, maxx, maxy, test
            if a.poly then
                minx, miny, maxx, maxy = a.poly[1].x, a.poly[1].y, a.poly[1].x, a.poly[1].y
                for _, p in ipairs(a.poly) do
                    if p.x < minx then minx = p.x end
                    if p.y < miny then miny = p.y end
                    if p.x > maxx then maxx = p.x end
                    if p.y > maxy then maxy = p.y end
                end
                test = function(x, y) return pointInPoly(x, y, a.poly) end
            elseif a.r then
                minx, miny = a.cx - a.r, a.cy - a.r
                maxx, maxy = a.cx + a.r, a.cy + a.r
                test = function(x, y)
                    local dx, dy = x - a.cx, y - a.cy
                    return (dx * dx + dy * dy) <= (a.r * a.r)
                end
            end

            if test then
                local found = {}
                -- alltid med: midtpunktet (fanger små soner)
                local rx, ry
                if a.poly then
                    rx, ry = 0.0, 0.0
                    for _, p in ipairs(a.poly) do rx = rx + p.x; ry = ry + p.y end
                    rx, ry = rx / #a.poly, ry / #a.poly
                else
                    rx, ry = a.cx, a.cy
                end
                local ck = GetNameOfZone(rx, ry, 30.0)
                if ck and ck ~= '' then found[ck] = true end

                local span = math.max(maxx - minx, maxy - miny)
                local step = math.max(20.0, span / 60.0)
                local y = miny
                while y <= maxy do
                    local x = minx
                    while x <= maxx do
                        if test(x, y) then
                            local code = GetNameOfZone(x, y, 30.0)
                            if code and code ~= '' then found[code] = true end
                        end
                        x = x + step
                    end
                    if run ~= labelRun then return end  -- nyere synk tar over
                    Wait(0)
                    y = y + step
                end

                for code in pairs(found) do
                    setEntry(code, a.name)
                end
            end
        end
    end)
end

----------------------------------------------------------------------------
-- Egne veier -> ekte gatenavn.
-- Går langs de tegnede linjene og døper gate-bitene i nærheten av
-- spilleren (gate-data er bare pålitelig lastet nær spilleren).
----------------------------------------------------------------------------
-- Ytelse: gjennomgangen kaller GetStreetNameAtCoord for hvert prøvepunkt innen
-- 300 m. Står du stille gir det samme svar hver gang, så den kjøres nå bare
-- når du har flyttet deg 75 m, veilisten er endret, eller det er gått 30 s.
local roadScanX, roadScanY, roadScanCount, roadScanAt, roadScanRef = nil, nil, -1, 0, nil
CreateThread(function()
    while true do
        local pc = GetEntityCoords(PlayerPedId())
        local now = GetGameTimer()
        local dx = roadScanX and pc.x - roadScanX or 0
        local dy = roadScanY and pc.y - roadScanY or 0
        if not roadScanX or dx * dx + dy * dy > 5625.0 or #Roads ~= roadScanCount or Roads ~= roadScanRef or now - roadScanAt > 30000 then
        roadScanX, roadScanY, roadScanCount, roadScanAt, roadScanRef = pc.x, pc.y, #Roads, now, Roads
        for _, road in ipairs(Roads) do
            local pts = road.points or {}
            for i = 1, #pts - 1 do
                local p, q = pts[i], pts[i + 1]
                local dx, dy = q.x - p.x, q.y - p.y
                local len = math.sqrt(dx * dx + dy * dy)
                local steps = math.max(1, math.floor(len / 80.0))
                for s = 0, steps do
                    local x = p.x + dx * (s / steps)
                    local y = p.y + dy * (s / steps)
                    local ddx, ddy = x - pc.x, y - pc.y
                    if (ddx * ddx + ddy * ddy) < 90000.0 then   -- innen 300 m
                        local hash = GetStreetNameAtCoord(x, y, pc.z)
                        if hash and hash ~= 0 and appliedRoadStreets[hash] ~= road.name then
                            AddTextEntryByHash(hash, road.name)
                            appliedRoadStreets[hash] = road.name
                        end
                    end
                end
            end
        end
        end
        Wait(2000)
    end
end)

RegisterCommand('tegnpunkt', function()
    draw.points[#draw.points + 1] = GetEntityCoords(PlayerPedId())
    notify(('Hjørne %d lagt til'):format(#draw.points), 'success')
end, false)

RegisterCommand('tegnangre', function()
    if #draw.points > 0 then
        draw.points[#draw.points] = nil
        local b = drawBlips[#drawBlips]
        if b then
            if DoesBlipExist(b) then RemoveBlip(b) end
            drawBlips[#drawBlips] = nil
        end
        notify(('Fjernet siste hjørne (%d igjen)'):format(#draw.points), 'inform')
    end
end, false)

RegisterCommand('tegnavbryt', function()
    draw.points = {}
    clearDrawBlips()
    notify('Tegning nullstilt', 'inform')
end, false)

RegisterCommand('tegnferdig', function(_, args)
    local name = table.concat(args, ' ')
    if #draw.points < 3 then notify('Trenger minst 3 hjørner', 'error') return end
    if name == '' then notify('Bruk: /tegnferdig <navn>', 'error') return end

    local poly = {}
    for _, p in ipairs(draw.points) do
        poly[#poly + 1] = { x = p.x, y = p.y }
    end
    TriggerServerEvent('sander:area:add', { name = name, poly = poly })
    notify(('Sone "%s" lagret (%d hjørner)'):format(name, #poly), 'success')
    draw.points = {}
    clearDrawBlips()
end, false)

RegisterCommand('tegnsirkel', function(_, args)
    local radius = tonumber(args[1])
    if not radius then notify('Bruk: /tegnsirkel <radius> <navn>', 'error') return end
    if radius <= 0 then notify('Radius må være større enn 0', 'error') return end
    table.remove(args, 1)
    local name = table.concat(args, ' ')
    if name == '' then notify('Bruk: /tegnsirkel <radius> <navn>', 'error') return end

    local c = GetEntityCoords(PlayerPedId())
    TriggerServerEvent('sander:area:add', { name = name, cx = c.x, cy = c.y, r = radius + 0.0 })
    notify(('Rund sone "%s" (r=%dm) lagret'):format(name, math.floor(radius)), 'success')
end, false)

RegisterCommand('slettsone', function()
    local c = GetEntityCoords(PlayerPedId())
    local area = findArea(c.x, c.y)
    if not area then notify('Du står ikke i en egen sone', 'error') return end
    TriggerServerEvent('sander:area:delete', area.id)
    notify(('Sone "%s" slettet'):format(area.name), 'inform')
end, false)

RegisterCommand('soner', function()
    print('===== EGNE SONER (' .. #Areas .. ') =====')
    for _, a in ipairs(Areas) do
        local form = a.poly and (#a.poly .. ' hjørner') or ('sirkel r=' .. math.floor(a.r or 0))
        print(('  [%s] %s  (%s)'):format(tostring(a.id), tostring(a.name), form))
    end
    notify(('%d egne soner (se F8)'):format(#Areas), 'inform')
end, false)

-- ---- 2D-tegning på kartet (klikk waypoints) ----
local mapMode = false
local lastWp  = nil

local function addPointCoord(c)
    draw.points[#draw.points + 1] = c
    local b = AddBlipForCoord(c.x, c.y, c.z)
    SetBlipSprite(b, 1)
    SetBlipColour(b, 5)
    SetBlipScale(b, 0.9)
    SetBlipAsShortRange(b, true)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName(('Punkt %d'):format(#draw.points))
    EndTextCommandSetBlipName(b)
    drawBlips[#drawBlips + 1] = b
    notify(('Punkt %d lagt til'):format(#draw.points), 'success')
end

local function getWaypointCoord()
    local wp = GetFirstBlipInfoId(8)
    if DoesBlipExist(wp) then return GetBlipInfoIdCoord(wp) end
    return nil
end

RegisterCommand('tegnkart', function()
    mapMode = not mapMode
    if mapMode then
        lastWp = getWaypointCoord()
        notify('KART-TEGNING PÅ: åpne kartet og KLIKK for hvert hjørne. Lukk og skriv /tegnferdig <navn>.', 'inform')
    else
        notify('Kart-tegning AV', 'inform')
    end
end, false)

RegisterCommand('tegnwp', function()
    local c = getWaypointCoord()
    if not c then notify('Sett en waypoint på kartet først', 'error') return end
    addPointCoord(c)
end, false)

-- Hvert nye waypoint-klikk mens kartet er åpent blir et hjørne
CreateThread(function()
    while true do
        local sleep = 500
        if mapMode and IsPauseMenuActive() then
            sleep = 150
            local c = getWaypointCoord()
            if c then
                local add = (lastWp == nil)
                if not add then
                    local dx, dy = c.x - lastWp.x, c.y - lastWp.y
                    add = (dx * dx + dy * dy) > 25.0
                end
                if add then
                    lastWp = c
                    addPointCoord(c)
                end
            end
        end
        Wait(sleep)
    end
end)

-- Live-visning av polygonet mens du tegner
CreateThread(function()
    while true do
        local sleep = 500
        local n = #draw.points
        if n > 0 then
            sleep = 0
            for i = 1, n do
                local p = draw.points[i]
                DrawMarker(28, p.x, p.y, p.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                    1.0, 1.0, 1.0, 33, 158, 231, 150, false, false, 2, false, nil, nil, false)
                if n > 1 then
                    local q = draw.points[(i % n) + 1]
                    DrawLine(p.x, p.y, p.z, q.x, q.y, q.z, 33, 158, 231, 200)
                end
            end
            SetTextFont(4)
            SetTextScale(0.42, 0.42)
            SetTextColour(255, 255, 255, 255)
            SetTextOutline()
            BeginTextCommandDisplayText('STRING')
            AddTextComponentSubstringPlayerName(
                ('~b~Tegner sone: ~s~%d hjørner   ~g~/tegnferdig <navn>'):format(n))
            EndTextCommandDisplayText(0.025, 0.80)
        end
        Wait(sleep)
    end
end)

----------------------------------------------------------------------------
-- 5) OMRÅDENAVN (fade-tekst)  –  AV som standard (VIS_FADENAVN øverst).
--    Slås den på, fader navnet inn nede til venstre når du krysser grensa
--    på en tegnet sone.
----------------------------------------------------------------------------
if VIS_FADENAVN then
    local lastAreaId = nil
    local showName   = nil
    local showUntil  = 0

    CreateThread(function()
        while true do
            local c  = GetEntityCoords(PlayerPedId())
            local a  = findArea(c.x, c.y)
            local id = a and a.id or nil
            if id ~= lastAreaId then
                lastAreaId = id
                if a then
                    showName  = a.name
                    showUntil = GetGameTimer() + FADE_TIME_MS
                end
            end
            Wait(250)
        end
    end)

    CreateThread(function()
        while true do
            local now = GetGameTimer()
            if showName and now < showUntil and not IsPauseMenuActive() then
                -- fade inn første 300 ms, fade ut siste 800 ms
                local left  = showUntil - now
                local into  = FADE_TIME_MS - left
                local alpha = 255
                if into < 300 then
                    alpha = math.floor(255 * into / 300)
                elseif left < 800 then
                    alpha = math.floor(255 * left / 800)
                end

                SetTextFont(0)
                SetTextScale(NAME_SCALE, NAME_SCALE)
                SetTextColour(240, 200, 80, alpha)   -- GTA-gul
                SetTextOutline()
                SetTextDropShadow()
                BeginTextCommandDisplayText('STRING')
                AddTextComponentSubstringPlayerName(string.upper(showName))
                EndTextCommandDisplayText(NAME_X, NAME_Y)
                Wait(0)
            else
                Wait(200)
            end
        end
    end)
end

----------------------------------------------------------------------------
-- 5b) PAUSEKART  –  navnet nede til venstre følger kartpekeren.
--     Vi finner hvilken av DINE soner pekeren er over og mater navnet inn
--     i sone-etiketten under pekeren. Feltene rundt pekeren pre-merkes,
--     slik at navnet står klart før du krysser grensa.
----------------------------------------------------------------------------
CreateThread(function()
    if type(GetPauseMapPointerWorldPosition) ~= 'function' then
        print('[kart] GetPauseMapPointerWorldPosition mangler – hover-navn på pausekartet er av')
        return
    end

    -- prøvepunkter rundt pekeren (meter)
    local dirs = {
        { 0.0, 0.0 },
        { 150.0, 0.0 }, { -150.0, 0.0 }, { 0.0, 150.0 }, { 0.0, -150.0 },
        { 110.0, 110.0 }, { -110.0, 110.0 }, { 110.0, -110.0 }, { -110.0, -110.0 },
        { 350.0, 0.0 }, { -350.0, 0.0 }, { 0.0, 350.0 }, { 0.0, -350.0 },
    }
    local applied = {}

    while true do
        if IsPauseMenuActive() then
            local p = GetPauseMapPointerWorldPosition()
            if p and p.x and p.y then
                for i = 1, #dirs do
                    local x, y = p.x + dirs[i][1], p.y + dirs[i][2]
                    local code = GetNameOfZone(x, y, 30.0)
                    if code and code ~= '' then
                        local a = findArea(x, y)
                        local name = a and a.name or ' '
                        if applied[code] ~= name then
                            setEntry(code, name)
                            applied[code] = name
                        end
                    end
                end
            end
            Wait(100)
        else
            applied = {}     -- glem mellomlager når kartet lukkes
            Wait(500)
        end
    end
end)

----------------------------------------------------------------------------
-- 6) /sone  –  debug-verktøy (viser GTA-kode + vei der du står)
----------------------------------------------------------------------------
local hudOn = false

local function drawTxt(x, y, scale, text)
    SetTextFont(4)
    SetTextScale(scale, scale)
    SetTextColour(255, 255, 255, 255)
    SetTextOutline()
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(x, y)
end

RegisterCommand('sone', function()
    hudOn = not hudOn
    notify(hudOn and 'Debug PÅ' or 'Debug AV', hudOn and 'success' or 'inform')
end, false)

CreateThread(function()
    while true do
        local sleep = 500
        if hudOn then
            sleep = 0
            local c = GetEntityCoords(PlayerPedId())
            local key    = GetNameOfZone(c.x, c.y, c.z)
            local street = GetStreetNameFromHashKey(GetStreetNameAtCoord(c.x, c.y, c.z))
            local egen   = findArea(c.x, c.y)
            DrawRect(0.140, 0.110, 0.250, 0.185, 0, 0, 0, 160)
            drawTxt(0.025, 0.035, 0.50, '~b~DEBUG  (/sone for av)')
            drawTxt(0.025, 0.070, 0.42, '~y~EGEN SONE:~s~ ' .. (egen and egen.name or '-'))
            drawTxt(0.025, 0.098, 0.42, '~y~GTA-KODE:~s~ ' .. key)
            drawTxt(0.025, 0.126, 0.42, '~y~VEI:~s~ ' .. street)
            drawTxt(0.025, 0.154, 0.38, ('~y~POS:~s~ %.0f, %.0f'):format(c.x, c.y))
        end
        Wait(sleep)
    end
end)
