-- Kjernen i shift_dutygps.
--
-- Serveren eier all GPS-state. Klienten kan ikke pastå at den er politi, pa vakt
-- eller heter S-32 - serveren henter og validerer alt selv hver eneste tick.
--
-- Bygget mot qbx_core sitt eget API. Autoriteten er alltid qbx: tikket leser jobb og
-- vakt rett fra GetDutyCountJob, logout og karakterbytte fanges av isLoggedIn-statebaggen,
-- og jobbdefinisjoner slas opp med GetJob. En GetPlayer-runde per spiller per tick ville
-- serialisert hele PlayerData-objektet (inkludert Functions-tabellen) over ressursgrensen
-- 40 ganger i sekundet - GetDutyCountJob gjor det samme med ett kall per jobb.
--
-- To QBCore-navngitte events brukes likevel, fordi qbx_core IKKE tilbyr noe alternativ:
-- SetJobDuty fyrer kun QBCore:Server:SetDuty, og SetPlayerPrimaryJob/SetJob fyrer kun
-- QBCore:Server:OnJobUpdate. Begge fyres fra qbx_core sine egne kjernefiler
-- (server/player.lua), ikke fra qb-bridgen, sa de virker uavhengig av qbx:enableBridge.
-- De er rene reaksjonstids-snarveier - fjerner du dem, konvergerer systemet fortsatt
-- korrekt innen en tick.

DutyGPS = {
    enabled = {},       -- [src] = true, kun satt via itembruk. Aldri lagret i database.
    active = {},        -- [src] = validert enhet fra forrige tick (brukes av debug)
    lastUse = {},       -- [src] = GetGameTimer(), cooldown mot rask dobbeltbruk
    citizenid = {},     -- [src] = citizenid, cachet ved aktivering (stabil per karakter)
    job = {},           -- [src] = jobbnavn, sa OnJobUpdate kan skille jobbytte fra gradendring
    reportedSeat = {},  -- [src] = sete, kun i bruk hvis setenativen mangler server-side
    lastGood = {},      -- [src] = siste gyldige enhet, brukt til a fryse i stedet for a blinke
    seatNativeOk = true
}

local DEACTIVATION_REASONS = {
    duty = 'reasonDuty',
    job = 'reasonJob',
    item = 'reasonItem',
    callsign = 'reasonCallsign'
}

-- ===========================================================================
-- HJELPERE
-- ===========================================================================

function DutyGPS.debug(fmt, ...)
    if not Config.Debug then return end

    print('[shift_dutygps] ' .. (select('#', ...) > 0 and fmt:format(...) or fmt))
end

local function notify(src, spec, replacement)
    if not spec then return end

    TriggerClientEvent('ox_lib:notify', src, {
        type = spec.type,
        title = Config.Notifications.title,
        description = replacement and spec.text:format(replacement) or spec.text
    })
end

local function round1(value)
    return math.floor(value * 10 + 0.5) / 10
end

local function hasItem(src)
    return (exports.ox_inventory:Search(src, 'count', Config.GPSItem) or 0) > 0
end

---Leser posisjon, heading og eventuelt kjoretoy for en ped inn i en enhet.
---Delt mellom ekte spillere og test-peder, slik at begge gar gjennom nøyaktig
---samme logikk.
---@param unit table
---@param ped number
---@return table unit
function DutyGPS.fillPosition(unit, ped)
    local coords = GetEntityCoords(ped)

    unit.x = round1(coords.x)
    unit.y = round1(coords.y)
    unit.h = math.floor(GetEntityHeading(ped) + 0.5) % 360

    local vehicle = GetVehiclePedIsIn(ped, false)

    if vehicle and vehicle ~= 0 and DoesEntityExist(vehicle) then
        local netId = NetworkGetNetworkIdFromEntity(vehicle)

        if netId and netId ~= 0 then
            local vehCoords = GetEntityCoords(vehicle)

            unit.vehicle = vehicle
            unit.vehNet = netId
            unit.vx = round1(vehCoords.x)
            unit.vy = round1(vehCoords.y)
            unit.vh = math.floor(GetEntityHeading(vehicle) + 0.5) % 360
        end
    end

    return unit
end

---Registrerer en enhet i kjoretoykartet, slik at setene kan slas opp en gang per bil.
function DutyGPS.trackVehicle(vehicles, unit)
    if not unit.vehicle then return end

    local entry = vehicles[unit.vehicle]

    if not entry then
        entry = { peds = {}, units = {}, count = 0 }
        vehicles[unit.vehicle] = entry
    end

    entry.peds[unit.ped] = unit.src
    entry.count = entry.count + 1
    entry.units[#entry.units + 1] = unit
end

-- ===========================================================================
-- SETENUMMER
-- ===========================================================================

-- GetPedInVehicleSeat er dokumentert som server-native i nyere fxserver, men vi kan
-- ikke ta det for gitt. Finnes den ikke, faller vi tilbake pa at klienten rapporterer
-- sitt eget sete - serveren validerer fortsatt kjoretoyet selv, sa konsekvensen av et
-- jukset setenummer er begrenset til hvilket kallesignal som navngir gruppen.
CreateThread(function()
    -- Sporsmalet er om nativen FINNES, ikke om den tilfeldigvis svarer pent pa en
    -- ugyldig entitet. Et pcall-kall med entitet 0 kunne gitt falsk negativ og sendt
    -- oss i fallback-modus pa en server der nativen virker helt fint.
    DutyGPS.seatNativeOk = type(GetPedInVehicleSeat) == 'function'

    if not DutyGPS.seatNativeOk then
        print('^3[shift_dutygps]^7 GetPedInVehicleSeat er ikke tilgjengelig server-side. ' ..
            'Bruker klientrapportert sete som fallback for a velge gruppeeier.')
    end
end)

lib.callback.register('shift_dutygps:needsSeatReport', function()
    return DutyGPS.seatNativeOk ~= true
end)

RegisterNetEvent('shift_dutygps:reportSeat', function(seat)
    local src = source

    if DutyGPS.seatNativeOk then return end
    if seat ~= nil and type(seat) ~= 'number' then return end

    DutyGPS.reportedSeat[src] = seat
end)

-- Leser setenummer for de pedene vi faktisk bryr oss om, en gang per kjoretoy.
local function resolveSeats(vehicle, peds, remaining)
    local seats = {}

    for seat = -1, 16 do
        if remaining == 0 then break end

        local ped = GetPedInVehicleSeat(vehicle, seat)

        if ped and ped ~= 0 then
            local src = peds[ped]

            if src then
                seats[src] = seat
                remaining = remaining - 1
            end
        end
    end

    return seats
end

-- ===========================================================================
-- DEAKTIVERING
-- ===========================================================================

---@param reason 'duty'|'job'|'item'|'callsign'|nil
function DutyGPS.deactivate(src, reason, silent)
    if not DutyGPS.enabled[src] then return false end

    DutyGPS.enabled[src] = nil
    DutyGPS.active[src] = nil
    DutyGPS.lastGood[src] = nil
    DutyGPS.job[src] = nil

    local key = reason and DEACTIVATION_REASONS[reason]

    if not silent and key then
        notify(src, Config.Notifications.forced, Config.Notifications[key])
    end

    DutyGPS.debug('GPS av for %s (arsak: %s)', src, reason or 'ukjent')

    return true
end

-- Skiller "gikk av vakt" fra "byttet jobb". Kalles kun i selve overgangsoyeblikket,
-- aldri i den varme loopen, sa et enkelt GetPlayer-kall er helt greit her.
local function resolveDropReason(src)
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return 'job' end

    local job = player.PlayerData.job

    if not job or not Config.AllowedJobs[job.name] then return 'job' end

    return 'duty'
end

local function cleanupPlayer(src)
    DutyGPS.enabled[src] = nil
    DutyGPS.active[src] = nil
    DutyGPS.lastUse[src] = nil
    DutyGPS.reportedSeat[src] = nil
    DutyGPS.lastGood[src] = nil
    DutyGPS.job[src] = nil

    local citizenid = DutyGPS.citizenid[src]

    if citizenid then
        Callsign.forget(citizenid)
        DutyGPS.citizenid[src] = nil
    end

    if TestPeds then TestPeds.removeOwnedBy(src) end

    Units.forget(src)
end

-- ===========================================================================
-- ITEMET
-- ===========================================================================

-- ox_inventory kaller server-exporten som cb('usingItem', item, inventory, slot).
-- Forste argument er altsa event-strengen, og kilden ligger i inventory.id.
-- Itemet har consume = 0 i items.lua og blir derfor ikke brukt opp.
local function useGpsItem(event, _, inventory, _)
    if type(event) == 'string' and event ~= 'usingItem' then return end

    local src = inventory and inventory.id
    if type(src) ~= 'number' then return end

    local now = GetGameTimer()
    local last = DutyGPS.lastUse[src]

    if last and now - last < Config.UseCooldown then return end
    DutyGPS.lastUse[src] = now

    if DutyGPS.enabled[src] then
        DutyGPS.enabled[src] = nil
        DutyGPS.active[src] = nil
        DutyGPS.lastGood[src] = nil
        DutyGPS.job[src] = nil
        notify(src, Config.Notifications.disabled)
        DutyGPS.debug('GPS av for %s (itembruk)', src)
        return
    end

    -- Aktivering er en sjelden, brukerutlost handling - her er det helt i orden a
    -- hente hele spillerobjektet en gang.
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local job = player.PlayerData.job

    if not job or not Config.AllowedJobs[job.name] then
        return notify(src, Config.Notifications.noJob)
    end

    if Config.DisableOnOffDuty and not job.onduty then
        return notify(src, Config.Notifications.offDuty)
    end

    if Config.DisableOnItemRemoved and not hasItem(src) then
        return notify(src, Config.Notifications.noItem)
    end

    local citizenid = player.PlayerData.citizenid
    local callsign = Callsign.get(citizenid, Config.MDTDepartments[job.name])

    if not callsign then
        return notify(src, Config.Notifications.noCallsign)
    end

    -- Citizenid er stabil sa lenge karakteren er innlogget. A cache den her er det
    -- som gjor at tikket slipper a rore spillerobjektet i det hele tatt.
    DutyGPS.citizenid[src] = citizenid
    DutyGPS.job[src] = job.name
    DutyGPS.enabled[src] = true

    notify(src, Config.Notifications.enabled)
    DutyGPS.debug('GPS pa for %s (%s, %s)', src, job.name, callsign)
end

exports('useGpsItem', useGpsItem)

-- ===========================================================================
-- EVENTS
--
-- Tikket er autoriteten og konvergerer uansett innen 750 ms. Eventene under finnes
-- kun for a korte ned reaksjonstiden, og er skrevet slik at de aldri kan sette en
-- state tikket ikke ville kommet fram til selv.
-- ===========================================================================

-- qbx_core har ingen egen duty-event: SetJobDuty fyrer utelukkende denne.
AddEventHandler('QBCore:Server:SetDuty', function(src, onDuty)
    if onDuty or not Config.DisableOnOffDuty then return end

    DutyGPS.deactivate(src, 'duty')
end)

-- qbx_core har heller ingen egen event for at en spiller bytter primaerjobb:
-- SetJob og SetPlayerPrimaryJob fyrer utelukkende denne. Merk at den ogsa fyres ved
-- GRADendring, sa vi sammenligner jobbnavnet - grad skal ikke pavirke GPS-en.
AddEventHandler('QBCore:Server:OnJobUpdate', function(src, job)
    if not DutyGPS.enabled[src] then return end

    local name = job and job.name

    if DutyGPS.job[src] == name then return end

    -- Holdes ferskt mellom tikk, slik at en pafolgende gradendring ikke feiltolkes
    -- som enda et jobbytte.
    DutyGPS.job[src] = name

    if not name or not Config.AllowedJobs[name] or Config.DisableOnJobChange then
        DutyGPS.deactivate(src, 'job')
    end
end)

-- qbx_core dokumenterer selv `Player(source).state.isLoggedIn` som den gjeldende maten
-- a folge innlogging pa (se qbx_core/server/events.lua). Den flagges false ved utlogging
-- OG ved karakterbytte, der server-ID-en forblir den samme men citizenid endrer seg -
-- nettopp det tilfellet et logout-event alene ikke ville fanget.
AddStateBagChangeHandler('isLoggedIn', nil, function(bagName, _, value)
    -- Kun ved UTlogging. Uten verdisjekken ville en innlogging ogsa utlost opprydding,
    -- og da kunne en spiller som nettopp hadde skrudd pa GPS-en mistet den igjen hvis
    -- noe satte flagget pa nytt.
    if value then return end

    local src = tonumber(bagName:match('^player:(%d+)$'))

    if src then cleanupPlayer(src) end
end)

AddEventHandler('qbx_core:server:playerLoggedOut', function(src)
    cleanupPlayer(src)
end)

AddEventHandler('playerDropped', function()
    cleanupPlayer(source)
end)

-- Umiddelbar reaksjon nar itemet flyttes, droppes eller gis bort. Tick-valideringen
-- er den egentlige autoriteten (den fanger ogsa RemoveItem fra andre scripts, som
-- ingen hook ser), men dette gjor at blippet forsvinner med en gang i det vanlige
-- tilfellet i stedet for a vente pa neste tick.
CreateThread(function()
    if GetResourceState('ox_inventory') ~= 'started' then return end

    local ok = pcall(function()
        exports.ox_inventory:registerHook('swapItems', function(payload)
            local src = tonumber(payload and payload.source)

            if not src or not DutyGPS.enabled[src] then return end

            SetTimeout(100, function()
                if DutyGPS.enabled[src] and Config.DisableOnItemRemoved and not hasItem(src) then
                    DutyGPS.deactivate(src, 'item')
                end
            end)
        end, {
            itemFilter = { [Config.GPSItem] = true }
        })
    end)

    if not ok then
        DutyGPS.debug('kunne ikke registrere swapItems-hook, tick-validering dekker fortsatt alt')
    end
end)

-- ===========================================================================
-- VALIDERING OG SYNK
-- ===========================================================================

local lastEligibleWarning

---@return number[]|nil sources  nil betyr at qbx ikke svarte, ikke at ingen er pa vakt
local function dutySources(job)
    local ok, _, sources = pcall(function()
        return exports.qbx_core:GetDutyCountJob(job)
    end)

    if ok and type(sources) == 'table' then return sources end

    -- Ratelimitert: en feil her ville ellers spammet konsollen hver 750 ms.
    if not lastEligibleWarning or GetGameTimer() - lastEligibleWarning > 30000 then
        lastEligibleWarning = GetGameTimer()
        print(('^3[shift_dutygps]^7 qbx_core:GetDutyCountJob("%s") svarte ikke. ' ..
            'Enhetene fryses denne runden i stedet for a slas av.'):format(job))
    end
end

---Spillere med tillatt jobb som oppfyller vaktkravet, hentet rett fra qbx.
---Ett export-kall per jobb, ikke ett per spiller.
---@return table<number, string> eligible  [src] = jobbnavn
---@return boolean healthy  false hvis vi ikke fikk et palitelig svar fra qbx
local function collectEligible()
    local eligible = {}

    if Config.DisableOnOffDuty then
        local healthy = true

        for job in pairs(Config.AllowedJobs) do
            local sources = dutySources(job)

            if sources then
                for i = 1, #sources do
                    eligible[sources[i]] = job
                end
            else
                -- Uten denne sjekken ville en enkelt feilende export betydd en tom
                -- liste, og da hadde ALLE mistet GPS-en samtidig med varsel om at de
                -- gikk av vakt. Heller fryse en runde enn a slå av alt.
                healthy = false
            end
        end

        return eligible, healthy
    end

    -- Ikke-standard oppsett: vakt er ikke et krav, og da finnes det ingen ferdig
    -- liste a hente. Da ma vi sporre per spiller.
    for _, id in ipairs(GetPlayers()) do
        local src = tonumber(id)
        local player = src and exports.qbx_core:GetPlayer(src)
        local job = player and player.PlayerData.job

        if job and Config.AllowedJobs[job.name] then
            eligible[src] = job.name
        end
    end

    return eligible, true
end

---@return table|nil unit
---@return string|nil reason  'callsign' deaktiverer, 'pending' er forbigaende
local function buildUnit(src, job)
    local citizenid = DutyGPS.citizenid[src]
    if not citizenid then return nil, 'pending' end

    if Config.DisableOnItemRemoved and not hasItem(src) then return nil, 'item' end

    local callsign, answered = Callsign.peek(citizenid, Config.MDTDepartments[job])

    if not callsign then
        -- Cachen er ikke varm enda: hopp over denne tick-en i stedet for a sla av
        -- GPS-en for noen som sannsynligvis har et helt gyldig kallesignal.
        return nil, answered and 'callsign' or 'pending'
    end

    local ped = GetPlayerPed(src)
    if not ped or ped == 0 or not DoesEntityExist(ped) then return nil, 'pending' end

    return DutyGPS.fillPosition({
        src = src,
        ped = ped,
        job = job,
        citizenid = citizenid,
        callsign = callsign,
        colour = Callsign.colour(callsign),
        bucket = GetPlayerRoutingBucket(tostring(src)) or 0,
        seat = 99
    }, ped)
end

local function buildRecipients(active, eligible)
    local recipients = {}

    if Config.ReceiveRequiresGPSActive then
        for src, unit in pairs(active) do
            -- Test-peder er enheter, ikke mottakere. Uten denne sjekken ville vi
            -- forsokt a sende nettverksevents til en syntetisk server-ID.
            if not unit.testPed then
                recipients[#recipients + 1] = { src = src, job = unit.job, bucket = unit.bucket }
            end
        end

        return recipients
    end

    for src, job in pairs(eligible) do
        recipients[#recipients + 1] = {
            src = src,
            job = job,
            bucket = GetPlayerRoutingBucket(tostring(src)) or 0
        }
    end

    return recipients
end

local lastDuplicateReport

local function reportDuplicateCallsigns(active)
    if not Config.Debug then return end

    local seen, duplicates = {}, {}

    for src, unit in pairs(active) do
        local other = seen[unit.callsign]

        if other then
            duplicates[#duplicates + 1] = ('%s (%s og %s)'):format(unit.callsign, other, src)
        else
            seen[unit.callsign] = src
        end
    end

    if #duplicates == 0 then
        lastDuplicateReport = nil
        return
    end

    table.sort(duplicates)

    local report = table.concat(duplicates, ', ')

    if report ~= lastDuplicateReport then
        lastDuplicateReport = report
        print('^3[shift_dutygps]^7 duplikate kallesignal i bruk: ' .. report)
    end
end

function DutyGPS.tick()
    local eligible, healthy = collectEligible()
    local active = {}
    local vehicles = {}
    local now = GetGameTimer()

    for src in pairs(DutyGPS.enabled) do
        local job = eligible[src]
        local unit, reason

        if job then
            DutyGPS.job[src] = job
            unit, reason = buildUnit(src, job)
        elseif healthy then
            -- Borte fra qbx sin jobb-/vaktliste. Forst her er det verdt a sla opp
            -- hvorfor, slik at varselet til spilleren blir presist.
            reason = resolveDropReason(src)
            DutyGPS.job[src] = nil
        else
            reason = 'pending'
        end

        if unit then
            unit.measuredAt = now
            DutyGPS.lastGood[src] = unit
            active[src] = unit
            DutyGPS.trackVehicle(vehicles, unit)
        elseif reason == 'pending' then
            -- Forbigaende: peden er ikke klar (dod, respawn, innlasting) eller cachen
            -- er kald. A droppe enheten her ville fjernet og gjenopprettet blippet,
            -- altsa et synlig blink hver gang noen respawner. I stedet fryser vi den
            -- pa siste kjente posisjon til StaleTimeout har gatt.
            local cached = DutyGPS.lastGood[src]

            if cached and now - cached.measuredAt < Config.StaleTimeout then
                -- Setene reberegnes bevisst ikke her: entiteten kan vaere ugyldig,
                -- og en frosset enhet skal beholde tilstanden den hadde.
                active[src] = cached
            end
        else
            DutyGPS.deactivate(src, reason)
        end
    end

    -- Test-peder (kun i debug) gar inn i nøyaktig samme pipeline som ekte spillere.
    if TestPeds then TestPeds.collect(active, vehicles) end

    for vehicle, entry in pairs(vehicles) do
        if DutyGPS.seatNativeOk then
            local seats = resolveSeats(vehicle, entry.peds, entry.count)

            for i = 1, #entry.units do
                local unit = entry.units[i]
                unit.seat = seats[unit.src] or 99
            end
        else
            for i = 1, #entry.units do
                local unit = entry.units[i]
                local reported = DutyGPS.reportedSeat[unit.src]

                unit.seat = (type(reported) == 'number' and reported >= -1 and reported <= 16)
                    and reported or 99
            end
        end
    end

    DutyGPS.active = active

    reportDuplicateCallsigns(active)
    Units.sync(active, buildRecipients(active, eligible))
end

-- ===========================================================================
-- KONFIGURASJONSSJEKK
-- ===========================================================================

-- Kjores en gang ved oppstart. Fanger de feilene som ellers gir "GPS-en virker ikke"
-- uten noen synlig arsak - sarlig tallnokler i CallsignColors, som aldri matcher.
local function validateConfig()
    for job in pairs(Config.AllowedJobs) do
        if not Config.Visibility[job] then
            print(('^3[shift_dutygps]^7 jobben "%s" star i AllowedJobs, men mangler i ' ..
                'Config.Visibility. Den vil ikke se noen enheter i det hele tatt.'):format(job))
        end

        if not Config.MDTDepartments[job] then
            print(('^3[shift_dutygps]^7 jobben "%s" mangler i Config.MDTDepartments. ' ..
                'Kallesignal kan ikke hentes, sa GPS-en vil aldri kunne aktiveres.'):format(job))
        end

        if not exports.qbx_core:GetJob(job) then
            print(('^3[shift_dutygps]^7 jobben "%s" finnes ikke i qbx_core. ' ..
                'Sjekk stavematen i Config.AllowedJobs.'):format(job))
        end
    end

    for prefix in pairs(Config.CallsignColors) do
        if type(prefix) ~= 'string' then
            print(('^3[shift_dutygps]^7 Config.CallsignColors har nokkelen [%s] som tall. ' ..
                'Prefiks sammenlignes alltid som tekst - skriv [\'%s\'] i stedet.')
                :format(tostring(prefix), tostring(prefix)))
        end
    end

    if Config.DirectionMode ~= 'sprite' and Config.DirectionMode ~= 'native'
        and Config.DirectionMode ~= 'off' then
        print(('^3[shift_dutygps]^7 ukjent Config.DirectionMode "%s". Gyldige verdier: ' ..
            'sprite, native, off.'):format(tostring(Config.DirectionMode)))
    end

    -- Et feilskrevet format ville ellers kastet feil pa hver eneste tick.
    local ok, result = pcall(string.format, Config.GroupNameFormat, 'S-32', 3)

    if not ok or type(result) ~= 'string' then
        print(('^3[shift_dutygps]^7 Config.GroupNameFormat "%s" er ugyldig. ' ..
            'Faller tilbake til \'%%s * %%d\'.'):format(tostring(Config.GroupNameFormat)))
        Config.GroupNameFormat = '%s * %d'
    end
end

CreateThread(function()
    -- La qbx_core og ox_inventory komme til ro for forste tick.
    Wait(2000)

    validateConfig()

    while true do
        DutyGPS.tick()
        Wait(Config.PositionUpdateInterval)
    end
end)

-- ===========================================================================
-- OPPRYDDING
-- ===========================================================================

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end

    -- Klientene rydder ogsa opp i sin egen onResourceStop. Vi gjor det fra begge
    -- sider slik at det ikke ligger igjen blips uansett hvilken side som stopper forst.
    TriggerClientEvent('shift_dutygps:clear', -1)

    DutyGPS.enabled = {}
    DutyGPS.active = {}
    DutyGPS.lastGood = {}
    DutyGPS.job = {}
    Units.reset()
end)
