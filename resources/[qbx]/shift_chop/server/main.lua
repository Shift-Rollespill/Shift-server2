local pools = {}          -- [nivå] = { { model, label, type, level } ... }
local working = {}        -- [src] = { netId, part, index, startedAt } (del som skrus av / skrap-søk)
local chopped = {}        -- [bil-entitet] = { src, at } hogde biler som venter på skrap-søk

-- ---------------------------------------------------------------------------
-- Hjelpere
-- ---------------------------------------------------------------------------
local function now() return os.time() end

local function getPlayer(src)
    return exports.qbx_core:GetPlayer(src)
end

local function levelFor(xp)
    local level = 1
    for i, def in ipairs(Config.Levels) do
        if xp >= def.xp then level = i end
    end
    return level
end

local function notify(src, kind, text)
    TriggerClientEvent('ox_lib:notify', src, { type = kind, title = Config.Name, description = text })
end

-- Bilbilde fra uz_AutoShot (lastet opp til CDN). Appen faller tilbake til
-- FiveM sine bilder av vanlige GTA-biler, og til slutt en tegning.
local photoIndex, photoLoadedAt = nil, 0
local function vehicleImage(model)
    if not photoIndex or now() - photoLoadedAt > 60 then
        local ok, data = pcall(json.decode, LoadResourceFile('uz_AutoShot', 'image-index.json') or '{}')
        photoIndex = ok and type(data) == 'table' and data or {}
        photoLoadedAt = now()
    end
    return photoIndex['vehicles/' .. model .. '.png']
end

-- ---------------------------------------------------------------------------
-- Database
-- ---------------------------------------------------------------------------
local profiles = {}  -- cache [citizenid] = { xp, delivered, parts, earned, since }

CreateThread(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `shift_chop_players` (
            `citizenid` VARCHAR(50) NOT NULL,
            `xp` INT NOT NULL DEFAULT 0,
            `delivered` INT NOT NULL DEFAULT 0,
            `parts` INT NOT NULL DEFAULT 0,
            `earned` BIGINT NOT NULL DEFAULT 0,
            `since` INT NOT NULL DEFAULT 0,
            PRIMARY KEY (`citizenid`)
        )
    ]])
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `shift_chop_history` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `citizenid` VARCHAR(50) NOT NULL,
            `vehicle` VARCHAR(60) NOT NULL,
            `cash` INT NOT NULL DEFAULT 0,
            `materials` VARCHAR(255) NULL,
            `xp` INT NOT NULL DEFAULT 0,
            `created_at` INT NOT NULL,
            PRIMARY KEY (`id`),
            INDEX (`citizenid`)
        )
    ]])
    -- Løpenummer for oppdragene («Oppdrag nr. 12»).
    MySQL.query.await('ALTER TABLE shift_chop_players ADD COLUMN IF NOT EXISTS `order_no` INT NOT NULL DEFAULT 0')
end)

local function getProfile(citizenid)
    if profiles[citizenid] then return profiles[citizenid] end
    local row = MySQL.single.await('SELECT * FROM shift_chop_players WHERE citizenid = ?', { citizenid })
    if not row then
        row = { xp = 0, delivered = 0, parts = 0, earned = 0, since = now() }
        MySQL.insert.await('INSERT INTO shift_chop_players (citizenid, since) VALUES (?, ?)', { citizenid, row.since })
    end
    profiles[citizenid] = { xp = row.xp, delivered = row.delivered, parts = row.parts, earned = tonumber(row.earned) or 0, since = row.since, orderNo = row.order_no or 0 }
    return profiles[citizenid]
end

local function saveProfile(citizenid)
    local p = profiles[citizenid]
    if not p then return end
    MySQL.update.await('UPDATE shift_chop_players SET xp = ?, delivered = ?, parts = ?, earned = ? WHERE citizenid = ?',
        { p.xp, p.delivered, p.parts, p.earned, citizenid })
end

-- ---------------------------------------------------------------------------
-- Biler: de som faktisk kjører i trafikken (shift_traffic_addons)
-- ---------------------------------------------------------------------------
-- Tilleggsbilene (config.json): modellene og navnet på trafikkgruppen deres.
local function addonConfig()
    local raw = LoadResourceFile(Config.TrafficResource, 'config.json')
    local ok, data = pcall(json.decode, raw or '')
    if ok and type(data) == 'table' and type(data.models) == 'table' then return data.models, data.groupName end
    return {}, nil
end

-- Kjøretøygruppene i popgroups.ymt: [gruppe] = { modell, ... } (en bil kan stå
-- flere ganger i en gruppe; da velges den oftere).
local function vehicleGroups()
    local raw = LoadResourceFile(Config.TrafficResource, 'popgroups.ymt')
    local start = raw and raw:find('<vehGroups>', 1, true)
    if not start then return nil end
    local groups = {}
    for name, body in raw:sub(start):gmatch('<Item>%s*<Name>([%w_]+)</Name>(.-)</models>') do
        local list = {}
        for model in body:gmatch('<Name>([^<]+)</Name>') do list[#list + 1] = model:lower() end
        groups[name] = list
    end
    return groups
end

-- Hvor ofte hver bil spawner. popcycle.dat har én linje per sone og tid på
-- døgnet med maks antall biler og vekten til hver trafikkgruppe («cars ...»).
-- En bils andel = maks biler × gruppens andel av vektene / antall biler i
-- gruppen, summert over alle linjer. I flerspiller brukes gruppenes _MP-utgave.
-- Bare de vanlige trafikkgruppene (counted) teller; spesialgrupper som
-- VEH_RARE og Nord-Yankton gir biler man i praksis aldri ser.
local function spawnFrequency(groups, counted)
    local raw = LoadResourceFile(Config.TrafficResource, 'popcycle.dat')
    if not raw then return nil end
    local freq = {}
    for line in raw:gmatch('[^\r\n]+') do
        local cars = line:find(' cars ', 1, true)
        if cars and not line:match('^%s*//') then
            local fields = {}
            for word in line:sub(1, cars):gmatch('%S+') do fields[#fields + 1] = word end
            local maxCars = tonumber(fields[3]) or 0
            local weights, total = {}, 0
            for name, weight in line:sub(cars + 6):gmatch('([%w_]+)%s+(%d+)') do
                local group = groups[name .. '_MP'] and (name .. '_MP') or name
                weight = tonumber(weight) or 0
                if groups[group] and #groups[group] > 0 and weight > 0 then
                    weights[#weights + 1] = { group = group, weight = weight }
                    total = total + weight
                end
            end
            if total > 0 and maxCars > 0 then
                for _, entry in ipairs(weights) do
                    local list = counted[entry.group] and groups[entry.group] or {}
                    local share = maxCars * entry.weight / total / #list
                    for _, model in ipairs(list) do freq[model] = (freq[model] or 0) + share end
                end
            end
        end
    end
    return freq
end

-- Navn fra qbx_core kan ha tegn som ikke er gyldig UTF-8 (f.eks. Ü i Latin-1).
local function cleanLabel(text)
    text = tostring(text or ''):gsub('^%s+', ''):gsub('%s+$', '')
    if not utf8.len(text) then text = text:gsub('[\128-\255]', '') end
    return text
end

local function buildPools()
    pools = {}
    for i = 1, #Config.Levels do pools[i] = {} end
    local groups = vehicleGroups()
    local addonList, addonGroup = addonConfig()
    local counted = {}
    if addonGroup then counted[addonGroup] = true end
    for _, name in ipairs(Config.TrafficGroups) do
        counted[name], counted[name .. '_MP'] = true, true
    end
    local freq = groups and spawnFrequency(groups, counted)
    if not freq then
        print(('[shift_chop] Fant ikke popgroups.ymt/popcycle.dat i %s; ingen biler til oppdragene.'):format(Config.TrafficResource))
        return
    end
    local addon = {}
    for _, model in ipairs(addonList) do addon[model:lower()] = true end

    -- Biler som kan bli oppdrag: tilleggsbiler, tillatte klasser, eller i Config.Vehicles.
    local list = {}
    for model, f in pairs(freq) do
        if not Config.ExcludeModels[model] then
            local def = Config.Vehicles[model]
            local qbx = exports.qbx_core:GetVehiclesByName(model)
            local class = qbx and Config.Classes[qbx.category]
            if (def or class or addon[model]) and (def or qbx) then
                list[#list + 1] = {
                    model = model,
                    freq = f,
                    label = def and def.label
                        or cleanLabel((qbx.brand and qbx.brand ~= '' and (qbx.brand .. ' ') or '') .. (qbx.name or model)),
                    type = def and def.type or class and class.type or 'BIL',
                    addon = addon[model] == true,
                    price = qbx and tonumber(qbx.price) or 0,
                    fixed = def and def.level
                }
            end
        end
    end

    -- Flest spawn = nivå 1, færrest = høyeste nivå. Biler som spawner mye
    -- sjeldnere enn en vanlig bil (Config.MinSpawn × medianen) tas ikke med.
    table.sort(list, function(a, b)
        if a.freq ~= b.freq then return a.freq > b.freq end
        return a.model < b.model
    end)
    local median = #list > 0 and list[math.ceil(#list / 2)].freq or 0
    local tooRare = {}
    for i = #list, 1, -1 do
        if list[i].freq < median * Config.MinSpawn and not list[i].fixed then
            tooRare[#tooRare + 1] = list[i].model
            table.remove(list, i)
        end
    end
    if #tooRare > 0 then
        print(('[shift_chop] For sjeldne i trafikken, ikke med: %s'):format(table.concat(tooRare, ', ')))
    end
    -- Like mange biler på hvert nivå, så alle nivåer har nok biler til en full
    -- tavle med nye biler hvert minutt. Biler som spawner like ofte (f.eks.
    -- tilleggsbilene) sorteres etter pris: billigst på lavest nivå.
    table.sort(list, function(a, b)
        if a.freq ~= b.freq then return a.freq > b.freq end
        if a.price ~= b.price then return a.price < b.price end
        return a.model < b.model
    end)
    local levels, n = #Config.Levels, #list
    for i, vehicle in ipairs(list) do
        local level = math.min(levels, 1 + math.floor((i - 1) * levels / n))
        vehicle.level = math.max(1, math.min(levels, vehicle.fixed or level))
        local pool = pools[vehicle.level]
        pool[#pool + 1] = vehicle
    end

    local counts = {}
    for i, pool in ipairs(pools) do counts[#counts + 1] = ('nivå %d: %d'):format(i, #pool) end
    print(('[shift_chop] %d biler fra trafikken, nivå etter hvor ofte de spawner - %s'):format(n, table.concat(counts, ', ')))
end

-- ---------------------------------------------------------------------------
-- Biler til oppdragene
-- ---------------------------------------------------------------------------
local function pick(list) return list[math.random(1, #list)] end

-- Velger en bil som ikke allerede er i et annet oppdrag (taken), og helst ikke
-- en fra recent. Mest biler fra eget nivå; resten fordelt
-- likt på alle nivåene under (Config.OwnLevelShare).
local function pickVehicle(playerLevel, taken, recent)
    if not pools[1] then return nil end   -- bilene er ikke lest inn ennå
    local level = playerLevel
    if playerLevel > 1 and math.random() * 100 >= Config.OwnLevelShare then
        level = math.random(1, playerLevel - 1)
    end
    -- Rekkefølge: valgt nivå, så de andre nivåene man har tilgang til (eget og
    -- under). Biler fra forrige runde brukes bare hvis ingen andre er ledige,
    -- og nivåene over bare hvis alt annet er brukt opp.
    local allowed, above = { level }, {}
    for l = playerLevel, 1, -1 do if l ~= level then allowed[#allowed + 1] = l end end
    for l = playerLevel + 1, #pools do above[#above + 1] = l end
    local function first(levels, allowRecent)
        for _, l in ipairs(levels) do
            local list = {}
            for _, vehicle in ipairs(pools[l]) do
                -- Sjekker også navnet: to modeller av samme bil (f.eks. hela/hela2) ser like ut.
                local used = taken[vehicle.model] or taken[vehicle.label]
                local seen = recent[vehicle.model] or recent[vehicle.label]
                if not used and (allowRecent or not seen) then list[#list + 1] = vehicle end
            end
            if #list > 0 then return pick(list) end
        end
    end
    return first(allowed, false) or first(allowed, true) or first(above, false) or first(above, true)
end

-- ---------------------------------------------------------------------------
-- Oppdrag («Parts manifest»): hver spiller har Config.Orders.active oppdrag.
-- Et oppdrag: samle deler (collect) + hogg én bestemt bil (chop). Delene
-- leveres litt og litt; når alt er levert er oppdraget fullført og
-- belønningen kan hentes. Lagres i databasen (varer i opptil ett døgn).
-- ---------------------------------------------------------------------------
local orderCache = {}   -- [citizenid] = { order, ... }

CreateThread(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `shift_chop_orders` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `citizenid` VARCHAR(50) NOT NULL,
            `number` INT NOT NULL,
            `data` LONGTEXT NOT NULL,
            `state` VARCHAR(10) NOT NULL DEFAULT 'active',
            `created_at` INT NOT NULL,
            `expires_at` INT NOT NULL,
            `replace_at` INT NULL DEFAULT NULL,
            PRIMARY KEY (`id`),
            INDEX (`citizenid`)
        )
    ]])
end)

local function saveOrder(order)
    MySQL.update.await('UPDATE shift_chop_orders SET data = ?, state = ?, replace_at = ? WHERE id = ?',
        { json.encode(order.data), order.state, order.replaceAt, order.id })
end

local function loadOrders(cid)
    if orderCache[cid] then return orderCache[cid] end
    local list = {}
    for _, row in ipairs(MySQL.query.await('SELECT * FROM shift_chop_orders WHERE citizenid = ? ORDER BY number', { cid }) or {}) do
        local ok, data = pcall(json.decode, row.data)
        if ok and type(data) == 'table' then
            list[#list + 1] = { id = row.id, number = row.number, data = data, state = row.state,
                createdAt = row.created_at, expiresAt = row.expires_at, replaceAt = row.replace_at }
        end
    end
    orderCache[cid] = list
    return list
end

local function orderFilled(order)
    for _, c in ipairs(order.data.collect) do
        if c.have < c.need then return false end
    end
    return order.data.chop.have >= 1
end

-- Nytt oppdrag for spillerens nivå. taken = biler som alt er i andre oppdrag.
local function generateOrder(cid, level, taken, avoid)
    local vehicle = pickVehicle(level, taken, avoid or {})
    if not vehicle then return nil end
    local cfg = Config.Orders
    local levelDef = Config.Levels[level]

    -- Hvilke deler, og hvor mange (flere på høyere nivå).
    local keys = {}
    for key in pairs(cfg.collect) do keys[#keys + 1] = key end
    table.sort(keys)
    for i = #keys, 2, -1 do local j = math.random(1, i) keys[i], keys[j] = keys[j], keys[i] end
    local collect, value, xp = {}, 0, 0
    for i = 1, math.random(cfg.collectTypes[1], cfg.collectTypes[2]) do
        local key = keys[i]
        local range = cfg.collect[key]
        local need = math.floor(math.random(range[1], range[2]) * (1 + (level - 1) * cfg.scale) + 0.5)
        collect[#collect + 1] = { key = key, need = need, have = 0 }
        value = value + Config.Parts[key].value * need
        xp = xp + Config.Parts[key].xp * need
    end
    table.sort(collect, function(a, b)
        local ia, ib
        for i, k in ipairs(Config.PartOrder) do if k == a.key then ia = i end if k == b.key then ib = i end end
        return ia < ib
    end)

    -- Bilen som skal hogges: sjeldnere biler er verdt mer.
    local carFactor = 1 + (vehicle.level - 1) * 0.15
    value = (value + cfg.chopValue * carFactor) * levelDef.mult
    xp = math.floor(xp + cfg.chopXp * carFactor)

    local cash = math.floor(value * cfg.cashShare * (1 + levelDef.bonus / 100) / 10) * 10
    local materialKeys = {}
    for key in pairs(Config.Materials) do materialKeys[#materialKeys + 1] = key end
    table.sort(materialKeys)
    for i = #materialKeys, 2, -1 do local j = math.random(1, i) materialKeys[i], materialKeys[j] = materialKeys[j], materialKeys[i] end
    local materials = {}
    local count = math.random(2, 3)
    for i = 1, count do
        local key = materialKeys[i]
        materials[#materials + 1] = { key = key, amount = math.max(5, math.floor(value * cfg.materialShare / count / Config.Materials[key].value)) }
    end

    local profile = getProfile(cid)
    profile.orderNo = (profile.orderNo or 0) + 1
    MySQL.update.await('UPDATE shift_chop_players SET order_no = ? WHERE citizenid = ?', { profile.orderNo, cid })

    local data = {
        model = vehicle.model, label = vehicle.label, type = vehicle.type, carLevel = vehicle.level,
        collect = collect, chop = { have = 0 }, cash = cash, materials = materials, xp = xp
    }
    local t = now()
    local expires = t + cfg.expireHours * 3600
    local id = MySQL.insert.await('INSERT INTO shift_chop_orders (citizenid, number, data, state, created_at, expires_at) VALUES (?, ?, ?, ?, ?, ?)',
        { cid, profile.orderNo, json.encode(data), 'active', t, expires })
    if not id then return nil end
    return { id = id, number = profile.orderNo, data = data, state = 'active', createdAt = t, expiresAt = expires }
end

-- Fjerner utløpte og ferdig hentede oppdrag, og fyller opp til Config.Orders.active.
local function ensureOrders(cid, level)
    local list = loadOrders(cid)
    local t = now()
    for i = #list, 1, -1 do
        local o = list[i]
        local gone = (o.state == 'active' and t >= o.expiresAt and not orderFilled(o)) or (o.state == 'claimed' and o.replaceAt and t >= o.replaceAt)
        if gone then
            MySQL.update.await('DELETE FROM shift_chop_orders WHERE id = ?', { o.id })
            table.remove(list, i)
        end
    end
    if not pools[1] then return list end
    local taken = {}
    for _, o in ipairs(list) do taken[o.data.model], taken[o.data.label] = true, true end
    -- Forskjellige spillere får forskjellige biler så langt det går.
    local avoid = {}
    for otherCid, orders in pairs(orderCache) do
        if otherCid ~= cid then
            for _, o in ipairs(orders) do
                if o.state == 'active' then avoid[o.data.model], avoid[o.data.label] = true, true end
            end
        end
    end
    local guard = 0
    while #list < Config.Orders.active and guard < Config.Orders.active * 2 do
        guard = guard + 1
        local order = generateOrder(cid, level, taken, avoid)
        if not order then break end
        taken[order.data.model], taken[order.data.label] = true, true
        list[#list + 1] = order
    end
    table.sort(list, function(a, b) return a.number < b.number end)
    return list
end

-- ---------------------------------------------------------------------------
-- Tilstand til appen
-- ---------------------------------------------------------------------------
local function serializeOrder(o)
    local d = o.data
    local collect = {}
    for _, c in ipairs(d.collect) do
        local part = Config.Parts[c.key]
        collect[#collect + 1] = { key = c.key, label = part and part.collect or c.key, need = c.need, have = c.have }
    end
    local materials = {}
    for _, m in ipairs(d.materials) do
        materials[#materials + 1] = { key = m.key, label = Config.Materials[m.key] and Config.Materials[m.key].label or m.key, amount = m.amount }
    end
    local filled = orderFilled(o)
    return {
        id = o.id,
        number = o.number,
        model = d.model,
        label = d.label,
        class = d.type,
        collect = collect,
        chop = { have = d.chop.have, need = 1 },
        cash = d.cash,
        materials = materials,
        xp = d.xp,
        state = o.state == 'claimed' and 'claimed' or (filled and 'filled' or 'active'),
        expiresIn = math.max(0, o.expiresAt - now()),
        replaceIn = o.replaceAt and math.max(0, o.replaceAt - now()) or nil,
        image = vehicleImage(d.model)
    }
end

local function buildState(src)
    local player = getPlayer(src)
    if not player then return nil end
    local cid = player.PlayerData.citizenid
    local profile = getProfile(cid)
    local level = levelFor(profile.xp)
    local def = Config.Levels[level]
    local nextDef = Config.Levels[level + 1]

    local orders = {}
    for _, o in ipairs(ensureOrders(cid, level)) do orders[#orders + 1] = serializeOrder(o) end

    local ped = GetPlayerPed(src)
    local pos = ped and ped ~= 0 and GetEntityCoords(ped)
    local locations = {}
    for i, loc in ipairs(Config.Locations) do
        locations[#locations + 1] = {
            index = i, label = loc.label, area = loc.area, note = loc.note,
            distance = pos and math.floor(#(pos - loc.coords)) or nil
        }
    end

    return {
        name = Config.Name,
        place = Config.Place,
        orders = orders,
        locations = locations,
        level = { level = level, xp = profile.xp, levelXp = def.xp, nextXp = nextDef and nextDef.xp or nil, mult = def.mult }
    }
end

local function atMachine(src)
    return GetResourceState('shift_fruitos') == 'started' and exports.shift_fruitos:PlayerHasApp(src, 'chop')
end
local NOT_AT_MACHINE = 'Du må sitte ved en PC på ' .. Config.Name .. '.'

local function findOrder(cid, orderId)
    for _, o in ipairs(loadOrders(cid)) do
        if o.id == tonumber(orderId) then return o end
    end
end

lib.callback.register('shift_chop:getState', function(src)
    return buildState(src)
end)

-- Lever deler: tar det oppdraget mangler fra sekken (så mye man har).
lib.callback.register('shift_chop:giveItems', function(src, orderId)
    local player = getPlayer(src)
    if not player or not atMachine(src) then return { ok = false, message = NOT_AT_MACHINE } end
    local cid = player.PlayerData.citizenid
    local order = findOrder(cid, orderId)
    if not order or order.state ~= 'active' or now() >= order.expiresAt then
        return { ok = false, message = 'Oppdraget er ikke aktivt lenger.', state = buildState(src) }
    end
    local given = 0
    for _, c in ipairs(order.data.collect) do
        local missing = c.need - c.have
        local part = Config.Parts[c.key]
        if missing > 0 and part and part.item then
            local count = math.min(missing, exports.ox_inventory:Search(src, 'count', part.item) or 0)
            if count > 0 and exports.ox_inventory:RemoveItem(src, part.item, count) then
                c.have = c.have + count
                given = given + count
            end
        end
    end
    if given == 0 then
        return { ok = false, message = 'Du har ingen deler dette oppdraget trenger.', state = buildState(src) }
    end
    saveOrder(order)
    local profile = getProfile(cid)
    profile.parts = profile.parts + given
    saveProfile(cid)
    return { ok = true, given = given, filled = orderFilled(order), state = buildState(src) }
end)

-- Hent belønning for et fullført oppdrag.
lib.callback.register('shift_chop:claimOrder', function(src, orderId)
    local player = getPlayer(src)
    if not player or not atMachine(src) then return { ok = false, message = NOT_AT_MACHINE } end
    local cid = player.PlayerData.citizenid
    local order = findOrder(cid, orderId)
    if order and order.state == 'claimed' then
        return { ok = false, message = 'Belønningen er allerede hentet.', state = buildState(src) }
    end
    if not order or order.state ~= 'active' or not orderFilled(order) then
        return { ok = false, message = 'Oppdraget er ikke fullført.', state = buildState(src) }
    end
    -- Merkes som hentet først, så det ikke kan hentes to ganger.
    order.state = 'claimed'
    order.replaceAt = now() + Config.Orders.refillMinutes * 60
    saveOrder(order)

    local d = order.data
    if d.cash > 0 then player.Functions.AddMoney(Config.MoneyType, d.cash, 'shift-chop-order') end
    local matText = {}
    for _, m in ipairs(d.materials) do
        exports.ox_inventory:AddItem(src, m.key, m.amount)
        matText[#matText + 1] = ('%s x%d'):format(Config.Materials[m.key] and Config.Materials[m.key].label or m.key, m.amount)
    end
    local profile = getProfile(cid)
    local levelBefore = levelFor(profile.xp)
    profile.xp = profile.xp + d.xp
    profile.delivered = profile.delivered + 1
    profile.earned = profile.earned + d.cash
    saveProfile(cid)
    MySQL.insert.await('INSERT INTO shift_chop_history (citizenid, vehicle, cash, materials, xp, created_at) VALUES (?, ?, ?, ?, ?, ?)',
        { cid, d.label, d.cash, table.concat(matText, ', '), d.xp, now() })
    local levelAfter = levelFor(profile.xp)
    return { ok = true, cash = d.cash, xp = d.xp, levelUp = levelAfter > levelBefore, level = levelAfter, state = buildState(src) }
end)

-- Hogg-kravet: når motoren tas ut av en bil (bilen hogges) og modellen står i
-- et av spillerens aktive oppdrag.
local function registerChop(src, modelHash)
    local player = getPlayer(src)
    if not player then return nil end
    for _, o in ipairs(loadOrders(player.PlayerData.citizenid)) do
        if o.state == 'active' and now() < o.expiresAt and o.data.chop.have < 1 and joaat(o.data.model) == modelHash then
            o.data.chop.have = 1
            saveOrder(o)
            return o
        end
    end
    return nil
end

AddEventHandler('playerDropped', function()
    local player = getPlayer(source)
    if player then orderCache[player.PlayerData.citizenid] = nil end
end)

-- Utløpte oppdrag ryddes (og byttes) neste gang appen åpnes; her fjernes bare
-- spillere som ikke er inne lenger fra minnet.
CreateThread(function()
    Wait(3000)
    buildPools()
    while true do
        Wait(300000)
        for cid in pairs(orderCache) do
            if not exports.qbx_core:GetPlayerByCitizenId(cid) then orderCache[cid] = nil end
        end
    end
end)

-- ---------------------------------------------------------------------------
-- Skru av deler (hvilken som helst NPC-bil på et av stedene)
-- ---------------------------------------------------------------------------
local function vehicleOwned(entity)
    local plate = GetVehicleNumberPlateText(entity)
    if not plate then return false end
    plate = plate:gsub('^%s+', ''):gsub('%s+$', '')
    return MySQL.scalar.await('SELECT 1 FROM player_vehicles WHERE plate = ? LIMIT 1', { plate }) ~= nil
end

-- Hjul/dører 0–3, panser er «dør» 4 og bagasjelokk «dør» 5; resten har ingen nummer.
local function validIndex(part, i)
    if part == 'wheel' or part == 'door' then return i >= 0 and i <= 3 end
    if part == 'hood' then return i == 4 end
    if part == 'trunk' then return i == 5 end
    return i == 0
end

-- Hva spillerens aktive oppdrag fortsatt trenger: deler (minus det man
-- allerede har i sekken) og bilene som skal hogges.
local function playerNeeds(src, player)
    local parts, chop = {}, {}
    local t = now()
    for _, o in ipairs(loadOrders(player.PlayerData.citizenid)) do
        if o.state == 'active' and t < o.expiresAt then
            for _, c in ipairs(o.data.collect) do
                if c.have < c.need then parts[c.key] = (parts[c.key] or 0) + c.need - c.have end
            end
            if o.data.chop.have < 1 then chop[joaat(o.data.model)] = true end
        end
    end
    for key, count in pairs(parts) do
        local item = Config.Parts[key] and Config.Parts[key].item
        local carried = item and exports.ox_inventory:Search(src, 'count', item) or 0
        parts[key] = count - carried > 0 and count - carried or nil
    end
    return parts, chop
end

-- Til klienten: hvilke deler som skal ha markør. chop = liste med modell-hasher.
lib.callback.register('shift_chop:getNeeds', function(src)
    local player = getPlayer(src)
    if not player then return { parts = {}, chop = {} } end
    local parts, chop = playerNeeds(src, player)
    local list = {}
    for hash in pairs(chop) do list[#list + 1] = hash end
    return { parts = parts, chop = list }
end)

local function nearVehicle(src, entity)
    if not entity or entity == 0 or not DoesEntityExist(entity) or GetEntityType(entity) ~= 2 then return nil, 'Finner ikke bilen.' end
    local pos = GetEntityCoords(entity)
    if not LocationAt(pos) then return nil, ('Bilen må stå på %s.'):format(Config.Name) end
    if #(GetEntityCoords(GetPlayerPed(src)) - pos) > 6.0 then return nil, 'Du står for langt unna.' end
    if (exports.ox_inventory:Search(src, 'count', Config.Tool.item) or 0) < 1 then return nil, 'Du trenger en skrallenøkkel.' end
    return pos
end

local function partCheck(src, netId, part, index)
    local player = getPlayer(src)
    if not player then return nil, 'Ukjent spiller.' end
    local def = Config.Parts[part]
    index = tonumber(index) or 0
    if not def or not validIndex(part, index) then return nil, 'Ugyldig del.' end
    local entity = NetworkGetEntityFromNetworkId(tonumber(netId) or 0)
    local ok, err = nearVehicle(src, entity)
    if not ok then return nil, err end
    local removed = Entity(entity).state.chop or {}
    if removed.engine0 then return nil, 'Bilen er allerede hogd.' end
    if removed[part .. index] then return nil, 'Den delen er allerede fjernet.' end
    local parts, chop = playerNeeds(src, player)
    if part == 'engine' then
        if not chop[GetEntityModel(entity)] then return nil, 'Ingen av oppdragene dine vil ha denne bilen hogd.' end
    elseif not parts[part] then
        return nil, 'Oppdragene dine trenger ikke denne delen.'
    end
    return { player = player, entity = entity, def = def, index = index, removed = removed }
end

lib.callback.register('shift_chop:startRemove', function(src, netId, part, index)
    local ctx, err = partCheck(src, netId, part, index)
    if not ctx then return { ok = false, message = err } end
    if vehicleOwned(ctx.entity) then return { ok = false, message = 'Du kan ikke ta deler fra spillereide biler.' } end
    working[src] = { netId = netId, part = part, index = ctx.index, startedAt = GetGameTimer() }
    return { ok = true, time = ctx.def.time }
end)

lib.callback.register('shift_chop:finishRemove', function(src)
    local job = working[src]
    working[src] = nil
    if not job or job.part == 'scrap' then return { ok = false } end
    local ctx, err = partCheck(src, job.netId, job.part, job.index)
    if not ctx then return { ok = false, message = err } end
    -- Tiden må faktisk ha gått (litt slingringsmonn for nettverk).
    if GetGameTimer() - job.startedAt < ctx.def.time * 0.85 then return { ok = false, message = 'For raskt.' } end

    local item = ctx.def.item
    if item then
        if not exports.ox_inventory:CanCarryItem(src, item, 1) then return { ok = false, message = 'Du har ikke plass til delen.' } end
        exports.ox_inventory:AddItem(src, item, 1)
    end
    ctx.removed[job.part .. job.index] = true
    Entity(ctx.entity).state:set('chop', ctx.removed, true)

    -- Motoren ut = bilen er hogd: teller for «Hogg en …». Restene står igjen
    -- til den som hogg bilen har søkt gjennom dem etter skrap.
    local choppedLabel
    if job.part == 'engine' then
        local order = registerChop(src, GetEntityModel(ctx.entity))
        choppedLabel = order and order.data.label or false
        chopped[ctx.entity] = { src = src, at = os.time() }
        Entity(ctx.entity).state:set('chopBy', src, true)
    end
    return { ok = true, chopped = choppedLabel }
end)

-- Skrap-søk i restene av en hogd bil.
local function scrapCheck(src, netId)
    local entity = NetworkGetEntityFromNetworkId(tonumber(netId) or 0)
    local ok, err = nearVehicle(src, entity)
    if not ok then return nil, err end
    local info = chopped[entity]
    if not info then return nil, 'Det er ingenting å søke gjennom her.' end
    if info.src ~= src then return nil, 'Det er ikke du som hogg denne bilen.' end
    return entity
end

lib.callback.register('shift_chop:startScrap', function(src, netId)
    local entity, err = scrapCheck(src, netId)
    if not entity then return { ok = false, message = err } end
    working[src] = { netId = netId, part = 'scrap', startedAt = GetGameTimer() }
    return { ok = true, time = Config.Scrap.time }
end)

lib.callback.register('shift_chop:finishScrap', function(src)
    local job = working[src]
    working[src] = nil
    if not job or job.part ~= 'scrap' then return { ok = false } end
    local entity, err = scrapCheck(src, job.netId)
    if not entity then return { ok = false, message = err } end
    if GetGameTimer() - job.startedAt < Config.Scrap.time * 0.85 then return { ok = false, message = 'For raskt.' } end
    chopped[entity] = nil
    local found, rare = {}, nil
    local function give(item, amount)
        if amount > 0 and exports.ox_inventory:CanCarryItem(src, item, amount) then
            exports.ox_inventory:AddItem(src, item, amount)
            local def = exports.ox_inventory:Items(item)
            found[#found + 1] = ('%s x%d'):format(def and def.label or item, amount)
            return def and def.label or item
        end
    end
    -- Et tilfeldig utvalg materialer (vektet), ikke alle hver gang.
    local pool, total = {}, 0
    for _, entry in ipairs(Config.Scrap.items) do
        pool[#pool + 1] = entry
        total = total + entry.weight
    end
    for _ = 1, math.random(Config.Scrap.rolls[1], Config.Scrap.rolls[2]) do
        if total <= 0 then break end
        local roll, index = math.random() * total, #pool
        for i, entry in ipairs(pool) do
            roll = roll - entry.weight
            if roll <= 0 then index = i break end
        end
        local entry = table.remove(pool, index)
        total = total - entry.weight
        give(entry.item, math.random(entry.amount[1], entry.amount[2]))
    end
    table.sort(found)
    for _, entry in ipairs(Config.Scrap.rare or {}) do
        if math.random() * 100 < entry.chance then
            rare = give(entry.item, entry.amount or 1) or rare
        end
    end
    SetTimeout(1500, function()
        if DoesEntityExist(entity) then DeleteEntity(entity) end
    end)
    return { ok = true, found = found, rare = rare }
end)

-- Hogde biler ingen har søkt gjennom fjernes etter en stund.
CreateThread(function()
    while true do
        Wait(60000)
        local limit = os.time() - Config.Scrap.expireMinutes * 60
        for entity, info in pairs(chopped) do
            if not DoesEntityExist(entity) then
                chopped[entity] = nil
            elseif info.at < limit then
                chopped[entity] = nil
                DeleteEntity(entity)
            end
        end
    end
end)

AddEventHandler('playerDropped', function()
    working[source] = nil
    for entity, info in pairs(chopped) do
        if info.src == source then info.at = 0 end
    end
end)

-- ---------------------------------------------------------------------------
-- Bilder av bilene (uz_AutoShot), som i bilkjøpet
-- ---------------------------------------------------------------------------
-- GTA-bilene har bilde fra FiveM (docs.fivem.net), så bare tilleggsbilene
-- trenger egne bilder.
local function missingPhotos()
    local missing = {}
    for _, pool in ipairs(pools) do
        for _, vehicle in ipairs(pool) do
            if not vehicle.addon then goto continue end
            local key = 'vehicles/' .. vehicle.model .. '.png'
            if not vehicleImage(vehicle.model) then
                local file = LoadResourceFile('uz_AutoShot', 'shots/' .. key)
                if not file or #file <= 32 then missing[#missing + 1] = vehicle.model end
            end
            ::continue::
        end
    end
    table.sort(missing)
    return missing
end

-- /verkstedfoto          -> tilleggsbiler som mangler bilde
-- /verkstedfoto alle     -> alle bilene på nytt
-- /verkstedfoto <modell> -> én bil
RegisterCommand('verkstedfoto', function(src, args)
    local arg = args[1] and args[1]:lower()
    local models
    if arg == 'alle' then
        models = {}
        for _, pool in ipairs(pools) do for _, vehicle in ipairs(pool) do models[#models + 1] = vehicle.model end end
    elseif arg then
        models = { arg }
    else
        models = missingPhotos()
    end
    if src == 0 then
        print(('[shift_chop] %d biler mangler bilde: %s'):format(#models, table.concat(models, ', ')))
        return
    end
    if GetResourceState('uz_AutoShot') ~= 'started' then return notify(src, 'error', 'uz_AutoShot kjører ikke.') end
    if #models == 0 then return notify(src, 'success', 'Alle bilene har allerede bilde.') end
    TriggerClientEvent('shift_chop:capturePhotos', src, models)
end, true)
