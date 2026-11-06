--[[
    Testkommandoer. Kun aktive med Config.debug = true.

    De finnes fordi tre ting ikke kan leses ut av videoen og må prøves
    in-game: hvilken prop som ser riktig ut som frontpanelet, hvilken som ser
    riktig ut som en løs seddel, og hvor ring-widgeten skal stå.
--]]

if not Config.debug then return end

local testProps = {}

--- Nærmeste minibank til spilleren.
--- @return number? entity
--- @return vector3? coords
local function closestAtm()
    local ped = GetEntityCoords(cache.ped)
    local best, bestDist

    for i = 1, #Config.atmModels do
        local obj = GetClosestObjectOfType(ped.x, ped.y, ped.z, 12.0, Config.atmModels[i], false, false, false)
        if obj ~= 0 then
            local d = #(ped - GetEntityCoords(obj))
            if not bestDist or d < bestDist then best, bestDist = obj, d end
        end
    end

    if best then return best, GetEntityCoords(best) end
end

-- Spawner en modell rett foran deg, så panel- og seddelkandidater kan
-- sammenlignes med klippet uten å redigere config hver gang.
RegisterCommand('mbprop', function(_, args)
    if not LocalPlayer.state.shiftAdmin then return end
    local name = args[1]
    if not name then
        lib.print.info('bruk: /mbprop <modellnavn>  (/mbpropclear for å rydde)')
        return
    end

    local model = joaat(name)
    if not lib.requestModel(model, 10000) then
        lib.print.warn(('fant ikke modellen %s'):format(name))
        return
    end

    local pos = GetOffsetFromEntityInWorldCoords(cache.ped, 0.0, 1.2, 0.0)
    local obj = CreateObjectNoOffset(model, pos.x, pos.y, pos.z, false, false, false)
    SetEntityAsMissionEntity(obj, true, true)
    SetModelAsNoLongerNeeded(model)

    testProps[#testProps + 1] = obj
    lib.print.info(('spawnet %s (entity %d)'):format(name, obj))
end, false)

RegisterCommand('mbpropclear', function()
    if not LocalPlayer.state.shiftAdmin then return end
    for i = 1, #testProps do
        if DoesEntityExist(testProps[i]) then DeleteEntity(testProps[i]) end
    end
    testProps = {}
    lib.print.info('ryddet testprops')
end, false)

-- Viser ring-widgeten på nærmeste minibank med en sveip som går av seg selv,
-- for å justere Config.widget uten å rane noe.
RegisterCommand('mbwidget', function()
    if not LocalPlayer.state.shiftAdmin then return end
    local atm = closestAtm()
    if not atm then
        lib.print.warn('ingen minibank i nærheten')
        return
    end

    Minigame.show(WidgetCoords(atm), Config.minigame.stages)

    CreateThread(function()
        local sweep, done = 0.0, 0
        local last = GetGameTimer()

        while done < Config.minigame.stages do
            Wait(0)
            local now = GetGameTimer()
            sweep = sweep + (now - last) / 1000 / Config.minigame.stageSeconds
            last = now

            if sweep >= 1.0 then
                sweep = 0.0
                done = done + 1
            end

            Minigame.set(sweep, done)
        end

        Wait(600)
        Minigame.hide()
    end)
end, false)

RegisterCommand('mbinfo', function()
    if not LocalPlayer.state.shiftAdmin then return end
    local atm, coords = closestAtm()
    if not atm then
        lib.print.info('ingen minibank i nærheten')
        return
    end

    local key = AtmKey(coords)
    local mn, mx = GetModelDimensions(GetEntityModel(atm))
    lib.print.info(('mål: min %.2f %.2f %.2f | max %.2f %.2f %.2f | side %d'):format(mn.x, mn.y, mn.z, mx.x, mx.y, mx.z, AtmSide(atm)))
    lib.print.info(('minibank %s | modell %s | heading %.1f | åpen: %s')
        :format(key, GetEntityModel(atm), GetEntityHeading(atm), Shared.open[key] and 'ja' or 'nei'))
end, false)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= cache.resource then return end
    for i = 1, #testProps do
        if DoesEntityExist(testProps[i]) then DeleteEntity(testProps[i]) end
    end
end)
