--[[
    Vitner som ringer politiet.

    Mens du raner (fra du begynner å drille til pengene er ferdige å sprute)
    ser vi etter NPC-er rundt minibanken som faktisk kan SE deg. Hver ny
    NPC som får øye på deg får ÉN sjanse til å ringe (Config.dispatch.
    witnesses.callChance). De fleste gjør det, men ikke alle - og jo flere
    som ser på, jo større er sjansen for at minst én ringer.

    Den som ringer tar fram telefonen og prater en stund før varselet går.
    Rekker du å stoppe dem (de dør, eller kommer seg ut av syne/rekkevidde)
    før samtalen er ferdig, går ikke varselet. Bare én samtale per ran.
--]]

Witness = {}

local watching -- { key, coords, untilAt, seen = {}, callers = {}, called }

local function cfg() return Config.dispatch.witnesses end

--- Kan denne NPC-en være et vitne? Den må stå nær DEG og faktisk se deg:
--- fri sikt (ikke gjennom vegger) og ansiktet vendt mot deg. Står den helt
--- inntil (hearRadius), hører den drillen selv om den ser en annen vei.
local function canWitness(ped, me, myPos)
    local c = cfg()
    if ped == me or not DoesEntityExist(ped) then return false end
    if IsPedAPlayer(ped) or IsEntityDead(ped) or IsPedDeadOrDying(ped, true) then return false end
    if not IsPedHuman(ped) then return false end -- dyr
    if c.ignoreInVehicle and IsPedInAnyVehicle(ped, false) then return false end

    local pedPos = GetEntityCoords(ped)
    local dist = #(myPos - pedPos)
    if dist > c.radius then return false end

    -- Ytelse: synsfeltet sjekkes FØR siktlinja. HasEntityClearLosToEntity er
    -- en stråletest, og NPC-er som ser en annen vei sjekkes på nytt hvert
    -- 1,5 s. Samme svar som før, i en billigere rekkefølge.
    if dist > (c.hearRadius or 0.0) then
        -- Ser NPC-en mot deg? (innenfor synsfeltet hennes)
        local fwd = GetEntityForwardVector(ped)
        local to = myPos - pedPos
        local len = math.sqrt(to.x * to.x + to.y * to.y)
        if len >= 0.01 then
            local cosAngle = (fwd.x * to.x + fwd.y * to.y) / len
            if cosAngle < math.cos(math.rad((c.viewAngle or 140.0) / 2)) then return false end
        end
    end

    return HasEntityClearLosToEntity(ped, me, 17)
end

local function takeControl(ped)
    if NetworkGetEntityIsNetworked(ped) and not NetworkHasControlOfEntity(ped) then
        NetworkRequestControlOfEntity(ped)
        local t = GetGameTimer() + 500
        while not NetworkHasControlOfEntity(ped) and GetGameTimer() < t do Wait(0) end
    end
    return NetworkHasControlOfEntity(ped) or not NetworkGetEntityIsNetworked(ped)
end

--- Vitnet tar fram telefonen, ringer, og stikker etterpå.
local function startCall(w, ped)
    w.callers[ped] = true
    CreateThread(function()
        local c = cfg()
        local me = cache.ped
        local hasControl = takeControl(ped)
        if hasControl then
            SetBlockingOfNonTemporaryEvents(ped, true)
            ClearPedTasks(ped)
            TaskTurnPedToFaceEntity(ped, me, 800)
            Wait(800)
            TaskStartScenarioInPlace(ped, 'WORLD_HUMAN_STAND_MOBILE', 0, true)
        end

        local callMs = math.random(c.callTimeMin, c.callTimeMax)
        local endAt = GetGameTimer() + callMs
        local ok = true
        while GetGameTimer() < endAt do
            if w.called or w.cancelled then ok = false break end
            if not DoesEntityExist(ped) or IsEntityDead(ped) or IsPedDeadOrDying(ped, true) then ok = false break end
            -- Løper vitnet unna eller du går, får det likevel ringt ferdig.
            -- Bare døde vitner rekker ikke å ringe.
            Wait(250)
        end

        if ok and not w.called and not w.cancelled then
            w.called = true
            TriggerServerEvent('shift_minibankran:witnessCall', w.key)
        end

        if DoesEntityExist(ped) and not IsEntityDead(ped) and hasControl then
            ClearPedTasks(ped)
            SetBlockingOfNonTemporaryEvents(ped, false)
            if c.fleeAfterCall then TaskSmartFleePed(ped, me, 80.0, -1, false, false) end
        end
    end)
end

--- Starter vitne-sjekken for et ran. Kalles når serveren har godkjent starten.
--- @param key string
--- @param coords vector3 minibanken
function Witness.watch(key, coords)
    local c = cfg()
    if not Config.dispatch.enable or not c or not c.enabled then return end
    if watching and watching.key == key then
        watching.untilAt = GetGameTimer() + c.watchMs -- fortsetter samme ran
        return
    end

    local w = { key = key, coords = vec3(coords.x, coords.y, coords.z), untilAt = GetGameTimer() + c.watchMs,
        seen = {}, callers = {}, called = false }
    watching = w

    CreateThread(function()
        while watching == w and not w.called and GetGameTimer() < w.untilAt do
            local me = cache.ped
            local myPos = GetEntityCoords(me)
            -- Går raneren langt fra minibanken, er ranet over for vitnene.
            if #(myPos - w.coords) > 60.0 then break end

            local peds = GetGamePool('CPed')
            for i = 1, #peds do
                local ped = peds[i]
                if not w.seen[ped] and canWitness(ped, me, myPos) then
                    w.seen[ped] = true
                    if math.random() < c.callChance then
                        startCall(w, ped)
                    end
                end
            end

            Wait(c.checkMs)
        end
        if watching == w then watching = nil end
    end)
end

--- Stopper sjekken (f.eks. ved resource-stopp).
function Witness.stop()
    if watching then watching.cancelled = true end
    watching = nil
end

AddEventHandler('onResourceStop', function(resource)
    if resource == cache.resource then Witness.stop() end
end)
