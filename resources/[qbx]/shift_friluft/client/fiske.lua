-- Fiske: ekte fiskestang i hånda, sikt med kamera, kast ut i vann, vent på napp og sveiv inn.
-- HUD-en er NUI (html/), designet i Figma «Components / Fiske».
local FI = Config.Fishing
local CONTROL_LMB, CONTROL_RMB, CONTROL_BACK = 24, 25, 194
local TENSION_LIMIT = 0.73
local ANIM_DICT, ANIM_CLIP = 'amb@world_human_stand_fishing@idle_a', 'idle_c'

local active = false
local state -- 'idle' | 'waiting' | 'reeling' | 'landing'
local rod, rodTip
local bait -- nil | 'mark' | 'sluk'
local lastNui = 0

local function nui(data) SendNUIMessage(data) end

local function canFish()
    return not IsPedInAnyVehicle(cache.ped, false) and not IsEntityDead(cache.ped)
        and not IsPedSwimming(cache.ped) and not IsPedRagdoll(cache.ped)
end

local function baitLabel() return bait and FI.baits[bait].label or 'INGEN AGN' end

local function hint(which)
    local items
    if which == 'idle' then
        items = { { key = 'LMB', label = 'KAST' }, { key = 'RMB', label = 'AGN: ' .. baitLabel() }, { key = 'BACKSPACE', label = 'LEGG BORT' } }
    elseif which == 'waiting' then
        items = { { key = 'BACKSPACE', label = 'SVEIV INN' } }
    elseif which == 'reeling' then
        items = { { key = 'LMB', label = 'HOLD FOR Å SVEIVE' }, { key = 'BACKSPACE', label = 'SLIPP' } }
    end
    nui({ action = 'hint', items = items })
end

local function hideAll()
    nui({ action = 'hint' })
    nui({ action = 'reel', show = false })
    nui({ action = 'wait', show = false })
    nui({ action = 'catch', show = false })
end

local function project(pos)
    local onScreen, x, y = GetScreenCoordFromWorldCoord(pos.x, pos.y, pos.z)
    return onScreen, x, y
end

-- Toppen av stanga: den enden av modellen som ligger lengst fra origo langs den lengste aksen.
local function findTipOffset(model)
    local min, max = GetModelDimensions(model)
    local d = max - min
    local axis = (d.x >= d.y and d.x >= d.z) and 'x' or (d.y >= d.z and 'y' or 'z')
    local far = math.abs(max[axis]) >= math.abs(min[axis]) and max[axis] or min[axis]
    return vec3(axis == 'x' and far or 0.0, axis == 'y' and far or 0.0, axis == 'z' and far or 0.0)
end

local function tipCoords()
    if rod and DoesEntityExist(rod) then
        return GetOffsetFromEntityInWorldCoords(rod, rodTip.x, rodTip.y, rodTip.z)
    end
    return GetPedBoneCoords(cache.ped, 18905, 0.0, 0.0, 0.0)
end

local function playIdleAnim()
    lib.requestAnimDict(ANIM_DICT)
    TaskPlayAnim(cache.ped, ANIM_DICT, ANIM_CLIP, 4.0, -4.0, -1, 49, 0, false, false, false)
end

local function putAway()
    active, state = false, nil
    hideAll()
    if rod and DoesEntityExist(rod) then DeleteEntity(rod) end
    rod = nil
    StopAnimTask(cache.ped, ANIM_DICT, ANIM_CLIP, 2.0)
end

local function cycleBait()
    local order = { nil, 'mark', 'sluk' }
    local idx = 1
    for i = 1, 3 do if order[i] == bait then idx = i end end
    for step = 1, 3 do
        local nextBait = order[(idx + step - 1) % 3 + 1]
        if not nextBait or exports.ox_inventory:Search('count', FI.baits[nextBait].item) > 0 then
            bait = nextBait
            break
        end
    end
    hint('idle')
end

-- Sikt: stråle fra kameraet, treffer den vann innenfor kastelengden?
local function aimPoint()
    local camPos = GetGameplayCamCoord()
    local rot = GetGameplayCamRot(2)
    local rx, rz = math.rad(rot.x), math.rad(rot.z)
    local dir = vec3(-math.sin(rz) * math.abs(math.cos(rx)), math.cos(rz) * math.abs(math.cos(rx)), math.sin(rx))
    local pedPos = GetEntityCoords(cache.ped)
    local reach = FI.castRange[2] + #(camPos - pedPos)
    local to = camPos + dir * reach
    local hit, pos = TestProbeAgainstWater(camPos.x, camPos.y, camPos.z, to.x, to.y, to.z)
    if hit then
        local dist = #(vec2(pos.x, pos.y) - vec2(pedPos.x, pedPos.y))
        return pos, dist >= FI.castRange[1] and dist <= FI.castRange[2]
    end
    return camPos + dir * math.min(reach, 15.0), false
end

local function drawAim(pos, valid)
    local r, g, b = 34, 211, 238
    if not valid then r, g, b = 239, 68, 68 end
    local top = pos + vec3(0.0, 0.0, 1.2)
    DrawMarker(28, top.x, top.y, top.z, 0, 0, 0, 0, 0, 0, 0.22, 0.22, 0.22, r, g, b, 230, false, false, 2, false, nil, nil, false)
    DrawLine(top.x, top.y, top.z, pos.x, pos.y, pos.z, r, g, b, 190)
end

local function drawLine(bobber, bob)
    local tip = tipCoords()
    local b = bobber + vec3(0.0, 0.0, bob or 0.0)
    DrawLine(tip.x, tip.y, tip.z, b.x, b.y, b.z, 255, 255, 255, 170)
    DrawMarker(28, b.x, b.y, b.z, 0, 0, 0, 0, 0, 0, 0.06, 0.06, 0.06, 255, 255, 255, 240, false, false, 2, false, nil, nil, false)
end

local function throttled()
    local now = GetGameTimer()
    if now - lastNui < 33 then return false end
    lastNui = now
    return true
end

---------------------------------------------------------------------------------------------------
-- Sveivespillet
---------------------------------------------------------------------------------------------------
-- Gir 'win', 'snap', 'escape' eller 'cancel'.
local function reelGame(strength, startDist, dirFlat, waterZ)
    hint('reeling')
    local maxDist = startDist / 0.75 -- startavstanden ligger rett før det skraverte feltet
    local dist, tension = startDist, 0.0
    local minTime = FI.minReelSeconds + strength * FI.reelSecondsPerStrength + 0.5
    local started = GetGameTimer()
    local pulling, phaseEnds = false, GetGameTimer() + math.random(800, 1800)
    local last = GetGameTimer()
    local result

    while active and not result do
        Wait(0)
        DisableControlAction(0, CONTROL_LMB, true)
        DisableControlAction(0, CONTROL_RMB, true)
        DisableControlAction(0, CONTROL_BACK, true)
        local now = GetGameTimer()
        local dt = math.min(0.1, (now - last) / 1000)
        last = now

        if now >= phaseEnds then
            pulling = not pulling
            phaseEnds = now + (pulling and math.random(700, math.floor(1200 + strength * 1800)) or math.random(1400, 3500))
        end

        local holding = IsDisabledControlPressed(0, CONTROL_LMB)
        if holding then
            dist = dist - (2.4 - strength * 0.9) * dt
            tension = tension + (pulling and (0.55 + strength * 0.5) or (0.16 + strength * 0.22)) * dt
        else
            tension = math.max(0.0, tension - 0.5 * dt)
        end
        if pulling then dist = dist + (1.0 + strength * 2.2) * dt * (holding and 0.35 or 1.0) end

        -- Fisken gir seg ikke før serveren godtar landingen
        if (now - started) / 1000 < minTime then dist = math.max(dist, 1.5) end

        if not canFish() then result = 'cancel'
        elseif tension >= 1.0 then result = 'snap'
        elseif dist >= maxDist then result = 'escape'
        elseif dist <= 0.6 then result = 'win'
        elseif IsDisabledControlJustPressed(0, CONTROL_BACK) then result = 'cancel' end

        local pedPos = GetEntityCoords(cache.ped)
        local bobber = vec3(pedPos.x + dirFlat.x * dist, pedPos.y + dirFlat.y * dist, waterZ)
        drawLine(bobber, pulling and -0.08 or 0.0)
        if throttled() then
            nui({ action = 'reel', show = true, dist = math.max(0, dist), progress = dist / maxDist, tension = math.min(1, tension), limit = TENSION_LIMIT })
        end
    end
    nui({ action = 'reel', show = false })
    return result or 'cancel'
end

-- a_c_fish har flere fiskeutseender i seg som GTA ellers velger tilfeldig.
-- Lista nummererer alle kombinasjoner, så /fiskutseende og FI.looks bruker samme nummer.
local function fishLooks(ped)
    local list = {}
    for comp = 0, 11 do
        for drawable = 0, GetNumberOfPedDrawableVariations(ped, comp) - 1 do
            for texture = 0, math.max(1, GetNumberOfPedTextureVariations(ped, comp, drawable)) - 1 do
                list[#list + 1] = { comp, drawable, texture }
            end
        end
    end
    -- komponenter uten valg (én modell, én tekstur) gir ikke noe å velge mellom
    local counts = {}
    for _, l in ipairs(list) do counts[l[1]] = (counts[l[1]] or 0) + 1 end
    local looks = {}
    for _, l in ipairs(list) do
        if counts[l[1]] > 1 then looks[#looks + 1] = l end
    end
    return looks
end

local function applyLook(ped, nr)
    local look = nr and fishLooks(ped)[nr]
    if look then SetPedComponentVariation(ped, look[1], look[2], look[3], 0) end
    return look
end

-- Fisken i armene + etikett over hodet.
local function showCatch(res)
    state = 'landing'
    nui({ action = 'hint' })
    PlaySoundFrontend(-1, 'PICK_UP', 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
    local model = lib.requestModel('a_c_fish')
    local pos = GetOffsetFromEntityInWorldCoords(cache.ped, 0.0, 0.5, 0.3)
    local fish = CreatePed(28, model, pos.x, pos.y, pos.z, GetEntityHeading(cache.ped), false, false)
    SetModelAsNoLongerNeeded(model)
    SetEntityInvincible(fish, true)
    SetBlockingOfNonTemporaryEvents(fish, true)
    SetEntityCollision(fish, false, false)
    -- en fisk på land spreller og velter over på siden; frosset uten oppgaver holder den seg rett
    -- (samme oppsett som /fiskutseende, der fisken står rett)
    SetPedCanRagdoll(fish, false)
    ClearPedTasksImmediately(fish)
    FreezeEntityPosition(fish, true)
    applyLook(fish, FI.looks[res.item])
    lib.requestAnimDict('anim@heists@box_carry@')
    if rod and DoesEntityExist(rod) then SetEntityVisible(rod, false, false) end
    TaskPlayAnim(cache.ped, 'anim@heists@box_carry@', 'idle', 4.0, -4.0, -1, 49, 0, false, false, false)
    -- rot-beinet følger karakterens retning, så fisken ligger på tvers over hendene i box_carry
    local off, rot = FI.carryOffset, FI.carryRot
    AttachEntityToEntity(fish, cache.ped, GetPedBoneIndex(cache.ped, 0), off.x, off.y, off.z, rot.x, rot.y, rot.z, false, false, false, false, 2, true)

    local untilT = GetGameTimer() + 4000
    local first = true
    while active and GetGameTimer() < untilT do
        Wait(0)
        if throttled() then
            local head = GetPedBoneCoords(cache.ped, 31086, 0.0, 0.0, 0.0) + vec3(0.0, 0.0, 0.55)
            local on, x, y = project(head)
            if on then
                local msg = { action = 'catch', show = true, x = x, y = y }
                if first then msg.name, msg.kg, msg.cm, msg.rarity, first = res.label, res.kg, res.cm, res.rarity, false end
                nui(msg)
            end
        end
    end
    nui({ action = 'catch', show = false })
    DeleteEntity(fish)
    StopAnimTask(cache.ped, 'anim@heists@box_carry@', 'idle', 2.0)
    if rod and DoesEntityExist(rod) then SetEntityVisible(rod, true, false) end
    if active then
        playIdleAnim()
        state = 'idle'
        hint('idle')
    end
end

local lostText = {
    snap = 'Snøret røk!',
    escape = 'Fisken slapp unna.',
}

local function cast(target)
    local pedPos = GetEntityCoords(cache.ped)
    local flat = vec2(target.x - pedPos.x, target.y - pedPos.y)
    local castDist = #flat
    local dirFlat = flat / castDist
    TaskTurnPedToFaceCoord(cache.ped, target.x, target.y, target.z, 600)
    local ok, delay = lib.callback.await('shift_friluft:fishCast', false, bait)
    if not ok then
        if delay == 'bait' then bait = nil hint('idle') end
        return FriluftNotify(delay == 'rod' and 'Du har ingen fiskestang.' or 'Du kan ikke kaste nå.', 'error')
    end
    state = 'waiting'
    hint('waiting')
    playIdleAnim()
    local biteAt = GetGameTimer() + delay * 1000
    while active and state == 'waiting' do
        Wait(0)
        DisableControlAction(0, CONTROL_LMB, true)
        DisableControlAction(0, CONTROL_RMB, true)
        DisableControlAction(0, CONTROL_BACK, true)
        local bob = math.sin(GetGameTimer() / 400) * 0.03
        drawLine(target, bob)
        if throttled() then
            local on, x, y = project(target + vec3(0.0, 0.0, 0.08))
            nui({ action = 'wait', show = on, x = x, y = y })
        end
        if IsDisabledControlJustPressed(0, CONTROL_BACK) or not canFish() then
            lib.callback.await('shift_friluft:fishLost', false, 'cancel')
            state = 'idle'
        elseif GetGameTimer() >= biteAt then
            state = 'bite'
        end
    end
    nui({ action = 'wait', show = false })
    if not active then return end
    if state ~= 'bite' then state = 'idle' hint('idle') return end

    PlaySoundFrontend(-1, 'CHECKPOINT_PERFECT', 'HUD_MINI_GAME_SOUNDSET', true)
    local bitten, info = lib.callback.await('shift_friluft:fishBite', false)
    if not bitten then
        if info == 'full' then FriluftNotify('Du har ikke plass til fisken. Gjør plass og kast på nytt.', 'error') end
        state = 'idle' hint('idle') return
    end
    if bait and exports.ox_inventory:Search('count', FI.baits[bait].item) < 1 then bait = nil end

    state = 'reeling'
    local result = reelGame(info.strength, castDist, dirFlat, target.z)
    if result == 'win' then
        local landed, res = lib.callback.await('shift_friluft:fishLand', false)
        if landed then return showCatch(res) end
        FriluftNotify(res == 'full' and 'Du har ikke plass til fisken.' or 'Fisken slapp unna.', 'error')
    else
        local _, lostBait = lib.callback.await('shift_friluft:fishLost', false, result)
        if lostText[result] then FriluftNotify(lostText[result], 'error') end
        if lostBait then
            FriluftNotify('Du mistet sluken.', 'error')
            if exports.ox_inventory:Search('count', FI.baits.sluk.item) < 1 then bait = nil end
        end
    end
    if active then state = 'idle' hint('idle') end
end

---------------------------------------------------------------------------------------------------
-- Ta frem / legg bort stanga
---------------------------------------------------------------------------------------------------
local function start()
    if not canFish() then return FriluftNotify('Du kan ikke fiske her.', 'error') end
    active, state, bait = true, 'idle', nil
    TriggerEvent('ox_inventory:disarm', true)
    local model = lib.requestModel(FI.rodModel)
    rod = CreateObject(model, GetEntityCoords(cache.ped), true, true, false)
    SetModelAsNoLongerNeeded(model)
    rodTip = findTipOffset(model)
    AttachEntityToEntity(rod, cache.ped, GetPedBoneIndex(cache.ped, 18905), 0.1, 0.05, 0.0, 80.0, 120.0, 160.0, true, true, false, true, 1, true)
    playIdleAnim()
    hint('idle')

    CreateThread(function()
        local nextRodCheck = 0
        while active do
            -- uten sikting trengs ikke hver ramme; stanga sjekkes bare en gang i sekundet (Search er et tungt kall)
            Wait(state == 'idle' and 0 or 200)
            local now = GetGameTimer()
            local lostRod = false
            if now >= nextRodCheck then
                nextRodCheck = now + 1000
                lostRod = exports.ox_inventory:Search('count', FI.rod) < 1
            end
            if lostRod or not canFish() then
                if state == 'waiting' or state == 'reeling' then lib.callback.await('shift_friluft:fishLost', false, 'cancel') end
                putAway()
                break
            end
            if state == 'idle' then
                DisableControlAction(0, CONTROL_LMB, true)
                DisableControlAction(0, CONTROL_RMB, true)
                DisableControlAction(0, CONTROL_BACK, true)
                DisableControlAction(0, 140, true)
                DisableControlAction(0, 141, true)
                DisableControlAction(0, 142, true)
                local pos, valid = aimPoint()
                drawAim(pos, valid)
                if IsDisabledControlJustPressed(0, CONTROL_LMB) then
                    if valid then cast(pos) else FriluftNotify('Sikt ut i vannet, maks 25 meter.', 'error') end
                elseif IsDisabledControlJustPressed(0, CONTROL_RMB) then
                    cycleBait()
                elseif IsDisabledControlJustPressed(0, CONTROL_BACK) then
                    putAway()
                end
            end
        end
    end)
end

exports('useRod', function()
    if active then
        if state == 'idle' then putAway() end
        return
    end
    start()
end)

-- Admin: /fiskutseende [nr] viser a_c_fish-utseendene ett for ett foran deg, så de kan
-- knyttes til arter i Config.Fishing.looks. Uten nummer går den til neste. /fiskutseende 0 fjerner fisken.
local preview, previewNr = nil, 0

local function clearPreview()
    if preview and DoesEntityExist(preview) then DeleteEntity(preview) end
    preview = nil
end

RegisterCommand('fiskutseende', function(_, args)
    if not LocalPlayer.state.shiftAdmin then return FriluftNotify('Kun for admin.', 'error') end
    local wanted = tonumber(args[1])
    clearPreview()
    if wanted == 0 then previewNr = 0 return end

    local model = lib.requestModel('a_c_fish')
    local pos = GetOffsetFromEntityInWorldCoords(cache.ped, 0.0, 1.3, 0.35)
    preview = CreatePed(28, model, pos.x, pos.y, pos.z, GetEntityHeading(cache.ped) + 90.0, false, false)
    SetModelAsNoLongerNeeded(model)
    SetEntityInvincible(preview, true)
    SetBlockingOfNonTemporaryEvents(preview, true)
    SetEntityCollision(preview, false, false)
    FreezeEntityPosition(preview, true)
    SetEntityRotation(preview, 0.0, 90.0, GetEntityHeading(cache.ped) + 90.0, 2, true)

    local total = #fishLooks(preview)
    if total == 0 then return FriluftNotify('a_c_fish har bare ett utseende.', 'error') end
    previewNr = wanted or (previewNr % total + 1)
    if previewNr > total then previewNr = total end
    local look = applyLook(preview, previewNr)
    FriluftNotify(('Utseende %d av %d (komponent %d, modell %d, tekstur %d)'):format(previewNr, total, look[1], look[2], look[3]), 'inform')
end, false)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    clearPreview()
    if active then putAway() end
end)
