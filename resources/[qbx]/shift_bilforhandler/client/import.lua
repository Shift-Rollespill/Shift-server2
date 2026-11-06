-- Import på klienten: blips og GPS for de ansatte, hengeren som står klar ved
-- havna (kobles på), bilene på hengeren (pynt hos alle spillere), «Kjør av bil»
-- og lagersonen.

local view, myDealerKey = nil, nil
local blips = {}
local targetNet = nil
local TRAILER = joaat(Config.Import.trailer)

local function cfg() return myDealerKey and Config.Dealerships[myDealerKey] end

-- ---------------------------------------------------------------------------
-- Blips
-- ---------------------------------------------------------------------------
local function clearBlips()
    for _, b in pairs(blips) do if DoesBlipExist(b) then RemoveBlip(b) end end
    blips = {}
end

-- Bare vanlig navigasjon: et vanlig GPS-punkt (samme strek som når man setter
-- et punkt på kartet selv) til havna, og så tilbake til butikken.
-- Punktet settes én gang per steg. GTA fjerner punktet selv når man kommer
-- fram, så det settes ikke på nytt når man er nær målet (ellers hopper det).
local navTarget, navKey = nil, nil
local function routeTo(coords, key)
    if navKey == key then return end
    navKey, navTarget = key, coords
    if #(GetEntityCoords(cache.ped).xy - vec2(coords.x, coords.y)) < 80.0 then return end
    -- Punktet settes på nærmeste vei ved målet, så GPS-streken ender pent på
    -- veien i stedet for å tegne en skrå strek inn på tomta.
    local found, node = GetClosestVehicleNode(coords.x, coords.y, coords.z, 1, 3.0, 0)
    if found and node and #(vec2(node.x, node.y) - vec2(coords.x, coords.y)) < 60.0 then
        SetNewWaypoint(node.x, node.y)
    else
        SetNewWaypoint(coords.x, coords.y)
    end
end
local function clearRoute()
    if navTarget and IsWaypointActive() then SetWaypointOff() end
    navTarget, navKey = nil, nil
end

-- GPS-punktet settes bare hos den som kjører lastebilen (ikke hos alle ansatte).
local function routeTarget()
    local c = cfg()
    if not view or not c then return nil end
    if view.stage == 'pickup' or view.stage == 'hitch' then return c.import.trailerSpot or c.import.pickup end
    if view.stage == 'return' then return c.import.delivery end
end

-- Blå blips: lastebilen (til man har satt seg i den) og hengeren ved havna
-- (til den er koblet på). Samme ikoner som GTA bruker for lastebil og henger.
local BLIP_COLOR = 3 -- blå
local function addBlip(coords, sprite, label)
    local b = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(b, sprite)
    SetBlipColour(b, BLIP_COLOR)
    SetBlipScale(b, 0.7) -- samme størrelse som de andre blipsene
    -- Over GPS-punktet, så ikonet ikke skjules når de står på samme sted.
    SetBlipPriority(b, 12)
    SetBlipAsShortRange(b, false)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName(label)
    EndTextCommandSetBlipName(b)
    blips[#blips + 1] = b
end

local function updateBlips()
    clearBlips()
    if not routeTarget() then clearRoute() end
    local c = cfg()
    if not view or not c then return end
    if view.stage == 'truck' then
        addBlip(c.import.truckSpawn, 477, 'Lastebil (import)')
    elseif view.stage == 'pickup' or view.stage == 'hitch' then
        addBlip(c.import.trailerSpot or c.import.pickup, 479, 'Henger (import)')
    end
end

-- ---------------------------------------------------------------------------
-- «Last av» på hengeren (ox_target)
-- ---------------------------------------------------------------------------
local function removeTarget()
    if targetNet then
        pcall(function() exports.ox_target:removeEntity(targetNet, 'shift_bilforhandler_unload') end)
        targetNet = nil
    end
end

local function unload()
    local result = lib.callback.await('shift_bilforhandler:unload', false)
    if result and result.ok then
        -- Sett spilleren i bilen, klar til å kjøre den inn i butikken.
        CreateThread(function()
            local deadline = GetGameTimer() + 5000
            while not NetworkDoesNetworkIdExist(result.netId) and GetGameTimer() < deadline do Wait(100) end
            local car = NetworkDoesNetworkIdExist(result.netId) and NetToVeh(result.netId) or 0
            if car ~= 0 then
                SetVehicleDoorsLocked(car, 1)
                TaskWarpPedIntoVehicle(cache.ped, car, -1)
            end
        end)
        lib.notify({ type = 'success', title = 'Import', description = ('%s er kjørt av hengeren. Kjør den inn i butikken.'):format(result.name) })
    elseif result and result.error then
        lib.notify({ type = 'error', title = 'Import', description = result.error })
    end
end

local function updateTarget()
    local wanted = view and view.stage == 'unload' and view.cargo > 0 and view.trailer or nil
    if wanted == targetNet then return end
    removeTarget()
    if not wanted then return end
    targetNet = wanted
    exports.ox_target:addEntity(wanted, {
        {
            name = 'shift_bilforhandler_unload',
            icon = 'fa-solid fa-truck-ramp-box',
            label = 'Kjør av bil',
            distance = 6.0,
            onSelect = unload,
        },
    })
end

-- ---------------------------------------------------------------------------
-- Tilstand fra serveren
-- ---------------------------------------------------------------------------
local function apply(dealer, newView)
    myDealerKey = dealer
    view = newView
    updateBlips()
    updateTarget()
    AppMessage({ action = 'import', payload = view })
end

RegisterNetEvent('shift_bilforhandler:importUpdate', function(dealer, newView) apply(dealer, newView) end)

function ImportView() return view end

local function fetch()
    local v, dealer = lib.callback.await('shift_bilforhandler:importState', false)
    apply(dealer, v)
end
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function() Wait(2000) fetch() end)
RegisterNetEvent('QBCore:Client:OnJobUpdate', function() Wait(500) fetch() end)
CreateThread(function() Wait(3000) fetch() end)

-- ---------------------------------------------------------------------------
-- Kjøringen: kobling, hentested og leveringssone
-- ---------------------------------------------------------------------------
local function entity(net) return net and NetworkDoesNetworkIdExist(net) and NetToVeh(net) or 0 end
local lastTry, started = 0, false

CreateThread(function()
    while true do
        local sleep = 1000
        local c = cfg()
        if view and c and view.stage ~= 'unload' then
            local truck, trailer = entity(view.truck), entity(view.trailer)
            local veh = cache.vehicle
            if truck ~= 0 and veh == truck and GetPedInVehicleSeat(truck, -1) == cache.ped then
                sleep = 300
                local target = routeTarget()
                if target then routeTo(target, (view.stage == 'return') and 'return' or 'harbor') end
                if view.stage == 'truck' and not started then
                    started = true
                    TriggerServerEvent('shift_bilforhandler:importStarted')
                end
                local now = GetGameTimer()
                -- Hengeren kobles på som vanlig i GTA: rygg lastebilen inn under den.
                local slow = GetEntitySpeed(truck) < 1.5
                if (view.stage == 'pickup' or view.stage == 'truck') and #(GetEntityCoords(truck) - c.import.pickup.xyz) <= 200.0 and now - lastTry > 3000 then
                    -- Nær havna: hengeren med bilene settes ut.
                    lastTry = now
                    if lib.callback.await('shift_bilforhandler:arrivePickup', false) then
                        lib.notify({ type = 'success', title = 'Import', description = 'Hengeren med bilene står klar ved havna. Rygg lastebilen inn under den for å koble på.' })
                    end
                elseif view.stage == 'hitch' and trailer ~= 0 and IsVehicleAttachedToTrailer(truck) and now - lastTry > 2000 then
                    lastTry = now
                    if lib.callback.await('shift_bilforhandler:hitched', false) then
                        lib.notify({ type = 'success', title = 'Import', description = 'Hengeren er koblet på. Kjør tilbake til butikken.' })
                    end
                end
            end
        end
        if not view then started = false end
        Wait(sleep)
    end
end)

-- Én blå sirkel ved butikken, samme som i 17mov-jobbene (type 23: bred flat ring, 3 x 3 x 3,
-- farge 0, 180, 200, 200). Kjør lastebilen inn i den og trykk E: bilene på
-- hengeren settes på lager og oppdraget er ferdig.
local DELIVER_RADIUS = 3.5
local textShown, delivering = false, false
local function hideText()
    if textShown then textShown = false lib.hideTextUI() end
end

CreateThread(function()
    while true do
        local c = cfg()
        local sleep = 1000
        local inside = false
        if view and c and view.stage == 'return' then
            local spot = c.import.delivery
            local pos = GetEntityCoords(cache.ped)
            if #(pos - spot) < 90.0 then
                sleep = 0
                DrawMarker(23, spot.x, spot.y, spot.z - 0.95, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 3.0, 3.0, 3.0, 0, 180, 200, 200, false, false, 2, false, nil, nil, false)
                local truck = entity(view.truck)
                if truck ~= 0 and cache.vehicle == truck and GetPedInVehicleSeat(truck, -1) == cache.ped
                    and #(GetEntityCoords(truck).xy - spot.xy) <= DELIVER_RADIUS then
                    inside = true
                    if not textShown then textShown = true lib.showTextUI('[E] Lever bilene til lager', { position = 'left-center' }) end
                    if not delivering and IsControlJustReleased(0, 38) then
                        delivering = true
                        hideText()
                        local result = lib.callback.await('shift_bilforhandler:deliverAll', false)
                        if result and not result.ok and result.error then
                            lib.notify({ type = 'error', title = 'Import', description = result.error })
                        end
                        delivering = false
                    end
                end
            end
        end
        if not inside then hideText() end
        Wait(sleep)
    end
end)

-- ---------------------------------------------------------------------------
-- Bilene på hengeren (lokal pynt hos alle spillere)
-- ---------------------------------------------------------------------------
local cargo = {}  -- [trailer] = { key, cars = {} }

local function clearCargo(trailer)
    local entry = cargo[trailer]
    if not entry then return end
    for _, car in ipairs(entry.cars) do if DoesEntityExist(car) then DeleteEntity(car) end end
    cargo[trailer] = nil
end

--- Plassen på hengeren: offset (punktet på dekket) fra config, ellers regnet ut fra
--- størrelsen. Bilens egen høyde legges til, så hjulene står på dekket.
-- Dekkene på hengeren finnes med stråler rett ned gjennom den (midt i hengeren),
-- så bilene står PÅ dekket og ikke gjennom det. Høyden og helningen huskes per
-- modell og plass.
local deckCache = {}
local function deckHeights(trailer, ly, lx)
    local tmin, tmax = GetModelDimensions(GetEntityModel(trailer))
    local hits, z = {}, tmax.z + 1.0
    for _ = 1, 6 do
        local from = GetOffsetFromEntityInWorldCoords(trailer, lx, ly, z)
        local to = GetOffsetFromEntityInWorldCoords(trailer, lx, ly, tmin.z - 0.5)
        local ray = StartExpensiveSynchronousShapeTestLosProbe(from.x, from.y, from.z, to.x, to.y, to.z, 2, 0, 7)
        local _, hit, pos, _, ent = GetShapeTestResult(ray)
        if hit ~= 1 then break end
        local l = GetOffsetFromEntityGivenWorldCoords(trailer, pos.x, pos.y, pos.z)
        if ent == trailer then hits[#hits + 1] = l.z end
        z = l.z - 0.25
        if z < tmin.z then break end
    end
    return hits
end

-- Dekkene er to hjulspor med åpning i midten: det sjekkes under begge sporene.
local function deckAt(trailer, ly, upper)
    local best
    for _, lx in ipairs({ 0.8, -0.8 }) do
        local hits = deckHeights(trailer, ly, lx)
        if #hits > 0 then
            -- Øvre dekk = første treff ovenfra. Nedre dekk = første treff minst 1 m
            -- under det (ikke rammen under hengeren), ellers det første treffet.
            local z = hits[1]
            if not upper then
                for k = 2, #hits do if hits[k] < hits[1] - 1.0 then z = hits[k] break end end
            end
            if not best or (upper and z > best) or (not upper and z < best) then best = z end
        end
    end
    return best
end

function TrailerSlotOffset(trailer, carHash, i)
    local slot = Config.TrailerSlots[i]
    if not slot then return nil end
    local cmin = GetModelDimensions(carHash)
    if slot.offset then return vec3(slot.offset.x, slot.offset.y, slot.offset.z - cmin.z), slot.pitch or 0.0 end
    local tmin, tmax = GetModelDimensions(GetEntityModel(trailer))
    local length, height = tmax.y - tmin.y, tmax.z - tmin.z
    local centre = (tmax.y + tmin.y) / 2
    local ly = centre + slot.y * length
    local upper = slot.z > 0.35
    local key = GetEntityModel(trailer) .. ':' .. i
    local deck = deckCache[key]
    if not deck then
        local z = deckAt(trailer, ly, upper)
        if z then
            local zf, zb = deckAt(trailer, ly + 1.0, upper), deckAt(trailer, ly - 1.0, upper)
            local pitch = (zf and zb) and math.deg(math.atan(zf - zb, 2.0)) or (slot.pitch or 0.0)
            deck = { z = z, pitch = pitch }
            deckCache[key] = deck
        end
    end
    if deck then return vec3(0.0, ly, deck.z - cmin.z + 0.03), deck.pitch end
    return vec3(0.0, ly, tmin.z + slot.z * height - cmin.z), slot.pitch or 0.0
end

local function buildCargo(trailer, models)
    local key = table.concat(models, ',')
    if cargo[trailer] and cargo[trailer].key == key then return end
    clearCargo(trailer)
    local entry = { key = key, cars = {} }
    cargo[trailer] = entry
    -- Hengerens kollisjon må være lastet før dekkene måles.
    local deadline = GetGameTimer() + 4000
    while DoesEntityExist(trailer) and not HasCollisionLoadedAroundEntity(trailer) and GetGameTimer() < deadline do Wait(100) end
    local base = GetEntityCoords(trailer)
    for i, model in ipairs(models) do
        local hash = joaat(model)
        if i <= #Config.TrailerSlots and IsModelInCdimage(hash) and lib.requestModel(hash, 5000) then
            if not DoesEntityExist(trailer) or cargo[trailer] ~= entry then SetModelAsNoLongerNeeded(hash) return end
            local car = CreateVehicle(hash, base.x, base.y, base.z + 5.0, 0.0, false, false)
            SetModelAsNoLongerNeeded(hash)
            SetEntityCollision(car, false, false)
            SetEntityInvincible(car, true)
            SetVehicleDoorsLocked(car, 2)
            SetVehicleDirtLevel(car, 0.0)
            local offset, pitch = TrailerSlotOffset(trailer, hash, i)
            AttachEntityToEntity(car, trailer, 0, offset.x, offset.y, offset.z, pitch, 0.0, 0.0, false, false, false, false, 2, true)
            entry.cars[#entry.cars + 1] = car
        end
    end
end

AddStateBagChangeHandler('shiftCargo', nil, function(bagName, _, value)
    local trailer = GetEntityFromStateBagName(bagName)
    if trailer == 0 then return end
    CreateThread(function()
        if type(value) == 'table' and #value > 0 then buildCargo(trailer, value) else clearCargo(trailer) end
    end)
end)

-- Hengere som strømmes inn (eller ut) etter at lasset ble satt.
-- Serveren teller hengere med last (GlobalState.shiftBfCargo); er det ingen,
-- letes det ikke gjennom bilene i det hele tatt.
CreateThread(function()
    while true do
        for trailer in pairs(cargo) do
            if not DoesEntityExist(trailer) then clearCargo(trailer) end
        end
        if (GlobalState.shiftBfCargo or 0) > 0 then
        local pos = GetEntityCoords(cache.ped)
        for _, veh in ipairs(GetGamePool('CVehicle')) do
            if GetEntityModel(veh) == TRAILER and not cargo[veh] and #(GetEntityCoords(veh) - pos) < 250.0 then
                local models = Entity(veh).state.shiftCargo
                if type(models) == 'table' and #models > 0 then buildCargo(veh, models) end
            end
        end
        end
        Wait((GlobalState.shiftBfCargo or 0) > 0 and 2000 or 5000)
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    clearBlips()
    removeTarget()
    for trailer in pairs(cargo) do clearCargo(trailer) end
    lib.hideTextUI()
end)
