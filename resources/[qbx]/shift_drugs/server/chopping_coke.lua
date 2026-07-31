-- Hakkestasjon: coca-blader + bakepulver -> løst kokainpulver, i én operasjon.
local function isNearAnyStation(source, coordsList, radius)
    local ped = GetPlayerPed(source)
    if not ped or ped == 0 then return false end

    local playerCoords = GetEntityCoords(ped)
    for _, coords in ipairs(coordsList) do
        if #(playerCoords - coords) <= radius then return true end
    end
    return false
end

lib.callback.register('shift_drugs:server:makeCoke', function(source)
    local cfg = Config.Coke

    if not isNearAnyStation(source, cfg.stations, cfg.radius) then
        return false, 'too_far'
    end

    if (exports.ox_inventory:Search(source, 'count', cfg.leafItem) or 0) < cfg.leafCount then
        return false, 'missing_leaves'
    end

    if (exports.ox_inventory:Search(source, 'count', cfg.bakingSodaItem) or 0) < cfg.bakingSodaCount then
        return false, 'missing_baking_soda'
    end

    if not exports.ox_inventory:RemoveItem(source, cfg.leafItem, cfg.leafCount) then
        return false, 'remove_failed'
    end

    if not exports.ox_inventory:RemoveItem(source, cfg.bakingSodaItem, cfg.bakingSodaCount) then
        exports.ox_inventory:AddItem(source, cfg.leafItem, cfg.leafCount)
        return false, 'remove_failed'
    end

    if not exports.ox_inventory:AddItem(source, cfg.outputItem, cfg.outputCount) then
        exports.ox_inventory:AddItem(source, cfg.leafItem, cfg.leafCount)
        exports.ox_inventory:AddItem(source, cfg.bakingSodaItem, cfg.bakingSodaCount)
        return false, 'inventory_full'
    end

    return true
end)
