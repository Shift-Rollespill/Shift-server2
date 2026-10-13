local settings = Config.ShiftHospitals
local layout, queue, sessions, busy, cooldown = {}, {}, {}, {}, {}
ShiftDeathStarted = {}
local ready = false
local queueOrder = 0

local function notify(src, message, kind)
    TriggerClientEvent('ox_lib:notify', src, { description = message, type = kind or 'inform' })
end

local function point(coords)
    return vec3(coords.x, coords.y, coords.z)
end

local function nearby(src, coords, distance)
    local ped = GetPlayerPed(src)
    return ped ~= 0 and #(GetEntityCoords(ped) - point(coords)) <= distance
end

local function medic(src)
    local player = exports.qbx_core:GetPlayer(src)
    if not player or not player.PlayerData.job.onduty then return false end
    for _, job in ipairs(Config.ambulanceJobs) do
        if player.PlayerData.job.name == job then return true end
    end
    return false
end

local function emsCount()
    local count = 0
    for _, id in ipairs(GetPlayers()) do
        if medic(tonumber(id)) then count = count + 1 end
    end
    return count
end

local function publish(layoutChanged)
    if layoutChanged then GlobalState.ShiftHospitalLayout = layout end
    GlobalState.HospitalBeds = HospitalBeds
end

local function persistLayout()
    return SaveResourceFile(GetCurrentResourceName(), 'hospital_layout.json', json.encode(layout), -1)
end

local function release(src)
    for _, beds in pairs(HospitalBeds) do
        for _, bed in ipairs(beds) do
            if bed.inUse == src then bed.inUse = false end
        end
    end
    sessions[src] = nil
    publish()
end

local function defaultLayout()
    for id in pairs(settings.Hospitals) do
        local config = Config.Locations[id]
        layout[id] = { beds = {}, reception = {}, storage = {}, wardrobe = {} }
        for index, bed in ipairs(config.CheckIn.HospitalBeds) do
            layout[id].beds[index] = { coords = { x = bed.coords.x, y = bed.coords.y, z = bed.coords.z },
                heading = bed.heading, label = ('Seng %s'):format(index), treatment = true }
        end
        local reception = config.CheckIn.Target.locationsArray[1]
        layout[id].reception = { coords = { x = reception.coords.x, y = reception.coords.y, z = reception.coords.z + 0.95 }, heading = reception.heading }
        local coords = id == 'route68' and vec3(1101.15, 2735.0, 38.39) or vec3(306.63, -601.44, 43.28)
        layout[id].storage = { coords = { x = coords.x, y = coords.y, z = coords.z }, heading = 0 }
        coords = id == 'route68' and vec3(1105.69, 2735.0, 38.39) or vec3(308.58, -595.31, 43.28)
        layout[id].wardrobe = { coords = { x = coords.x, y = coords.y, z = coords.z }, heading = 0 }
    end
end

CreateThread(function()
    MySQL.query.await([[CREATE TABLE IF NOT EXISTS shift_hospital_debt (
        citizenid VARCHAR(50) PRIMARY KEY, amount INT NOT NULL DEFAULT 0
    )]])
    MySQL.query.await([[CREATE TABLE IF NOT EXISTS shift_hospital_receipts (
        id INT AUTO_INCREMENT PRIMARY KEY, citizenid VARCHAR(50) NOT NULL,
        hospital VARCHAR(50) NOT NULL, cost INT NOT NULL, paid INT NOT NULL,
        bank_paid INT NOT NULL, cash_paid INT NOT NULL, debt INT NOT NULL,
        distributed INT NOT NULL DEFAULT 0, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        INDEX(citizenid)
    )]])
    defaultLayout()
    local saved = LoadResourceFile(GetCurrentResourceName(), 'hospital_layout.json')
    if saved then
        local ok, data = pcall(json.decode, saved)
        if ok and type(data) == 'table' then
            for id in pairs(settings.Hospitals) do
                if type(data[id]) == 'table' and type(data[id].beds) == 'table' then layout[id] = data[id] end
            end
        end
    end
    for id, hospital in pairs(layout) do
        HospitalBeds[id] = {}
        for index, bed in ipairs(hospital.beds) do
            HospitalBeds[id][index] = { coords = point(bed.coords), heading = bed.heading, inUse = false, treatment = bed.treatment }
        end
        exports.ox_inventory:RegisterStash('shift_hospital_' .. id, settings.Hospitals[id].label .. ' – lager',
            settings.StashSlots, settings.StashWeight, false, { ambulance = 0 }, point(hospital.storage.coords))
    end
    ready = true
    publish(true)
end)

local function distributeReceipt(receipt)
    if settings.RevenueMode == 'pending' or receipt.paid <= 0 then return end
    local ok, result = pcall(function()
        if settings.RevenueMode == 'nav' then
            return exports.shift_nav:DistributeHospitalReceipt(receipt.id)
        end
    end)
    -- NAV bokfører utbetalingen atomisk sammen med kvitteringen.
    if not ok then
        print(('[wasabi_ambulance] Utbetaling av kvittering #%s avventer NAV: %s'):format(receipt.id, tostring(result)))
    end
end

local function charge(src, hospital)
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return false end
    local citizenid = player.PlayerData.citizenid
    local oldDebt = tonumber(MySQL.scalar.await('SELECT amount FROM shift_hospital_debt WHERE citizenid = ?', { citizenid })) or 0
    local due = settings.Price + oldDebt
    local bank = math.min(due, math.max(0, player.Functions.GetMoney('bank')))
    local cash = math.min(due - bank, math.max(0, player.Functions.GetMoney('cash')))
    if bank > 0 and not player.Functions.RemoveMoney('bank', bank, 'hospital-checkin') then return false end
    if cash > 0 and not player.Functions.RemoveMoney('cash', cash, 'hospital-checkin') then
        if bank > 0 then player.Functions.AddMoney('bank', bank, 'hospital-refund') end
        return false
    end
    local debt = due - bank - cash
    if debt > 0 then debt = debt + settings.DebtFee end
    local ok, result = pcall(MySQL.transaction.await, {
        { query = 'INSERT INTO shift_hospital_debt (citizenid, amount) VALUES (?, ?) ON DUPLICATE KEY UPDATE amount = VALUES(amount)', values = { citizenid, debt } },
        { query = 'INSERT INTO shift_hospital_receipts (citizenid, hospital, cost, paid, bank_paid, cash_paid, debt) VALUES (?, ?, ?, ?, ?, ?, ?)',
            values = { citizenid, hospital, settings.Price, bank + cash, bank, cash, debt } }
    })
    if not ok or not result then
        if bank > 0 then player.Functions.AddMoney('bank', bank, 'hospital-refund') end
        if cash > 0 then player.Functions.AddMoney('cash', cash, 'hospital-refund') end
        return false
    end
    notify(src, ('Innsjekking: %s kr. Betalt: %s kr. Utestående gjeld: %s kr.'):format(settings.Price, bank + cash, debt), 'success')
    return true
end

local function nearestHospital(src)
    local nearest, distance
    for id, hospital in pairs(layout) do
        local d = #(GetEntityCoords(GetPlayerPed(src)) - point(hospital.reception.coords))
        if not distance or d < distance then nearest, distance = id, d end
    end
    return nearest
end

local function admit(src, entry)
    if busy[src] or sessions[src] then return false end
    if not entry.respawn and not nearby(src, layout[entry.hospital].reception.coords, 15) then
        queue[src] = nil
        notify(src, 'Du forlot resepsjonen og er tatt ut av køen.')
        return false
    end
    if emsCount() > settings.EMSLimit and GetGameTimer() < entry.availableAt then return false end
    local beds = HospitalBeds[entry.hospital]
    for index, bed in ipairs(beds) do
        if not bed.inUse and bed.treatment ~= false then
            busy[src] = true
            bed.inUse = src -- Reserver før databasekall som kan vente.
            local ok, paid = pcall(charge, src, entry.hospital)
            if not ok or not paid or not GetPlayerName(src) or queue[src] ~= entry then
                bed.inUse = false
                busy[src] = nil
                queue[src] = nil
                if GetPlayerName(src) then notify(src, 'Innsjekkingen kunne ikke fullføres.', 'error') end
                publish()
                return false
            end
            sessions[src] = { hospital = entry.hospital, bed = index, treatment = true,
                started = GetGameTimer(), completed = false }
            queue[src] = nil
            busy[src] = nil
            publish()
            if plyRequests and plyRequests[src] then
                plyRequests[src] = nil
                TriggerClientEvent('wasabi_ambulance:syncRequests', -1, plyRequests, true)
            end
            TriggerClientEvent('wasabi_ambulance:shiftTreatment', src, entry.hospital)
            return true
        end
    end
    return false
end

lib.callback.register('wasabi_ambulance:shiftCheckIn', function(src, hospital, respawn)
    if not ready or sessions[src] or queue[src] or busy[src] then return false end
    if cooldown[src] and GetGameTimer() - cooldown[src] < 2000 then return false end
    cooldown[src] = GetGameTimer()
    if respawn == true then
        if not deadPlayers[src] or not ShiftDeathStarted[src] then return false end
        if GetGameTimer() - ShiftDeathStarted[src] < settings.EMSWait then
            notify(src, 'Du må vente i ti minutter fra du ble bevisstløs før du kan velge respawn.', 'error')
            return false
        end
        hospital = nearestHospital(src)
    elseif not layout[hospital] or not nearby(src, layout[hospital].reception.coords, 4) then
        return false
    end
    local now = GetGameTimer()
    queueOrder = queueOrder + 1
    local entry = { hospital = hospital, respawn = respawn == true, joined = now,
        order = queueOrder, availableAt = respawn == true and now or now + settings.EMSWait }
    queue[src] = entry
    if emsCount() > settings.EMSLimit and not respawn and plyRequests then
        plyRequests[src] = wsb.getName(src)
        TriggerClientEvent('wasabi_ambulance:syncRequests', -1, plyRequests, false)
    end
    local earlierPatient = false
    for other, waiting in pairs(queue) do
        if other ~= src and waiting.hospital == hospital and waiting.order < entry.order then earlierPatient = true break end
    end
    if earlierPatient or not admit(src, entry) then
        notify(src, emsCount() > settings.EMSLimit and 'Helsepersonell er på vakt. Vent på hjelp; NPC-legen blir tilgjengelig etter ti minutter.'
            or 'Du står i kø og får behandling når en seng blir ledig.')
    end
    return true
end)

function ShiftReservedBed(src, hospital)
    local session = sessions[src]
    if not session or not session.treatment or session.hospital ~= hospital then return false end
    return HospitalBeds[hospital][session.bed]
end

lib.callback.register('wasabi_ambulance:shiftComplete', function(src)
    local session = sessions[src]
    if not session or not session.treatment or session.completed then return false end
    local bed = HospitalBeds[session.hospital][session.bed]
    if GetGameTimer() - session.started < settings.TreatmentDuration or not nearby(src, bed.coords, 4) then return false end
    session.completed = true
    PlayerInjury[src], DeathInjury[src], deadPlayers[src], ShiftDeathStarted[src] = nil, nil, false, nil
    local player = exports.qbx_core:GetPlayer(src)
    if player then
        for key, value in pairs({ isdead = false, inlaststand = false, hunger = 100, thirst = 100, stress = 0 }) do
            player.Functions.SetMetaData(key, value)
        end
    end
    Player(src).state:set('dead', false, true)
    Player(src).state:set('isDead', false, true)
    return true
end)

RegisterNetEvent('wasabi_ambulance:shiftRelease', function()
    local src = source
    if busy[src] then return end
    queue[src] = nil
    release(src)
end)

function ShiftResetCharacter(src)
    queue[src], cooldown[src], ShiftDeathStarted[src] = nil, nil, nil
    release(src)
    TriggerClientEvent('wasabi_ambulance:shiftAbort', src)
end

lib.callback.register('wasabi_ambulance:shiftLieDown', function(src, hospital, index, target)
    if not ready or not layout[hospital] then return false end
    target = tonumber(target) or src
    if target ~= src and (not medic(src) or GetPlayerRoutingBucket(src) ~= GetPlayerRoutingBucket(target)
        or not nearby(src, GetEntityCoords(GetPlayerPed(target)), 3)) then return false end
    local bed = HospitalBeds[hospital][index]
    if bed and bed.treatment ~= false then
        for _, waiting in pairs(queue) do if waiting.hospital == hospital then return false end end
    end
    if not bed or bed.inUse or sessions[target] or queue[target] or busy[target]
        or not nearby(src, bed.coords, 4) or not nearby(target, bed.coords, 6) then return false end
    if target == src and deadPlayers[src] then return false end
    bed.inUse = target
    sessions[target] = { hospital = hospital, bed = index, treatment = false, started = GetGameTimer() }
    publish()
    TriggerClientEvent('wasabi_ambulance:shiftLieDown', target, hospital, index)
    return true
end)

lib.callback.register('wasabi_ambulance:shiftReceipts', function(src)
    local player = exports.qbx_core:GetPlayer(src)
    if not ready or not player then return {} end
    return MySQL.query.await('SELECT * FROM shift_hospital_receipts WHERE citizenid = ? ORDER BY id DESC LIMIT 20', { player.PlayerData.citizenid })
end)

lib.callback.register('wasabi_ambulance:shiftSetupAllowed', function(src)
    return ready and (not settings.AdminOnly or IsPlayerAceAllowed(src, 'shift.hospital.setup'))
end)

lib.callback.register('wasabi_ambulance:shiftSavePoint', function(src, hospital, kind, data, index)
    if not ready or (settings.AdminOnly and not IsPlayerAceAllowed(src, 'shift.hospital.setup')) then return false end
    if not layout[hospital] or not ({ beds = true, reception = true, storage = true, wardrobe = true })[kind] then return false end
    -- Ingen endring mens sykehuset er i bruk, slik at indekser og køer holder seg gyldige.
    for _, session in pairs(sessions) do if session.hospital == hospital then return false end end
    for _, entry in pairs(queue) do if entry.hospital == hospital then return false end end
    if type(data) ~= 'table' or type(data.coords) ~= 'table' then return false end
    for _, axis in ipairs({ 'x', 'y', 'z' }) do
        local value = data.coords[axis]
        if type(value) ~= 'number' or value ~= value or math.abs(value) > 20000 then return false end
    end
    if type(data.heading) ~= 'number' or data.heading ~= data.heading or math.abs(data.heading) > 360 then return false end
    if not nearby(src, data.coords, 10) then return false end
    if #(point(data.coords) - Config.Locations[hospital].RespawnPoint.coords) > 200 then return false end
    local backup = json.encode(layout[hospital])
    if kind == 'beds' then
        if index and (type(index) ~= 'number' or index % 1 ~= 0 or not layout[hospital].beds[index]) then return false end
        if data.delete then
            if not index then return false end
            table.remove(layout[hospital].beds, index)
        else
            if #layout[hospital].beds >= 100 and not index then return false end
            local bed = { coords = data.coords, heading = data.heading,
                label = tostring(data.label or 'Seng'):sub(1, 80), treatment = data.treatment ~= false }
            layout[hospital].beds[index or #layout[hospital].beds + 1] = bed
        end
    else
        layout[hospital][kind] = { coords = data.coords, heading = data.heading }
    end
    if not persistLayout() then layout[hospital] = json.decode(backup) return false end
    HospitalBeds[hospital] = {}
    for i, bed in ipairs(layout[hospital].beds) do
        HospitalBeds[hospital][i] = { coords = point(bed.coords), heading = bed.heading, inUse = false, treatment = bed.treatment }
    end
    exports.ox_inventory:RegisterStash('shift_hospital_' .. hospital, settings.Hospitals[hospital].label .. ' – lager',
        settings.StashSlots, settings.StashWeight, false, { ambulance = 0 }, point(layout[hospital].storage.coords))
    publish(true)
    return true
end)

AddEventHandler('playerDropped', function()
    local src = source
    queue[src], cooldown[src], ShiftDeathStarted[src] = nil, nil, nil
    release(src)
end)

CreateThread(function()
    while not ready do Wait(500) end
    while true do
        Wait(2000)
        local ordered = {}
        for src, entry in pairs(queue) do ordered[#ordered + 1] = { src = src, entry = entry } end
        table.sort(ordered, function(a, b) return a.entry.order < b.entry.order end)
        for _, waiting in ipairs(ordered) do
            local src, entry = waiting.src, waiting.entry
            if not GetPlayerName(src) or (entry.respawn and not deadPlayers[src]) then queue[src] = nil
            else admit(src, entry) end
        end
        for src, session in pairs(sessions) do
            local bed = HospitalBeds[session.hospital][session.bed]
            if not busy[src] and (not GetPlayerName(src) or GetGameTimer() - session.started > 120000 and session.treatment
                or GetGameTimer() - session.started > 10000 and not nearby(src, bed.coords, 10)) then
                release(src)
                TriggerClientEvent('wasabi_ambulance:shiftAbort', src)
            end
        end
    end
end)

CreateThread(function()
    while not ready do Wait(500) end
    while true do
        if settings.RevenueMode ~= 'pending' then
            local receipts = MySQL.query.await('SELECT id, paid FROM shift_hospital_receipts WHERE paid > 0 AND distributed = 0 ORDER BY id LIMIT 20')
            for _, receipt in ipairs(receipts or {}) do distributeReceipt(receipt) end
        end
        Wait(30000)
    end
end)
