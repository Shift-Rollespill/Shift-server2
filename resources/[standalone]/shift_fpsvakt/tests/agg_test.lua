-- Kjør fra ressursmappen: lua tests/agg_test.lua
package.path = './shared/?.lua;' .. package.path
local Agg = require('agg')

local failures = 0
local function check(name, cond, detail)
    if cond then print('OK    ' .. name) else failures = failures + 1; print('FEIL  ' .. name .. (detail and ('  (' .. detail .. ')') or '')) end
end

local function batch(opts)
    return {
        hist = opts.hist or { 0, 0, 0, 0, 0, 30, 270 },
        total = opts.total or { n = 300, sum = 300 * 62, low = 0, drop = 10 },
        cells = opts.cells or { ['1:-4'] = { n = 200, sum = 200 * 50, low = 20, drop = 40, zone = 'Mission Row' },
                                ['-3:26'] = { n = 100, sum = 100 * 90, low = 0, drop = 0, zone = 'Paleto Bay' } },
        situations = opts.situations or { fots = { n = 300, sum = 300 * 62, low = 0, drop = 10 }, spawn = { n = 90, sum = 90 * 30, low = 50, drop = 60 } },
        interiors = opts.interiors or { ['123456'] = { n = 120, sum = 120 * 40, low = 30, drop = 50, x = 440, y = -980 } },
        drops = opts.drops or { { fps = 20, base = 70, secs = 4, x = 440, y = -980, zone = 'Mission Row', veh = false, interior = '123456', reqs = 40, spawn = 30, players = 3 } },
        res = '2560x1440',
    }
end

local p = Agg.newPeriod(1000)
check('merge godtar gyldig sammendrag', Agg.merge(p, batch({}), 1, 1300))
Agg.merge(p, batch({}), 2, 1600)
Agg.merge(p, batch({}), 1, 1900) -- samme spiller igjen
check('teller ulike spillere', p.playerCount == 2, tostring(p.playerCount))
check('summerer total', p.total.n == 900)
check('celle summert', p.cells['1:-4'].n == 600 and p.cells['1:-4'].drop == 120)
check('situasjon summert', p.situations.spawn.n == 270)
check('interiør med posisjon', p.interiors['123456'].x == 440)
check('drops lagret', #p.drops == 3)
check('histogram-median', Agg.histPercentile(p.hist, 0.5) == 65, tostring(Agg.histPercentile(p.hist, 0.5)))

-- Søppel og angrep skal ikke krasje eller blåse opp tall.
local evil = {
    hist = { 1e9, 'x' }, total = { n = 1e9, sum = -5, low = 1e9, drop = 'a' },
    cells = { ['DROP TABLE'] = { n = 10 }, ['5:5'] = { n = 1e9, sum = 1e12, low = 1e9, drop = 1e9 } },
    situations = { ukjent = { n = 10 }, fots = 'tull' }, interiors = 'nei',
    drops = { { fps = 'x' }, 'y', { fps = 1, base = 1e9, zone = string.rep('a', 500) } }, res = '"><script>',
}
local before = p.total.n
check('merge overlever søppel', Agg.merge(p, evil, 3, 2000))
check('teller klemt til 330 s', p.total.n - before == 330, tostring(p.total.n - before))
check('ugyldig cellenøkkel avvist', p.cells['DROP TABLE'] == nil)
check('celle klemt', p.cells['5:5'].n == 330 and p.cells['5:5'].low <= 330)
check('ukjent situasjon avvist', p.situations.ukjent == nil)
check('sonenavn kuttet', #p.drops[#p.drops].zone <= 40)
check('ugyldig oppløsning avvist', p.resolutions['"><script>'] == nil)
check('ikke-tabell avvist', Agg.merge(p, 'tull', 4, 2100) == false)

-- Grenser for minne.
local q = Agg.newPeriod(0)
for i = 1, 40 do
    local cells = {}
    for j = 1, 100 do cells[('%d:%d'):format(i, j)] = { n = 10, sum = 600 } end
    Agg.merge(q, { cells = cells }, i, i)
end
check('maks antall celler holdes', q.cellCount == Agg.MAX_CELLS, tostring(q.cellCount))
for i = 1, 60 do Agg.merge(q, { drops = { { fps = i, base = 100 }, { fps = i, base = 100 }, { fps = i, base = 100 },
    { fps = i, base = 100 }, { fps = i, base = 100 }, { fps = i, base = 100 }, { fps = i, base = 100 }, { fps = i, base = 100 } } }, 1, 1) end
check('maks antall drops holdes', #q.drops <= Agg.MAX_DROPS, tostring(#q.drops))
check('beholder de verste dropsene', q.drops[1].fps == 1)

-- Rapport
local text = Agg.report(p, { minSecs = 100, formatTime = function(t) return 't' .. t end })
check('rapport har overskrift', text:find('# FPS-vakt: periode t1000', 1, true) ~= nil)
check('rapport har spawn-situasjon', text:find('Første 90 s etter spawn', 1, true) ~= nil)
check('rapport har Mission Row', text:find('Mission Row', 1, true) ~= nil)
check('rapport har interiør', text:find('123456', 1, true) ~= nil)
-- Mission Row (fall 20 %) skal stå over Paleto (0 %).
check('verste sted først', (text:find('| Mission Row |', 1, true) or 1e9) < (text:find('| Paleto Bay |', 1, true) or 0))
check('tom periode gir egen tekst', Agg.report(Agg.newPeriod(0)):find('Ingen data', 1, true) ~= nil)

print(failures == 0 and 'ALLE TESTER OK' or (failures .. ' FEIL'))
os.exit(failures == 0 and 0 or 1)
