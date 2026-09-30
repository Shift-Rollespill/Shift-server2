local resourceName = GetCurrentResourceName()
local busy = false
local toolCount = 0        -- skrallenøkler i sekken (oppdateres av ox_inventory)

-- ---------------------------------------------------------------------------
-- FruitOS-app
-- ---------------------------------------------------------------------------
local function registerApp()
    if GetResourceState('shift_fruitos') ~= 'started' then return end
    exports.shift_fruitos:RegisterApp({
        id = 'chop',
        label = Config.Name,
        icon = 'wrench',
        color = { '#2a5da8', '#0b2a55' },
        url = ('nui://%s/html/app.html'):format(resourceName),
        width = 980,
        height = 520
    })
end
AddEventHandler('shift_fruitos:ready', registerApp)
CreateThread(function() Wait(1000) registerApp() end)

-- Tilskuere (spillere som står ved maskinen) får samme tilstand som eieren.
local function shareState(state)
    if state and GetResourceState('shift_fruitos') == 'started' then
        exports.shift_fruitos:SendAppMessage('chop', { action = 'state', payload = state }, true)
    end
end

RegisterNUICallback('getState', function(_, cb)
    local state = lib.callback.await('shift_chop:getState', false)
    cb(state or {})
    shareState(state)
end)
RegisterNUICallback('giveItems', function(data, cb)
    local result = lib.callback.await('shift_chop:giveItems', false, data and data.id) or {}
    cb(result)
    shareState(result.state)
end)
RegisterNUICallback('claimOrder', function(data, cb)
    local result = lib.callback.await('shift_chop:claimOrder', false, data and data.id) or {}
    cb(result)
    shareState(result.state)
end)
-- Noen kom bort til maskinen: send tilstanden på nytt.
AddEventHandler('shift_fruitos:mirrorJoin', function()
    CreateThread(function() shareState(lib.callback.await('shift_chop:getState', false)) end)
end)
-- Steder: sett GPS til hoggeriet.
RegisterNUICallback('setWaypoint', function(data, cb)
    cb('ok')
    local loc = Config.Locations[tonumber(data and data.index) or 0]
    if loc then SetNewWaypoint(loc.coords.x, loc.coords.y) end
end)

-- ---------------------------------------------------------------------------
-- Delene på bilen
-- ---------------------------------------------------------------------------
-- index = hjul-/dørnummer i GTA (panser og bagasjelokk er dør 4 og 5).
local TARGETS = {
    { part = 'wheel', index = 0, bone = 'wheel_lf' },
    { part = 'wheel', index = 1, bone = 'wheel_rf' },
    { part = 'wheel', index = 2, bone = 'wheel_lr' },
    { part = 'wheel', index = 3, bone = 'wheel_rr' },
    { part = 'door', index = 0, bone = 'door_dside_f', handle = 'handle_dside_f' },
    { part = 'door', index = 1, bone = 'door_pside_f', handle = 'handle_pside_f' },
    { part = 'door', index = 2, bone = 'door_dside_r', handle = 'handle_dside_r' },
    { part = 'door', index = 3, bone = 'door_pside_r', handle = 'handle_pside_r' },
    { part = 'hood', index = 4 },
    { part = 'trunk', index = 5 },
    { part = 'battery', index = 0, needsHood = true },
    { part = 'radiator', index = 0, needsHood = true },
    { part = 'engine', index = 0, needsHood = true },
    { part = 'catalytic', index = 0 },
    { part = 'exhaust', index = 0 }
}

-- Hva som allerede er fjernet visuelt på hver bil (lokalt), så delene bare
-- brytes av én gang.
local applied = {}

local function applyRemoved(vehicle, removed)
    if not removed or not DoesEntityExist(vehicle) then return end
    local done = applied[vehicle]
    if not done then done = {} applied[vehicle] = done end
    for key in pairs(removed) do
        if not done[key] then
            done[key] = true
            local part, index = key:match('^(%a+)(%d+)$')
            index = tonumber(index)
            if part == 'wheel' then
                BreakOffVehicleWheel(vehicle, index, false, true, true, false)
            elseif part == 'door' or part == 'hood' or part == 'trunk' then
                SetVehicleDoorBroken(vehicle, index, true)
            elseif part == 'engine' then
                SetVehicleEngineHealth(vehicle, -4000.0)
                SetVehicleUndriveable(vehicle, true)
            end
        end
    end
end

AddStateBagChangeHandler('chop', nil, function(bagName, _, value)
    local entity = GetEntityFromStateBagName(bagName)
    if entity == 0 then return end
    applyRemoved(entity, value)
end)

-- Nærmeste hoggested og avstanden dit.
local function nearestLocation(pos)
    local best, bestDist
    for _, loc in ipairs(Config.Locations) do
        local d = #(pos - loc.coords)
        if not bestDist or d < bestDist then best, bestDist = loc, d end
    end
    return best, bestDist or math.huge
end

-- Biler som strømmes inn på nytt skal også mangle delene sine.
CreateThread(function()
    while true do
        local loc, dist = nearestLocation(GetEntityCoords(cache.ped))
        if loc and dist < 80.0 then
            for vehicle in pairs(applied) do
                if not DoesEntityExist(vehicle) then applied[vehicle] = nil end
            end
            for _, vehicle in ipairs(GetGamePool('CVehicle')) do
                if #(GetEntityCoords(vehicle) - loc.coords) < loc.radius + 15.0 then
                    local removed = Entity(vehicle).state.chop
                    if removed then applyRemoved(vehicle, removed) end
                end
            end
            Wait(2000)
        else
            Wait(5000)
        end
    end
end)

local function isRemoved(vehicle, part, index)
    local removed = Entity(vehicle).state.chop
    return removed and removed[part .. index] or false
end

local function hoodOpen(vehicle)
    return isRemoved(vehicle, 'hood', 4) or not DoesVehicleHaveDoor(vehicle, 4) or GetVehicleDoorAngleRatio(vehicle, 4) > 0.1
end

-- ---------------------------------------------------------------------------
-- Hvor delene sitter (verdenskoordinater)
-- ---------------------------------------------------------------------------
local dims = {}
local function modelDims(vehicle)
    local model = GetEntityModel(vehicle)
    local d = dims[model]
    if not d then
        local min, max = GetModelDimensions(model)
        d = { min = min, max = max }
        dims[model] = d
    end
    return d
end

local function bonePos(vehicle, name)
    local id = GetEntityBoneIndexByName(vehicle, name)
    if id == -1 then return nil end
    return GetEntityBonePosition_2(vehicle, id)
end

local function toLocal(vehicle, pos)
    return GetOffsetFromEntityGivenWorldCoords(vehicle, pos.x, pos.y, pos.z)
end

local function toWorld(vehicle, x, y, z)
    return GetOffsetFromEntityInWorldCoords(vehicle, x, y, z)
end

-- Panser/bagasjelokk: beinet er hengslet. Lukket: midt på platen. Åpen: over
-- hengslet, der platen står.
local function panelPoint(vehicle, bone, door, front)
    local pos = bonePos(vehicle, bone)
    if not pos then return nil end
    if GetVehicleDoorAngleRatio(vehicle, door) > 0.1 then return pos + vec3(0.0, 0.0, 0.45) end
    local rel = toLocal(vehicle, pos)
    local d = modelDims(vehicle)
    local edge = front and d.max.y or d.min.y
    return toWorld(vehicle, rel.x, (rel.y + edge * 0.9) / 2, rel.z)
end

-- Motorrommet: fra hengslet på panseret til fronten.
local function engineBay(vehicle)
    local d = modelDims(vehicle)
    local hinge = bonePos(vehicle, 'bonnet')
    if hinge then
        local r = toLocal(vehicle, hinge)
        return r.y, d.max.y - 0.3, r.z - 0.08
    end
    local engine = bonePos(vehicle, 'engine')
    if not engine then return nil end
    local r = toLocal(vehicle, engine)
    return r.y - 0.4, r.y + 0.5, r.z + 0.15
end

local POINTS = {
    wheel = function(vehicle, t)
        local pos = bonePos(vehicle, t.bone)
        if not pos then return nil end
        local r = toLocal(vehicle, pos)
        -- Utenpå felgen, ikke inne i hjulet.
        return toWorld(vehicle, r.x + (r.x >= 0 and 0.14 or -0.14), r.y, r.z)
    end,
    door = function(vehicle, t)
        local hinge = bonePos(vehicle, t.bone)
        if not hinge then return nil end
        -- Midt på døra: mellom hengslet og håndtaket.
        local handle = bonePos(vehicle, t.handle)
        local mid
        if handle then
            mid = (hinge + handle) / 2
        else
            local r = toLocal(vehicle, hinge)
            mid = toWorld(vehicle, r.x, r.y - 0.45, r.z - 0.05)
        end
        local r = toLocal(vehicle, mid)
        return toWorld(vehicle, r.x + (r.x >= 0 and 0.06 or -0.06), r.y, r.z)
    end,
    hood = function(vehicle) return panelPoint(vehicle, 'bonnet', 4, true) end,
    trunk = function(vehicle) return panelPoint(vehicle, 'boot', 5, false) end,
    battery = function(vehicle)
        local back, front, z = engineBay(vehicle)
        if not back then return nil end
        local d = modelDims(vehicle)
        return toWorld(vehicle, d.min.x * 0.5, back + (front - back) * 0.4, z)
    end,
    radiator = function(vehicle)
        local back, front, z = engineBay(vehicle)
        if not back then return nil end
        return toWorld(vehicle, 0.0, front, z - 0.1)
    end,
    engine = function(vehicle)
        local back, front, z = engineBay(vehicle)
        if not back then return nil end
        local d = modelDims(vehicle)
        return toWorld(vehicle, d.max.x * 0.2, (back + front) / 2, z - 0.05)
    end,
    catalytic = function(vehicle)
        -- Under bilen, midt på: markøren står ved sidekarmen på førersiden.
        local d = modelDims(vehicle)
        return toWorld(vehicle, d.min.x * 0.85, (d.min.y + d.max.y) / 2 + 0.2, d.min.z + 0.2)
    end,
    exhaust = function(vehicle)
        local pos = bonePos(vehicle, 'exhaust')
        if pos then return pos end
        local d = modelDims(vehicle)
        return toWorld(vehicle, d.min.x * 0.4, d.min.y + 0.1, d.min.z + 0.3)
    end
}

-- Skiltet bak (der man søker gjennom restene).
local function platePoint(vehicle)
    local d = modelDims(vehicle)
    return toWorld(vehicle, 0.0, d.min.y + 0.05, d.min.z + 0.55)
end

-- Hvor man står når man jobber med et punkt: rett utenfor bilen i retning
-- punktet (sett fra midten av bilen).
local function standPoint(vehicle, point)
    local d = modelDims(vehicle)
    local r = toLocal(vehicle, point)
    local cx, cy = (d.min.x + d.max.x) / 2, (d.min.y + d.max.y) / 2
    local dx, dy = r.x - cx, r.y - cy
    local len = math.sqrt(dx * dx + dy * dy)
    if len < 0.01 then dx, dy, len = -1.0, 0.0, 1.0 end
    dx, dy = dx / len, dy / len
    local tx = dx > 0 and (d.max.x + 0.45 - r.x) / dx or dx < 0 and (d.min.x - 0.45 - r.x) / dx or math.huge
    local ty = dy > 0 and (d.max.y + 0.45 - r.y) / dy or dy < 0 and (d.min.y - 0.45 - r.y) / dy or math.huge
    local t = math.max(0.0, math.min(tx, ty))
    return toWorld(vehicle, r.x + dx * t, r.y + dy * t, 0.0)
end

-- ---------------------------------------------------------------------------
-- Hva oppdragene trenger (bare de delene får markør)
-- ---------------------------------------------------------------------------
local needs = { parts = {}, chop = {} }
local needsAt = 0

local function refreshNeeds()
    local result = lib.callback.await('shift_chop:getNeeds', false)
    local chop = {}
    for _, hash in ipairs(result and result.chop or {}) do chop[hash] = true end
    needs = { parts = result and result.parts or {}, chop = chop }
    needsAt = GetGameTimer() + 15000
end

local function partWanted(vehicle, target)
    if target.part == 'engine' then return needs.chop[GetEntityModel(vehicle)] == true end
    return (needs.parts[target.part] or 0) > 0
end

-- Kan delen tas av akkurat nå?
local function available(vehicle, target)
    if not partWanted(vehicle, target) or isRemoved(vehicle, target.part, target.index) then return false end
    if (target.part == 'door' or target.part == 'hood' or target.part == 'trunk') and not DoesVehicleHaveDoor(vehicle, target.index) then return false end
    if target.part == 'wheel' and GetEntityBoneIndexByName(vehicle, target.bone) == -1 then return false end
    if target.needsHood and not hoodOpen(vehicle) then return false end
    return true
end

-- Trenger noen av delene under panseret at det åpnes?
local function needsHoodOpened(vehicle)
    if hoodOpen(vehicle) then return false end
    for _, target in ipairs(TARGETS) do
        if target.needsHood and partWanted(vehicle, target) and not isRemoved(vehicle, target.part, target.index) then return true end
    end
    return false
end

-- ---------------------------------------------------------------------------
-- Skrallenøkkelen og emotene
-- ---------------------------------------------------------------------------
local holding = nil    -- { prop } mens skrallenøkkelen er i hånden

local function notify(kind, text)
    lib.notify({ type = kind, title = Config.Name, description = text })
end

-- Går bort til bilen (rett utenfor punktet) og snur seg mot det.
local function walkTo(vehicle, point)
    local ped = cache.ped
    local stand = standPoint(vehicle, point)
    local pos = GetEntityCoords(ped)
    if #(vec2(pos.x, pos.y) - vec2(stand.x, stand.y)) > 0.5 then
        local heading = GetHeadingFromVector_2d(point.x - stand.x, point.y - stand.y)
        TaskGoStraightToCoord(ped, stand.x, stand.y, pos.z, 1.0, 5000, heading, 0.2)
        local deadline = GetGameTimer() + 5000
        while GetGameTimer() < deadline do
            pos = GetEntityCoords(ped)
            if #(vec2(pos.x, pos.y) - vec2(stand.x, stand.y)) < 0.35 then break end
            Wait(100)
        end
    end
    TaskTurnPedToFaceCoord(ped, point.x, point.y, point.z, 700)
    Wait(700)
end

local function playEmote(name)
    local emote = Config.Emotes[name]
    if not emote then return end
    lib.requestAnimDict(emote.dict)
    TaskPlayAnim(cache.ped, emote.dict, emote.anim, 3.0, 3.0, -1, 1, 0.0, false, false, false)
    RemoveAnimDict(emote.dict)
end

-- Felles for deler og skrap-søk: start på serveren, gå bort, emote, fremdrift, fullfør.
local function work(vehicle, point, label, emote, start, finish)
    if busy then return end
    local netId = NetworkGetNetworkIdFromEntity(vehicle)
    if not netId or netId == 0 then
        notify('error', 'Bilen er ikke synkronisert. Sett deg i den et øyeblikk og prøv igjen.')
        return
    end
    busy = true
    local started = start(netId)
    if not started or not started.ok then
        busy = false
        notify('error', started and started.message or 'Det gikk ikke.')
        return
    end
    walkTo(vehicle, point)
    playEmote(emote)
    local done = lib.progressBar({
        duration = started.time,
        label = label,
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true }
    })
    ClearPedTasks(cache.ped)
    if done then finish() end
    refreshNeeds()
    busy = false
end

local function removePart(vehicle, target, point)
    local def = Config.Parts[target.part]
    work(vehicle, point, def.verb, def.emote,
        function(netId) return lib.callback.await('shift_chop:startRemove', false, netId, target.part, target.index) end,
        function()
            local result = lib.callback.await('shift_chop:finishRemove', false)
            if not result or not result.ok then
                notify('error', result and result.message or 'Delen kunne ikke tas av.')
            elseif result.chopped then
                notify('success', ('Bilen er hogd. «Hogg en %s» er fullført. Søk gjennom restene ved skiltet.'):format(result.chopped))
            elseif result.chopped == false then
                notify('inform', 'Bilen er hogd. Søk gjennom restene ved skiltet.')
            end
        end)
end

local function searchScrap(vehicle, point)
    work(vehicle, point, Config.Scrap.verb, Config.Scrap.emote,
        function(netId) return lib.callback.await('shift_chop:startScrap', false, netId) end,
        function()
            local result = lib.callback.await('shift_chop:finishScrap', false)
            if not result or not result.ok then
                notify('error', result and result.message or 'Fant ingenting.')
            elseif #result.found > 0 then
                notify('success', 'Du fant: ' .. table.concat(result.found, ', ') .. '.')
                if result.rare then
                    lib.notify({ type = 'inform', title = Config.Name, description = ('Noe glimter i restene … du fant %s.'):format(result.rare:lower()), duration = 8000 })
                end
            else
                notify('inform', 'Du fant ikke noe brukbart. Sekken kan være full.')
            end
        end)
end

-- ---------------------------------------------------------------------------
-- Markører (ox_target-soner) på delene, bare mens skrallenøkkelen er i hånden
-- ---------------------------------------------------------------------------
local zones = {}   -- [nøkkel] = { id, point, sig }

local function removeZone(key)
    local zone = zones[key]
    if not zone then return end
    zones[key] = nil
    pcall(function() exports.ox_target:removeZone(zone.id, true) end)
end

local function clearZones()
    for key in pairs(zones) do removeZone(key) end
end

-- Bilene vi viser del-markører på: andre ressursers ox_target-valg på dem
-- (f.eks. bevis) skrus av så lenge, ellers tar de over siktet.
local blocked = {}   -- [bil] = true

local function blockVehicles(list)
    for vehicle in pairs(blocked) do
        if not list[vehicle] then
            blocked[vehicle] = nil
            pcall(function() exports.ox_target:blockEntityTargets(vehicle, false) end)
        end
    end
    for vehicle in pairs(list) do
        if not blocked[vehicle] then
            blocked[vehicle] = true
            pcall(function() exports.ox_target:blockEntityTargets(vehicle, true) end)
        end
    end
end

-- Punktene (med valg) på en bil. Hvert valg: { label, icon, run }.
local function vehicleSpots(vehicle, out)
    local removed = Entity(vehicle).state.chop
    if removed and removed.engine0 then
        -- Hogd: bare den som hogg bilen kan søke gjennom restene.
        if Entity(vehicle).state.chopBy == cache.serverId then
            local point = platePoint(vehicle)
            out[#out + 1] = { key = vehicle .. ':scrap', point = point, options = {
                { label = Config.Scrap.verb, icon = 'fa-solid fa-magnifying-glass', run = function() searchScrap(vehicle, point) end }
            } }
        end
        return
    end
    local hoodSpot
    for _, target in ipairs(TARGETS) do
        if available(vehicle, target) then
            local point = POINTS[target.part](vehicle, target)
            if point then
                local spot = { key = ('%d:%s%d'):format(vehicle, target.part, target.index), point = point, options = {
                    { label = Config.Parts[target.part].verb, icon = 'fa-solid fa-wrench', run = function() removePart(vehicle, target, point) end }
                } }
                if target.part == 'hood' then hoodSpot = spot end
                out[#out + 1] = spot
            end
        end
    end
    -- Delene under panseret trenger at det åpnes (samme punkt som panseret).
    if needsHoodOpened(vehicle) then
        local open = { label = 'Åpne panseret', icon = 'fa-solid fa-car', run = function() SetVehicleDoorOpen(vehicle, 4, false, false) end }
        if hoodSpot then
            table.insert(hoodSpot.options, 1, open)
        else
            local point = POINTS.hood(vehicle)
            if point then out[#out + 1] = { key = vehicle .. ':hood4', point = point, options = { open } } end
        end
    end
end

local function syncZones(spots)
    local wanted = {}
    for _, spot in ipairs(spots) do
        local labels = {}
        for i, option in ipairs(spot.options) do labels[i] = option.label end
        local sig = table.concat(labels, '|')
        wanted[spot.key] = true
        local zone = zones[spot.key]
        if not zone or zone.sig ~= sig or #(zone.point - spot.point) > 0.2 then
            removeZone(spot.key)
            local options = {}
            for i, option in ipairs(spot.options) do
                options[i] = {
                    name = ('shift_chop_%s_%d'):format(spot.key, i),
                    label = option.label,
                    icon = option.icon,
                    onSelect = function()
                        if busy then return end
                        -- Markørene forsvinner med en gang man begynner å jobbe.
                        clearZones()
                        CreateThread(option.run)
                    end
                }
            end
            local ok, id = pcall(function()
                return exports.ox_target:addSphereZone({
                    coords = spot.point, radius = 0.35, debug = false, options = options,
                    -- Markøren kommer bare nær delen, eller når man ser rett på den.
                    markerDistance = Config.Markers.distance, markerAim = Config.Markers.aim
                })
            end)
            if ok and id then zones[spot.key] = { id = id, point = spot.point, sig = sig } end
        end
    end
    for key in pairs(zones) do
        if not wanted[key] then removeZone(key) end
    end
end

local function putAway()
    if not holding then return end
    local prop = holding.prop
    holding = nil
    if prop and DoesEntityExist(prop) then DeleteEntity(prop) end
    clearZones()
    blockVehicles({})
end

-- Mens skrallenøkkelen er i hånden: markører på NPC-biler innen noen meter
-- på hoggestedet. Borte ved bil/død/uten nøkkel.
local function holdLoop(current)
    while holding == current do
        local ped = cache.ped
        if cache.vehicle or IsEntityDead(ped) or toolCount < 1 or not DoesEntityExist(current.prop) then
            putAway()
            break
        end
        local pos = GetEntityCoords(ped)
        local loc, dist = nearestLocation(pos)
        local spots, vehicles = {}, {}
        if loc and dist < loc.radius + 15.0 then
            if not busy and GetGameTimer() > needsAt then refreshNeeds() end
            for _, vehicle in ipairs(GetGamePool('CVehicle')) do
                if #(GetEntityCoords(vehicle) - pos) < 8.0 and LocationAt(GetEntityCoords(vehicle)) then
                    local driver = GetPedInVehicleSeat(vehicle, -1)
                    if driver == 0 or not IsPedAPlayer(driver) then
                        -- Andre valg (f.eks. «Bagasjerom») holdes borte også
                        -- mens man jobber; del-markørene bare når man ikke gjør det.
                        vehicles[vehicle] = true
                        if not busy then vehicleSpots(vehicle, spots) end
                    end
                end
            end
        end
        if holding == current then
            syncZones(spots)
            blockVehicles(vehicles)
        end
        Wait(400)
    end
end

local function takeOut()
    local model = joaat(Config.Tool.model)
    if not pcall(lib.requestModel, model, 3000) then return end
    local ped = cache.ped
    local c = GetEntityCoords(ped)
    local prop = CreateObject(model, c.x, c.y, c.z + 0.2, true, true, false)
    local p = Config.Tool.placement
    AttachEntityToEntity(prop, ped, GetPedBoneIndex(ped, Config.Tool.bone), p[1], p[2], p[3], p[4], p[5], p[6], true, true, false, true, 1, true)
    SetEntityCollision(prop, false, false)
    SetModelAsNoLongerNeeded(model)
    SetCurrentPedWeapon(ped, `WEAPON_UNARMED`, true)
    local current = { prop = prop }
    holding = current
    needsAt = 0
    CreateThread(function() holdLoop(current) end)
end

-- Fra ox_inventory (items.lua: client.export). Brukes ikke opp.
exports('useWrench', function()
    if busy or cache.vehicle then return end
    if holding then
        putAway()
    else
        toolCount = exports.ox_inventory:Search('count', Config.Tool.item) or 0
        if toolCount > 0 then takeOut() end
    end
end)

AddEventHandler('ox_inventory:itemCount', function(name, count)
    if name == Config.Tool.item then toolCount = count or 0 end
end)

-- ---------------------------------------------------------------------------
-- Bilder av bilene (/verkstedfoto): uz_AutoShot fotograferer i sitt studio.
-- ---------------------------------------------------------------------------
local capturing = false
RegisterNetEvent('shift_chop:capturePhotos', function(models)
    if type(models) ~= 'table' or #models == 0 then return end
    local ok, started = pcall(function() return exports.uz_AutoShot:captureVehicleModels(models) end)
    if ok and started then
        capturing = true
        lib.notify({ type = 'inform', title = Config.Name, description = ('Fotograferer %d biler. Ikke rør noe til studioet lukkes.'):format(#models), duration = 8000 })
    else
        lib.notify({ type = 'error', title = Config.Name, description = 'Fotostudioet er opptatt eller kunne ikke starte. Prøv igjen om litt.' })
    end
end)

AddEventHandler('uz_autoshot:client:vehicleBatchDone', function(cancelled, count)
    if not capturing then return end
    capturing = false
    if cancelled then
        lib.notify({ type = 'error', title = Config.Name, description = 'Fotograferingen ble avbrutt.' })
    else
        lib.notify({ type = 'success', title = Config.Name, description = ('Ferdig: %d bilbilder lagret. De vises i appen når opplastingen er ferdig.'):format(count or 0), duration = 8000 })
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= resourceName then return end
    putAway()
    if busy then ClearPedTasks(cache.ped) end
end)
