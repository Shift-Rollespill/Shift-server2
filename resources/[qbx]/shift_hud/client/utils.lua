local config = require 'configs.config'

---@param action string The action you wish to target
---@param data any The data you wish to send along with this action
function SendReactMessage(action, data)
    SendNUIMessage({
        action = action,
        data = data
    })
end

---                 North
---     45°           0°           315°
---       \    .- - - - - - -.    /
---          X                 X
---        .'   \           /   '.
---       |        \     /        |
--- West  |           X           |  East
---       |        /     \        |
---        '.   /           \   .'
---          X                 X
---       /    '- - - - - - -'    \
---     135°                      225°
---                 South
---

--- Returns the cardinal or intercardinal direction that the given entity is staring towards, or nil if the entity doesn't exist.
function GetCardinalDirection(entity)
    local heading = GetEntityHeading(entity) % 360

    if heading < 22.5 or heading >= 337.5 then
        return 'N'
    elseif heading >= 22.5 and heading < 67.5 then
        return 'NE'
    elseif heading >= 67.5 and heading < 112.5 then
        return 'E'
    elseif heading >= 112.5 and heading < 157.5 then
        return 'SE'
    elseif heading >= 157.5 and heading < 202.5 then
        return 'S'
    elseif heading >= 202.5 and heading < 247.5 then
        return 'SW'
    elseif heading >= 247.5 and heading < 292.5 then
        return 'W'
    else -- heading >= 292.5 and heading < 337.5
        return 'NW'
    end
end

--- Returns the raw compass heading (0-359) the player camera is staring towards.
function GetCamHeadingDegrees()
    local camRot = GetGameplayCamRot(0)
    return (360.0 - ((camRot.z + 360.0) % 360.0)) % 360.0
end

--- Returns the cardinal or intercardinal direction that the player camera is staring towards.
function GetCamCardinalDirection()
    local heading = GetCamHeadingDegrees()

    if heading < 22.5 or heading >= 337.5 then
        return 'N'
    elseif heading >= 22.5 and heading < 67.5 then
        return 'NØ'
    elseif heading >= 67.5 and heading < 112.5 then
        return 'Ø'
    elseif heading >= 112.5 and heading < 157.5 then
        return 'SØ'
    elseif heading >= 157.5 and heading < 202.5 then
        return 'S'
    elseif heading >= 202.5 and heading < 247.5 then
        return 'SV'
    elseif heading >= 247.5 and heading < 292.5 then
        return 'V'
    else -- heading >= 292.5 and heading < 337.5
        return 'NV'
    end
end

function GetPlayerVoiceMethod(player)
    if PlayerVoiceMethod ~= "radio" then
        PlayerVoiceMethod = MumbleIsPlayerTalking(player) and "voice" or false
    end
    return PlayerVoiceMethod
end

local zoneNames = {
    AIRP = "OSLO LUFTHAVN",
    ALAMO = "MJØSA",
    ALTA = "ALTA",
    ARMYB = "FORT ZANCUDO",
    BANHAMC = "BANHAM CANYON DR",
    BANNING = "BANNING",
    BEACH = "TJUVHOLMEN",
    BHAMCA = "SANDVIKA",
    BRADP = "BRADDOCK PASS",
    BRADT = "BRADDOCK TUNNEL",
    BURTON = "BURTON",
    CALAFB = "CALAFIA BRIDGE",
    CANNY = "RATON CANYON",
    CCREAK = "CASSIDY CREEK",
    CHAMH = "CHAMBERLAIN HILLS",
    CHIL = "VINEWOOD HILLS",
    CHU = "SANDVIKA",
    CMSW = "MARIFJELL",
    CYPRE = "CYPRESS FLATS",
    DAVIS = "ULLEVÅL",
    DELBE = "DEL PERRO BEACH",
    DELPE = "DEL PERRO",
    DELSOL = "LA PUERTA",
    DESRT = "JESSHEIM",
    DOWNT = "SENTRUM",
    DTVINE = "GRÜNERLØKKA",
    EAST_V = "ØSTRE GRÜNERLØKKA",
    EBURO = "EL BURRO HEIGHTS",
    ELGORL = "EL GORDO LIGHTHOUSE",
    ELYSIAN = "AKER BRYGGE",
    GALFISH = "GALILEE",
    GOLF = "GWC AND GOLFING SOCIETY",
    GRAPES = "MINNESUND",
    GREATC = "GREAT CHAPARRAL",
    HARMO = "JESSHEIM",
    HAWICK = "HAWICK",
    HORS = "VINEWOOD RACETRACK",
    HUMLAB = "HUMANE LABS AND RESEARCH",
    JAIL = "BOLINGBROKE PENITENTIARY",
    KOREAT = "LITTLE SEOUL",
    LACT = "LAND ACT RESERVOIR",
    LAGO = "LAGO ZANCUDO",
    LDAM = "LAND ACT DAM",
    LEGSQU = "OSLO TORG",
    LMESA = "LA MESA",
    LOSPUER = "LA PUERTA",
    MIRR = "ENSJØ",
    MORN = "MORNINGWOOD",
    MOVIE = "RICHARDS MAJESTIC",
    MTCHIL = "MARIFJELL",
    MTGORDO = "MOUNT GORDO",
    MTJOSE = "MOUNT JOSIAH",
    MURRI = "MURRIETA HEIGHTS",
    NCHU = "NORDRE SANDVIKA",
    NOOSE = "N.O.O.S.E",
    OCEANA = "OSLOFJORDEN",
    PALCOV = "PALETO COVE",
    PALETO = "GOL",
    PALFOR = "GOLSKOGEN",
    PALHIGH = "PALOMINO HIGHLANDS",
    PALMPOW = "PALMER-TAYLOR POWER STATION",
    PBLUFF = "SANDVIKA RESORT",
    PBOX = "PILLBOX HILL",
    PROCOB = "PROCOPIO BEACH",
    RANCHO = "RANCHO",
    RGLEN = "RICHMAN GLEN",
    RICHM = "RICHMAN",
    ROCKF = "FROGNER",
    RTRAK = "REDWOOD LIGHTS TRACK",
    SANAND = "SAN ANDREAS",
    SANCHIA = "SAN CHIANSKI MOUNTAIN RANGE",
    SANDY = "HØNEFOSS",
    SKID = "SENTRUM POLITISTASJON",
    SLAB = "STAB CITY",
    STAD = "TELENOR ARENA",
    STRAW = "STRAWBERRY",
    TATAMO = "TATAVIAM MOUNTAINS",
    TERMINA = "OSLO HAVN",
    TEXTI = "TEXTILE CITY",
    TONGVAH = "TONGVA HILLS",
    TONGVAV = "TONGVA VALLEY",
    VCANA = "TJUVHOLMEN",
    VESP = "TJUVHOLMEN",
    VINE = "GRÜNERLØKKA",
    WINDF = "RON ALTERNATES WIND FARM",
    WVINE = "VESTRE GRÜNERLØKKA",
    ZANCUDO = "ZANCUDO RIVER",
    ZP_ORT = "OSLO HAVN",
    ZQ_UAR = "DAVIS QUARTZ",
    PROL = "PROLOGUE / NORTH YANKTON",
    ISHeist = "CAYO PERICO ISLAND"
}


local SANDER_TEST_RESOURCE = 'sander-test'

local function GetZoneLabel(coords)
    -- Prefer sander-test's hand-drawn custom zones (exact, admin-placed
    -- polygons/circles) over the broader vanilla-zone-code rename table
    -- below. pcall'd since that resource isn't a hard dependency here — if
    -- it's not running, or the point isn't covered, fall through.
    if GetResourceState(SANDER_TEST_RESOURCE) == 'started' then
        local ok, customName = pcall(function()
            return exports[SANDER_TEST_RESOURCE]:GetZoneName(coords)
        end)
        if ok and customName and customName ~= '' then
            return customName
        end
    end

    local zoneCode = string.upper(GetNameOfZone(coords.x, coords.y, coords.z))
    -- Only ever a custom (Norwegian) name or nothing — never the raw
    -- vanilla GTA zone label, by design.
    return zoneNames[zoneCode]
end

---@param coords? vector3 spillerposisjon hvis kalleren allerede har den
function GetStreet(coords)
    coords = coords or GetEntityCoords(cache.ped)

    local streetHash, crossingRoadHash = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
    local streetName = string.upper(GetStreetNameFromHashKey(streetHash))
    local crossingRoadName = crossingRoadHash and string.upper(GetStreetNameFromHashKey(crossingRoadHash))
    local zone = GetZoneLabel(coords)
    local heading = GetCamCardinalDirection()
    local headingDegrees = GetCamHeadingDegrees()

    return {
        streetName = streetName,
        heading = heading,
        headingDegrees = headingDegrees,
        nextNearestStreet = crossingRoadName,
        zone = zone
    }
end

-- Waypoint sprite id (blip type 8 is always the active GPS route marker).
local WAYPOINT_BLIP_SPRITE = 8
local METERS_PER_MILE = 1609.344
-- Below this distance the waypoint arrow isn't worth showing (you're basically there).
local WAYPOINT_MIN_DISTANCE = 15.0

-- Pil langs GPS-ruten. Alt regnes ut fra selve streken (ikke hvordan bilen
-- peker akkurat nå), så rattbevegelser ikke får pila til å hoppe.
local SAMPLE_START, SAMPLE_STEP, LOOK_AHEAD = 5.0, 10.0, 130.0
local WINDOW = 3            -- 3 punkter = 30 m strekning
local TURN_ANGLE = 45.0     -- så mye streken må svinge før pila viser sving
local BACK_ANGLE = 120.0    -- bilen peker motsatt vei av ruten = snu
local SWITCH_MS = 700       -- ny pil må være stabil så lenge før den vises
local HOLD_MS = 1500        -- og den vises minst så lenge

local lastArrow, lastSwitch = 'up', 0
local candidate, candidateSince = nil, 0

local function signedAngle(ax, ay, bx, by)
    return math.deg(math.atan(ax * by - ay * bx, ax * bx + ay * by))
end

local function dir(a, b)
    local x, y = b.x - a.x, b.y - a.y
    local l = math.sqrt(x * x + y * y)
    if l < 1.0 then return nil end
    return x / l, y / l
end

local function rawArrow()
    local pts = {}
    for d = SAMPLE_START, LOOK_AHEAD + SAMPLE_STEP * WINDOW, SAMPLE_STEP do
        local ok, pos = GetPosAlongGpsTypeRoute(true, d, 0)
        if not ok or not pos or (pos.x == 0.0 and pos.y == 0.0) then break end
        pts[#pts + 1] = pos
    end
    if #pts < WINDOW + 1 then return nil end

    -- Retningen ruten har der du er nå (5 m -> 25 m).
    local bx, by = dir(pts[1], pts[3])
    if not bx then return nil end

    -- Kjører du motsatt vei av ruten?
    local entity = cache.vehicle or cache.ped
    if GetEntitySpeed(entity) > 3.0 then
        local fwd = GetEntityForwardVector(entity)
        if math.abs(signedAngle(fwd.x, fwd.y, bx, by)) > BACK_ANGLE then return 'down' end
    end

    -- Første sted foran der streken svinger mer enn TURN_ANGLE.
    for i = 2, #pts - WINDOW do
        local x, y = dir(pts[i], pts[i + WINDOW])
        if x then
            local angle = signedAngle(bx, by, x, y)
            if math.abs(angle) > TURN_ANGLE then return angle > 0 and 'left' or 'right' end
        end
    end
    return 'up'
end

function RouteArrow()
    local wanted = rawArrow()
    local now = GetGameTimer()
    if not wanted or wanted == lastArrow then
        candidate = nil
        return lastArrow
    end
    if wanted ~= candidate then
        candidate, candidateSince = wanted, now
    elseif now - candidateSince >= SWITCH_MS and now - lastSwitch >= HOLD_MS then
        lastArrow, lastSwitch, candidate = wanted, now, nil
    end
    return lastArrow
end

--- Distance + direction to the active GPS waypoint, pre-formatted for the HUD
--- (nil if no route is set, or the player is already right on top of it).
---@param playerCoords? vector3 spillerposisjon hvis kalleren allerede har den
function GetWaypointRoute(playerCoords)
    if not IsWaypointActive() then return nil end

    local waypointBlip = GetFirstBlipInfoId(WAYPOINT_BLIP_SPRITE)
    if not DoesBlipExist(waypointBlip) then return nil end

    local waypointCoords = GetBlipInfoIdCoord(waypointBlip)
    playerCoords = playerCoords or GetEntityCoords(cache.ped)
    local straight = #(playerCoords - waypointCoords)
    if straight <= WAYPOINT_MIN_DISTANCE then return nil end

    -- Avstanden langs GPS-streken (veien), ikke i luftlinje.
    local distanceMeters = GetGpsBlipRouteLength()
    if not distanceMeters or distanceMeters <= 0 then distanceMeters = straight end

    local distance, unit
    if config.useMPH then
        distance, unit = Round(distanceMeters / METERS_PER_MILE, 2), 'mi'
    else
        distance, unit = Round(distanceMeters / 1000, 2), 'km'
    end

    -- Pila følger selve GPS-streken (se RouteArrow over).
    local direction = RouteArrow()

    return { distance = distance, unit = unit, direction = direction }
end

function CovertRPM(value)
    local percentage = math.ceil(value * 10000 - 2001) / 80
    return math.max(0, math.min(percentage, 100))
end

function ConvertEngineHealthToPercentage(value)
    local percentage = ((value + 4000) / 5000) * 100
    percentage = math.max(0, math.min(percentage, 100))
    return percentage
end

function Round(num, numDecimalPlaces)
    -- Was `math.floor(num + 0.5 * mult)` — missing the *mult before adding
    -- 0.5 and the /mult after flooring, so any call with numDecimalPlaces
    -- set just added e.g. 50 (for 2 places) and floored, always landing
    -- near that offset (this is why waypoint distance always showed ~50).
    -- Only exposed for numDecimalPlaces ~= 0; the nil/0 case (mult = 1) was
    -- always correct, so this doesn't change any existing caller's result.
    local mult = 10 ^ (numDecimalPlaces or 0)
    return math.floor(num * mult + 0.5) / mult
end

-- Native radar and React share the same full-size frame; only React animates its scale.
local mapBox
local mapScale = 0.0
local mapTarget = 0.0
local mapFrom = 0.0
local mapStarted = 0
local MAP_DURATION = 300
-- The minimap.gfx streamed by shift_kart has a 191x136 authored stage.
-- A square native viewport squeezes every blip horizontally by 136/191.
-- Preserve that stage aspect; the clipping texture crops it to the UI circle.
local MINIMAP_STAGE_ASPECT = 191.0 / 136.0
local mapSetupStarted = false
local mapReady = false
local mapPrimed = false
local mapWarming = false
local layoutDirty = true
local SATNAV_HIDE_INTERVAL = 1000

-- Valgfrie tiltak mot at blips og GPS-linjen havner utenfor kartsirkelen. Begge
-- er AV som standard (config.mapClip), og kan byttes live med /kartlab:
--  circleRect: 'minimap'-komponenten far sirkelens kvadratiske rekt i stedet for
--              det brede (stage-aspekt) rektet. Blips og rute klippes av
--              komponentens rekt, ikke av masken, sa de kan ikke lenger ligge i
--              sidefeltene. Pris: blip-ikonene blir smalere (136/191).
--  mask1g:     bytter ogsa ut radarmask1g (som radarmasksm). Andre sirkelkart
--              gjor det samme.
--  circleWidth: bredden pa 'minimap'-komponenten med circleRect, som ganger
--              sirkelens bredde: 1.0 = kvadratisk (klipper best, kartet presses mest),
--              191/136 = det brede originalrektet (ingen presse, ingen klipping).
--              Alt imellom er en avveining mellom de to.
local mapClip = {
    circleRect = type(config.mapClip) == 'table' and config.mapClip.circleRect == true,
    mask1g = type(config.mapClip) == 'table' and config.mapClip.mask1g == true,
    circleWidth = 1.0,
}

local function clampCircleWidth(value)
    value = tonumber(value) or 1.0
    return math.max(1.0, math.min(value, MINIMAP_STAGE_ASPECT))
end
mapClip.circleWidth = clampCircleWidth(type(config.mapClip) == 'table' and config.mapClip.circleWidth)
local mask1gApplied = false

local function applyMask1g()
    if mapClip.mask1g and not mask1gApplied then
        AddReplaceTexture('platform:/textures/graphics', 'radarmask1g',
            'circlemap', 'radarmasksm')
        mask1gApplied = true
    elseif not mapClip.mask1g and mask1gApplied then
        RemoveReplaceTexture('platform:/textures/graphics', 'radarmask1g')
        mask1gApplied = false
    end
end

function GetMapClip()
    return mapClip
end

function SetMapClip(options)
    if type(options) ~= 'table' then return mapClip end
    if options.circleRect ~= nil then mapClip.circleRect = options.circleRect == true end
    if options.mask1g ~= nil then mapClip.mask1g = options.mask1g == true end
    if options.circleWidth ~= nil then mapClip.circleWidth = clampCircleWidth(options.circleWidth) end
    if mapReady then applyMask1g() end
    layoutDirty = true
    return mapClip
end
local MAP_TILE_DICTS = {
    'minimap_0_0', 'minimap_0_1', 'minimap_1_0',
    'minimap_1_1', 'minimap_2_0', 'minimap_2_1',
    'minimap_sea_0_0', 'minimap_sea_0_1', 'minimap_sea_1_0',
    'minimap_sea_1_1', 'minimap_sea_2_0', 'minimap_sea_2_1'
}

local function DrawMapFrame()
    if not mapBox or not mapReady then return end
    local box = mapBox
    -- Resolve the animated screen rectangle for the React overlay (ring,
    -- compass, labels, route badge). GTA's native map uses the full-size box.
    local visible = mapScale > 0.001
    local scale = visible and mapScale or 1.0
    local frame = {
        width = box.width * scale,
        height = box.height * scale,
    }
    frame.left = box.left + (box.width - frame.width) / 2
    frame.top = box.top + (box.height - frame.height) / 2

    SendReactMessage('UPDATE_MINIMAP_BOX', {
        top = frame.top, left = frame.left,
        width = frame.width, height = frame.height,
        scale = 1.0, visibility = visible
    })

    -- The pause map owns the renderer until its closing transition has ended.
    -- Never resize/reload that renderer behind the pause screen.
    if IsPauseMenuActive() or GetPauseMenuState() ~= 0 then
        layoutDirty = true
        return
    end

    -- GTA-kartet har ALLTID full storrelse og vises bare nar ringen er helt
    -- fremme. For ble native-layouten skalert sammen med NUI-animasjonen hver
    -- frame (f.eks. nar telefonen apnes/lukkes), og GTA kunne bli staende med
    -- en mellomstorrelse: kartet ble veldig lite eller veldig stort. Nå er det
    -- bare NUI-ringen som animeres; layouten skrives kun nar den faktisk endres.
    DisplayRadar(mapTarget == 1.0 and mapScale >= 1.0)
    if not layoutDirty then return end

    local width = box.width * MINIMAP_STAGE_ASPECT
    local height = box.height
    local left = box.left + (box.width - width) / 2
    local top = box.top
    -- L/T component positions are offsets inside GTA's safe-zone anchor.
    -- GTA adds the inset; it does not scale the component coordinate space.
    -- Subtract only that inset so the native frame lands on the exact NUI
    -- pixels. Dividing by `safe` caused increasing drift at smaller safe zones.
    local safeInset = (1.0 - GetSafeZoneSize()) / 2.0
    local x = left - safeInset
    local y = top - safeInset
    local w, h = width, height
    if mapClip.circleRect then
        -- Rute og blips klippes av denne rekten. Bredde = sirkelen x circleWidth,
        -- sentrert pa sirkelen (1.0 = kvadratisk, 191/136 = som det brede originalrektet).
        local circleW = box.width * mapClip.circleWidth
        SetMinimapComponentPosition('minimap', 'L', 'T',
            box.left + (box.width - circleW) / 2 - safeInset, y, circleW, h)
    else
        SetMinimapComponentPosition('minimap', 'L', 'T', x, y, w, h)
    end
    SetMinimapComponentPosition('minimap_mask', 'L', 'T', x, y, w, h)
    SetMinimapComponentPosition('minimap_blur', 'L', 'T', x, y, w, h)
    layoutDirty = false
end

function SetMapHudVisible(visible)
    local target = visible and 1.0 or 0.0
    if target == mapTarget then return end
    mapFrom, mapTarget, mapStarted = mapScale, target, GetGameTimer()
end

-- Sann bare naar minikartet er helt fremme: kartet er klart, ringen er ferdig
-- animert inn (samme betingelse som DisplayRadar over) og pausekartet er lukket.
-- Brukes av gpsroute.lua for aa vite naar NUI-linja skal erstatte GTAs egen.
function IsMapHudFullyShown()
    if not mapReady or not mapBox then return false end
    if mapTarget ~= 1.0 or mapScale < 1.0 then return false end
    if IsPauseMenuActive() or GetPauseMenuState() ~= 0 then return false end
    return true
end

local function UpdateMinimapPosition()
    local resX, resY = GetActiveScreenResolution()
    if resX <= 0 or resY <= 0 then return end
    -- The configured render resolution can differ from the aspect ratio GTA
    -- actually presents (stretched/windowed/ultrawide modes). NUI follows the
    -- presented viewport, so use the same runtime aspect for its circle width.
    local aspect = GetAspectRatio(false)
    if not aspect or aspect <= 0 then aspect = resX / resY end
    -- Reference layout inside GTA's safe area: 144px diameter at 720p,
    -- 24px from the right and 45px from the top. NUI receives the resulting
    -- absolute screen frame; native components receive the same frame after
    -- only removing the safe-zone anchor inset in DrawMapFrame.
    local safe = math.max(0.8, math.min(GetSafeZoneSize(), 1.0))
    local safeInset = (1.0 - safe) / 2.0
    local height = 0.2 * safe
    local width = height / aspect
    mapBox = {
        left = 1.0 - safeInset - 0.01875 * safe - width,
        top = safeInset + 0.0625 * safe,
        width = width, height = height }
    layoutDirty = true
    DrawMapFrame()
end

CreateThread(function()
    local wasPaused = false
    while true do
        local paused = IsPauseMenuActive() or GetPauseMenuState() ~= 0
        if mapReady and not paused and not mapWarming then
            -- Close an externally requested expanded radar once. Never enable
            -- it here: the old true/false pulse reloaded map tiles every frame.
            if IsBigmapActive() then
                SetBigmapActive(false, false)
                layoutDirty = true
            end
            if wasPaused then layoutDirty = true end
        end
        wasPaused = paused
        if mapPrimed and mapScale ~= mapTarget then
            local progress = math.min((GetGameTimer() - mapStarted) / MAP_DURATION, 1.0)
            local eased = progress * progress * (3.0 - 2.0 * progress)
            mapScale = mapFrom + (mapTarget - mapFrom) * eased
            if progress == 1.0 then mapScale = mapTarget end
            DrawMapFrame()
        elseif layoutDirty and mapReady and not paused and not mapWarming then
            DrawMapFrame()
        end
        Wait(mapPrimed and mapScale ~= mapTarget and 0 or 50)
    end
end)

function SetupMinimap()
    -- Login and resource-start can both call this. Only one setup/watch loop
    -- may own the radar; duplicate loops used to repeatedly reset it.
    if mapSetupStarted then return mapReady end
    mapSetupStarted = true
    RequestStreamedTextureDict('circlemap', false)
    while not HasStreamedTextureDictLoaded('circlemap') do Wait(100) end
    AddReplaceTexture('platform:/textures/graphics', 'radarmasksm',
        'circlemap', 'radarmasksm')
    AddReplaceTexture('platform:/textures/graphics', 'radarmasklg',
        'circlemap', 'radarmasklg')
    applyMask1g()
    SetMinimapClipType(1)
    minimap = RequestScaleformMovie('minimap')
    while not HasScaleformMovieLoaded(minimap) do Wait(0) end
    -- GTA's satnav sits outside the map mask and duplicates our own route
    -- distance/direction badge. It can be restored after a GPS update, but
    -- checking four times per second is enough; invoking Scaleform every
    -- rendered frame was one of this resource's largest idle costs.
    CreateThread(function()
        while true do
            if mapReady and not IsPauseMenuActive() and GetPauseMenuState() == 0 then
                BeginScaleformMovieMethod(minimap, 'HIDE_SATNAV')
                EndScaleformMovieMethod()
            end
            Wait(SATNAV_HIDE_INTERVAL)
        end
    end)
    -- A one-time initialization is separate from normal visibility/animation.
    -- The mask and scaleform can be loaded before gameplay, but refreshing
    -- the radar here would happen while it is hidden during character select.
    while IsPauseMenuActive() or GetPauseMenuState() ~= 0 do Wait(100) end
    mapReady = true
    UpdateMinimapPosition()
    SetBlipAlpha(GetNorthRadarBlip(), 0)
    -- shift_kart owns zoom and its custom map tiles. Do not override its 1100
    -- with 10 here, which made the map zoom jump between two resources.

    CreateThread(function()
        local lastResX, lastResY = GetActiveScreenResolution()
        local lastSafeZone = GetSafeZoneSize()
        local lastAspect = GetAspectRatio(false)
        while true do
            Wait(500)
            local rx, ry = GetActiveScreenResolution()
            local sz = GetSafeZoneSize()
            local aspect = GetAspectRatio(false)
            if rx ~= lastResX or ry ~= lastResY or sz ~= lastSafeZone
                or math.abs(aspect - lastAspect) > 0.0001 then
                lastResX, lastResY, lastSafeZone = rx, ry, sz
                lastAspect = aspect
                UpdateMinimapPosition()
            end
        end
    end)
    return true
end

function WarmupMinimapAfterSpawn()
    if mapWarming then return end
    if not mapReady then SetupMinimap() end
    mapWarming = true
    mapPrimed = false
    mapScale, mapFrom = 0.0, 0.0
    DrawMapFrame()

    -- Refresh only after the player has spawned and the radar can render.
    -- This has the same effect as the first pause-map round trip without
    -- opening the pause menu or reloading the map on every visibility change.
    while IsPauseMenuActive() or GetPauseMenuState() ~= 0 do Wait(100) end
    -- Feilsoking av gratt kart: stegene kan slas av med /kartlab oppstart (maplab.lua).
    local skip = GetMapStartupSkip and GetMapStartupSkip() or {}
    if not skip.puls then
        DisplayRadar(true)
        SetRadarBigmapEnabled(true, false)
        HideHudAndRadarThisFrame()
        Wait(0)
        SetRadarBigmapEnabled(false, false)
    end

    -- shift_kart streams these atlas dictionaries. Requesting them here
    -- prevents the spawn animation from racing their first GPU upload.
    if not skip.fliser then
        for i = 1, #MAP_TILE_DICTS do
            RequestStreamedTextureDict(MAP_TILE_DICTS[i], false)
        end
    end

    -- Wait for the tiles, with a cap in case a client is missing one. Keep
    -- the native HUD hidden while the radar initializes behind the scene.
    local warmupStarted = GetGameTimer()
    local allTilesLoaded
    repeat
        allTilesLoaded = true
        for i = 1, #MAP_TILE_DICTS do
            if not skip.fliser and not HasStreamedTextureDictLoaded(MAP_TILE_DICTS[i]) then
                allTilesLoaded = false
                break
            end
        end
        HideHudAndRadarThisFrame()
        Wait(0)
    until (allTilesLoaded and GetGameTimer() - warmupStarted >= 250)
        or GetGameTimer() - warmupStarted >= 3000

    TriggerEvent('shift_hud:client:minimapReady')
    -- Flatt kart, fast zoom og utendorskart i MLO-er fra na av (se StartMinimapLock).
    StartMinimapLock()
    -- Skjult til ringen har vokst helt fram (DrawMapFrame viser det da).
    DisplayRadar(false)
    mapStarted = GetGameTimer()
    mapPrimed = true
    mapWarming = false
end

-- Kartlas -----------------------------------------------------------------------
-- GTA endrer selv minikartet hele tiden: det vippes i 3D (i bil og nar du lopper),
-- det zoomer ut i fart og inn nar du gar inn i et bygg, og i MLO-er/interiorer
-- bytter det til et kart over interioret. Alt dette ma overstyres HVER frame
-- (nativene under virker bare for den framen de kalles i), ellers far kartet ikke
-- holde den runde, flate formen sin.
local minimapConfig = type(config.minimap) == 'table' and config.minimap or {}
local MAP_ZOOM = math.floor(math.max(0, math.min(tonumber(minimapConfig.zoom) or 1100, 1400)))
local EXTERIOR_IN_INTERIORS = minimapConfig.exteriorInInteriors ~= false
local INTERIOR_CHECK_INTERVAL = 250
local mapLockStarted = false

function StartMinimapLock()
    if mapLockStarted then return end
    mapLockStarted = true
    CreateThread(function()
        local interior, nextInteriorCheck = 0, 0
        while true do
            if IsPauseMenuActive() then
                -- Pausekartet styrer seg selv; ikke rør det.
                Wait(250)
            else
                -- Flatt kart rett ovenfra, uansett om du gar, kjorer eller flyr.
                DontTiltMinimapThisFrame()

                if EXTERIOR_IN_INTERIORS then
                    local now = GetGameTimer()
                    if now >= nextInteriorCheck then
                        interior = GetInteriorFromEntity(cache.ped)
                        nextInteriorCheck = now + INTERIOR_CHECK_INTERVAL
                    end
                    if interior ~= 0 then
                        -- Vis det vanlige (utendors) kartet inne i MLO-er.
                        SetRadarAsExteriorThisFrame()
                        HideMinimapInteriorMapThisFrame()
                    end
                end

                -- Fast zoom: GTA ville ellers zoomet ut i fart og inn i bygg.
                if MAP_ZOOM > 0 then SetRadarZoom(MAP_ZOOM) end

                Wait(0)
            end
        end
    end)
end
