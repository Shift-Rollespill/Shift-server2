local machines = {}      -- [id] = { id, prop, profile, coords = vec3, heading }
local sessions = {}      -- [machineId] = { owner = src, viewers = { [src] = true }, viewerCount, boot, snapshot }
local sessionByOwner = {} -- [src] = machineId

local function isAdmin(src)
    if not src or src <= 0 then return false end
    if Config.RequireAdmin == false then return true end
    return IsPlayerAceAllowed(tostring(src), Config.AdminAce)
end

-- USB-ene i portene til en bærbar laptop: { { port, name, info }, … }
local function usbList(meta)
    local list = {}
    local ports = type(meta.ports) == 'table' and meta.ports or {}
    for i = 1, Config.Portable.ports do
        local usb = ports[tostring(i)]
        if type(usb) == 'table' and usb.name then
            local md = type(usb.metadata) == 'table' and usb.metadata or {}
            list[#list + 1] = { port = i, name = usb.name, info = md.description }
        end
    end
    return list
end

local function serialize(machine)
    local out = {
        id = machine.id,
        prop = machine.prop,
        profile = machine.profile,
        coords = { x = machine.coords.x, y = machine.coords.y, z = machine.coords.z },
        heading = machine.heading
    }
    -- Bærbar laptop: navn, om den har passord og USB-ene i portene (alle ser dem).
    -- Passordet og eieren sendes aldri til klientene.
    if machine.meta then
        out.portable = true
        out.label = machine.meta.label
        out.locked = machine.meta.pw ~= nil
        out.usb = usbList(machine.meta)
    end
    return out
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
    -- Bærbare laptoper (Config.Portable): itemets metadata som JSON. NULL = fast maskin.
    MySQL.query.await('ALTER TABLE shift_fruitos_machines ADD COLUMN IF NOT EXISTS `meta` LONGTEXT NULL DEFAULT NULL')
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
            local meta = row.meta and json.decode(row.meta) or nil
            machines[row.id] = { id = row.id, prop = row.prop, profile = row.profile, coords = vec3(row.x, row.y, row.z), heading = row.heading + 0.0,
                meta = type(meta) == 'table' and meta or nil }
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

-- Passord på bærbare laptoper lagres bare som hash i metadataen.
local function hashPassword(password)
    return joaat('shift_fruitos:' .. password)
end

lib.callback.register('shift_fruitos:open', function(src, machineId, password)
    local machine = machines[tonumber(machineId)]
    if not machine then return { ok = false, message = 'Maskinen finnes ikke.' } end
    if not nearMachine(src, machine, Config.UseDistance + 1.5) then return { ok = false, message = 'Du står for langt unna.' } end
    if machine.meta and machine.meta.pw then
        if type(password) ~= 'string' or hashPassword(password) ~= machine.meta.pw then
            return { ok = false, locked = true, message = 'Feil passord.' }
        end
    end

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
                -- prop.mirror = false: ingen speiling (f.eks. NP4-skjermen, der
                -- teksturen er felles og skrivebordet ville vist seg på alle like skjermer).
                local prop = machine and Config.Props[machine.prop]
                if machine and session.boot and not (prop and prop.mirror == false) then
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
local MAX_EXTRA_HIDES = 30   -- props i veien per maskin
local MAX_BULK_PLACE = 80    -- maskiner per /fruitos erstattalle
local BULK_RANGE = 150.0     -- hvor langt unna admin de kan stå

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
    local machineId = id or tonumber(data.id)
    if data.hide and not data.id then addRemoved(src, data.hide, id, nil, true) end
    -- Props som står i veien for maskinen (tastatur, papir o.l.) skjules også.
    local extra = 0
    if type(data.extra) == 'table' then
        for i = 1, math.min(#data.extra, MAX_EXTRA_HIDES) do
            -- 40 m: skjermflate-modeller for et helt rom har nullpunktet midt i rommet.
            if addRemoved(src, data.extra[i], machineId, 40.0, true) then extra = extra + 1 end
        end
    end
    syncRemoved()
    local text = data.hide and not data.id and 'Propen er byttet ut med en FruitOS-maskin.' or 'Maskinen er lagret.'
    if extra > 0 then text = text .. (' %d prop%s i veien er fjernet.'):format(extra, extra == 1 and '' or 's') end
    TriggerClientEvent('ox_lib:notify', src, { type = 'success', description = text })
end)

-- /fruitos erstattalle: mange like props byttes ut på én gang (f.eks. alle
-- PC-skjermene i en MLO). items = { { coords, heading, hide, extra }, … }
RegisterNetEvent('shift_fruitos:placeMany', function(data)
    local src = source
    if not isAdmin(src) or type(data) ~= 'table' or type(data.items) ~= 'table' then return end
    if not Config.Props[data.prop] or not Config.Machines[data.profile] then return end
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return end
    local pos = GetEntityCoords(ped)
    local placed, extra = 0, 0
    for i = 1, math.min(#data.items, MAX_BULK_PLACE) do
        local item = data.items[i]
        local c = type(item) == 'table' and item.coords
        if type(c) == 'table' and tonumber(c.x) and tonumber(c.y) and tonumber(c.z)
            and #(pos - vec3(c.x, c.y, c.z)) <= BULK_RANGE then
            local heading = (tonumber(item.heading) or 0.0) % 360.0
            local id = MySQL.insert.await('INSERT INTO shift_fruitos_machines (prop, profile, x, y, z, heading, created_by) VALUES (?, ?, ?, ?, ?, ?, ?)',
                { data.prop, data.profile, c.x, c.y, c.z, heading, GetPlayerName(src) })
            if id then
                machines[id] = { id = id, prop = data.prop, profile = data.profile, coords = vec3(c.x, c.y, c.z), heading = heading }
                placed = placed + 1
                if item.hide then addRemoved(src, item.hide, id, BULK_RANGE, true) end
                if type(item.extra) == 'table' then
                    for k = 1, math.min(#item.extra, MAX_EXTRA_HIDES) do
                        if addRemoved(src, item.extra[k], id, BULK_RANGE, true) then extra = extra + 1 end
                    end
                end
            end
        end
    end
    syncAll()
    syncRemoved()
    TriggerClientEvent('ox_lib:notify', src, { type = 'success', duration = 8000,
        description = ('%d props er byttet ut med FruitOS-maskiner (%d props i veien fjernet). /fruitos angre på en maskin angrer den.'):format(placed, extra) })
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
-- maxDist: hvor langt unna spilleren propen kan stå (standard 25 m).
-- noSync = true: kalleren sender removedSync selv (når mange legges til).
addRemoved = function(src, data, machineId, maxDist, noSync)
    if type(data) ~= 'table' then return nil end
    local model, x, y, z = tonumber(data.model), tonumber(data.x), tonumber(data.y), tonumber(data.z)
    if math.type(model) ~= 'integer' or not x or not y or not z then return nil end
    local radius = math.min(math.max(tonumber(data.radius) or 0.3, 0.1), 5.0)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 or #(GetEntityCoords(ped) - vec3(x, y, z)) > (maxDist or 25.0) then return nil end
    local id = MySQL.insert.await('INSERT INTO shift_fruitos_removed (model, x, y, z, radius, machine_id, created_by) VALUES (?, ?, ?, ?, ?, ?, ?)',
        { model, x, y, z, radius, machineId, GetPlayerName(src) })
    if not id then return nil end
    removed[id] = { id = id, model = model, x = x, y = y, z = z, radius = radius, machineId = machineId }
    if not noSync then syncRemoved() end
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
local mloLoaded = false

-- Ytelse: indeksen (2,6 MB JSON, ~53 000 props) bygges først når en admin bruker
-- /fjernprop, ikke ved oppstart. Målt i FXServer: ~60 ms CPU og ~23 MB Lua-minne
-- ved hver (re)start av ressursen, selv om ingen bruker /fjernprop.
local function loadMloIndex()
    if mloLoaded then return end
    mloLoaded = true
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
end

-- MLO-props innen range (standard 30 m, maks BULK_RANGE) fra spilleren:
-- { m = modellhash, n = navn, x, y, z, h }. model (valgfri): bare den modellen.
lib.callback.register('shift_fruitos:mloPropsNear', function(src, range, model)
    if not isAdmin(src) then return {} end
    loadMloIndex()
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return {} end
    local pos = GetEntityCoords(ped)
    range = math.min(math.max(tonumber(range) or 30.0, 1.0), BULK_RANGE)
    model = tonumber(model)
    local out = {}
    local cx, cy = math.floor(pos.x / MLO_CELL), math.floor(pos.y / MLO_CELL)
    local cells = math.ceil(range / MLO_CELL)
    for x = cx - cells, cx + cells do
        for y = cy - cells, cy + cells do
            for _, p in ipairs(mloGrid[x .. ':' .. y] or {}) do
                local dx, dy, dz = p[2] - pos.x, p[3] - pos.y, p[4] - pos.z
                if dx * dx + dy * dy + dz * dz <= range * range and (not model or p[1] == model) then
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
    -- Både propen den erstattet og props som stod i veien kommer tilbake.
    local entryIds = {}
    for id, entry in pairs(removed) do
        if entry.machineId == machineId then entryIds[#entryIds + 1] = id end
    end
    if #entryIds == 0 then
        TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Denne maskinen erstattet ingen prop. Bruk /fruitos slett.' })
        return
    end
    endSession(machineId)
    MySQL.update.await('DELETE FROM shift_fruitos_machines WHERE id = ?', { machineId })
    MySQL.update.await('DELETE FROM shift_fruitos_removed WHERE machine_id = ?', { machineId })
    machines[machineId] = nil
    for _, id in ipairs(entryIds) do removed[id] = nil end
    syncAll()
    syncRemoved()
    TriggerClientEvent('ox_lib:notify', src, { type = 'success', description = 'Erstattingen er angret. Propene som stod der er tilbake.' })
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

-- ---------------------------------------------------------------------------
-- Bærbare laptoper (Config.Portable): settes ned fra inventaret, plukkes opp
-- igjen av hvem som helst, har navn/passord og USB-porter. All tilstand ligger
-- i itemets metadata (machine.meta), så den følger laptopen.
-- ---------------------------------------------------------------------------
local Portable = Config.Portable

local function copy(t)
    return json.decode(json.encode(t or {}))
end

local function citizenId(src)
    local player = exports.qbx_core:GetPlayer(src)
    return player and player.PlayerData.citizenid
end

local function saveMeta(machine)
    MySQL.update('UPDATE shift_fruitos_machines SET meta = ? WHERE id = ?', { json.encode(machine.meta), machine.id })
end

-- Metadataen slik den ligger på itemet i inventaret (navnet vises som itemnavn).
local function itemMeta(meta)
    local out = copy(meta)
    out.placedBy = nil
    out.description = ('Serienr. %s%s'):format(out.serial or '?', out.pw and ' · passordlåst' or '')
    return out
end

local function newSerial()
    local letters = 'ABCDEFGHJKLMNPRSTUVWXYZ'
    local a, b = math.random(#letters), math.random(#letters)
    return ('FR-%s%s%04d'):format(letters:sub(a, a), letters:sub(b, b), math.random(0, 9999))
end

local function portableNear(src, machineId, extra)
    local machine = machines[tonumber(machineId)]
    if not machine or not machine.meta then return nil, 'Laptopen finnes ikke lenger.' end
    if not nearMachine(src, machine, Config.UseDistance + (extra or 2.0)) then return nil, 'Du står for langt unna.' end
    return machine
end

lib.callback.register('shift_fruitos:placePortable', function(src, slot, coords, heading)
    slot = tonumber(slot)
    local item = slot and exports.ox_inventory:GetSlot(src, slot)
    if not item or item.name ~= Portable.item then return { ok = false, message = 'Du har ikke laptopen lenger.' } end
    if type(coords) ~= 'table' or not tonumber(coords.x) or not tonumber(coords.y) or not tonumber(coords.z) then return { ok = false } end
    local c = vec3(tonumber(coords.x), tonumber(coords.y), tonumber(coords.z))
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 or #(GetEntityCoords(ped) - c) > Portable.placeDistance + 1.5 then
        return { ok = false, message = 'For langt unna.' }
    end
    local cid = citizenId(src)
    if not cid then return { ok = false } end
    local count = 0
    for _, m in pairs(machines) do
        if m.meta and m.meta.placedBy == cid then count = count + 1 end
    end
    if count >= Portable.maxPerPlayer then
        return { ok = false, message = ('Du har allerede %d laptoper stående ute.'):format(count) }
    end

    local meta = copy(type(item.metadata) == 'table' and item.metadata or {})
    meta.serial = meta.serial or newSerial()
    meta.owner = meta.owner or cid          -- den første som setter den ned eier den
    meta.label = meta.label or Portable.label
    meta.ports = type(meta.ports) == 'table' and meta.ports or {}
    meta.placedBy = cid
    meta.description = nil

    if not exports.ox_inventory:RemoveItem(src, Portable.item, 1, nil, slot) then return { ok = false } end
    local h = (tonumber(heading) or 0.0) % 360.0
    local id = MySQL.insert.await('INSERT INTO shift_fruitos_machines (prop, profile, x, y, z, heading, created_by, meta) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
        { Portable.prop, Portable.profile, c.x, c.y, c.z, h, GetPlayerName(src), json.encode(meta) })
    if not id then
        exports.ox_inventory:AddItem(src, Portable.item, 1, itemMeta(meta))
        return { ok = false, message = 'Kunne ikke sette ned laptopen.' }
    end
    machines[id] = { id = id, prop = Portable.prop, profile = Portable.profile, coords = c, heading = h, meta = meta }
    syncAll()
    return { ok = true }
end)

lib.callback.register('shift_fruitos:pickupPortable', function(src, machineId)
    local machine, err = portableNear(src, machineId)
    if not machine then return { ok = false, message = err } end
    local current = sessions[machine.id]
    if current and current.owner ~= src and GetPlayerPing(current.owner) > 0 then
        return { ok = false, message = 'Noen bruker laptopen.' }
    end
    local meta = itemMeta(machine.meta)
    if not exports.ox_inventory:CanCarryItem(src, Portable.item, 1, meta) then
        return { ok = false, message = 'Du har ikke plass til laptopen.' }
    end
    -- Fjernes fra verden først, så to som plukker samtidig ikke får hver sin.
    machines[machine.id] = nil
    endSession(machine.id)
    MySQL.update.await('DELETE FROM shift_fruitos_machines WHERE id = ?', { machine.id })
    syncAll()
    if not exports.ox_inventory:AddItem(src, Portable.item, 1, meta) then
        print(('[shift_fruitos] Laptop %s (maskin %d) kunne ikke legges i inventaret til %s. Metadata: %s')
            :format(meta.serial or '?', machine.id, GetPlayerName(src), json.encode(meta)))
        return { ok = false, message = 'Noe gikk galt.' }
    end
    TriggerEvent('shift_fruitos:portablePickedUp', src, machine.id, meta.serial)
    return { ok = true }
end)

-- Navn og passord. Bare eieren (den som satte den ned første gang).
lib.callback.register('shift_fruitos:setPortable', function(src, machineId, data)
    local machine, err = portableNear(src, machineId)
    if not machine then return { ok = false, message = err } end
    if machine.meta.owner ~= citizenId(src) then return { ok = false, message = 'Bare eieren kan endre laptopen.' } end
    if type(data) ~= 'table' then return { ok = false } end
    local label = type(data.label) == 'string' and data.label:gsub('[<>]', ''):gsub('^%s+', ''):gsub('%s+$', '') or ''
    if #label > 0 then machine.meta.label = label:sub(1, 24) end
    if data.clear then
        machine.meta.pw = nil
    elseif type(data.password) == 'string' and #data.password > 0 then
        if #data.password < 4 or #data.password > 24 then return { ok = false, message = 'Passordet må ha 4–24 tegn.' } end
        machine.meta.pw = hashPassword(data.password)
    end
    saveMeta(machine)
    syncAll()
    return { ok = true }
end)

lib.callback.register('shift_fruitos:plugUsb', function(src, machineId, port, slot)
    local machine, err = portableNear(src, machineId)
    if not machine then return { ok = false, message = err } end
    port = math.tointeger(tonumber(port))
    if not port or port < 1 or port > Portable.ports then return { ok = false } end
    if machine.meta.ports[tostring(port)] then return { ok = false, message = 'Porten er opptatt.' } end
    local item = exports.ox_inventory:GetSlot(src, tonumber(slot) or -1)
    if not item or not Portable.usb[item.name] then return { ok = false, message = 'Det passer ikke i porten.' } end
    if not exports.ox_inventory:RemoveItem(src, item.name, 1, nil, item.slot) then return { ok = false } end
    machine.meta.ports[tostring(port)] = { name = item.name, metadata = copy(item.metadata) }
    saveMeta(machine)
    syncAll()
    TriggerEvent('shift_fruitos:usbChanged', machine.id)
    return { ok = true }
end)

lib.callback.register('shift_fruitos:unplugUsb', function(src, machineId, port)
    local machine, err = portableNear(src, machineId)
    if not machine then return { ok = false, message = err } end
    local key = tostring(math.tointeger(tonumber(port)) or '')
    local usb = machine.meta.ports[key]
    if not usb then return { ok = false, message = 'Porten er tom.' } end
    if not exports.ox_inventory:CanCarryItem(src, usb.name, 1, usb.metadata) then return { ok = false, message = 'Du har ikke plass.' } end
    machine.meta.ports[key] = nil
    saveMeta(machine)
    syncAll()
    exports.ox_inventory:AddItem(src, usb.name, 1, usb.metadata)
    TriggerEvent('shift_fruitos:usbChanged', machine.id)
    return { ok = true }
end)

-- For andre ressurser (shift_hacking): les og skriv metadataen til en bærbar laptop.
exports('GetMachine', function(machineId)
    local machine = machines[tonumber(machineId)]
    if not machine then return nil end
    return { id = machine.id, prop = machine.prop, profile = machine.profile, coords = machine.coords,
        heading = machine.heading, portable = machine.meta ~= nil, meta = machine.meta and copy(machine.meta) or nil }
end)

-- sync = true: klientene får ny liste (bare nødvendig når navn, passord eller
-- USB-ene i portene er endret; varme o.l. trenger det ikke).
exports('SetMachineMeta', function(machineId, meta, sync)
    local machine = machines[tonumber(machineId)]
    if not machine or not machine.meta or type(meta) ~= 'table' then return false end
    meta.ports = type(meta.ports) == 'table' and meta.ports or {}
    machine.meta = meta
    saveMeta(machine)
    if sync then syncAll() end
    return true
end)

-- Maskinen spilleren sitter ved nå (nil hvis ingen).
exports('GetPlayerMachine', function(src)
    return sessionByOwner[tonumber(src)]
end)

-- Nærmeste bærbare laptop innen radius (meter) fra coords, eller nil.
exports('FindPortable', function(coords, radius)
    local best, bestDist
    for id, machine in pairs(machines) do
        if machine.meta then
            local d = #(machine.coords - coords)
            if d <= (radius or 3.0) and (not bestDist or d < bestDist) then best, bestDist = id, d end
        end
    end
    return best
end)
