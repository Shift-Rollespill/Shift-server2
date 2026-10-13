local machines = {}      -- [id] = { id, prop, profile, coords = vec3, heading }
local sessions = {}      -- [machineId] = { owner = src, viewers = { [src] = true }, viewerCount, boot, snapshot }
local sessionByOwner = {} -- [src] = machineId

local function isAdmin(src)
    if not src or src <= 0 then return false end
    if Config.RequireAdmin == false then return true end
    return IsPlayerAceAllowed(tostring(src), Config.AdminAce)
end

local function serialize(machine)
    return {
        id = machine.id,
        prop = machine.prop,
        profile = machine.profile,
        coords = { x = machine.coords.x, y = machine.coords.y, z = machine.coords.z },
        heading = machine.heading
    }
end

local function allMachines()
    local list = {}
    for _, machine in pairs(machines) do list[#list + 1] = serialize(machine) end
    return list
end

local function syncAll(target)
    local list = allMachines()
    if target then
        TriggerClientEvent('shift_fruitos:sync', target, list, isAdmin(target))
    else
        for _, playerId in ipairs(GetPlayers()) do
            local src = tonumber(playerId)
            TriggerClientEvent('shift_fruitos:sync', src, list, isAdmin(src))
        end
    end
end

-- Fjernede props i verden: [id] = { id, model, x, y, z, radius }
local removed = {}
local addRemoved   -- settes under «fjerne props» (brukes også av /fruitos erstatt)

local function syncRemoved(target)
    local list = {}
    for _, entry in pairs(removed) do list[#list + 1] = entry end
    TriggerClientEvent('shift_fruitos:removedSync', target or -1, list)
end

CreateThread(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `shift_fruitos_machines` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `prop` VARCHAR(50) NOT NULL,
            `profile` VARCHAR(50) NOT NULL,
            `x` DOUBLE NOT NULL, `y` DOUBLE NOT NULL, `z` DOUBLE NOT NULL,
            `heading` DOUBLE NOT NULL DEFAULT 0,
            `created_by` VARCHAR(60) NULL,
            PRIMARY KEY (`id`)
        )
    ]])
    -- Props i verden som er fjernet med /fjernprop (skjules for alle).
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `shift_fruitos_removed` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `model` BIGINT NOT NULL,
            `x` DOUBLE NOT NULL, `y` DOUBLE NOT NULL, `z` DOUBLE NOT NULL,
            `created_by` VARCHAR(60) NULL,
            PRIMARY KEY (`id`)
        )
    ]])
    -- Radius: 0,3 m for props man siktet på, større for /fjernprop modell.
    MySQL.query.await('ALTER TABLE shift_fruitos_removed ADD COLUMN IF NOT EXISTS `radius` DOUBLE NOT NULL DEFAULT 0.3')
    -- Maskinen som erstattet propen (/fruitos erstatt), så erstattingen kan angres.
    MySQL.query.await('ALTER TABLE shift_fruitos_removed ADD COLUMN IF NOT EXISTS `machine_id` INT NULL DEFAULT NULL')
    -- Props som ble erstattet med den gamle «/fruitos erstatt» flyttes over hit.
    if MySQL.scalar.await("SHOW TABLES LIKE 'shift_fruitos_hidden'") then
        MySQL.query.await("INSERT INTO shift_fruitos_removed (model, x, y, z, created_by) SELECT model, x, y, z, 'erstatt' FROM shift_fruitos_hidden")
        MySQL.query.await('DELETE FROM shift_fruitos_hidden')
    end
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `shift_fruitos_scores` (
            `game` VARCHAR(20) NOT NULL,
            `citizenid` VARCHAR(50) NOT NULL,
            `name` VARCHAR(80) NOT NULL,
            `score` INT NOT NULL DEFAULT 0,
            PRIMARY KEY (`game`, `citizenid`)
        )
    ]])

    for _, row in ipairs(MySQL.query.await('SELECT * FROM shift_fruitos_machines') or {}) do
        if Config.Props[row.prop] and Config.Machines[row.profile] then
            machines[row.id] = { id = row.id, prop = row.prop, profile = row.profile, coords = vec3(row.x, row.y, row.z), heading = row.heading + 0.0 }
        else
            print(('[shift_fruitos] Maskin %d bruker ukjent prop/oppsett (%s/%s) og lastes ikke.'):format(row.id, row.prop, row.profile))
        end
    end
    for _, row in ipairs(MySQL.query.await('SELECT id, model, x, y, z, radius, machine_id FROM shift_fruitos_removed') or {}) do
        removed[row.id] = { id = row.id, model = row.model, x = row.x, y = row.y, z = row.z, radius = row.radius, machineId = row.machine_id }
    end
    syncAll()
    syncRemoved()
end)

RegisterNetEvent('shift_fruitos:requestSync', function()
    syncAll(source)
    syncRemoved(source)
end)

-- ---------------------------------------------------------------------------
-- Tilgang
-- ---------------------------------------------------------------------------
local function getPlayerJob(src)
    local player = exports.qbx_core:GetPlayer(src)
    local job = player and player.PlayerData.job
    if not job then return nil, 0 end
    local grade = type(job.grade) == 'table' and (job.grade.level or 0) or (job.grade or 0)
    return job.name, grade
end

local function appAllowed(src, profile, entry)
    local jobName, grade = getPlayerJob(src)
    return AppAllowed(profile, entry, jobName, grade)
end

local function nearMachine(src, machine, distance)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return false end
    return #(GetEntityCoords(ped) - machine.coords) <= distance
end

-- ---------------------------------------------------------------------------
-- Økter
-- ---------------------------------------------------------------------------
-- Speiling: spillere innen Config.MirrorDistance fra en maskin som er i bruk
-- ser skjermen (egen kopi av skrivebordet hos hver tilskuer). Bare maskiner i
-- bruk, bare de som står ved siden av, og eieren sender bare input/vinduer
-- når noen faktisk ser på.
local function setViewerCount(session)
    local n = 0
    for _ in pairs(session.viewers) do n = n + 1 end
    if n ~= session.viewerCount then
        session.viewerCount = n
        TriggerClientEvent('shift_fruitos:viewers', session.owner, n)
    end
end

local viewerOf = {}   -- [src] = maskinen tilskueren ser på (én om gangen)

local function removeViewer(session, machineId, src)
    if not session.viewers[src] then return end
    session.viewers[src] = nil
    viewerOf[src] = nil
    TriggerClientEvent('shift_fruitos:mirrorClose', src, machineId)
end

local function endSession(machineId)
    local session = sessions[machineId]
    if not session then return end
    for viewer in pairs(session.viewers) do
        viewerOf[viewer] = nil
        TriggerClientEvent('shift_fruitos:mirrorClose', viewer, machineId)
    end
    sessionByOwner[session.owner] = nil
    sessions[machineId] = nil
end

lib.callback.register('shift_fruitos:open', function(src, machineId)
    local machine = machines[tonumber(machineId)]
    if not machine then return { ok = false, message = 'Maskinen finnes ikke.' } end
    if not nearMachine(src, machine, Config.UseDistance + 1.5) then return { ok = false, message = 'Du står for langt unna.' } end

    -- Alle kan bruke maskinen; appene som krever jobb viser en innlogging
    -- (og PlayerHasApp under sier nei til andre enn de som jobber der).
    local current = sessions[machine.id]
    if current and current.owner ~= src and GetPlayerPing(current.owner) > 0 then
        return { ok = false, message = 'Noen bruker allerede denne PC-en.' }
    end
    if sessionByOwner[src] and sessionByOwner[src] ~= machine.id then endSession(sessionByOwner[src]) end
    if current then endSession(machine.id) end

    sessions[machine.id] = { owner = src, viewers = {}, viewerCount = 0 }
    sessionByOwner[src] = machine.id
    return { ok = true, machine = serialize(machine) }
end)

-- Eierens oppstartsdata (skrivebordet slik eieren ser det) til tilskuerne.
RegisterNetEvent('shift_fruitos:shareBoot', function(boot)
    local src = source
    local session = sessions[sessionByOwner[src] or -1]
    if not session or type(boot) ~= 'table' then return end
    local size = #json.encode(boot)
    if size > 60000 then return end
    boot.mirror = true
    boot.autostart = nil   -- vinduene kommer fra eierens øyeblikksbilde
    session.boot = boot
end)

-- Hvilke vinduer som er åpne hos eieren (sendes bare når noen ser på).
RegisterNetEvent('shift_fruitos:snapshot', function(snapshot)
    local src = source
    local machineId = sessionByOwner[src]
    local session = machineId and sessions[machineId]
    if not session or type(snapshot) ~= 'table' or #json.encode(snapshot) > 20000 then return end
    session.snapshot = snapshot
    for viewer in pairs(session.viewers) do
        TriggerClientEvent('shift_fruitos:mirrorSnapshot', viewer, machineId, snapshot)
    end
end)

local validInput = { move = true, down = true, up = true, wheel = true, key = true }
RegisterNetEvent('shift_fruitos:input', function(kind, a, b)
    local src = source
    local machineId = sessionByOwner[src]
    local session = machineId and sessions[machineId]
    if not session or session.viewerCount == 0 or not validInput[kind] then return end
    if kind == 'move' then
        a = math.max(0.0, math.min(1.0, tonumber(a) or 0.5))
        b = math.max(0.0, math.min(1.0, tonumber(b) or 0.5))
    elseif kind == 'wheel' then
        a = (tonumber(a) or 0) >= 0 and 120 or -120
    elseif kind == 'key' then
        if type(a) ~= 'table' or type(a.key) ~= 'string' or #a.key > 20 then return end
        a = { key = a.key, shift = a.shift == true, ctrl = a.ctrl == true }
    end
    for viewer in pairs(session.viewers) do
        TriggerClientEvent('shift_fruitos:mirrorInput', viewer, machineId, kind, a, b)
    end
end)

-- App-data (f.eks. bilkjøpet) til tilskuerne, så de ser eierens data.
RegisterNetEvent('shift_fruitos:appMessage', function(appId, message)
    local src = source
    local machineId = sessionByOwner[src]
    local session = machineId and sessions[machineId]
    if not session or session.viewerCount == 0 or type(appId) ~= 'string' or #appId > 40 then return end
    if #json.encode(message) > 200000 then return end
    for viewer in pairs(session.viewers) do
        TriggerClientEvent('shift_fruitos:mirrorApp', viewer, machineId, appId, message)
    end
end)

-- Hvem står ved en maskin i bruk? Sjekkes hvert sekund, bare for maskiner i bruk.
CreateThread(function()
    while true do
        Wait(1000)
        if next(sessions) then
            local players = GetPlayers()
            local enter = Config.MirrorDistance
            local leave = Config.MirrorDistance + 1.0
            for machineId, session in pairs(sessions) do
                local machine = machines[machineId]
                if machine and session.boot then
                    for _, id in ipairs(players) do
                        local src = tonumber(id)
                        if src ~= session.owner and not sessionByOwner[src] then
                            local ped = GetPlayerPed(src)
                            local dist = ped and ped ~= 0 and #(GetEntityCoords(ped) - machine.coords) or math.huge
                            if session.viewers[src] then
                                if dist > leave then removeViewer(session, machineId, src) end
                            elseif dist <= enter and not viewerOf[src] then
                                session.viewers[src] = true
                                viewerOf[src] = machineId
                                TriggerClientEvent('shift_fruitos:mirrorOpen', src, machineId, session.boot, session.snapshot)
                            end
                        elseif session.viewers[src] then
                            removeViewer(session, machineId, src)
                        end
                    end
                    setViewerCount(session)
                end
            end
        end
    end
end)

RegisterNetEvent('shift_fruitos:close', function()
    local machineId = sessionByOwner[source]
    if machineId then endSession(machineId) end
end)

AddEventHandler('playerDropped', function()
    local src = source
    if sessionByOwner[src] then endSession(sessionByOwner[src]) end
    viewerOf[src] = nil
    for _, session in pairs(sessions) do
        if session.viewers[src] then session.viewers[src] = nil; setViewerCount(session) end
    end
end)


-- ---------------------------------------------------------------------------
-- Admin: plassere, flytte og slette maskiner
-- ---------------------------------------------------------------------------
local function validPlacement(data)
    return type(data) == 'table' and Config.Props[data.prop] and Config.Machines[data.profile]
        and type(data.coords) == 'table' and tonumber(data.coords.x) and tonumber(data.coords.y) and tonumber(data.coords.z)
end

RegisterNetEvent('shift_fruitos:place', function(data)
    local src = source
    local id
    if not isAdmin(src) or not validPlacement(data) then return end
    local heading = (tonumber(data.heading) or 0.0) % 360.0
    local c = data.coords
    if data.id and machines[tonumber(data.id)] then
        local machine = machines[tonumber(data.id)]
        MySQL.update.await('UPDATE shift_fruitos_machines SET prop = ?, profile = ?, x = ?, y = ?, z = ?, heading = ? WHERE id = ?',
            { data.prop, data.profile, c.x, c.y, c.z, heading, machine.id })
        machine.prop, machine.profile, machine.coords, machine.heading = data.prop, data.profile, vec3(c.x, c.y, c.z), heading
        endSession(machine.id)
    else
        id = MySQL.insert.await('INSERT INTO shift_fruitos_machines (prop, profile, x, y, z, heading, created_by) VALUES (?, ?, ?, ?, ?, ?, ?)',
            { data.prop, data.profile, c.x, c.y, c.z, heading, GetPlayerName(src) })
        if not id then return end
        machines[id] = { id = id, prop = data.prop, profile = data.profile, coords = vec3(c.x, c.y, c.z), heading = heading }
    end
    syncAll()
    -- /fruitos erstatt: propen maskinen erstatter skjules for alle.
    if data.hide and not data.id then addRemoved(src, data.hide, id) end
    TriggerClientEvent('ox_lib:notify', src, { type = 'success', description = data.hide and not data.id and 'Propen er byttet ut med en FruitOS-maskin.' or 'Maskinen er lagret.' })
end)

RegisterNetEvent('shift_fruitos:delete', function(machineId)
    local src = source
    machineId = tonumber(machineId)
    if not isAdmin(src) or not machines[machineId] then return end
    endSession(machineId)
    MySQL.update.await('DELETE FROM shift_fruitos_machines WHERE id = ?', { machineId })
    machines[machineId] = nil
    syncAll()
    TriggerClientEvent('ox_lib:notify', src, { type = 'success', description = 'Maskinen er slettet.' })
end)

-- ---------------------------------------------------------------------------
-- Admin: fjerne props i verden (/fjernprop)
-- ---------------------------------------------------------------------------
-- Skjuler en prop i verden for alle. data = { model, x, y, z, radius? }
addRemoved = function(src, data, machineId)
    if type(data) ~= 'table' then return nil end
    local model, x, y, z = tonumber(data.model), tonumber(data.x), tonumber(data.y), tonumber(data.z)
    if math.type(model) ~= 'integer' or not x or not y or not z then return nil end
    local radius = math.min(math.max(tonumber(data.radius) or 0.3, 0.1), 5.0)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 or #(GetEntityCoords(ped) - vec3(x, y, z)) > 25.0 then return nil end
    local id = MySQL.insert.await('INSERT INTO shift_fruitos_removed (model, x, y, z, radius, machine_id, created_by) VALUES (?, ?, ?, ?, ?, ?, ?)',
        { model, x, y, z, radius, machineId, GetPlayerName(src) })
    if not id then return nil end
    removed[id] = { id = id, model = model, x = x, y = y, z = z, radius = radius, machineId = machineId }
    syncRemoved()
    return id
end

RegisterNetEvent('shift_fruitos:removeProp', function(data)
    local src = source
    if not isAdmin(src) then return end
    if addRemoved(src, data) then
        TriggerClientEvent('ox_lib:notify', src, { type = 'success', description = 'Propen er fjernet. /fjernprop angre henter den tilbake.' })
    end
end)

-- Faste MLO-props som spillet ikke lar oss sikte på (tools/build_mlo_index.py).
-- Lagres i et rutenett så oppslag rundt en spiller går raskt.
local MLO_CELL = 32.0
local mloGrid, mloNames = {}, {}

CreateThread(function()
    local raw = LoadResourceFile(GetCurrentResourceName(), 'data/mlo_props.json')
    if not raw then return end
    local ok, data = pcall(json.decode, raw)
    if not ok or type(data) ~= 'table' then
        print('[shift_fruitos] Kunne ikke lese data/mlo_props.json.')
        return
    end
    mloNames = data.names or {}
    local count = 0
    for _, p in ipairs(data.props or {}) do
        local key = math.floor(p[2] / MLO_CELL) .. ':' .. math.floor(p[3] / MLO_CELL)
        local cell = mloGrid[key]
        if not cell then cell = {}; mloGrid[key] = cell end
        cell[#cell + 1] = p
        count = count + 1
    end
    print(('[shift_fruitos] %d MLO-props lastet for /fjernprop.'):format(count))
end)

-- MLO-props innen 30 m fra spilleren: { m = modellhash, n = navn, x, y, z }
lib.callback.register('shift_fruitos:mloPropsNear', function(src)
    if not isAdmin(src) then return {} end
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return {} end
    local pos = GetEntityCoords(ped)
    local out = {}
    local cx, cy = math.floor(pos.x / MLO_CELL), math.floor(pos.y / MLO_CELL)
    for x = cx - 1, cx + 1 do
        for y = cy - 1, cy + 1 do
            for _, p in ipairs(mloGrid[x .. ':' .. y] or {}) do
                local dx, dy, dz = p[2] - pos.x, p[3] - pos.y, p[4] - pos.z
                if dx * dx + dy * dy + dz * dz <= 900.0 then
                    out[#out + 1] = { m = p[1], n = mloNames[p[5] + 1], x = p[2], y = p[3], z = p[4], h = p[6] }
                end
            end
        end
    end
    return out
end)

-- /fruitos angre: sletter maskinen og henter tilbake propen den erstattet.
RegisterNetEvent('shift_fruitos:undoReplace', function(machineId)
    local src = source
    machineId = tonumber(machineId)
    if not isAdmin(src) or not machineId or not machines[machineId] then return end
    local entryId
    for id, entry in pairs(removed) do
        if entry.machineId == machineId then entryId = id break end
    end
    if not entryId then
        TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Denne maskinen erstattet ingen prop. Bruk /fruitos slett.' })
        return
    end
    endSession(machineId)
    MySQL.update.await('DELETE FROM shift_fruitos_machines WHERE id = ?', { machineId })
    MySQL.update.await('DELETE FROM shift_fruitos_removed WHERE id = ?', { entryId })
    machines[machineId] = nil
    removed[entryId] = nil
    syncAll()
    syncRemoved()
    TriggerClientEvent('ox_lib:notify', src, { type = 'success', description = 'Erstattingen er angret. Den opprinnelige propen er tilbake.' })
end)

-- Andre ressurser (f.eks. katalogskjermene i shift_bilforhandler) kan skjule en
-- prop for alle via samme system: data = { model, x, y, z, radius? }.
-- Spilleren må stå innen 25 m. Returnerer id-en, eller nil.
exports('HideProp', function(src, data) return addRemoved(src, data) end)

exports('UnhideProp', function(id)
    id = tonumber(id)
    if not id or not removed[id] then return false end
    MySQL.update.await('DELETE FROM shift_fruitos_removed WHERE id = ?', { id })
    removed[id] = nil
    syncRemoved()
    return true
end)

-- Henter tilbake den nærmeste fjernede propen innen 10 m.
RegisterNetEvent('shift_fruitos:restoreProp', function()
    local src = source
    if not isAdmin(src) then return end
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return end
    local pos = GetEntityCoords(ped)
    local best, bestDist = nil, 10.0
    for id, entry in pairs(removed) do
        local dist = #(pos - vec3(entry.x, entry.y, entry.z))
        if dist < bestDist then best, bestDist = id, dist end
    end
    if not best then
        TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Ingen fjernede props innen 10 meter.' })
        return
    end
    MySQL.update.await('DELETE FROM shift_fruitos_removed WHERE id = ?', { best })
    removed[best] = nil
    syncRemoved()
    TriggerClientEvent('ox_lib:notify', src, { type = 'success', description = 'Propen er tilbake.' })
end)

-- ---------------------------------------------------------------------------
-- Spill: topplister
-- ---------------------------------------------------------------------------
-- Spillene i arkaden (html/apps/arcade/games.js).
local validGames = { tunnel = true, sprett = true, stabel = true, snake = true, ['2048'] = true }

local function topScores(game)
    return MySQL.query.await('SELECT name, score FROM shift_fruitos_scores WHERE game = ? ORDER BY score DESC LIMIT 10', { game }) or {}
end

lib.callback.register('shift_fruitos:getScores', function(_, game)
    if not validGames[game] then return {} end
    return topScores(game)
end)

lib.callback.register('shift_fruitos:submitScore', function(src, game, score)
    score = math.floor(tonumber(score) or 0)
    if not validGames[game] or score <= 0 or score > 1000000 then return topScores(game) end
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return topScores(game) end
    local info = player.PlayerData.charinfo or {}
    local name = (('%s %s'):format(info.firstname or '?', info.lastname or '')):gsub('%s+$', ''):sub(1, 80)
    MySQL.query.await([[
        INSERT INTO shift_fruitos_scores (game, citizenid, name, score) VALUES (?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE name = VALUES(name), score = GREATEST(score, VALUES(score))
    ]], { game, player.PlayerData.citizenid, name, score })
    return topScores(game)
end)

-- For apper sin serverlogikk: sitter spilleren ved en maskin som har appen,
-- og har spilleren tilgang til den (jobber der / appen er åpen)?
-- Returnerer ok, maskin-id, maskinoppsett og appens params (f.eks. dealer).
exports('PlayerHasApp', function(src, appId)
    src = tonumber(src)
    local machineId = sessionByOwner[src]
    local machine = machineId and machines[machineId]
    if not machine then return false end
    local profile = Config.Machines[machine.profile]
    for _, entry in ipairs(ProfileAppList(profile)) do
        if entry.id == appId then
            if not appAllowed(src, profile, entry) then return false end
            return true, machine.id, machine.profile, entry.params or {}
        end
    end
    return false
end)
