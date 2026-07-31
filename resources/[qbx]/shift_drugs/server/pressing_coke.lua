local function isNearAnyStation(source, stations, radius)
    local ped = GetPlayerPed(source)
    if not ped or ped == 0 then return false end

    local playerCoords = GetEntityCoords(ped)
    for _, station in ipairs(stations) do
        if #(playerCoords - vector3(station.x, station.y, station.z)) <= radius then return true end
    end
    return false
end

local function pressRecipe(source, recipe)
    if not isNearAnyStation(source, Config.Press.stations, Config.Press.radius) then return false, 'too_far' end

    if (exports.ox_inventory:Search(source, 'count', recipe.inputItem) or 0) < recipe.inputCount then
        return false, 'missing_items'
    end

    if not exports.ox_inventory:RemoveItem(source, recipe.inputItem, recipe.inputCount) then
        return false, 'remove_failed'
    end

    if not exports.ox_inventory:AddItem(source, recipe.outputItem, recipe.outputCount) then
        exports.ox_inventory:AddItem(source, recipe.inputItem, recipe.inputCount)
        return false, 'inventory_full'
    end

    return true
end

lib.callback.register('shift_drugs:server:pressSmallBrick', function(source)
    return pressRecipe(source, Config.Press.smallBrick)
end)

lib.callback.register('shift_drugs:server:pressLargeBrick', function(source)
    return pressRecipe(source, Config.Press.largeBrick)
end)
