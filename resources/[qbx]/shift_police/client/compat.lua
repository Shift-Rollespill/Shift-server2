exports('IsHandcuffed', function()
    return LocalPlayer.state.isCuffed == true
end)

local function sendLegacyPoliceAlert(coords, message)
    if GetResourceState('ps-dispatch') ~= 'started' then return end

    coords = type(coords) == 'vector3' and coords or GetEntityCoords(cache.ped)

    exports['ps-dispatch']:CustomAlert({
        coords = coords,
        message = message or 'Politi varsel',
        dispatchCode = 'policealert',
        code = '10-90',
        icon = 'fas fa-shield-halved',
        priority = 2,
        radius = 0,
        sprite = 161,
        color = 1,
        scale = 1.0,
        length = 3
    })
end

RegisterNetEvent('shift_police:client:legacyPoliceAlert', function(message)
    sendLegacyPoliceAlert(nil, message)
end)

RegisterNetEvent('police:client:policeAlert', function(coords, message)
    sendLegacyPoliceAlert(coords, message)
end)

RegisterNetEvent('police:client:SendPoliceEmergencyAlert', function()
    if GetResourceState('ps-dispatch') == 'started' then
        exports['ps-dispatch']:OfficerInDistress()
    end
end)
