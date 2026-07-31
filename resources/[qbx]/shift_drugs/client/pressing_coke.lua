local function doPress(recipeCfg, callbackName, successLabel)
    if (exports.ox_inventory:Search('count', recipeCfg.inputItem) or 0) < recipeCfg.inputCount then
        lib.notify({ description = ('Du trenger %sx %s.'):format(recipeCfg.inputCount, recipeCfg.inputItem), type = 'error' })
        return
    end

    if lib.progressBar({
        duration = recipeCfg.durationMs,
        label = 'Presser...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = {
            dict = 'mp_common',
            clip = 'givetake1_a',
        },
    }) then
        local ok, err = lib.callback.await(callbackName, false)

        if ok then
            lib.notify({ description = successLabel, type = 'success' })
        elseif err == 'missing_items' then
            lib.notify({ description = ('Du trenger %sx %s.'):format(recipeCfg.inputCount, recipeCfg.inputItem), type = 'error' })
        elseif err == 'inventory_full' then
            lib.notify({ description = 'Du har ikke plass til brikken.', type = 'error' })
        elseif err == 'too_far' then
            lib.notify({ description = 'Du er ikke ved brikk-pressen lenger.', type = 'error' })
        else
            lib.notify({ description = 'Klarte ikke å presse.', type = 'error' })
        end
    end
end

CreateThread(function()
    local model = Config.Press.propModel
    lib.requestModel(model)

    for i, station in ipairs(Config.Press.stations) do
        local obj = CreateObject(model, station.x, station.y, station.z, false, false, false)
        SetEntityHeading(obj, station.w or 0.0)
        FreezeEntityPosition(obj, true)
        SetEntityAsMissionEntity(obj, true, true)

        exports.ox_target:addLocalEntity(obj, {
            {
                name = 'shift_drugs_press_small_' .. i,
                label = 'Press liten brikk',
                icon = 'fa-solid fa-compress',
                distance = 2.0,
                onSelect = function()
                    doPress(Config.Press.smallBrick, 'shift_drugs:server:pressSmallBrick', 'Du presset en liten coke-brikk.')
                end,
            },
            {
                name = 'shift_drugs_press_large_' .. i,
                label = 'Press stor brikk',
                icon = 'fa-solid fa-layer-group',
                distance = 2.0,
                onSelect = function()
                    doPress(Config.Press.largeBrick, 'shift_drugs:server:pressLargeBrick', 'Du presset en stor coke-brikk.')
                end,
            },
        })
    end

    SetModelAsNoLongerNeeded(model)
end)
