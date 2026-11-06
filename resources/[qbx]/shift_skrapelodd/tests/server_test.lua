-- Tester for shift_skrapelodd: sannsynligheter over mange trekninger, gyldige rutenett og serverflyten
-- (åpne, betale én gang, utestående gevinst ved frakobling). Kjøres fra ressursmappen:
--   lua tests/server_test.lua
local checks = 0
local function check(v, msg) checks = checks + 1; assert(v, msg) end
local function eq(a, b, msg) check(a == b, (msg or '') .. ': ' .. tostring(a) .. ' ~= ' .. tostring(b)) end

math.randomseed(1337)
dofile('server/lodd.lua')

---------------------------------------------------------------------------------------------------
-- 1) Sannsynligheter: 3 millioner trekninger mot oppgitte vekter
---------------------------------------------------------------------------------------------------
local N = 3000000
local hits, paid = {}, 0
for _ = 1, N do
    local p = Skrapelodd.roll()
    hits[p] = (hits[p] or 0) + 1
    paid = paid + p
end

local sum = 0
for _, p in ipairs(Skrapelodd.prizes) do sum = sum + p.weight end
check(sum < Skrapelodd.total, 'vektene må gi plass til «ingen gevinst»')

local function within(amount, weight)
    local pr = weight / Skrapelodd.total
    local expected = N * pr
    local sd = math.sqrt(N * pr * (1 - pr))
    local got = hits[amount] or 0
    check(math.abs(got - expected) <= 5 * sd + 1,
        ('%d kr: %d treff, forventet %.1f ± %.1f'):format(amount, got, expected, 5 * sd))
    return got, expected
end
print(('%-8s %10s %12s %10s'):format('gevinst', 'treff', 'forventet', 'odds'))
for _, p in ipairs(Skrapelodd.prizes) do
    local got, exp = within(p.amount, p.weight)
    print(('%-8d %10d %12.1f %10s'):format(p.amount, got, exp, ('1:%.0f'):format(Skrapelodd.total / p.weight)))
end
local got0, exp0 = within(0, Skrapelodd.total - sum)
print(('%-8s %10d %12.1f'):format('ingen', got0, exp0))

local winRate = (N - (hits[0] or 0)) / N
local rtp = paid / (N * Skrapelodd.price)
print(('vinnersjanse 1:%.2f, tilbakebetaling %.1f %%'):format(1 / winRate, rtp * 100))
check(winRate > 0.255 and winRate < 0.280, 'vinnersjanse ca. 1:3,7')
check(rtp > 0.40 and rtp < 0.50, 'tilbakebetaling ca. 45 %')

-- Topppremien er sjelden: eksakt forventet verdi fra vektene
eq(Skrapelodd.prizes[1].amount, 50000, 'toppgevinst')
eq(Skrapelodd.total / Skrapelodd.prizes[1].weight, 100000, 'toppgevinst 1:100 000')

---------------------------------------------------------------------------------------------------
-- 2) Rutenett: 200 000 lodd, alle gyldige og i samsvar med gevinsten
---------------------------------------------------------------------------------------------------
local valid = {}
for _, a in ipairs(Skrapelodd.amounts) do valid[a] = true end

local function counts(cells)
    local n = {}
    for _, a in ipairs(cells) do n[a] = (n[a] or 0) + 1 end
    return n
end

for _, prize in ipairs({ 0, 100, 200, 500, 1000, 5000, 10000, 50000 }) do
    for _ = 1, 5000 do
        local cells = Skrapelodd.grid(prize)
        eq(#cells, 12, 'antall ruter')
        local n = counts(cells)
        for a, c in pairs(n) do
            check(valid[a], 'ukjent beløp ' .. tostring(a))
            if a == prize then eq(c, 3, 'gevinstbeløpet skal stå nøyaktig 3 ganger')
            else check(c <= 2, ('%d står %d ganger (prize %d)'):format(a, c, prize)) end
        end
        eq(Skrapelodd.winner(cells), prize, 'rutenettet viser feil gevinst')
    end
end
for _ = 1, 150000 do
    local t = Skrapelodd.new()
    eq(Skrapelodd.winner(t.cells), t.prize, 'nytt lodd')
end

---------------------------------------------------------------------------------------------------
-- 3) Serverflyten med falske qbx_core/ox_inventory
---------------------------------------------------------------------------------------------------
local players = { [1] = { cid = 'CID1', cash = 0, items = { { slot = 3, name = 'skrapelodd', count = 2 } } } }
local notes, kvp, handlers, netHandlers, callbacks, timers = {}, {}, {}, {}, {}, {}


function GetCurrentResourceName() return 'shift_skrapelodd' end
function GetResourceKvpInt(k) return kvp[k] or 0 end
function SetResourceKvpInt(k, v) kvp[k] = v end
function DeleteResourceKvp(k) kvp[k] = nil end
function SetTimeout(_, fn) timers[#timers + 1] = fn end
function AddEventHandler(name, fn) handlers[name] = fn end
function RegisterNetEvent(name, fn) netHandlers[name] = fn end
lib = {
    math = { groupdigits = function(n) return tostring(n) end },
    callback = { register = function(name, fn) callbacks[name] = fn end },
}
local function slotOf(src, slot)
    for _, it in ipairs(players[src].items) do if it.slot == slot and it.count > 0 then return it end end
end
exports = {
    qbx_core = {
        GetPlayer = function(_, src) local p = players[src] return p and { PlayerData = { citizenid = p.cid, source = src } } end,
        AddMoney = function(_, src, kind, amount) eq(kind, 'cash', 'pengetype') players[src].cash = players[src].cash + amount return true end,
        Notify = function(_, src, text) notes[#notes + 1] = { src = src, text = text } end,
        GetPlayersData = function() return {} end,
    },
    ox_inventory = {
        GetSlot = function(_, src, slot) return slotOf(src, slot) end,
        RemoveItem = function(_, src, name, n, _, slot)
            for _, it in ipairs(players[src].items) do
                if it.name == name and (not slot or it.slot == slot) and it.count >= n then it.count = it.count - n return true end
            end
            return false
        end,
    },
}
dofile('server/main.lua')

local function open(src, slot) return callbacks['shift_skrapelodd:open'](src, slot) end
local function done(src) source = src netHandlers['shift_skrapelodd:done']() end

-- åpne -> bruker ett lodd, gir rutenett som stemmer med gevinsten
local t = open(1, 3)
check(t and #t.cells == 12, 'åpne gir rutenett')
eq(players[1].items[1].count, 1, 'ett lodd brukt')
eq(Skrapelodd.winner(t.cells), t.prize, 'klienten får samsvarende rutenett')
-- åpne igjen før lukking -> samme lodd, ingen nytt trekk
local again = open(1, 3)
eq(again.prize, t.prize, 'samme lodd ved ny åpning')
eq(players[1].items[1].count, 1, 'ikke trukket nytt lodd')
-- lukk -> betales én gang
done(1); done(1); done(1)
eq(players[1].cash, t.prize, 'utbetalt nøyaktig én gang')
eq(#notes, 1, 'én melding')

-- tvinge fram en kjent gevinst og frakoble før lukking -> utestående via KVP, betales ved innlogging
local realRoll = Skrapelodd.roll
Skrapelodd.roll = function() return 10000 end
players[1].cash = 0
open(1, 3)
eq(players[1].items[1].count, 0, 'siste lodd brukt')
source = 1 handlers['playerDropped']()
eq(players[1].cash, 0, 'ikke betalt ved frakobling')
eq(kvp['skyld:CID1'], 10000, 'gevinst lagret som utestående')
done(1)
eq(players[1].cash, 0, 'done etter frakobling betaler ikke dobbelt')
handlers['QBCore:Server:PlayerLoaded']({ PlayerData = { source = 1, citizenid = 'CID1' } })
for _, fn in ipairs(timers) do fn() end
eq(players[1].cash, 10000, 'utestående betalt ved innlogging')
eq(kvp['skyld:CID1'], nil, 'utestående slettet')
Skrapelodd.roll = realRoll

-- uten lodd -> ingenting
eq(open(1, 3), nil, 'kan ikke åpne uten lodd')
-- feil slot -> fallback til hvilket som helst lodd
players[1].items = { { slot = 7, name = 'skrapelodd', count = 1 } }
check(open(1, 2) ~= nil, 'feil slot faller tilbake til lodd i en annen slot')
eq(players[1].items[1].count, 0, 'lodd i slot 7 brukt')
-- ressursstopp betaler åpne lodd
local cash = players[1].cash
local prize = (open(1) or {}).prize -- allerede åpent lodd returneres
handlers['onResourceStop']('shift_skrapelodd')
eq(players[1].cash, cash + prize, 'ressursstopp betaler åpent lodd')

-- ---------------------------------------------------------------------------------------------------
-- Sikkerhetsrunde (A1, 2026-10-30)
-- ---------------------------------------------------------------------------------------------------
Skrapelodd.roll = function() return 5000 end
players[1].cash, players[1].cid = 0, 'CID1'
players[1].items = { { slot = 4, name = 'skrapelodd', count = 10 } }
for _, bad in ipairs({ 0 / 0, math.huge, 'x', {}, 1.5, -3, false }) do
    local t0 = open(1, bad)
    check(t0 and #t0.cells == 12, 'ugyldig slot faller tilbake til hvilket som helst lodd')
    done(1)
    eq(players[1].cash, 5000, 'betalt én gang for slot ' .. tostring(bad))
    players[1].cash = 0
end
eq(players[1].items[1].count, 3, '7 lodd brukt, ett per åpning')

-- done uten at et lodd er åpnet gir ingenting
done(1); done(1)
eq(players[1].cash, 0, 'done uten åpent lodd gir ingen penger')

-- to samtidige åpninger (RemoveItem som kaller inn igjen) trekker bare ett lodd
local realRemove = exports.ox_inventory.RemoveItem
local reentrant
exports.ox_inventory.RemoveItem = function(self, src, name, n, md, slot)
    if not reentrant then
        reentrant = true
        eq(open(src, slot), nil, 'andre åpning mens første pågår avvises')
    end
    return realRemove(self, src, name, n, md, slot)
end
local before = players[1].items[1].count
check(open(1, 4), 'første åpning lykkes')
eq(players[1].items[1].count, before - 1, 'kun ett lodd brukt')
exports.ox_inventory.RemoveItem = realRemove
done(1)
players[1].cash = 0

-- karakterbytte mens loddet er åpent: gevinsten går ikke til den nye karakteren
kvp['skyld:CID1'] = nil
open(1, 4)
players[1].cid = 'CID2'
done(1)
eq(players[1].cash, 0, 'ny karakter får ikke gevinsten')
eq(kvp['skyld:CID1'], 5000, 'gevinsten lagres på riktig karakter')
players[1].cid = 'CID1'
handlers['QBCore:Server:PlayerLoaded']({ PlayerData = { source = 1, citizenid = 'CID1' } })
for _, fn in ipairs(timers) do fn() end
eq(players[1].cash, 5000, 'og betales når riktig karakter logger inn')
players[1].cash = 0

-- AddMoney feiler: ikke tapt
local realAdd = exports.qbx_core.AddMoney
exports.qbx_core.AddMoney = function() return false end
kvp['skyld:CID1'] = nil
open(1, 4)
done(1)
eq(kvp['skyld:CID1'], 5000, 'mislykket utbetaling lagres som utestående')
handlers['QBCore:Server:PlayerLoaded']({ PlayerData = { source = 1, citizenid = 'CID1' } })
for _, fn in ipairs(timers) do fn() end
eq(kvp['skyld:CID1'], 5000, 'mislykket utbetaling ved innlogging går ikke tapt')
exports.qbx_core.AddMoney = realAdd
players[1].cash = 0

-- ingen gevinst gir ingen KVP-oppføring og ingen penger
Skrapelodd.roll = function() return 0 end
kvp['skyld:CID1'] = nil
open(1, 4); done(1)
eq(players[1].cash, 0, 'ingen gevinst: ingen penger')
eq(kvp['skyld:CID1'], nil, 'ingen gevinst: ingen utestående')

print(('OK – %d sjekker'):format(checks))
