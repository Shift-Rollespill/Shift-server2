-- Initialize config(s)
local shared = require 'config.shared'
local sv_config = require 'config.server'

-- Initialize global state for cooldowns
GlobalState.cooldown = false
GlobalState.started = false
GlobalState.shiftStoreSecurity = nil

-- Initialize proper coordinates
local gabz = GetResourceState('cfx-gabz-247') == 'started'
local fm = GetResourceState('cfx-fm-supermarkets') == 'started'
local stores = gabz and require 'data.gabz' or fm and require 'data.fmshop' or require 'data.default'

-- Initialize table to store known locations & robbery states
local locations, states = {}, {}
local activeRobberies = {}

local function refreshStarted()
    GlobalState.started = next(activeRobberies) ~= nil
end

-- Shutters (shift_shutters): butikk 16 er kasse 2 i Kiiya-butikken og deler port med 15
local shutterStore = { [16] = 15 }
local function setShutters(storeId, state)
    if not storeId or GetResourceState('shift_shutters') ~= 'started' then return end
    pcall(function() exports.shift_shutters:SetStoreShutters(shutterStore[storeId] or storeId, state) end)
end

-- Hvor langt fra kassepunktet en kasse kan stå. Kiiya Route 68 (15/16): kassene står
-- et stykke fra punktet, samme rekkevidde som på klienten (client/main.lua).
local function tillRange(storeId)
    return (storeId == 15 or storeId == 16) and 10.0 or 4.0
end

-- Unik nøkkel per kasse i butikken (så hver kasse bare kan tømmes én gang per ran)
local function tillKey(storeId, coords)
    local point = stores.registers[storeId]
    if type(coords) ~= 'vector3' or not point or #(coords - point) > tillRange(storeId) then return 'main' end
    return ('%.1f,%.1f'):format(coords.x, coords.y)
end

-- Belønning for én tømt kasse
local function giveRegisterReward(source)
    local police = shared.police.risk and GetPoliceCount() or 0
    local items = {}
    for _, add in pairs(shared.registers.reward) do
        if math.random(100) <= add.chance then
            local quantity = math.random(add.min, add.max)
            if police > 0 then
                local increase = 1 + (police * shared.police.percent / 100)
                quantity = math.floor(quantity * increase)
            end
            if add.metadata then
                AddItem(source, add.item, quantity, add.metadata)
            else
                if add.item == 'cash' or add.item == 'money' or add.item == 'bank' then
                    AddMoney(source, add.item, quantity)
                else
                    AddItem(source, add.item, quantity)
                end
            end
            items[#items + 1] = { item = add.item, quantity = quantity }
        end
    end
    return items
end

-- Butikker der safekoden er knekt (ventebildet på PC-en viser alarm).
-- GlobalState.storeBreached = { [butikkNr] = true }
GlobalState.storeBreached = {}
local function setBreached(storeId, on)
    if not storeId then return end
    local list = {}
    for k, v in pairs(GlobalState.storeBreached or {}) do list[tonumber(k) or k] = v end
    list[storeId] = on or nil
    GlobalState.storeBreached = list
end

-- Åpne kasser (alle i nærheten ser kassa åpne seg og sedlene sprute, også de
-- som kommer inn i butikken etterpå). GlobalState.openTills = { [id] = { store, x, y, z, t } }
GlobalState.openTills = {}
local function announceTillOpen(storeId, coords)
    local list = {}
    for k, v in pairs(GlobalState.openTills or {}) do list[k] = v end
    local id = ('%d:%s'):format(storeId, coords and ('%.1f,%.1f'):format(coords.x, coords.y) or 'main')
    list[id] = { store = storeId, x = coords and coords.x, y = coords and coords.y, z = coords and coords.z, t = os.time() }
    GlobalState.openTills = list
end

local function closeStoreTills(storeId)
    local list, changed = {}, false
    for k, v in pairs(GlobalState.openTills or {}) do
        if v.store == storeId then changed = true else list[k] = v end
    end
    if changed then GlobalState.openTills = list end
    TriggerClientEvent('shift_storerobbery:tillClose', -1, storeId)
end

-- =====================================================================
-- Etter safen: porten forblir nede. En liten nøkkel ligger et sted i butikken
-- (nøkkelpunktene ligger i data/keyspots.json). Nøkkelen låser opp porten innenfra.
-- Politiet kan alltid åpne utenfra, og porten går opp av seg selv etter en stund.
-- =====================================================================
local KEY = {
    item = 'store_shutter_key',
    autoOpenMinutes = 15,   -- porten går opp av seg selv etter så mange minutter
    pickupDistance = 3.0,   -- hvor nær nøkkelen man må stå for å ta den
    unlockDistance = 4.0,   -- hvor nær porten man må stå for å låse opp
}
local KEY_GROUPS = { { 1, 2, 3, 4, 6, 7, 8, 9, 10 }, { 5, 11, 12, 13, 14 } }
local KEYSPOT_FILE = 'data/keyspots.json'
local keySpots = json.decode(LoadResourceFile(GetCurrentResourceName(), KEYSPOT_FILE) or '[]') or {}
local lockdowns = {}            -- [portbutikk] = { storeId, token }
GlobalState.storeLockdown = {}  -- [portbutikk] = true  (porten er låst, nøkkel kreves)
GlobalState.storeKeys = {}      -- [portbutikk] = { x, y, z }  (nøkkel som ligger i butikken)

local function setGlobalEntry(key, id, value)
    local list = {}
    for k, v in pairs(GlobalState[key] or {}) do list[tonumber(k) or k] = v end
    list[id] = value
    GlobalState[key] = list
end

-- Beste rotasjon + flytting mellom to butikker (kasse, PC og safe som referanse)
local function fitStores(from, to)
    local a, b = {}, {}
    for _, kind in ipairs({ 'registers', 'computers', 'safes' }) do
        a[#a + 1], b[#b + 1] = stores[kind][from], stores[kind][to]
    end
    local ca, cb = vec3(0, 0, 0), vec3(0, 0, 0)
    for i = 1, #a do ca, cb = ca + a[i], cb + b[i] end
    ca, cb = ca / #a, cb / #b
    local sx, sy = 0.0, 0.0
    for i = 1, #a do
        local p, q = a[i] - ca, b[i] - cb
        sx = sx + p.x * q.x + p.y * q.y
        sy = sy + p.x * q.y - p.y * q.x
    end
    local th = math.atan(sy, sx)
    local cos, sin = math.cos(th), math.sin(th)
    return function(x, y, z)
        local dx, dy = x - ca.x, y - ca.y
        return vec3(cb.x + dx * cos - dy * sin, cb.y + dx * sin + dy * cos, z - ca.z + cb.z)
    end
end

-- Nøkkelpunktene i en butikk: egne punkter, ellers kopiert fra en lik butikk
local function spotsFor(storeId)
    local own = {}
    for _, p in ipairs(keySpots) do
        if p.store == storeId then own[#own + 1] = vec3(p.x, p.y, p.z) end
    end
    if #own > 0 then return own, false end
    for _, group in ipairs(KEY_GROUPS) do
        local member = false
        for _, n in ipairs(group) do if n == storeId then member = true end end
        if member then
            for _, ref in ipairs(group) do
                if ref ~= storeId then
                    local list = {}
                    for _, p in ipairs(keySpots) do if p.store == ref then list[#list + 1] = p end end
                    if #list > 0 then
                        local transform = fitStores(ref, storeId)
                        for _, p in ipairs(list) do own[#own + 1] = transform(p.x, p.y, p.z) end
                        return own, true
                    end
                end
            end
        end
    end
    return own, false
end

-- Nedkjøling per butikk (30 min etter at porten har gått opp) og per raner (3 timer).
-- Lagres i KVP, så de gjelder også etter restart.
local STORE_COOLDOWN = 30 * 60      -- sekunder: butikken kan ikke ranes av noen (30 min)
local ROBBER_COOLDOWN = 3 * 60 * 60 -- sekunder: raneren kan ikke rane noen butikk

local function storeCooldownLeft(sid)
    return math.max(0, GetResourceKvpInt(('storecd:%d'):format(sid)) - os.time())
end

local function robberCooldownLeft(identifier)
    return math.max(0, GetResourceKvpInt('robbercd:' .. identifier) - os.time())
end

-- Alarmen på PC-en står på til butikken kan ranes igjen.
-- mode: true = koden er knekt (alarm), 'locked' = hackingen mislyktes (sperret).
-- Lagres i KVP, så riktig skjerm vises også etter restart.
local function holdAlarmUntilCooldown(sid, storeId, mode)
    mode = mode or (GetResourceKvpInt(('storelocked:%d'):format(sid)) == 1 and 'locked') or true
    setBreached(storeId, mode)
    SetTimeout(storeCooldownLeft(sid) * 1000 + 1000, function()
        if storeCooldownLeft(sid) == 0 and not lockdowns[sid] then
            -- Butikken er klar igjen: alarmen av og kassene lukket
            setBreached(storeId, false)
            closeStoreTills(storeId)
            if sid ~= storeId then closeStoreTills(sid) end
        end
    end)
end

local function startStoreCooldown(sid, storeId, mode)
    SetResourceKvpInt(('storecd:%d'):format(sid), os.time() + STORE_COOLDOWN)
    SetResourceKvpInt(('storelocked:%d'):format(sid), mode == 'locked' and 1 or 0)
    holdAlarmUntilCooldown(sid, storeId, mode or true)
end

local function endLockdown(sid)
    local lock = lockdowns[sid]
    if not lock then return end
    lockdowns[sid] = nil
    setGlobalEntry('storeKeys', sid, nil)
    setGlobalEntry('storeLockdown', sid, nil)
    setShutters(sid, false)
    startStoreCooldown(sid, lock.storeId, lock.mode) -- 30 min før butikken kan ranes igjen
end

local function startLockdown(storeId, mode)
    local sid = shutterStore[storeId] or storeId
    local spots = spotsFor(storeId)
    local spot = #spots > 0 and spots[math.random(#spots)] or stores.safes[storeId]
    local token = {}
    lockdowns[sid] = { storeId = storeId, token = token, mode = mode }
    setGlobalEntry('storeLockdown', sid, true)
    setGlobalEntry('storeKeys', sid, { x = spot.x, y = spot.y, z = spot.z })
    SetTimeout(KEY.autoOpenMinutes * 60000, function()
        if lockdowns[sid] and lockdowns[sid].token == token then endLockdown(sid) end
    end)
end

-- Avslutter et aktivt ran og åpner portene igjen (ikke hvis butikken er låst ned)
local function clearRobbery(identifier)
    local robbery = activeRobberies[identifier]
    local locked = robbery and lockdowns[shutterStore[robbery.storeId] or robbery.storeId]
    if robbery and not locked then setBreached(robbery.storeId, false) end
    activeRobberies[identifier] = nil
    if robbery then
        -- Ranet er felles: fjern det for alle som er med
        for k, r in pairs(activeRobberies) do
            if r == robbery then activeRobberies[k] = nil end
        end
        if not locked then setShutters(robbery.storeId, false) end
        if robbery.shuttersDown and not locked then closeStoreTills(robbery.storeId) end
    end
end

-- ---------------------------------------------------------------------
-- Rane sammen: alle i butikken kan være med på ranet (kassene, PC-en og safen).
-- Ranet ligger på den som startet det; de andre kobles til når de tar i noe.
-- ---------------------------------------------------------------------
local GROUP_RADIUS = 25.0 -- hvor langt fra kassa man regnes som «i butikken»

-- Aktivt ran i butikken spilleren står i
local function storeRobberyNear(source)
    local ped = GetPlayerPed(source)
    if not ped or ped == 0 then return nil end
    local pos = GetEntityCoords(ped)
    for _, r in pairs(activeRobberies) do
        local p = stores.registers[r.storeId]
        if p and #(pos - p) <= GROUP_RADIUS then return r end
    end
end

-- Hver spiller som er med på ranet (identifier -> source)
local function eachMember(robbery, fn)
    for id, src in pairs(robbery.members or {}) do
        if GetPlayerPing(src) > 0 then fn(src, id) end
    end
end

-- Alle spillere i butikken (de som er med, og de som står der inne)
local function eachInStore(storeId, fn)
    local p = stores.registers[storeId]
    if not p then return end
    for _, id in ipairs(GetPlayers()) do
        local src = tonumber(id)
        local ped = GetPlayerPed(src)
        if ped and ped ~= 0 and #(GetEntityCoords(ped) - p) <= GROUP_RADIUS then fn(src) end
    end
end

-- Ranet spilleren er med på, eller ranet i butikken han står i (kobles til)
local function joinRobbery(source, identifier)
    local own = activeRobberies[identifier]
    if own then return own end
    if GetPlayerRoutingBucket(source) ~= 0 then return nil end
    local r = storeRobberyNear(source)
    if not r then return nil end
    -- Politi på jobb blir ikke med i ranet
    local player = exports.qbx_core:GetPlayer(source)
    local job = player and player.PlayerData and player.PlayerData.job
    if job and job.onduty ~= false then
        for _, name in ipairs(shared.police.jobs) do
            if job.name == name then return nil end
        end
    end
    if robberCooldownLeft(identifier) > 0 then
        TriggerClientEvent('lation_247robbery:Notify', source,
            ('Du har nylig ranet en butikk. Vent %d min før du kan være med igjen.'):format(math.ceil(robberCooldownLeft(identifier) / 60)), 'error')
        return nil
    end
    r.members = r.members or {}
    r.members[identifier] = source
    activeRobberies[identifier] = r
    states[identifier] = r
    TriggerClientEvent('shift_storerobbery:joined', source, r.storeId, r.hack and r.hack.solved and 'safe' or nil)
    return r
end

local function nearbyStore(source, identifier, kind)
    local state = states[identifier]
    local point = state and state.storeId and stores[kind][state.storeId]
    local radius = kind == 'registers' and tillRange(state.storeId) or kind == 'computers' and 3.5 or 2.5 -- kasse 2 / laptopen står litt unna
    return point and GetPlayerPed(source) ~= 0 and #(GetEntityCoords(GetPlayerPed(source)) - point) <= radius
end

-- Builds local table containing all locations categorized
local function InitializeStores()
    for type, coords in pairs(stores) do
        for _, location in pairs(coords) do
            if not locations[type:lower()] then locations[type:lower()] = {} end
            locations[type:lower()][#locations[type:lower()] + 1] = location
        end
    end
end

-- Returns boolean if player is nearby defined coords based on location type
--- @param source number
--- @param location string registers, computers, safes
--- @return boolean
local function IsPlayerNearby(source, location)
    if not source or not location then return false end
    if not locations[location] then return false end
    local playerPos = GetEntityCoords(GetPlayerPed(source))
    local radius = location == 'registers' and 4.0 or 2.5
    for _, coords in pairs(locations[location]) do
        if #(playerPos - coords) <= radius then
            return true
        end
    end
    return false
end

-- Returns boolean if player can start robbery
--- @param identifier string
--- @return boolean
local function CanPlayerRob(identifier)
    if not identifier then return false end
    local currentTime = os.time()
    if shared.setup.global.enable then
        if GlobalState.cooldown or GlobalState.started then
            return false
        end
    end
    if activeRobberies[identifier] then return false end
    if not states[identifier] then return true end
    local lastCompleted = states[identifier].completed
    if lastCompleted then
        if (currentTime - lastCompleted) < shared.setup.cooldown then
            return false
        end
    end
    return true
end

-- Starts & ends global cooldown if enabled
local function StartCooldown()
    GlobalState.cooldown = true
    local wait = math.floor(shared.setup.global.duration * 1000)
    SetTimeout(wait, function()
        GlobalState.cooldown = false
    end)
end

-- Callback to initialize store robbery
--- @param source number
--- @return boolean
lib.callback.register('lation_247robbery:StartRobbery', function(source, tillCoords)
    if not source then
        EventLog('[main.lua]: lation_247robbery:StartRobbery: unable to retrieve source', 'error')
        return false
    end
    local source = source
    local identifier = GetIdentifier(source)
    if not identifier then
        EventLog('[main.lua]: lation_247robbery:StartRobbery: unable to retrieve player identifier', 'error')
        return false
    end
    local isNearRegister = IsPlayerNearby(source, 'registers')
    if not isNearRegister then
        EventLog('[main.lua]: lation_247robbery:StartRobbery: player not nearby any registers', 'error')
        return false
    end
    local ongoing = activeRobberies[identifier]
    -- Noen andre raner allerede denne butikken: bli med på ranet
    if not ongoing then
        local r = storeRobberyNear(source)
        if r then
            if not r.shuttersDown then
                TriggerClientEvent('lation_247robbery:Notify', source, 'Vent til den første kassa er dirket opp.', 'error')
                return false
            end
            ongoing = joinRobbery(source, identifier)
            if not ongoing then return false end
        end
    end
    if ongoing and not ongoing.shuttersDown then return false end
    if ongoing then
        if not nearbyStore(source, identifier, 'registers') then return false end
        local key = tillKey(ongoing.storeId, tillCoords)
        -- Avbrutt tømming av første kasse: ranet fortsetter, ingen ny skillcheck/varsling
        if ongoing.state == 'in_progress' and key == ongoing.firstTill then
            if ongoing.leader == identifier then return true, true end
            TriggerClientEvent('lation_247robbery:Notify', source, 'Denne kassa tømmes allerede.', 'error')
            return false
        end
        -- Neste kasse i samme ran (hvem som helst som er med)
        if (ongoing.tills and ongoing.tills[key]) or (ongoing.state ~= 'in_progress' and key == ongoing.firstTill) then
            TriggerClientEvent('lation_247robbery:Notify', source, 'Denne kassa er allerede tømt.', 'error')
            return false
        end
        for id, slot in pairs(ongoing.extra or {}) do
            if id ~= identifier and slot.key == key then
                TriggerClientEvent('lation_247robbery:Notify', source, 'Noen tømmer allerede denne kassa.', 'error')
                return false
            end
        end
        if GetItemCount(source, shared.registers.item) < 1 then
            TriggerClientEvent('lation_247robbery:Notify', source, locale('notify.missing-item'), 'error')
            return false
        end
        ongoing.extra = ongoing.extra or {}
        ongoing.extra[identifier] = { key = key, coords = tillCoords }
        return true, 'extra'
    end
    local robberLeft = robberCooldownLeft(identifier)
    if robberLeft > 0 then
        TriggerClientEvent('lation_247robbery:Notify', source,
            ('Du har nylig ranet en butikk. Vent %d min før du prøver igjen.'):format(math.ceil(robberLeft / 60)), 'error')
        return false
    end
    local hasRequiredItem = GetItemCount(source, shared.registers.item) >= 1
    if not hasRequiredItem then
        TriggerClientEvent('lation_247robbery:Notify', source, locale('notify.missing-item'), 'error')
        EventLog('[main.lua]: lation_247robbery:StartRobbery: player missing required item', 'error')
        return false
    end
    if shared.police.count > 0 then
        local police = GetPoliceCount()
        if not police or police < shared.police.count then
            TriggerClientEvent('lation_247robbery:Notify', source, locale('notify.no-police'), 'error')
            EventLog('[main.lua]: lation_247robbery:StartRobbery: not enough police to start robbery', 'error')
            return false
        end
    end
    if not CanPlayerRob(identifier) then
        TriggerClientEvent('lation_247robbery:Notify', source, locale('notify.cooldown'), 'error')
        EventLog('[main.lua]: lation_247robbery:StartRobbery: cooldown is still active (for player or global)', 'error')
        return false
    end
    if GetPlayerRoutingBucket(source) ~= 0 then return false end
    local storeId, distance = nil, 4.0
    local position = GetEntityCoords(GetPlayerPed(source))
    for index, point in ipairs(stores.registers) do
        local candidate = #(position - point)
        if candidate <= distance then storeId, distance = index, candidate end
    end
    if not storeId then return false end
    local storeSid = shutterStore[storeId] or storeId
    if lockdowns[storeSid] or storeCooldownLeft(storeSid) > 0 then
        TriggerClientEvent('lation_247robbery:Notify', source, 'Denne butikken er nylig ranet. Kassene er tomme.', 'error')
        return false
    end
    for _, robbery in pairs(activeRobberies) do
        if robbery.storeId == storeId then
            TriggerClientEvent('lation_247robbery:Notify', source, 'Denne butikken har allerede et aktivt ran.', 'error')
            return false
        end
    end
    GlobalState.started = true
    states[identifier] = { storeId = storeId, source = source }
    states[identifier].state = 'in_progress'
    states[identifier].started = os.time()
    local current = states[identifier]
    current.firstTill = tillKey(storeId, tillCoords)
    current.leader = identifier
    current.members = { [identifier] = source }
    activeRobberies[identifier] = current
    -- Fallback to reset states if not completed in a reasonable amount of time
    SetTimeout(600000, function() -- 10 minute timeout
        if activeRobberies[identifier] ~= current then return end
        current.state, current.completed = nil, os.time()
        local members = current.members or {}
        clearRobbery(identifier)
        refreshStarted()
        for _, src in pairs(members) do TriggerClientEvent('shift_storerobbery:resetRobbery', src) end
    end)
    return true
end)

-- Event to handle lockpick breaking chance
RegisterNetEvent('lation_247robbery:DoesLockpickBreak', function()
    if not source then
        EventLog('[main.lua]: lation_247robbery:DoesLockpickBreak: unable to retrieve source', 'error')
        return
    end
    local source = source
    local identifier = GetIdentifier(source)
    if not identifier then
        EventLog('[main.lua]: lation_247robbery:DoesLockpickBreak: unable to retrieve player identifier', 'error')
        return
    end
    if not GlobalState.started then
        EventLog('[main.lua]: lation_247robbery:RegisterIncomplete: global state wasnt initiated', 'error')
        return
    end
    if not states[identifier] or states[identifier].state ~= 'in_progress' or states[identifier].leader ~= identifier
        or states[identifier].shuttersDown then
        EventLog('[main.lua]: lation_247robbery:DoesLockpickBreak: robbery wasnt initiated for player', 'error')
        return
    end
    local isNearRegister = nearbyStore(source, identifier, 'registers')
    if not isNearRegister then
        EventLog('[main.lua]: lation_247robbery:DoesLockpickBreak: player not nearby any registers', 'error')
        return
    end
    if math.random(100) <= shared.registers.breakChance then
        RemoveItem(source, shared.registers.item, 1)
        TriggerClientEvent('lation_247robbery:Notify', source, locale('notify.item-broke'), 'error')
    end
    -- Feilet skillcheck gir ingen cooldown: man kan prøve igjen med en gang
    states[identifier].state = nil
    states[identifier].completed = nil
    clearRobbery(identifier)
    refreshStarted()
end)

-- Event to handle robbery completion and rewards
RegisterNetEvent('lation_247robbery:CompleteRegisterRobbery', function()
    if not source then
        EventLog('[main.lua]: lation_247robbery:CompleteRegisterRobbery: unable to retrieve source', 'error')
        return
    end
    local source = source
    local identifier = GetIdentifier(source)
    if not identifier then
        EventLog('[main.lua]: lation_247robbery:CompleteRegisterRobbery: unable to retrieve player identifier', 'error')
        return
    end
    local name = GetName(source)
    if not name then
        EventLog('[main.lua]: lation_247robbery:CompleteRegisterRobbery: unable to retrieve player name', 'error')
        return
    end
    if not states[identifier] or states[identifier].state ~= 'in_progress' or states[identifier].leader ~= identifier then
        EventLog('[main.lua]: lation_247robbery:CompleteRegisterRobbery: robbery wasnt initiated for player', 'error')
        return
    end
    if not GlobalState.started then
        EventLog('[main.lua]: lation_247robbery:CompleteRegisterRobbery: global state wasnt initiated', 'error')
        return
    end
    local isNearRegister = nearbyStore(source, identifier, 'registers')
    if not isNearRegister then
        EventLog('[main.lua]: lation_247robbery:CompleteRegisterRobbery: player not nearby any registers', 'error')
        return
    end
    local items = giveRegisterReward(source)
    local rewards = ''
    for _, reward in ipairs(items) do
        rewards = rewards .. 'x' .. reward.quantity .. ' ' ..reward.item .. ', '
    end
    rewards = rewards:sub(1, -3)
    states[identifier].state = 'completed'
    states[identifier].completed = os.time()
    states[identifier].tills = states[identifier].tills or {}
    states[identifier].tills[states[identifier].firstTill or 'main'] = true
    if sv_config.logs.events.register_robbed and #items > 0 then
        ---@diagnostic disable-next-line: undefined-field
        PlayerLog(source, locale('logs.register-robbed-title'), locale('logs.register-robbed-message', name, identifier, rewards))
    end
    -- Alle som er med får beskjed om å gå til PC-en
    eachMember(states[identifier], function(src) TriggerClientEvent('shift_storerobbery:registerReady', src) end)
end)

-- Neste kasse i samme ran: skillcheck klart -> kassa åpner seg
RegisterNetEvent('shift_storerobbery:extraTillOpen', function()
    local identifier = GetIdentifier(source)
    local robbery = identifier and activeRobberies[identifier]
    local slot = robbery and robbery.extra and robbery.extra[identifier]
    if not robbery or not robbery.shuttersDown or not slot or slot.started then return end
    if not nearbyStore(source, identifier, 'registers') then return end
    slot.started = os.time()
    local till = type(slot.coords) == 'vector3' and slot.coords or nil
    announceTillOpen(robbery.storeId, till)
end)

-- Neste kasse i samme ran: ferdig tømt -> belønning
RegisterNetEvent('shift_storerobbery:completeExtraTill', function()
    local src = source
    local identifier = GetIdentifier(src)
    local robbery = identifier and activeRobberies[identifier]
    local slot = robbery and robbery.extra and robbery.extra[identifier]
    if not robbery or not slot or not slot.started then return end
    if not nearbyStore(src, identifier, 'registers') then return end
    local minTime = math.floor(require('config.client').anims.register.duration / 1000) - 2
    if os.time() - slot.started < minTime then return end
    robbery.tills = robbery.tills or {}
    robbery.tills[slot.key] = true
    robbery.extra[identifier] = nil
    giveRegisterReward(src)
end)

-- =====================================================================
-- Safehack på PC-en (FruitOS-appen «Tresor Service», html/safehack)
-- PC-en er koblet til safens servicesystem. Raneren tester koder mot
-- safens diagnose og får vite per siffer: riktig plass / feil plass /
-- ikke i koden. Koden finnes bare her på serveren.
-- =====================================================================
local HACK = {
    guesses = 6,     -- tester per tilkobling
    timeLimit = 90,  -- sekunder per tilkobling
    lockout = 15,    -- sekunder før man kan koble til igjen etter en mislykket tilkobling
}

-- Fire ulike sifre (0-9)
local function newPin()
    local digits = { '0', '1', '2', '3', '4', '5', '6', '7', '8', '9' }
    for i = #digits, 2, -1 do
        local j = math.random(i)
        digits[i], digits[j] = digits[j], digits[i]
    end
    return table.concat(digits, '', 1, 4)
end

-- hit = riktig plass, near = i koden men feil plass, miss = ikke i koden
local function scoreGuess(guess, pin)
    local result, left = {}, {}
    for i = 1, 4 do
        local g, p = guess:sub(i, i), pin:sub(i, i)
        if g == p then result[i] = 'hit' else left[p] = (left[p] or 0) + 1 end
    end
    for i = 1, 4 do
        if not result[i] then
            local g = guess:sub(i, i)
            if (left[g] or 0) > 0 then
                result[i] = 'near'
                left[g] = left[g] - 1
            else
                result[i] = 'miss'
            end
        end
    end
    return result
end

-- Ranet til spilleren, hvis han kan bruke PC-en nå
local function hackRobbery(source)
    local identifier = GetIdentifier(source)
    local robbery = identifier and joinRobbery(source, identifier)
    if not robbery or robbery.state ~= 'completed' then return nil, 'inactive' end
    if GetPlayerRoutingBucket(source) ~= 0 then return nil, 'inactive' end
    if not nearbyStore(source, identifier, 'computers') then return nil, 'distance' end
    return robbery, identifier
end

-- Skriver ut lappen med safekoden (store_safe_note) én gang per ran
local function giveNote(source, robbery)
    if robbery.noteGiven then return true end
    local ok, added = pcall(function()
        return exports.ox_inventory:AddItem(source, 'store_safe_note', 1, {
            code = robbery.pin, store = robbery.storeId,
            description = 'Safekode for butikk ' .. robbery.storeId .. '. Gjelder dette ranet.'
        })
    end)
    if not ok or not added then return false end
    robbery.noteGiven = true
    TriggerClientEvent('shift_storerobbery:noteReady', source)
    return true
end

local function sessionInfo(robbery)
    local hack = robbery.hack
    return {
        guesses = hack.guesses,
        maxGuesses = HACK.guesses,
        timeLeft = math.max(0, hack.deadline - os.time()),
        timeLimit = HACK.timeLimit,
        history = hack.history,
        failsLeft = shared.computers.maxAttempts - hack.fails,
    }
end

-- Mislykket tilkobling: safen låser seg en stund. For mange = ranet mislykkes.
local function failSession(source, identifier, robbery)
    local hack = robbery.hack
    hack.fails = hack.fails + 1
    hack.deadline, hack.guesses = nil, 0
    if hack.fails >= shared.computers.maxAttempts then
        robbery.state, robbery.completed = nil, os.time()
        -- Mislykket: porten forblir nede og nøkkelen dukker opp, raneren må finne den for å komme ut.
        -- PC-en viser sperreskjermen til butikken kan ranes igjen.
        local sid = shutterStore[robbery.storeId] or robbery.storeId
        if robbery.shuttersDown then startLockdown(robbery.storeId, 'locked') end
        local members = robbery.members or {}
        clearRobbery(identifier)
        if lockdowns[sid] then setBreached(robbery.storeId, 'locked')
        else startStoreCooldown(sid, robbery.storeId, 'locked') end
        refreshStarted()
        StartCooldown()
        members[identifier] = members[identifier] or source
        for _, src in pairs(members) do
            TriggerClientEvent('shift_storerobbery:resetRobbery', src)
            TriggerClientEvent('lation_247robbery:Notify', src, locale('notify.failed-limit'), 'error')
        end
        return { failed = true, final = true }
    end
    hack.lockedUntil = os.time() + HACK.lockout
    return { failed = true, seconds = HACK.lockout, failsLeft = shared.computers.maxAttempts - hack.fails }
end

lib.callback.register('shift_storerobbery:safeHackStart', function(source)
    local robbery, err = hackRobbery(source)
    if not robbery then return { error = err } end
    robbery.pin = robbery.pin or newPin()
    robbery.hack = robbery.hack or { fails = 0, lockedUntil = 0, guesses = 0 }
    local hack = robbery.hack
    if hack.solved then return { solved = true, code = robbery.pin, printed = robbery.noteGiven == true } end

    -- Pågående tilkobling (f.eks. appen ble lukket og åpnet igjen): fortsett der man var
    if hack.deadline and hack.guesses > 0 then
        if os.time() <= hack.deadline then return sessionInfo(robbery) end
        local identifier = GetIdentifier(source)
        local r = failSession(source, identifier, robbery)
        r.timeout = true
        return r
    end

    local wait = hack.lockedUntil - os.time()
    if wait > 0 then return { error = 'locked', seconds = wait, failsLeft = shared.computers.maxAttempts - hack.fails } end

    hack.guesses = HACK.guesses
    hack.deadline = os.time() + HACK.timeLimit
    hack.history = {}
    return sessionInfo(robbery)
end)

lib.callback.register('shift_storerobbery:safeHackGuess', function(source, guess)
    local robbery, identifier = hackRobbery(source)
    if not robbery then return { error = identifier } end
    local hack = robbery.hack
    if not hack then return { error = 'nosession' } end
    if hack.solved then return { solved = true, code = robbery.pin, printed = robbery.noteGiven == true } end
    if not hack.deadline or hack.guesses <= 0 then return { error = 'nosession' } end
    if os.time() > hack.deadline + 1 then
        local r = failSession(source, identifier, robbery)
        r.timeout = true
        return r
    end
    if type(guess) ~= 'string' or not guess:match('^%d%d%d%d$') then return { error = 'invalid' } end

    hack.guesses = hack.guesses - 1
    local result = scoreGuess(guess, robbery.pin)
    hack.history[#hack.history + 1] = { code = guess, result = result }

    if guess == robbery.pin then
        hack.solved, hack.deadline = true, nil
        setBreached(robbery.storeId, true)
        local printed = giveNote(source, robbery)
        -- Alle i butikken kan nå åpne safen (koden står på lappen)
        eachInStore(robbery.storeId, function(src)
            if src ~= source then TriggerClientEvent('shift_storerobbery:safeReady', src, robbery.storeId) end
        end)
        return { correct = true, result = result, code = robbery.pin, printed = printed }
    end
    if hack.guesses <= 0 then
        local r = failSession(source, identifier, robbery)
        r.result = result
        return r
    end
    return { result = result, guesses = hack.guesses }
end)

-- Tiden gikk ut (appen melder fra når klokka når 0)
lib.callback.register('shift_storerobbery:safeHackExpire', function(source)
    local robbery, identifier = hackRobbery(source)
    if not robbery then return { error = identifier } end
    local hack = robbery.hack
    if not hack or hack.solved or not hack.deadline then return { error = 'nosession' } end
    if os.time() < hack.deadline then return sessionInfo(robbery) end
    local r = failSession(source, identifier, robbery)
    r.timeout = true
    return r
end)

-- Når appen åpnes: må raneren fortsatt skrive ut lappen? (alarmskjermen ellers)
lib.callback.register('shift_storerobbery:safeHackStatus', function(source)
    local identifier = GetIdentifier(source)
    local robbery = identifier and (activeRobberies[identifier] or storeRobberyNear(source))
    local needPrint = robbery ~= nil and robbery.hack ~= nil and robbery.hack.solved == true and not robbery.noteGiven
    return { needPrint = needPrint, code = needPrint and robbery.pin or nil }
end)

-- Skriv ut lappen på nytt (hvis inventaret var fullt)
lib.callback.register('shift_storerobbery:safeHackPrint', function(source)
    local robbery, identifier = hackRobbery(source)
    if not robbery then return { error = identifier } end
    if not robbery.hack or not robbery.hack.solved then return { error = 'notsolved' } end
    return { printed = giveNote(source, robbery), code = robbery.pin }
end)

lib.callback.register('shift_storerobbery:checkSafeCode',function(source,code)
    local identifier=GetIdentifier(source)
    local state=identifier and joinRobbery(source,identifier)
    if not state or state.state~='completed' or not state.pin or not (state.hack and state.hack.solved)
        or not nearbyStore(source,identifier,'safes') then return false end
    state.attempts=(state.attempts or 0)+1
    if state.attempts>shared.safes.maxAttempts or type(code)~='string' or code~=state.pin then return false end
    state.safeAuthorizedAt=os.time()
    return true
end)

-- Event to handle robbery completion and rewards
RegisterNetEvent('lation_247robbery:CompleteSafeRobbery', function()
    if not source then
        EventLog('[main.lua]: lation_247robbery:CompleteSafeRobbery: unable to retrieve source', 'error')
        return
    end
    local source = source
    local identifier = GetIdentifier(source)
    if not identifier then
        EventLog('[main.lua]: lation_247robbery:CompleteSafeRobbery: unable to retrieve player identifier', 'error')
        return
    end
    local name = GetName(source)
    if not name then
        EventLog('[main.lua]: lation_247robbery:CompleteSafeRobbery: unable to retrieve player name', 'error')
        return
    end
    if not GlobalState.started then
        EventLog('[main.lua]: lation_247robbery:CompleteSafeRobbery: global state wasnt initiated', 'error')
        return
    end
    if not activeRobberies[identifier] or not states[identifier] or states[identifier].state ~= 'completed' then
        EventLog('[main.lua]: lation_247robbery:CompleteSafeRobbery: player has not completed the register robbery', 'error')
        return
    end
    local isNearSafe = nearbyStore(source, identifier, 'safes')
    if not isNearSafe then
        EventLog('[main.lua]: lation_247robbery:CompleteSafeRobbery: player not nearby any safes', 'error')
        return
    end
    local authorized=states[identifier].safeAuthorizedAt
    if not authorized or os.time()-authorized<math.floor(require('config.client').anims.safe.duration/1000) then return end
    local police = shared.police.risk and GetPoliceCount() or 0
    local items = {}
    for _, add in pairs(shared.safes.reward) do
        if math.random(100) <= add.chance then
            local quantity = math.random(add.min, add.max)
            if police > 0 then
                local increase = 1 + (police * shared.police.percent / 100)
                quantity = math.floor(quantity * increase)
            end
            if add.metadata then
                AddItem(source, add.item, quantity, add.metadata)
            else
                if add.item == 'cash' or add.item == 'money' or add.item == 'bank' then
                    AddMoney(source, add.item, quantity)
                else
                    AddItem(source, add.item, quantity)
                end
            end
            items[#items + 1] = { item = add.item, quantity = quantity }
        end
    end
    local rewards = ''
    for _, reward in ipairs(items) do
        rewards = rewards .. 'x' .. reward.quantity .. ' ' ..reward.item .. ', '
    end
    rewards = rewards:sub(1, -3)
    local robbery = states[identifier]
    startLockdown(robbery.storeId) -- porten forblir nede, nøkkelen dukker opp
    -- 3 t før de som var med kan rane igjen
    local members = robbery.members or {}
    members[identifier] = source
    for id, src in pairs(members) do
        SetResourceKvpInt('robbercd:' .. id, os.time() + ROBBER_COOLDOWN)
        if src ~= source then TriggerClientEvent('shift_storerobbery:resetRobbery', src) end
    end
    clearRobbery(identifier)
    refreshStarted()
    robbery.state = nil
    robbery.completed = os.time()
    StartCooldown()
    if sv_config.logs.events.safe_robbed and #items > 0 then
        ---@diagnostic disable-next-line: undefined-field
        PlayerLog(source, locale('logs.safe-robbed-title'), locale('logs.safe-robbed-message', name, identifier, rewards))
    end
end)

-- Event to handle failed robbery
RegisterNetEvent('lation_247robbery:FailedRobbery', function()
    if not source then
        EventLog('[main.lua]: lation_247robbery:FailedRobbery: unable to retrieve source', 'error')
        return
    end
    local source = source
    local identifier = GetIdentifier(source)
    if not identifier then
        EventLog('[main.lua]: lation_247robbery:FailedRobbery: unable to retrieve player identifier', 'error')
        return
    end
    local name = GetName(source)
    if not name then
        EventLog('[main.lua]: lation_247robbery:FailedRobbery: unable to retrieve player name', 'error')
        return
    end
    if not GlobalState.started then
        EventLog('[main.lua]: lation_247robbery:FailedRobbery: global state wasnt initiated', 'error')
        return
    end
    if not states[identifier] or states[identifier].state ~= 'completed' then
        EventLog('[main.lua]: lation_247robbery:FailedRobbery: robbery wasnt initiated for player', 'error')
        return
    end
    local isNearRegister = nearbyStore(source, identifier, 'computers') or nearbyStore(source, identifier, 'safes')
    if not isNearRegister then
        EventLog('[main.lua]: lation_247robbery:CompleteRegisterRobbery: player not nearby any registers', 'error')
        return
    end
    clearRobbery(identifier)
    refreshStarted()
    states[identifier].state = nil
    states[identifier].completed = os.time()
    StartCooldown()
end)

-- Skillchecken på kassa er klart: portene går ned
RegisterNetEvent('shift_storerobbery:lockpickSuccess', function(tillCoords)
    local identifier = GetIdentifier(source)
    local robbery = identifier and activeRobberies[identifier]
    if not robbery or robbery.state ~= 'in_progress' or robbery.shuttersDown or robbery.leader ~= identifier then return end
    if not nearbyStore(source, identifier, 'registers') then return end
    robbery.shuttersDown = true
    setShutters(robbery.storeId, true)
    -- Hvilken kasse som ble ranet (kasse 2 sender sin posisjon)
    local till = type(tillCoords) == 'vector3' and #(tillCoords - stores.registers[robbery.storeId]) <= tillRange(robbery.storeId) and tillCoords or nil
    robbery.till = till
    announceTillOpen(robbery.storeId, till) -- kassa åpner seg, sedler spruter (alle ser det)
end)

RegisterNetEvent('shift_storerobbery:cancelRegister', function()
    local identifier = GetIdentifier(source)
    local state = identifier and activeRobberies[identifier]
    if not state or state.state ~= 'in_progress' or state.leader ~= identifier then return end
    -- Portene er nede og politiet er varslet: ranet er i gang, kassa kan tømmes videre
    if state.shuttersDown then return end
    state.state, state.completed = nil, os.time()
    clearRobbery(identifier)
    refreshStarted()
end)

AddEventHandler('playerDropped', function()
    local src = source
    local seen = {}
    for _, robbery in pairs(activeRobberies) do
        if not seen[robbery] then
            seen[robbery] = true
            local leaving
            for id, s in pairs(robbery.members or {}) do if s == src then leaving = id end end
            if leaving then
                robbery.members[leaving] = nil
                if robbery.extra then robbery.extra[leaving] = nil end
                local nextId, nextSrc = next(robbery.members)
                if robbery.leader == leaving and not nextId then
                    -- Ingen igjen i ranet: avslutt det
                    robbery.state, robbery.completed = nil, os.time()
                    clearRobbery(leaving)
                else
                    activeRobberies[leaving] = nil
                    -- Den som startet ranet gikk: en av de andre tar over
                    if robbery.leader == leaving then robbery.leader, robbery.source = nextId, nextSrc end
                end
            end
        end
    end
    refreshStarted()
end)

-- ---------------------------------------------------------------------
-- Nøkkelen: ta den opp, og lås opp porten med den (eller som politi)
-- ---------------------------------------------------------------------
local function isPolice(source)
    local player = exports.qbx_core:GetPlayer(source)
    local job = player and player.PlayerData and player.PlayerData.job
    if not job then return false end
    for _, name in ipairs(shared.police.jobs) do
        if job.name == name then return job.onduty ~= false end
    end
    return false
end

local function nearShutter(source, sid)
    local raw = LoadResourceFile('shift_shutters', 'data/shutters.json')
    local list = raw and json.decode(raw) or {}
    local pos = GetEntityCoords(GetPlayerPed(source))
    for _, s in ipairs(list) do
        if (s.store == sid or shutterStore[s.store] == sid) and s.coords then
            if #(pos - vec3(s.coords.x, s.coords.y, s.coords.z)) <= KEY.unlockDistance then return true end
        end
    end
    return false
end

RegisterNetEvent('shift_storerobbery:pickKey', function(sid)
    local src = source
    sid = tonumber(sid)
    local key = sid and (GlobalState.storeKeys or {})[sid]
    if not key or not lockdowns[sid] then return end
    if #(GetEntityCoords(GetPlayerPed(src)) - vec3(key.x, key.y, key.z)) > KEY.pickupDistance then return end
    local ok, added = pcall(function()
        return exports.ox_inventory:AddItem(src, KEY.item, 1, { store = sid })
    end)
    if not ok or not added then
        TriggerClientEvent('lation_247robbery:Notify', src, 'Du har ikke plass til portnøkkelen.', 'error')
        return
    end
    setGlobalEntry('storeKeys', sid, nil)
    TriggerClientEvent('lation_247robbery:Notify', src, 'Du fant portnøkkelen. Bruk den på porten for å komme deg ut.', 'success')
end)

RegisterNetEvent('shift_storerobbery:unlockShutters', function(sid, method)
    local src = source
    sid = tonumber(sid)
    if not sid or not lockdowns[sid] or not nearShutter(src, sid) then return end
    -- Politi med skrutrekker (bare når de valgte politivalget; nøkkelen virker for alle)
    if method == 'police' and isPolice(src) then
        if (exports.ox_inventory:Search(src, 'count', 'screwdriver') or 0) < 1 then
            TriggerClientEvent('lation_247robbery:Notify', src, 'Du trenger en skrutrekker for å åpne porten.', 'error')
            return
        end
        endLockdown(sid)
        TriggerClientEvent('lation_247robbery:Notify', src, 'Porten er åpnet.', 'success')
        return
    end
    local count = exports.ox_inventory:Search(src, 'count', KEY.item) or 0
    if count < 1 then
        TriggerClientEvent('lation_247robbery:Notify', src, 'Porten er låst. Du trenger portnøkkelen.', 'error')
        return
    end
    exports.ox_inventory:RemoveItem(src, KEY.item, 1)
    endLockdown(sid)
    TriggerClientEvent('lation_247robbery:Notify', src, 'Nøkkelen passet. Porten går opp.', 'success')
end)

-- Åpne portene igjen hvis scriptet stoppes/restartes midt i et ran
AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for _, robbery in pairs(activeRobberies) do
        setShutters(robbery.storeId, false)
    end
    for sid in pairs(lockdowns) do setShutters(sid, false) end
    GlobalState.storeKeys, GlobalState.storeLockdown, GlobalState.storeBreached = {}, {}, {}
end)

-- Etter restart: butikker som fortsatt er i nedkjøling viser alarm til den er over.
-- Er STORE_COOLDOWN gjort kortere, kortes lagrede nedkjølinger ned tilsvarende.
CreateThread(function()
    for storeId in ipairs(stores.registers) do
        local sid = shutterStore[storeId] or storeId
        local key = ('storecd:%d'):format(sid)
        if GetResourceKvpInt(key) > os.time() + STORE_COOLDOWN then SetResourceKvpInt(key, os.time() + STORE_COOLDOWN) end
        if storeCooldownLeft(sid) > 0 then holdAlarmUntilCooldown(sid, storeId) end
    end
end)

-- /ranreset (admin): nullstiller din egen raner-nedkjøling og butikken du står i. For testing.
RegisterCommand('ranreset', function(src)
    if src == 0 then return end
    local identifier = GetIdentifier(src)
    if identifier then
        DeleteResourceKvp('robbercd:' .. identifier)
        if states[identifier] then states[identifier].completed = nil end -- gammel 10-min nedkjøling
    end
    local pos = GetEntityCoords(GetPlayerPed(src))
    local best, bestDist
    for id, c in ipairs(stores.registers) do
        local d = #(pos - c)
        if d < 40.0 and (not bestDist or d < bestDist) then best, bestDist = id, d end
    end
    if best then
        local sid = shutterStore[best] or best
        DeleteResourceKvp(('storecd:%d'):format(sid))
        DeleteResourceKvp(('storelocked:%d'):format(sid))
        if not lockdowns[sid] then
            setBreached(best, false)
            closeStoreTills(best)
            if sid ~= best then closeStoreTills(sid) end
        end
    end
    TriggerClientEvent('lation_247robbery:Notify', src,
        best and ('Nedkjøling nullstilt for deg og butikk %d.'):format(best) or 'Din nedkjøling er nullstilt.', 'success')
end, true)

InitializeStores()
