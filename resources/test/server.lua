RegisterNetEvent('tow:winchVehicle', function(netId, toCoords)
    local veh = NetworkGetEntityFromNetworkId(netId)
    if not veh then return end

    SetEntityCoords(veh, toCoords.x, toCoords.y, toCoords.z, false, false, false, true)
    FreezeEntityPosition(veh, true)
end)
