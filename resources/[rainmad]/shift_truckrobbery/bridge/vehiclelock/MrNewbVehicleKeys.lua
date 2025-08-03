if cfg.vehiclelock == 'auto' then
    if not GetResourceState('MrNewbVehicleKeys'):find('start') then
        return
    end
    cfg.vehiclelock = 'MrNewbVehicleKeys'
elseif cfg.vehiclelock ~= 'MrNewbVehicleKeys' then
    return
end

giveKeys = function(entity)
    exports.MrNewbVehicleKeys:GiveKeys(entity)
end
