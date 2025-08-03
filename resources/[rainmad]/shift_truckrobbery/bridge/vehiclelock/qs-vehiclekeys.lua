if cfg.vehiclelock == 'auto' then
    if not GetResourceState('qs-vehiclekeys'):find('start') then
        return
    end
elseif cfg.vehiclelock ~= 'qs-vehiclekeys' then
    return
end

local function strTrim(str)
    return string.gsub(str, '^%s*(.-)%s*$', '%1')
end

giveKeys = function(entity)
    local model = GetDisplayNameFromVehicleModel(GetEntityModel(entity))
    local plate = GetVehicleNumberPlateText(entity)
    exports['qs-vehiclekeys']:GiveKeys(plate, model, true)
end
