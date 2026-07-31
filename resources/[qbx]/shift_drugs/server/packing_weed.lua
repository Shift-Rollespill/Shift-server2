-- Pakking av tørket marihuana i salgsklare poser. Kan gjøres HVOR SOM HELST,
-- trigges direkte fra "weed"-itemet sin "Pakk"-knapp (se client/packing_weed.lua).
lib.callback.register('shift_drugs:server:packWeed', function(source)
    local cfg = Config.WeedPacking

    if (exports.ox_inventory:Search(source, 'count', cfg.looseItem) or 0) < cfg.looseCountPerBag then
        return 'no_loose'
    end

    if not exports.ox_inventory:RemoveItem(source, cfg.looseItem, cfg.looseCountPerBag) then
        return 'error'
    end

    if not exports.ox_inventory:AddItem(source, cfg.outputItem, cfg.outputCount) then
        exports.ox_inventory:AddItem(source, cfg.looseItem, cfg.looseCountPerBag)
        return 'inventory_full'
    end

    return 'ok'
end)
