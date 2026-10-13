-- Test-peder: lar en enkelt person teste kjoretoygruppering uten a trenge flere
-- spillere. En test-ped kopierer modellen til en faktisk spiller, far sitt eget
-- kallesignal, og gar gjennom nøyaktig samme validering, gruppering, synlighet og
-- blip-logikk som en ekte tjenesteperson.
--
-- Kun tilgjengelig nar Config.Debug er pa.

TestPeds = {}

---@type table<number, table>
local peds = {}

-- Syntetiske server-ID-er ligger hoyt oppe slik at de aldri kolliderer med ekte
-- spillere, og slik at en ekte spiller alltid vinner uavgjort i eiervalget
-- (pickOwner bruker lavest ID som tiebreak).
local SYNTHETIC_BASE = 1000000
local nextId = 0

local function notify(src, kind, text)
    TriggerClientEvent('ox_lib:notify', src, {
        type = kind,
        title = Config.Notifications.title,
        description = text
    })
end

local function countPeds()
    local count = 0

    for _ in pairs(peds) do count = count + 1 end

    return count
end

local function nextCallsign()
    for attempt = 1, Config.TestPedLimit + 1 do
        local candidate = Config.TestPedCallsignFormat:format(attempt)
        local taken = false

        for _, entry in pairs(peds) do
            if entry.callsign == candidate then
                taken = true
                break
            end
        end

        if not taken then return candidate end
    end

    return Config.TestPedCallsignFormat:format(nextId + 1)
end

local function findFreeSeat(vehicle)
    if not DutyGPS.seatNativeOk then return 0 end

    for seat = 0, 7 do
        local occupant = GetPedInVehicleSeat(vehicle, seat)

        if not occupant or occupant == 0 then return seat end
    end
end

local function removePed(id)
    local entry = peds[id]
    if not entry then return end

    if entry.ped and DoesEntityExist(entry.ped) then
        DeleteEntity(entry.ped)
    end

    peds[id] = nil
end

---Fjerner alle test-peder en spiller har spawnet.
function TestPeds.removeOwnedBy(src)
    for id, entry in pairs(peds) do
        if entry.owner == src then removePed(id) end
    end
end

function TestPeds.removeAll()
    for id in pairs(peds) do removePed(id) end
end

function TestPeds.count()
    return countPeds()
end

---Legger test-pedene inn i den vanlige enhetslisten.
---@param active table<number, table>
---@param vehicles table
function TestPeds.collect(active, vehicles)
    for id, entry in pairs(peds) do
        if not DoesEntityExist(entry.ped) then
            -- Peden er borte (slettet av en admin, ryddet av et annet script).
            peds[id] = nil
            goto continue
        end

        local unit = DutyGPS.fillPosition({
            src = entry.src,
            ped = entry.ped,
            job = entry.job,
            citizenid = false,
            callsign = entry.callsign,
            colour = entry.colour,
            bucket = entry.bucket,
            seat = 99,
            testPed = true,
            owner = entry.owner
        }, entry.ped)

        active[unit.src] = unit
        DutyGPS.trackVehicle(vehicles, unit)

        ::continue::
    end
end

lib.addCommand(Config.TestPedCommand, {
    help = 'Spawner en test-ped som oppforer seg som en GPS-aktiv tjenesteperson',
    restricted = Config.DebugAce,
    params = {
        {
            name = 'callsign',
            type = 'string',
            help = 'Kallesignal for test-peden. Utelates det, genereres et.',
            optional = true
        },
        {
            name = 'player',
            type = 'playerId',
            help = 'Spilleren peden skal kopiere modellen til. Standard er deg selv.',
            optional = true
        }
    }
}, function(source, args)
    if not Config.Debug then
        return notify(source, 'error', 'Test-peder krever at Config.Debug er pa.')
    end

    if countPeds() >= Config.TestPedLimit then
        return notify(source, 'error',
            ('Du har allerede %d test-peder. Bruk /%s forst.')
                :format(Config.TestPedLimit, Config.TestPedClearCommand))
    end

    local callerPed = GetPlayerPed(source)

    if not callerPed or callerPed == 0 or not DoesEntityExist(callerPed) then
        return notify(source, 'error', 'Fant ikke din egen ped.')
    end

    local modelSource = args.player or source
    local modelPed = GetPlayerPed(modelSource)

    if not modelPed or modelPed == 0 or not DoesEntityExist(modelPed) then
        return notify(source, 'error', 'Fant ikke spilleren peden skulle kopiere.')
    end

    -- ox_lib sin 'string'-parser returnerer false for et rent numerisk argument,
    -- sa vi ma typesjekke i stedet for bare a sjekke om verdien finnes.
    local callsign = type(args.callsign) == 'string'
        and args.callsign:gsub('^%s+', ''):gsub('%s+$', '')
        or nil

    if not callsign or callsign == '' then
        callsign = nextCallsign()
    end

    -- Jobben arves fra deg, slik at peden havner i samme synlighets-scope og
    -- faktisk dukker opp pa ditt kart.
    local player = exports.qbx_core:GetPlayer(source)
    local job = player and player.PlayerData.job and player.PlayerData.job.name

    if not job or not Config.AllowedJobs[job] then
        return notify(source, 'error', 'Du ma ha en jobb med GPS-tilgang for a spawne test-peder.')
    end

    local coords = GetEntityCoords(callerPed)
    local heading = GetEntityHeading(callerPed)
    local radians = math.rad(heading)
    local distance = Config.TestPedSpawnDistance

    local ped = CreatePed(4, GetEntityModel(modelPed),
        coords.x - math.sin(radians) * distance,
        coords.y + math.cos(radians) * distance,
        coords.z,
        heading, true, true)

    if not ped or ped == 0 then
        return notify(source, 'error', 'Kunne ikke spawne peden.')
    end

    local deadline = GetGameTimer() + 5000

    while not DoesEntityExist(ped) and GetGameTimer() < deadline do
        Wait(0)
    end

    if not DoesEntityExist(ped) then
        return notify(source, 'error', 'Peden ble aldri opprettet.')
    end

    local bucket = GetPlayerRoutingBucket(tostring(source)) or 0

    if bucket ~= 0 then
        SetEntityRoutingBucket(ped, bucket)
    end

    nextId = nextId + 1

    local id = nextId

    peds[id] = {
        src = SYNTHETIC_BASE + id,
        ped = ped,
        netId = NetworkGetNetworkIdFromEntity(ped),
        callsign = callsign,
        colour = Callsign.colour(callsign),
        job = job,
        bucket = bucket,
        owner = source
    }

    -- Sitter du i et kjoretoy, settes peden rett inn i forste ledige sete. Da ser du
    -- grupperingen med en gang i stedet for a matte fa peden inn i bilen selv.
    local vehicle = GetVehiclePedIsIn(callerPed, false)
    local seat

    if vehicle and vehicle ~= 0 and DoesEntityExist(vehicle) then
        seat = findFreeSeat(vehicle)
    end

    TriggerClientEvent('shift_dutygps:setupTestPed', source,
        peds[id].netId,
        seat and NetworkGetNetworkIdFromEntity(vehicle) or nil,
        seat,
        modelSource)

    notify(source, 'success', seat
        and ('Test-ped "%s" satt inn i sete %d.'):format(callsign, seat)
        or ('Test-ped "%s" spawnet ved siden av deg.'):format(callsign))

    DutyGPS.debug('test-ped %s spawnet av %s (jobb %s, bucket %s)', callsign, source, job, bucket)
end)

lib.addCommand(Config.TestPedClearCommand, {
    help = 'Fjerner alle test-peder',
    restricted = Config.DebugAce
}, function(source)
    local removed = countPeds()

    TestPeds.removeAll()

    notify(source, 'inform', ('Fjernet %d test-ped(er).'):format(removed))
    DutyGPS.debug('alle test-peder fjernet av %s', source)
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end

    TestPeds.removeAll()
end)
