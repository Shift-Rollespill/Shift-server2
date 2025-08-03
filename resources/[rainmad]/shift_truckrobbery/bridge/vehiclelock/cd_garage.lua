if cfg.vehiclelock == 'auto' then
    if not GetResourceState('cd_garage'):find('start') then
        return
    end
elseif cfg.vehiclelock ~= 'cd_garage' then
    return
end

giveKeys = function(entity)
    TriggerEvent('cd_garage:AddKeys', exports['cd_garage']:GetPlate(entity))
end
