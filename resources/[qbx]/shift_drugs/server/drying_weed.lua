-- Tørkestasjon: grener -> tørket marihuana.
local function isNearAnyStation(source, coordsList, radius)
    local ped = GetPlayerPed(source)
    if not ped or ped == 0 then return false end

    local playerCoords = GetEntityCoords(ped)
    for _, coords in ipairs(coordsList) do
        if #(playerCoords - coords) <= radius then return true end
    end
    return false
end

lib.callback.register('shift_drugs:server:dryWeed', function(source)
    local cfg = Config.WeedDrying

    if not isNearAnyStation(source, cfg.stations, cfg.radius) then
        return false, 'too_far'
    end

    if (exports.ox_inventory:Search(source, 'count', cfg.inputItem) or 0) < cfg.inputCount then
        return false, 'missing_items'
    end

    if not exports.ox_inventory:RemoveItem(source, cfg.inputItem, cfg.inputCount) then
        return false, 'remove_failed'
    end

    if not exports.ox_inventory:AddItem(source, cfg.outputItem, cfg.outputCount) then
        exports.ox_inventory:AddItem(source, cfg.inputItem, cfg.inputCount)
        return false, 'inventory_full'
    end

    return true
end)
