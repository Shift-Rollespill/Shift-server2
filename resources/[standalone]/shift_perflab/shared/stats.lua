-- Ren statistikk for perflab. Ingen FiveM-kall, så den kan testes med vanlig Lua
-- (tests/stats_test.lua). Lastes som shared_script og som modul i testene.
local Stats = {}

local function sorted(list)
    local copy = {}
    for i = 1, #list do copy[i] = list[i] end
    table.sort(copy)
    return copy
end

-- Persentil med lineær interpolasjon (p fra 0 til 1). nil for tom liste.
function Stats.percentile(list, p)
    local n = #list
    if n == 0 then return nil end
    local s = sorted(list)
    if n == 1 then return s[1] end
    local pos = 1 + (n - 1) * p
    local lo = math.floor(pos)
    local hi = math.min(lo + 1, n)
    return s[lo] + (s[hi] - s[lo]) * (pos - lo)
end

function Stats.median(list) return Stats.percentile(list, 0.5) end

function Stats.mean(list)
    local n = #list
    if n == 0 then return nil end
    local sum = 0
    for i = 1, n do sum = sum + list[i] end
    return sum / n
end

-- Oppsummering av én prøve med bildetider i ms.
function Stats.summarize(frameMs)
    return {
        frames = #frameMs,
        median = Stats.median(frameMs),
        p99 = Stats.percentile(frameMs, 0.99),
        mean = Stats.mean(frameMs),
    }
end

-- Deterministisk PRNG (mulberry32), så samme data alltid gir samme intervall.
local function rng(seed)
    local state = seed & 0xFFFFFFFF
    return function()
        state = (state + 0x6D2B79F5) & 0xFFFFFFFF
        local t = state
        t = ((t ~ (t >> 15)) * (t | 1)) & 0xFFFFFFFF
        t = (t ~ (t + (((t ~ (t >> 7)) * (t | 61)) & 0xFFFFFFFF))) & 0xFFFFFFFF
        return ((t ~ (t >> 14)) & 0xFFFFFFFF) / 4294967296
    end
end
Stats.rng = rng

-- Bootstrap-intervall for forskjellen i snitt (b - a). Returnerer diff, lav, høy.
function Stats.bootstrapDiff(a, b, iterations, seed, level)
    local na, nb = #a, #b
    if na == 0 or nb == 0 then return nil end
    iterations = iterations or 2000
    level = level or 0.95
    local rand = rng(seed or 12345)
    local diffs = {}
    for i = 1, iterations do
        local sa, sb = 0, 0
        for _ = 1, na do sa = sa + a[math.floor(rand() * na) + 1] end
        for _ = 1, nb do sb = sb + b[math.floor(rand() * nb) + 1] end
        diffs[i] = sb / nb - sa / na
    end
    local alpha = (1 - level) / 2
    return Stats.mean(b) - Stats.mean(a), Stats.percentile(diffs, alpha), Stats.percentile(diffs, 1 - alpha)
end

-- 97,5 %-kvantil i t-fordelingen (tosidig 95 %) for df = 1..30.
local T975 = { 12.706, 4.303, 3.182, 2.776, 2.571, 2.447, 2.365, 2.306, 2.262, 2.228,
    2.201, 2.179, 2.160, 2.145, 2.131, 2.120, 2.110, 2.101, 2.093, 2.086,
    2.080, 2.074, 2.069, 2.064, 2.060, 2.056, 2.052, 2.048, 2.045, 2.042 }

local function tCritical(df)
    if df >= 30 then return 2.042 + (1.96 - 2.042) * math.min(1, (df - 30) / 90) end
    if df <= 1 then return T975[1] end
    local lo = math.floor(df)
    return T975[lo] + (T975[lo + 1] - T975[lo]) * (df - lo)
end
Stats.tCritical = tCritical

local function variance(list, m)
    local sum = 0
    for i = 1, #list do sum = sum + (list[i] - m) ^ 2 end
    return sum / (#list - 1)
end

-- Welch 95 %-intervall for forskjellen i snitt (b - a). Riktig kalibrert for få
-- målinger per arm (bootstrap ga ~12 % falske treff ved N = 5). Krever minst 2 per arm.
function Stats.welchDiff(a, b)
    local na, nb = #a, #b
    if na < 2 or nb < 2 then return nil end
    local ma, mb = Stats.mean(a), Stats.mean(b)
    local qa, qb = variance(a, ma) / na, variance(b, mb) / nb
    local se = math.sqrt(qa + qb)
    local diff = mb - ma
    if se == 0 then return diff, diff, diff, na + nb - 2 end
    local df = (qa + qb) ^ 2 / ((qa ^ 2) / (na - 1) + (qb ^ 2) / (nb - 1))
    local half = tCritical(df) * se
    return diff, diff - half, diff + half, df
end

-- Dom for en A/B-forskjell. rel = forskjell som andel av A (f.eks. -0.2 = 20 % lavere).
--   sikker          intervallet krysser ikke null, og begge armer har minst minN målinger
--   usikker         for få målinger, eller intervallet krysser null men forskjellen er > minEffect
--   ingen forskjell ellers
function Stats.verdict(nA, nB, low, high, rel, minN, minEffect)
    minN = minN or 3
    minEffect = minEffect or 0.05
    if nA < minN or nB < minN then return 'usikker' end
    if low and high and (low > 0 or high < 0) then return 'sikker' end
    if rel and math.abs(rel) > minEffect then return 'usikker' end
    return 'ingen forskjell'
end

-- Kontrollsted: en runde er gyldig når kontrollens median ligger innenfor
-- tolerance (andel) av referansen (median av alle kontrollmålinger i økta).
function Stats.controlValid(controlMs, referenceMs, tolerance)
    if not controlMs or not referenceMs or referenceMs <= 0 then return false end
    return math.abs(controlMs - referenceMs) / referenceMs <= (tolerance or 0.10)
end

return Stats
