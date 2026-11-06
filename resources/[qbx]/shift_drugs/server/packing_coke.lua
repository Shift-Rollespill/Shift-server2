-- Pakking av løs coke i en pose. Kan gjøres HVOR SOM HELST - ingen stasjon
-- kreves. Trigges av at spilleren bruker den tomme posen (`empty_bag`) i
-- inventaret sitt, se client/packing.lua sin `shift_drugs.packBag`-export.
-- kind = 'meth' pakker metamfetamin (Config.MethPacking), ellers coke.
lib.callback.register('shift_drugs:server:packBag', function(source, kind)
    local cfg = kind == 'meth' and Config.MethPacking or Config.Packing
    cfg = { bagItem = Config.Packing.bagItem, looseItem = cfg.looseItem, looseCountPerBag = cfg.looseCountPerBag, outputItem = cfg.outputItem, outputCount = cfg.outputCount }

    if (exports.ox_inventory:Search(source, 'count', cfg.looseItem) or 0) < cfg.looseCountPerBag then
        return 'no_loose'
    end

    if (exports.ox_inventory:Search(source, 'count', cfg.bagItem) or 0) < 1 then
        return 'no_bag'
    end

    if not exports.ox_inventory:RemoveItem(source, cfg.looseItem, cfg.looseCountPerBag) then
        return 'error'
    end

    if not exports.ox_inventory:RemoveItem(source, cfg.bagItem, 1) then
        exports.ox_inventory:AddItem(source, cfg.looseItem, cfg.looseCountPerBag)
        return 'no_bag'
    end

    if not exports.ox_inventory:AddItem(source, cfg.outputItem, cfg.outputCount) then
        exports.ox_inventory:AddItem(source, cfg.looseItem, cfg.looseCountPerBag)
        exports.ox_inventory:AddItem(source, cfg.bagItem, 1)
        return 'inventory_full'
    end

    return 'ok'
end)
