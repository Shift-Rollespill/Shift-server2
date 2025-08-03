if cfg.vehiclelock == 'auto' then
    if not GetResourceState('Renewed-Vehiclekeys'):find('start') then
        return
    end
elseif cfg.vehiclelock ~= 'Renewed-Vehiclekeys' then
    return
end

giveKeys = function(entity)
    local plate = GetVehicleNumberPlateText(entity)
    exports['Renewed-Vehiclekeys']:addKey(plate)
end
