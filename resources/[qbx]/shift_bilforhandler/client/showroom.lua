-- Utstillingsbilene: settes ut lokalt når man er i nærheten av butikken. På
-- dreieskivene i PDM snurrer de (bare mens man er nær nok til å se det).
-- NB: cfx-fm-pdm-ph sin egen FMVehicles er tømt, så MLO-en ikke setter ut egne biler.

local slots = {}       -- [dealer] = { { model, color }, ... } fra serveren
local spawned = {}     -- [dealer] = { [i] = { entity, model, color } }

local function despawnDealer(dealer)
    for _, s in pairs(spawned[dealer] or {}) do
        if DoesEntityExist(s.entity) then DeleteEntity(s.entity) end
    end
    spawned[dealer] = nil
end

local function spawnSlot(dealer, i)
    local cfg = Config.Dealerships[dealer]
    local place = cfg.showroom[i]
    local data = slots[dealer] and slots[dealer][i]
    if not place or not data then return end
    local hash = joaat(data.model)
    if not IsModelInCdimage(hash) or not lib.requestModel(hash, 8000) then return end
    local c = place.coords
    local veh = CreateVehicle(hash, c.x, c.y, c.z, c.w, false, false)
    SetModelAsNoLongerNeeded(hash)
    SetEntityAsMissionEntity(veh, true, true)
    SetVehicleOnGroundProperly(veh)
    SetEntityInvincible(veh, true)
    SetVehicleDoorsLocked(veh, 2)
    SetVehicleDirtLevel(veh, 0.0)
    SetVehicleNumberPlateText(veh, cfg.short:upper():sub(1, 8))
    SetVehicleColours(veh, data.color or 0, data.color or 0)
    SetVehicleEngineOn(veh, false, true, true)
    FreezeEntityPosition(veh, true)
    spawned[dealer] = spawned[dealer] or {}
    spawned[dealer][i] = { entity = veh, model = data.model, color = data.color, heading = c.w }
end

local function syncDealer(dealer)
    local cfg = Config.Dealerships[dealer]
    for i in ipairs(cfg.showroom or {}) do
        local have = spawned[dealer] and spawned[dealer][i]
        local want = slots[dealer] and slots[dealer][i]
        if have and (not want or have.model ~= want.model or have.color ~= want.color or not DoesEntityExist(have.entity)) then
            if DoesEntityExist(have.entity) then DeleteEntity(have.entity) end
            spawned[dealer][i] = nil
            have = nil
        end
        if not have and want then spawnSlot(dealer, i) end
    end
end

RegisterNetEvent('shift_bilforhandler:showroom', function(data)
    slots = data or {}
    for dealer in pairs(spawned) do syncDealer(dealer) end
end)

CreateThread(function()
    Wait(2500)
    slots = lib.callback.await('shift_bilforhandler:getShowroom', false) or {}
end)

-- Setter ut / fjerner bilene etter avstand.
CreateThread(function()
    while true do
        local pos = GetEntityCoords(cache.ped)
        for dealer, cfg in pairs(Config.Dealerships) do
            local d = #(pos - cfg.area.coords)
            if d < cfg.area.radius + 40.0 then
                syncDealer(dealer)
            elseif spawned[dealer] and d > cfg.area.radius + 70.0 then
                despawnDealer(dealer)
            end
        end
        Wait(2000)
    end
end)

-- Dreieskivene.
CreateThread(function()
    while true do
        local sleep = 1000
        local pos = GetEntityCoords(cache.ped)
        for dealer, list in pairs(spawned) do
            local cfg = Config.Dealerships[dealer]
            if #(pos - cfg.area.coords) < 90.0 then
                for i, s in pairs(list) do
                    local rotate = cfg.showroom[i].rotate
                    if rotate and DoesEntityExist(s.entity) then
                        sleep = 0
                        s.heading = (s.heading + rotate * GetFrameTime() * 60.0) % 360.0
                        SetEntityHeading(s.entity, s.heading)
                    end
                end
            end
        end
        Wait(sleep)
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for dealer in pairs(spawned) do despawnDealer(dealer) end
end)
