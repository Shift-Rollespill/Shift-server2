-- Import på klienten: blips og GPS for de ansatte, kobling av hengeren, bilene på
-- hengeren (pynt hos alle spillere), «Last av» og lagersonen.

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

local function coordBlip(key, coords, label, sprite, color, route)
    local b = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(b, sprite)
    SetBlipColour(b, color)
    SetBlipScale(b, 0.85)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName(label)
    EndTextCommandSetBlipName(b)
    if route then SetBlipRoute(b, true) SetBlipRouteColour(b, color) end
    blips[key] = b
end

local function updateBlips()
    clearBlips()
    local c = cfg()
    if not view or not c then return end
    local truck = view.truck and NetworkDoesNetworkIdExist(view.truck) and NetToVeh(view.truck) or 0
    if truck ~= 0 then
        local b = AddBlipForEntity(truck)
        SetBlipSprite(b, Config.Import.blip.sprite)
        SetBlipColour(b, Config.Import.blip.color)
        SetBlipScale(b, Config.Import.blip.scale)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentSubstringPlayerName('Importlastebil')
        EndTextCommandSetBlipName(b)
        blips.truck = b
    end
    if view.stage == 'truck' or view.stage == 'pickup' then
        coordBlip('pickup', c.import.pickup, 'Hentested (import)', 478, 47, view.stage == 'pickup')
    elseif view.stage == 'return' then
        coordBlip('delivery', c.import.delivery, 'Leveringssone', 479, 2, true)
    elseif view.stage == 'unload' then
        coordBlip('delivery', c.import.delivery, 'Leveringssone', 479, 2, false)
        coordBlip('store', c.import.store, 'Lagersone', 357, 3, false)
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
        lib.notify({ type = 'success', title = 'Import', description = ('%s er satt ned bak hengeren. Kjør den inn i lagersonen.'):format(result.name) })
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
            label = 'Last av bil',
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
            -- Lastebilen var ikke strømmet inn da blipsene ble laget.
            if truck ~= 0 and not blips.truck then updateBlips() end
            local veh = cache.vehicle
            if truck ~= 0 and veh == truck and GetPedInVehicleSeat(truck, -1) == cache.ped then
                sleep = 300
                if view.stage == 'truck' and not started then
                    started = true
                    TriggerServerEvent('shift_bilforhandler:importStarted')
                end
                local now = GetGameTimer()
                -- Koble hengeren automatisk når lastebilen står ved den.
                if trailer ~= 0 and not IsVehicleAttachedToTrailer(truck) and #(GetEntityCoords(trailer) - GetEntityCoords(truck)) < 16.0 and now - lastTry > 3000 then
                    lastTry = now
                    NetworkRequestControlOfEntity(trailer)
                    AttachVehicleToTrailer(truck, trailer, 1.1)
                end
                local slow = GetEntitySpeed(truck) < 1.5
                if (view.stage == 'pickup' or view.stage == 'truck') and slow and #(GetEntityCoords(truck) - c.import.pickup.xyz) <= Config.Import.pickupRadius and now - lastTry > 3000 then
                    lastTry = now
                    if not IsVehicleAttachedToTrailer(truck) then
                        lib.notify({ type = 'error', title = 'Import', description = 'Hengeren må være koblet på.' })
                    elseif lib.progressBar({ duration = 6000, label = 'Bilene lastes på hengeren …', canCancel = false, disable = { move = true, car = true } }) then
                        if lib.callback.await('shift_bilforhandler:arrivePickup', false) then
                            lib.notify({ type = 'success', title = 'Import', description = 'Lastet! Kjør tilbake til leveringssonen ved butikken.' })
                        end
                    end
                elseif view.stage == 'return' and slow and trailer ~= 0 and #(GetEntityCoords(trailer) - c.import.delivery) <= Config.Import.deliveryRadius and now - lastTry > 3000 then
                    lastTry = now
                    if lib.callback.await('shift_bilforhandler:arriveDelivery', false) then
                        lib.notify({ type = 'success', title = 'Import', description = 'Parkert. Gå til hengeren og last av bilene.' })
                    end
                end
            end
        end
        if not view then started = false end
        Wait(sleep)
    end
end)

-- Ringer på bakken der noe skal skje (bare når man er i nærheten).
CreateThread(function()
    while true do
        local c = cfg()
        local sleep = 1500
        if view and c then
            local pos = GetEntityCoords(cache.ped)
            local rings = {}
            if view.stage == 'truck' or view.stage == 'pickup' then rings[#rings + 1] = { c.import.pickup.xyz, Config.Import.pickupRadius, 255, 181, 71 } end
            if view.stage == 'return' or view.stage == 'unload' then rings[#rings + 1] = { c.import.delivery, Config.Import.deliveryRadius, 61, 214, 140 } end
            if view.stage == 'unload' or view.stored < view.unloaded then rings[#rings + 1] = { c.import.store, Config.Import.storeRadius, 61, 123, 255 } end
            local near = false
            for _, r in ipairs(rings) do
                if #(pos - r[1]) < 90.0 then
                    near = true
                    DrawMarker(25, r[1].x, r[1].y, r[1].z - 0.95, 0, 0, 0, 0, 0, 0, r[2] * 2.0, r[2] * 2.0, 1.0, r[3], r[4], r[5], 90, false, false, 2, false, nil, nil, false)
                end
            end
            if near then sleep = 0 end
        end
        Wait(sleep)
    end
end)

-- ---------------------------------------------------------------------------
-- Lagersonen: kjør en importbil inn og sett den på lager
-- ---------------------------------------------------------------------------
CreateThread(function()
    local shown = false
    while true do
        local sleep = 1000
        local veh = cache.vehicle
        local info = veh and Entity(veh).state.shiftImportCar
        local c = info and Config.Dealerships[info.dealer]
        if c and info.dealer == myDealerKey and GetPedInVehicleSeat(veh, -1) == cache.ped and #(GetEntityCoords(veh) - c.import.store) <= Config.Import.storeRadius then
            sleep = 0
            if not shown then lib.showTextUI('[E] Sett bilen på lager', { icon = 'warehouse' }) shown = true end
            if IsControlJustPressed(0, 38) and GetEntitySpeed(veh) < 2.0 then
                lib.hideTextUI() shown = false
                TaskLeaveVehicle(cache.ped, veh, 0)
                Wait(1500)
                local result = lib.callback.await('shift_bilforhandler:store', false, VehToNet(veh))
                if result and result.ok then
                    lib.notify({ type = 'success', title = 'Lager', description = ('%s er på lager (%d stk).'):format(result.name, result.stock) })
                elseif result and result.error then
                    lib.notify({ type = 'error', title = 'Lager', description = result.error })
                end
            end
        elseif shown then
            lib.hideTextUI() shown = false
        end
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
function TrailerSlotOffset(trailer, carHash, i)
    local slot = Config.TrailerSlots[i]
    if not slot then return nil end
    local cmin = GetModelDimensions(carHash)
    if slot.offset then return vec3(slot.offset.x, slot.offset.y, slot.offset.z - cmin.z), slot.pitch or 0.0 end
    local tmin, tmax = GetModelDimensions(GetEntityModel(trailer))
    local length, height = tmax.y - tmin.y, tmax.z - tmin.z
    local centre = (tmax.y + tmin.y) / 2
    return vec3(0.0, centre + slot.y * length, tmin.z + slot.z * height - cmin.z), slot.pitch or 0.0
end

local function buildCargo(trailer, models)
    local key = table.concat(models, ',')
    if cargo[trailer] and cargo[trailer].key == key then return end
    clearCargo(trailer)
    local entry = { key = key, cars = {} }
    cargo[trailer] = entry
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
CreateThread(function()
    while true do
        for trailer in pairs(cargo) do
            if not DoesEntityExist(trailer) then clearCargo(trailer) end
        end
        local pos = GetEntityCoords(cache.ped)
        for _, veh in ipairs(GetGamePool('CVehicle')) do
            if GetEntityModel(veh) == TRAILER and not cargo[veh] and #(GetEntityCoords(veh) - pos) < 250.0 then
                local models = Entity(veh).state.shiftCargo
                if type(models) == 'table' and #models > 0 then buildCargo(veh, models) end
            end
        end
        Wait(2000)
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    clearBlips()
    removeTarget()
    for trailer in pairs(cargo) do clearCargo(trailer) end
    lib.hideTextUI()
end)
