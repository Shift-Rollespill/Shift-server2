-- Kløver-loddet: trekning og rutenett. Ren logikk uten FiveM-kall, så testen kan laste den direkte.
Skrapelodd = {}

Skrapelodd.price = 100
Skrapelodd.cells = 12

-- Sjanse per million lodd. Resten (732 490) er ingen gevinst. Totalt ca. 1:3,7, tilbakebetaling ca. 44,5 %.
Skrapelodd.prizes = {
    { amount = 50000, weight = 10 },     -- 1:100 000
    { amount = 10000, weight = 100 },    -- 1:10 000
    { amount = 5000,  weight = 400 },    -- 1:2 500
    { amount = 1000,  weight = 2000 },   -- 1:500
    { amount = 500,   weight = 15000 },  -- 1:67
    { amount = 200,   weight = 70000 },  -- 1:14
    { amount = 100,   weight = 180000 }, -- 1:5,6
}
Skrapelodd.total = 1000000

local amounts = {}
for i, p in ipairs(Skrapelodd.prizes) do amounts[i] = p.amount end
Skrapelodd.amounts = amounts

local function shuffle(t)
    for i = #t, 2, -1 do
        local j = math.random(i)
        t[i], t[j] = t[j], t[i]
    end
    return t
end

--- Trekker gevinst. 0 = ingen gevinst.
function Skrapelodd.roll()
    local roll = math.random(Skrapelodd.total)
    for _, p in ipairs(Skrapelodd.prizes) do
        if roll <= p.weight then return p.amount end
        roll = roll - p.weight
    end
    return 0
end

--- Lager 12 ruter: gevinst = nøyaktig 3 av gevinstbeløpet og maks 2 av hvert annet beløp,
--- ingen gevinst = maks 2 av hvert beløp.
function Skrapelodd.grid(prize)
    local cells = {}
    if prize > 0 then cells = { prize, prize, prize } end
    local pool = {}
    for _, a in ipairs(amounts) do
        if a ~= prize then pool[#pool + 1] = a; pool[#pool + 1] = a end
    end
    shuffle(pool)
    for i = 1, Skrapelodd.cells - #cells do cells[#cells + 1] = pool[i] end
    return shuffle(cells)
end

--- Leser gevinsten ut av et rutenett (beløp med minst 3 like), 0 hvis ingen.
function Skrapelodd.winner(cells)
    local n = {}
    for _, a in ipairs(cells) do n[a] = (n[a] or 0) + 1 end
    local best = 0
    for a, c in pairs(n) do if c >= 3 and a > best then best = a end end
    return best
end

function Skrapelodd.new()
    local prize = Skrapelodd.roll()
    return { prize = prize, cells = Skrapelodd.grid(prize) }
end
