-- Atferdstester for shift_friluft: salg i Jaktia, jaktkort, jakt, metalldetektor, dykking og fiske.
-- Spillere, entiteter, inventar, penger og tid ligger i minnet. Kjøres fra ressursmappen:
--   lua tests/server_test.lua
local checks = 0
local function check(v, msg) checks = checks + 1; assert(v, msg) end
local function eq(a, b, msg) check(a == b, (msg or '') .. ': ' .. tostring(a) .. ' ~= ' .. tostring(b)) end

local V = {}
V.__index = V
V.__sub = function(a, b) return setmetatable({ x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }, V) end
V.__add = function(a, b) return setmetatable({ x = a.x + b.x, y = a.y + b.y, z = a.z + b.z }, V) end
V.__len = function(a) return math.sqrt(a.x * a.x + a.y * a.y + a.z * a.z) end
function vec3(x, y, z) return setmetatable({ x = x, y = y, z = z or 0 }, V) end
function vec4(x, y, z, w) local v = vec3(x, y, z) v.w = w return v end

function joaat(s)
    local h = 0
    for c in s:lower():gmatch('.') do
        h = (h + c:byte()) & 0xffffffff
        h = (h + (h << 10)) & 0xffffffff
        h = h ~ (h >> 6)
    end
    h = (h + (h << 3)) & 0xffffffff
    h = h ~ (h >> 11)
    h = (h + (h << 15)) & 0xffffffff
    if h >= 0x80000000 then h = h - 0x100000000 end
    return h
end

local now = 1800000000
local realTime = os.time
os.time = function(t) if t then return realTime(t) end return now end
local function advance(sec) now = now + sec end
function Wait() coroutine.yield() end
function CreateThread(fn) local co = coroutine.create(fn) assert(coroutine.resume(co)) end
math.randomseed(42)

-- spillere og entiteter
local players, entities, nextEnt = {}, {}, 1000
local function addPlayer(src, pos, cash, bank)
    players[src] = { pos = pos, money = { cash = cash or 0, bank = bank or 0 }, metadata = { licences = {} }, cid = 'CID' .. src }
end
local function moveTo(src, pos) players[src].pos = pos end
function GetPlayerPed(src) return players[src] and src or 0 end
function GetEntityCoords(e)
    if players[e] then return players[e].pos end
    return entities[e] and entities[e].pos
end
local function spawnEntity(model, pos)
    nextEnt = nextEnt + 1
    entities[nextEnt] = { model = joaat(model), pos = pos, health = 200, cause = 0 }
    return nextEnt -- netId == entity i testene
end
function NetworkGetEntityFromNetworkId(id) return entities[id] and id or 0 end
function DoesEntityExist(e) return entities[e] ~= nil end
function GetEntityModel(e) return entities[e].model end
function GetEntityHealth(e) return entities[e].health end
function GetPedCauseOfDeath(e) return entities[e].cause end
function DeleteEntity(e) entities[e] = nil end
function GetCurrentResourceName() return 'shift_friluft' end
local function kill(e, weapon) entities[e].health, entities[e].cause = 0, joaat(weapon) end

-- inventar og penger
local inv = {}
local function give(src, item, n) inv[src] = inv[src] or {} inv[src][item] = (inv[src][item] or 0) + (n or 1) end
local function count(src, item) return (inv[src] or {})[item] or 0 end
local carryFull = {}
exports = {
    ox_inventory = {
        Search = function(_, src, _, item) return count(src, item) end,
        RemoveItem = function(_, src, item, n) if count(src, item) < n then return false end inv[src][item] = inv[src][item] - n return true end,
        AddItem = function(_, src, item, n) give(src, item, n) return true end,
        CanCarryItem = function(_, src) return not carryFull[src] end,
    },
    qbx_core = {
        GetPlayer = function(_, src)
            local p = players[src]
            if not p then return nil end
            return {
                PlayerData = { citizenid = p.cid, metadata = p.metadata, charinfo = { firstname = 'Ola', lastname = 'Nordmann' } },
                Functions = { SetMetaData = function(key, val) p.metadata[key] = val end },
            }
        end,
        AddMoney = function(_, src, kind, n) players[src].money[kind] = players[src].money[kind] + n return true end,
        RemoveMoney = function(_, src, kind, n)
            if players[src].money[kind] < n then return false end
            players[src].money[kind] = players[src].money[kind] - n
            return true
        end,
    },
}

local events, handlers, callbacks = {}, {}, {}
local cancelled = false
function TriggerClientEvent(name, target, ...) events[#events + 1] = { name = name, target = target, args = { ... } } end
function AddEventHandler(name, fn) handlers[name] = fn end
function CancelEvent() cancelled = true end
lib = { callback = { register = function(name, fn) callbacks[name] = fn end } }

dofile('config.lua')
dofile('data/zones.lua')
dofile('shared/zones.lua')
dofile('server/main.lua')
local function cb(name, src, ...) return callbacks['shift_friluft:' .. name](src, ...) end

local function boxCenter(key, i)
    local b = FriluftZones[key][i or 1]
    return vec3((b[1] + b[3]) / 2, (b[2] + b[4]) / 2, 5.0)
end
local function biggestBoxCenter(key)
    local best, area = 1, 0
    for i, b in ipairs(FriluftZones[key]) do
        local a = (b[3] - b[1]) * (b[4] - b[2])
        if a > area then best, area = i, a end
    end
    return boxCenter(key, best)
end

-- ================================================================ kartsoner
for _, z in ipairs(Config.Hunting.zones) do check(FriluftZones[z.zone] and #FriluftZones[z.zone] > 0, 'jaktsone finnes: ' .. z.zone) end
for _, b in ipairs(Config.Detector.beaches) do check(FriluftZones[b.zone] and #FriluftZones[b.zone] > 0, 'strand finnes: ' .. b.zone) end
check(FriluftInZone('PALFOR', boxCenter('PALFOR').x, boxCenter('PALFOR').y), 'midt i Paleto-skogen er i sonen')
check(not FriluftInZone('PALFOR', 0, 0), 'Legion er ikke Paleto-skogen')
check(not FriluftInZone('BEACH', 215.0, -900.0), 'Legion er ikke strand')
eq(#Config.Seller.locations, 9, 'jakthandler i alle 9 Jaktia')

-- ================================================================ salg i Jaktia
local store = 1
local seller = Config.Seller.locations[store]
addPlayer(1, vec3(0, 0, 0), 1000, 0)
give(1, 'pels_hjort', 2)
give(1, 'strand_mynt', 3)
give(1, 'lockpick', 1) -- skal ikke kunne selges
eq(cb('sellList', 1, store), nil, 'liste langt unna gir nil')
local ok, err = cb('sell', 1, store, 'pels_hjort')
eq(err, 'far', 'salg langt unna avvises')
moveTo(1, vec3(seller.x + 1, seller.y, seller.z))
local list = cb('sellList', 1, store)
eq(#list.items, 2, 'bare salgbare items vises')
eq(list.items[1].item, 'pels_hjort', 'høyest totalverdi først (2 x 220 > 3 x 80)')
ok, err = cb('sell', 1, store, 'lockpick')
eq(err, 'item', 'lockpick kan ikke selges her')
ok, err = cb('sell', 1, store, 'pels_hjort')
check(ok, 'selger hjorteskinn')
eq(err, 440, 'betalt 2 x 220')
eq(count(1, 'pels_hjort'), 0, 'skinn fjernet')
eq(players[1].money.cash, 1440, 'kontanter lagt til')
ok, err = cb('sell', 1, store, 'pels_hjort')
eq(err, 'none', 'ingenting igjen å selge')
give(1, 'sjo_perle', 1)
ok, err = cb('sellAll', 1, store)
eq(err, 3 * 80 + 300, 'selg alt summerer')
eq(count(1, 'lockpick'), 1, 'selg alt rører ikke andre items')
ok, err = cb('sellAll', 1, store)
eq(err, 'none', 'selg alt uten noe å selge')

-- ================================================================ jaktkort
players[1].money.cash = 1000
ok, err = cb('buyLicense', 1, store)
eq(err, 'money', 'for lite penger til jaktkort')
players[1].money.bank = 5000
ok = cb('buyLicense', 1, store)
check(ok, 'jaktkort kjøpt med bank')
eq(players[1].money.bank, 2500, 'trukket fra banken')
check(players[1].metadata.licences.hunting == true, 'lisens satt i metadata')
eq(count(1, 'jaktkort'), 1, 'jaktkort-item gitt')
ok, err = cb('buyLicense', 1, store)
eq(err, 'have', 'kan ikke kjøpe to')
check(cb('sellList', 1, store).license, 'lista viser at man har jaktkort')

-- ================================================================ jakt
local forest = biggestBoxCenter('PALFOR')
addPlayer(2, vec3(215.0, -900.0, 30.0), 0, 0) -- Legion
eq(cb('requestAnimal', 2, false), nil, 'ingen dyr utenfor jaktsonene')
moveTo(2, forest)
local req = cb('requestAnimal', 2, false)
check(req and req.token and req.model, 'dyr i jaktsonen')
eq(cb('requestAnimal', 2, false), nil, 'må vente spawnSeconds før neste dyr')
local e = spawnEntity(req.model, forest + vec3(80, 0, 0))
eq(cb('registerAnimal', 2, req.token + 1, e), false, 'feil tegn avvises')
advance(Config.Hunting.spawnSeconds)
req = cb('requestAnimal', 2, false)
local wrong = spawnEntity(req.model == 'a_c_deer' and 'a_c_boar' or 'a_c_deer', forest)
eq(cb('registerAnimal', 2, req.token, wrong), false, 'feil modell avvises')
eq(cb('registerAnimal', 2, req.token, e), false, 'tegnet er brukt opp')

-- et ekte dyr fra start til slutt
advance(Config.Hunting.spawnSeconds)
req = cb('requestAnimal', 2, false)
local deer = spawnEntity(req.model, forest + vec3(2, 0, 0))
check(cb('registerAnimal', 2, req.token, deer), 'dyr registrert')
ok, err = cb('harvest', 2, deer)
eq(err, 'license', 'må ha jaktkort for å flå')
players[2].metadata.licences.hunting = true
ok, err = cb('harvest', 2, deer)
eq(err, 'knife', 'må ha kniv')
give(2, 'WEAPON_KNIFE', 1)
ok, err = cb('harvest', 2, deer)
eq(err, 'alive', 'kan ikke flå levende dyr')
kill(deer, 'WEAPON_PRECISIONRIFLE')
moveTo(2, forest + vec3(20, 0, 0))
ok, err = cb('harvest', 2, deer)
eq(err, 'far', 'må stå ved dyret')
moveTo(2, forest)
addPlayer(3, forest, 0, 0)
ok, err = cb('harvest', 2, deer)
eq(err, 'early', 'kan ikke flå uten at flåingen er startet (progressbaren kan ikke hoppes over)')
check(cb('startHarvest', 2, deer), 'spiller 2 begynner å flå')
eq(cb('startHarvest', 3, deer), false, 'spiller 3 kan ikke flå samtidig')
ok, err = cb('harvest', 2, deer)
eq(err, 'early', 'flåing før harvestMs har gått avvises')
advance(Config.Hunting.harvestMs / 1000)
ok, err = cb('harvest', 2, deer)
check(ok, 'flådd')
local def
for _, dd in ipairs(Config.Hunting.animals) do if dd.model == req.model then def = dd end end
for _, l in ipairs(def.loot) do check(count(2, l[1]) >= l[2], 'fikk ' .. l[1]) end
eq(DoesEntityExist(deer), false, 'kadaveret er borte')
ok, err = cb('harvest', 2, deer)
eq(err, 'unknown', 'kan ikke flå samme dyr to ganger')

-- påkjørt dyr gir ingenting
advance(Config.Hunting.spawnSeconds)
req = cb('requestAnimal', 2, false)
local roadkill = spawnEntity(req.model, forest)
cb('registerAnimal', 2, req.token, roadkill)
kill(roadkill, 'WEAPON_RUN_OVER_BY_CAR')
local before = count(2, 'viltkjott')
cb('startHarvest', 2, roadkill); advance(Config.Hunting.harvestMs / 1000)
ok, err = cb('harvest', 2, roadkill)
eq(err, 'ruined', 'påkjørt vilt er ødelagt')
eq(count(2, 'viltkjott'), before, 'ingen loot fra påkjørt vilt')

-- maks levende dyr
for _ = 1, Config.Hunting.maxAlive do
    advance(Config.Hunting.spawnSeconds)
    req = cb('requestAnimal', 2, false)
    check(req, 'kan spawne opp til maks')
    cb('registerAnimal', 2, req.token, spawnEntity(req.model, forest))
end
advance(Config.Hunting.spawnSeconds)
eq(cb('requestAnimal', 2, false), nil, 'maks antall dyr nådd')
advance(Config.Hunting.animalLifetime + 1)
FriluftCleanup()
local left = 0
for _, a in pairs(FriluftAnimals) do if a.owner == 2 then left = left + 1 end end
eq(left, 0, 'gamle dyr ryddes bort')

-- åte
ok, err = cb('useBait', 2)
eq(err, 'item', 'må ha åte')
give(2, 'jakt_aate', 2)
moveTo(2, vec3(215.0, -900.0, 30.0))
ok, err = cb('useBait', 2)
eq(err, 'zone', 'åte bare i jaktsonen')
moveTo(2, forest)
check(cb('useBait', 2), 'åte lagt ut')
eq(count(2, 'jakt_aate'), 1, 'åte brukt')
ok, err = cb('useBait', 2)
eq(err, 'wait', 'cooldown på åte')
check(cb('requestAnimal', 2, false), 'vanlig dyr')
local baited = cb('requestAnimal', 2, true)
check(baited and baited.bait, 'åte gir dyr selv om vanlig cooldown går')
eq(cb('requestAnimal', 2, true), nil, 'åten virker bare én gang')

-- jaktrifla gjør ikke skade utenfor sonene
cancelled = false
moveTo(2, vec3(215.0, -900.0, 30.0))
handlers.weaponDamageEvent(2, { weaponType = joaat('WEAPON_PRECISIONRIFLE') })
check(cancelled, 'rifleskudd i byen stoppes')
cancelled = false
handlers.weaponDamageEvent(2, { weaponType = joaat('WEAPON_PISTOL') })
check(not cancelled, 'andre våpen påvirkes ikke')
moveTo(2, forest)
handlers.weaponDamageEvent(2, { weaponType = joaat('WEAPON_PRECISIONRIFLE') })
check(not cancelled, 'rifla virker i jaktsonen')

-- snittverdi per dyr (pels + kjøtt): ca. 18 dyr i timen skal gi 3–5 000 kr
local totalW, value = 0, 0
for _, dd in ipairs(Config.Hunting.animals) do
    local v = 0
    for _, l in ipairs(dd.loot) do v = v + (l[2] + l[3]) / 2 * Config.SellPrices[l[1]] end
    totalW, value = totalW + dd.chance, value + dd.chance * v
end
local perAnimal = value / totalW
check(perAnimal > 180 and perAnimal < 300, 'snitt per dyr ' .. perAnimal)

-- ================================================================ metalldetektor
local beach = biggestBoxCenter('BEACH')
addPlayer(4, vec3(215.0, -900.0, 30.0), 0, 0)
eq(cb('detectorTarget', 4, false), nil, 'ingen funn utenfor stranda')
moveTo(4, beach)
eq(cb('detectorTarget', 4, false), nil, 'må ha detektor')
give(4, 'WEAPON_METALDETECTOR', 1)
local t = cb('detectorTarget', 4, false)
check(t, 'funn på stranda')
check(FriluftInZone('BEACH', t.x, t.y), 'funnet ligger på stranda')
local d = #(vec3(t.x, t.y, 0) - vec3(beach.x, beach.y, 0))
check(d >= Config.Detector.targetDistance[1] - 0.01 and d <= Config.Detector.targetDistance[2] + 0.01, 'avstand til funn ' .. d)
local same = cb('detectorTarget', 4, false)
check(same.x == t.x and same.y == t.y, 'samme funn til det er gravd opp')
for _ = 1, Config.Detector.maxRerollsPerMinute do check(cb('detectorTarget', 4, true), 'nytt punkt') end
eq(cb('detectorTarget', 4, true), nil, 'grense for nye punkter per minutt')
advance(61)
t = cb('detectorTarget', 4, true)
check(t, 'nye punkter igjen etter et minutt')

ok, err = cb('dig', 4)
eq(err, 'far', 'må stå på funnet')
moveTo(4, vec3(t.x + 1, t.y, beach.z))
ok, err = cb('dig', 4)
eq(err, 'spade', 'må ha spade')
give(4, 'spade', 1)
ok, err = cb('dig', 4)
check(ok and err.item, 'gravde opp noe')
eq(count(4, err.item), err.count, 'fikk funnet i inventaret')
ok, err = cb('dig', 4)
eq(err, 'none', 'funnet er gravd opp')
t = cb('detectorTarget', 4, false)
moveTo(4, vec3(t.x, t.y, beach.z))
ok, err = cb('dig', 4)
eq(err, 'wait', 'må vente mellom hvert funn')
advance(Config.Detector.minSecondsBetweenDigs)
check(cb('dig', 4), 'neste funn etter ventetid')

-- fordeling: ca. 70 % skrap, 25 % verdier, 5 % ran-gjenstander, snitt ca. 60 kr per funn
local groups = {}
for gi, g in ipairs(Config.Detector.loot) do for _, it in ipairs(g.items) do groups[it[1]] = gi end end
local robbery, valueSum, N = 0, 0, 4000
local pawn = { metalscrap = 75 } -- snittpris i shift_pawnshop
for _ = 1, N do
    advance(Config.Detector.minSecondsBetweenDigs)
    moveTo(4, beach) -- tilbake midt på stranda, ellers vandrer testspilleren ut av sonen
    t = cb('detectorTarget', 4, false)
    moveTo(4, vec3(t.x, t.y, beach.z))
    local okDig, res = cb('dig', 4)
    check(okDig, 'graving i løkke')
    if groups[res.item] == 3 then robbery = robbery + 1 end
    valueSum = valueSum + res.count * (Config.SellPrices[res.item] or pawn[res.item] or 0)
end
local share = robbery / N
check(share > 0.03 and share < 0.07, 'andel ran-gjenstander ' .. share)
local perDig = valueSum / N
check(perDig > 45 and perDig < 80, 'snitt per funn ' .. perDig)

-- ================================================================ dykking
FriluftDiveTick() -- serveren tikker hvert 30. sek; detektortesten over spolte tiden langt fram
local dive = FriluftDive
check(dive.site >= 1 and dive.site <= #Config.Diving.sites, 'et vrakfelt er aktivt ved start')
local site = Config.Diving.sites[dive.site]
addPlayer(5, site.chests[1], 0, 0)
local other = dive.site % #Config.Diving.sites + 1
ok, err = cb('openChest', 5, other, 1)
eq(err, 'moved', 'feil felt avvises')
moveTo(5, site.center)
ok, err = cb('openChest', 5, dive.site, 1)
eq(err, 'far', 'må være ved kisten')
moveTo(5, site.chests[1])
ok, err = cb('openChest', 5, dive.site, 1)
eq(err, 'crowbar', 'må ha brekkjern')
give(5, 'WEAPON_CROWBAR', 1)
events = {}
ok, err = cb('openChest', 5, dive.site, 1)
check(ok and #err >= 1, 'kiste åpnet')
eq(events[#events].name, 'shift_friluft:diveSite', 'alle får vite at kisten er tom')
ok, err = cb('openChest', 5, dive.site, 1)
eq(err, 'opened', 'tom kiste')
for i = 2, #site.chests do
    moveTo(5, site.chests[i])
    check(cb('openChest', 5, dive.site, i), 'kiste ' .. i)
end
check(dive.emptyAt, 'feltet er tømt og skal flyttes')
local oldSite = dive.site
advance(Config.Diving.emptyRotateMinutes * 60 - 5)
FriluftDiveTick()
eq(dive.site, oldSite, 'flyttes ikke før tiden')
advance(10)
FriluftDiveTick()
check(dive.site ~= oldSite, 'nytt felt etter at det gamle er tømt')
check(next(dive.opened) == nil, 'alle kister er fulle på det nye feltet')
oldSite = dive.site
advance(Config.Diving.rotateMinutes * 60)
FriluftDiveTick()
check(dive.site ~= oldSite, 'feltet flyttes etter rotateMinutes uansett')

-- snittverdi per kiste
local wSum, vSum = 0, 0
for _, l in ipairs(Config.Diving.loot) do
    wSum = wSum + l[2]
    vSum = vSum + l[2] * (l[3] + l[4]) / 2 * Config.SellPrices[l[1]]
end
local perChest = vSum / wSum * Config.Diving.rolls
check(perChest > 600 and perChest < 1200, 'snitt per kiste ' .. perChest)

-- alle funn må ha en kjøper (ran-gjenstandene beholdes)
for _, g in ipairs(Config.Detector.loot) do
    for _, it in ipairs(g.items) do check(g.weight == 5 or Config.SellPrices[it[1]] or pawn[it[1]], 'detektorfunn har pris: ' .. it[1]) end
end
for _, l in ipairs(Config.Diving.loot) do check(Config.SellPrices[l[1]], 'dykkefunn har pris: ' .. l[1]) end

-- ================================================================ fiske
local FI = Config.Fishing
local salt, hav, fersk = biggestBoxCenter('BEACH'), biggestBoxCenter('HAVET'), biggestBoxCenter('FERSKVANN')
check(not FriluftInZone('HAVET', salt.x, salt.y) and not FriluftInZone('FERSKVANN', salt.x, salt.y), 'stranda er vanlig saltvann')
addPlayer(6, salt, 0, 0)
ok, err = cb('fishCast', 6)
eq(err, 'rod', 'må ha fiskestang')
give(6, 'fiskestang', 1)
ok, err = cb('fishCast', 6, 'mark')
eq(err, 'bait', 'må ha agnet man velger')
ok, err = cb('fishCast', 6, 'reker')
eq(err, 'bait', 'ukjent agn avvises')
ok, err = cb('fishCast', 6)
check(ok and err >= FI.noBaitBite[1] and err <= FI.noBaitBite[2], 'kast uten agn, napp om ' .. tostring(err))
ok, err = cb('fishBite', 6)
eq(err, 'early', 'kan ikke få napp før tiden')
advance(FI.noBaitBite[2])
ok, err = cb('fishBite', 6)
check(ok and err.strength, 'napp')
local hooked = FriluftFishers[6].hooked
eq(hooked.fish.water, 'salt', 'saltvannsfisk fra stranda')
check(hooked.kg >= hooked.fish.kg[1] and hooked.kg <= hooked.fish.kg[2], 'vekt innenfor arten')
ok, err = cb('fishCast', 6)
eq(err, 'busy', 'kan ikke kaste med fisk på kroken')
ok, err = cb('fishLand', 6)
eq(err, 'fast', 'for rask landing avvises')
advance(math.ceil(FI.minReelSeconds + hooked.fish.strength * FI.reelSecondsPerStrength))
ok, err = cb('fishLand', 6)
check(ok, 'fisk landet')
eq(count(6, err.item), 1, 'fisken ligger i inventaret')
eq(err.label, hooked.fish.label, 'navn til etiketten')
ok, err = cb('fishLand', 6)
eq(err, 'none', 'kan ikke lande to ganger')
ok, err = cb('fishBite', 6)
eq(err, 'none', 'ingen napp uten kast')

-- for sent: fisken er borte
cb('fishCast', 6); advance(60); cb('fishBite', 6); advance(FI.maxReelSeconds + 1)
ok, err = cb('fishLand', 6)
eq(err, 'slow', 'for treg landing gir ingenting')

-- havet og ferskvann
moveTo(6, hav); cb('fishCast', 6); advance(60); cb('fishBite', 6)
eq(FriluftFishers[6].hooked.fish.water, 'hav', 'havfisk ute på sjøen')
cb('fishLost', 6, 'cancel')
eq(FriluftFishers[6].hooked, nil, 'avbrutt')
moveTo(6, fersk); cb('fishCast', 6); advance(60); cb('fishBite', 6)
eq(FriluftFishers[6].hooked.fish.water, 'fersk', 'ferskvannsfisk i Alamo/Lago')
cb('fishLost', 6, 'escape')

-- meitemark brukes opp ved napp, sluk gjør ikke det
moveTo(6, salt)
give(6, 'fiske_mark', 2)
ok, err = cb('fishCast', 6, 'mark')
check(ok and err >= FI.baits.mark.bite[1] and err <= FI.baits.mark.bite[2], 'mark gir raskere napp')
advance(60); cb('fishBite', 6)
eq(count(6, 'fiske_mark'), 1, 'mark brukt opp')
cb('fishLost', 6, 'escape')
give(6, 'fiske_sluk', 1)
cb('fishCast', 6, 'sluk'); advance(60); cb('fishBite', 6)
eq(count(6, 'fiske_sluk'), 1, 'sluk brukes ikke opp ved napp')
cb('fishLost', 6, 'escape')
eq(count(6, 'fiske_sluk'), 1, 'sluk mistes ikke når fisken slipper')
local lost, tries = 0, 2000
for _ = 1, tries do
    give(6, 'fiske_sluk', 1)
    cb('fishCast', 6, 'sluk'); advance(60); cb('fishBite', 6)
    local _, l = cb('fishLost', 6, 'snap')
    if l then lost = lost + 1 end
end
check(lost / tries > 0.11 and lost / tries < 0.19, 'sluk mistes av og til når snøret ryker: ' .. lost / tries)

-- fordeling og verdi: agn gir oftere sjeldne fisker
local function sample(baitName, pos, n)
    moveTo(6, pos)
    local rare, value = 0, 0
    for _ = 1, n do
        if baitName == 'mark' then give(6, 'fiske_mark', 1) end
        cb('fishCast', 6, baitName); advance(60); cb('fishBite', 6)
        local h = FriluftFishers[6].hooked
        if h.fish.rarity == 'SJELDEN' or h.fish.rarity == 'EPISK' then rare = rare + 1 end
        value = value + Config.SellPrices[h.fish.item]
        cb('fishLost', 6, 'cancel')
    end
    return rare / n, value / n
end
local rareNone, valueNone = sample(nil, salt, 6000)
local rareMark, valueMark = sample('mark', salt, 6000)
local rareSluk, valueSluk = sample('sluk', salt, 6000)
check(rareNone > 0.07 and rareNone < 0.13, 'sjeldne uten agn ' .. rareNone)
check(rareMark > rareNone and rareSluk > rareMark, 'agn gir flere sjeldne')
check(valueNone > 50 and valueNone < 85, 'snitt per fisk uten agn ' .. valueNone)
check(valueSluk < 110, 'snitt per fisk med sluk ' .. valueSluk)
for _, w in ipairs({ { 'hav', hav }, { 'fersk', fersk } }) do
    local _, v = sample(nil, w[2], 3000)
    check(v > 50 and v < 110, 'snitt per fisk i ' .. w[1] .. ': ' .. v)
end
for _, f in ipairs(FI.fish) do check(Config.SellPrices[f.item], 'fisken har pris: ' .. f.item) end
fishLine = ('fiske: %.0f kr/fisk uten agn, %.0f med mark, %.0f med sluk'):format(valueNone, valueMark, valueSluk)

-- ================================================================ sikkerhetsrunde (A1, 2026-10-30)
-- salg: ugyldige antall fra klienten
addPlayer(7, vec3(seller.x + 1, seller.y, seller.z), 0, 0)
give(7, 'pels_hjort', 3)
for i, bad in ipairs({ 0 / 0, math.huge, -math.huge, -5, 0, 0.5, 'abc', {}, false, true }) do
    ok = cb('sell', 7, store, 'pels_hjort', bad)
    check(not ok, 'ugyldig antall #' .. i .. ' avvises')
    eq(count(7, 'pels_hjort'), 3, 'ugyldig antall #' .. i .. ' rører ikke inventaret')
end
eq(players[7].money.cash, 0, 'ingen penger for ugyldige antall')
ok, err = cb('sell', 7, store, 'pels_hjort', 2.9)
check(ok and err == 440, 'brøk rundes ned til 2 stk')
ok, err = cb('sell', 7, store, 'pels_hjort', '1')
check(ok and err == 220, 'tall som tekst godtas som hele tall')
ok = cb('sell', 7, 'x', 'pels_hjort', 1)
check(not ok, 'ugyldig butikk avvises')
ok = cb('sell', 7, store, { 'pels_hjort' }, 1)
check(not ok, 'item som tabell avvises')

-- jakt: registrering
addPlayer(8, forest, 0, 0)
advance(1000)
local r8 = cb('requestAnimal', 8, false)
local nextId = nextEnt + 1
local okR, whyR = cb('registerAnimal', 8, r8.token, nextId)
eq(okR, false, 'entiteten er ikke kommet til serveren ennå')
eq(whyR, 'retry', 'klienten får beskjed om å prøve igjen')
local late = spawnEntity(r8.model, forest + vec3(60, 0, 0))
eq(late, nextId, 'testen forutså riktig netId')
check(cb('registerAnimal', 8, r8.token, late), 'andre forsøk lykkes og tegnet var ikke brukt opp')
eq(cb('registerAnimal', 8, r8.token, late), false, 'tegnet er nå brukt')
-- samme dyr kan ikke registreres to ganger (heller ikke av en annen spiller)
addPlayer(9, forest, 0, 0)
advance(1000)
local r9 = cb('requestAnimal', 9, false)
eq(cb('registerAnimal', 9, r9.token, late), false, 'dyr som allerede er registrert kan ikke overtas')
-- for langt unna jegeren
advance(1000)
r9 = cb('requestAnimal', 9, false)
local farAway = spawnEntity(r9.model, forest + vec3(Config.Hunting.registerRange + 50, 0, 0))
eq(cb('registerAnimal', 9, r9.token, farAway), false, 'dyr langt fra jegeren avvises')
-- utenfor jaktsonen (spilleren står i sonen, dyret i byen)
advance(1000)
r9 = cb('requestAnimal', 9, false)
local inTown = spawnEntity(r9.model, vec3(215.0, -900.0, 30.0))
moveTo(9, vec3(215.0, -900.0, 30.0))
eq(cb('registerAnimal', 9, r9.token, inTown), false, 'dyr utenfor jaktsonen avvises')
moveTo(9, forest)
-- ugyldig netId og for mange forsøk
advance(1000)
r9 = cb('requestAnimal', 9, false)
for _, bad in ipairs({ 0 / 0, -1, 0, 1.5, 'x', {} }) do
    advance(1000)
    r9 = cb('requestAnimal', 9, false) or r9
    eq(cb('registerAnimal', 9, r9.token, bad), false, 'ugyldig netId avvises')
end
advance(1000)
r9 = cb('requestAnimal', 9, false)
for _ = 1, 10 do cb('registerAnimal', 9, r9.token, 999999) end
local ent9 = spawnEntity(r9.model, forest)
eq(cb('registerAnimal', 9, r9.token, ent9), false, 'maks 10 forsøk per tegn')

-- flåing med full sekk beholder dyret
addPlayer(10, forest, 0, 0)
players[10].metadata.licences.hunting = true
give(10, 'WEAPON_KNIFE', 1)
advance(1000)
local r10 = cb('requestAnimal', 10, false)
local hjort = spawnEntity(r10.model, forest + vec3(1, 0, 0))
check(cb('registerAnimal', 10, r10.token, hjort), 'dyr til spiller 10')
kill(hjort, 'WEAPON_PRECISIONRIFLE')
cb('startHarvest', 10, hjort); advance(Config.Hunting.harvestMs / 1000)
carryFull[10] = true
ok, err = cb('harvest', 10, hjort)
eq(err, 'full', 'full sekk gir beskjed')
check(DoesEntityExist(hjort) and FriluftAnimals[hjort], 'dyret beholdes når sekken er full')
carryFull[10] = nil
ok = cb('harvest', 10, hjort)
check(ok, 'flåing går bra når det er plass igjen')

-- metalldetektor: full sekk bruker ikke opp funnet
addPlayer(11, beach, 0, 0)
give(11, 'WEAPON_METALDETECTOR', 1); give(11, 'spade', 1)
local t11 = cb('detectorTarget', 11, false)
moveTo(11, vec3(t11.x, t11.y, beach.z))
carryFull[11] = true
ok, err = cb('dig', 11)
eq(err, 'full', 'full sekk gir beskjed ved graving')
check(FriluftDetectors[11].target, 'punktet ligger igjen')
eq(FriluftDetectors[11].nextDig, 0, 'ventetiden er ikke brukt opp')
carryFull[11] = nil
check(cb('dig', 11), 'graving går bra når det er plass')

-- dykking: full sekk bruker ikke opp kisten
FriluftDiveTick()
local site2 = Config.Diving.sites[FriluftDive.site]
addPlayer(12, site2.chests[1], 0, 0)
give(12, 'WEAPON_CROWBAR', 1)
carryFull[12] = true
ok, err = cb('openChest', 12, FriluftDive.site, 1)
eq(err, 'full', 'full sekk gir beskjed ved kiste')
check(not FriluftDive.opened[1], 'kisten er fortsatt lukket')
carryFull[12] = nil
check(cb('openChest', 12, FriluftDive.site, 1), 'kisten åpnes når det er plass')
for _, bad in ipairs({ 0, -1, 99, 1.5, 'x', 0 / 0 }) do
    ok = cb('openChest', 12, FriluftDive.site, bad)
    check(not ok, 'ugyldig kisteindeks avvises')
end
ok = cb('openChest', 12, 0 / 0, 1)
check(not ok, 'NaN som felt avvises')

-- fiske: full sekk, låst stang og ugyldig agn
addPlayer(13, salt, 0, 0)
give(13, 'fiskestang', 1)
ok = cb('fishCast', 13, { 'mark' })
check(not ok, 'agn som tabell avvises')
ok = cb('fishCast', 13, 42)
check(not ok, 'agn som tall avvises')
give(13, 'fiske_mark', 1)
cb('fishCast', 13, 'mark')
advance(60)
carryFull[13] = true
ok, err = cb('fishBite', 13)
eq(err, 'full', 'full sekk gir ingen napp')
eq(count(13, 'fiske_mark'), 1, 'agnet er ikke brukt opp')
check(FriluftFishers[13].cast, 'kastet ligger igjen')
carryFull[13] = nil
check(cb('fishBite', 13), 'napp når det er plass')
eq(count(13, 'fiske_mark'), 0, 'agnet brukes først når fisken biter')
-- klienten døde midt i sveivingen: stanga skal ikke være låst for alltid
ok, err = cb('fishCast', 13)
eq(err, 'busy', 'fisk på kroken låser stanga en stund')
advance(Config.Fishing.maxReelSeconds + 1)
check(cb('fishCast', 13), 'gammel fisk på kroken slipper stanga')

-- ressursstopp rydder dyr
local before = 0
for _ in pairs(FriluftAnimals) do before = before + 1 end
check(before > 0, 'det finnes registrerte dyr før stopp')
handlers.onResourceStop('shift_friluft')
local after = 0
for _ in pairs(FriluftAnimals) do after = after + 1 end
eq(after, 0, 'dyr ryddes ved ressursstopp')

-- ================================================================ opprydding
source = 4
handlers.playerDropped()
eq(FriluftDetectors[4], nil, 'detektor-tilstand ryddet ved logout')

print(('OK – %d sjekker'):format(checks))
print(fishLine)
print(('jakt: %.0f kr/dyr, detektor: %.0f kr/funn (%.1f %% ran-ting), dykk: %.0f kr/kiste'):format(perAnimal, perDig, share * 100, perChest))
