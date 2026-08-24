-- Pakkebenk for hasj: weed_branch (bud) + empty_bag -> weed_bag. Krever
-- fysisk oppmøte ved et av bordene (se client/bench_weed.lua), i tillegg til
-- at klienten allerede har sjekket beholdning før minispillet i det hele tatt
-- åpnes. Denne callbacken er den autoritative sjekken og gjøres på nytt her
-- siden inventaret kan ha endret seg mens minispillet pågikk.
local function isNearAnyStation(source, stations, radius)
    local ped = GetPlayerPed(source)
    if not ped or ped == 0 then return false end

    local playerCoords = GetEntityCoords(ped)
    for _, station in ipairs(stations) do
        if #(playerCoords - station.xyz) <= radius then return true end
    end
    return false
end

lib.callback.register('shift_drugs:server:packWeedBench', function(source)
    local cfg = Config.WeedBench

    if not isNearAnyStation(source, cfg.stations, cfg.radius) then
        return false, 'too_far'
    end

    if (exports.ox_inventory:Search(source, 'count', cfg.budItem) or 0) < cfg.budCountPerBag then
        return false, 'missing_bud'
    end

    if (exports.ox_inventory:Search(source, 'count', cfg.bagItem) or 0) < cfg.bagCountPerBag then
        return false, 'missing_bag'
    end

    if not exports.ox_inventory:RemoveItem(source, cfg.budItem, cfg.budCountPerBag) then
        return false, 'remove_failed'
    end

    if not exports.ox_inventory:RemoveItem(source, cfg.bagItem, cfg.bagCountPerBag) then
        exports.ox_inventory:AddItem(source, cfg.budItem, cfg.budCountPerBag)
        return false, 'remove_failed'
    end

    if not exports.ox_inventory:AddItem(source, cfg.outputItem, cfg.outputCount) then
        exports.ox_inventory:AddItem(source, cfg.budItem, cfg.budCountPerBag)
        exports.ox_inventory:AddItem(source, cfg.bagItem, cfg.bagCountPerBag)
        return false, 'inventory_full'
    end

    return true
end)
