-- Flecca-ran - klient: soner på panelet og boksene, hvelvdøra (samme for alle), nedtelling for
-- tidslåsen, hacking med fingeravtrykk-minispill og boring med GTA-drillen (fivem-drilling).
local state = {}   -- [i] = visning fra serveren
local doorAt = {}  -- [i] = nåværende retning på hvelvdøra hos oss
local busy = false

local function notify(text, kind) lib.notify({ title = 'Flecca', description = text, type = kind or 'error' }) end

local function isPolice()
    local pd = exports.qbx_core:GetPlayerData()
    local job = pd and pd.job
    return job and (job.type == 'leo' or job.name == 'police') and job.onduty
end

local function itemCount(name) return exports.ox_inventory:Search('count', name) or 0 end

---------------------------------------------------------------------------------------------------
-- Hvelvdøra
---------------------------------------------------------------------------------------------------

local function vaultDoor(i)
    local p = Config.Banks[i].panel
    local door = GetClosestObjectOfType(p.x, p.y, p.z, 10.0, Config.VaultModel, false, false, false)
    return door ~= 0 and door or nil
end

-- Svinger døra mot riktig retning litt per bilde, så åpningen ser ut som i GTA Online.
CreateThread(function()
    while true do
        local pos = GetEntityCoords(cache.ped)
        local sleep = 1500
        for i, def in ipairs(Config.Banks) do
            if #(pos - def.panel) < 60.0 then
                local door = vaultDoor(i)
                if door then
                    local s = state[i]
                    local want = (s and s.status == 'open') and def.door.open or def.door.closed
                    local cur = doorAt[i] or GetEntityHeading(door)
                    if math.abs(cur - want) > 0.1 then
                        sleep = 0
                        local step = math.abs(def.door.open - def.door.closed) / (Config.VaultSwingSeconds * 60)
                        cur = cur + math.max(-step, math.min(step, want - cur))
                        if math.abs(cur - want) <= step then cur = want end
                    end
                    doorAt[i] = cur
                    FreezeEntityPosition(door, true)
                    SetEntityHeading(door, cur)
                end
            else
                doorAt[i] = nil
            end
        end
        Wait(sleep)
    end
end)

---------------------------------------------------------------------------------------------------
-- Tidslås: nedtelling ved panelet
---------------------------------------------------------------------------------------------------

local function draw3d(coords, text)
    local on, x, y = World3dToScreen2d(coords.x, coords.y, coords.z)
    if not on then return end
    SetTextScale(0.0, 0.38)
    SetTextFont(4)
    SetTextCentre(true)
    SetTextOutline()
    SetTextColour(255, 255, 255, 230)
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(x, y)
end

CreateThread(function()
    while true do
        local sleep = 1000
        local pos = GetEntityCoords(cache.ped)
        for i, def in ipairs(Config.Banks) do
            local s = state[i]
            if s and s.status == 'timelock' and s.openGame and #(pos - def.panel) < 15.0 then
                sleep = 0
                local left = math.max(0, math.ceil((s.openGame - GetGameTimer()) / 1000))
                draw3d(def.panel + vec3(0.0, 0.0, 0.4), ('Tidslås  %d:%02d'):format(left // 60, left % 60))
            end
        end
        Wait(sleep)
    end
end)

RegisterNetEvent('shift_fleecaran:state', function(i, v)
    if v.openIn then v.openGame = GetGameTimer() + v.openIn * 1000 end
    state[i] = v
end)

---------------------------------------------------------------------------------------------------
-- Hacking
---------------------------------------------------------------------------------------------------

-- Samme som «Tablet» i scully_emotemenu.
local TABLET = { dict = 'amb@world_human_tourist_map@male@base', clip = 'base', prop = `prop_cs_tablet`, bone = 28422, pos = vec3(0.0, -0.03, 0.0), rot = vec3(20.0, -90.0, 0.0) }

local function fingerprint()
    local ok, res = pcall(function()
        return exports['tgg-minigames']:Fingerprint({ numberOfStages = 2, timePerStage = 45 })
    end)
    if ok then return res == true end
    -- Reserve hvis Fingerprint ikke finnes i denne versjonen av tgg-minigames.
    return exports['tgg-minigames']:CrackIt({ numberOfStages = 3, pinSize = 4, timePerStage = 45 }) == true
end

local function hack(i)
    if busy then return end
    if itemCount(Config.HackItem) < 1 then return notify('Du trenger en hackeenhet.') end
    local ok, err, wait = lib.callback.await('shift_fleecaran:startHack', false, i)
    if not ok then
        return notify(({
            too_far = 'Du står for langt unna panelet.',
            police = 'Du er på jobb.',
            busy = 'Noen holder allerede på her.',
            cooldown = ('Banken er nylig ranet. Prøv igjen om %d min.'):format(math.ceil((wait or 0) / 60)),
            global = 'En annen Flecca-filial er nylig ranet.',
            cops = 'Det er for lite politi på jobb.',
            no_item = 'Du trenger en hackeenhet.',
        })[err] or 'Det går ikke nå.')
    end

    busy = true
    lib.requestAnimDict(TABLET.dict)
    lib.requestModel(TABLET.prop)
    local tablet = CreateObject(TABLET.prop, 0.0, 0.0, 0.0, true, true, false)
    AttachEntityToEntity(tablet, cache.ped, GetPedBoneIndex(cache.ped, TABLET.bone), TABLET.pos.x, TABLET.pos.y, TABLET.pos.z, TABLET.rot.x, TABLET.rot.y, TABLET.rot.z, true, false, false, false, 2, true)
    TaskPlayAnim(cache.ped, TABLET.dict, TABLET.clip, 3.0, 3.0, -1, 49, 0, false, false, false)

    local done = lib.progressBar({ duration = Config.HackMs, label = 'Kobler til panelet', canCancel = true, disable = { move = true, car = true, combat = true } })
    local passed = done and fingerprint() or false

    ClearPedTasks(cache.ped)
    DeleteEntity(tablet)
    SetModelAsNoLongerNeeded(TABLET.prop)
    busy = false

    local okFinish, result, extra = lib.callback.await('shift_fleecaran:finishHack', false, i, passed)
    if okFinish and result == 'timelock' then
        return notify(('Tidslåsen er startet. Hvelvet åpnes om %d sekunder.'):format(extra), 'success')
    end
    if result == 'failed' then
        return notify(extra and 'Hackingen feilet, og hackeenheten brant opp.' or 'Hackingen feilet.')
    end
    notify(({ timeout = 'Du brukte for lang tid.', too_far = 'Du gikk fra panelet.' })[result] or 'Hackingen feilet.')
end

local function secure(i)
    if not lib.progressBar({ duration = 5000, label = 'Låser hvelvet', canCancel = true, disable = { move = true, car = true, combat = true }, anim = { dict = 'mp_common', clip = 'givetake1_a' } }) then return end
    local ok = lib.callback.await('shift_fleecaran:secure', false, i)
    notify(ok and 'Hvelvet er låst.' or 'Det går ikke nå.', ok and 'success' or 'error')
end

---------------------------------------------------------------------------------------------------
-- Boring av bankbokser (samme drill-feste og animasjon som shift_minibankran)
---------------------------------------------------------------------------------------------------

local DRILL = {
    model = `hei_prop_heist_drill`,
    bone = 57005,
    pos = vec3(0.14, 0.0, -0.01), rot = vec3(90.0, -90.0, 180.0),
    dict = 'anim@heists@fleeca_bank@drilling',
}

local function drillMinigame()
    local p = promise.new()
    TriggerEvent('Drilling:Start', function(success) p:resolve(success == true) end)
    return Citizen.Await(p)
end

local function drill(i, l)
    if busy then return end
    if itemCount(Config.DrillItem) < 1 then return notify('Du trenger en drill.') end
    local ok, err = lib.callback.await('shift_fleecaran:startDrill', false, i, l)
    if not ok then
        return notify(({ closed = 'Hvelvet er lukket.', opened = 'Boksen er allerede tom.', busy = 'Noen borer i denne.', already = 'Du borer allerede i en annen boks.', no_drill = 'Du trenger en drill.', police = 'Du er på jobb.', too_far = 'Du står for langt unna.' })[err] or 'Det går ikke nå.')
    end

    busy = true
    local target = Config.Banks[i].lockers[l]
    TaskTurnPedToFaceCoord(cache.ped, target.x, target.y, target.z, 800)
    Wait(800)
    lib.requestAnimDict(DRILL.dict)
    lib.requestModel(DRILL.model)
    local tool = CreateObject(DRILL.model, 0.0, 0.0, 0.0, true, true, false)
    AttachEntityToEntity(tool, cache.ped, GetPedBoneIndex(cache.ped, DRILL.bone), DRILL.pos.x, DRILL.pos.y, DRILL.pos.z, DRILL.rot.x, DRILL.rot.y, DRILL.rot.z, true, true, false, true, 1, true)
    TaskPlayAnim(cache.ped, DRILL.dict, 'drill_straight_idle', 3.0, 3.0, -1, 1, 0, false, false, false)

    RequestAmbientAudioBank('DLC_HEIST_FLEECA_SOUNDSET', false)
    RequestAmbientAudioBank('DLC_MPHEIST\\HEIST_FLEECA_DRILL', false)
    RequestAmbientAudioBank('DLC_MPHEIST\\HEIST_FLEECA_DRILL_2', false)
    local sound = GetSoundId()
    PlaySoundFromEntity(sound, 'Drill', tool, 'DLC_HEIST_FLEECA_SOUNDSET', true, 0)

    local success = drillMinigame()

    StopSound(sound)
    ReleaseSoundId(sound)
    TaskPlayAnim(cache.ped, DRILL.dict, 'drill_straight_end', 3.0, 3.0, 1200, 48, 0, false, false, false)
    Wait(1000)
    ClearPedTasks(cache.ped)
    DeleteEntity(tool)
    SetModelAsNoLongerNeeded(DRILL.model)
    busy = false

    local okFinish, result, extra, left = lib.callback.await('shift_fleecaran:finishDrill', false, i, l, success)
    if okFinish and result == 'opened' then
        local parts = {}
        for _, g in ipairs(extra) do
            local item = exports.ox_inventory:Items(g.item)
            parts[#parts + 1] = ('%s %s'):format(g.count, item and item.label or g.item)
        end
        return notify(('Boksen inneholdt %s. %d bokser igjen.'):format(table.concat(parts, ', '), left), 'success')
    end
    if result == 'full' then return notify('Du har ikke plass til innholdet. Gjør plass i sekken og prøv igjen.') end
    if result == 'failed' then return notify(extra and 'Drillen gikk i stykker.' or 'Du klarte ikke å bore opp boksen.') end
    notify('Det gikk ikke.')
end

---------------------------------------------------------------------------------------------------
-- Soner
---------------------------------------------------------------------------------------------------

CreateThread(function()
    local all = lib.callback.await('shift_fleecaran:all', false)
    for i, v in pairs(all or {}) do
        if v.openIn then v.openGame = GetGameTimer() + v.openIn * 1000 end
        state[tonumber(i)] = v
    end

    for i, def in ipairs(Config.Banks) do
        exports.ox_target:addSphereZone({
            coords = def.panel, radius = 0.6, debug = false,
            options = {
                { name = 'fleeca_hack_' .. i, icon = 'fa-solid fa-microchip', label = 'Hack panelet', distance = 1.6,
                  canInteract = function() local s = state[i] return (not s or s.status == 'idle') and not isPolice() and not busy end,
                  onSelect = function() hack(i) end },
                { name = 'fleeca_secure_' .. i, icon = 'fa-solid fa-lock', label = 'Lås hvelvet', distance = 1.6,
                  canInteract = function() local s = state[i] return s and s.status ~= 'idle' and isPolice() end,
                  onSelect = function() secure(i) end },
            },
        })
        for l, pos in ipairs(def.lockers) do
            exports.ox_target:addSphereZone({
                coords = pos, radius = 0.4, debug = false,
                options = {
                    { name = ('fleeca_box_%d_%d'):format(i, l), icon = 'fa-solid fa-screwdriver', label = 'Bor opp bankboks', distance = 1.4,
                      canInteract = function()
                          local s = state[i]
                          local lk = s and s.lockers and s.lockers[l]
                          return s and s.status == 'open' and lk and not lk.opened and not lk.busy and not busy
                      end,
                      onSelect = function() drill(i, l) end },
                },
            })
        end
    end
end)

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    for i, def in ipairs(Config.Banks) do
        local door = vaultDoor(i)
        if door then SetEntityHeading(door, def.door.closed) end
    end
end)
