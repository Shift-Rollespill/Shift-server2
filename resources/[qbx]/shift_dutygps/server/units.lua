-- Bygger GPS-enhetene og sender dem ut.
--
-- Gruppering beregnes PER SYNLIGHETS-SCOPE, ikke globalt. Et scope er kombinasjonen
-- (routing bucket, settet med jobber mottakeren far se). Det er det som sikrer at
-- antallet i "S-32 * 3" aldri lekker enheter mottakeren ikke har lov til a se: en
-- mottaker som ikke ser mechanic, teller heller ikke mechanic-en i bilen.
--
-- I dagens oppsett ser politi og helse hverandre, sa alle havner i samme scope og
-- det koster ingenting. Modellen kommer forst til nytte nar en jobb med asymmetrisk
-- synlighet legges til.
--
-- Alle arbeidstabeller gjenbrukes mellom tikk. Ved 750 ms og 40 enheter ville en
-- naiv implementasjon ellers kastet et par hundre korte tabeller i sekundet til
-- soppelsamleren, helt unodvendig.

Units = {}

local EVENT = 'shift_dutygps:sync'

---@type table<string, table>
local scopeState = {}

---@type table<number, string>
local playerScope = {}

local visibilityCache = {}

-- Pakker payloaden en gang per scope i stedet for en gang per mottaker.
local canPackOnce = type(msgpack) == 'table'
    and type(msgpack.pack_args) == 'function'
    and type(TriggerClientEventInternal) == 'function'

local function send(targets, count, data)
    if count == 0 then return end

    if canPackOnce then
        local payload = msgpack.pack_args(data)
        local length = #payload

        for i = 1, count do
            ---@diagnostic disable-next-line: param-type-mismatch
            TriggerClientEventInternal(EVENT, targets[i], payload, length)
        end
    else
        for i = 1, count do
            TriggerClientEvent(EVENT, targets[i], data)
        end
    end
end

-- Kanonisk nokkel for jobbene en mottaker far se, slik at to mottakere med samme
-- synlighet deler scope og dermed samme ferdigpakkede payload.
local function visibilityFor(job)
    local cached = visibilityCache[job]
    if cached then return cached end

    local vis = Config.Visibility[job] or {}
    local list = {}

    for visibleJob, enabled in pairs(vis) do
        if enabled then list[#list + 1] = visibleJob end
    end

    table.sort(list)

    cached = { key = table.concat(list, ','), vis = vis }
    visibilityCache[job] = cached

    return cached
end

-- Eier av en gruppe: sjaforen vinner alltid. Finnes ingen GPS-aktiv sjafor, beholdes
-- forrige eier sa lenge han fortsatt sitter i bilen - det er det som hindrer at
-- navnet flimrer nar folk setter seg inn og ut. Forst nar forrige eier er borte
-- velges laveste setenummer, med server-ID som deterministisk tiebreak.
local function pickOwner(occupants, count, previousOwner)
    local driver, previous, lowest

    for i = 1, count do
        local unit = occupants[i]

        if unit.seat == -1 and not driver then
            driver = unit
        end

        if previousOwner and unit.src == previousOwner then
            previous = unit
        end

        if not lowest or unit.seat < lowest.seat
            or (unit.seat == lowest.seat and unit.src < lowest.src) then
            lowest = unit
        end
    end

    return driver or previous or lowest
end

local function newScopeState()
    return {
        meta = {},       -- [id] = { n, c, k }, gjenbrukes og muteres i stedet for a bygges pa nytt
        owners = {},     -- [vehNet] = src, grunnlaget for stabil eier
        positions = {},  -- flat array, gjenbrukes
        seen = {},       -- [id] = true for denne tick-en, gjenbrukes
        solos = {},
        groups = {},
        groupCount = {}
    }
end

---Bygger og sender GPS-state til alle mottakere.
---@param active table<number, table> validerte GPS-aktive enheter, nokkel = server-ID
---@param recipients { src: number, job: string, bucket: number }[]
function Units.sync(active, recipients)
    local scopes = {}
    local stillRecipient = {}

    for i = 1, #recipients do
        local recipient = recipients[i]
        local visibility = visibilityFor(recipient.job)
        local bucket = Config.RespectRoutingBuckets and recipient.bucket or 0
        local scopeKey = ('%d#%s'):format(bucket, visibility.key)
        local scope = scopes[scopeKey]

        if not scope then
            scope = {
                bucket = bucket,
                vis = visibility.vis,
                fresh = {},
                freshCount = 0,
                normal = {},
                normalCount = 0
            }
            scopes[scopeKey] = scope
        end

        stillRecipient[recipient.src] = true

        -- Bytter en mottaker scope (bucket- eller jobbendring) ma han tommes helt,
        -- ellers blir enheter fra det gamle scopet liggende igjen pa kartet.
        if playerScope[recipient.src] ~= scopeKey then
            playerScope[recipient.src] = scopeKey
            scope.freshCount = scope.freshCount + 1
            scope.fresh[scope.freshCount] = recipient.src
        else
            scope.normalCount = scope.normalCount + 1
            scope.normal[scope.normalCount] = recipient.src
        end
    end

    -- Slutter noen a vaere mottaker - de slar av GPS-en, gar av vakt eller mister
    -- itemet - ma klienten faa beskjed om a tomme kartet. Uten dette ville blipsene
    -- blitt liggende helt til klientens RemoveTimeout slo inn, altsa i ti sekunder
    -- etter at du selv slo av GPS-en.
    for src in pairs(playerScope) do
        if not stillRecipient[src] then
            playerScope[src] = nil
            TriggerClientEvent('shift_dutygps:clear', src)
        end
    end

    for scopeKey, scope in pairs(scopes) do
        local state = scopeState[scopeKey]

        if not state then
            state = newScopeState()
            scopeState[scopeKey] = state
        end

        local solos, groups, groupCount = state.solos, state.groups, state.groupCount
        local soloCount = 0

        for vehNet in pairs(groups) do
            groupCount[vehNet] = nil
            groups[vehNet] = nil
        end

        for _, unit in pairs(active) do
            local visible = scope.vis[unit.job]
                and (not Config.RespectRoutingBuckets or unit.bucket == scope.bucket)

            if visible then
                if Config.GroupVehicles and unit.vehNet then
                    local group = groups[unit.vehNet]

                    if not group then
                        group = {}
                        groups[unit.vehNet] = group
                        groupCount[unit.vehNet] = 0
                    end

                    local count = groupCount[unit.vehNet] + 1
                    groupCount[unit.vehNet] = count
                    group[count] = unit
                else
                    soloCount = soloCount + 1
                    solos[soloCount] = unit
                end
            end
        end

        local meta, seen, positions = state.meta, state.seen, state.positions
        local changedMeta, removed
        local index = 0

        for id in pairs(seen) do seen[id] = nil end

        -- Skriver posisjon og oppdaterer metadata i samme gjennomgang, slik at vi
        -- aldri bygger en mellomliggende tabell med en oppforing per enhet.
        local function emit(id, name, colour, count, x, y, heading)
            positions[index + 1] = id
            positions[index + 2] = x
            positions[index + 3] = y
            positions[index + 4] = heading
            index = index + 4

            seen[id] = true

            local previous = meta[id]

            if not previous then
                meta[id] = { n = name, c = colour, k = count }
                changedMeta = changedMeta or {}
                changedMeta[id] = { name, colour, count }

                if Config.Debug then
                    print(('[shift_dutygps] ny enhet %s "%s" i %s'):format(id, name, scopeKey))
                end
            elseif previous.n ~= name or previous.c ~= colour or previous.k ~= count then
                previous.n, previous.c, previous.k = name, colour, count
                changedMeta = changedMeta or {}
                changedMeta[id] = { name, colour, count }
            end
        end

        for i = 1, soloCount do
            local unit = solos[i]
            emit('p' .. unit.src, unit.callsign, unit.colour, 1, unit.x, unit.y, unit.h)
        end

        local owners = state.owners

        for vehNet, occupants in pairs(groups) do
            local count = groupCount[vehNet]
            local previousOwner = owners[vehNet]
            local owner = pickOwner(occupants, count, previousOwner)

            if Config.Debug and previousOwner and previousOwner ~= owner.src then
                print(('[shift_dutygps] eierbytte i kjoretoy %s (%s): %s -> %s')
                    :format(vehNet, scopeKey, previousOwner, owner.src))
            end

            owners[vehNet] = owner.src

            emit('v' .. vehNet,
                count > 1 and Config.GroupNameFormat:format(owner.callsign, count) or owner.callsign,
                owner.colour,
                count,
                -- Gruppeposisjon leses fra kjoretoyet, ikke fra en tilfeldig ped.
                owner.vx, owner.vy, owner.vh)
        end

        -- Nuller halen slik at gamle verdier fra et storre tick ikke blir sendt med.
        for i = index + 1, #positions do
            positions[i] = nil
        end

        for id in pairs(meta) do
            if not seen[id] then
                removed = removed or {}
                removed[#removed + 1] = id
                meta[id] = nil

                if Config.Debug then
                    print(('[shift_dutygps] fjernet enhet %s i %s'):format(id, scopeKey))
                end
            end
        end

        -- Eiere for kjoretoy som ikke lenger har synlige passasjerer skal ikke
        -- henge igjen og pavirke en framtidig gruppe i samme kjoretoy.
        for vehNet in pairs(owners) do
            if not groups[vehNet] then owners[vehNet] = nil end
        end

        send(scope.normal, scope.normalCount, { m = changedMeta, p = positions, r = removed })

        if scope.freshCount > 0 then
            local fullMeta = {}

            for id, entry in pairs(meta) do
                fullMeta[id] = { entry.n, entry.c, entry.k }
            end

            send(scope.fresh, scope.freshCount, { f = true, m = fullMeta, p = positions })
        end
    end

    -- Scopes uten mottakere skal ikke ligge igjen og holde pa gammel eier-state.
    for scopeKey in pairs(scopeState) do
        if not scopes[scopeKey] then scopeState[scopeKey] = nil end
    end
end

---Glemmer en spiller, slik at han far full resync neste gang han blir mottaker.
---Tommer ogsa kartet hans: ved karakterbytte beholder klienten ellers blipsene fra
---den forrige karakteren, siden synk-loopen ikke lenger ser ham som mottaker.
function Units.forget(src)
    if playerScope[src] == nil then return end

    playerScope[src] = nil

    TriggerClientEvent('shift_dutygps:clear', src)
end

---Tommer all scope-state (ressursstopp).
function Units.reset()
    scopeState = {}
    playerScope = {}
end

---Brukes av debug-kommandoen.
function Units.inspect()
    return scopeState, playerScope
end
