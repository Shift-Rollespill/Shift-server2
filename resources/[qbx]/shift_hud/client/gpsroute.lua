local config = require('configs.config')

-- GPS-linjen paa minikartet ----------------------------------------------------
-- GTA tegner GPS-linjen selv og klipper den bare til 'minimap'-komponentens
-- REKTANGEL (191:136), ikke til sirkelmasken. Derfor stakk linjen ut paa sidene av
-- den runde ringen. Et smalere rektangel presser kartet sammen og klipper fortsatt
-- bare til en firkant, saa det kan ikke loeses naturlig.
--
-- Loesning: GTAs egen linje skjules (HUD-fargen den bruker faar alfa 0, og settes
-- tilbake naar pausekartet aapnes), og linjen tegnes i stedet av NUI som en
-- SVG-sti klippet til sirkelen (se web/src/components/Minimap/main.tsx).
-- Stien hentes fra GTAs egen rute (GetPosAlongGpsTypeRoute) og er dermed
-- noyaktig den samme linjen, bare klippet riktig.
--
-- Kartet har fast zoom (config.minimap.zoom), saa antall meter fra midten til
-- sirkelkanten er en fast verdi: config.gpsRoute.radius. Den maa kalibreres en gang.
--
-- Debug (config.debug = true):
--   /kartrute                  viser status (inkl. hvilke skjulemetoder som er paa)
--   /kartrute sammenlign       viser GTAs blaa linje OG den nye roede linja samtidig
--   /kartrute radius <meter>   endrer radius live (lagres lokalt) til linjene overlapper
--   /kartrute skjul <metoder>  velg hvordan GTAs linje skjules (live, lagres lokalt):
--                                farge     HUD-fargen faar alfa 0
--                                blipalfa  veipunkt-blippen faar alfa 0
--                                gpsaktiv  SetGpsActive(false)   (kan fjerne rutedata)
--                                ruteav    SetBlipRoute(blip, false) (kan fjerne rutedata)
--                              f.eks. /kartrute skjul farge blipalfa gpsaktiv
--   /kartrute av|pa            slaar den nye linja av/paa (av = GTAs egen linje som for)
--   /kartrute nullstill        tilbake til config
-- Naar den roede linja ligger rett oppaa den blaa: skriv radius inn i configs/config.lua.

local settings = type(config.gpsRoute) == 'table' and config.gpsRoute or {}
local waypointSettings = type(config.waypointSettings) == 'table' and config.waypointSettings or {}

local ENABLED = settings.enabled ~= false
local LAB_ENABLED = config.debug == true
local LAB_KEY = 'routeLab'
local HUD_COLOUR = tonumber(settings.hudColour) or tonumber(waypointSettings.hudColour) or 142
local WAYPOINT_BLIP_SPRITE = 8

local ACTIVE_INTERVAL = 33   -- ca. 30 Hz posisjon/retning mens linjen vises
local IDLE_INTERVAL = 100
local SAMPLE_INTERVAL = 250  -- ruten selv hentes paa nytt 4 ganger i sekundet
local MIN_RADIUS, MAX_RADIUS = 20.0, 2000.0

local radius = math.max(MIN_RADIUS, math.min(tonumber(settings.radius) or 160.0, MAX_RADIUS))
local compare = false
local nuiEnabled = true -- /kartrute av: tilbake til GTAs egen linje

local lineColor = 'rgb(77,171,247)'
do
    local c = waypointSettings.color
    if type(c) == 'table' and c.r and c.g and c.b then
        lineColor = ('rgb(%d,%d,%d)'):format(c.r, c.g, c.b)
    end
end

local function say(text)
    print(('[kartrute] %s'):format(text))
    if lib and lib.notify then
        lib.notify({ title = 'Kartrute', description = text, type = 'inform' })
    end
end

local function round(value, places)
    local mult = 10 ^ places
    return math.floor(value * mult + 0.5) / mult
end

-- Skjul/vis GTAs egen linje ----------------------------------------------------
-- Flere metoder som kan kombineres. Ingen av dem er garantert aa virke paa alle
-- GTA-bygg, saa de kan velges live med /kartrute skjul (se toppen av filen).
-- Alle kjorer i pcall: en native som mangler skal aldri stoppe trad-en.
local nativeColour      -- { r, g, b, a } slik fargen var for vi skjulte den
local nativeHidden = false
local methodErrors = {}

local function waypointBlip()
    local blip = GetFirstBlipInfoId(WAYPOINT_BLIP_SPRITE)
    if DoesBlipExist(blip) then return blip end
end

local HIDE_METHODS = {
    farge = function(hidden)
        if hidden and not nativeColour then
            -- Leses foerst naar vi trenger den, saa waypoint.lua rekker aa sette fargen.
            local r, g, b, a = GetHudColour(HUD_COLOUR)
            nativeColour = { r = r or 77, g = g or 171, b = b or 247, a = (a and a > 0) and a or 255 }
        end
        if nativeColour then
            ReplaceHudColourWithRgba(HUD_COLOUR, nativeColour.r, nativeColour.g, nativeColour.b,
                hidden and 0 or nativeColour.a)
        end
    end,
    blipalfa = function(hidden)
        local blip = waypointBlip()
        if blip then SetBlipAlpha(blip, hidden and 0 or 255) end
    end,
    gpsaktiv = function(hidden)
        SetGpsActive(not hidden)
    end,
    ruteav = function(hidden)
        local blip = waypointBlip()
        if blip then SetBlipRoute(blip, not hidden) end
    end,
}

local activeMethods = {}
for _, name in ipairs(type(settings.hide) == 'table' and settings.hide or { 'farge', 'blipalfa' }) do
    if HIDE_METHODS[name] then activeMethods[name] = true end
end

local function runMethod(name, hidden)
    local ok, err = pcall(HIDE_METHODS[name], hidden)
    if not ok and not methodErrors[name] then
        methodErrors[name] = tostring(err)
        print(('[kartrute] skjulemetoden "%s" feilet: %s'):format(name, tostring(err)))
    end
end

local function setNativeHidden(hidden)
    if hidden ~= nativeHidden then
        nativeHidden = hidden
        for name in pairs(activeMethods) do runMethod(name, hidden) end
    elseif hidden and activeMethods.blipalfa then
        -- Et nytt veipunkt gir en ny blip som maa skjules paa nytt.
        runMethod('blipalfa', true)
    end
end

-- Rutedata --------------------------------------------------------------------

-- Flat liste { x1, y1, x2, y2, ... } i verdenskoordinater (meter), fra spilleren
-- og langs GTAs rute. Det er nok aa ga et stykke utenfor sirkelen; alt som ligger
-- utenfor klippes av NUI.
local function sampleRoute()
    local points, count = {}, 0
    local step = math.max(4.0, radius / 20.0)
    local limit = radius * 3.0
    local reachedEnd = false

    local distance = 2.0
    while distance <= limit do
        local ok, pos = GetPosAlongGpsTypeRoute(true, distance, 0)
        if not ok or not pos or (pos.x == 0.0 and pos.y == 0.0) then
            reachedEnd = true
            break
        end
        points[count + 1] = round(pos.x, 1)
        points[count + 2] = round(pos.y, 1)
        count = count + 2
        distance = distance + step
    end

    local destination
    local blip = GetFirstBlipInfoId(WAYPOINT_BLIP_SPRITE)
    if DoesBlipExist(blip) then
        local coords = GetBlipInfoIdCoord(blip)
        destination = { x = round(coords.x, 1), y = round(coords.y, 1) }
        -- Rutens siste stykke ender paa veipunktet.
        if reachedEnd then
            points[count + 1], points[count + 2] = destination.x, destination.y
        end
    end

    return points, destination
end

local function sendRoute()
    local points, destination = sampleRoute()
    SendReactMessage('UPDATE_ROUTE_LINE', {
        active = true,
        points = points,
        dest = destination,
        radius = radius,
        color = lineColor,
        compare = compare,
    })
end

local last = { x = 0.0, y = 0.0, vx = 0.0, vy = 0.0, h = -1000.0 }

-- Posisjon, fart og kameraretning. NUI tegner ruten paa nytt hver skjermframe med
-- fremskriving fra farten, saa linjen foelger kartet jevnt mellom meldingene.
local function sendPosition(force)
    local ped = cache.ped
    local coords = GetEntityCoords(ped)
    local velocity = GetEntityVelocity(cache.vehicle or ped)
    local heading = GetCamHeadingDegrees()

    local turned = math.abs((heading - last.h + 180.0) % 360.0 - 180.0)
    if not force
        and math.abs(coords.x - last.x) < 0.03 and math.abs(coords.y - last.y) < 0.03
        and math.abs(velocity.x - last.vx) < 0.2 and math.abs(velocity.y - last.vy) < 0.2
        and turned < 0.05 then
        return
    end

    last.x, last.y, last.vx, last.vy, last.h = coords.x, coords.y, velocity.x, velocity.y, heading
    SendReactMessage('UPDATE_ROUTE_POS', {
        x = round(coords.x, 2), y = round(coords.y, 2),
        vx = round(velocity.x, 2), vy = round(velocity.y, 2),
        h = round(heading, 2),
    })
end

CreateThread(function()
    if not ENABLED then return end

    Wait(500)
    if LAB_ENABLED and LoadData then
        local saved = LoadData(LAB_KEY)
        if type(saved) == 'table' then
            if tonumber(saved.radius) then
                radius = math.max(MIN_RADIUS, math.min(tonumber(saved.radius), MAX_RADIUS))
            end
            if type(saved.hide) == 'table' then
                activeMethods = {}
                for _, name in ipairs(saved.hide) do
                    if HIDE_METHODS[name] then activeMethods[name] = true end
                end
            end
            if saved.off == true then nuiEnabled = false end
        end
    end

    local shown = false
    local nextSample = 0

    while true do
        local visible = nuiEnabled and IsWaypointActive() and IsMapHudFullyShown()

        if visible then
            local now = GetGameTimer()
            if not shown or now >= nextSample then
                nextSample = now + SAMPLE_INTERVAL
                sendRoute()
                if not shown then sendPosition(true) end
                shown = true
            end

            setNativeHidden(not compare)
            sendPosition(false)
            Wait(ACTIVE_INTERVAL)
        else
            if shown then
                shown = false
                SendReactMessage('UPDATE_ROUTE_LINE', { active = false })
            end
            -- Pausekartet og alt annet enn minikartet skal ha GTAs vanlige linje.
            setNativeHidden(false)
            Wait(IDLE_INTERVAL)
        end
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    setNativeHidden(false)
end)

-- Kalibrering -----------------------------------------------------------------

local function saveLab()
    if not SaveData then return end
    local list = {}
    for name in pairs(activeMethods) do list[#list + 1] = name end
    table.sort(list)
    SaveData(LAB_KEY, { radius = radius, hide = list, off = not nuiEnabled or nil })
end

local function status()
    local list = {}
    for name in pairs(activeMethods) do list[#list + 1] = name end
    table.sort(list)
    local errors = {}
    for name, err in pairs(methodErrors) do errors[#errors + 1] = name .. ': ' .. err end
    say(('ny linje=%s  radius=%d m  sammenlign=%s  skjul=[%s]  GTA-linje skjult=%s%s'):format(
        nuiEnabled and 'pa' or 'av', math.floor(radius + 0.5), compare and 'pa' or 'av',
        table.concat(list, ' '), nativeHidden and 'ja' or 'nei',
        #errors > 0 and ('  FEIL: ' .. table.concat(errors, '; ')) or ''))
end

RegisterCommand('kartrute', function(_, args)
    if not LAB_ENABLED then
        say('Kartrute er av. Sett debug = true i configs/config.lua for a kalibrere.')
        return
    end

    local what, value = args[1], tonumber(args[2])
    if what == 'sammenlign' then
        compare = not compare
        if compare then setNativeHidden(false) end
    elseif what == 'radius' and value then
        radius = math.max(MIN_RADIUS, math.min(value, MAX_RADIUS))
        saveLab()
    elseif what == 'skjul' then
        -- Gjenopprett med de gamle metodene for de byttes.
        local wasHidden = nativeHidden
        setNativeHidden(false)
        activeMethods, methodErrors = {}, {}
        for i = 2, #args do
            local name = args[i]
            if HIDE_METHODS[name] then
                activeMethods[name] = true
            else
                say(('Ukjent metode "%s". Bruk: farge, blipalfa, gpsaktiv, ruteav'):format(name))
            end
        end
        saveLab()
        if wasHidden then setNativeHidden(true) end
    elseif what == 'av' or what == 'pa' then
        nuiEnabled = what == 'pa'
        saveLab()
    elseif what == 'nullstill' then
        radius = math.max(MIN_RADIUS, math.min(tonumber(settings.radius) or 160.0, MAX_RADIUS))
        activeMethods, methodErrors, nuiEnabled = {}, {}, true
        for _, name in ipairs(type(settings.hide) == 'table' and settings.hide or { 'farge', 'blipalfa' }) do
            if HIDE_METHODS[name] then activeMethods[name] = true end
        end
        if SaveData then SaveData(LAB_KEY, {}) end
    elseif what ~= nil then
        say('Bruk: sammenlign, radius <meter>, skjul <metoder>, av|pa, nullstill')
        return
    end

    status()
end, false)
