if not Config.Enabled then return end

-- Envei-bro: FiveM leser og logger, og sender (når konfigurert) til SHIFT RP | BOT.
-- Ingenting her tar imot kommandoer fra Discord. Lese-API-et (av som standard) kan bare lese.

local RESOURCE = GetCurrentResourceName()
local VERSION = GetResourceMetadata(RESOURCE, 'version', 0) or '1.0.0'
local BOOT_ID = tostring(os.time())
local STARTED_AT = os.time()

-- Identifikatorer boten får se. ip, hwid/tokens, steam, xbl osv. sendes aldri.
local ID_TYPES = { 'license', 'license2', 'discord', 'fivem' }
local ALLOWED_PREFIX = { license = true, license2 = true, discord = true, fivem = true }

-- Tabellene broen ser etter ved oppstart (rapporteres med `bridgeinfo` i konsollen).
local KNOWN_TABLES = {
    'players', 'users', 'player_groups', 'bans',
    'luxu_admin_bans', 'luxu_admin_warnings', 'luxu_admin_group_members',
    'shiftrp_bridge_sessions',
}

local function log(msg) print(('^5[%s]^7 %s'):format(RESOURCE, msg)) end
local function warn(msg) print(('^3[%s]^7 %s'):format(RESOURCE, msg)) end

local secret = GetConvar(Config.Bot.SecretConvar, '')
local url = Config.Bot.Url or ''
local botReady = false

if url == '' or url:find('PLASSHOLDER', 1, true) then
    log('Bot-URL er ikke satt i config.lua - logger bare lokalt.')
elseif url:sub(1, 8) ~= 'https://' then
    warn('Bot-URL må starte med https:// - sender ingenting.')
elseif secret == '' then
    warn(('Convar %s er tom - sender ingenting.'):format(Config.Bot.SecretConvar))
else
    botReady = true
    log('Sender hendelser til SHIFT RP | BOT.')
end

---------------------------------------------------------------------------------------
-- Hjelpere
---------------------------------------------------------------------------------------

local function asTable(value)
    if type(value) == 'table' then return value end
    if type(value) ~= 'string' or value == '' then return nil end
    local ok, result = pcall(json.decode, value)
    return ok and type(result) == 'table' and result or nil
end

local function stripDiscord(id)
    return type(id) == 'string' and (id:gsub('^discord:', '')) or nil
end

local function getIdentifiers(src)
    local ids = {}
    for i = 1, #ID_TYPES do
        ids[ID_TYPES[i]] = GetPlayerIdentifierByType(src, ID_TYPES[i])
    end
    ids.discord_id = stripDiscord(ids.discord)
    return ids
end

-- Tar en liste/map med identifikatorer og beholder bare de tillatte typene.
local function filterIdentifiers(list)
    local out = {}
    if type(list) ~= 'table' then return out end
    for _, id in pairs(list) do
        if type(id) == 'string' then
            local prefix = id:match('^(%w+):')
            if prefix and ALLOWED_PREFIX[prefix] then out[#out + 1] = id end
        end
    end
    return out
end

local function discordFromList(list)
    for i = 1, #list do
        if list[i]:find('^discord:') then return stripDiscord(list[i]) end
    end
end

-- Qbox lagrer license2 hvis den finnes, ellers license (players.license).
local function mainLicense(ids)
    return ids.license2 or ids.license
end

local function groupSummary(group)
    group = asTable(group)
    if not group then return nil end
    local grade = group.grade
    return {
        name = group.name,
        label = group.label,
        type = group.type,
        grade = type(grade) == 'table' and grade.level or grade,
        grade_name = type(grade) == 'table' and grade.name or nil,
        onduty = group.onduty,
        isboss = group.isboss,
    }
end

-- Bare RP-identitet og jobb. Penger, inventar, posisjon og telefonnummer sendes ikke.
local function charSummary(pd)
    local ci = asTable(pd.charinfo) or {}
    return {
        citizenid = pd.citizenid,
        cid = pd.cid,
        firstname = ci.firstname,
        lastname = ci.lastname,
        birthdate = ci.birthdate,
        gender = ci.gender,
        nationality = ci.nationality,
        job = groupSummary(pd.job),
        gang = groupSummary(pd.gang),
        jobs = pd.jobs,   -- qbx multijob { [jobb] = grad }, bare i live PlayerData
        gangs = pd.gangs,
    }
end

---------------------------------------------------------------------------------------
-- Utsending til boten (kø med batching og backoff)
---------------------------------------------------------------------------------------

local queue, seq, sending, failures = {}, 0, false, 0

local function push(eventType, data)
    seq = seq + 1
    if Config.Debug then log(('%s %s'):format(eventType, json.encode(data))) end
    if not botReady then return end
    if #queue >= Config.Bot.MaxQueue then table.remove(queue, 1) end
    queue[#queue + 1] = { id = BOOT_ID .. '-' .. seq, seq = seq, type = eventType, ts = os.time(), data = data }
end

local function flush()
    if not botReady or sending or #queue == 0 then return end
    local batch = {}
    for i = 1, math.min(#queue, Config.Bot.BatchSize) do batch[i] = queue[i] end
    local lastSeq = batch[#batch].seq
    sending = true

    PerformHttpRequest(url, function(status)
        sending = false
        if status >= 200 and status < 300 then
            while queue[1] and queue[1].seq <= lastSeq do table.remove(queue, 1) end
            if failures > 0 then log('Kontakt med boten igjen.') end
            failures = 0
        else
            failures = math.min(failures + 1, 5)
            if failures == 1 then warn(('Boten svarte %s - prøver igjen med økende pause.'):format(status)) end
        end
    end, 'POST', json.encode({
        source = RESOURCE,
        version = VERSION,
        server = Config.ServerId,
        boot = BOOT_ID,
        sent_at = os.time(),
        events = batch,
    }), {
        ['Content-Type'] = 'application/json',
        ['Authorization'] = 'Bearer ' .. secret,
    })
end

CreateThread(function()
    while true do
        local delay = Config.Bot.FlushInterval
        if failures > 0 then delay = math.min(60000, math.floor(delay * 2 ^ failures)) end
        Wait(delay)
        flush()
    end
end)

---------------------------------------------------------------------------------------
-- Databaseskjema
---------------------------------------------------------------------------------------

local schema = {}   -- [tabell] = { cols = { [kolonne] = true }, list = { ... } }
local dbReady = false

local function loadSchema()
    schema = {}
    local rows = MySQL.query.await([[
        SELECT TABLE_NAME AS t, COLUMN_NAME AS c
        FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME IN (?)
        ORDER BY TABLE_NAME, ORDINAL_POSITION
    ]], { KNOWN_TABLES }) or {}
    for i = 1, #rows do
        local entry = schema[rows[i].t]
        if not entry then
            entry = { cols = {}, list = {} }
            schema[rows[i].t] = entry
        end
        entry.cols[rows[i].c] = true
        entry.list[#entry.list + 1] = rows[i].c
    end
end

local function printSchema()
    log('Tabeller funnet i databasen:')
    for i = 1, #KNOWN_TABLES do
        local name = KNOWN_TABLES[i]
        local entry = schema[name]
        print(('   %-26s %s'):format(name, entry and table.concat(entry.list, ', ') or '^1(mangler)^7'))
    end
end

---------------------------------------------------------------------------------------
-- Spillere, karakterer og spilletid
---------------------------------------------------------------------------------------

local online = {}   -- [src] = { name, ids, joined, resumed, char = { citizenid, started, summary, rowId } }

local function trackPlayer(src, resumed)
    online[src] = { name = GetPlayerName(src), ids = getIdentifiers(src), joined = os.time(), resumed = resumed }
    return online[src]
end

local function closeRow(rowId, reason)
    MySQL.update(
        'UPDATE shiftrp_bridge_sessions SET ended_at = NOW(), seconds = TIMESTAMPDIFF(SECOND, started_at, NOW()), end_reason = ? WHERE id = ?',
        { tostring(reason or 'ukjent'):sub(1, 255), rowId })
end

local function openRow(p, char)
    if not (Config.Playtime.Enabled and dbReady) or char.rowId or char.opening then return end
    char.opening = true
    MySQL.insert('INSERT INTO shiftrp_bridge_sessions (license, discord, citizenid, name) VALUES (?, ?, ?, ?)',
        { mainLicense(p.ids), p.ids.discord_id, char.citizenid, p.name }, function(id)
            char.rowId = id
            -- Økten kan ha blitt avsluttet før INSERT-en kom tilbake.
            if id and char.endReason then closeRow(id, char.endReason) end
        end)
end

local function endCharSession(src, reason)
    local p = online[src]
    local char = p and p.char
    if not char then return end
    p.char = nil
    push('character_unload', {
        src = src,
        citizenid = char.citizenid,
        license = mainLicense(p.ids),
        discord_id = p.ids.discord_id,
        seconds = os.time() - char.started,
        reason = reason,
    })
    if char.rowId then closeRow(char.rowId, reason) else char.endReason = reason or 'ukjent' end
end

local function startCharSession(src, pd)
    if not src or not pd.citizenid then return end
    local p = online[src] or trackPlayer(src, true)
    if p.char and p.char.citizenid == pd.citizenid then return end
    if p.char then endCharSession(src, 'byttet karakter') end
    p.char = { citizenid = pd.citizenid, started = os.time(), summary = charSummary(pd) }
    openRow(p, p.char)
    push('character_load', {
        src = src,
        license = mainLicense(p.ids),
        discord_id = p.ids.discord_id,
        character = p.char.summary,
    })
end

---------------------------------------------------------------------------------------
-- Spillerarkiv (oppslag i databasen, også for offline spillere)
---------------------------------------------------------------------------------------

---@param q { discord?: string, license?: string, license2?: string, citizenid?: string }
local function buildProfile(q)
    if not schema.players then return nil end
    local licenses, seen = {}, {}
    local function addLicense(l)
        if l and not seen[l] then seen[l] = true; licenses[#licenses + 1] = l end
    end
    addLicense(q.license)
    addLicense(q.license2)
    local discord = q.discord

    if q.citizenid then
        addLicense(MySQL.scalar.await('SELECT license FROM players WHERE citizenid = ? LIMIT 1', { q.citizenid }))
    end

    local user
    if schema.users then
        if discord then
            user = MySQL.single.await('SELECT userId, username, license, license2, fivem, discord FROM users WHERE discord = ? LIMIT 1', { discord })
        elseif #licenses > 0 then
            user = MySQL.single.await('SELECT userId, username, license, license2, fivem, discord FROM users WHERE license IN (?) OR license2 IN (?) LIMIT 1', { licenses, licenses })
        end
        if user then
            addLicense(user.license2)
            addLicense(user.license)
            discord = discord or user.discord
        end
    end
    if #licenses == 0 then return nil end

    local rows = MySQL.query.await([[
        SELECT citizenid, cid, name, charinfo, job, gang,
               UNIX_TIMESTAMP(last_updated) AS last_updated, UNIX_TIMESTAMP(last_logged_out) AS last_logged_out
        FROM players WHERE license IN (?) ORDER BY cid
    ]], { licenses }) or {}

    local characters, byCitizen, citizenids = {}, {}, {}
    for i = 1, #rows do
        local c = charSummary(rows[i])
        c.last_updated = rows[i].last_updated
        c.last_logged_out = rows[i].last_logged_out
        c.jobs, c.gangs = {}, {}
        characters[#characters + 1] = c
        byCitizen[c.citizenid] = c
        citizenids[#citizenids + 1] = c.citizenid
    end

    if schema.player_groups and #citizenids > 0 then
        local groups = MySQL.query.await('SELECT citizenid, `group`, type, grade FROM player_groups WHERE citizenid IN (?)', { citizenids }) or {}
        for i = 1, #groups do
            local c = byCitizen[groups[i].citizenid]
            if c then (groups[i].type == 'gang' and c.gangs or c.jobs)[groups[i].group] = groups[i].grade end
        end
    end

    local playtimeTotal
    if schema.shiftrp_bridge_sessions then
        playtimeTotal = 0
        local sums = MySQL.query.await([[
            SELECT citizenid, SUM(seconds) AS seconds, COUNT(*) AS sessions, UNIX_TIMESTAMP(MAX(started_at)) AS last_session
            FROM shiftrp_bridge_sessions WHERE license IN (?) GROUP BY citizenid
        ]], { licenses }) or {}
        for i = 1, #sums do
            local seconds = tonumber(sums[i].seconds) or 0
            playtimeTotal = playtimeTotal + seconds
            local c = byCitizen[sums[i].citizenid]
            if c then
                c.playtime_seconds = seconds
                c.sessions = tonumber(sums[i].sessions)
                c.last_session = sums[i].last_session
            end
        end
    end

    -- Alle kjente nøkler for spilleren, brukt mot moderasjonstabellene.
    local keys = {}
    for i = 1, #licenses do keys[#keys + 1] = licenses[i] end
    for i = 1, #citizenids do keys[#keys + 1] = citizenids[i] end
    if discord then keys[#keys + 1] = discord end
    if user and user.fivem then keys[#keys + 1] = user.fivem end

    local bans, warnings = {}, {}
    if schema.bans then
        local r = MySQL.query.await('SELECT id, name, reason, expire, bannedby FROM bans WHERE license IN (?) OR discord = ?', { licenses, discord or '' }) or {}
        for i = 1, #r do
            bans[#bans + 1] = { origin = 'qbx_core', id = r[i].id, name = r[i].name, reason = r[i].reason, expires_at = r[i].expire, by = r[i].bannedby }
        end
    end
    if schema.luxu_admin_bans then
        local r = MySQL.query.await('SELECT id, player_name, reason, UNIX_TIMESTAMP(expires_at) AS expires_at, UNIX_TIMESTAMP(created_at) AS created_at, staff_id FROM luxu_admin_bans WHERE player_id IN (?)', { keys }) or {}
        for i = 1, #r do
            bans[#bans + 1] = { origin = 'luxu_admin', id = r[i].id, name = r[i].player_name, reason = r[i].reason, expires_at = r[i].expires_at, created_at = r[i].created_at, staff_id = r[i].staff_id }
        end
    end
    if schema.luxu_admin_warnings then
        local r = MySQL.query.await('SELECT id, player_name, reason, UNIX_TIMESTAMP(created_at) AS created_at, staff_id FROM luxu_admin_warnings WHERE player_id IN (?)', { keys }) or {}
        for i = 1, #r do
            warnings[#warnings + 1] = { origin = 'luxu_admin', id = r[i].id, name = r[i].player_name, reason = r[i].reason, created_at = r[i].created_at, staff_id = r[i].staff_id }
        end
    end

    return {
        discord_id = stripDiscord(discord),
        licenses = licenses,
        user = user and { user_id = user.userId, username = user.username, fivem = user.fivem } or nil,
        characters = characters,
        playtime_seconds = playtimeTotal,
        bans = bans,
        warnings = warnings,
    }
end

---------------------------------------------------------------------------------------
-- Serverstatus
---------------------------------------------------------------------------------------

local function buildStatus()
    local players = GetPlayers()
    local list
    if Config.Status.IncludePlayerList then
        list = {}
        for i = 1, #players do
            local src = tonumber(players[i])
            local p = online[src]
            local job = p and p.char and p.char.summary.job
            list[#list + 1] = {
                src = src,
                name = GetPlayerName(src),
                discord_id = p and p.ids.discord_id,
                citizenid = p and p.char and p.char.citizenid,
                job = job and job.name,
                job_label = job and job.label,
                onduty = job and job.onduty,
                ping = GetPlayerPing(src),
            }
        end
    end
    return {
        online = #players,
        max = GetConvarInt('sv_maxclients', 0),
        hostname = GetConvar('sv_projectName', GetConvar('sv_hostname', '')),
        uptime_seconds = math.floor(GetGameTimer() / 1000),   -- siden FXServer startet
        bridge_uptime_seconds = os.time() - STARTED_AT,
        players = list,
    }
end

---------------------------------------------------------------------------------------
-- Join / leave / karakter / jobb
---------------------------------------------------------------------------------------

AddEventHandler('playerJoining', function()
    local src = tonumber(source)
    local p = trackPlayer(src, false)
    push('player_join', { src = src, name = p.name, ids = p.ids, discord_id = p.ids.discord_id })

    if Config.Bot.SendProfileOnJoin and botReady and dbReady then
        local q = { license = p.ids.license, license2 = p.ids.license2, discord = p.ids.discord }
        CreateThread(function()
            local profile = buildProfile(q)
            if profile then push('player_profile', profile) end
        end)
    end
end)

AddEventHandler('playerDropped', function(reason)
    local src = tonumber(source)
    local p = online[src]
    if not p then return end
    endCharSession(src, reason)
    push('player_leave', {
        src = src,
        name = p.name,
        ids = p.ids,
        discord_id = p.ids.discord_id,
        reason = reason,
        seconds = os.time() - p.joined,
        resumed = p.resumed,   -- true = økten startet før broen (re)startet, sekundene er for lave
    })
    online[src] = nil
end)

AddEventHandler('QBCore:Server:PlayerLoaded', function(player)
    local pd = player and player.PlayerData
    if not pd then return end
    startCharSession(tonumber(pd.source), pd)
end)

AddEventHandler('QBCore:Server:OnPlayerUnload', function(src)
    endCharSession(tonumber(src), 'logget ut')
end)

-- Qbox fyrer denne både ved jobbytte og av/på tjeneste.
AddEventHandler('QBCore:Server:OnJobUpdate', function(src, job)
    src = tonumber(src)
    local p = online[src]
    if not (p and p.char) then return end
    local new, old = groupSummary(job), p.char.summary.job
    if new and old and new.name == old.name and new.grade == old.grade and new.onduty == old.onduty then return end
    p.char.summary.job = new
    push('job_update', { src = src, citizenid = p.char.citizenid, discord_id = p.ids.discord_id, job = new, previous = old })
end)

-- Multijob/gjeng: grade = nil betyr fjernet. Gjelder både jobber og gjenger.
AddEventHandler('qbx_core:server:onGroupUpdate', function(src, groupName, grade)
    src = tonumber(src)
    local p = online[src]
    if not (p and p.char) then return end
    push('group_update', { src = src, citizenid = p.char.citizenid, discord_id = p.ids.discord_id, group = groupName, grade = grade })
end)

---------------------------------------------------------------------------------------
-- Moderering: txAdmin (events)
---------------------------------------------------------------------------------------

local function targetFromSrc(src)
    src = tonumber(src)
    local p = src and online[src]
    if not p then return {} end
    return { src = src, name = p.name, ids = filterIdentifiers(p.ids), discord_id = p.ids.discord_id, citizenid = p.char and p.char.citizenid }
end

local function targetFromIds(name, netId, idList)
    local ids = filterIdentifiers(idList)
    local t = targetFromSrc(netId)
    t.name = name or t.name
    t.ids = #ids > 0 and ids or t.ids or {}
    t.discord_id = discordFromList(t.ids) or t.discord_id
    return t
end

AddEventHandler('txAdmin:events:playerKicked', function(e)
    push('moderation', { action = 'kick', origin = 'txadmin', author = e.author, reason = e.reason, target = targetFromSrc(e.target) })
end)

AddEventHandler('txAdmin:events:playerWarned', function(e)
    push('moderation', {
        action = 'warn', origin = 'txadmin', action_id = e.actionId, author = e.author, reason = e.reason,
        target = targetFromIds(e.targetName, e.targetNetId, e.targetIds),
    })
end)

AddEventHandler('txAdmin:events:playerBanned', function(e)
    push('moderation', {
        action = 'ban', origin = 'txadmin', action_id = e.actionId, author = e.author, reason = e.reason,
        expires_at = e.expiration or nil, duration = e.durationTranslated,
        target = targetFromIds(e.targetName, e.targetNetId, e.targetIds),
    })
end)

AddEventHandler('txAdmin:events:actionRevoked', function(e)
    push('moderation', {
        action = 'revoke', origin = 'txadmin', action_id = e.actionId, revoked_type = e.actionType,
        reason = e.actionReason, author = e.actionAuthor, revoked_by = e.revokedBy,
        target = targetFromIds(e.playerName, nil, e.playerIds),
    })
end)

AddEventHandler('txAdmin:events:scheduledRestart', function(e)
    push('server_restart_scheduled', { seconds_remaining = e.secondsRemaining })
end)

AddEventHandler('txAdmin:events:serverShuttingDown', function(e)
    push('server_shutdown', { delay = e.delay, author = e.author, message = e.message })
    flush()
end)

---------------------------------------------------------------------------------------
-- Moderering: Qbox og luxu_admin (leser nye rader, ingen events finnes)
---------------------------------------------------------------------------------------

local function luxuTarget(r)
    local ids = filterIdentifiers(asTable(r.identifiers))
    return { name = r.player_name, player_id = r.player_id, ids = ids, discord_id = discordFromList(ids) }
end

local WATCHERS = {
    bans = {
        sql = 'SELECT id, name, license, discord, reason, expire, bannedby FROM bans WHERE id > ? ORDER BY id LIMIT 50',
        map = function(r)
            local ids = filterIdentifiers({ r.license, r.discord })
            return {
                action = 'ban', origin = 'qbx_core', action_id = r.id, author = r.bannedby, reason = r.reason,
                expires_at = r.expire, target = { name = r.name, ids = ids, discord_id = discordFromList(ids) },
            }
        end,
    },
    luxu_admin_bans = {
        sql = 'SELECT id, player_name, player_id, identifiers, reason, UNIX_TIMESTAMP(expires_at) AS expires_at, UNIX_TIMESTAMP(created_at) AS created_at, staff_id FROM luxu_admin_bans WHERE id > ? ORDER BY id LIMIT 50',
        map = function(r)
            return {
                action = 'ban', origin = 'luxu_admin', action_id = r.id, staff_id = r.staff_id, reason = r.reason,
                expires_at = r.expires_at, created_at = r.created_at, target = luxuTarget(r),
            }
        end,
    },
    luxu_admin_warnings = {
        sql = 'SELECT id, player_name, player_id, reason, UNIX_TIMESTAMP(created_at) AS created_at, staff_id FROM luxu_admin_warnings WHERE id > ? ORDER BY id LIMIT 50',
        map = function(r)
            return {
                action = 'warn', origin = 'luxu_admin', action_id = r.id, staff_id = r.staff_id, reason = r.reason,
                created_at = r.created_at, target = luxuTarget(r),
            }
        end,
    },
}

-- luxu_admin lagrer bare staff_id; slå opp kallenavnet hvis tabellen finnes.
local staffNames = {}
local function staffName(id)
    if not id or not schema.luxu_admin_group_members then return nil end
    if staffNames[id] == nil then
        staffNames[id] = MySQL.scalar.await('SELECT nickname FROM luxu_admin_group_members WHERE id = ?', { id }) or false
    end
    return staffNames[id] or nil
end

local lastIds = {}

-- Første gang starter vi på nåværende MAX(id), så gamle bans ikke sendes på nytt.
-- Deretter huskes siste id i KVP, så vi tar igjen det som skjedde mens ressursen var nede.
local function initWatcher(name)
    if GetResourceKvpString('init:' .. name) ~= '1' then
        local maxId = MySQL.scalar.await(('SELECT COALESCE(MAX(id), 0) FROM `%s`'):format(name)) or 0
        SetResourceKvpInt('lastid:' .. name, maxId)
        SetResourceKvp('init:' .. name, '1')
    end
    lastIds[name] = GetResourceKvpInt('lastid:' .. name)
end

local function pollWatcher(name)
    local w = WATCHERS[name]
    local rows = MySQL.query.await(w.sql, { lastIds[name] }) or {}
    for i = 1, #rows do
        local event = w.map(rows[i])
        if event.staff_id then event.author = staffName(event.staff_id) end
        push('moderation', event)
        lastIds[name] = rows[i].id
    end
    if #rows > 0 then SetResourceKvpInt('lastid:' .. name, lastIds[name]) end
end

---------------------------------------------------------------------------------------
-- Oppstart
---------------------------------------------------------------------------------------

MySQL.ready(function()
    if Config.Playtime.Enabled then
        MySQL.query.await([[
            CREATE TABLE IF NOT EXISTS `shiftrp_bridge_sessions` (
                `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
                `license` VARCHAR(60) NOT NULL,
                `discord` VARCHAR(30) DEFAULT NULL,
                `citizenid` VARCHAR(50) DEFAULT NULL,
                `name` VARCHAR(255) DEFAULT NULL,
                `started_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                `ended_at` DATETIME DEFAULT NULL,
                `seconds` INT UNSIGNED NOT NULL DEFAULT 0,
                `end_reason` VARCHAR(255) DEFAULT NULL,
                PRIMARY KEY (`id`),
                KEY `license` (`license`),
                KEY `discord` (`discord`),
                KEY `citizenid` (`citizenid`)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
        ]])
        -- Økter som ble stående åpne etter krasj/restart: avslutt dem på siste mellomlagring.
        MySQL.update.await([[
            UPDATE shiftrp_bridge_sessions
            SET ended_at = DATE_ADD(started_at, INTERVAL seconds SECOND), end_reason = 'server/ressurs stoppet'
            WHERE ended_at IS NULL
        ]])
    end

    loadSchema()
    printSchema()
    dbReady = true

    -- Spillere som allerede er inne (ressursen ble restartet).
    for _, s in ipairs(GetPlayers()) do
        local src = tonumber(s)
        local p = online[src] or trackPlayer(src, true)
        local player = exports.qbx_core:GetPlayer(src)
        if player and player.PlayerData then startCharSession(src, player.PlayerData) end
        if p.char then openRow(p, p.char) end
    end

    push('bridge_started', buildStatus())

    CreateThread(function()
        while true do
            Wait(Config.Status.Interval * 1000)
            push('server_status', buildStatus())
        end
    end)

    if Config.Playtime.Enabled then
        CreateThread(function()
            while true do
                Wait(Config.Playtime.UpdateInterval * 1000)
                local ids = {}
                for _, p in pairs(online) do
                    if p.char and p.char.rowId then ids[#ids + 1] = p.char.rowId end
                end
                if #ids > 0 then
                    MySQL.update('UPDATE shiftrp_bridge_sessions SET seconds = TIMESTAMPDIFF(SECOND, started_at, NOW()) WHERE id IN (?)', { ids })
                end
            end
        end)
    end

    local active = {}
    for name in pairs(WATCHERS) do
        if Config.Moderation.Tables[name] and schema[name] then
            initWatcher(name)
            active[#active + 1] = name
        end
    end
    if #active > 0 then
        CreateThread(function()
            while true do
                Wait(Config.Moderation.PollInterval * 1000)
                for i = 1, #active do pollWatcher(active[i]) end
            end
        end)
    end
end)

AddEventHandler('onResourceStop', function(name)
    if name ~= RESOURCE then return end
    for _, p in pairs(online) do
        if p.char and p.char.rowId then closeRow(p.char.rowId, 'ressurs stoppet') end
    end
end)

RegisterCommand('bridgeinfo', function(src)
    if src ~= 0 then return end
    local tracked = 0
    for _ in pairs(online) do tracked = tracked + 1 end
    log(('bot=%s, kø=%d, feil på rad=%d, spillere sporet=%d'):format(
        botReady and 'på' or 'av (bare lokal logging)', #queue, failures, tracked))
    printSchema()
end, true)

---------------------------------------------------------------------------------------
-- Lese-API (pull) - av som standard, se config.lua
---------------------------------------------------------------------------------------

if not Config.HttpApi.Enabled then return end

if secret == '' or #Config.HttpApi.AllowedIps == 0 then
    warn('HttpApi er slått på, men hemmelighet eller AllowedIps mangler - API-et er ikke startet.')
    return
end

local allowedIps = {}
for i = 1, #Config.HttpApi.AllowedIps do allowedIps[Config.HttpApi.AllowedIps[i]] = true end

local function safeEqual(a, b)
    if #a ~= #b then return false end
    local diff = 0
    for i = 1, #a do diff = diff | (a:byte(i) ~ b:byte(i)) end
    return diff == 0
end

local function parsePath(path)
    local route, qs = (path or ''):match('^([^?]*)%??(.*)$')
    local params = {}
    for k, v in (qs or ''):gmatch('([^&=]+)=([^&]*)') do
        params[k] = v:gsub('%%(%x%x)', function(h) return string.char(tonumber(h, 16)) end)
    end
    return route, params
end

SetHttpHandler(function(req, res)
    local function reply(code, body)
        res.writeHead(code, { ['Content-Type'] = 'application/json' })
        res.send(json.encode(body))
    end

    local ip = (req.address or ''):match('^%[?(.-)%]?:%d+$') or req.address
    if not allowedIps[ip] then return reply(403, { error = 'forbidden' }) end
    if req.method ~= 'GET' then return reply(405, { error = 'method_not_allowed' }) end

    local headers = req.headers or {}
    local auth = headers['Authorization'] or headers['authorization'] or ''
    if not safeEqual(auth, 'Bearer ' .. secret) then return reply(401, { error = 'unauthorized' }) end

    local route, params = parsePath(req.path)
    if route == '/status' then
        return reply(200, buildStatus())
    elseif route == '/player' then
        local q = {}
        if params.discord and params.discord:match('^%d+$') then q.discord = 'discord:' .. params.discord end
        if params.license and params.license:match('^license2?:%x+$') then q.license = params.license end
        if params.citizenid and params.citizenid:match('^%w+$') and #params.citizenid <= 50 then q.citizenid = params.citizenid end
        if not (q.discord or q.license or q.citizenid) then return reply(400, { error = 'discord, license eller citizenid kreves' }) end
        if not dbReady then return reply(503, { error = 'not_ready' }) end
        CreateThread(function()
            local profile = buildProfile(q)
            if profile then reply(200, profile) else reply(404, { error = 'not_found' }) end
        end)
        return
    end
    reply(404, { error = 'not_found' })
end)

log(('Lese-API aktivt på /%s/status og /%s/player'):format(RESOURCE, RESOURCE))
