local shutters, closed, objects, anim = {}, {}, {}, {}

local function loadModel(model)
    local hash = joaat(model)
    if not IsModelInCdimage(hash) then return nil end
    lib.requestModel(hash, 10000)
    return hash
end

local function modelHeight(hash)
    local min, max = GetModelDimensions(hash)
    return max.z - min.z
end

local function spawn(s, hash, zOffset)
    local c = s.coords
    local obj = CreateObjectNoOffset(hash, c.x, c.y, c.z + zOffset, false, false, false)
    SetEntityHeading(obj, s.heading)
    FreezeEntityPosition(obj, true)
    SetModelAsNoLongerNeeded(hash)
    return obj
end

local bankLoaded = false

-- Last lydfilen på forhånd så lyden starter samtidig med porten
CreateThread(function()
    local snd = Config.sound
    if not snd or not snd.enabled then return end
    for _ = 1, 100 do
        if RequestScriptAudioBank(snd.bank, false) then bankLoaded = true return end
        Wait(100)
    end
    print('[shift_shutters] Klarte ikke laste lydfilen ' .. snd.bank)
end)

local function playSound(c)
    local snd = Config.sound
    if not snd or not snd.enabled then return end
    CreateThread(function()
        local tries = 0
        while not bankLoaded and tries < 50 do
            if RequestScriptAudioBank(snd.bank, false) then bankLoaded = true end
            tries = tries + 1
            Wait(50)
        end
        local id = GetSoundId()
        PlaySoundFromCoord(id, snd.name, c.x, c.y, c.z, snd.set, false, snd.range, false)
        Wait(10000)
        StopSound(id)
        ReleaseSoundId(id)
    end)
end

local function removeObject(id)
    anim[id] = (anim[id] or 0) + 1
    if objects[id] and DoesEntityExist(objects[id]) then DeleteEntity(objects[id]) end
    objects[id] = nil
end

-- Kjører porten ned (toClosed = true) eller opp (false)
local function move(id, toClosed, instant)
    local s = shutters[id]
    if not s then return end
    local hash = loadModel(s.model)
    if not hash then return print(('[shift_shutters] Fant ikke modellen %s'):format(s.model)) end
    local h = modelHeight(hash)
    local obj = objects[id]
    if not obj or not DoesEntityExist(obj) then
        if not toClosed then return end
        obj = spawn(s, hash, instant and 0.0 or h)
        objects[id] = obj
    end
    if instant then return end

    anim[id] = (anim[id] or 0) + 1
    local token, c = anim[id], s.coords
    if toClosed or Config.sound.onOpen then playSound(c) end
    local startZ = GetEntityCoords(obj).z
    local endZ = toClosed and c.z or c.z + h
    local t0 = GetGameTimer()
    CreateThread(function()
        while anim[id] == token and DoesEntityExist(obj) do
            local p = math.min((GetGameTimer() - t0) / Config.moveTime, 1.0)
            SetEntityCoordsNoOffset(obj, c.x, c.y, startZ + (endZ - startZ) * p, false, false, false)
            if p >= 1.0 then break end
            Wait(0)
        end
        if anim[id] == token and not toClosed then removeObject(id) end
    end)
end

RegisterNetEvent('shift_shutters:state', function(id, state)
    closed[id] = state or nil
    move(id, state)
end)

RegisterNetEvent('shift_shutters:added', function(s)
    shutters[s.id] = s
end)

RegisterNetEvent('shift_shutters:updated', function(s, isClosed)
    removeObject(s.id)
    shutters[s.id] = s
    if isClosed then move(s.id, true, true) end
end)

RegisterNetEvent('shift_shutters:removed', function(id)
    removeObject(id)
    shutters[id], closed[id] = nil, nil
end)

CreateThread(function()
    local list, state = lib.callback.await('shift_shutters:get', false)
    for _, s in ipairs(list or {}) do shutters[s.id] = s end
    for key, v in pairs(state or {}) do
        local id = tonumber(key)
        if v and shutters[id] then closed[id] = true move(id, true, true) end
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for id in pairs(objects) do removeObject(id) end
end)

------------------------------------------------------------
-- Plassering (/shutterplace)
------------------------------------------------------------
local placing = false

local function aimPoint()
    local cam, rot = GetGameplayCamCoord(), GetGameplayCamRot(2)
    local rx, rz = math.rad(rot.x), math.rad(rot.z)
    local dir = vec3(-math.sin(rz) * math.abs(math.cos(rx)), math.cos(rz) * math.abs(math.cos(rx)), math.sin(rx))
    local dest = cam + dir * 15.0
    local ray = StartShapeTestLosProbe(cam.x, cam.y, cam.z, dest.x, dest.y, dest.z, 1 | 16, cache.ped, 4)
    local status, hit, coords
    repeat status, hit, coords = GetShapeTestResult(ray) Wait(0) until status ~= 1
    if hit == 1 then return coords end
    return GetEntityCoords(cache.ped) + GetEntityForwardVector(cache.ped) * 2.0
end

local HELP = table.concat({
    '[Scroll] Bytt modell',
    '[Piler] Flytt',
    '[PgUp/PgDn] Opp/ned',
    '[Q/E] Roter',
    '[Shift] Finjuster',
    '[G] Flytt til der du sikter',
    '[Enter] Lagre',
    '[Backspace] Avbryt',
}, '  \n')

local function startPlacing(startModel, existing)
    if placing then return end
    placing = true

    local index = 1
    for i, m in ipairs(Config.models) do if m == startModel then index = i end end

    local pos, heading
    if existing then
        removeObject(existing.id) -- skjul den ekte porten mens du redigerer
        pos = vec3(existing.coords.x, existing.coords.y, existing.coords.z)
        heading = existing.heading
    else
        pos = aimPoint()
        heading = GetEntityHeading(cache.ped)
    end
    local ghost

    local function makeGhost()
        if ghost and DoesEntityExist(ghost) then DeleteEntity(ghost) end
        local hash = loadModel(Config.models[index])
        if not hash then
            lib.notify({ type = 'error', description = 'Fant ikke modellen ' .. Config.models[index] })
            ghost = nil
            return
        end
        ghost = CreateObjectNoOffset(hash, pos.x, pos.y, pos.z, false, false, false)
        SetEntityAlpha(ghost, 190, false)
        SetEntityCollision(ghost, false, false)
        FreezeEntityPosition(ghost, true)
        SetModelAsNoLongerNeeded(hash)
    end
    makeGhost()

    local controls = { 14, 15, 16, 17, 172, 173, 174, 175, 10, 11, 44, 38, 47, 191, 194, 21, 177, 200 }
    local result

    while placing do
        for _, c in ipairs(controls) do DisableControlAction(0, c, true) end
        local fine = IsDisabledControlPressed(0, 21)
        local step, rstep = fine and 0.002 or 0.02, fine and 0.1 or 1.0

        local camH = math.rad(GetGameplayCamRot(2).z)
        local fwd = vec3(-math.sin(camH), math.cos(camH), 0.0)
        local right = vec3(math.cos(camH), math.sin(camH), 0.0)

        if IsDisabledControlPressed(0, 172) then pos = pos + fwd * step end
        if IsDisabledControlPressed(0, 173) then pos = pos - fwd * step end
        if IsDisabledControlPressed(0, 175) then pos = pos + right * step end
        if IsDisabledControlPressed(0, 174) then pos = pos - right * step end
        if IsDisabledControlPressed(0, 10) then pos = pos + vec3(0, 0, step) end
        if IsDisabledControlPressed(0, 11) then pos = pos - vec3(0, 0, step) end
        if IsDisabledControlPressed(0, 44) then heading = (heading + rstep) % 360 end
        if IsDisabledControlPressed(0, 38) then heading = (heading - rstep) % 360 end
        if IsDisabledControlJustPressed(0, 47) then pos = aimPoint() end

        if IsDisabledControlJustPressed(0, 14) then index = index % #Config.models + 1 makeGhost() end
        if IsDisabledControlJustPressed(0, 15) then index = (index - 2) % #Config.models + 1 makeGhost() end

        if ghost then
            SetEntityCoordsNoOffset(ghost, pos.x, pos.y, pos.z, false, false, false)
            SetEntityHeading(ghost, heading)
        end

        lib.showTextUI(('**%s** (%d/%d)  \nHeading: %.1f  \n%s'):format(Config.models[index], index, #Config.models, heading, HELP))

        if IsDisabledControlJustPressed(0, 191) and ghost then result = 'save' placing = false end
        if IsDisabledControlJustPressed(0, 194) or IsDisabledControlJustPressed(0, 177) then placing = false end
        Wait(0)
    end

    lib.hideTextUI()
    if ghost and DoesEntityExist(ghost) then DeleteEntity(ghost) end
    if result ~= 'save' then
        if existing and closed[existing.id] then move(existing.id, true, true) end
        return lib.notify({ description = 'Avbrutt' })
    end

    if existing then
        return TriggerServerEvent('shift_shutters:update', existing.id, {
            model = Config.models[index],
            coords = { x = pos.x, y = pos.y, z = pos.z },
            heading = heading,
        })
    end

    local input = lib.inputDialog('Lagre port', {
        { type = 'input', label = 'Navn', description = 'F.eks. Innocence Blvd - hoveddør', required = true },
        { type = 'number', label = 'Butikk-nr (valgfritt)', description = 'Samme nummer som i butikkranet (1-14)' },
    })
    if not input then return lib.notify({ description = 'Ikke lagret' }) end

    TriggerServerEvent('shift_shutters:save', {
        model = Config.models[index],
        label = input[1],
        store = input[2],
        coords = { x = pos.x, y = pos.y, z = pos.z },
        heading = heading,
    })
end

RegisterNetEvent('shift_shutters:place', function(model) startPlacing(model) end)
RegisterNetEvent('shift_shutters:edit', function(existing) startPlacing(existing.model, existing) end)
