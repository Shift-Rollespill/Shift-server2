-- Shift friluft, server. Serveren eier alt som gir penger eller items:
--   salg til jakthandleren, jaktkort, dyr (registrert ved spawn, sjekket ved flåing),
--   detektorfunn (serveren bestemmer hvor neste funn ligger) og dykkekister (aktivt felt).
local function player(src) return exports.qbx_core:GetPlayer(src) end

local function pedCoords(src)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return nil end
    return GetEntityCoords(ped)
end

local function near(src, coords, range)
    local pos = pedCoords(src)
    return pos ~= nil and #(pos - vec3(coords.x, coords.y, coords.z)) <= range
end

local function near2d(src, coords, range)
    local pos = pedCoords(src)
    if not pos then return false end
    local dx, dy = pos.x - coords.x, pos.y - coords.y
    return dx * dx + dy * dy <= range * range
end

local zoneAt = FriluftZoneAt

local function count(src, item) return exports.ox_inventory:Search(src, 'count', item) or 0 end

local function hasAny(src, items)
    for _, item in ipairs(items) do if count(src, item) > 0 then return true end end
    return false
end

-- Vektet trekning: list = { { navn, vekt, min, max }, ... } eller { { weight = n, ... } }
local function pick(list, weightOf)
    local total = 0
    for _, e in ipairs(list) do total = total + weightOf(e) end
    local roll = math.random() * total
    for _, e in ipairs(list) do
        roll = roll - weightOf(e)
        if roll <= 0 then return e end
    end
    return list[#list]
end

local function rollItem(entry) return entry[1], math.random(entry[3], entry[4]) end

local function give(src, item, amount)
    if not exports.ox_inventory:CanCarryItem(src, item, amount) then return false end
    return exports.ox_inventory:AddItem(src, item, amount) and true or false
end

local function hasLicense(src)
    local p = player(src)
    local licences = p and p.PlayerData.metadata and p.PlayerData.metadata.licences
    return licences ~= nil and licences[Config.License.name] == true
end

---------------------------------------------------------------------------------------------------
-- Jakthandleren
---------------------------------------------------------------------------------------------------

local function atSeller(src, store)
    local loc = Config.Seller.locations[tonumber(store) or -1]
    return loc ~= nil and near(src, loc, Config.Seller.range)
end

lib.callback.register('shift_friluft:sellList', function(src, store)
    if not atSeller(src, store) then return nil end
    local out = {}
    for item, price in pairs(Config.SellPrices) do
        local n = count(src, item)
        if n > 0 then out[#out + 1] = { item = item, count = n, price = price } end
    end
    table.sort(out, function(a, b) return a.price * a.count > b.price * b.count end)
    return { items = out, license = hasLicense(src), licensePrice = Config.License.price }
end)

local function sellOne(src, item, amount)
    local price = Config.SellPrices[item]
    if not price then return 0 end
    local have = count(src, item)
    if amount == nil then amount = have -- «selg alt» av denne varen
    else
        amount = tonumber(amount)
        -- ikke-tall, NaN, uendelig og negative fra klienten avvises; brøker rundes ned
        if amount == nil or amount ~= amount or amount == math.huge or amount == -math.huge then return 0 end
    end
    amount = math.min(math.floor(amount), have)
    if amount < 1 then return 0 end
    if not exports.ox_inventory:RemoveItem(src, item, amount) then return 0 end
    local sum = amount * price
    exports.qbx_core:AddMoney(src, 'cash', sum, ('jaktia-salg %dx %s'):format(amount, item))
    return sum
end

lib.callback.register('shift_friluft:sell', function(src, store, item, amount)
    if not atSeller(src, store) then return false, 'far' end
    if type(item) ~= 'string' or not Config.SellPrices[item] then return false, 'item' end
    local sum = sellOne(src, item, amount)
    if sum <= 0 then return false, 'none' end
    return true, sum
end)

lib.callback.register('shift_friluft:sellAll', function(src, store)
    if not atSeller(src, store) then return false, 'far' end
    local total = 0
    for item in pairs(Config.SellPrices) do total = total + sellOne(src, item) end
    if total <= 0 then return false, 'none' end
    return true, total
end)

lib.callback.register('shift_friluft:buyLicense', function(src, store)
    if not atSeller(src, store) then return false, 'far' end
    local p = player(src)
    if not p then return false, 'error' end
    if hasLicense(src) and count(src, Config.License.item) > 0 then return false, 'have' end
    if not exports.ox_inventory:CanCarryItem(src, Config.License.item, 1) then return false, 'full' end
    local paid = exports.qbx_core:RemoveMoney(src, 'cash', Config.License.price, 'jaktkort')
        or exports.qbx_core:RemoveMoney(src, 'bank', Config.License.price, 'jaktkort')
    if not paid then return false, 'money' end
    local licences = p.PlayerData.metadata.licences or {}
    licences[Config.License.name] = true
    p.Functions.SetMetaData('licences', licences)
    local info = p.PlayerData.charinfo or {}
    exports.ox_inventory:AddItem(src, Config.License.item, 1, {
        description = ('Innehaver: %s %s'):format(info.firstname or '', info.lastname or ''),
        citizenid = p.PlayerData.citizenid,
    })
    return true
end)

---------------------------------------------------------------------------------------------------
-- Jakt
---------------------------------------------------------------------------------------------------
local H = Config.Hunting
local animals = {}   -- [netId] = { owner, def, at }
local hunters = {}   -- [src] = { nextSpawn, bait, nextBait, pending = { token, def } }
FriluftAnimals = animals -- testene leser denne

local animalByModel = {}
for _, def in ipairs(H.animals) do animalByModel[joaat(def.model)] = def end
local killWeapons = {}
for _, w in ipairs(H.killWeapons) do killWeapons[joaat(w)] = true end

local function hunter(src)
    hunters[src] = hunters[src] or { nextSpawn = 0, nextBait = 0 }
    return hunters[src]
end

local function aliveCount(src)
    local n = 0
    for _, a in pairs(animals) do if a.owner == src then n = n + 1 end end
    return n
end

local function deleteAnimal(netId)
    local ent = NetworkGetEntityFromNetworkId(netId)
    if ent and ent ~= 0 and DoesEntityExist(ent) then DeleteEntity(ent) end
    animals[netId] = nil
end

-- Klienten spør om et dyr; serveren velger art og gir et engangstegn som må brukes ved registrering.
lib.callback.register('shift_friluft:requestAnimal', function(src, viaBait)
    local zone = zoneAt(H.zones, pedCoords(src))
    if not zone then return nil end
    local h, now = hunter(src), os.time()
    if aliveCount(src) >= H.maxAlive then return nil end
    local bait = viaBait and h.bait and h.bait > now
    if not bait and now < h.nextSpawn then return nil end
    local def = pick(H.animals, function(d) return (bait and d.big) and d.chance * 2 or d.chance end)
    local token = math.random(100000, 999999)
    h.pending = { token = token, def = def, at = now }
    h.nextSpawn = now + H.spawnSeconds
    if bait then h.bait = nil end
    return { token = token, model = def.model, hostile = def.hostile == true, bait = bait == true }
end)

-- Klienten lager dyret lokalt og melder netId. Entiteten er ikke alltid kommet til serveren ved første forsøk,
-- så tegnet brukes først opp når registreringen lykkes (maks 10 forsøk innen 30 sek).
lib.callback.register('shift_friluft:registerAnimal', function(src, token, netId)
    local h = hunters[src]
    local pending = h and h.pending
    if not pending or pending.token ~= token or os.time() - pending.at > 30 then return false end
    pending.tries = (pending.tries or 0) + 1
    if pending.tries > 10 then h.pending = nil return false end
    netId = tonumber(netId)
    if not netId or netId ~= netId or netId < 1 or netId % 1 ~= 0 then h.pending = nil return false end
    if animals[netId] then h.pending = nil return false end -- et dyr kan bare registreres én gang
    local ent = NetworkGetEntityFromNetworkId(netId)
    if not ent or ent == 0 or not DoesEntityExist(ent) then return false, 'retry' end
    h.pending = nil
    if GetEntityModel(ent) ~= joaat(pending.def.model) then return false end
    -- dyret må ligge i en jaktsone og i nærheten av jegeren (ellers kan det spawnes hvor som helst)
    local pos = GetEntityCoords(ent)
    if not zoneAt(H.zones, pos) or not near(src, pos, H.registerRange) then return false end
    animals[netId] = { owner = src, def = pending.def, at = os.time() }
    return true
end)

lib.callback.register('shift_friluft:useBait', function(src)
    if not zoneAt(H.zones, pedCoords(src)) then return false, 'zone' end
    local h, now = hunter(src), os.time()
    if now < h.nextBait then return false, 'wait' end
    if not exports.ox_inventory:RemoveItem(src, H.bait.item, 1) then return false, 'item' end
    h.nextBait = now + H.bait.cooldown
    h.bait = now + 120
    return true
end)

lib.callback.register('shift_friluft:harvest', function(src, netId)
    netId = tonumber(netId)
    local a = netId and animals[netId]
    if not a then return false, 'unknown' end
    if not hasLicense(src) then return false, 'license' end
    if not hasAny(src, H.knives) then return false, 'knife' end
    local ent = NetworkGetEntityFromNetworkId(netId)
    if not ent or ent == 0 or not DoesEntityExist(ent) then animals[netId] = nil return false, 'gone' end
    local pos = GetEntityCoords(ent)
    if not near(src, pos, H.harvestRange) then return false, 'far' end
    local cause = GetPedCauseOfDeath(ent)
    if GetEntityHealth(ent) > 0 and (cause or 0) == 0 then return false, 'alive' end
    local now = os.time()
    if a.busy and a.busy ~= src and now - (a.busyAt or 0) < 20 then return false, 'busy' end
    -- progressbaren (harvestMs) kjøres hos klienten; serveren krever at startHarvest kom minst så lenge før
    if a.busy ~= src or now - (a.busyAt or 0) < math.floor(H.harvestMs / 1000) - 2 then return false, 'early' end
    local ruined = cause and cause ~= 0 and not killWeapons[cause]
    local got = {}
    if not ruined then
        -- trekk først og sjekk plass: er sekken full beholdes dyret så spilleren kan prøve igjen
        local rolled = {}
        for _, l in ipairs(a.def.loot) do rolled[#rolled + 1] = { item = l[1], count = math.random(l[2], l[3]) } end
        for _, r in ipairs(rolled) do
            if not exports.ox_inventory:CanCarryItem(src, r.item, r.count) then return false, 'full' end
        end
        deleteAnimal(netId)
        for _, r in ipairs(rolled) do
            if exports.ox_inventory:AddItem(src, r.item, r.count) then got[#got + 1] = { item = r.item, count = r.count } end
        end
        return true, got
    end
    deleteAnimal(netId)
    return false, 'ruined'
end)

-- Hindre at noen andre flår samtidig (klienten kaller dette før progressbaren).
lib.callback.register('shift_friluft:startHarvest', function(src, netId)
    local a = animals[tonumber(netId) or -1]
    if not a then return false end
    if a.busy and a.busy ~= src and os.time() - (a.busyAt or 0) < 20 then return false end
    a.busy, a.busyAt = src, os.time()
    return true
end)

-- Jaktrifla gjør ingen skade utenfor jaktsonene (klienten stopper også avfyring).
local rifleHash = joaat(H.rifle)
AddEventHandler('weaponDamageEvent', function(sender, data)
    if data and data.weaponType == rifleHash and not zoneAt(H.zones, pedCoords(sender)) then
        CancelEvent()
    end
end)

---------------------------------------------------------------------------------------------------
-- Metalldetektor
---------------------------------------------------------------------------------------------------
local D = Config.Detector
local detectors = {} -- [src] = { target = vec3, beach, nextDig, rerolls = { t... } }
FriluftDetectors = detectors

local function newTarget(src, beachIdx)
    local beach = D.beaches[beachIdx]
    local pos = pedCoords(src)
    for _ = 1, 12 do
        local ang = math.random() * math.pi * 2
        local dist = D.targetDistance[1] + math.random() * (D.targetDistance[2] - D.targetDistance[1])
        local x, y = pos.x + math.cos(ang) * dist, pos.y + math.sin(ang) * dist
        if FriluftInZone(beach.zone, x, y) then return vec3(x, y, pos.z) end
    end
    return nil
end

-- reroll = true når klienten fant ut at forrige punkt ikke var sand.
lib.callback.register('shift_friluft:detectorTarget', function(src, reroll)
    local beachIdx = zoneAt(D.beaches, pedCoords(src))
    if not beachIdx then return nil end
    if count(src, D.weapon) < 1 then return nil end
    local d = detectors[src] or { nextDig = 0, rerolls = {} }
    detectors[src] = d
    if d.target and not reroll then return d.target end
    if reroll then
        local now, recent = os.time(), {}
        for _, t in ipairs(d.rerolls) do if now - t < 60 then recent[#recent + 1] = t end end
        if #recent >= D.maxRerollsPerMinute then d.rerolls = recent return nil end
        recent[#recent + 1] = now
        d.rerolls = recent
    end
    d.target, d.beach = newTarget(src, beachIdx), beachIdx
    return d.target
end)

lib.callback.register('shift_friluft:dig', function(src)
    local d = detectors[src]
    if not d or not d.target then return false, 'none' end
    if not near2d(src, d.target, D.digRange) then return false, 'far' end
    if count(src, D.spade) < 1 then return false, 'spade' end
    local now = os.time()
    if now < d.nextDig then return false, 'wait' end
    local group = pick(D.loot, function(g) return g.weight end)
    local item, n = rollItem(pick(group.items, function(e) return e[2] end))
    -- full sekk: funnet ligger igjen, verken ventetid eller punkt brukes opp
    if not exports.ox_inventory:CanCarryItem(src, item, n) then return false, 'full' end
    d.nextDig = now + D.minSecondsBetweenDigs
    d.target = nil
    if not give(src, item, n) then return false, 'full' end
    return true, { item = item, count = n }
end)

---------------------------------------------------------------------------------------------------
-- Dykking
---------------------------------------------------------------------------------------------------
local V = Config.Diving
local dive = { site = 0, opened = {}, rotateAt = 0, emptyAt = nil }
FriluftDive = dive

local function diveView() return { site = dive.site, opened = dive.opened } end

local function rotate()
    local n = #V.sites
    local nextSite = math.random(1, n)
    if n > 1 then
        while nextSite == dive.site do nextSite = math.random(1, n) end
    end
    dive.site, dive.opened, dive.emptyAt = nextSite, {}, nil
    dive.rotateAt = os.time() + V.rotateMinutes * 60
    TriggerClientEvent('shift_friluft:diveSite', -1, diveView())
end

function FriluftDiveTick()
    local now = os.time()
    if dive.site == 0 or now >= dive.rotateAt or (dive.emptyAt and now >= dive.emptyAt) then rotate() end
end

lib.callback.register('shift_friluft:diveState', function() return diveView() end)

lib.callback.register('shift_friluft:openChest', function(src, siteIdx, chestIdx)
    siteIdx, chestIdx = tonumber(siteIdx), tonumber(chestIdx)
    if siteIdx ~= dive.site then return false, 'moved' end
    local chest = V.sites[siteIdx].chests[chestIdx or -1]
    if not chest then return false, 'error' end
    if dive.opened[chestIdx] then return false, 'opened' end
    if not near(src, chest, V.openRange) then return false, 'far' end
    if count(src, V.crowbar) < 1 then return false, 'crowbar' end
    -- trekk først og sjekk plass: er sekken full forblir kisten lukket
    local rolled = {}
    for _ = 1, V.rolls do
        local item, n = rollItem(pick(V.loot, function(e) return e[2] end))
        if exports.ox_inventory:CanCarryItem(src, item, n) then rolled[#rolled + 1] = { item, n } end
    end
    if #rolled == 0 then return false, 'full' end
    dive.opened[chestIdx] = true
    local got = {}
    for _, r in ipairs(rolled) do
        if exports.ox_inventory:AddItem(src, r[1], r[2]) then got[#got + 1] = { item = r[1], count = r[2] } end
    end
    local all = true
    for i in ipairs(V.sites[siteIdx].chests) do if not dive.opened[i] then all = false break end end
    if all then dive.emptyAt = os.time() + V.emptyRotateMinutes * 60 end
    TriggerClientEvent('shift_friluft:diveSite', -1, diveView())
    return true, got
end)

---------------------------------------------------------------------------------------------------
-- Fiske: serveren bestemmer når det napper og hvilken fisk det er, klienten kjører sveivespillet.
---------------------------------------------------------------------------------------------------
local FI = Config.Fishing
local fishers = {} -- [src] = { cast = { at, biteAt, bait, water }, hooked = { fish, at, kg, cm } }
FriluftFishers = fishers

local function waterAt(pos)
    if FriluftInZone('FERSKVANN', pos.x, pos.y) then return 'fersk' end
    if FriluftInZone('HAVET', pos.x, pos.y) then return 'hav' end
    return 'salt'
end

local function rollFish(water, boost)
    local rarity = pick(FI.rarities, function(r) return math.max(0.1, r.weight + r.boost * boost) end).id
    local pool = {}
    for _, f in ipairs(FI.fish) do if f.water == water and f.rarity == rarity then pool[#pool + 1] = f end end
    if #pool == 0 then
        for _, f in ipairs(FI.fish) do if f.water == water then pool[#pool + 1] = f end end
    end
    return pool[math.random(1, #pool)]
end

local function between(range) return range[1] + math.random() * (range[2] - range[1]) end

-- bait = nil | 'mark' | 'sluk'
lib.callback.register('shift_friluft:fishCast', function(src, bait)
    if count(src, FI.rod) < 1 then return false, 'rod' end
    local pos = pedCoords(src)
    if not pos then return false, 'error' end
    if bait ~= nil and type(bait) ~= 'string' then return false, 'bait' end
    local b = bait and FI.baits[bait]
    if bait and (not b or count(src, b.item) < 1) then return false, 'bait' end
    local f = fishers[src] or {}
    fishers[src] = f
    local now = os.time()
    -- en gammel fisk på kroken (klienten døde midt i sveivingen) skal ikke låse stanga for alltid
    if f.hooked and now - f.hooked.at > FI.maxReelSeconds then f.hooked = nil end
    if f.hooked then return false, 'busy' end
    local delay = math.floor(between(b and b.bite or FI.noBaitBite) + 0.5)
    f.cast = { at = now, biteAt = now + delay, bait = b and bait or nil, water = waterAt(pos) }
    return true, delay
end)

lib.callback.register('shift_friluft:fishBite', function(src)
    local f = fishers[src]
    local cast = f and f.cast
    if not cast then return false, 'none' end
    if os.time() < cast.biteAt - 1 then return false, 'early' end
    local b = cast.bait and FI.baits[cast.bait]
    local fish = rollFish(cast.water, b and b.rarityBoost or 0)
    -- full sekk: ingen napp, kastet og agnet beholdes
    if not exports.ox_inventory:CanCarryItem(src, fish.item, 1) then return false, 'full' end
    if b and b.consume then
        if not exports.ox_inventory:RemoveItem(src, b.item, 1) then
            cast.bait, b = nil, nil
            fish = rollFish(cast.water, 0)
        end
    end
    f.cast = nil
    f.hooked = { fish = fish, at = os.time(), bait = b and cast.bait or nil,
        kg = math.floor(between(fish.kg) * 100 + 0.5) / 100, cm = math.floor(between(fish.cm) + 0.5) }
    return true, { strength = fish.strength }
end)

lib.callback.register('shift_friluft:fishLand', function(src)
    local f = fishers[src]
    local h = f and f.hooked
    if not h then return false, 'none' end
    local took = os.time() - h.at
    if took < FI.minReelSeconds + h.fish.strength * FI.reelSecondsPerStrength then return false, 'fast' end
    f.hooked = nil
    if took > FI.maxReelSeconds then return false, 'slow' end
    if not give(src, h.fish.item, 1) then return false, 'full' end
    return true, { item = h.fish.item, label = h.fish.label, kg = h.kg, cm = h.cm, rarity = h.fish.rarity }
end)

-- reason = 'snap' (snøret røk), 'escape' (fisken slapp) eller 'cancel'
lib.callback.register('shift_friluft:fishLost', function(src, reason)
    local f = fishers[src]
    if not f then return false end
    local lostBait = false
    if f.hooked and reason == 'snap' and f.hooked.bait then
        local b = FI.baits[f.hooked.bait]
        if b.lose and math.random() < b.lose and exports.ox_inventory:RemoveItem(src, b.item, 1) then lostBait = true end
    end
    f.cast, f.hooked = nil, nil
    return true, lostBait
end)

---------------------------------------------------------------------------------------------------
-- Opprydding og tidtaker
---------------------------------------------------------------------------------------------------
function FriluftCleanup()
    local now = os.time()
    for netId, a in pairs(animals) do
        if now - a.at > H.animalLifetime then deleteAnimal(netId) end
    end
end

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    for netId in pairs(animals) do deleteAnimal(netId) end
end)

AddEventHandler('playerDropped', function()
    local src = source
    for netId, a in pairs(animals) do if a.owner == src then deleteAnimal(netId) end end
    hunters[src], detectors[src], fishers[src] = nil, nil, nil
end)

CreateThread(function()
    FriluftDiveTick()
    while true do
        Wait(30000)
        FriluftDiveTick()
        FriluftCleanup()
    end
end)
