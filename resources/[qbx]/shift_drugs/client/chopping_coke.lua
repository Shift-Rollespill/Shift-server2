local function doMakeCoke()
    local cfg = Config.Coke

    if (exports.ox_inventory:Search('count', cfg.leafItem) or 0) < cfg.leafCount then
        lib.notify({ description = ('Du trenger %sx coca-blader.'):format(cfg.leafCount), type = 'error' })
        return
    end

    if (exports.ox_inventory:Search('count', cfg.bakingSodaItem) or 0) < cfg.bakingSodaCount then
        lib.notify({ description = ('Du trenger %sx bakepulver.'):format(cfg.bakingSodaCount), type = 'error' })
        return
    end

    if lib.progressBar({
        duration = cfg.durationMs,
        label = 'Lager kokain...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = {
            dict = 'mp_common',
            clip = 'givetake1_a',
        },
    }) then
        local ok, err = lib.callback.await('shift_drugs:server:makeCoke', false)

        if ok then
            lib.notify({ description = ('Laget %sx kokain av %sx coca-blader og %sx bakepulver.'):format(cfg.outputCount, cfg.leafCount, cfg.bakingSodaCount), type = 'success' })
        elseif err == 'missing_leaves' then
            lib.notify({ description = ('Du trenger %sx coca-blader.'):format(cfg.leafCount), type = 'error' })
        elseif err == 'missing_baking_soda' then
            lib.notify({ description = ('Du trenger %sx bakepulver.'):format(cfg.bakingSodaCount), type = 'error' })
        elseif err == 'inventory_full' then
            lib.notify({ description = 'Du har ikke plass til coken.', type = 'error' })
        elseif err == 'too_far' then
            lib.notify({ description = 'Du er ikke ved hakkestasjonen lenger.', type = 'error' })
        else
            lib.notify({ description = 'Klarte ikke å lage kokain.', type = 'error' })
        end
    end
end

CreateThread(function()
    for i, coords in ipairs(Config.Coke.stations) do
        exports.ox_target:addBoxZone({
            coords = coords,
            size = vec3(1.0, 1.0, 2.0),
            rotation = 0.0,
            debug = Config.Debug,
            options = {
                {
                    name = 'shift_drugs_makecoke_' .. i,
                    label = 'Lag kokain',
                    icon = 'fa-solid fa-mortar-pestle',
                    onSelect = doMakeCoke,
                },
            },
        })
    end
end)
