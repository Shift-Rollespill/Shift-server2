-- Samling og rapport for shift_fpsvakt. Ren Lua (ingen FiveM-kall), testes med
-- tests/agg_test.lua. Klienten sender et sammendrag hvert 5. minutt; serveren slår
-- dem sammen til en periode (fra restart til restart) og skriver rapporten.
local Agg = {}

Agg.BUCKET = 10            -- FPS-histogram i trinn på 10 (0-9, 10-19, ... 150+)
Agg.MAX_BUCKET = 15
Agg.MAX_CELLS = 3000
Agg.MAX_DROPS = 400
Agg.MAX_INTERIORS = 500

-- Ett «stat»-felt: sekunder, sum FPS, sekunder under 30, sekunder med fall
-- (under 60 % av spillerens egen normale FPS).
local function newStat() return { n = 0, sum = 0, low = 0, drop = 0 } end
Agg.newStat = newStat

local function addStat(into, s)
    into.n = into.n + (s.n or 0)
    into.sum = into.sum + (s.sum or 0)
    into.low = into.low + (s.low or 0)
    into.drop = into.drop + (s.drop or 0)
end

function Agg.newPeriod(startTime)
    return {
        start = startTime, last = startTime, players = {}, playerCount = 0, batches = 0,
        hist = {}, total = newStat(), cells = {}, cellCount = 0, situations = {},
        interiors = {}, interiorCount = 0, drops = {}, resolutions = {},
    }
end

-- Rensing av klientdata: bare tall/strenger med rimelige grenser. Et sammendrag
-- dekker maks 5 minutter, så ingen teller kan være over 330 sekunder.
local LIMIT = 330
local function num(v, lo, hi)
    v = tonumber(v)
    if not v or v ~= v then return nil end
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end

local function cleanStat(s)
    if type(s) ~= 'table' then return nil end
    local n = num(s.n, 0, LIMIT)
    if not n or n == 0 then return nil end
    return {
        n = n, sum = num(s.sum, 0, n * 1000) or 0,
        low = num(s.low, 0, n) or 0, drop = num(s.drop, 0, n) or 0,
    }
end

local function str(v, max)
    if type(v) ~= 'string' then return nil end
    return v:sub(1, max or 32)
end

-- Slår et sammendrag fra én spiller inn i perioden. playerKey er bare til telling
-- av ulike spillere (serverens spiller-id i økta, ingen navn eller identifikatorer).
function Agg.merge(period, batch, playerKey, now)
    if type(batch) ~= 'table' then return false end
    period.batches = period.batches + 1
    period.last = now or period.last
    if playerKey and not period.players[playerKey] then
        period.players[playerKey] = true
        period.playerCount = period.playerCount + 1
    end

    if type(batch.hist) == 'table' then
        for i = 0, Agg.MAX_BUCKET do
            local c = num(batch.hist[i + 1], 0, LIMIT)
            if c and c > 0 then period.hist[i + 1] = (period.hist[i + 1] or 0) + c end
        end
    end
    local total = cleanStat(batch.total)
    if total then addStat(period.total, total) end

    if type(batch.cells) == 'table' then
        local seen = 0
        for key, s in pairs(batch.cells) do
            seen = seen + 1
            if seen > 200 then break end
            local k = str(key, 16)
            local clean = cleanStat(s)
            if k and k:match('^%-?%d+:%-?%d+$') and clean then
                local cell = period.cells[k]
                if not cell then
                    if period.cellCount >= Agg.MAX_CELLS then goto continue end
                    cell = newStat(); cell.zone = str(s.zone, 40)
                    period.cells[k] = cell
                    period.cellCount = period.cellCount + 1
                end
                addStat(cell, clean)
                cell.zone = cell.zone or str(s.zone, 40)
            end
            ::continue::
        end
    end

    if type(batch.situations) == 'table' then
        for key, s in pairs(batch.situations) do
            local k, clean = str(key, 24), cleanStat(s)
            if k and clean and Agg.SITUATIONS[k] then
                period.situations[k] = period.situations[k] or newStat()
                addStat(period.situations[k], clean)
            end
        end
    end

    if type(batch.interiors) == 'table' then
        local seen = 0
        for key, s in pairs(batch.interiors) do
            seen = seen + 1
            if seen > 50 then break end
            local k, clean = str(tostring(key), 16), cleanStat(s)
            if k and clean then
                local it = period.interiors[k]
                if not it then
                    if period.interiorCount >= Agg.MAX_INTERIORS then goto next end
                    it = newStat(); it.x = num(s.x, -10000, 10000); it.y = num(s.y, -10000, 10000)
                    period.interiors[k] = it
                    period.interiorCount = period.interiorCount + 1
                end
                addStat(it, clean)
            end
            ::next::
        end
    end

    if type(batch.drops) == 'table' then
        for i = 1, math.min(#batch.drops, 10) do
            local d = batch.drops[i]
            if type(d) == 'table' and tonumber(d.fps) then
                period.drops[#period.drops + 1] = {
                    fps = num(d.fps, 0, 1000), base = num(d.base, 0, 1000), secs = num(d.secs, 1, 60),
                    x = num(d.x, -10000, 10000), y = num(d.y, -10000, 10000), zone = str(d.zone, 40),
                    veh = d.veh == true, speed = num(d.speed, 0, 500), interior = str(tostring(d.interior or ''), 16),
                    reqs = num(d.reqs, 0, 10000), phone = d.phone == true, inv = d.inv == true,
                    spawn = num(d.spawn, 0, 1e7), players = num(d.players, 0, 1024),
                }
            end
        end
        -- Behold de verste (lavest FPS i forhold til normalen).
        if #period.drops > Agg.MAX_DROPS then
            table.sort(period.drops, function(a, b) return (a.fps / math.max(a.base or 1, 1)) < (b.fps / math.max(b.base or 1, 1)) end)
            for i = #period.drops, Agg.MAX_DROPS + 1, -1 do period.drops[i] = nil end
        end
    end

    local res = str(batch.res, 12)
    if res and res:match('^%d+x%d+$') then period.resolutions[res] = (period.resolutions[res] or 0) + 1 end
    return true
end

-- Situasjoner klienten teller (samme nøkler som i client.lua).
Agg.SITUATIONS = {
    fots = 'Til fots', bil = 'I kjøretøy', fart = 'I kjøretøy over 80 km/t', interior = 'Inne i et interiør/MLO',
    telefon = 'Telefon åpen', inventar = 'Inventar åpent', spawn = 'Første 90 s etter spawn',
    stromming = 'Strømmekø over 10 forespørsler', folk = 'Over 15 spillere innen 150 m',
}

-- Rapport -----------------------------------------------------------------------------

local function avg(s) return s.n > 0 and s.sum / s.n or 0 end
local function pct(part, whole) return whole > 0 and part / whole * 100 or 0 end

function Agg.histPercentile(hist, p)
    local total = 0
    for i = 1, Agg.MAX_BUCKET + 1 do total = total + (hist[i] or 0) end
    if total == 0 then return nil end
    local target, acc = total * p, 0
    for i = 1, Agg.MAX_BUCKET + 1 do
        acc = acc + (hist[i] or 0)
        if acc >= target then return (i - 1) * Agg.BUCKET + Agg.BUCKET / 2 end
    end
end

local function cellCenter(key)
    local cx, cy = key:match('^(%-?%d+):(%-?%d+)$')
    return (tonumber(cx) + 0.5) * 200, (tonumber(cy) + 0.5) * 200
end

-- minSecs: steder/interiører med mindre spilletid enn dette tas ikke med (for lite data).
function Agg.report(period, opts)
    opts = opts or {}
    local minSecs = opts.minSecs or 300
    local fmtTime = opts.formatTime or function(t) return tostring(t) end
    local t = period.total
    local out = {}
    local function line(s) out[#out + 1] = s or '' end

    line(('# FPS-vakt: periode %s – %s'):format(fmtTime(period.start), fmtTime(period.last)))
    line('')
    line(('%d spillere, %.1f timer spilletid målt, %d sammendrag.'):format(period.playerCount, t.n / 3600, period.batches))
    if t.n == 0 then
        line('Ingen data i perioden.')
        return table.concat(out, '\n') .. '\n'
    end
    line(('Snitt-FPS %.0f, median ca. %s FPS. Tid under 30 FPS: %.1f %%. Tid med fall (under 60 %% av spillerens egen normal): %.1f %%.')
        :format(avg(t), tostring(Agg.histPercentile(period.hist, 0.5) or '–'), pct(t.low, t.n), pct(t.drop, t.n)))
    line('')
    line('«Fall» måles mot hver spillers egen normale FPS, så svake PC-er ikke dominerer. Høyere fall-andel enn snittet = stedet/situasjonen koster mer.')
    line('')

    line('## Situasjoner')
    line('| Situasjon | Spilletid | Snitt-FPS | Under 30 | Fall |')
    line('|---|---:|---:|---:|---:|')
    local sits = {}
    for k, s in pairs(period.situations) do sits[#sits + 1] = { k = k, s = s } end
    table.sort(sits, function(a, b) return pct(a.s.drop, a.s.n) > pct(b.s.drop, b.s.n) end)
    for _, e in ipairs(sits) do
        line(('| %s | %.1f t | %.0f | %.1f %% | %.1f %% |'):format(Agg.SITUATIONS[e.k] or e.k, e.s.n / 3600, avg(e.s), pct(e.s.low, e.s.n), pct(e.s.drop, e.s.n)))
    end
    line('')

    line(('## Steder med mest fall (rute på 200 × 200 m, minst %d s spilletid)'):format(minSecs))
    line('| Sone | Midtpunkt (x, y) | Spilletid | Snitt-FPS | Under 30 | Fall |')
    line('|---|---|---:|---:|---:|---:|')
    local cells = {}
    for k, c in pairs(period.cells) do if c.n >= minSecs then cells[#cells + 1] = { k = k, c = c } end end
    table.sort(cells, function(a, b) return pct(a.c.drop, a.c.n) > pct(b.c.drop, b.c.n) end)
    for i = 1, math.min(#cells, opts.topCells or 20) do
        local e = cells[i]
        local x, y = cellCenter(e.k)
        line(('| %s | %.0f, %.0f | %.1f t | %.0f | %.1f %% | %.1f %% |'):format(e.c.zone or '?', x, y, e.c.n / 3600, avg(e.c), pct(e.c.low, e.c.n), pct(e.c.drop, e.c.n)))
    end
    if #cells == 0 then line('| (for lite data ennå) | | | | | |') end
    line('')

    line(('## Interiører/MLO-er med mest fall (minst %d s)'):format(math.floor(minSecs / 2)))
    line('| Interiør (navnehash) | Posisjon (x, y) | Spilletid | Snitt-FPS | Fall |')
    line('|---|---|---:|---:|---:|')
    local ints = {}
    for k, s in pairs(period.interiors) do if s.n >= minSecs / 2 then ints[#ints + 1] = { k = k, s = s } end end
    table.sort(ints, function(a, b) return pct(a.s.drop, a.s.n) > pct(b.s.drop, b.s.n) end)
    for i = 1, math.min(#ints, 15) do
        local e = ints[i]
        line(('| %s | %.0f, %.0f | %.1f t | %.0f | %.1f %% |'):format(e.k, e.s.x or 0, e.s.y or 0, e.s.n / 3600, avg(e.s), pct(e.s.drop, e.s.n)))
    end
    if #ints == 0 then line('| (for lite data ennå) | | | | |') end
    line('')

    line('## Verste fall (enkelthendelser)')
    line('| FPS / normal | Varighet | Sone | x, y | Kjøretøy | Interiør | Strømmekø | Telefon/inv. | Spillere nær | Sek. etter spawn |')
    line('|---|---:|---|---|---|---|---:|---|---:|---:|')
    local drops = {}
    for i = 1, #period.drops do drops[i] = period.drops[i] end
    table.sort(drops, function(a, b) return (a.fps / math.max(a.base or 1, 1)) < (b.fps / math.max(b.base or 1, 1)) end)
    for i = 1, math.min(#drops, opts.topDrops or 25) do
        local d = drops[i]
        line(('| %.0f / %.0f | %d s | %s | %.0f, %.0f | %s | %s | %d | %s | %d | %d |'):format(
            d.fps, d.base or 0, d.secs or 0, d.zone or '?', d.x or 0, d.y or 0,
            d.veh and ('ja, ' .. math.floor(d.speed or 0) .. ' km/t') or 'nei',
            (d.interior and d.interior ~= '' and d.interior ~= '0') and d.interior or '–', d.reqs or 0,
            (d.phone and 'telefon' or '') .. (d.inv and ' inventar' or '') == '' and '–' or ((d.phone and 'telefon' or '') .. (d.inv and ' inventar' or '')),
            d.players or 0, d.spawn or 0))
    end
    line('')

    local res = {}
    for k, c in pairs(period.resolutions) do res[#res + 1] = ('%s (%d)'):format(k, c) end
    table.sort(res)
    line('Oppløsninger (antall sammendrag): ' .. (#res > 0 and table.concat(res, ', ') or '–'))
    return table.concat(out, '\n') .. '\n'
end

return Agg
