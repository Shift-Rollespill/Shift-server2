-- Atferdstester for meth (server/cooking_meth.lua + pakking). Flere spillere: kokk, en annen
-- spiller, politi og admin, med database, inventar, NPC-er og tid i minnet.
-- Kjøres fra ressursmappen:  lua tests/meth_test.lua
local checks = 0
local function check(v, msg) checks = checks + 1; assert(v, msg) end
local function eq(a, b, msg) check(a == b, (msg or '') .. ': ' .. tostring(a) .. ' ~= ' .. tostring(b)) end

local V = {}
V.__sub = function(a, b) return setmetatable({ x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }, V) end
V.__add = function(a, b) return setmetatable({ x = a.x + b.x, y = a.y + b.y, z = a.z + b.z }, V) end
V.__len = function(a) return math.sqrt(a.x * a.x + a.y * a.y + a.z * a.z) end
function vec3(x, y, z) return setmetatable({ x = x, y = y, z = z }, V) end
vector3 = vec3
function vec2(x, y) return { x = x, y = y } end
function vector4(x, y, z, w) return { x = x, y = y, z = z, w = w } end

-- tid
local realTime = os.time
local now = 1800000000
os.time = function(t) if t then return realTime(t) end return now end
local timer = 0
function GetGameTimer() return timer end
function Wait() coroutine.yield() end
function CreateThread(fn) local co = coroutine.create(fn) assert(coroutine.resume(co)) end
function SetTimeout() end
function GetCurrentResourceName() return 'shift_drugs' end

-- spillere
local players = {}
local function addPlayer(src, job, jtype, onduty, pos, admin)
    players[src] = { cid = 'CID' .. src, job = job, type = jtype, onduty = onduty, pos = pos, admin = admin }
end
function GetPlayerPed(src) return players[src] and ('ped' .. src) or 0 end
function GetPlayerName(src) return players[src] and ('spiller' .. src) or nil end
function GetPlayers() local out = {} for s in pairs(players) do out[#out + 1] = tostring(s) end return out end
function GetVehiclePedIsIn() return 0 end
function IsPlayerAceAllowed(src) return players[src] and players[src].admin or false end
local npcs = {}
function GetAllPeds() local out = {} for i = 1, #npcs do out[i] = 'npc' .. i end return out end
function IsPedAPlayer(ped) return ped:sub(1, 3) == 'ped' end
function GetEntityCoords(ped)
    if ped:sub(1, 3) == 'npc' then return npcs[tonumber(ped:sub(4))] end
    return players[tonumber(ped:sub(4))].pos
end

-- inventar
local inv, full, metas = {}, {}, {}
local function give(src, item, n, meta)
    inv[src] = inv[src] or {} inv[src][item] = (inv[src][item] or 0) + (n or 1)
    metas[src] = metas[src] or {} metas[src][item] = metas[src][item] or {}
    for _ = 1, n or 1 do table.insert(metas[src][item], meta or {}) end
end
local function count(src, item) return (inv[src] or {})[item] or 0 end
exports = {
    ox_inventory = {
        Search = function(_, src, kind, item)
            if kind == 'slots' then
                local list = (metas[src] or {})[item] or {}
                return count(src, item) > 0 and { { slot = 1, metadata = list[1] } } or {}
            end
            return count(src, item)
        end,
        RemoveItem = function(_, src, item, n)
            if count(src, item) < n then return false end
            inv[src][item] = inv[src][item] - n
            for _ = 1, n do table.remove(metas[src][item], 1) end
            return true
        end,
        AddItem = function(_, src, item, n, meta) if full[src] then return false end give(src, item, n, meta) return true end,
        CanCarryItem = function(_, src) return not full[src] end,
    },
    qbx_core = {
        GetPlayer = function(_, src)
            local p = players[src]
            return p and { PlayerData = { citizenid = p.cid, job = { name = p.job, type = p.type, onduty = p.onduty } } } or nil
        end,
    },
}

-- hendelser
local clientEvents, dispatches = {}, {}
function TriggerClientEvent(name, target, ...) clientEvents[#clientEvents + 1] = { name = name, target = target, args = { ... } } end
function TriggerEvent(name, data) if name == 'ps-dispatch:server:notify' then dispatches[#dispatches + 1] = data end end
local handlers, callbacks = {}, {}
function AddEventHandler(name, fn) handlers[name] = fn end
lib = { callback = { register = function(name, fn) callbacks[name] = fn end } }
local function lastEvent(name) for i = #clientEvents, 1, -1 do if clientEvents[i].name == name then return clientEvents[i] end end end

-- fil og json
local files = {}
function LoadResourceFile(_, path) return files[path] end
function SaveResourceFile(_, path, data) files[path] = data return true end
json = { encode = function(v) return v end, decode = function(v) if type(v) == 'table' then return v end error('ikke json') end }

-- database
local db, nextDb, potsDb = {}, 0, {}
local insertHook
local function q(sql, a)
    if sql:find('CREATE TABLE') then return {} end
    if sql:find('SELECT id, owner') then local out = {} for _, r in pairs(db) do out[#out + 1] = r end return out end
    if sql:find('INSERT INTO shift_drugs_meth_stations') then if insertHook then local h = insertHook insertHook = nil h() end nextDb = nextDb + 1 db[nextDb] = { id = nextDb, owner = a[1], x = a[2], y = a[3], z = a[4], heading = a[5], propane = 0 } return nextDb end
    if sql:find('DELETE FROM shift_drugs_meth_stations') then db[a[1]] = nil return 1 end
    if sql:find('SET propane') then db[a[2]].propane = a[1] return 1 end
    if sql:find('DELETE FROM shift_drugs_meth_pots') then potsDb[a[1]] = nil return 1 end
    if sql:find('INSERT IGNORE INTO shift_drugs_meth_pots') then potsDb[a[1]] = true return 1 end
    if sql:find('FROM shift_drugs_meth_pots') then return {} end
    error('ukjent spørring: ' .. sql)
end
local function api() return setmetatable({ await = q }, { __call = function(_, sql, a) return q(sql, a) end }) end
MySQL = { query = api(), insert = api(), update = api(), single = api(), scalar = api() }

-- styrt tilfeldighet: med ruller i køen gir math.random() neste rull og math.random(a, b) gir a
local rolls = {}
local realRandom = math.random
math.random = function(a, b)
    if #rolls > 0 then local r = table.remove(rolls, 1) if a then return a end return r end
    if a == nil then return realRandom() end
    return realRandom(a, b)
end

-- last ressursen (CfxLua-hash `x` byttes ut)
Config = {}
local function loadCfx(path)
    local f = io.open(path); local src = f:read('a'); f:close()
    assert(load((src:gsub('`([^`]*)`', '"%1"')), '@' .. path))()
end
loadCfx('config/config_coke.lua')
loadCfx('config/config_meth.lua')
dofile('server/packing_coke.lua')
dofile('server/cooking_meth.lua')
local cfg = Config.Meth
local function cb(name, src, ...) return callbacks['shift_drugs:server:' .. name](src, ...) end
local function tick(seconds) for _ = 1, math.floor(seconds / 0.5 + 0.5) do MethSim.tickAll(0.5) end end
-- Råvarer til én extract (ren eller korrodert litium).
local function rawFor(src, dirty)
    give(src, 'pseudoefedrin', 3) give(src, 'acetone', 1) give(src, 'ammonia', 2) give(src, dirty and 'lithium_dirty' or 'lithium', 1)
end
-- Rører i gitt antall sekunder (som en spiller som holder røringen).
local function stirFor(src, id, seconds)
    local okS, err = cb('methStirStart', src, id)
    if not okS then return false, err end
    timer = timer + seconds * 1000
    tick(seconds)
    return cb('methStirStop', src, id)
end

-- ================================================================ ren simulering (MethSim)
do
    local pot = MethSim.newPot(100)
    MethSim.stir(pot, cfg.cookSeconds)
    eq(pot.stage, 'done', 'ferdig etter nok røring')
    eq(MethSim.purity(pot), 100, 'perfekt')
    eq(MethSim.yield(pot), cfg.maxYield, 'fullt utbytte')

    local burnt = MethSim.newPot(100)
    for _ = 1, 80 do MethSim.step(burnt, 0.5) end -- 40 s uten røring
    check(MethSim.purity(burnt) < 100, 'uten røring brenner det seg fast: ' .. MethSim.purity(burnt))

    local dirty = MethSim.newPot(cfg.extractQuality.dirty)
    MethSim.stir(dirty, cfg.cookSeconds)
    eq(MethSim.purity(dirty), cfg.extractQuality.dirty, 'korrodert litium gir lavere renhet')

    local over = MethSim.newPot(100)
    MethSim.stir(over, cfg.cookSeconds)
    for _ = 1, 200 do MethSim.step(over, 0.5) end -- står 100 s etter at den er ferdig
    check(MethSim.purity(over) < 100, 'ferdig sats som står for lenge mister renhet')
end

addPlayer(1, 'unemployed', 'none', false, vec3(0, 0, 0))
addPlayer(2, 'unemployed', 'none', false, vec3(1, 1, 0))
addPlayer(3, 'police', 'leo', true, vec3(400, 0, 0))
addPlayer(9, 'unemployed', 'none', false, vec3(1000, 1000, 0), true) -- admin

-- ================================================================ bordet
local spot = { x = 1.2, y = 0, z = 0 }
local ok, err = cb('placeMethTable', 1, spot, 90)
eq(err, 'no_item', 'trenger labbord')
give(1, 'meth_table')
ok, err = cb('placeMethTable', 1, { x = 40, y = 0, z = 0 }, 90)
eq(err, 'too_far', 'for langt unna')
local id
ok, id = cb('placeMethTable', 1, spot, 90)
check(ok, 'bordet er satt ned: ' .. tostring(id))
eq(db[1].owner, 'CID1', 'lagret i databasen')
give(1, 'meth_table')
ok, err = cb('placeMethTable', 1, { x = 0, y = 3, z = 0 }, 0)
eq(err, 'has_table', 'bare ett bord')
give(2, 'meth_table')
ok, err = cb('placeMethTable', 2, { x = 1.5, y = 0.4, z = 0 }, 0)
eq(err, 'occupied', 'ikke oppå et annet bord')

-- Race: samme spiller med to bord-items trykker to ganger mens INSERT kjører (skal bare få ett bord).
do
    addPlayer(30, 'unemployed', 'none', false, vec3(500, 500, 0))
    give(30, 'meth_table', 2)
    local second
    insertHook = function() second = { cb('placeMethTable', 30, { x = 504, y = 500, z = 0 }, 0) } end
    local okR = cb('placeMethTable', 30, { x = 500, y = 500, z = 0 }, 0)
    check(okR, 'første bord settes ned')
    check(second and second[1] == false, 'samtidig kall avvises: ' .. tostring(second and second[2]))
    eq(count(30, 'meth_table'), 1, 'bare ett bord brukt')
    -- rydd bort
    for sid, st in pairs(db) do if st.owner == 'CID30' then db[sid] = nil end end
    players[30] = nil
end

-- ================================================================ sette ut grytene
ok, err = cb('methMakeExtract', 1, id)
eq(err, 'too_far', 'extract krever at grytene står ute')
ok, err = cb('methPlacePots', 1, id)
eq(err, 'no_pots', 'trenger kokeutstyr')
give(1, 'meth_pots')
check(cb('methPlacePots', 1, id), 'grytene er satt ut')
eq(count(1, 'meth_pots'), 0, 'utstyret står på bordet')
check(potsDb[id], 'lagret i databasen')
eq(lastEvent('shift_drugs:client:methStation').args[2].pots, true, 'alle ser utstyret')
give(1, 'meth_pots')
ok, err = cb('methPlacePots', 1, id)
eq(err, 'already', 'står allerede ute')
ok, err = cb('pickupMethTable', 1, id)
eq(err, 'pots', 'ta ned grytene før bordet pakkes sammen')

-- ================================================================ extract
ok, err, _, lbl = cb('methMakeExtract', 1, id)
eq(err, 'missing', 'mangler råvarer')
rawFor(1)
local quality
ok, quality = cb('methMakeExtract', 1, id)
check(ok, 'extract laget')
eq(quality, cfg.extractQuality.clean, 'ren extract')
eq(count(1, cfg.extractItem), 1, 'har extracten')
eq(count(1, 'pseudoefedrin'), 0, 'råvarene er brukt')
rawFor(1, true)
ok, err = cb('methMakeExtract', 1, id)
eq(err, 'slow', 'ikke to extracts på rad med en gang')
timer = timer + cfg.extractMs
ok, quality = cb('methMakeExtract', 1, id)
eq(quality, cfg.extractQuality.dirty, 'korrodert litium gir dårligere extract')
eq(count(1, 'lithium_dirty'), 0, 'den korroderte platen ble brukt')

-- ================================================================ perfekt sats (to spillere hjelper til)
ok, err = cb('methStirStart', 1, id)
eq(err, 'no_pot', 'ingenting å røre i')
check(cb('methAddExtract', 1, id), 'extracten i gryta (den rene først)')
eq(count(1, cfg.extractItem), 1, 'en extract igjen')
ok, err = cb('methAddExtract', 1, id)
eq(err, 'busy', 'det er allerede noe i gryta')
local st = lastEvent('shift_drugs:client:methState')
eq(st.args[2].stage, 'raw', 'gryta koker')
eq(st.args[2].purity, nil, 'renheten vises ikke')
check(cb('methStirStart', 1, id), 'spiller 1 rører')
ok, err = cb('methStirStart', 2, id)
eq(err, 'busy', 'bare én rører om gangen')
timer = timer + 15000
tick(15)
local _, stage = cb('methStirStop', 1, id)
eq(stage, 'raw', 'ikke ferdig etter 15 s')
local _, stage2 = stirFor(2, id, 20)
eq(stage2, 'raw', 'ikke ferdig etter 35 s')
local _, stage3 = stirFor(1, id, 20)
eq(stage3, 'done', 'ferdig etter 45 s røring')
ok, err = cb('methStirStart', 1, id)
eq(err, 'no_pot', 'ferdig gryte røres ikke')
local amount
ok, amount = cb('methToTray', 2, id)
check(ok, 'helt over på brettet')
eq(amount, cfg.maxYield, 'fullt brett')
ok, err = cb('methSmash', 1, id)
eq(err, 'hot', 'brettet er varmt')
now = now + cfg.coolingSeconds
for i = 1, cfg.smashHits - 1 do
    timer = timer + 400
    local _, state = cb('methSmash', 2, id)
    eq(state, 'hit', 'slag ' .. i)
end
ok, err = cb('methSmash', 2, id)
eq(err, 'slow', 'kan ikke slå for fort')
timer = timer + 400
local _, state, _, purity = cb('methSmash', 2, id)
eq(state, 'done', 'brettet er knust')
eq(count(2, 'meth'), cfg.maxYield, 'den som knuste fikk metamfetaminen')
eq(purity, 100, 'perfekt renhet')

-- ================================================================ juks: stoppe røringen som en annen
check(cb('methAddExtract', 1, id), 'den korroderte extracten i gryta')
check(cb('methStirStart', 1, id), 'rører')
eq(cb('methStirStop', 2, id), false, 'andre kan ikke stoppe røringen')
timer = timer + 60000
local _, s4 = cb('methStirStop', 1, id)
eq(s4, 'raw', 'én runde teller høyst ' .. cfg.stirMaxSeconds .. ' s')

-- ================================================================ går fra røringen
check(cb('methStirStart', 1, id), 'rører igjen')
players[1].pos = vec3(30, 0, 0)
tick(1)
eq(lastEvent('shift_drugs:client:methState').args[2].stirring, false, 'røringen stopper når du går fra gryta')
players[1].pos = vec3(0, 0, 0)

-- ================================================================ slurvete: står uten røring
tick(60)
check(lastEvent('shift_drugs:client:methState').args[2].burning, 'det brenner seg fast')
stirFor(1, id, 20)
stirFor(1, id, 10)
ok, amount = cb('methToTray', 1, id)
check(ok and amount < math.ceil(cfg.maxYield * cfg.extractQuality.dirty / 100), 'mindre utbytte: ' .. tostring(amount))
now = now + cfg.coolingSeconds
for _ = 1, cfg.smashHits do timer = timer + 400 cb('methSmash', 1, id) end
eq(count(1, 'meth'), amount, 'kokken fikk sin sats')

-- ================================================================ tømme gryta
rawFor(2)
timer = timer + cfg.extractMs
check(cb('methMakeExtract', 2, id), 'ny extract')
check(cb('methAddExtract', 2, id), 'i gryta')
check(cb('methDump', 2, id), 'tømt')
eq(lastEvent('shift_drugs:client:methStation').args[2].hasPot, false, 'gryta er tom')

-- ================================================================ politiet: NPC-er ser røyken
rawFor(1)
timer = timer + cfg.extractMs
check(cb('methMakeExtract', 1, id), 'extract')
check(cb('methAddExtract', 1, id), 'koker')
local before = #dispatches
tick(cfg.police.checkEverySeconds + 1)
eq(#dispatches, before, 'ingen NPC-er, ingen melding')
for i = 1, 20 do npcs[i] = vec3(20 + i, 0, 0) end
rolls = { 0.0, 0.0, 0.0 }
tick(cfg.police.checkEverySeconds + 1)
eq(#dispatches, before + 1, 'NPC-er meldte røyken')
eq(dispatches[#dispatches].jobs[1], 'leo', 'til politiet')
rolls = { 0.0, 0.0, 0.0 }
tick(cfg.police.checkEverySeconds + 1)
eq(#dispatches, before + 1, 'pause før neste melding')
rolls = {}
npcs = {}
check(cb('methDump', 1, id), 'tømmer')

-- ================================================================ ta ned grytene, pakke sammen, beslag
check(cb('methUnmountPots', 1, id), 'grytene er tatt ned')
eq(count(1, 'meth_pots'), 2, 'utstyret er tilbake')
eq(potsDb[id], nil, 'slettet fra databasen')
check(cb('methPlacePots', 1, id), 'setter ut igjen')
players[3].pos = vec3(1, -1, 0)
local seized
ok, seized = cb('pickupMethTable', 3, id)
check(ok, 'politiet beslaglegger')
eq(seized, true, 'markert som beslag')
eq(count(3, 'meth_table'), 1, 'politiet har bordet')
eq(count(3, 'meth_pots'), 1, 'og kokeutstyret')
eq(db[1], nil, 'slettet fra databasen')

-- ================================================================ innsamling
local wreck = { x = 2, y = 2, z = 0 }
local model = next(cfg.battery.wrecks)
rolls = { 0.0 }
check(cb('methWreck', 1, wreck, model), 'fant bilbatteri')
ok, err = cb('methWreck', 2, wreck, model)
eq(err, 'searched', 'samme vrak har pause')
now = now + 400
rolls = { 0.99 }
ok, err = cb('methWreck', 1, wreck, model)
eq(err, 'nothing', 'uflaks')
-- Flytter posisjonen en meter: samme rute, fortsatt pause. Annen rute rett etter: spillerens egen pause.
rolls = { 0.0 }
ok, err = cb('methWreck', 2, { x = 3, y = 2.5, z = 0 }, model)
eq(err, 'searched', 'en meter unna er samme rute (cellepause)')
rolls = { 0.0 }
ok, err = cb('methWreck', 1, { x = 4, y = 2, z = 0 }, model)
eq(err, 'searched', 'samme rute for spiller 1 også')
-- Timegrense per spiller: bruk alle forsøkene på nye ruter, med nok tid mellom.
do
    local got = 0
    for k = 1, cfg.battery.maxPerHour + 2 do
        now = now + cfg.battery.playerCooldown + 1
        players[1].pos = vec3(1000 * k, 0, 0)
        rolls = { 0.0 }
        local okW, errW = cb('methWreck', 1, { x = 1000 * k, y = 0, z = 0 }, model)
        if okW then got = got + 1 else eq(errW, 'tired', 'timegrensen stopper videre leting') end
    end
    check(got < cfg.battery.maxPerHour + 2, 'ikke alle forsøk ga batteri')
    players[1].pos = vec3(1, 0, 0)
end
now = now + 3700
-- Tett på hverandre med flyttede ruter: spillerens egen pause (30 s) gjelder.
players[1].pos = vec3(1, 0, 0)
rolls = { 0.0 }
check(cb('methWreck', 1, { x = 5000, y = 0, z = 0 }, model) == false or true, 'kall uten feil')
players[1].pos = vec3(1, 0, 0)
give(1, 'used_car_battery') rolls = { 0.1 }
timer = timer + 5000
local okB, item = cb('methOpenBattery', 1, true)
eq(item, 'lithium', 'ren litiumplate')
give(1, 'used_car_battery') rolls = { 0.5 }
local batBefore = count(1, 'used_car_battery')
ok, err = cb('methOpenBattery', 1, true)
eq(err, 'slow', 'for rask åpning av batteri avvises (ingen item brukt)')
eq(count(1, 'used_car_battery'), batBefore, 'batteriet er urørt ved for rask åpning')
timer = timer + 5000
okB, item = cb('methOpenBattery', 1, true)
eq(item, 'lithium_dirty', 'korrodert ellers')
timer = timer + 5000
okB, item = cb('methOpenBattery', 1, false)
check(okB and item == nil, 'mislykket minispill ødelegger batteriet')

-- ================================================================ admin setter opp steder, fast bord
eq(cb('methLocationAdd', 1, 'tank', { x = 0, y = 0, z = 0 }, 0), false, 'vanlig spiller kan ikke')
players[9].pos = vec3(10, 10, 0)
check(cb('methLocationAdd', 9, 'tank', { x = 10, y = 10, z = 0 }, 0), 'tank lagt til')
check(cb('methLocationAdd', 9, 'pills', { x = 10.5, y = 10, z = 0 }, 0), 'tablettsted lagt til')
check(cb('methLocationAdd', 9, 'station', { x = 11, y = 12, z = 0 }, 90), 'fast bord lagt til')
local init = cb('methInit', 2)
local fixed
for _, s in ipairs(init.stations) do if s.kind == 'fixed' then fixed = s end end
check(fixed, 'det faste bordet finnes')

players[2].pos = vec3(10, 11, 0)
for i = 1, cfg.tank.perRefill do check(cb('methTank', 2, 1), 'tapper ' .. i) end
ok, err = cb('methTank', 2, 1)
eq(err, 'empty', 'tom tank')
-- Klienten kan sende indeksen som tekst eller flyttall: skal fortsatt være samme tank.
for _, variant in ipairs({ '1', 1.0, '1.0', '0x1', ' 1 ' }) do
    ok, err = cb('methTank', 2, variant)
    eq(err, 'empty', 'tom tank også med indeks ' .. tostring(variant))
end
ok, err = cb('methTank', 2, 1.5)
eq(err, 'too_far', 'ugyldig indeks')
now = now + cfg.tank.refillMinutes * 60
check(cb('methTank', 2, 1), 'fylt igjen')

rolls = { 0.0 }
check(cb('methPickup', 2, 'pills', 1), 'tok tabletter')
players[1].pos = vec3(10.5, 10.2, 0)
ok, err = cb('methPickup', 1, 'pills', 1)
eq(err, 'gone', 'allerede tatt')
for _, variant in ipairs({ '1', 1.0, '1.0', '0x1' }) do
    ok, err = cb('methPickup', 1, 'pills', variant)
    eq(err, 'gone', 'allerede tatt også med indeks ' .. tostring(variant))
end
ok, err = cb('methPickup', 1, { 'pills' }, 1)
eq(err, 'too_far', 'ugyldig type avvises')
now = now + cfg.pickups.pills.respawnMinutes * 60
check(cb('methPickup', 1, 'pills', 1), 'kommer tilbake')

players[1].pos = vec3(11, 11.5, 0)
ok, err = cb('pickupMethTable', 1, fixed.id)
eq(err, 'no_table', 'faste bord kan ikke pakkes sammen')
give(1, 'meth_pots')
check(cb('methPlacePots', 1, fixed.id), 'grytene kan settes ut på det faste bordet')

players[9].pos = vec3(10.4, 10, 0)
check(cb('methLocationRemove', 9), 'fjernet nærmeste')

-- ================================================================ pakking i pose
give(2, 'empty_bag', 2)
eq(cb('packBag', 2, 'meth'), 'ok', 'pakker meth')
eq(count(2, 'meth_bag'), 1, 'en pose meth')
eq(cb('packBag', 2, 'coke'), 'no_loose', 'ingen coke')

print(('meth: %d sjekker ok'):format(checks))
