Config = {}

-- Aktiver feilsøking?
Config.Debug = false

-- Hvilket rammeverk brukes?
Config.Framework = 'qb' -- 'qb', 'esx'

-- Hvilket inventarsystem brukes?
Config.Inventory = 'ox' -- 'qb', 'ps', 'ox', 'qs'

-- Hvilket target-system brukes?
Config.Target = 'ox' -- 'qb', 'ox' (false: vis 3D-tekst)

-- Hvilken radialmeny brukes?
Config.Radial = 'ox' -- 'qb', 'ox'

-- Hvilket dispatch-system skal motta politivarsler?
Config.Dispatch = 'ps' -- 'qb', 'ps', 'moz', 'cd', 'custom'

-- Hvilken ox_lib-meny skal brukes?
Config.OxMenu = false -- true: vanlig meny, false: kontekstmeny

-- Minste antall politibetjenter som kreves for salg.
Config.MinimumCops = 0

-- Hold grunnprisene faste. Polititilstedeværelse skal ikke øke utbetalingen.
Config.GiveBonusOnPolice = false

-- Tillat salg til NPC-er som sitter i kjøretøy.
Config.SellPedOnVehicle = false

-- Sannsynlighet for at NPC-en vil handle.
Config.ChanceSell = 60 -- prosent

-- Tilfeldig salgsmengde når Config.SellAnywhere er aktivert.
Config.RandomSell = { min = 1, max = 6 } -- område: minimum, maksimum

-- Hvor lenge tilbudsmenyen kan stå åpen.
Config.SellTimeout = 10 -- sekunder

-- Prisforhandling og den synlige overleveringen mellom spiller og NPC.
Config.Negotiation = {
    maxMarkup = 50,          -- høyeste motbud serveren noen gang kan godta (prosent)
    angryOnReject = 35,     -- grunnsjanse for at et avslått motbud gjør NPC-en aggressiv
}

Config.Exchange = {
    handoffDuration = 3000, -- én overlevering for penger og én for dop (ca. 6 sekunder totalt)
    moneyProp = `prop_cash_pile_01`,
    drugProps = {
        weed_bag = `xm3_prop_xm3_bag_weed_01a`,
        coke_bag = `prop_meth_bag_01`, -- liten pose med hvitt pulver; finnes i alle støttede GTA-builds
        coke_brick_small = `prop_drug_package_02`,
        coke_brick_large = `prop_drug_package_02`,
    }
}

-- Hvordan norske kroner skal utbetales.
Config.Money = {
    name = 'cash', -- 'cash', 'bank', 'black_money'
    type = 'item', -- 'item', 'money'
}

-- Krev at spilleren aktiverer gatesalg via radialmeny eller kommando (anbefalt: false).
Config.ShouldToggleSelling = false

-- NPC-modeller det ikke skal være mulig å selge til.
Config.BlacklistPeds = {
    "mp_m_shopkeep_01",
    "s_m_y_ammucity_01",
    "s_m_m_lathandy_01",
    "s_f_y_clubbar_01",
    "ig_talcc",
    "g_f_y_vagos_01",
    "hc_hacker",
    "s_m_m_migrant_01",
}

-- Tillat gatesalg overalt.
Config.SellAnywhere = false

-- Salgsvarer som brukes når Config.SellAnywhere er aktivert.
-- Bare kokain produseres av et script på serveren nå (shift_drugs); resten er deaktivert.
Config.SellItems = {
    -- Kostpris 95 kr + omtrent 25 % provisjon.
    { item = 'coke_bag', price = 120 },
    -- { item = 'weed_amnesia', price = math.random(100, 200) },
    -- { item = 'meth',         price = math.random(100, 200) },
}

-- Forby salg i disse sonene når Config.SellAnywhere er aktivert.
Config.RestrictedZones = {
    ['grove'] = {
        points = {
            vec3(251.0, -1860.0, 27.0),
            vec3(139.0, -1997.0, 27.0),
            vec3(132.0, -2025.0, 27.0),
            vec3(91.0, -2023.0, 27.0),
            vec3(-151.0, -1788.0, 27.0),
            vec3(-110.0, -1751.0, 27.0),
            vec3(42.0, -1688.0, 27.0),
            vec3(60.0, -1699.0, 27.0),
        },
        thickness = 60.0,
    },
}

-- Salgssoner som brukes når Config.SellAnywhere er deaktivert.
Config.SellZones = { -- Hver sone har egne varer og priser i norske kroner.
    -- ['groove'] = {
    --     points = {
    --         vec3(251.0, -1860.0, 27.0),
    --         vec3(139.0, -1997.0, 27.0),
    --         vec3(132.0, -2025.0, 27.0),
    --         vec3(91.0, -2023.0, 27.0),
    --         vec3(-151.0, -1788.0, 27.0),
    --         vec3(-110.0, -1751.0, 27.0),
    --         vec3(42.0, -1688.0, 27.0),
    --         vec3(60.0, -1699.0, 27.0),
    --     },
    --     thickness = 60.0,
    --     randomSellAmount = { min = 1, max = 6 },
    --     items = {
    --         { item = 'meth_bag',    price = math.random(1200, 4200) },
    --         { item = 'coke_bag', price = math.random(1000, 4000) },
    --         { item = 'weed_bag',         price = math.random(1400, 3700) },
    --         { item = 'heroin_bag',         price = math.random(2000, 4600) },
    --     }
    -- },
    ['vinewood'] = {
        points = {
            vec3(-663.80639648438, 114.2766418457, 97.0),
            vec3(-660.09497070312, 299.65426635742, 97.0),
            vec3(-546.58837890625, 275.86111450196, 97.0),
            vec3(-542.21002197266, 357.8136291504, 97.0),
            vec3(-519.6430053711, 349.90490722656, 97.0),
            vec3(-512.67572021484, 276.3483581543, 97.0),
            vec3(21.216751098632, 278.6813659668, 97.0),
            vec3(49.785594940186, 339.29946899414, 97.0),
            vec3(108.84923553466, 399.87518310546, 97.0),
            vec3(124.068069458, 384.4684753418, 97.0),
            vec3(92.195236206054, 354.55239868164, 97.0),
            vec3(170.3550567627, 377.32186889648, 97.0),
            vec3(841.11456298828, 199.74020385742, 97.0),
            vec3(530.7640991211, -193.10136413574, 97.0)
        },
        thickness = 65.0,
        randomSellAmount = { min = 1, max = 6 },
        items = {
            -- Bare kokain og marihuana produseres av shift_drugs.
            -- Metamfetamin og heroin er deaktivert fordi de ikke produseres av noe script.
            -- { item = 'meth_bag',    price = math.random(1600, 2300) },
            { item = 'coke_bag',         price = 120 },    -- kostpris 95 kr + ca. 25 % provisjon
            { item = 'coke_brick_small', price = 5625 },   -- kostpris 4 500 kr + 25 % provisjon
            { item = 'coke_brick_large', price = 56250 },  -- kostpris 45 000 kr + 25 % provisjon
            { item = 'weed_bag',         price = 360 },    -- beregnet kostpris ca. 285 kr + ca. 25 % provisjon
            -- { item = 'heroin_bag',       price = math.random(1500, 2100) },
        }
    },
    ['paleto'] = {
        points = {
            vec3(-416.3, 6056.18, 31.54),
            vec3(-468.6, 6108.81, 29.92),
            vec3(85.63, 6660.28, 32.47),
            vec3(141.17, 6597.5, 31.84),
        },
        thickness = 65.0,
        randomSellAmount = { min = 1, max = 6 },
        items = {
            -- Bare kokain og marihuana produseres av shift_drugs.
            -- Metamfetamin og heroin er deaktivert fordi de ikke produseres av noe script.
            -- { item = 'meth_bag',    price = math.random(1600, 2300) },
            { item = 'coke_bag',         price = 120 },    -- kostpris 95 kr + ca. 25 % provisjon
            { item = 'coke_brick_small', price = 5625 },   -- kostpris 4 500 kr + 25 % provisjon
            { item = 'coke_brick_large', price = 56250 },  -- kostpris 45 000 kr + 25 % provisjon
            { item = 'weed_bag',         price = 360 },    -- beregnet kostpris ca. 285 kr + ca. 25 % provisjon
            -- { item = 'heroin_bag',       price = math.random(1500, 2100) },
        }
    },
}
