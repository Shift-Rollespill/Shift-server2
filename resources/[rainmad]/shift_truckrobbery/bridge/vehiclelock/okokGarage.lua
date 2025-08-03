if cfg.vehiclelock == 'auto' then
    if not GetResourceState('okokGarage'):find('start') then
        return
    end
elseif cfg.vehiclelock ~= 'okokGarage' then
    return
end

giveKeys = function(entity)
    local plate = GetVehicleNumberPlateText(entity)
    TriggerServerEvent('okokGarage:GiveKeys', plate)
end
