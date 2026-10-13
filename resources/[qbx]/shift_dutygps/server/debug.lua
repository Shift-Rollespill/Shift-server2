-- Feilsokingsverktoy. Kommandoen leser kun state - den endrer ingenting.

local function describeUnit(src, unit)
    local vehicle = unit.vehNet and ('netId %s, sete %s'):format(unit.vehNet, unit.seat) or 'til fots'

    return ('  [%s] %s | %s | bucket %s | %s | pos %.1f, %.1f | heading %d | farge %d')
        :format(
            src,
            unit.callsign,
            unit.job,
            unit.bucket,
            vehicle,
            unit.vehNet and unit.vx or unit.x,
            unit.vehNet and unit.vy or unit.y,
            unit.vehNet and unit.vh or unit.h,
            unit.colour
        )
end

-- Enabled-spillere som IKKE er aktive akkurat na er de mest interessante: der ligger
-- som regel arsaken til at noen "ikke vises pa kartet". Her er det helt greit a hente
-- hele spillerobjektet - kommandoen kjores manuelt, ikke i den varme loopen.
local function describePending(src)
    local player = exports.qbx_core:GetPlayer(src)

    if not player then
        return ('  [%s] ingen spiller (venter pa innlasting eller logget av)'):format(src)
    end

    local data = player.PlayerData
    local job = data.job
    local allowed = job and Config.AllowedJobs[job.name] == true
    local department = job and Config.MDTDepartments[job.name]
    local citizenid = DutyGPS.citizenid[src]
    local callsign, answered

    -- NB: ikke skriv "department and Callsign.peek(...)" her - en and-kjede kutter
    -- flerverdiretur til en verdi, og da forsvinner answered.
    if department and citizenid then
        callsign, answered = Callsign.peek(citizenid, department)
    end

    return ('  [%s] jobb %s%s | vakt %s | item %s | citizenid %s | kallesignal %s%s')
        :format(
            src,
            job and job.name or '?',
            allowed and '' or ' (IKKE tillatt)',
            job and tostring(job.onduty) or '?',
            tostring((exports.ox_inventory:Search(src, 'count', Config.GPSItem) or 0) > 0),
            citizenid or 'ikke cachet',
            callsign or 'mangler',
            (not callsign and not answered) and ' (ikke slatt opp enda)' or ''
        )
end

lib.addCommand(Config.DebugCommand, {
    help = 'Skriver shift_dutygps sin runtime-state til serverkonsollen',
    restricted = Config.DebugAce,
    params = {
        {
            name = 'id',
            type = 'number',
            help = 'Valgfri server-ID. Utelates den, dumpes hele systemet.',
            optional = true
        }
    }
}, function(source, args)
    local filter = args.id
    local lines = {}
    local activeCount, pendingCount = 0, 0

    lines[#lines + 1] = ('=== shift_dutygps === oppdatering hver %d ms | setenative %s | gruppering %s')
        :format(
            Config.PositionUpdateInterval,
            DutyGPS.seatNativeOk and 'server-side' or 'klientrapportert (fallback)',
            Config.GroupVehicles and 'pa' or 'av'
        )

    lines[#lines + 1] = 'GPS-aktive enheter:'

    for src, unit in pairs(DutyGPS.active) do
        if not filter or src == filter then
            lines[#lines + 1] = describeUnit(src, unit)
            activeCount = activeCount + 1
        end
    end

    if activeCount == 0 then lines[#lines + 1] = '  (ingen)' end

    lines[#lines + 1] = 'Aktivert, men ikke synlig akkurat na:'

    for src in pairs(DutyGPS.enabled) do
        if not DutyGPS.active[src] and (not filter or src == filter) then
            lines[#lines + 1] = describePending(src)
            pendingCount = pendingCount + 1
        end
    end

    if pendingCount == 0 then lines[#lines + 1] = '  (ingen)' end

    local scopeState, playerScope = Units.inspect()

    lines[#lines + 1] = 'Scopes (routing bucket # synlige jobber):'

    local scopeCount = 0

    for scopeKey, state in pairs(scopeState) do
        local units, owners = 0, {}

        for _ in pairs(state.meta) do units = units + 1 end

        for vehNet, owner in pairs(state.owners) do
            owners[#owners + 1] = ('kjoretoy %s -> %s'):format(vehNet, owner)
        end

        lines[#lines + 1] = ('  %s | %d enheter%s')
            :format(scopeKey, units, #owners > 0 and (' | ' .. table.concat(owners, ', ')) or '')

        for id, meta in pairs(state.meta) do
            lines[#lines + 1] = ('    %s = "%s" (farge %d, antall %d)'):format(id, meta.n, meta.c, meta.k)
        end

        scopeCount = scopeCount + 1
    end

    if scopeCount == 0 then lines[#lines + 1] = '  (ingen mottakere)' end

    lines[#lines + 1] = 'Mottakere:'

    local recipientCount = 0

    for src, scopeKey in pairs(playerScope) do
        if not filter or src == filter then
            lines[#lines + 1] = ('  [%s] scope %s'):format(src, scopeKey)
            recipientCount = recipientCount + 1
        end
    end

    if recipientCount == 0 then lines[#lines + 1] = '  (ingen)' end

    print(table.concat(lines, '\n'))

    if source > 0 then
        TriggerClientEvent('ox_lib:notify', source, {
            type = 'inform',
            title = Config.Notifications.title,
            description = ('State skrevet til serverkonsollen: %d aktive, %d ventende, %d mottakere.')
                :format(activeCount, pendingCount, recipientCount)
        })
    end
end)
