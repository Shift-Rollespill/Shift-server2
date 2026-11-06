local drops = {}            -- [id] = { zone, state, opened, creating, stash, begun = { [src] = ms }, informed = { [src] = true } }
local nextId = 0
local lastGlobal = 0
local lastPlayer = {}       -- [citizenid] = tid

local function now() return os.time() end

local function policeCount()
    return exports.qbx_core:GetDutyCountType('leo') or 0
end

local function distTo(src, coords)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return math.huge end
    return #(GetEntityCoords(ped) - coords)
end

-- Det klientene faar vite om en drop. Stash-id sendes aldri ut her, kun til den som faktisk aapner kassen.
local function publicDrop(id)
    local d = drops[id]
    return { id = id, zone = d.zone, state = d.state, opened = d.opened, heading = d.heading }
end

local function startDrop(zoneIdx)
    nextId = nextId + 1
    local id = nextId
    drops[id] = {
        zone = zoneIdx, state = 'inbound', opened = false, creating = false, begun = {},
        -- tilfeldig suffiks: stash-id'en kan ikke gjettes av en klient som ikke har aapnet kassen
        stash = ('airdrop_%d_%d_%d_%d'):format(id, now(), math.random(100000, 999999999), math.random(100000, 999999999)),
        heading = math.random() * 360.0, informed = {},
    }
    lastGlobal = now()

    -- Bare spillere innenfor synsavstand faar koordinatene (flyet vises der). Andre faar dem naar de kommer naer
    -- (pushNearby under), slik at ikke alle klienter kjenner den noyaktige posisjonen til alle drops.
    local coords = Config.zones[zoneIdx].coords
    for _, p in ipairs(GetPlayers()) do
        local src = tonumber(p)
        if src and distTo(src, coords) <= Config.viewDistance then
            drops[id].informed[src] = true
            TriggerClientEvent('shift_airdrop:drop', src, publicDrop(id), coords)
        end
    end

    SetTimeout(Config.landAfter * 1000, function()
        local d = drops[id]
        if not d then return end
        d.state = 'landed'
        TriggerClientEvent('shift_airdrop:landed', -1, id)
    end)

    SetTimeout((Config.landAfter + Config.crateLifetime) * 1000, function()
        local d = drops[id]
        if not d then return end
        pcall(function() exports.ox_inventory:ClearInventory(d.stash) end)
        drops[id] = nil
        TriggerClientEvent('shift_airdrop:remove', -1, id)
    end)
    return id
end

lib.callback.register('shift_airdrop:call', function(src, slot)
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return false, 'Ingen karakter.' end

    local item = type(slot) == 'number' and exports.ox_inventory:GetSlot(src, slot)
    if not item or item.name ~= 'burner_phone' then return false, 'Fant ikke telefonen.' end

    local cid = player.PlayerData.citizenid
    if policeCount() < Config.minPolice then
        return false, 'Linjen er stille. Ingen svarer akkurat na.'
    end
    if now() - lastGlobal < Config.globalCooldown then
        return false, 'Noen andre har nettopp bestilt. Prov igjen senere.'
    end
    if lastPlayer[cid] and now() - lastPlayer[cid] < Config.playerCooldown then
        return false, 'Du har nettopp ringt. Vent litt.'
    end

    -- bruk opp ett bruk
    local uses = ((item.metadata and item.metadata.uses) or Config.burnerUses) - 1
    if uses <= 0 then
        exports.ox_inventory:RemoveItem(src, 'burner_phone', 1, nil, slot)
    else
        local md = item.metadata or {}
        md.uses = uses
        md.description = ('Brukes %d ganger til.'):format(uses)
        exports.ox_inventory:SetMetadata(src, slot, md)
    end

    lastPlayer[cid] = now()
    local zoneIdx = math.random(#Config.zones)
    local id = startDrop(zoneIdx)
    print(('[shift_airdrop] %s (%s) bestilte drop #%d i sone %d'):format(GetPlayerName(src), cid, id, zoneIdx))

    -- tilnaermet sirkel til den som ringte
    local c = Config.zones[zoneIdx].coords
    local a, r = math.random() * 6.2831, math.random() * Config.callerRadius * 0.6
    return true, nil, { x = c.x + math.cos(a) * r, y = c.y + math.sin(a) * r, radius = Config.callerRadius, seconds = Config.callerBlipSeconds, id = id }
end)

-- Kassen ligger i sonens x/y. z i config er et anslag, saa avstanden maales i planet.
local function nearCrate(src, d)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return false end
    local p, c = GetEntityCoords(ped), Config.zones[d.zone].coords
    local dx, dy = p.x - c.x, p.y - c.y
    return dx * dx + dy * dy <= Config.interactRange * Config.interactRange and math.abs(p.z - c.z) <= 60.0
end

-- Klienten melder at den starter a bryte kassen; serveren husker tidspunktet slik at progressen ikke kan hoppes over
lib.callback.register('shift_airdrop:begin', function(src, id)
    local d = drops[id]
    if not d or d.state ~= 'landed' or d.opened or not nearCrate(src, d) then return false end
    d.begun[src] = GetGameTimer()
    return true
end)

lib.callback.register('shift_airdrop:open', function(src, id)
    local d = drops[id]
    if not d or d.state ~= 'landed' or not nearCrate(src, d) then return false end

    if not d.opened then
        local started = d.begun[src]
        if not started or GetGameTimer() - started < Config.openTime - 4000 then return false end
        if d.creating then return false end
        d.creating = true
        -- fyll kassen i en pcall: en feil midt i skal ikke laase kassen for alltid eller gi dobbelt innhold
        local ok, filled = pcall(function()
            exports.ox_inventory:RegisterStash(d.stash, 'Airdrop-kasse', 10, 100000)
            local w = Config.loot.weapons[math.random(#Config.loot.weapons)]
            if not exports.ox_inventory:AddItem(d.stash, w, 1) then return false end
            if not exports.ox_inventory:AddItem(d.stash, Config.loot.ammo.name, Config.loot.ammo.count) then return false end
            if math.random(100) <= Config.loot.blueprint.chance then
                exports.ox_inventory:AddItem(d.stash, Config.loot.blueprint.name, 1)
            end
            return true
        end)
        d.creating = false
        if not ok or not filled then
            print(('[shift_airdrop] drop #%d: kunne ikke fylle kassen (%s)'):format(id, tostring(filled)))
            pcall(function() exports.ox_inventory:ClearInventory(d.stash) end)
            return false
        end
        d.opened = true
        d.begun = {}
        print(('[shift_airdrop] drop #%d brutt opp av %s'):format(id, GetPlayerName(src)))
        TriggerClientEvent('shift_airdrop:opened', -1, id)
    end
    return true, d.stash
end)

-- Bare drops i naerheten (innlogging / ressursstart). Resten kommer via pushNearby.
lib.callback.register('shift_airdrop:sync', function(src)
    local out = {}
    for id, d in pairs(drops) do
        local coords = Config.zones[d.zone].coords
        if distTo(src, coords) <= Config.revealDistance then
            d.informed[src] = true
            local info = publicDrop(id)
            info.coords = coords
            out[#out + 1] = info
        end
    end
    return out
end)

-- Spillere som kommer naer en drop etter at den ble bestilt faar vite om den foerst naa.
CreateThread(function()
    while true do
        Wait(8000)
        if next(drops) then
            for _, p in ipairs(GetPlayers()) do
                local src = tonumber(p)
                if src then
                    for id, d in pairs(drops) do
                        if not d.informed[src] then
                            local coords = Config.zones[d.zone].coords
                            if distTo(src, coords) <= Config.revealDistance then
                                d.informed[src] = true
                                TriggerClientEvent('shift_airdrop:known', src, publicDrop(id), coords)
                            end
                        end
                    end
                end
            end
        end
    end
end)

AddEventHandler('playerDropped', function()
    local src = source
    for _, d in pairs(drops) do d.begun[src] = nil d.informed[src] = nil end
end)

-- Ressursstopp: ikke la vaapen ligge igjen i kasser som ingen lenger kan nå
AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    for _, d in pairs(drops) do
        if d.opened then pcall(function() exports.ox_inventory:ClearInventory(d.stash) end) end
    end
end)

-- Admin: /airdrop <sone> tvinger frem et drop, /airdroptp <sone> teleporterer
lib.addCommand('airdrop', { help = 'Tving frem airdrop', params = { { name = 'sone', type = 'number', optional = true } }, restricted = 'group.admin' }, function(src, args)
    local idx = args.sone or math.random(#Config.zones)
    if not Config.zones[idx] then return end
    startDrop(idx)
end)

lib.addCommand('airdroptp', { help = 'Teleporter til airdrop-sone', params = { { name = 'sone', type = 'number' } }, restricted = 'group.admin' }, function(src, args)
    local z = Config.zones[args.sone]
    if not z then return end
    SetEntityCoords(GetPlayerPed(src), z.coords.x, z.coords.y, z.coords.z + 1.0)
end)
