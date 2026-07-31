local function doDry()
    local cfg = Config.WeedDrying

    if lib.progressBar({
        duration = cfg.durationMs,
        label = 'Tørker marihuana...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = { dict = 'mp_common', clip = 'givetake1_a' },
    }) then
        local ok, err = lib.callback.await('shift_drugs:server:dryWeed', false)

        if ok then
            lib.notify({ description = ('Tørket %sx grener til %sx marihuana.'):format(cfg.inputCount, cfg.outputCount), type = 'success' })
        elseif err == 'missing_items' then
            lib.notify({ description = ('Du trenger %sx grener.'):format(cfg.inputCount), type = 'error' })
        elseif err == 'inventory_full' then
            lib.notify({ description = 'Du har ikke plass.', type = 'error' })
        elseif err == 'too_far' then
            lib.notify({ description = 'Du er ikke ved tørkestasjonen lenger.', type = 'error' })
        else
            lib.notify({ description = 'Klarte ikke å tørke.', type = 'error' })
        end
    end
end

CreateThread(function()
    for i, coords in ipairs(Config.WeedDrying.stations) do
        exports.ox_target:addBoxZone({
            coords = coords,
            size = vec3(1.0, 1.0, 2.0),
            rotation = 0.0,
            debug = Config.Debug,
            options = {
                {
                    name = 'shift_drugs_dryweed_' .. i,
                    label = 'Tørk marihuana',
                    icon = 'fa-solid fa-fan',
                    onSelect = doDry,
                },
            },
        })
    end
end)
