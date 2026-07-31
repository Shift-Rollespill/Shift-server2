-- Registrert som en egendefinert "Pakk"-knapp på item `weed` i ox_inventory
-- sin data/items.lua (item.buttons). Fungerer HVOR SOM HELST. Sjekker
-- mengde med én gang, samme mønster som coke sin pakking.
local function packWeed(slot)
    if (exports.ox_inventory:Search('count', Config.WeedPacking.looseItem) or 0) < Config.WeedPacking.looseCountPerBag then
        lib.alertDialog({
            header = 'Pakk',
            content = 'Du har ingenting å pakke',
            centered = true,
            cancel = false,
        })
        return
    end

    if lib.progressBar({
        duration = Config.WeedPacking.durationMs,
        label = 'Pakker marihuana i pose...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = { dict = 'mp_common', clip = 'givetake1_a' },
    }) then
        local result = lib.callback.await('shift_drugs:server:packWeed', false)

        if result == 'ok' then
            lib.notify({ description = 'Du pakket marihuanaen i en pose.', type = 'success' })
        elseif result == 'no_loose' then
            lib.alertDialog({
                header = 'Pakk',
                content = 'Du har ingenting å pakke',
                centered = true,
                cancel = false,
            })
        elseif result == 'inventory_full' then
            lib.notify({ description = 'Du har ikke plass til posen.', type = 'error' })
        else
            lib.notify({ description = 'Klarte ikke å pakke.', type = 'error' })
        end
    end
end

exports('packWeed', packWeed)
