-- Trigget av den egendefinerte "Pakk"-knappen på item `empty_bag` i ox_inventory
-- sin data/items.lua (item.buttons), ikke den vanlige Bruk-knappen. Fungerer
-- HVOR SOM HELST. Sjekker løs coke med én gang - ox_inventory støtter ikke å
-- skjule selve knappen dynamisk basert på innhold i inventaret, så i stedet
-- svarer vi umiddelbart med "ingenting å pakke" hvis det ikke er nok.
local function packBag(slot)
    if (exports.ox_inventory:Search('count', Config.Packing.looseItem) or 0) < Config.Packing.looseCountPerBag then
        lib.alertDialog({
            header = 'Pakk',
            content = 'Du har ingenting å pakke',
            centered = true,
            cancel = false,
        })
        return
    end

    if lib.progressBar({
        duration = Config.Packing.durationMs,
        label = 'Pakker coke i pose...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = {
            dict = 'mp_common',
            clip = 'givetake1_a',
        },
    }) then
        local result = lib.callback.await('shift_drugs:server:packBag', false)

        if result == 'ok' then
            lib.notify({ description = 'Du pakket coken i en pose.', type = 'success' })
        elseif result == 'no_loose' then
            lib.alertDialog({
                header = 'Pakk',
                content = 'Du har ingenting å pakke',
                centered = true,
                cancel = false,
            })
        elseif result == 'no_bag' then
            lib.notify({ description = 'Du har ikke en tom pose lenger.', type = 'error' })
        elseif result == 'inventory_full' then
            lib.notify({ description = 'Du har ikke plass til posen.', type = 'error' })
        else
            lib.notify({ description = 'Klarte ikke å pakke.', type = 'error' })
        end
    end
end

exports('packBag', packBag)
