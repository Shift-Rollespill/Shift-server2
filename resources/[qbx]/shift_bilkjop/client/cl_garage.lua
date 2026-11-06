-- Garasjen på ansattparkeringene: felles tjenestebiler (flåten) og egne biler.
-- Til fots ved punktet: [E] Garasje. Bak rattet i nærheten: [E] Parker kjøretøy.
local shown, open, busy = nil, false, false

local function hidePrompt()
    if shown then lib.hideTextUI() shown = nil end
end

local function showPrompt(text)
    if shown ~= text then lib.showTextUI(text) shown = text end
end

-- Etaten som eier garasjen og at spilleren er på vakt der.
local function member(dealerKey)
    local job = QBX.PlayerData and QBX.PlayerData.job
    local laptop = Config.Laptops[dealerKey]
    return LocalPlayer.state.isLoggedIn and job and laptop and job.name == laptop.job and job.onduty
end

local function closeGarage()
    if not open then return end
    open = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "garage:close" })
end

local function openGarage()
    if open or busy then return end
    busy = true
    local data = lib.callback.await("shift_bilkjop:garage:list", false)
    busy = false
    if not data or data.error then
        return lib.notify({ title = "Garasje", description = data and data.error or "Garasjen svarer ikke.", type = "error" })
    end
    open = true
    hidePrompt()
    SetNuiFocus(true, true)
    SendNUIMessage({ action = "garage:open", payload = data })
end

local function fuelOf(vehicle)
    local ok, fuel = pcall(function() return exports["cdn-fuel"]:GetFuel(vehicle) end)
    return ok and tonumber(fuel) or GetVehicleFuelLevel(vehicle)
end

local function park()
    local vehicle = cache.vehicle
    if busy or not vehicle or cache.seat ~= -1 then return end
    busy = true
    hidePrompt()
    local ok, message = lib.callback.await("shift_bilkjop:garage:park", false, VehToNet(vehicle), {
        props = lib.getVehicleProperties(vehicle),
        fuel = fuelOf(vehicle),
        engine = GetVehicleEngineHealth(vehicle),
        body = GetVehicleBodyHealth(vehicle),
    })
    busy = false
    lib.notify({ title = "Garasje", description = message or (ok and "Parkert." or "Kunne ikke parkere."), type = ok and "success" or "error" })
end

CreateThread(function()
    for dealerKey, fleet in pairs(Config.Fleet or {}) do
        for _, point in ipairs(fleet.points) do
            local p = lib.points.new({ coords = point.coords, distance = math.max(Config.FleetParkDistance or 14.0, Config.FleetOpenDistance or 2.5) })

            function p:onExit() hidePrompt() end

            function p:nearby()
                if open or not member(dealerKey) then return hidePrompt() end
                local vehicle = cache.vehicle
                if vehicle then
                    if cache.seat ~= -1 then return hidePrompt() end
                    showPrompt("[E] Parker kjøretøy")
                    if IsControlJustReleased(0, 38) then park() end
                elseif self.currentDistance <= (Config.FleetOpenDistance or 2.5) then
                    showPrompt("[E] Garasje")
                    if IsControlJustReleased(0, 38) then CreateThread(openGarage) end
                else
                    hidePrompt()
                end
            end
        end
    end
end)

-- Drivstoff og skade fra garasjen settes når bilen finnes hos oss.
RegisterNetEvent("shift_bilkjop:garage:spawned", function(netId, condition)
    local vehicle = lib.waitFor(function()
        if NetworkDoesEntityExistWithNetworkId(netId) then return NetToVeh(netId) end
    end, nil, 10000)
    if not vehicle or not condition then return end
    local fuel = tonumber(condition.fuel) or 100
    pcall(function() exports["cdn-fuel"]:SetFuel(vehicle, fuel) end)
    SetVehicleFuelLevel(vehicle, fuel + 0.0)
    SetVehicleEngineHealth(vehicle, (tonumber(condition.engine) or 1000) + 0.0)
    SetVehicleBodyHealth(vehicle, (tonumber(condition.body) or 1000) + 0.0)
end)

RegisterNUICallback("garage:close", function(_, cb)
    closeGarage()
    cb({ ok = true })
end)

RegisterNUICallback("garage:takeOut", function(data, cb)
    if busy or type(data) ~= "table" then return cb({ ok = false }) end
    busy = true
    local ok, message = lib.callback.await("shift_bilkjop:garage:takeOut", false, data.kind, data.id)
    busy = false
    cb({ ok = ok == true, message = message })
    if ok then
        closeGarage()
        lib.notify({ title = "Garasje", description = message, type = "success" })
    end
end)

AddEventHandler("onResourceStop", function(resource)
    if resource ~= GetCurrentResourceName() then return end
    hidePrompt()
    if open then SetNuiFocus(false, false) end
end)
