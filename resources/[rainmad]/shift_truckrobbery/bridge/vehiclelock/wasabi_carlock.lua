if cfg.vehiclelock == 'auto' then
    if not GetResourceState('wasabi_carlock'):find('start') then
        return
    end
elseif cfg.vehiclelock ~= 'wasabi_carlock' then
    return
end

giveKeys = function(entity)
    local plate = GetVehicleNumberPlateText(entity)
    exports.wasabi_carlock:GiveKey(plate)
end
