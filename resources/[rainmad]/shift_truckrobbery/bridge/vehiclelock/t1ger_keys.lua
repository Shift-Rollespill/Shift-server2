if cfg.vehiclelock == 'auto' then
    if not GetResourceState('t1ger_keys'):find('start') then
        return
    end
elseif cfg.vehiclelock ~= 't1ger_keys' then
    return
end

giveKeys = function(entity)
    local plate = GetVehicleNumberPlateText(entity)
    TriggerServerEvent('t1ger_keys:giveCopyKeys', plate, entity, cache.serverId)
end
