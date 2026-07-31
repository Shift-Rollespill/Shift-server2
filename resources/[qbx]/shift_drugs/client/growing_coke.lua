-- Hver klient spawner sin egen lokale kopi av busk-propen (samme mønster som
-- andre shift_*-ressurser bruker for statiske interaksjonspunkter). Modellen
-- (eller ingen prop i det hele tatt) avhenger av stadiet serveren regner ut,
-- så vi synker mot serveren jevnlig og rett etter hver plukking.
local plotEntities = {} -- [plotId] = entity handle, eller nil hvis ingen prop akkurat nå
local plotStage = {}    -- [plotId] = sist kjente stadie, for å unngå unødvendig respawn
local syncPlotProp       -- forward-deklarert, se definisjon lenger ned

local function modelForStage(stage)
    if stage == 'young' then return Config.Growing.youngPropModel end
    if stage == 'mature' then return Config.Growing.maturePropModel end
    return nil -- 'gone'
end

local function startPickAnim()
    TaskStartScenarioInPlace(cache.ped, Config.Growing.pickAnimScenario, 0, true)
end

local function stopPickAnim()
    ClearPedTasks(cache.ped)
end

local function pickBush(plot, stage)
    if (exports.ox_inventory:Search('count', Config.Growing.requiredTool) or 0) < 1 then
        lib.notify({ description = 'Du trenger en saks for å plukke blader.', type = 'error' })
        return
    end

    local duration = stage == 'young' and Config.Growing.pickDurationYoungMs or Config.Growing.pickDurationMatureMs

    -- Scenariet spilles i ett fra nå og til vi eksplisitt stopper det lenger
    -- ned, slik at det ikke stopper/glitcher når en evt. skill-sjekk vises.
    startPickAnim()

    if not lib.progressBar({
        duration = duration,
        label = 'Plukker coca-blader...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
    }) then
        stopPickAnim()
        return
    end

    if Config.Growing.skillCheckChance > 0 and math.random() <= Config.Growing.skillCheckChance then
        local sc = Config.Growing.skillCheck
        local passed = exports['tgg-minigames']:SkillBar({
            segmentSpeed = sc.segmentSpeed,
            targetZoneSize = sc.targetZoneSize,
            hitsRequired = sc.hitsRequired,
            minimalMode = sc.minimalMode,
        })

        if not passed then
            stopPickAnim()
            lib.notify({ description = 'Du klarte ikke å plukke forsiktig nok.', type = 'error' })
            return
        end
    end

    stopPickAnim()

    local ok, result, newStage = lib.callback.await('shift_drugs:server:harvestPlot', false, plot.id)

    if ok then
        lib.notify({ description = ('Du plukket %s coca-blader.'):format(result), type = 'success' })
        syncPlotProp(plot, newStage)
    elseif result == 'no_tool' then
        lib.notify({ description = 'Du trenger en saks for å plukke blader.', type = 'error' })
    elseif result == 'inventory_full' then
        lib.notify({ description = 'Du har ikke plass til bladene.', type = 'error' })
    elseif result == 'not_ready' then
        lib.notify({ description = 'Busken må vokse litt til.', type = 'inform' })
    else
        lib.notify({ description = 'Klarte ikke å plukke.', type = 'error' })
    end
end

syncPlotProp = function(plot, stage)
    if plotStage[plot.id] == stage then return end
    plotStage[plot.id] = stage

    local existing = plotEntities[plot.id]
    if existing then
        exports.ox_target:removeLocalEntity(existing, 'shift_drugs_pick_' .. plot.id)
        if DoesEntityExist(existing) then DeleteEntity(existing) end
        plotEntities[plot.id] = nil
    end

    local model = modelForStage(stage)
    if not model then return end -- 'gone' - ingen prop å vise

    lib.requestModel(model)
    -- Bruker Z-koordinaten fra config direkte i stedet for
    -- PlaceObjectOnGroundProperly - den native funker bare pålitelig når
    -- kollisjonen på stedet allerede er lastet inn for klienten som kjører
    -- den, noe den ikke er for spillere som er langt unna. Det var derfor
    -- buskene "fløy" for andre spillere.
    local obj = CreateObject(model, plot.coords.x, plot.coords.y, plot.coords.z, false, false, false)
    FreezeEntityPosition(obj, true)
    SetEntityAsMissionEntity(obj, true, true)
    SetModelAsNoLongerNeeded(model)

    exports.ox_target:addLocalEntity(obj, {
        {
            name = 'shift_drugs_pick_' .. plot.id,
            label = 'Plukk',
            icon = 'fa-solid fa-hand',
            distance = 2.0,
            onSelect = function() pickBush(plot, stage) end,
        },
    })

    plotEntities[plot.id] = obj
end

CreateThread(function()
    while true do
        local stages = lib.callback.await('shift_drugs:server:getAllPlotStages', false)
        for _, plot in ipairs(Config.Growing.plots) do
            if stages[plot.id] then
                syncPlotProp(plot, stages[plot.id])
            end
        end
        Wait(60000)
    end
end)

-- Sendt av serveren med én gang en busk forsvinner helt, slik at det ikke tar
-- opptil 60 sekunder for andre spillere å se at den er borte.
RegisterNetEvent('shift_drugs:client:plotStageChanged', function(plotId, stage)
    for _, plot in ipairs(Config.Growing.plots) do
        if plot.id == plotId then
            syncPlotProp(plot, stage)
            return
        end
    end
end)
