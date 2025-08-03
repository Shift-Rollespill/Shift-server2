if cfg.vehiclelock == 'auto' then
    if not GetResourceState('qb-vehiclekeys'):find('start') then
        return
    end
elseif cfg.vehiclelock ~= 'qb-vehiclekeys' then
    return
end

local function strTrim(str)
    return string.gsub(str, '^%s*(.-)%s*$', '%1')
end

giveKeys = function(entity)
    local plate = GetVehicleNumberPlateText(entity)
    TriggerEvent('qb-vehiclekeys:client:AddKeys', strTrim(plate))
    -- TriggerEvent('vehiclekeys:client:SetOwner', strTrim(plate))
end
