-- shift_fyll: promille og fyll-effekt fra drunk-statebagen.
-- ox_inventory-alkohol (status = { drunk = ... }) og qbx_consumables legger til
-- i LocalPlayer.state.drunk (0-100). Ett øl/shot = 12, glass = 7, flaske = 45.
-- Økningen sendes til shift_evidence som promille, og nivået gir gange,
-- kamerarist, skjermfilter og til slutt snubling. Nivået synker over tid.

local BAC_PER_UNIT = 1.25      -- 12 drunk (ett øl) = 15 BAC = 0.015 i shift_evidence
local DECAY_INTERVAL = 30000   -- ms mellom hver nedtrapping
local DECAY_AMOUNT = 1         -- ett øl går ut på ca. 6 min (BAC synker 15 på 7,5 min)
local HEAVY_AT = 50            -- over dette meldes 'heavyalcohol' til shift_evidence

local levels = {
    { min = 60, walk = 'move_m@drunk@verydrunk', shake = 1.6, filter = 0.6, stumble = true },
    { min = 30, walk = 'move_m@drunk@moderatedrunk', shake = 0.9, filter = 0.3 },
    { min = 10, walk = 'move_m@drunk@slightlydrunk', shake = 0.4 },
}

local lastValue = LocalPlayer.state.drunk or 0
local activeLevel
local running = false

local function getLevel(value)
    for i = 1, #levels do
        if value >= levels[i].min then return levels[i] end
    end
end

local function restoreWalk(ped)
    local walk = LocalPlayer.state.walkstyle -- satt av scully_emotemenu

    if walk then
        lib.requestAnimSet(walk, 1000)
        SetPedMovementClipset(ped, walk, 0.5)
        RemoveAnimSet(walk)
    else
        ResetPedMovementClipset(ped, 0.5)
    end
end

local function applyLevel(level)
    local ped = cache.ped

    if not level then
        if activeLevel then
            restoreWalk(ped)
            StopGameplayCamShaking(true)
            ClearExtraTimecycleModifier()
            SetPedIsDrunk(ped, false)
        end
        activeLevel = nil
        return
    end

    lib.requestAnimSet(level.walk, 1000)
    SetPedMovementClipset(ped, level.walk, 0.5)
    RemoveAnimSet(level.walk)
    SetPedIsDrunk(ped, level.min >= 30)

    if not IsGameplayCamShaking() then
        ShakeGameplayCam('DRUNK_SHAKE', level.shake)
    elseif level ~= activeLevel then
        SetGameplayCamShakeAmplitude(level.shake)
    end

    if level ~= activeLevel then
        if level.filter then
            SetExtraTimecycleModifier('Drunk')
            SetExtraTimecycleModifierStrength(level.filter)
        else
            ClearExtraTimecycleModifier()
        end
    end

    activeLevel = level
end

local function tryStumble()
    local ped = cache.ped

    if LocalPlayer.state.isDead or LocalPlayer.state.isCuffed then return end
    if cache.vehicle or IsPedRagdoll(ped) or IsPedSwimming(ped) or IsPedDeadOrDying(ped, true) then return end
    if GetEntitySpeed(ped) < 1.5 or math.random(100) > 2 then return end

    SetPedToRagdoll(ped, 1500, 2000, 3, false, false, false)
end

local function startEffects()
    if running then return end
    running = true

    CreateThread(function()
        Wait(0) -- statebagen er ikke oppdatert ennå når endringshandleren kjører
        local nextDecay = GetGameTimer() + DECAY_INTERVAL
        local nextRefresh = 0

        while (LocalPlayer.state.drunk or 0) > 0 do
            local value = LocalPlayer.state.drunk
            local level = getLevel(value)
            local now = GetGameTimer()

            -- andre script (emotes, klær, setebelte) kan nullstille gangen, så den settes på nytt
            if level ~= activeLevel or now >= nextRefresh then
                applyLevel(level)
                nextRefresh = now + 5000
            end

            if level and level.stumble then tryStumble() end

            if now >= nextDecay then
                nextDecay = now + DECAY_INTERVAL
                LocalPlayer.state:set('drunk', math.max(value - DECAY_AMOUNT, 0), true)
            end

            Wait(1000)
        end

        applyLevel(nil)
        running = false
    end)
end

AddStateBagChangeHandler('drunk', ('player:%s'):format(cache.serverId), function(_, _, value)
    value = value or 0
    local added = value - lastValue
    lastValue = value

    if added > 0 then
        local status = value >= HEAVY_AT and 'heavyalcohol' or 'alcohol'
        TriggerEvent('evidence:client:SetStatus', status, 200, math.floor(added * BAC_PER_UNIT + 0.5))
    end

    if value > 0 then startEffects() end
end)

if lastValue > 0 then startEffects() end

AddEventHandler('onResourceStop', function(resource)
    if resource ~= cache.resource then return end
    applyLevel(nil)
end)
