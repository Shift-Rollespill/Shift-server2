-- Kjør fra ressursmappen: lua tests/stats_test.lua
package.path = './shared/?.lua;' .. package.path
local Stats = require('stats')

local failures = 0
local function check(name, cond, detail)
    if cond then
        print('OK    ' .. name)
    else
        failures = failures + 1
        print('FEIL  ' .. name .. (detail and ('  (' .. detail .. ')') or ''))
    end
end
local function near(a, b, eps) return a and b and math.abs(a - b) <= (eps or 1e-9) end

-- persentil / median
check('median oddetall', Stats.median({ 5, 1, 3 }) == 3)
check('median partall interpoleres', near(Stats.median({ 1, 2, 3, 4 }), 2.5))
check('p99 av 1..100', near(Stats.percentile((function() local t = {} for i = 1, 100 do t[i] = i end return t end)(), 0.99), 99.01))
check('tom liste gir nil', Stats.median({}) == nil and Stats.mean({}) == nil)
check('én verdi', Stats.percentile({ 7 }, 0.99) == 7)
local input = { 3, 1, 2 }
Stats.median(input)
check('input sorteres ikke på stedet', input[1] == 3 and input[2] == 1)

-- summarize
local s = Stats.summarize({ 10, 10, 10, 50 })
check('summarize frames', s.frames == 4)
check('summarize median', near(s.median, 10))
check('summarize mean', near(s.mean, 20))

-- PRNG er deterministisk og i [0,1)
local r1, r2 = Stats.rng(42), Stats.rng(42)
local same, inRange = true, true
for _ = 1, 1000 do
    local a, b = r1(), r2()
    if a ~= b then same = false end
    if a < 0 or a >= 1 then inRange = false end
end
check('rng deterministisk', same)
check('rng i [0,1)', inRange)

-- bootstrap: tydelig forskjell -> intervall uten null
local a, b = {}, {}
local rand = Stats.rng(7)
for i = 1, 8 do a[i] = 16 + rand() * 0.6; b[i] = 12 + rand() * 0.6 end
local diff, lo, hi = Stats.bootstrapDiff(a, b, 2000, 1)
check('bootstrap diff ca -4', near(diff, -4, 0.5), ('diff=%.2f'):format(diff))
check('bootstrap intervall under null', hi < 0, ('[%.2f, %.2f]'):format(lo, hi))
check('dom sikker', Stats.verdict(#a, #b, lo, hi, diff / Stats.mean(a)) == 'sikker')

-- Welch mot kjente verdier: a = {1,2,3}, b = {4,5,6}: diff 3, se = sqrt(1/3+1/3),
-- df = 4, t = 2.776 -> halvbredde 2.2666.
local wd, wl, wh, wdf = Stats.welchDiff({ 1, 2, 3 }, { 4, 5, 6 })
check('welch diff', near(wd, 3))
check('welch df', near(wdf, 4))
check('welch intervall', near(wl, 3 - 2.776 * math.sqrt(2 / 3), 1e-6) and near(wh, 3 + 2.776 * math.sqrt(2 / 3), 1e-6),
    ('[%.4f, %.4f]'):format(wl, wh))
check('welch krever 2 per arm', Stats.welchDiff({ 1 }, { 2, 3 }) == nil)
check('t-kvantil df=5', near(Stats.tCritical(5), 2.571))

-- Kalibrering: to armer fra SAMME fordeling (N = 5 per arm, som i perflab) skal gi
-- "sikker" i ca. 5 % av tilfellene (95 %-intervall). Over 2000 forsøk: 3-7 %.
local falsePositives, trials = 0, 2000
for _ = 1, trials do
    local c, d = {}, {}
    for i = 1, 5 do c[i] = 10 + rand(); d[i] = 10 + rand() end
    local diff2, lo2, hi2 = Stats.welchDiff(c, d)
    if Stats.verdict(#c, #d, lo2, hi2, diff2 / Stats.mean(c)) == 'sikker' then falsePositives = falsePositives + 1 end
end
check('falske "sikker" ved lik fordeling 3-7 %', falsePositives / trials >= 0.03 and falsePositives / trials <= 0.07,
    ('%.1f %%'):format(falsePositives / trials * 100))
print(('      (falske treff: %.1f %%)'):format(falsePositives / trials * 100))

-- Styrke: 1 ms forskjell på ~10 ms med spredning ±0,5 ms skal oppdages i minst
-- 90 % av tilfellene ved N = 5 (krav i planen).
local detected = 0
for _ = 1, trials do
    local c, d = {}, {}
    for i = 1, 5 do c[i] = 10 + (rand() - 0.5); d[i] = 11 + (rand() - 0.5) end
    local diff2, lo2, hi2 = Stats.welchDiff(c, d)
    if Stats.verdict(#c, #d, lo2, hi2, diff2 / Stats.mean(c)) == 'sikker' then detected = detected + 1 end
end
check('1 ms forskjell oppdages >= 90 %', detected / trials >= 0.90, ('%.1f %%'):format(detected / trials * 100))
print(('      (styrke: %.1f %%)'):format(detected / trials * 100))

-- for få målinger
check('dom usikker ved n<3', Stats.verdict(2, 5, -5, -4, -0.3) == 'usikker')
-- krysser null men stor effekt
check('dom usikker ved stor effekt over null', Stats.verdict(5, 5, -3, 1, -0.12) == 'usikker')

-- bootstrap samme frø gir samme svar
local _, l3, h3 = Stats.bootstrapDiff(a, b, 500, 99)
local _, l4, h4 = Stats.bootstrapDiff(a, b, 500, 99)
check('bootstrap reproduserbar', l3 == l4 and h3 == h4)

-- kontrollsted
check('kontroll innenfor 10 %', Stats.controlValid(9.8, 9.4))
check('kontroll utenfor 10 %', not Stats.controlValid(11, 9.4))
check('kontroll mangler', not Stats.controlValid(nil, 9.4))

print(failures == 0 and 'ALLE TESTER OK' or (failures .. ' FEIL'))
os.exit(failures == 0 and 0 or 1)
