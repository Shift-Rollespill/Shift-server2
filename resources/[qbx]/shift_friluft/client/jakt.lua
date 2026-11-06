-- Jakt: dyr spawnes rundt spilleren inne i jaktsonene, flås med kniv, jaktrifla virker bare i sonene.
local H = Config.Hunting
local rifleHash = joaat(H.rifle)
local inZone = false
local myAnimals = {} -- [ped] = true
local baitObjects = {} -- [obj] = true
local zoneBlips = {}

local function currentZone() return FriluftZoneAt(H.zones, GetEntityCoords(cache.ped)) end

-- Finn et bakkepunkt i sonen et stykke unna, ikke på vei eller i vann.
local function findSpawnPoint(zone, from, distance)
    for _ = 1, 15 do
        local ang = math.random() * math.pi * 2
        local dist = distance[1] + math.random() * (distance[2] - distance[1])
        local x, y = from.x + math.cos(ang) * dist, from.y + math.sin(ang) * dist
        if FriluftInZone(zone.zone, x, y) then
            local found, z = GetGroundZFor_3dCoord(x, y, from.z + 150.0, false)
            if found and not GetWaterHeight(x, y, z) and not IsPointOnRoad(x, y, z, 0) then
                return vec3(x, y, z)
            end
        end
    end
end

local function spawnAnimal(viaBait, baitPos)
    local _, zone = currentZone()
    if not zone then return end
    local res = lib.callback.await('shift_friluft:requestAnimal', false, viaBait)
    if not res then return end
    local from = baitPos or GetEntityCoords(cache.ped)
    local pos = findSpawnPoint(zone, from, viaBait and H.bait.distance or H.spawnDistance)
    if not pos then return end
    local okModel, model = pcall(lib.requestModel, res.model)
    if not okModel or not model then return end -- en feilet modell skal ikke drepe spawn-løkka
    local ped = CreatePed(28, model, pos.x, pos.y, pos.z, math.random(0, 359) + 0.0, true, true)
    SetModelAsNoLongerNeeded(model)
    if not ped or ped == 0 then return end
    SetEntityAsMissionEntity(ped, true, true)
    local netId = NetworkGetNetworkIdFromEntity(ped)
    -- entiteten når serveren et lite øyeblikk etter at den er laget, så prøv på nytt til serveren kjenner den
    local registered = false
    for _ = 1, 10 do
        local ok, why = lib.callback.await('shift_friluft:registerAnimal', false, res.token, netId)
        if ok then registered = true break end
        if why ~= 'retry' then break end
        Wait(300)
    end
    if not registered then
        if DoesEntityExist(ped) then DeleteEntity(ped) end
        return
    end
    myAnimals[ped] = true
    if baitPos then
        TaskGoStraightToCoord(ped, baitPos.x, baitPos.y, baitPos.z, 1.0, 60000, 0.0, 0.5)
    elseif res.hostile then
        TaskCombatPed(ped, cache.ped, 0, 16)
    else
        TaskWanderStandard(ped, 10.0, 10)
    end
end

-- Sonesjekk og vanlig spawning.
CreateThread(function()
    local blips = zoneBlips
    for _, z in ipairs(H.zones) do
        local b = AddBlipForCoord(z.blip.x, z.blip.y, z.blip.z)
        SetBlipSprite(b, 141) -- hjort
        SetBlipColour(b, 25)
        SetBlipScale(b, 0.8)
        SetBlipAsShortRange(b, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentSubstringPlayerName(('Jaktsone: %s'):format(z.name))
        EndTextCommandSetBlipName(b)
        blips[#blips + 1] = b
    end
    local nextTry = 0
    while true do
        local idx, zone = currentZone()
        if (idx ~= nil) ~= inZone then
            inZone = idx ~= nil
            FriluftNotify(inZone and ('Du er i jaktsonen %s.'):format(zone.name) or 'Du har forlatt jaktsonen.', 'inform')
        end
        for ped in pairs(myAnimals) do
            if not DoesEntityExist(ped) then myAnimals[ped] = nil end
        end
        if inZone and GetGameTimer() >= nextTry and not IsPedInAnyVehicle(cache.ped, false) then
            nextTry = GetGameTimer() + 10000
            spawnAnimal(false)
        end
        Wait(2000)
    end
end)

-- Jaktrifla kan bare avfyres i jaktsonene.
lib.onCache('weapon', function(weapon)
    if weapon ~= rifleHash then return end
    CreateThread(function()
        local warned = false
        while cache.weapon == rifleHash do
            if not inZone then
                DisablePlayerFiring(cache.playerId, true)
                if not warned and IsDisabledControlJustPressed(0, 24) then
                    warned = true
                    FriluftNotify('Jaktrifla kan bare brukes inne i en jaktsone.', 'error')
                end
                Wait(0)
            else
                warned = false
                Wait(250)
            end
        end
    end)
end)

-- Åte: legges på bakken og lokker et dyr (oftere de store) bort til seg.
exports('useBait', function(data, slot)
    if not inZone then return FriluftNotify('Åte virker bare inne i en jaktsone.', 'error') end
    if not lib.progressBar({
        duration = 4000,
        label = 'Legger ut åte',
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = { dict = 'amb@medic@standing@kneel@base', clip = 'base' },
    }) then return end
    local ok, err = lib.callback.await('shift_friluft:useBait', false)
    if not ok then
        return FriluftNotify(err == 'wait' and 'Vent litt før du legger ut mer åte.' or 'Du kan ikke legge ut åte her.', 'error')
    end
    local pos = GetOffsetFromEntityInWorldCoords(cache.ped, 0.0, 0.8, 0.0)
    local model = lib.requestModel('prop_feed_sack_01')
    local obj = CreateObject(model, pos.x, pos.y, pos.z, false, false, false)
    SetModelAsNoLongerNeeded(model)
    PlaceObjectOnGroundProperly(obj)
    FreezeEntityPosition(obj, true)
    FriluftNotify('Åten er lagt ut. Hold deg i ro et stykke unna.', 'success')
    baitObjects[obj] = true
    SetTimeout(math.random(15, 30) * 1000, function()
        if DoesEntityExist(obj) then spawnAnimal(true, GetEntityCoords(obj)) end
    end)
    SetTimeout(120000, function()
        baitObjects[obj] = nil
        if DoesEntityExist(obj) then DeleteEntity(obj) end
    end)
end)

-- Flåing
local harvestErrors = {
    unknown = 'Dette dyret kan ikke flås.',
    license = 'Du må ha jaktkort for å flå dyr.',
    knife = 'Du trenger en kniv.',
    gone = 'Dyret er borte.',
    far = 'Du står for langt unna.',
    alive = 'Dyret lever fortsatt.',
    busy = 'Noen andre flår allerede dette dyret.',
    ruined = 'Dyret er for skadet til å gi noe.',
    early = 'Du flår for fort. Vent til du er ferdig.',
    full = 'Du har ikke plass til byttet.',
}

local function harvest(entity)
    local netId = NetworkGetNetworkIdFromEntity(entity)
    if not lib.callback.await('shift_friluft:startHarvest', false, netId) then
        return FriluftNotify(harvestErrors.busy, 'error')
    end
    TaskTurnPedToFaceEntity(cache.ped, entity, 800)
    Wait(800)
    if not lib.progressBar({
        duration = H.harvestMs,
        label = 'Flår dyret',
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = { dict = 'amb@medic@standing@kneel@base', clip = 'base' },
        prop = { model = 'prop_w_me_knife_01', bone = 57005, pos = vec3(0.13, 0.03, -0.01), rot = vec3(-80.0, 0.0, 0.0) },
    }) then return end
    local ok, res = lib.callback.await('shift_friluft:harvest', false, netId)
    if ok then
        FriluftNotify(('Du fikk %s.'):format(FriluftLootText(res)), 'success')
    else
        FriluftNotify(harvestErrors[res] or 'Noe gikk galt.', 'error')
    end
end

local models = {}
for _, def in ipairs(H.animals) do models[#models + 1] = def.model end
exports.ox_target:addModel(models, {
    {
        name = 'shift_friluft_flaa',
        icon = 'fa-solid fa-paw',
        label = 'Flå dyret',
        distance = 2.0,
        canInteract = function(entity) return IsEntityDead(entity) end,
        onSelect = function(data) harvest(data.entity) end,
    },
})

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for ped in pairs(myAnimals) do if DoesEntityExist(ped) then DeleteEntity(ped) end end
    for obj in pairs(baitObjects) do if DoesEntityExist(obj) then DeleteEntity(obj) end end
    for _, b in ipairs(zoneBlips) do RemoveBlip(b) end
end)
