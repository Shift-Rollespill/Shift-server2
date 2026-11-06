-- Reparasjonsbenk for politiet: kjør inn til punktet, trykk E som sjåfør.
local REASONS = {
    job = 'Bare politiet på vakt kan bruke benken.',
    far = 'Du står for langt unna benken.',
    mechanics = 'Det er mekanikere på vakt. Kjør til et verksted.',
    cooldown = 'Vent litt før du reparerer igjen.',
}

local busy = false
local shown = false

local function hidePrompt()
    if shown then lib.hideTextUI() shown = false end
end

local function repair(index)
    local veh = cache.vehicle
    if busy or not veh or GetPedInVehicleSeat(veh, -1) ~= cache.ped then return end
    local ok, why = lib.callback.await('shift_politireparasjon:canRepair', false, index)
    if not ok then return lib.notify({ title = 'Reparasjon', description = REASONS[why] or 'Det går ikke nå.', type = 'error' }) end

    busy = true
    hidePrompt()
    FreezeEntityPosition(veh, true)
    SetVehicleEngineOn(veh, false, true, true)
    local done = lib.progressBar({
        duration = Config.RepairMs,
        label = 'Reparerer kjøretøyet',
        canCancel = true,
        disable = { move = true, car = true, combat = true },
    })
    FreezeEntityPosition(veh, false)

    if done and lib.callback.await('shift_politireparasjon:finish', false, index) then
        SetVehicleFixed(veh)
        SetVehicleDeformationFixed(veh)
        SetVehicleEngineHealth(veh, 1000.0)
        SetVehicleBodyHealth(veh, 1000.0)
        SetVehiclePetrolTankHealth(veh, 1000.0)
        SetVehicleDirtLevel(veh, 0.0)
        lib.notify({ title = 'Reparasjon', description = 'Kjøretøyet er reparert.', type = 'success' })
    elseif done then
        lib.notify({ title = 'Reparasjon', description = 'Reparasjonen ble avbrutt.', type = 'error' })
    end
    busy = false
end

CreateThread(function()
    for i, bench in ipairs(Config.Benches) do
        local point = lib.points.new({ coords = bench.coords, distance = bench.radius })

        function point:onExit() hidePrompt() end

        function point:nearby()
            local veh = cache.vehicle
            if busy or not veh or GetPedInVehicleSeat(veh, -1) ~= cache.ped then return hidePrompt() end
            if not shown then lib.showTextUI('[E] Reparer kjøretøyet') shown = true end
            if IsControlJustReleased(0, 38) then repair(i) end
        end
    end
end)

AddEventHandler('onResourceStop', function(name)
    if name == GetCurrentResourceName() then hidePrompt() end
end)
