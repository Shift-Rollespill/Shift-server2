-- Pakking av løs coke i en pose. Kan gjøres HVOR SOM HELST - ingen stasjon
-- kreves. Trigges av at spilleren bruker den tomme posen (`empty_bag`) i
-- inventaret sitt, se client/packing.lua sin `shift_drugs.packBag`-export.
lib.callback.register('shift_drugs:server:packBag', function(source)
    local cfg = Config.Packing

    if (exports.ox_inventory:Search(source, 'count', cfg.looseItem) or 0) < cfg.looseCountPerBag then
        return 'no_loose'
    end

    if (exports.ox_inventory:Search(source, 'count', cfg.bagItem) or 0) < 1 then
        return 'no_bag'
    end

    if not exports.ox_inventory:RemoveItem(source, cfg.looseItem, cfg.looseCountPerBag) then
        return 'error'
    end

    exports.ox_inventory:RemoveItem(source, cfg.bagItem, 1)

    if not exports.ox_inventory:AddItem(source, cfg.outputItem, cfg.outputCount) then
        exports.ox_inventory:AddItem(source, cfg.looseItem, cfg.looseCountPerBag)
        exports.ox_inventory:AddItem(source, cfg.bagItem, 1)
        return 'inventory_full'
    end

    return 'ok'
end)
