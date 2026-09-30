local activeHelicopter
local spawning = false

local function notify(description, notifyType)
    lib.notify({
        title = 'Helikopter',
        description = description,
        type = notifyType or 'inform'
    })
end

local function isSpawnClear(coords)
    return not IsAnyVehicleNearPoint(coords.x, coords.y, coords.z, Config.SpawnClearRadius)
end

local function spawnHelicopter(helipadName)
    if spawning then return end

    local helipad = Config.Helipads[helipadName]
    if not helipad then return end

    if activeHelicopter and DoesEntityExist(activeHelicopter) and not IsEntityDead(activeHelicopter) then
        notify('Du har allerede tatt ut et helikopter.', 'error')
        return
    end
    activeHelicopter = nil

    if not isSpawnClear(helipad.spawn.xyz) then
        notify('Helikopterplassen er blokkert.', 'error')
        return
    end

    spawning = true
    local allowed = lib.callback.await('shift_helipad:server:canSpawn', false, helipadName)
    if not allowed then
        spawning = false
        return
    end

    local model = joaat(helipad.model)
    if not IsModelInCdimage(model) or not IsModelAVehicle(model) then
        notify(('Ugyldig helikoptermodell: %s'):format(helipad.model), 'error')
        spawning = false
        return
    end

    lib.requestModel(model)

    local spawn = helipad.spawn
    local vehicle = CreateVehicle(model, spawn.x, spawn.y, spawn.z, spawn.w, true, true)
    SetModelAsNoLongerNeeded(model)

    if vehicle == 0 or not DoesEntityExist(vehicle) then
        notify('Kunne ikke ta ut helikopteret.', 'error')
        spawning = false
        return
    end

    activeHelicopter = vehicle
    SetEntityAsMissionEntity(vehicle, true, true)
    SetVehicleOnGroundProperly(vehicle)
    SetVehRadioStation(vehicle, 'OFF')

    local netId = NetworkGetNetworkIdFromEntity(vehicle)
    SetNetworkIdCanMigrate(netId, true)

    local registered, remaining, savedProperties = lib.callback.await(
        'shift_helipad:server:registerHelicopter',
        false,
        netId,
        helipadName
    )

    if not registered then
        DeleteEntity(vehicle)
        activeHelicopter = nil
        notify('Helikopteret kunne ikke registreres, eller lageret er tomt.', 'error')
        spawning = false
        return
    end

    if savedProperties then
        lib.setVehicleProperties(vehicle, savedProperties)
    else
        SetVehicleFuelLevel(vehicle, 100.0)
    end

    SetVehicleEngineOn(vehicle, true, true, false)

    TaskWarpPedIntoVehicle(cache.ped, vehicle, -1)
    notify(('Helikopteret er klart. %s igjen på lager.'):format(remaining), 'success')
    spawning = false
end

local function returnHelicopter(helipadName)
    local vehicle = GetVehiclePedIsIn(cache.ped, false)
    if vehicle == 0 or GetPedInVehicleSeat(vehicle, -1) ~= cache.ped then
        notify('Du må sitte i pilotsetet på helikopteret.', 'error')
        return
    end

    if GetVehicleClass(vehicle) ~= 15 then
        notify('Dette er ikke et helikopter.', 'error')
        return
    end

    local properties = lib.getVehicleProperties(vehicle)
    local returned, remaining = lib.callback.await(
        'shift_helipad:server:returnHelicopter',
        false,
        NetworkGetNetworkIdFromEntity(vehicle),
        helipadName,
        properties
    )

    if not returned then return end

    if vehicle == activeHelicopter then activeHelicopter = nil end
    notify(('Helikopteret er levert tilbake. %s tilgjengelig.'):format(remaining), 'success')
end

local textVisible = false

local function hideInteractionText()
    if not textVisible then return end
    lib.hideTextUI()
    textVisible = false
end

CreateThread(function()
    while true do
        local sleep = 1000
        local playerCoords = GetEntityCoords(cache.ped)
        local closestName
        local closestDistance = Config.InteractionDistance + 0.01

        for name, helipad in pairs(Config.Helipads) do
            local distance = #(playerCoords - helipad.interaction)
            if distance < closestDistance then
                closestName = name
                closestDistance = distance
            end
        end

        if closestName then
            sleep = 0
            local vehicle = GetVehiclePedIsIn(cache.ped, false)
            local isSystemHelicopter = vehicle ~= 0
                and GetPedInVehicleSeat(vehicle, -1) == cache.ped
                and Entity(vehicle).state.shiftHelipad == closestName

            local text = isSystemHelicopter and '[E] Sett inn' or (vehicle == 0 and '[E] Ta ut' or nil)
            local isOpen, currentText = lib.isTextUIOpen()

            if text and (not isOpen or currentText ~= text) then
                lib.showTextUI(text)
                textVisible = true
            elseif not text then
                hideInteractionText()
            end

            if text and IsControlJustReleased(0, 38) then
                if isSystemHelicopter then
                    returnHelicopter(closestName)
                elseif vehicle == 0 then
                    spawnHelicopter(closestName)
                end
            end
        else
            hideInteractionText()
        end

        Wait(sleep)
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= cache.resource then return end
    hideInteractionText()
    if activeHelicopter and DoesEntityExist(activeHelicopter) then
        DeleteEntity(activeHelicopter)
    end
end)
