-- Trigget av den egendefinerte "Pakk"-knappen på item `empty_bag` i ox_inventory
-- sin data/items.lua (item.buttons), ikke den vanlige Bruk-knappen. Fungerer
-- HVOR SOM HELST. Sjekker løs coke med én gang - ox_inventory støtter ikke å
-- skjule selve knappen dynamisk basert på innhold i inventaret, så i stedet
-- svarer vi umiddelbart med "ingenting å pakke" hvis det ikke er nok.
-- Hva du kan pakke: coke og metamfetamin. Har du begge, velger du.
local KINDS = {
    { kind = 'coke', cfg = function() return Config.Packing end, label = 'Coke', progress = 'Pakker coke i pose...', done = 'Du pakket coken i en pose.' },
    { kind = 'meth', cfg = function() return Config.MethPacking end, label = 'Metamfetamin', progress = 'Pakker metamfetamin i pose...', done = 'Du pakket metamfetaminen i en pose.' },
}

local function packable()
    local out = {}
    for _, k in ipairs(KINDS) do
        local cfg = k.cfg()
        if cfg and (exports.ox_inventory:Search('count', cfg.looseItem) or 0) >= cfg.looseCountPerBag then out[#out + 1] = k end
    end
    return out
end

local function packBag(slot)
    local options = packable()
    if #options == 0 then
        lib.alertDialog({
            header = 'Pakk',
            content = 'Du har ingenting å pakke',
            centered = true,
            cancel = false,
        })
        return
    end

    local chosen = options[1]
    if #options > 1 then
        local list = {}
        for i, k in ipairs(options) do list[i] = { value = tostring(i), label = k.label } end
        local input = lib.inputDialog('Pakk', { { type = 'select', label = 'Hva vil du pakke?', options = list, default = '1', required = true } })
        if not input then return end
        chosen = options[tonumber(input[1]) or 1]
    end

    if lib.progressBar({
        duration = Config.Packing.durationMs,
        label = chosen.progress,
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = {
            dict = 'mp_common',
            clip = 'givetake1_a',
        },
    }) then
        local result = lib.callback.await('shift_drugs:server:packBag', false, chosen.kind)

        if result == 'ok' then
            lib.notify({ description = chosen.done, type = 'success' })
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
