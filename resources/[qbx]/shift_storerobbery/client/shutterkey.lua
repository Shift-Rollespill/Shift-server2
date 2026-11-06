-- Etter safen: portene forblir nede, og en liten nøkkel ligger et sted i butikken.
-- Nøkkelen vises for alle (GlobalState.storeKeys) og låser opp porten innenfra.
-- Politiet kan åpne porten med ox_target. All sjekking skjer på serveren.

local shared = require 'config.shared'
local KEY_ITEM = 'store_shutter_key'
local KEY_MODELS = { `bkr_prop_jailer_keys_01a`, `prop_cuff_keys_01`, `p_car_keys_01` } -- første som finnes brukes
local SPAWN_RANGE = 80.0
local KEY_SCALE = 0.4 -- nøkkelen krympes (modellen er stor og lett å se)

-- ---------------------------------------------------------------------
-- Nøkkelen i butikken
-- ---------------------------------------------------------------------
local keyObjects = {} -- [portbutikk] = entity
local keyPlace = {}   -- [entity] = { pos, heading }

-- Krymper nøkkelen med en skalert matrise. GTA tilbakestiller den av og til,
-- så den legges på hver frame, men bare når man er i nærheten av en nøkkel.
-- Bruker spillets egen matrise for nøkkelen (hentet da den ble satt ut) og krymper
-- bare aksene, så den aldri blir speilvendt (da tegnes den ikke).
local function scaleKey(obj, place)
    local f, r, u, p, s = place.f, place.r, place.u, place.pos, KEY_SCALE
    SetEntityMatrix(obj, f.x * s, f.y * s, f.z * s, r.x * s, r.y * s, r.z * s, u.x * s, u.y * s, u.z * s, p.x, p.y, p.z)
end

CreateThread(function()
    while true do
        local near = false
        if next(keyPlace) then
            local ped = GetEntityCoords(cache.ped)
            for obj, place in pairs(keyPlace) do
                if DoesEntityExist(obj) and #(ped - place.pos) < 25.0 then
                    scaleKey(obj, place)
                    near = true
                end
            end
        end
        Wait(near and 0 or 1000)
    end
end)

local function keyModel()
    for _, model in ipairs(KEY_MODELS) do
        if IsModelInCdimage(model) then return model end
    end
end

local function removeKey(sid)
    local obj = keyObjects[sid]
    if obj then keyPlace[obj] = nil end
    if obj and DoesEntityExist(obj) then
        exports.ox_target:removeLocalEntity(obj)
        DeleteEntity(obj)
    end
    keyObjects[sid] = nil
end

local function spawnKey(sid, c)
    local model = keyModel()
    if not model then return end
    lib.requestModel(model, 5000)
    local obj = CreateObjectNoOffset(model, c.x, c.y, c.z + 0.01, false, false, false)
    SetModelAsNoLongerNeeded(model)
    if obj == 0 then return end
    SetEntityHeading(obj, math.random() * 360.0)
    FreezeEntityPosition(obj, true)
    SetEntityCollision(obj, false, false)
    keyObjects[sid] = obj
    local f, r, u, pos = GetEntityMatrix(obj)
    keyPlace[obj] = { f = f, r = r, u = u, pos = pos }
    exports.ox_target:addLocalEntity(obj, {
        {
            name = 'shift_storerobbery_key',
            label = 'Ta nøkkelen',
            icon = 'fas fa-key',
            distance = 2.0,
            onSelect = function()
                TriggerServerEvent('shift_storerobbery:pickKey', sid)
            end
        }
    })
end

-- Spawner/fjerner nøkler etter GlobalState, bare i nærheten (sjekkes sjelden)
local function syncKeys()
    local keys = GlobalState.storeKeys or {}
    local ped = GetEntityCoords(cache.ped)
    local wanted = {}
    for id, c in pairs(keys) do
        local sid = tonumber(id)
        if sid and c and #(ped - vec3(c.x, c.y, c.z)) <= SPAWN_RANGE then wanted[sid] = c end
    end
    for sid in pairs(keyObjects) do
        if not wanted[sid] then removeKey(sid) end
    end
    for sid, c in pairs(wanted) do
        if not keyObjects[sid] or not DoesEntityExist(keyObjects[sid]) then spawnKey(sid, c) end
    end
end

AddStateBagChangeHandler('storeKeys', 'global', function()
    SetTimeout(0, syncKeys)
end)

-- Bare når det faktisk ligger en nøkkel ute sjekkes avstanden (hvert 2. s)
CreateThread(function()
    while true do
        if next(GlobalState.storeKeys or {}) or next(keyObjects) then
            syncKeys()
            Wait(2000)
        else
            Wait(5000)
        end
    end
end)

-- ---------------------------------------------------------------------
-- Lås opp porten (ox_target på hver port, fra shift_shutters)
-- ---------------------------------------------------------------------
local zones = {}

local function isPoliceJob()
    local data = exports.qbx_core:GetPlayerData() or {}
    local job = data.job
    if not job then return false end
    for _, name in ipairs(shared.police.jobs) do
        if job.name == name then return job.onduty ~= false end
    end
    return false
end

local function lockedDown(sid)
    local list = GlobalState.storeLockdown or {}
    return list[sid] == true or list[tostring(sid)] == true
end

local function unlock(sid, police)
    if lib.progressBar({
        duration = police and 8000 or 2500,
        label = police and 'Skrur opp låsen på porten..' or 'Låser opp porten..',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = police and { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinic_loop_mechandplayer' }
            or { dict = 'mp_common', clip = 'givetake1_a' },
    }) then
        TriggerServerEvent('shift_storerobbery:unlockShutters', sid, police and 'police' or 'key')
    end
end

local stores = (GetResourceState('cfx-gabz-247') == 'started' and require 'data.gabz')
    or (GetResourceState('cfx-fm-supermarkets') == 'started' and require 'data.fmshop')
    or require 'data.default'

local ZONE_INSIDE = -0.05 -- inn (+) / ut (-) fra porten; rett innenfor glassdøra
local ZONE_HEIGHT = 1.2  -- høyde over gulvet
local MODEL_HEIGHT = { shutter_247 = 1.4 } -- egen høyde per portmodell (24/7 litt høyere)
local ZONE_RADIUS = 0.55

-- Midt på døra, litt innenfor porten (mot kassa), så sirkelen ikke havner bak glasset
local function zoneCoords(s, sid)
    local c = vec3(s.coords.x, s.coords.y, s.coords.z)
    local hash = joaat(s.model)
    local height = MODEL_HEIGHT[s.model] or ZONE_HEIGHT
    if not IsModelInCdimage(hash) then return vec3(c.x, c.y, c.z + height) end
    lib.requestModel(hash, 5000)
    local min, max = GetModelDimensions(hash)
    SetModelAsNoLongerNeeded(hash)
    local h = math.rad(s.heading or 0.0)
    local right = vec3(math.cos(h), math.sin(h), 0.0)
    local fwd = vec3(-math.sin(h), math.cos(h), 0.0)
    local lx, ly = (min.x + max.x) / 2, (min.y + max.y) / 2
    local mid = c + right * lx + fwd * ly
    -- Den tynneste siden av porten er retningen inn/ut
    local n = (max.x - min.x) < (max.y - min.y) and right or fwd
    local reg = stores.registers and stores.registers[sid]
    if reg then
        local r = vec3(reg.x, reg.y, reg.z)
        local dx, dy = r.x - mid.x, r.y - mid.y
        if dx * n.x + dy * n.y < 0 then n = -n end
    end
    local p = mid + n * ZONE_INSIDE
    return vec3(p.x, p.y, c.z + min.z + height)
end

local function buildZones()
    for _, id in ipairs(zones) do exports.ox_target:removeZone(id) end
    zones = {}
    if GetResourceState('shift_shutters') ~= 'started' then return end
    local list = lib.callback.await('shift_shutters:get', false) or {}
    for _, s in ipairs(list) do
        if s.store and s.coords then
            local sid = s.store == 16 and 15 or s.store
            zones[#zones + 1] = exports.ox_target:addSphereZone({
                coords = zoneCoords(s, sid),
                radius = ZONE_RADIUS,
                debug = shared.setup.debug,
                options = {
                    {
                        name = 'shift_storerobbery_unlock',
                        label = 'Lås opp porten',
                        icon = 'fas fa-key',
                        distance = 2.5,
                        canInteract = function()
                            return lockedDown(sid) and exports.ox_inventory:Search('count', KEY_ITEM) > 0
                        end,
                        onSelect = function() unlock(sid) end
                    },
                    {
                        name = 'shift_storerobbery_police_unlock',
                        label = 'Skru opp porten (politi)',
                        icon = 'fas fa-screwdriver',
                        distance = 2.5,
                        -- Vises alltid for politiet; skrutrekkeren sjekkes når de trykker
                        canInteract = function()
                            return lockedDown(sid) and isPoliceJob()
                        end,
                        onSelect = function()
                            if exports.ox_inventory:Search('count', 'screwdriver') < 1 then
                                return lib.notify({ type = 'error', description = 'Du trenger en skrutrekker for å skru opp porten' })
                            end
                            unlock(sid, true)
                        end
                    }
                }
            })
        end
    end
end

CreateThread(function()
    Wait(2000)
    buildZones()
end)
AddEventHandler('onResourceStart', function(resource)
    if resource == 'shift_shutters' then SetTimeout(2000, buildZones) end
end)
RegisterNetEvent('shift_shutters:added', function() SetTimeout(500, buildZones) end)
RegisterNetEvent('shift_shutters:removed', function() SetTimeout(500, buildZones) end)
RegisterNetEvent('shift_shutters:updated', function() SetTimeout(500, buildZones) end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for sid in pairs(keyObjects) do removeKey(sid) end
end)
