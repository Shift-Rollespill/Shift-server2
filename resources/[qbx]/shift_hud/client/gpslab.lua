-- GPS-lab (kun med debug = true). Forsok pa a la GTA selv tegne en rutelinje som
-- aldri gar utenfor sirkelen:
--   1) vi leser punkter langs GTAs egen waypoint-rute (GetPosAlongGpsTypeRoute)
--   2) vi beholder bare punktene som ligger innenfor sirkelens radius (i meter)
--   3) vi gir dem til GTAs custom GPS-rute (StartGpsCustomRoute) som GTA tegner selv
--   4) GTAs vanlige waypoint-linje sloyfes/skjules med SetGpsDisabledZone (valgfritt)
-- Ingen NUI-linjer. Alt styres med /gpsrute (se 'help').
local config = require('configs.config')
if config.debug ~= true then return end

local state = {
    on = false,
    radius = 90.0,      -- meter fra spilleren; lenger enn dette tegnes ikke ruta
    step = 12.0,        -- meter mellom punktene vi leser
    zone = false,       -- true = skjul GTAs egen waypoint-linje med disabled zone
    thickness = 14,     -- GTAs tykkelse pa radaren
    colour = 142,       -- HUD-farge
    interval = 100,
}

local function say(msg)
    print('[gpslab] ' .. msg)
    TriggerEvent('chat:addMessage', { args = { 'gpslab', msg } })
    if lib and lib.notify then lib.notify({ title = 'gpslab', description = msg }) end
end

local function readPos(dist)
    local ok, a, b = pcall(GetPosAlongGpsTypeRoute, true, dist, 0)
    if not ok then return nil, a end
    local pos = (type(a) == 'vector3' and a) or (type(b) == 'vector3' and b) or nil
    local success = (a == true) or (a == 1) or (b == true) or (b == 1)
    if not pos or (pos.x == 0.0 and pos.y == 0.0 and pos.z == 0.0) then return nil, success end
    return pos, success
end

local function applyZone(enable)
    if enable then
        pcall(SetGpsDisabledZone, -20000.0, -20000.0, -2000.0, 20000.0, 20000.0, 5000.0)
    else
        pcall(SetGpsDisabledZone, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0)
    end
end

local function clearCustom()
    pcall(ClearGpsCustomRoute)
    pcall(SetGpsCustomRouteRender, false, 0, 0)
end

local lastCount = 0
local function rebuild()
    local ped = cache and cache.ped or PlayerPedId()
    local me = GetEntityCoords(ped)
    local pts = {}
    local maxDist = state.radius * 3.0
    local d = 0.0
    while d <= maxDist do
        local p = readPos(d)
        if not p then break end
        if #(p - me) <= state.radius then
            pts[#pts + 1] = p
        elseif #pts > 0 then
            break -- ruta forlot sirkelen: stopp her
        end
        d = d + state.step
    end
    if #pts < 2 then
        clearCustom()
        lastCount = #pts
        return
    end
    pcall(StartGpsCustomRoute, state.colour, true, false)
    for i = 1, #pts do pcall(AddPointToGpsCustomRoute, pts[i].x, pts[i].y, pts[i].z) end
    pcall(SetGpsCustomRouteRender, true, state.thickness, state.thickness)
    lastCount = #pts
end

CreateThread(function()
    while true do
        if state.on then
            rebuild()
            Wait(state.interval)
        else
            Wait(500)
        end
    end
end)

RegisterCommand('gpsrute', function(_, args)
    local what, value = args[1], args[2]
    if what == 'info' then
        local lines = {
            ('waypoint aktiv: %s'):format(tostring(IsWaypointActive())),
            ('rutelengde: %s'):format(tostring(GetGpsBlipRouteLength())),
        }
        for _, d in ipairs({ 0.0, 20.0, 60.0, 150.0 }) do
            local p, ok = readPos(d)
            lines[#lines + 1] = ('pos@%dm: %s (ok=%s)'):format(d, p and ('%.1f,%.1f'):format(p.x, p.y) or 'ingen', tostring(ok))
        end
        lines[#lines + 1] = ('on=%s radius=%.0f zone=%s punkter=%d'):format(tostring(state.on), state.radius, tostring(state.zone), lastCount)
        for _, l in ipairs(lines) do say(l) end
    elseif what == 'pa' then
        state.on = true; say('custom-rute PA')
    elseif what == 'av' then
        state.on = false; clearCustom(); say('custom-rute AV')
    elseif what == 'radius' and tonumber(value) then
        state.radius = tonumber(value) + 0.0; say('radius ' .. state.radius .. ' m')
    elseif what == 'steg' and tonumber(value) then
        state.step = math.max(3.0, tonumber(value) + 0.0); say('steg ' .. state.step .. ' m')
    elseif what == 'tykkelse' and tonumber(value) then
        state.thickness = math.floor(tonumber(value)); say('tykkelse ' .. state.thickness)
    elseif what == 'sone' and (value == 'pa' or value == 'av') then
        state.zone = value == 'pa'
        applyZone(state.zone)
        say('GPS disabled zone ' .. value)
    else
        say('/gpsrute info | pa | av | radius <m> | steg <m> | tykkelse <n> | sone pa|av')
    end
end, false)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    clearCustom()
    applyZone(false)
end)
