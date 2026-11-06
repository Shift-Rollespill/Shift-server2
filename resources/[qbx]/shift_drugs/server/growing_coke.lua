-- Coca-busker. `plots[plotId]` = { depletedAt = unix-tid for sist den forsvant
-- (0 = aldri), picks = antall plukk siden sist den forsvant }. Stadiet
-- ('gone'/'young'/'mature') regnes ut fra forløpt tid - ingen tikkende løkke.
local plots = {}

local function getPlotConfig(plotId)
    for _, plot in ipairs(Config.Growing.plots) do
        if plot.id == plotId then return plot end
    end
    return nil
end

local function getState(plotId)
    return plots[plotId] or { depletedAt = 0, picks = 0 }
end

local function getStage(plotId)
    local elapsed = os.time() - getState(plotId).depletedAt
    if elapsed < Config.Growing.youngAfterSeconds then return 'gone' end
    if elapsed < Config.Growing.matureAfterSeconds then return 'young' end
    return 'mature'
end

local function persistState(plotId, state)
    plots[plotId] = state
    MySQL.insert.await([[
        INSERT INTO shift_drugs_coca_plots (plot_id, depleted_at, picks_since_respawn) VALUES (?, ?, ?)
        ON DUPLICATE KEY UPDATE depleted_at = ?, picks_since_respawn = ?
    ]], { plotId, state.depletedAt, state.picks, state.depletedAt, state.picks })
end

CreateThread(function()
    local rows = MySQL.query.await('SELECT plot_id, depleted_at, picks_since_respawn FROM shift_drugs_coca_plots', {})
    for _, row in ipairs(rows or {}) do
        plots[row.plot_id] = { depletedAt = row.depleted_at, picks = row.picks_since_respawn }
    end
end)

lib.callback.register('shift_drugs:server:getAllPlotStages', function(source)
    local stages = {}
    for _, plot in ipairs(Config.Growing.plots) do
        stages[plot.id] = getStage(plot.id)
    end
    return stages
end)

local lastHarvest = {} -- [src] = GetGameTimer() for siste plukk
AddEventHandler('playerDropped', function() lastHarvest[source] = nil end)

lib.callback.register('shift_drugs:server:harvestPlot', function(source, plotId)
    local plotCfg = getPlotConfig(plotId)
    if not plotCfg then return false, 'invalid_plot' end

    -- Serveren sjekker selv at spilleren står ved busken og at det har gått rimelig tid siden
    -- forrige plukk (klienten bruker 15-35 s på å plukke). Før kunne callbacken kalles fra hvor
    -- som helst og så raskt man ville.
    local ped = GetPlayerPed(source)
    if not ped or ped == 0 or #(GetEntityCoords(ped) - plotCfg.coords) > (Config.Growing.harvestRange or 6.0) then
        return false, 'too_far'
    end
    local now = GetGameTimer()
    if lastHarvest[source] and now - lastHarvest[source] < (Config.Growing.minHarvestGapSeconds or 8) * 1000 then
        return false, 'too_fast'
    end

    if (exports.ox_inventory:Search(source, 'count', Config.Growing.requiredTool) or 0) < 1 then
        return false, 'no_tool'
    end

    local stage = getStage(plotId)
    if stage == 'gone' then return false, 'not_ready' end

    lastHarvest[source] = now

    local yieldCount = stage == 'young' and Config.Growing.yieldPerHarvestYoung
        or math.random(Config.Growing.yieldPerHarvestMature.min, Config.Growing.yieldPerHarvestMature.max)

    if not exports.ox_inventory:AddItem(source, Config.Coke.leafItem, yieldCount) then
        return false, 'inventory_full'
    end

    local state = getState(plotId)
    state.picks = state.picks + 1

    -- Den lille busken er alltid tom etter én plukking. Den fullvokste busken
    -- har en økende sjanse (aldri garantert) jo flere ganger den er plukket
    -- siden den sist forsvant.
    local disappeared
    if stage == 'young' then
        disappeared = true
    else
        local depleteChance = math.min(Config.Growing.depleteChanceMax, state.picks * Config.Growing.depleteChancePerPick)
        disappeared = math.random() < depleteChance
    end

    if disappeared then
        state = { depletedAt = os.time(), picks = 0 }
        -- Kringkast med én gang så busken forsvinner helt for ALLE som ser på
        -- den akkurat nå, ikke bare den som plukket (andre klienter ellers
        -- ville ventet på neste 60-sekunders sync-runde).
        TriggerClientEvent('shift_drugs:client:plotStageChanged', -1, plotId, 'gone')
    end

    persistState(plotId, state)

    return true, yieldCount, disappeared and 'gone' or stage
end)
