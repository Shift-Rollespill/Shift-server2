-- Utstillingsbilene: settes ut lokalt når man er i nærheten av butikken. På
-- dreieskivene i PDM snurrer de (bare mens man er nær nok til å se det).
-- NB: cfx-fm-pdm-ph sin egen FMVehicles er tømt, så MLO-en ikke setter ut egne biler.

local slots = {}       -- [dealer] = { { model, color }, ... } fra serveren
local spawned = {}     -- [dealer] = { [i] = { entity, model, color } }
local busy = {}        -- plasser som er i ferd med å settes ut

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
    -- Finn gulvet/dreieskiva rett under plassen (stråle ned mot verden). Venter
    -- til interiøret i MLO-en er lastet; uten gulv svever eller faller bilen.
    local interior = GetInteriorAtCoords(c.x, c.y, c.z)
    if interior ~= 0 then PinInteriorInMemory(interior) end
    local floor
    local deadline = GetGameTimer() + 8000
    while GetGameTimer() < deadline do
        RequestCollisionAtCoord(c.x, c.y, c.z)
        if interior == 0 or IsInteriorReady(interior) then
            local ray = StartExpensiveSynchronousShapeTestLosProbe(c.x, c.y, c.z + 1.0, c.x, c.y, c.z - 4.0, 1, 0, 7)
            local _, hit, pos = GetShapeTestResult(ray)
            if hit == 1 then floor = pos.z break end
        end
        Wait(200)
    end
    local min = GetModelDimensions(hash)
    local z = floor and (floor - min.z + 0.02) or c.z
    local veh = CreateVehicle(hash, c.x, c.y, z, c.w, false, false)
    SetModelAsNoLongerNeeded(hash)
    SetEntityAsMissionEntity(veh, true, true)
    FreezeEntityPosition(veh, true)
    SetEntityCoordsNoOffset(veh, c.x, c.y, z, false, false, false)
    SetEntityHeading(veh, c.w)
    SetEntityProofs(veh, true, true, true, true, true, true, true, true)
    SetVehicleCanBreak(veh, false)
    SetEntityInvincible(veh, true)
    SetVehicleDoorsLocked(veh, 2)
    SetVehicleDirtLevel(veh, 0.0)
    SetVehicleNumberPlateText(veh, cfg.short:upper():sub(1, 8))
    SetVehicleColours(veh, data.color or 0, data.color or 0)
    SetVehicleEngineOn(veh, false, true, true)
    FreezeEntityPosition(veh, true)
    spawned[dealer] = spawned[dealer] or {}
    spawned[dealer][i] = { entity = veh, model = data.model, color = data.color, heading = c.w, pos = GetEntityCoords(veh) }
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
        local key = dealer .. ':' .. i
        if not have and want and not busy[key] then
            busy[key] = true
            spawnSlot(dealer, i)
            busy[key] = nil
        end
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

-- Dreieskivene. Selve snurringen må skje hver frame (ellers hakker den), men
-- sjekken av om en bil har flyttet seg gjøres bare to ganger i sekundet.
CreateThread(function()
    local nextCheck = 0
    while true do
        local sleep = 1000
        local pos = GetEntityCoords(cache.ped)
        local now = GetGameTimer()
        local check = now >= nextCheck
        if check then nextCheck = now + 500 end
        for dealer, list in pairs(spawned) do
            local cfg = Config.Dealerships[dealer]
            if #(pos - cfg.area.coords) < 90.0 then
                local frame = GetFrameTime() * 60.0
                for i, s in pairs(list) do
                    local ent = s.entity
                    if DoesEntityExist(ent) then
                        -- Har bilen flyttet seg (dyttet, falt, fløyet), settes den tilbake.
                        if check and s.pos and #(GetEntityCoords(ent) - s.pos) > 0.3 then
                            FreezeEntityPosition(ent, true)
                            SetEntityVelocity(ent, 0.0, 0.0, 0.0)
                            SetEntityCoordsNoOffset(ent, s.pos.x, s.pos.y, s.pos.z, false, false, false)
                        end
                        local rotate = cfg.showroom[i].rotate
                        if rotate then
                            sleep = 0
                            s.heading = (s.heading + rotate * frame) % 360.0
                            SetEntityHeading(ent, s.heading)
                        elseif sleep > 500 then
                            sleep = 500
                        end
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

-- Kartblip for forhandlerne som har blip.show = true i dealerships.lua.
local dealerBlips = {}
CreateThread(function()
    for _, cfg in pairs(Config.Dealerships) do
        local b = cfg.blip
        if b and b.show then
            local blip = AddBlipForCoord(b.coords.x, b.coords.y, b.coords.z)
            SetBlipSprite(blip, b.sprite or 523)
            SetBlipColour(blip, b.color or 3)
            SetBlipScale(blip, b.scale or 0.7)
            SetBlipDisplay(blip, 4)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentSubstringPlayerName(cfg.label)
            EndTextCommandSetBlipName(blip)
            dealerBlips[#dealerBlips + 1] = blip
        end
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for _, blip in ipairs(dealerBlips) do if DoesBlipExist(blip) then RemoveBlip(blip) end end
end)
