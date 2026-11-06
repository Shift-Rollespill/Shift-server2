-- Metamfetamin (som NoPixel-klippet, uten telt og kodevindu). Serveren eier alt: bordene, om
-- grytene står ute, gryta (extract, røring, renhet) og brettet. Gryta tikker to ganger i sekundet
-- og brenner seg fast hvis ingen rører. Klienten sender bare hva du gjør.
local cfg = Config.Meth
local stations = {}   -- [id] = bord
local locations = { stations = {}, tanks = {}, pickups = { acetone = {}, pills = {} } }
local tankState = {}  -- [indeks] = { stock, refillAt }
local pickupState = { acetone = {}, pills = {} } -- [indeks] = respawnAt (0 = klar)
local wreckCooldown = {}
local lastExtract = {} -- [src] = GetGameTimer() for siste extract
local lastOpen = {}    -- [src] = GetGameTimer() for siste batteri-åpning
local wreckByCid = {}  -- [cid] = { last = os.time(), stamps = { os.time(), ... } } (grense per spiller)
local placing = {}     -- [cid] = true mens et bord settes ned (race-vern)
local TICK = 0.5

MethSim = {} -- brukes også av testene

---------------------------------------------------------------------------------------------------
-- Gryta (ren logikk, ingen natives)
---------------------------------------------------------------------------------------------------

--- quality = extractens kvalitet (100 ren, lavere med korrodert litium).
function MethSim.newPot(quality)
    return { quality = quality or 100, stirred = 0.0, sinceStir = 0.0, penalty = 0.0, stage = 'raw', doneFor = 0.0, stirringBy = nil }
end

--- Ett tidssteg. Mens noen rører, brenner det ikke.
function MethSim.step(pot, dt)
    if pot.stage == 'raw' then
        if pot.stirringBy then
            pot.sinceStir = 0
        else
            pot.sinceStir = pot.sinceStir + dt
            if pot.sinceStir > cfg.stirGrace then pot.penalty = pot.penalty + cfg.burnPenaltyPerSecond * dt end
        end
    else
        pot.doneFor = pot.doneFor + dt
        if pot.doneFor > cfg.overcookAfter then pot.penalty = pot.penalty + cfg.overcookPenaltyPerSecond * dt end
    end
end

--- Legger til røretid (sekunder). Satsen er ferdig når det er rørt nok til sammen.
function MethSim.stir(pot, seconds)
    if pot.stage ~= 'raw' then return end
    pot.stirred = pot.stirred + math.max(0, seconds)
    pot.sinceStir = 0
    if pot.stirred >= cfg.cookSeconds then pot.stage = 'done' end
end

function MethSim.purity(pot)
    local p = pot.quality - pot.penalty
    return math.floor(math.max(cfg.minPurity, math.min(100, p)) + 0.5)
end

function MethSim.yield(pot)
    return math.max(1, math.ceil(cfg.maxYield * MethSim.purity(pot) / 100))
end

-- Det klienten får se (renheten er hemmelig).
local function potView(pot)
    if not pot then return nil end
    return {
        stage = pot.stage,
        progress = math.min(100, math.floor(pot.stirred / cfg.cookSeconds * 100)),
        stirring = pot.stirringBy ~= nil,
        burning = pot.stage == 'raw' and not pot.stirringBy and pot.sinceStir > cfg.stirGrace,
        stirIn = pot.stage == 'raw' and not pot.stirringBy and math.max(0, math.floor(cfg.stirGrace - pot.sinceStir)) or nil,
    }
end

---------------------------------------------------------------------------------------------------
-- Hjelpere
---------------------------------------------------------------------------------------------------

local function player(src) return exports.qbx_core:GetPlayer(src) end
local function cidOf(src) local p = player(src) return p and p.PlayerData.citizenid end
local function isPolice(src)
    local job = (player(src) or { PlayerData = {} }).PlayerData.job
    return job and (job.type == 'leo' or job.name == 'police') and job.onduty or false
end
local function isAdmin(src) return IsPlayerAceAllowed(src, 'admin') end

local function pedCoords(src)
    local ped = GetPlayerPed(src)
    return ped and ped ~= 0 and GetEntityCoords(ped) or nil
end
local function near(src, coords, range)
    local c = pedCoords(src)
    return c ~= nil and #(c - coords) <= range
end

local function stationView(st)
    return {
        id = st.id, kind = st.kind, owner = st.owner, coords = st.coords, heading = st.heading,
        pots = st.pots == true, hasPot = st.pot ~= nil, cooking = st.pot ~= nil and st.pot.stage == 'raw',
        tray = st.tray and { amount = st.tray.amount, left = math.max(0, st.tray.readyAt - os.time()), hits = st.tray.hits } or nil,
    }
end

local function broadcast(st)
    TriggerClientEvent('shift_drugs:client:methStation', -1, st.id, st and stationView(st) or nil)
end

-- Gryta sendes bare til de som står ved bordet.
local STATE_RANGE = 15.0
local function sendState(st)
    local pot = potView(st.pot)
    for _, sid in ipairs(GetPlayers()) do
        local s = tonumber(sid)
        local ped = GetPlayerPed(s)
        if ped and ped ~= 0 and #(GetEntityCoords(ped) - st.coords) <= STATE_RANGE then
            TriggerClientEvent('shift_drugs:client:methState', s, st.id, pot)
        end
    end
end

local function hasItem(src, name, n) return (exports.ox_inventory:Search(src, 'count', name) or 0) >= (n or 1) end

---------------------------------------------------------------------------------------------------
-- Steder (faste benker, tanker, hentesteder) fra JSON
---------------------------------------------------------------------------------------------------

local function v3(t) return vec3(t.x + 0.0, t.y + 0.0, t.z + 0.0) end

local function loadLocations()
    local raw = LoadResourceFile(GetCurrentResourceName(), cfg.locationsFile)
    local ok, data = pcall(json.decode, raw or '')
    if not ok or type(data) ~= 'table' then data = {} end
    locations.stations = data.stations or {}
    locations.tanks = data.tanks or {}
    locations.pickups = { acetone = (data.pickups or {}).acetone or {}, pills = (data.pickups or {}).pills or {} }
end

local function saveLocations()
    SaveResourceFile(GetCurrentResourceName(), cfg.locationsFile, json.encode(locations, { indent = true }), -1)
end

local function addFixedStations()
    for id, st in pairs(stations) do if st.kind == 'fixed' then stations[id] = nil end end
    for i, loc in ipairs(locations.stations) do
        local id = 'f' .. i
        stations[id] = { id = id, kind = 'fixed', coords = v3(loc), heading = loc.h or 0.0, lastAlert = 0 }
    end
end

local function locationsView()
    local tanks, pickups = {}, { acetone = {}, pills = {} }
    for i, t in ipairs(locations.tanks) do
        local s = tankState[i] or { stock = cfg.tank.perRefill, refillAt = 0 }
        tanks[i] = { x = t.x, y = t.y, z = t.z, h = t.h, empty = s.stock <= 0 }
    end
    for kind, list in pairs(locations.pickups) do
        for i, p in ipairs(list) do
            pickups[kind][i] = { x = p.x, y = p.y, z = p.z, h = p.h, ready = (pickupState[kind][i] or 0) <= os.time() }
        end
    end
    return { tanks = tanks, pickups = pickups }
end

local function pushLocations() TriggerClientEvent('shift_drugs:client:methLocations', -1, locationsView()) end

---------------------------------------------------------------------------------------------------
-- Oppstart: tabeller + lagrede bord og gryter
---------------------------------------------------------------------------------------------------

local function savePots(st)
    if st.pots then
        MySQL.update('INSERT IGNORE INTO shift_drugs_meth_pots (station) VALUES (?)', { st.id })
    else
        MySQL.update('DELETE FROM shift_drugs_meth_pots WHERE station = ?', { st.id })
    end
end

CreateThread(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS shift_drugs_meth_stations (
            id INT AUTO_INCREMENT PRIMARY KEY,
            owner VARCHAR(50) NOT NULL,
            x FLOAT NOT NULL, y FLOAT NOT NULL, z FLOAT NOT NULL, heading FLOAT NOT NULL DEFAULT 0,
            propane INT NOT NULL DEFAULT 0,
            created TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
            KEY owner (owner)
        )
    ]])
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS shift_drugs_meth_pots (
            station VARCHAR(20) NOT NULL PRIMARY KEY
        )
    ]])
    for _, row in ipairs(MySQL.query.await('SELECT id, owner, x, y, z, heading FROM shift_drugs_meth_stations') or {}) do
        local id = 'p' .. row.id
        stations[id] = { id = id, dbId = row.id, kind = 'placed', owner = row.owner, coords = vec3(row.x, row.y, row.z), heading = row.heading, lastAlert = 0 }
    end
    loadLocations()
    addFixedStations()
    for _, row in ipairs(MySQL.query.await('SELECT station FROM shift_drugs_meth_pots') or {}) do
        if stations[row.station] then stations[row.station].pots = true end
    end
end)

lib.callback.register('shift_drugs:server:methInit', function()
    local list = {}
    for _, st in pairs(stations) do list[#list + 1] = stationView(st) end
    return { stations = list, locations = locationsView() }
end)

---------------------------------------------------------------------------------------------------
-- Bordet: sette ned og pakke sammen
---------------------------------------------------------------------------------------------------

lib.callback.register('shift_drugs:server:placeMethTable', function(src, pos, heading)
    local cid = cidOf(src)
    if not cid or type(pos) ~= 'table' then return false, 'error' end
    if placing[cid] then return false, 'has_table' end
    local coords = vec3(tonumber(pos.x) or 0, tonumber(pos.y) or 0, tonumber(pos.z) or 0)
    if not near(src, coords, 4.0) then return false, 'too_far' end
    if GetVehiclePedIsIn(GetPlayerPed(src), false) ~= 0 then return false, 'in_vehicle' end
    local mine = 0
    for _, st in pairs(stations) do
        if st.owner == cid then mine = mine + 1 end
        if #(st.coords - coords) < 2.5 then return false, 'occupied' end
    end
    if mine >= cfg.maxTablesPerPlayer then return false, 'has_table' end
    if not exports.ox_inventory:RemoveItem(src, cfg.tableItem, 1) then return false, 'no_item' end

    heading = (tonumber(heading) or 0.0) + 0.0
    -- INSERT under yielder: uten låsen kunne to samtidige kall begge passere «har allerede bord».
    placing[cid] = true
    local okIns, dbId = pcall(MySQL.insert.await, 'INSERT INTO shift_drugs_meth_stations (owner, x, y, z, heading) VALUES (?, ?, ?, ?, ?)', { cid, coords.x, coords.y, coords.z, heading })
    placing[cid] = nil
    if not okIns or not dbId then
        exports.ox_inventory:AddItem(src, cfg.tableItem, 1)
        return false, 'error'
    end
    local id = 'p' .. dbId
    stations[id] = { id = id, dbId = dbId, kind = 'placed', owner = cid, coords = coords, heading = heading, lastAlert = 0 }
    broadcast(stations[id])
    return true, id
end)

lib.callback.register('shift_drugs:server:pickupMethTable', function(src, id)
    local st = stations[id]
    if not st or st.kind ~= 'placed' then return false, 'no_table' end
    local police = isPolice(src)
    if cfg.onlyOwnerCanPickup and st.owner ~= cidOf(src) and not police then return false, 'not_owner' end
    if not near(src, st.coords, 3.0) then return false, 'too_far' end
    if st.pots and not police then return false, 'pots' end
    if not exports.ox_inventory:CanCarryItem(src, cfg.tableItem, 1) then return false, 'inventory_full' end
    stations[id] = nil
    MySQL.update('DELETE FROM shift_drugs_meth_stations WHERE id = ?', { st.dbId })
    MySQL.update('DELETE FROM shift_drugs_meth_pots WHERE station = ?', { id })
    TriggerClientEvent('shift_drugs:client:methStation', -1, id, nil)
    exports.ox_inventory:AddItem(src, cfg.tableItem, 1)
    if st.pots then exports.ox_inventory:AddItem(src, cfg.potsItem, 1) end -- politiet tar utstyret i beslag
    return true, police and st.owner ~= cidOf(src)
end)

---------------------------------------------------------------------------------------------------
-- Ved bordet (alle som står der kan hjelpe til)
---------------------------------------------------------------------------------------------------

local ACT_RANGE = 3.0

local function at(src, id)
    local st = stations[id]
    if not st or not near(src, st.coords, ACT_RANGE) then return nil end
    return st
end

lib.callback.register('shift_drugs:server:methPlacePots', function(src, id)
    local st = at(src, id)
    if not st then return false, 'too_far' end
    if st.pots then return false, 'already' end
    if not exports.ox_inventory:RemoveItem(src, cfg.potsItem, 1) then return false, 'no_pots' end
    st.pots = true
    savePots(st)
    broadcast(st)
    return true
end)

lib.callback.register('shift_drugs:server:methUnmountPots', function(src, id)
    local st = at(src, id)
    if not st or not st.pots then return false, 'too_far' end
    if st.pot or st.tray then return false, 'busy' end
    if not exports.ox_inventory:CanCarryItem(src, cfg.potsItem, 1) then return false, 'inventory_full' end
    st.pots = false
    savePots(st)
    exports.ox_inventory:AddItem(src, cfg.potsItem, 1)
    broadcast(st)
    return true
end)

--- Lager Crude Botanical Extract av råvarene. Korrodert litium gir dårligere extract.
lib.callback.register('shift_drugs:server:methMakeExtract', function(src, id)
    local st = at(src, id)
    if not st or not st.pots then return false, 'too_far' end
    local now = GetGameTimer()
    if lastExtract[src] and now - lastExtract[src] < cfg.extractMs * 0.8 then return false, 'slow' end
    local use = {}
    for _, part in ipairs(cfg.extractRecipe) do
        local found
        for _, item in ipairs(part.items) do
            if hasItem(src, item, part.count) then found = item break end
        end
        if not found then return false, 'missing', part.count, part.label end
        use[#use + 1] = { item = found, count = part.count }
    end
    if not exports.ox_inventory:CanCarryItem(src, cfg.extractItem, 1) then return false, 'inventory_full' end
    local dirty = false
    for i, u in ipairs(use) do
        if not exports.ox_inventory:RemoveItem(src, u.item, u.count) then
            for j = 1, i - 1 do exports.ox_inventory:AddItem(src, use[j].item, use[j].count) end
            return false, 'error'
        end
        if u.item == 'lithium_dirty' then dirty = true end
    end
    lastExtract[src] = now
    local quality = dirty and cfg.extractQuality.dirty or cfg.extractQuality.clean
    exports.ox_inventory:AddItem(src, cfg.extractItem, 1, { quality = quality })
    return true, quality
end)

--- Heller extracten i gryta. Kvaliteten tas fra item-ets metadata.
lib.callback.register('shift_drugs:server:methAddExtract', function(src, id)
    local st = at(src, id)
    if not st or not st.pots then return false, 'too_far' end
    if st.pot then return false, 'busy' end
    if st.tray then return false, 'tray' end
    local slots = exports.ox_inventory:Search(src, 'slots', cfg.extractItem) or {}
    local slot = slots[1]
    if not slot then return false, 'no_extract' end
    if not exports.ox_inventory:RemoveItem(src, cfg.extractItem, 1, slot.metadata, slot.slot) then return false, 'no_extract' end
    local quality = tonumber(slot.metadata and slot.metadata.quality) or cfg.extractQuality.clean
    st.pot = MethSim.newPot(quality)
    broadcast(st)
    sendState(st)
    return true
end)

--- Røring: start og stopp. Serveren regner tiden selv (maks stirMaxSeconds per runde).
lib.callback.register('shift_drugs:server:methStirStart', function(src, id)
    local st = at(src, id)
    if not st or not st.pot or st.pot.stage ~= 'raw' then return false, 'no_pot' end
    local pot = st.pot
    if pot.stirringBy and pot.stirringBy ~= src and GetPlayerName(pot.stirringBy) then return false, 'busy' end
    pot.stirringBy, pot.stirStart = src, GetGameTimer()
    sendState(st)
    return true
end)

lib.callback.register('shift_drugs:server:methStirStop', function(src, id)
    local st = stations[id]
    local pot = st and st.pot
    if not pot or pot.stirringBy ~= src then return false end
    local seconds = math.min(cfg.stirMaxSeconds, (GetGameTimer() - pot.stirStart) / 1000)
    pot.stirringBy, pot.stirStart = nil, nil
    if near(src, st.coords, ACT_RANGE + 1.0) then MethSim.stir(pot, seconds) end
    broadcast(st)
    sendState(st)
    return true, pot.stage
end)

lib.callback.register('shift_drugs:server:methDump', function(src, id)
    local st = at(src, id)
    if not st or not st.pot then return false end
    st.pot = nil
    broadcast(st)
    sendState(st)
    return true
end)

--- Heller den ferdige satsen over på brettet.
lib.callback.register('shift_drugs:server:methToTray', function(src, id)
    local st = at(src, id)
    if not st or not st.pot or st.pot.stage ~= 'done' then return false, 'not_done' end
    if st.tray then return false, 'tray' end
    st.tray = { amount = MethSim.yield(st.pot), purity = MethSim.purity(st.pot), readyAt = os.time() + cfg.coolingSeconds, hits = 0 }
    st.pot = nil
    broadcast(st)
    sendState(st)
    return true, st.tray.amount
end)

--- Ett slag med hammeren. Siste slag gir metamfetaminen.
lib.callback.register('shift_drugs:server:methSmash', function(src, id)
    local st = stations[id]
    if not st or not st.tray then return false, 'empty' end
    if not near(src, st.coords, ACT_RANGE) then return false, 'too_far' end
    if os.time() < st.tray.readyAt then return false, 'hot' end
    local now = GetGameTimer()
    if st.tray.lastHit and now - st.tray.lastHit < 300 then return false, 'slow' end
    st.tray.lastHit = now
    st.tray.hits = st.tray.hits + 1
    if st.tray.hits < cfg.smashHits then
        broadcast(st)
        return true, 'hit', st.tray.hits
    end
    if not exports.ox_inventory:CanCarryItem(src, cfg.outputItem, st.tray.amount) then
        st.tray.hits = st.tray.hits - 1
        return false, 'inventory_full'
    end
    local amount, purity = st.tray.amount, st.tray.purity
    st.tray = nil
    exports.ox_inventory:AddItem(src, cfg.outputItem, amount)
    broadcast(st)
    return true, 'done', amount, purity
end)

---------------------------------------------------------------------------------------------------
-- Gryta lever selv om du går fra den: tikk + politi
---------------------------------------------------------------------------------------------------

local function policeCheck(st)
    local pol = cfg.police
    if os.time() - (st.lastAlert or 0) < pol.cooldownSeconds then return end
    local seen = 0
    for _, ped in ipairs(GetAllPeds()) do
        if not IsPedAPlayer(ped) and #(GetEntityCoords(ped) - st.coords) <= pol.pedRadius then seen = seen + 1 end
    end
    local chance = math.min(pol.maxChance, 1 - (1 - pol.chancePerPed) ^ seen)
    if seen == 0 or math.random() > chance then return end
    st.lastAlert = os.time()
    local a, r = math.random() * math.pi * 2, math.random() * pol.offset
    TriggerEvent('ps-dispatch:server:notify', {
        message = 'Kjemisk røyk',
        codeName = 'methlab',
        code = '10-31',
        icon = 'fas fa-smog',
        priority = 2,
        information = 'Vitner melder om røyk og sterk kjemisk lukt.',
        coords = vec3(st.coords.x + math.cos(a) * r, st.coords.y + math.sin(a) * r, st.coords.z),
        alert = { radius = 80, sprite = 636, color = 1, scale = 1.2, length = 2, sound = 'Lose_1st', sound2 = 'GTAO_FM_Events_Soundset', offset = true, flash = true },
        jobs = { 'leo' },
    })
end

function MethSim.tickAll(dt)
    for _, st in pairs(stations) do
        local pot = st.pot
        if pot then
            -- Den som rører, må stå ved gryta (logger ut / går bort = slutter å røre).
            if pot.stirringBy and (not GetPlayerName(pot.stirringBy) or not near(pot.stirringBy, st.coords, ACT_RANGE + 1.0)) then
                pot.stirringBy, pot.stirStart = nil, nil
            end
            MethSim.step(pot, dt)
            if pot.stage == 'raw' then
                st.policeTimer = (st.policeTimer or 0) + dt
                if st.policeTimer >= cfg.police.checkEverySeconds then
                    st.policeTimer = 0
                    policeCheck(st)
                end
            end
            sendState(st)
        end
    end
end

CreateThread(function()
    while true do
        Wait(math.floor(TICK * 1000))
        MethSim.tickAll(TICK)
    end
end)

AddEventHandler('playerDropped', function()
    lastExtract[source] = nil
    lastOpen[source] = nil
end)

---------------------------------------------------------------------------------------------------
-- Innsamling: bilbatterier, ammoniakktanker og hentesteder
---------------------------------------------------------------------------------------------------

lib.callback.register('shift_drugs:server:methWreck', function(src, pos, model)
    local w = model and cfg.battery.wrecks[model]
    if not w or type(pos) ~= 'table' then return false, 'error' end
    local cid = cidOf(src)
    if not cid then return false, 'error' end
    local coords = vec3(tonumber(pos.x) or 0, tonumber(pos.y) or 0, tonumber(pos.z) or 0)
    if not near(src, coords, 6.0) then return false, 'too_far' end

    -- Serveren kjenner ikke vrakene, så posisjonen kommer fra klienten. Cellene er derfor grove
    -- (ikke ett vrak = én meter), og hver spiller har egen pause og timegrense slik at man ikke
    -- kan flytte posisjonen en meter om gangen og få uendelig med batterier.
    local cell = cfg.battery.cellSize or 15
    local key = ('%d:%d'):format(math.floor(coords.x / cell), math.floor(coords.y / cell))
    if (wreckCooldown[key] or 0) > os.time() then return false, 'searched' end

    local mine = wreckByCid[cid] or { last = 0, stamps = {} }
    wreckByCid[cid] = mine
    local t = os.time()
    if t - mine.last < (cfg.battery.playerCooldown or 30) then return false, 'tired' end
    local keep = {}
    for _, stamp in ipairs(mine.stamps) do if t - stamp < 3600 then keep[#keep + 1] = stamp end end
    mine.stamps = keep
    if #keep >= (cfg.battery.maxPerHour or 10) then return false, 'tired' end

    mine.last = t
    wreckCooldown[key] = t + w.cooldown
    if math.random() > w.chance then return false, 'nothing' end
    if not exports.ox_inventory:AddItem(src, cfg.battery.item, 1) then return false, 'inventory_full' end
    mine.stamps[#mine.stamps + 1] = t
    return true
end)

--- Åpner et bilbatteri. passed = om minispillet gikk bra (ellers ødelegges batteriet).
lib.callback.register('shift_drugs:server:methOpenBattery', function(src, passed)
    -- Åpningen tar openMs + minispill hos klienten; raskere kall er ikke fra et ekte forsøk.
    local now = GetGameTimer()
    if lastOpen[src] and now - lastOpen[src] < cfg.battery.openMs * 0.6 then return false, 'slow' end
    if not exports.ox_inventory:RemoveItem(src, cfg.battery.item, 1) then return false, 'no_battery' end
    lastOpen[src] = now
    if passed ~= true then return true, nil end
    local item = math.random() <= cfg.battery.cleanChance and 'lithium' or 'lithium_dirty'
    exports.ox_inventory:AddItem(src, item, 1)
    return true, item
end)

--- Indeksen fra klienten gjøres om til et heltall. Uten det var «1», 1 og 1.0 tre ulike nøkler i
--- tankState/pickupState, og man kunne tappe/plukke igjen og igjen ved å variere skrivemåten.
local function cleanIndex(index)
    return math.tointeger(tonumber(index))
end

lib.callback.register('shift_drugs:server:methTank', function(src, index)
    index = cleanIndex(index)
    local t = index and locations.tanks[index]
    if not t or not near(src, v3(t), 4.0) then return false, 'too_far' end
    local s = tankState[index] or { stock = cfg.tank.perRefill, refillAt = 0 }
    tankState[index] = s
    if s.stock <= 0 then
        if os.time() < s.refillAt then return false, 'empty', s.refillAt - os.time() end
        s.stock = cfg.tank.perRefill
    end
    if not exports.ox_inventory:CanCarryItem(src, cfg.tank.item, 1) then return false, 'inventory_full' end
    s.stock = s.stock - 1
    if s.stock <= 0 then s.refillAt = os.time() + cfg.tank.refillMinutes * 60 pushLocations() end
    exports.ox_inventory:AddItem(src, cfg.tank.item, 1)
    return true, s.stock
end)

lib.callback.register('shift_drugs:server:methPickup', function(src, kind, index)
    index = cleanIndex(index)
    local def = type(kind) == 'string' and cfg.pickups[kind]
    local list = def and locations.pickups[kind]
    local p = list and index and list[index]
    if not def or not p or not near(src, v3(p), 3.0) then return false, 'too_far' end
    if (pickupState[kind][index] or 0) > os.time() then return false, 'gone' end
    local amount = math.random(def.amount[1], def.amount[2])
    if not exports.ox_inventory:CanCarryItem(src, def.item, amount) then return false, 'inventory_full' end
    pickupState[kind][index] = os.time() + def.respawnMinutes * 60
    exports.ox_inventory:AddItem(src, def.item, amount)
    pushLocations()
    SetTimeout(def.respawnMinutes * 60 * 1000 + 500, pushLocations)
    return true, amount
end)

---------------------------------------------------------------------------------------------------
-- Oppsett i spillet (/methoppsett): legg til eller fjern steder der du står
---------------------------------------------------------------------------------------------------

local KINDS = { station = true, tank = true, acetone = true, pills = true }

lib.callback.register('shift_drugs:server:methLocationAdd', function(src, kind, pos, heading)
    if not isAdmin(src) or not KINDS[kind] or type(pos) ~= 'table' then return false end
    local entry = { x = tonumber(pos.x) or 0, y = tonumber(pos.y) or 0, z = tonumber(pos.z) or 0, h = tonumber(heading) or 0 }
    if not near(src, v3(entry), 5.0) then return false end
    if kind == 'station' then locations.stations[#locations.stations + 1] = entry
    elseif kind == 'tank' then locations.tanks[#locations.tanks + 1] = entry
    else locations.pickups[kind][#locations.pickups[kind] + 1] = entry end
    saveLocations()
    if kind == 'station' then
        addFixedStations()
        local id = 'f' .. #locations.stations
        broadcast(stations[id])
    else
        pushLocations()
    end
    return true
end)

lib.callback.register('shift_drugs:server:methLocationRemove', function(src)
    if not isAdmin(src) then return false end
    local c = pedCoords(src)
    if not c then return false end
    local best, bestList, bestIdx, bestKind = 3.0, nil, nil, nil
    local function scan(list, kind)
        for i, e in ipairs(list) do
            local d = #(v3(e) - c)
            if d < best then best, bestList, bestIdx, bestKind = d, list, i, kind end
        end
    end
    scan(locations.stations, 'station')
    scan(locations.tanks, 'tank')
    scan(locations.pickups.acetone, 'acetone')
    scan(locations.pickups.pills, 'pills')
    if not bestList then return false end
    if bestKind == 'station' then
        for i = 1, #locations.stations do TriggerClientEvent('shift_drugs:client:methStation', -1, 'f' .. i, nil) end
    end
    table.remove(bestList, bestIdx)
    saveLocations()
    if bestKind == 'station' then
        addFixedStations()
        for _, st in pairs(stations) do if st.kind == 'fixed' then broadcast(st) end end
    else
        pushLocations()
    end
    return true, bestKind
end)


