-- shift_berging - oppdrag til tauefirmaet. Politiet bestiller inntauing (/iv eller ox_target),
-- vanlige spillere bestiller tauing i iFruit-appen Berging. De som er på vakt i firmaet får
-- telefonvarsel og dispatch, tar oppdraget i appen og leverer politibiler på inntauingsplassen.
-- Oppdragene lever bare i minnet; fullførte oppdrag lagres i shift_berging_oppdrag (historikk).

local jobs = {}      -- [id] = oppdrag
local nextId = 0
local lastOrder = {} -- [src] = os.time(), mot spam

-- Samme spørring som shift_garages (framework/main.lua ImpoundVehicle), uten skademodellen.
local IMPOUND_SQL = 'UPDATE player_vehicles SET impound = 1, impound_retrievable = ?, impound_data = ?, garage_id = ?, fuel = ?, body = ?, engine = ? WHERE plate = ?'

CreateThread(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS shift_berging_oppdrag (
            id INT AUTO_INCREMENT PRIMARY KEY,
            kind VARCHAR(10) NOT NULL,
            worker_cid VARCHAR(50) NOT NULL,
            worker_name VARCHAR(100) NOT NULL,
            customer VARCHAR(100) NOT NULL DEFAULT '',
            plate VARCHAR(15) NOT NULL DEFAULT '',
            place VARCHAR(120) NOT NULL DEFAULT '',
            reason VARCHAR(120) NOT NULL DEFAULT '',
            payout INT NOT NULL DEFAULT 0,
            finished_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
            KEY worker_cid (worker_cid)
        )
    ]])
end)

---------------------------------------------------------------------------------------------------
-- Hjelpere
---------------------------------------------------------------------------------------------------

local function player(src) return exports.qbx_core:GetPlayer(src) end

local function nameOf(p)
    local ci = p and p.PlayerData.charinfo
    return ci and ((ci.firstname or '') .. ' ' .. (ci.lastname or '')):gsub('^%s+', ''):gsub('%s+$', '') or 'Ukjent'
end

local function isBerger(p, needDuty)
    local job = p and p.PlayerData.job
    return job and job.name == Config.Job and (not needDuty or job.onduty) or false
end

local function isPolice(p)
    local job = p and p.PlayerData.job
    return job and (Config.PoliceJobs[job.name] or Config.PoliceJobs[job.type]) and job.onduty or false
end

local function onDuty()
    local count, list = exports.qbx_core:GetDutyCountJob(Config.Job)
    return count or 0, list or {}
end

local function trimPlate(plate)
    return (tostring(plate or ''):gsub('^%s+', ''):gsub('%s+$', ''))
end

local function clip(v, max)
    v = tostring(v or ''):gsub('[%c]', ' ')
    return v:sub(1, max)
end

local function coordsOf(src)
    local ped = GetPlayerPed(src)
    return ped ~= 0 and GetEntityCoords(ped) or nil
end

local function distKm(src, c)
    local pc = coordsOf(src)
    if not pc or not c then return nil end
    return #(pc - vec3(c.x, c.y, c.z)) / 1000
end

local function kmText(km)
    if not km then return '' end
    if km < 1 then return ('%d m'):format(math.floor(km * 1000 / 10 + 0.5) * 10) end
    return (('%.1f km'):format(km):gsub('%.', ','))
end

local function agoText(t)
    local m = math.floor((os.time() - t) / 60)
    if m < 1 then return 'Nå' end
    if m < 60 then return m .. ' min' end
    return math.floor(m / 60) .. ' t'
end

local function placeText(job)
    if job.area ~= '' and job.place ~= '' then return job.place .. ', ' .. job.area end
    return job.place ~= '' and job.place or job.area
end

-- Varsel på telefonen hvis den finnes, ellers et vanlig ox_lib-varsel.
local function tell(src, title, body, kind)
    if not src or not GetPlayerName(src) then return end
    local ok, sent = false, false
    if GetResourceState('shift_telefon') == 'started' then
        ok, sent = pcall(function()
            return exports.shift_telefon:SendNotification(src, { app = 'berging', title = title, content = body })
        end)
    end
    if not ok or not sent then
        TriggerClientEvent('ox_lib:notify', src, { title = title, description = body, type = kind or 'inform' })
    end
end

local function tellOnDuty(title, body, except)
    local _, list = onDuty()
    for _, s in ipairs(list) do
        if s ~= except then tell(s, title, body) end
    end
end

-- Ber alle som kan se oppdraget om å hente listen på nytt.
local function changed(job)
    local _, list = onDuty()
    local seen = {}
    for _, s in ipairs(list) do seen[s] = true TriggerClientEvent('shift_berging:changed', s) end
    if job then
        for _, who in ipairs({ job.customer, job.worker, job.orderedBy }) do
            if who and who.src and not seen[who.src] then
                seen[who.src] = true
                TriggerClientEvent('shift_berging:changed', who.src)
            end
        end
    end
end

-- Statebag som klienten bruker til «Lever til inntauing» (bare for den som har oppdraget).
local function setWorkerState(src, job)
    if not src or not GetPlayerName(src) then return end
    local pl = Player(src)
    local state = pl and pl.state
    if not state then return end
    state:set('bergingJob', job and { id = job.id, kind = job.kind, plate = job.plate } or nil, true)
end

local function jobOfWorker(cid)
    for _, job in pairs(jobs) do
        if job.worker and job.worker.cid == cid then return job end
    end
end

local function orderOfCustomer(cid)
    for _, job in pairs(jobs) do
        if job.customer and job.customer.cid == cid then return job end
    end
end

local function jobOfPlate(plate)
    for _, job in pairs(jobs) do
        if job.kind == 'politi' and job.plate == plate then return job end
    end
end

local function openPoliceOrders(cid)
    local n = 0
    for _, job in pairs(jobs) do
        if job.kind == 'politi' and job.orderedBy and job.orderedBy.cid == cid then n = n + 1 end
    end
    return n
end

local function remove(job)
    jobs[job.id] = nil
    if job.worker then setWorkerState(job.worker.src, nil) end
end

local function saveHistory(job, payout)
    if not job.worker then return end
    MySQL.insert('INSERT INTO shift_berging_oppdrag (kind, worker_cid, worker_name, customer, plate, place, reason, payout) VALUES (?, ?, ?, ?, ?, ?, ?, ?)', {
        job.kind, job.worker.cid, job.worker.name,
        job.kind == 'politi' and 'Politiet' or (job.customer and job.customer.name or ''),
        job.plate or '', clip(placeText(job), 120), clip(job.reason, 120), payout or 0,
    })
end

---------------------------------------------------------------------------------------------------
-- Penger (direkte SQL mot tgg_banking_accounts, som shift_management gjør)
---------------------------------------------------------------------------------------------------

local function accountRow(job)
    return MySQL.single.await([[
        SELECT iban, balance FROM tgg_banking_accounts
        WHERE type = 'business' AND closed = 0 AND (ownerId IN (?, ?, ?) OR name = ?)
        ORDER BY balance DESC, createdAt ASC LIMIT 1
    ]], { job, 'society_' .. job, 'society:' .. job, job })
end

local function logTx(iban, incoming, amount, text)
    MySQL.insert([[
        INSERT INTO tgg_banking_transactions (toIban, fromIban, cardId, playerId, transactionType, amount, description)
        VALUES (?, ?, NULL, 'shift_berging', 'custom', ?, ?)
    ]], { incoming and iban or nil, not incoming and iban or nil, amount, text })
end

--- Politiet betaler firmaet. Er politikontoen tom, betaler staten (pengene blir likevel utbetalt).
local function payCompany(amount, text)
    if amount <= 0 then return end
    -- Finn firmakontoen FØR politiet trekkes, ellers forsvinner pengene hvis kontoen mangler.
    local to = accountRow(Config.Job)
    if not to then
        print(('[shift_berging] fant ingen bedriftskonto for %s, %d kr ble ikke utbetalt'):format(Config.Job, amount))
        return
    end
    local from = accountRow(Config.PolicePayer)
    if from then
        local ok = MySQL.update.await('UPDATE tgg_banking_accounts SET balance = balance - ? WHERE iban = ? AND balance >= ?', { amount, from.iban, amount })
        if (ok or 0) > 0 then logTx(from.iban, false, amount, text) end
    end
    MySQL.update.await('UPDATE tgg_banking_accounts SET balance = balance + ? WHERE iban = ?', { amount, to.iban })
    logTx(to.iban, true, amount, text)
end

---------------------------------------------------------------------------------------------------
-- Opprette oppdrag
---------------------------------------------------------------------------------------------------

local function newJob(data)
    nextId = nextId + 1
    data.id = nextId
    data.created = os.time()
    data.status = 'open'
    jobs[nextId] = data
    return data
end

local function alert(job)
    local body = job.kind == 'politi'
        and ('Inntauing for politiet: %s ved %s'):format(job.plate, placeText(job))
        or ('%s ved %s'):format(job.reason, placeText(job))
    tellOnDuty('Nytt oppdrag', body)
    TriggerEvent('ps-dispatch:server:notify', {
        message = job.kind == 'politi' and 'Inntauing for politiet' or ('Tauing: ' .. job.reason),
        codeName = 'berging',
        code = Config.Dispatch.code,
        icon = Config.Dispatch.icon,
        priority = 2,
        information = job.kind == 'politi' and ('Kjøretøy %s skal til inntauing.'):format(job.plate) or (job.note ~= '' and job.note or nil),
        informationLabel = Config.CompanyName,
        coords = vec3(job.coords.x, job.coords.y, job.coords.z),
        vehicle = job.model ~= '' and job.model or nil,
        plate = job.plate ~= '' and job.plate or nil,
        alert = Config.Dispatch.blip,
        jobs = { Config.Job },
    })
end

lib.callback.register('shift_berging:status', function(src)
    local count = onDuty()
    local p = player(src)
    return { available = count, police = isPolice(p) and true or false }
end)

--- Politiet: bestill inntauing. data = { netId, reason, hours, fee, retrievable, model, place, area }
lib.callback.register('shift_berging:policeOrder', function(src, data)
    local p = player(src)
    if not isPolice(p) or type(data) ~= 'table' then return { error = 'Du må være på vakt i politiet.' } end
    if (onDuty()) < 1 then return { error = 'Ingen fra ' .. Config.CompanyName .. ' er på vakt.' } end
    if lastOrder[src] and os.time() - lastOrder[src] < 5 then return { error = 'Vent litt.' } end

    local veh = NetworkGetEntityFromNetworkId(tonumber(data.netId) or 0)
    if not veh or veh == 0 or not DoesEntityExist(veh) or GetEntityType(veh) ~= 2 then return { error = 'Fant ikke kjøretøyet.' } end
    local pc = coordsOf(src)
    if not pc or #(pc - GetEntityCoords(veh)) > Config.VehicleRange + 4.0 then return { error = 'Du står for langt unna kjøretøyet.' } end

    local plate = trimPlate(GetVehicleNumberPlateText(veh))
    if plate == '' then return { error = 'Kjøretøyet har ikke skilt.' } end
    if jobOfPlate(plate) then return { error = 'Kjøretøyet er allerede bestilt tauet.' } end
    -- Biler som allerede står ved inntauingen kan ikke bestilles (ellers kan to spillere
    -- tjene 3000 kr hver 10. sekund uten å kjøre noe som helst).
    if #(GetEntityCoords(veh) - Config.Yard.coords) < Config.Yard.radius + (Config.MinTowDistance or 80.0) then
        return { error = 'Kjøretøyet står for nær inntauingsplassen til å bestilles tauet.' }
    end
    if openPoliceOrders(p.PlayerData.citizenid) >= (Config.MaxOpenPoliceOrders or 5) then
        return { error = 'Du har for mange åpne bestillinger.' }
    end

    local hours = tonumber(data.hours) or Config.DefaultHours
    local okHours = false
    for _, h in ipairs(Config.ImpoundHours) do if h == hours then okHours = true end end
    if not okHours then hours = Config.DefaultHours end
    local fee = math.max(0, math.min(Config.MaxFee, math.floor(tonumber(data.fee) or Config.DefaultFee)))

    lastOrder[src] = os.time()
    local c = GetEntityCoords(veh)
    local job = newJob({
        kind = 'politi',
        coords = { x = c.x, y = c.y, z = c.z },
        place = clip(data.place, 60), area = clip(data.area, 60),
        plate = plate, model = clip(data.model, 40), netId = NetworkGetNetworkIdFromEntity(veh),
        reason = clip(data.reason ~= '' and data.reason or 'Ingen begrunnelse', 120), note = '',
        hours = hours, fee = fee, retrievable = data.retrievable ~= false,
        orderedBy = { src = src, cid = p.PlayerData.citizenid, name = nameOf(p) },
    })
    alert(job)
    changed(job)
    return { ok = true, id = job.id }
end)

--- Politiet: står det en ubesvart bestilling på dette kjøretøyet? Brukes av /iv for å slippe
--- politiet til shift_garages-skjemaet når firmaet ikke svarer.
lib.callback.register('shift_berging:policeFallback', function(src, netId)
    if not isPolice(player(src)) then return false end
    local veh = NetworkGetEntityFromNetworkId(tonumber(netId) or 0)
    if not veh or veh == 0 or not DoesEntityExist(veh) then return false end
    local job = jobOfPlate(trimPlate(GetVehicleNumberPlateText(veh)))
    if not job then return false end
    if job.status ~= 'open' then return 'taken' end
    if os.time() - job.created < Config.FallbackMinutes * 60 then return 'waiting' end
    remove(job)
    changed(job)
    return 'released'
end)

--- Kunde: bestill tauing. data = { reason, note, place, area, coords, plate, model }
lib.callback.register('shift_berging:order', function(src, data)
    local p = player(src)
    if not p or type(data) ~= 'table' then return { error = 'Noe gikk galt.' } end
    if isBerger(p, true) then return { error = 'Du er selv på vakt.' } end
    if orderOfCustomer(p.PlayerData.citizenid) then return { error = 'Du har allerede en bestilling.' } end
    if lastOrder[src] and os.time() - lastOrder[src] < 30 then return { error = 'Vent litt før du bestiller igjen.' } end
    if (onDuty()) < 1 then return { error = 'Ingen bergere er på vakt nå.' } end

    local reason
    for _, r in ipairs(Config.Reasons) do if r == data.reason then reason = r end end
    if not reason then return { error = 'Velg hva som har skjedd.' } end

    -- Posisjonen tas fra serveren, ikke fra klienten.
    local c = coordsOf(src)
    if not c then return { error = 'Noe gikk galt.' } end

    lastOrder[src] = os.time()
    local number = GetResourceState('shift_telefon') == 'started' and exports.shift_telefon:GetEquippedPhoneNumber(src) or nil
    local job = newJob({
        kind = 'kunde',
        coords = { x = c.x, y = c.y, z = c.z },
        place = clip(data.place, 60), area = clip(data.area, 60),
        plate = trimPlate(clip(data.plate, 12)), model = clip(data.model, 40),
        reason = reason, note = clip(data.note, 160),
        customer = { src = src, cid = p.PlayerData.citizenid, name = nameOf(p), number = number },
    })
    alert(job)
    changed(job)
    return { ok = true, id = job.id }
end)

---------------------------------------------------------------------------------------------------
-- Appen
---------------------------------------------------------------------------------------------------

local function workerView(src, job, cid)
    local km = distKm(src, job.coords)
    local mine = job.worker and job.worker.cid == cid
    local title = job.kind == 'politi' and ('Politiet · ' .. job.plate) or (job.reason .. (job.model ~= '' and (' · ' .. job.model) or ''))
    local sub
    if job.worker and not mine then
        sub = 'Tatt av ' .. job.worker.name
    else
        sub = (job.kind == 'politi' and 'Inntauing' or 'Kunde') .. ' · ' .. placeText(job) .. (km and (' · ' .. kmText(km)) or '')
    end
    return { id = job.id, kind = job.kind, title = title, sub = sub, ago = agoText(job.created), taken = job.worker ~= nil and not mine, mine = mine }
end

local function activeView(src, job)
    local km = distKm(src, job.coords)
    local rows = {
        { 'Sted', placeText(job) },
        { 'Avstand', kmText(km) },
    }
    if job.kind == 'politi' then
        rows[#rows + 1] = { 'Årsak', job.reason }
        rows[#rows + 1] = { 'Inntauing', job.hours == 0 and 'Kan hentes med en gang' or (job.hours .. ' timer') }
        rows[#rows + 1] = { 'Gebyr for eier', job.fee .. ' kr' }
        rows[#rows + 1] = { 'Bestilt av', job.orderedBy.name .. ', politiet' }
        rows[#rows + 1] = { 'Betaling til firma', Config.PolicePayout .. ' kr' }
    else
        rows[#rows + 1] = { 'Hva har skjedd', job.reason }
        if job.note ~= '' then rows[#rows + 1] = { 'Kommentar', job.note } end
        rows[#rows + 1] = { 'Kunde', job.customer.name }
    end
    return {
        id = job.id, kind = job.kind, status = job.status,
        plate = job.plate ~= '' and job.plate or nil, model = job.model ~= '' and job.model or nil,
        rows = rows,
        number = job.kind == 'kunde' and job.customer.number or nil,
        canCall = job.kind == 'kunde' and job.customer.number ~= nil,
    }
end

local function customerView(job)
    local eta
    if job.worker then
        local wc = coordsOf(job.worker.src)
        if wc then eta = math.max(1, math.ceil(#(wc - vec3(job.coords.x, job.coords.y, job.coords.z)) / 700)) end
    end
    return {
        id = job.id, status = job.status, reason = job.reason,
        created = os.date('%H:%M', job.created), accepted = job.accepted and os.date('%H:%M', job.accepted) or nil,
        worker = job.worker and job.worker.name or nil, number = job.worker and job.worker.number or nil,
        eta = eta,
    }
end

lib.callback.register('shift_berging:init', function(src)
    local p = player(src)
    if not p then return false end
    local cid = p.PlayerData.citizenid
    local count = onDuty()
    local out = { company = Config.CompanyName, available = count, reasons = Config.Reasons }

    if isBerger(p) then
        out.role = 'berger'
        out.onDuty = p.PlayerData.job.onduty == true
        out.jobs = {}
        if out.onDuty then
            for _, job in pairs(jobs) do out.jobs[#out.jobs + 1] = workerView(src, job, cid) end
            table.sort(out.jobs, function(a, b) return a.id < b.id end)
        end
        local mine = jobOfWorker(cid)
        out.active = mine and activeView(src, mine) or nil
        out.history = MySQL.query.await('SELECT kind, customer, plate, place, reason, payout, DATE_FORMAT(finished_at, "%d.%m %H:%i") AS at FROM shift_berging_oppdrag WHERE worker_cid = ? ORDER BY id DESC LIMIT 25', { cid }) or {}
    else
        out.role = 'kunde'
        local mine = orderOfCustomer(cid)
        out.order = mine and customerView(mine) or nil
    end
    return out
end)

lib.callback.register('shift_berging:cancel', function(src)
    local p = player(src)
    local job = p and orderOfCustomer(p.PlayerData.citizenid)
    if not job then return false end
    if job.worker then tell(job.worker.src, 'Oppdraget er avlyst', job.customer.name .. ' avlyste bestillingen.') end
    remove(job)
    changed(job)
    return true
end)

lib.callback.register('shift_berging:accept', function(src, id)
    local p = player(src)
    if not isBerger(p, true) then return { error = 'Du må være på vakt.' } end
    local cid = p.PlayerData.citizenid
    if jobOfWorker(cid) then return { error = 'Du har allerede et oppdrag.' } end
    local job = jobs[tonumber(id) or -1]
    if not job then return { error = 'Oppdraget finnes ikke lenger.' } end
    if job.worker then return { error = 'Noen andre har tatt oppdraget.' } end

    local number = GetResourceState('shift_telefon') == 'started' and exports.shift_telefon:GetEquippedPhoneNumber(src) or nil
    job.worker = { src = src, cid = cid, name = nameOf(p), number = number }
    job.status = 'taken'
    job.accepted = os.time()
    setWorkerState(src, job)

    if job.kind == 'kunde' then
        tell(job.customer.src, 'Berger på vei', job.worker.name .. ' fra ' .. Config.CompanyName .. ' kommer.')
    else
        tell(job.orderedBy.src, 'Inntauing godtatt', job.worker.name .. ' henter ' .. job.plate .. '.')
    end
    changed(job)
    return { ok = true, coords = job.coords }
end)

lib.callback.register('shift_berging:release', function(src)
    local p = player(src)
    local job = p and jobOfWorker(p.PlayerData.citizenid)
    if not job or job.delivering then return false end
    setWorkerState(src, nil)
    job.worker, job.status, job.accepted = nil, 'open', nil
    tellOnDuty('Oppdrag ledig igjen', job.kind == 'politi' and ('Inntauing ' .. job.plate) or job.reason, src)
    changed(job)
    return true
end)

lib.callback.register('shift_berging:waypoint', function(src)
    local p = player(src)
    local job = p and jobOfWorker(p.PlayerData.citizenid)
    if not job then return false end
    return job.coords
end)

--- Kundeoppdrag: bergeren melder ferdig. Politioppdrag fullføres ved levering på inntauingen.
lib.callback.register('shift_berging:finish', function(src)
    local p = player(src)
    local job = p and jobOfWorker(p.PlayerData.citizenid)
    if not job or job.kind ~= 'kunde' or job.delivering then return false end
    job.delivering = true
    saveHistory(job, 0)
    tell(job.customer.src, 'Tauing fullført', 'Takk for at du brukte ' .. Config.CompanyName .. '.')
    remove(job)
    changed(job)
    return true
end)

lib.callback.register('shift_berging:duty', function(src)
    local p = player(src)
    if not isBerger(p) then return nil end
    local on = not p.PlayerData.job.onduty
    exports.qbx_core:SetJobDuty(src, on)
    return on
end)

---------------------------------------------------------------------------------------------------
-- Levering på inntauingsplassen
---------------------------------------------------------------------------------------------------

--- data = { netId, fuel }
lib.callback.register('shift_berging:deliver', function(src, data)
    local p = player(src)
    if not isBerger(p, true) or type(data) ~= 'table' then return { error = 'Du må være på vakt.' } end
    local job = jobOfWorker(p.PlayerData.citizenid)
    if not job or job.kind ~= 'politi' then return { error = 'Du har ikke et inntauingsoppdrag.' } end
    -- Tilstandsmaskin: SQL-kallet under yielder, så uten denne låsen kunne to samtidige kall
    -- begge passere sjekkene og utbetale to ganger.
    if job.delivering then return { error = 'Kjøretøyet registreres allerede.' } end

    local veh = NetworkGetEntityFromNetworkId(tonumber(data.netId) or 0)
    if not veh or veh == 0 or not DoesEntityExist(veh) or GetEntityType(veh) ~= 2 then return { error = 'Fant ikke kjøretøyet.' } end
    if trimPlate(GetVehicleNumberPlateText(veh)) ~= job.plate then return { error = 'Dette er ikke kjøretøyet i oppdraget.' } end
    if job.netId and NetworkGetNetworkIdFromEntity(veh) ~= job.netId then return { error = 'Dette er ikke kjøretøyet i oppdraget.' } end
    local vc = GetEntityCoords(veh)
    if #(vc - Config.Yard.coords) > Config.Yard.radius then return { error = 'Kjøretøyet må stå på inntauingsplassen.' } end
    -- Bergeren må selv være på stedet (ikke levere på avstand).
    local wc = coordsOf(src)
    if not wc or #(wc - vc) > (Config.DeliverRange or 40.0) then return { error = 'Du må stå ved kjøretøyet.' } end
    -- Ingen i kjøretøyet (ellers forsvinner spilleren sammen med bilen).
    for seat = -1, 6 do
        local ped = GetPedInVehicleSeat(veh, seat)
        if ped and ped ~= 0 then return { error = 'Det sitter noen i kjøretøyet.' } end
    end

    job.delivering = true
    local workerName = job.worker.name
    local impoundData = json.encode({
        charname = job.orderedBy.name,
        reason = job.reason,
        retrieval_cost = job.fee,
        retrieval_date = os.date('!%Y-%m-%dT%H:%M:%SZ', os.time() + job.hours * 3600),
    })
    -- Drivstoff leses fra kjøretøyets statebag (ox_fuel); klientverdien brukes bare som reserve.
    local stateFuel = Entity(veh) and Entity(veh).state and tonumber(Entity(veh).state.fuel)
    local fuel = math.max(0, math.min(100, math.floor(stateFuel or tonumber(data.fuel) or 50)))
    local body = math.floor(GetVehicleBodyHealth(veh))
    local engine = math.floor(GetVehicleEngineHealth(veh))
    local sqlOk, changedRows = pcall(MySQL.update.await, IMPOUND_SQL, { job.retrievable and 1 or 0, impoundData, Config.Yard.impound, fuel, body, engine, job.plate })
    if not sqlOk then
        job.delivering = nil
        print(('[shift_berging] databasefeil ved levering av %s: %s'):format(job.plate, tostring(changedRows)))
        return { error = 'Noe gikk galt, prøv igjen.' }
    end
    if DoesEntityExist(veh) then DeleteEntity(veh) end

    payCompany(Config.PolicePayout, ('Inntauing %s for politiet'):format(job.plate))
    saveHistory(job, Config.PolicePayout)
    tell(job.orderedBy.src, 'Kjøretøy levert', job.plate .. ' står nå på ' .. Config.Yard.impound .. '.')
    print(('[shift_berging] %s leverte %s til %s (eid: %s)'):format(workerName, job.plate, Config.Yard.impound, (changedRows or 0) > 0 and 'ja' or 'nei'))
    remove(job)
    changed(job)
    return { ok = true, owned = (changedRows or 0) > 0, payout = Config.PolicePayout }
end)

---------------------------------------------------------------------------------------------------
-- Opprydding
---------------------------------------------------------------------------------------------------

CreateThread(function()
    while true do
        Wait(60000)
        local now = os.time()
        for _, job in pairs(jobs) do
            if job.status == 'open' and now - job.created > Config.OpenMinutes * 60 then
                local who = job.kind == 'politi' and job.orderedBy or job.customer
                tell(who and who.src, 'Ingen tok oppdraget', 'Bestillingen hos ' .. Config.CompanyName .. ' er avsluttet.')
                remove(job)
                changed(job)
            end
        end
    end
end)

local function dropWorker(src, why)
    for _, job in pairs(jobs) do
        if job.worker and job.worker.src == src then
            job.worker, job.status, job.accepted = nil, 'open', nil
            setWorkerState(src, nil)
            tellOnDuty('Oppdrag ledig igjen', why, src)
            changed(job)
        end
    end
end

AddEventHandler('QBCore:Server:SetDuty', function(src, on)
    if not on then dropWorker(src, 'Bergeren gikk av vakt.') end
    TriggerClientEvent('shift_berging:changed', src)
end)

AddEventHandler('QBCore:Server:OnJobUpdate', function(src, job)
    if not job or job.name ~= Config.Job then dropWorker(src, 'Bergeren sluttet.') end
end)

AddEventHandler('playerDropped', function()
    local src = source
    lastOrder[src] = nil
    dropWorker(src, 'Bergeren forlot byen.')
    for _, job in pairs(jobs) do
        if job.customer and job.customer.src == src then
            if job.worker then tell(job.worker.src, 'Oppdraget er avlyst', 'Kunden forlot byen.') end
            remove(job)
            changed(job)
        end
    end
end)
