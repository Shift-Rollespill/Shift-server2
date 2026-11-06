-- Kallesignal hentes utelukkende fra lb-tablet. Vi bygger ikke noe eget system.
--
--   1. exports['lb-tablet']:GetMDTCallsign(department, citizenid)
--   2. SQL-fallback mot lbtablet_mdt_employees (samme sporring ps-dispatch bruker)
--   3. Cache med TTL, slik at synk-tikket aldri rorer databasen
--
-- lb-tablet er escrowed og sender ingen event nar et kallesignal endres, sa periodisk
-- oppfriskning er eneste made a fange en endring gjort i MDT-en.

Callsign = {}

---@class CallsignEntry
---@field value string|nil   gyldig kallesignal, eller nil hvis spilleren ikke har et
---@field lastGood string|nil siste gyldige verdi vi har sett (brukt ved oppslagsfeil)
---@field answered boolean   har vi noen gang fatt et definitivt svar pa denne nokkelen?
---@field expires number     naar verdien ma hentes pa nytt
---@field wanted number      sist gang noen spurte etter denne nokkelen

---@type table<string, CallsignEntry>
local cache = {}

local function key(citizenid, department)
    return ('%s|%s'):format(citizenid, department)
end

-- Trimmer og forkaster plassholdere. Returnerer nil for alt som ikke er brukbart.
local function normalise(raw)
    if type(raw) ~= 'string' then
        if type(raw) == 'number' then
            raw = tostring(raw)
        else
            return nil
        end
    end

    local trimmed = raw:gsub('^%s+', ''):gsub('%s+$', '')
    if trimmed == '' then return nil end
    if Config.InvalidCallsigns[trimmed:lower()] then return nil end

    return trimmed
end

-- Returnerer verdi + om oppslaget faktisk fikk svar. nil + true betyr "spilleren har
-- ingen kallesignal", nil + false betyr "vi klarte ikke a sporre".
local function fetchFromTablet(citizenid, department)
    if GetResourceState('lb-tablet') ~= 'started' then return nil, false end

    local ok, result = pcall(function()
        return exports['lb-tablet']:GetMDTCallsign(department, citizenid)
    end)

    if not ok then return nil, false end

    return normalise(result), result ~= nil
end

local function fetchFromSql(citizenid, department)
    local ok, result = pcall(MySQL.scalar.await,
        'SELECT callsign FROM lbtablet_mdt_employees WHERE id = ? AND department = ? LIMIT 1',
        { citizenid, department })

    if not ok then return nil, false end

    return normalise(result), true
end

-- Henter pa nytt. Yielder (databasekall), sa den skal ikke kalles fra synk-tikket.
local function refresh(citizenid, department)
    local k = key(citizenid, department)
    local entry = cache[k]

    if not entry then
        entry = { wanted = GetGameTimer(), answered = false }
        cache[k] = entry
    end

    local value, answered = fetchFromTablet(citizenid, department)

    if not answered then
        value, answered = fetchFromSql(citizenid, department)
    end

    local ttl = Config.CallsignCacheTTL
    -- Litt spredning sa 40 spillere ikke utloper i samme tick.
    entry.expires = GetGameTimer() + ttl + math.random(-ttl // 10, ttl // 10)

    if answered then
        entry.value = value
        entry.answered = true
        if value then entry.lastGood = value end
    elseif Config.KeepCallsignOnLookupFailure then
        -- Hverken lb-tablet eller databasen svarte. En hikke skal ikke sla ut GPS-en
        -- for hele politiet, sa vi holder pa siste kjente verdi.
        entry.value = entry.lastGood
        if Config.Debug and entry.lastGood then
            print(('[shift_dutygps] kallesignal-oppslag feilet for %s (%s), beholder "%s"')
                :format(citizenid, department, entry.lastGood))
        end
    else
        -- Konfigurert til a stole blindt pa oppslaget: ingen verdi betyr GPS av.
        entry.value = nil
        entry.answered = true
    end

    return entry.value
end

-- Leser fra cache uten a yielde. Markerer nokkelen som onsket slik at
-- oppfrisker-traden holder den varm. Brukes i synk-tikket.
--
-- Andre returverdi skiller "spilleren har ikke kallesignal" (true) fra "vi har ikke
-- rukket a sla opp enda" (false). Uten det skillet ville en kald cache slatt av
-- GPS-en for folk som faktisk har et gyldig kallesignal.
---@return string|nil callsign
---@return boolean answered
function Callsign.peek(citizenid, department)
    if not citizenid or not department then return nil, true end

    local k = key(citizenid, department)
    local entry = cache[k]

    if not entry then
        cache[k] = { wanted = GetGameTimer(), expires = 0, answered = false }
        return nil, false
    end

    entry.wanted = GetGameTimer()

    return entry.value, entry.answered == true
end

-- Henter med garanti for ferskt svar. Yielder. Brukes ved aktivering av GPS-en.
---@return string|nil
function Callsign.get(citizenid, department)
    if not citizenid or not department then return nil end

    local entry = cache[key(citizenid, department)]

    if entry then
        entry.wanted = GetGameTimer()
        if entry.expires and GetGameTimer() < entry.expires then
            return entry.value
        end
    end

    return refresh(citizenid, department)
end

-- Fjerner alle cachede kallesignal for en karakter (jobbendring, logout).
function Callsign.forget(citizenid)
    if not citizenid then return end

    local prefix = citizenid .. '|'
    for k in pairs(cache) do
        if k:sub(1, #prefix) == prefix then cache[k] = nil end
    end
end

-- Prefiks = alt for forste bindestrek. Uten bindestrek brukes hele kallesignalet.
---@return string
function Callsign.prefix(callsign)
    if type(callsign) ~= 'string' then return '' end

    local before = callsign:match('^([^-]+)')

    return before or callsign
end

-- Fargeoppslaget gjores en gang per unike kallesignal og huskes etterpa. Uten dette
-- ville tikket kjort prefiks-parsing og et case-insensitivt sok for hver enhet,
-- 40 ganger i sekundet, pa data som nesten aldri endrer seg.
local colourMemo = {}

---@return number blipColour
function Callsign.colour(callsign)
    local memo = colourMemo[callsign]
    if memo then return memo end

    local colour = Config.DefaultColor
    local prefix = Callsign.prefix(callsign)

    if prefix ~= '' then
        local colours = Config.CallsignColors
        local direct = colours[prefix]

        if direct then
            colour = direct
        else
            -- Oppslaget skal ikke vaere case-sensitivt.
            local lower = prefix:lower()

            for configured, configuredColour in pairs(colours) do
                if tostring(configured):lower() == lower then
                    colour = configuredColour
                    break
                end
            end
        end
    end

    colourMemo[callsign] = colour

    return colour
end

-- Oppfrisker-tråd: holder cachen varm utenfor synk-tikket, slik at posisjonssynken
-- aldri blokkerer pa lb-tablet eller databasen.
--
-- VIKTIG: refresh() yielder (databasekall), og mens den yielder kan Callsign.peek
-- legge til nye nokler i cachen. A legge til felt i en tabell som er midt i en
-- pairs()-traversering er udefinert i Lua og kan gi "invalid key to 'next'". Derfor
-- plukker vi ut noklene vi skal jobbe med FORST, og traverserer aldri mens vi yielder.
CreateThread(function()
    local due = {}

    while true do
        Wait(1000)

        local now = GetGameTimer()
        local count = 0

        for k, entry in pairs(cache) do
            -- Nokler ingen har spurt etter pa et halvt minutt droppes. A nulle et
            -- eksisterende felt under traversering er trygt - det er kun innlegging
            -- av nye nokler som ikke er det.
            if now - (entry.wanted or 0) > 30000 then
                cache[k] = nil
            elseif not entry.expires or now >= entry.expires then
                count = count + 1
                due[count] = k
            end
        end

        for i = 1, count do
            local k = due[i]
            due[i] = nil

            -- Nokkelen kan ha blitt ryddet bort mens vi ventet pa et tidligere oppslag.
            if cache[k] then
                local citizenid, department = k:match('^(.-)|(.+)$')

                if citizenid and department then
                    refresh(citizenid, department)
                else
                    cache[k] = nil
                end
            end
        end
    end
end)

-- shift_radio viser kallesignal og farge i kanallistene. Leser bare fra cachen (yielder
-- aldri); en kald nokkel blir varmet av oppfrisker-traden og er klar ved neste kall.
---@return { callsign: string, colour: number }|nil
exports('getCallsignInfo', function(src)
    local player = exports.qbx_core:GetPlayer(tonumber(src) or src)
    local data = player and player.PlayerData
    local department = data and data.job and Config.MDTDepartments[data.job.name]
    if not department or not data.citizenid then return nil end

    local callsign = Callsign.peek(data.citizenid, department)
    if not callsign then return nil end

    return { callsign = callsign, colour = Callsign.colour(callsign) }
end)
