--[[
    Hovedflyten: "PRY OPEN" på minibanken, ring-minigamet, og "PICKUP" på
    sedlene etterpå.

    Serveren eier all progresjon. Klienten rapporterer hvert fullførte trinn
    og får beskjed om minibanken faktisk åpnet seg - den bestemmer det aldri
    selv.
--]]

local CONTROL_E = 38    -- INPUT_CONTEXT
local CONTROL_ESC = 200 -- INPUT_FRONTEND_PAUSE_ALTERNATE

local collecting = false
local toolProp

--- @param msg string
--- @param kind? string
local function notify(msg, kind)
    lib.notify({ description = msg, type = kind or 'inform' })
end

--- lib.requestAnimDict KASTER en feil på en dict som ikke finnes, så den
--- pakkes inn - ellers stoppet hele pryingen uten noen melding.
--- @param dict string
--- @return boolean
local function loadDict(dict)
    if not dict or not DoesAnimDictExist(dict) then return false end
    local ok, res = pcall(lib.requestAnimDict, dict, 5000)
    return ok and res ~= nil
end

--- @param a { dict: string, clip: string, flag?: number }
--- @param duration? number ms, -1 = til den stoppes
--- @return boolean
local function play(a, duration)
    if not a or not loadDict(a.dict) then return false end
    TaskPlayAnim(cache.ped, a.dict, a.clip, 4.0, -4.0, duration or -1, a.flag or 0, 0.0, false, false, false)
    return true
end

local function attachCrowbar()
    if toolProp and DoesEntityExist(toolProp) then return end
    local tool = Config.anim.prop
    if not tool or not IsModelInCdimage(tool.model) then return end
    if not pcall(lib.requestModel, tool.model, 5000) then return end

    local pos = GetEntityCoords(cache.ped)
    toolProp = CreateObject(tool.model, pos.x, pos.y, pos.z, false, false, false)
    AttachEntityToEntity(toolProp, cache.ped, GetPedBoneIndex(cache.ped, tool.bone),
        tool.pos.x, tool.pos.y, tool.pos.z, tool.rot.x, tool.rot.y, tool.rot.z,
        true, true, false, true, 1, true)
    SetModelAsNoLongerNeeded(tool.model)
end

local function detachCrowbar()
    if toolProp and DoesEntityExist(toolProp) then DeleteEntity(toolProp) end
    toolProp = nil
end

--- Tar fram brekkjernet. Blokkerer til det er i hånda.
local function takeOutCrowbar()
    local a = Config.anim.takeOut
    if play(a, a and a.durationMs) then
        Wait(a.attachAtMs or 0)
        attachCrowbar()
        Wait(math.max((a.durationMs or 0) - (a.attachAtMs or 0), 0))
    else
        attachCrowbar()
    end
end

--- Legger brekkjernet bort igjen.
local function putAwayCrowbar()
    if not (toolProp and DoesEntityExist(toolProp)) then
        ClearPedTasks(cache.ped)
        return
    end
    local a = Config.anim.putAway
    if play(a, a and a.durationMs) then
        Wait(a.detachAtMs or 0)
        detachCrowbar()
        Wait(math.max((a.durationMs or 0) - (a.detachAtMs or 0), 0))
    end
    detachCrowbar()
    ClearPedTasks(cache.ped)
end

local pryAnim
local jerkUntil = 0

--- Brekke-løkka (stående, brekkjernet i kanten).
--- @return boolean
local function startAnim()
    if not pryAnim then
        if loadDict(Config.anim.pry.dict) then
            pryAnim = Config.anim.pry
        elseif loadDict(Config.anim.fallback.dict) then
            pryAnim = Config.anim.fallback
        else
            return false
        end
    end
    play(pryAnim, -1)
    attachCrowbar()
    return true
end

--- Et kraftig rykk i brekkjernet - som om han prøver å knekke den opp.
local function jerk()
    local a = Config.anim.jerk
    if a and play(a, a.durationMs) then
        jerkUntil = GetGameTimer() + (a.durationMs or 1000)
    end
end

--- Er pry-animasjonen (eller et rykk) i gang?
local function animRunning()
    if GetGameTimer() < jerkUntil then return true end
    return pryAnim and IsEntityPlayingAnim(cache.ped, pryAnim.dict, pryAnim.clip, 3)
end

local function stopAnim()
    ClearPedTasks(cache.ped)
    detachCrowbar()
end

--- Avbryter alt og rydder UI/animasjon.
local function teardown()
    Shared.prying = nil
    Minigame.hide()
    HideKeyHint()
    Smash.stop()
    if Drill.active() then
        Drill.stop(true)
        return
    end
    if Pry.active() then
        Pry.stop()
        attachCrowbar()
    end
    putAwayCrowbar()
end

--- Grunner til at prying må stoppe midt i.
--- @param atm number
--- @param coords vector3
--- @return boolean
local function interrupted(atm, coords)
    if not DoesEntityExist(atm) then return true end
    if IsEntityDead(cache.ped) then return true end
    if IsPedRagdoll(cache.ped) then return true end
    if IsPedBeingStunned(cache.ped, 0) then return true end
    if IsPedCuffed(cache.ped) then return true end
    if cache.vehicle then return true end
    if #(GetEntityCoords(cache.ped) - coords) > 2.2 then return true end

    return false
end

--- @param atm number
local function startPry(atm)
    if Shared.prying then return end

    local coords = GetEntityCoords(atm)
    local key = AtmKey(coords)

    -- Hvilken side av propen spilleren står på = minibankens front.
    -- Sendes til serveren så alle klienter skyter sedlene ut samme vei.
    local side = AtmSide(atm)

    local res = lib.callback.await('shift_minibankran:begin', false, key, coords, side)
    if not res or not res.ok then
        notify(locale(res and res.reason or 'error.generic'), 'error')
        return
    end

    Shared.prying = key

    -- NPC-er rundt minibanken kan se deg og ringe politiet.
    if res.witness then Witness.watch(key, coords) end

    local cfg = Config.minigame
    local stages = res.stages or cfg.stages
    local done = res.done or 0

    -- Gå helt inntil fronten og snu deg mot den, som i klippet.
    local drill = Config.drill and Config.drill.enabled
    local smash = not drill and Config.smash and Config.smash.enabled
    local layout = not drill and not smash and Config.pry.enabled and Pry.layout(atm, side)
    local stand, standHeading
    if drill then
        stand, standHeading = Drill.stand(atm, side)
    elseif smash then
        stand, standHeading = Smash.stand(atm, side)
    elseif layout then
        stand, standHeading = layout.stand, layout.heading
    else
        stand, standHeading = PryStand(atm)
    end
    if not drill then
        TaskGoStraightToCoord(cache.ped, stand.x, stand.y, stand.z, 1.0, 3000, standHeading, 0.05)
        local walkUntil = GetGameTimer() + 3000
        while GetGameTimer() < walkUntil and #(GetEntityCoords(cache.ped).xy - stand.xy) > 0.15 do
            Wait(50)
        end
    end
    ClearPedTasks(cache.ped)
    -- Kom vi ikke helt fram (noen i veien, rar vinkel), sett spilleren
    -- på plass - ellers står han skjevt foran minibanken.
    if #(GetEntityCoords(cache.ped).xy - stand.xy) > 0.15 then
        local z = GetEntityCoords(cache.ped).z
        SetEntityCoordsNoOffset(cache.ped, stand.x, stand.y, z, false, false, false)
    end
    SetEntityHeading(cache.ped, standHeading)
    if not drill then Wait(50) end

    if Shared.prying ~= key then
        -- Noe rev oss ut av det mens vi snudde. Slipp minibanken på serveren,
        -- ellers står den låst for andre til vi går unna.
        TriggerServerEvent('shift_minibankran:abort', key)
        return
    end

    if not drill then takeOutCrowbar() end

    local animOk
    if drill then
        animOk = Drill.start(atm, side)
    elseif smash then
        -- Brekkjernet blir i hånda; han slår på panelet.
        animOk = Smash.start(atm, side)
    elseif layout then
        -- Brekkjernet går fra hånda og inn i kanten av minibanken.
        detachCrowbar()
        animOk = Pry.start(layout)
    else
        animOk = startAnim()
    end

    if not animOk then
        teardown()
        notify(locale('error.generic'), 'error')
        TriggerServerEvent('shift_minibankran:abort', key)
        return
    end

    Minigame.show(WidgetCoords(atm), stages)
    ShowKeyHint({
        { key = 'E', label = locale('hint.tap') },
        { key = 'ESC', label = locale('hint.close') },
    })

    local sweep = 0.0
    local lastTap = 0
    local lastFrame = GetGameTimer()
    local started = false
    local cancelled = false
    local lastJerk = GetGameTimer()
    local nextCheck = 0

    --- Tastehintet står alltid som "[E] TAP / [ESC] CLOSE".
    local function markStarted()
        started = true
    end

    while Shared.prying == key do
        Wait(0)

        local now = GetGameTimer()
        local dt = (now - lastFrame) / 1000
        lastFrame = now

        -- ESC ville ellers åpnet pausemenyen.
        DisableControlAction(0, CONTROL_ESC, true)
        DisableControlAction(0, 199, true)

        if IsControlJustPressed(0, CONTROL_ESC) or IsDisabledControlJustPressed(0, CONTROL_ESC) then
            cancelled = true
            break
        end

        -- Ytelse: 7 natives; 10 ganger i sekundet er nok til å merke et avbrudd.
        if now >= nextCheck then
            nextCheck = now + 100
            if interrupted(atm, coords) then
                cancelled = true
                break
            end
        end

        if not layout and not smash and not drill then
            if not animRunning() then
                startAnim()
            end

            -- Rykk i brekkjernet med jevne mellomrom mens man jobber.
            if started and Config.anim.jerk and now - lastJerk >= (Config.anim.jerk.everyMs or 3500) then
                lastJerk = now
                jerk()
            end
        end

        if cfg.mode == 'tap' then
            -- Henfallet trekkes FØR trykket. Motsatt rekkefølge ville spist opp
            -- trykket som nettopp fylte ringen, i samme frame.
            sweep = sweep - cfg.decayPerSecond * dt
            if sweep < 0.0 then sweep = 0.0 end

            -- Hvert trykk fyller ringen MED EN GANG (ingen buffer/brems), og
            -- sendes rett til DUI-en i Minigame.set nederst i løkka.
            if (IsControlJustPressed(0, CONTROL_E) or IsDisabledControlJustPressed(0, CONTROL_E))
                and now - lastTap >= cfg.tapCooldownMs then
                lastTap = now
                sweep = sweep + cfg.tapGain
                markStarted()
                Pry.kick(0.35)
                Smash.tap()
                Drill.tap()
            end
        else
            sweep = sweep + dt / cfg.stageSeconds
            markStarted()
        end

        if sweep >= 1.0 then
            sweep = 0.0
            done = done + 1

            -- Ryddig avslutning FØR minibanken åpnes: vis siste trinn, fjern
            -- UI, trekk drillen ut, legg den bort, ta et skritt tilbake og
            -- snu deg mot minibanken. Først da sier vi fra til serveren, så
            -- pengene spruter ut mens han står og ser på.
            if done >= stages and drill and Drill.active() then
                Minigame.set(0.0, done)
                Wait(350)
                Minigame.hide()
                HideKeyHint()
                Drill.stop(true)

                local back = GetEntityCoords(cache.ped) + (GetEntityForwardVector(cache.ped) * -(Config.drill.stepBack or 1.0))
                local face = GetEntityCoords(atm)
                local headingTo = GetHeadingFromVector_2d(face.x - back.x, face.y - back.y)
                TaskGoStraightToCoord(cache.ped, back.x, back.y, back.z, 1.0, 1500, headingTo, 0.05)
                local untilT = GetGameTimer() + 1500
                while GetGameTimer() < untilT and #(GetEntityCoords(cache.ped).xy - back.xy) > 0.15 do Wait(50) end
                TaskTurnPedToFaceCoord(cache.ped, face.x, face.y, face.z, 600)
                Wait(400)
            end

            local ok = lib.callback.await('shift_minibankran:stage', false, key, done)
            if not ok then
                cancelled = true
                break
            end

            Minigame.set(0.0, done)
            if drill then Drill.big() elseif smash then Smash.big() elseif layout then Pry.kick(1.0) else jerk() end
            lastJerk = now

            if done >= stages then
                -- Serveren åpner minibanken og kringkaster den. Vi venter bare
                -- på at UI-en skal få vist det siste trinnet.
                Wait(260)
                break
            end
        end

        Minigame.set(sweep, done)
    end

    teardown()

    if cancelled then
        TriggerServerEvent('shift_minibankran:abort', key)
        notify(locale('notify.cancelled'), 'error')
    end
end

RegisterNetEvent('shift_minibankran:client:collect', function(key, index)
    if collecting then return end

    local entry = Shared.open[key]
    local pile = entry and entry.piles[index]
    if not pile or pile.taken then return end

    collecting = true

    if lib.requestAnimDict(Config.pickupAnim.dict, 5000) then
        TaskPlayAnim(cache.ped, Config.pickupAnim.dict, Config.pickupAnim.clip,
            8.0, -8.0, Config.pickupAnim.durationMs, Config.pickupAnim.flag, 0.0, false, false, false)
        Wait(Config.pickupAnim.durationMs)
    end

    local res = lib.callback.await('shift_minibankran:collect', false, key, index)

    ClearPedTasks(cache.ped)
    collecting = false

    if not res or not res.ok then
        notify(locale(res and res.reason or 'error.generic'), 'error')
    end
end)

RegisterNetEvent('shift_minibankran:client:opened', function(key, coords, data)
    Props.open(key, vec3(coords.x, coords.y, coords.z), data)
end)

RegisterNetEvent('shift_minibankran:client:collected', function(key, index)
    Props.collected(key, index)
end)

RegisterNetEvent('shift_minibankran:client:reset', function(key)
    Props.close(key)
end)

--- Full tilstand ved innlogging / ressursstart, slik at folk som kommer til
--- etterpå ser de samme åpne minibankene og sedelhaugene.
RegisterNetEvent('shift_minibankran:client:sync', function(all)
    for key, entry in pairs(all) do
        Props.open(key, vec3(entry.coords.x, entry.coords.y, entry.coords.z), entry.data, true)
    end
end)

--[[
    Eget målpunkt for "DRILL OPP", ved SIDEN av minibanken.

    shift_banking sin "Åpne minibank" henger på selve minibank-modellen. Lå
    vår også på modellen, havnet begge i samme ox_target-punkt (og vår ble
    G). Nå får hver minibank i nærheten en egen liten sone til høyre for
    fronten (sett fra spilleren), med egen ring og egen E. Sonene lages når
    du nærmer deg og fjernes når du går.
--]]
local zones = {} -- [key] = zoneId

-- Ytelse: canInteract kjøres av ox_target hvert 150. ms for hver minibank
-- innen 5 m, og hver GlobalState-lesing pakker ut hele tabellen. Hold en
-- kopi som oppdateres når serveren endrer den.
local lockedAtms = GlobalState.shiftMinibankLocked or {}
AddStateBagChangeHandler('shiftMinibankLocked', 'global', function(_, _, value)
    lockedAtms = value or {}
end)

local function pryOption(key)
    return {
        name = 'shift_minibankran:pry',
        icon = 'fa-solid fa-screwdriver-wrench',
        label = locale('pry'),
        distance = Config.targetDistance + 0.4,
        canInteract = function(_, _, coords)
            if Shared.prying then return false end
            -- Nærmere skjermen enn drillepunktet: da er det "Åpne minibank" sin.
            local z = zones[key]
            if coords and z and z.drillPt and #(coords - z.drillPt) > #(coords - z.centrePt) then return false end
            if collecting then return false end
            if cache.vehicle then return false end
            if Shared.open[key] then return false end
            if lockedAtms[key] then return false end
            return true
        end,
        onSelect = function()
            CreateThread(function()
                local entry = zones[key]
                local atm = entry and FindAtm(key, entry.coords)
                if atm then startPry(atm) end
            end)
        end,
    }
end

--- Punktet ved siden av fronten (til høyre sett fra den som står foran).
local function sidePoint(atm)
    local side = AtmSide(atm)
    local mn, mx = GetModelDimensions(GetEntityModel(atm))
    local cfg = Config.targetSide
    local faceY = side > 0 and mx.y or mn.y
    local cx = (mn.x + mx.x) / 2
    local halfW = (mx.x - mn.x) / 2
    -- Spilleren ser mot fronten, så hans høyre er lokal -x (snudd på baksiden).
    local lx = cx - (halfW + cfg.out) * side
    local lz = mn.z + (mx.z - mn.z) * cfg.height
    return GetOffsetFromEntityInWorldCoords(atm, lx, faceY + cfg.forward * side, lz)
end

--- Samme punkt som sidePoint, men midt på fronten (skillelinje mot "Åpne minibank").
local function centrePoint(atm)
    local side = AtmSide(atm)
    local mn, mx = GetModelDimensions(GetEntityModel(atm))
    local cfg = Config.targetSide
    local faceY = side > 0 and mx.y or mn.y
    local lz = mn.z + (mx.z - mn.z) * cfg.height
    return GetOffsetFromEntityInWorldCoords(atm, (mn.x + mx.x) / 2, faceY + cfg.forward * side, lz)
end

--- Brukes av shift_banking: er treffpunktet DRILL OPP sitt område?
exports('isDrillSpot', function(coords)
    if not coords then return false end
    -- Bruk minibanken som er NÆRMEST treffpunktet. Står to minibanker side
    -- om side, må vi ikke sammenligne mot naboens punkter.
    local best, bestDist
    for _, z in pairs(zones) do
        if z.drillPt then
            local d = math.min(#(coords - z.drillPt), #(coords - z.centrePt))
            if not bestDist or d < bestDist then best, bestDist = z, d end
        end
    end
    if not best or bestDist > 1.5 then return false end
    return #(coords - best.drillPt) < #(coords - best.centrePt)
end)

local function registerTargets()
    CreateThread(function()
        while true do
            local ped = GetEntityCoords(cache.ped)
            local seen = {}

            for i = 1, #Config.atmModels do
                local model = Config.atmModels[i]
                -- Opptil noen minibanker per modell i nærheten.
                local atm = GetClosestObjectOfType(ped.x, ped.y, ped.z, 12.0, model, false, false, false)
                if atm ~= 0 then
                    local coords = GetEntityCoords(atm)
                    local key = AtmKey(coords)
                    seen[key] = true
                    if not zones[key] then
                        local drillPt = sidePoint(atm)
                        zones[key] = {
                            coords = coords,
                            drillPt = drillPt,
                            centrePt = centrePoint(atm),
                            id = exports.ox_target:addSphereZone({
                                coords = drillPt,
                                radius = Config.targetSide.radius,
                                debug = Config.debug,
                                options = { pryOption(key) },
                            }),
                        }
                    end
                end
            end

            -- Fjern soner vi har gått fra.
            for key, z in pairs(zones) do
                if not seen[key] and #(ped - z.coords) > 20.0 then
                    exports.ox_target:removeZone(z.id)
                    zones[key] = nil
                end
            end

            Wait(1000)
        end
    end)
end

AddEventHandler('onClientResourceStart', function(resource)
    if resource ~= cache.resource then return end
    registerTargets()
    TriggerServerEvent('shift_minibankran:requestSync')
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= cache.resource then return end
    -- Ingen Wait her (ressursen stopper) - rydd alt med en gang.
    Shared.prying = nil
    Minigame.hide()
    HideKeyHint()
    Pry.stop()
    Smash.stop()
    stopAnim()
    for _, z in pairs(zones) do exports.ox_target:removeZone(z.id) end
end)

-- /mbcrowbar rx ry rz [px py pz] - juster hvordan brekkjernet sitter i
-- hånda live, uten restart. Kun med Config.debug. Kopier tallene inn i
-- Config.anim.prop når det ser riktig ut.
if Config.debug or Config.tuning then
    RegisterCommand('mbcrowbar', function(_, args)
        if not LocalPlayer.state.shiftAdmin then return end
        local tool = Config.anim.prop
        local n = function(i, d) return tonumber(args[i]) or d end
        tool.rot = vec3(n(1, tool.rot.x), n(2, tool.rot.y), n(3, tool.rot.z))
        tool.pos = vec3(n(4, tool.pos.x), n(5, tool.pos.y), n(6, tool.pos.z))
        detachCrowbar()
        attachCrowbar()
        lib.print.info(('brekkjern: rot = vec3(%.1f, %.1f, %.1f), pos = vec3(%.2f, %.2f, %.2f)')
            :format(tool.rot.x, tool.rot.y, tool.rot.z, tool.pos.x, tool.pos.y, tool.pos.z))
    end, false)
end

-- /mbanim <dict> <clip> [flag] - spill en vilkårlig animasjon med
-- brekkjernet i hånda, for å finne den som ligner mest på klippet.
-- /mbanim stop - stopp.
if Config.debug or Config.tuning then
    RegisterCommand('mbanim', function(_, args)
        if not LocalPlayer.state.shiftAdmin then return end
        if args[1] == 'stop' or not args[1] then
            stopAnim()
            return
        end
        local a = { dict = args[1], clip = args[2], flag = tonumber(args[3]) or 1 }
        if not play(a, -1) then
            lib.print.warn(('fant ikke %s / %s'):format(tostring(a.dict), tostring(a.clip)))
            return
        end
        attachCrowbar()
        lib.print.info(('spiller %s %s'):format(a.dict, a.clip))
    end, false)
end

-- /mbpose        - stiller deg opp ved nærmeste minibank og viser brekkingen
--                  (E = rykk). /mbpose stop for å avslutte.
-- /mbpry <navn> <verdi> - endre en verdi i Config.pry live (f.eks. /mbpry restYaw -18)
if Config.debug or Config.tuning then
    local posing = false

    local function nearestAtm()
        local pos = GetEntityCoords(cache.ped)
        local best, bestD
        for i = 1, #Config.atmModels do
            local o = GetClosestObjectOfType(pos.x, pos.y, pos.z, 5.0, Config.atmModels[i], false, false, false)
            if o ~= 0 then
                local d = #(pos - GetEntityCoords(o))
                if not bestD or d < bestD then best, bestD = o, d end
            end
        end
        return best
    end

    local function pose()
        local atm = nearestAtm()
        if not atm then lib.print.warn('ingen minibank innen 5 m') return end
        local layout = Pry.layout(atm, AtmSide(atm))
        SetEntityCoordsNoOffset(cache.ped, layout.stand.x, layout.stand.y, layout.stand.z, false, false, false)
        SetEntityHeading(cache.ped, layout.heading)
        Pry.start(layout)
    end

    RegisterCommand('mbpose', function(_, args)
        if not LocalPlayer.state.shiftAdmin then return end
        if args[1] == 'stop' then
            posing = false
            Pry.stop()
            ClearPedTasks(cache.ped)
            return
        end
        posing = true
        CreateThread(function()
            pose()
            while posing and Pry.active() do
                if IsControlJustPressed(0, CONTROL_E) then Pry.kick(0.35) end
                Wait(0)
            end
        end)
    end, false)

    RegisterCommand('mbpry', function(_, args)
        if not LocalPlayer.state.shiftAdmin then return end
        local k, v = args[1], args[2]
        if not k then
            for name, val in pairs(Config.pry) do
                if type(val) ~= 'table' then lib.print.info(('%s = %s'):format(name, tostring(val))) end
            end
            return
        end
        if v == 'true' or v == 'false' then Config.pry[k] = v == 'true'
        elseif v == 'nil' then Config.pry[k] = nil
        elseif tonumber(v) then Config.pry[k] = tonumber(v)
        else Config.pry[k] = v end
        lib.print.info(('Config.pry.%s = %s'):format(k, tostring(Config.pry[k])))
        if posing then pose() end
    end, false)
end

-- /mbstance <dict> <clip> - bytt grunnstilling for brekkingen live.
if Config.debug or Config.tuning then
    RegisterCommand('mbstance', function(_, args)
        if not LocalPlayer.state.shiftAdmin then return end
        if not args[1] or not args[2] then return end
        Config.pry.stance = { dict = args[1], clip = args[2], flag = tonumber(args[3]) or 1 }
        lib.print.info(('stance = %s %s'):format(args[1], args[2]))
        ExecuteCommand('mbpose')
    end, false)
end

-- /mbdrill <navn> <verdi> - endre Config.drill live (f.eks. /mbdrill reach 0.5).
if Config.debug or Config.tuning then
    RegisterCommand('mbdrill', function(_, args)
        if not LocalPlayer.state.shiftAdmin then return end
        local k, v = args[1], args[2]
        if not k then return end
        Config.drill[k] = tonumber(v) or (v == 'true' and true) or (v == 'false' and false) or v
        Drill.cached = nil
        lib.print.info(('Config.drill.%s = %s'):format(k, tostring(Config.drill[k])))
    end, false)
end
