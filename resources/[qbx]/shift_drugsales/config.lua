Config = {}

-- do you want to enable debugging?
Config.Debug = false

-- what framework do you use?
Config.Framework = 'qb' -- 'qb', 'esx'

-- what inventory do you use?
Config.Inventory = 'ox' -- 'qb', 'ps', 'ox', 'qs'

-- what target do you use?
Config.Target = 'ox' -- 'qb', 'ox' (false: DrawText3D)

-- what radial menu do you use?
Config.Radial = 'ox' -- 'qb', 'ox'

-- what dispatch to use for police alerts?
Config.Dispatch = 'ps' -- 'qb', 'ps', 'moz', 'cd', 'custom'

-- what menu you want to use?
Config.OxMenu = false -- true: Ox Menu, false: Ox Context Menu

-- Minimum cops are required to sell drugs; leave this as 0 if you set Config.GiveBonusOnPolice to true
Config.MinimumCops = 0

-- Give a bonus when selling drugs when a certain number of cops are on. Edit these numbers in Framework > server.lua. By default, it's 1.2 prices for more than 0, 1.5 more for more than 3, and 2.0 for more than 7.
Config.GiveBonusOnPolice = true

-- Allow selling to peds sitting in vehicle
Config.SellPedOnVehicle = false

-- Chance to sell drug
Config.ChanceSell = 60 -- (in %) 

-- Random sell amount if [Config.SellAnywhere == true]
Config.RandomSell = { min = 1, max = 6 } -- range: min, max

-- Selling timeout so that the menu doesn't stay forever
Config.SellTimeout = 10 -- (secs) Max time you get to choose your option

-- What type of money do you want upon sell ?
Config.Money = {
    name = 'cash', -- 'cash', 'bank', 'black_money'
    type = 'item', -- 'item', 'money'
}

-- The below option decides whether the person has to toggle selling in a zone (radialmenu/command) (Recommended: false)
Config.ShouldToggleSelling = false

-- Ped models that you dont want to be sold to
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

-- The below option is for you to enable selling anywhere
Config.SellAnywhere = false

-- SellItems to be configured only if [Config.SellAnywhere = true]
-- Kun coke produseres av et script på serveren nå (shift_drugs) - resten markert ut.
Config.SellItems = {
    { item = 'coke_bag', price = math.random(300, 450) },
    -- { item = 'weed_amnesia', price = math.random(100, 200) },
    -- { item = 'meth',         price = math.random(100, 200) },
}

-- Restrict selling in below zones only if [Config.SellAnywhere = true]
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

-- SellZones will only if [Config.SellAnywhere = false]
Config.SellZones = { -- Sell zones and their drugs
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
            -- Kun coke og weed produseres av et script på serveren nå (shift_drugs).
            -- meth/heroin er markert ut siden det ikke finnes noe script som lager dem.
            -- { item = 'meth_bag',    price = math.random(1600, 2300) },
            { item = 'coke_bag',         price = math.random(300, 450) },       -- løs pose (~1g)
            { item = 'coke_brick_small', price = math.random(2800, 3800) },     -- liten brikk (10x pose)
            { item = 'coke_brick_large', price = math.random(32000, 42000) },   -- stor brikk (10x liten brikk, selges dyrt)
            { item = 'weed_bag',         price = math.random(400, 650) },       -- 10 gram marihuana per pose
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
            -- Kun coke og weed produseres av et script på serveren nå (shift_drugs).
            -- meth/heroin er markert ut siden det ikke finnes noe script som lager dem.
            -- { item = 'meth_bag',    price = math.random(1600, 2300) },
            { item = 'coke_bag',         price = math.random(300, 450) },       -- løs pose (~1g)
            { item = 'coke_brick_small', price = math.random(2800, 3800) },     -- liten brikk (10x pose)
            { item = 'coke_brick_large', price = math.random(32000, 42000) },   -- stor brikk (10x liten brikk, selges dyrt)
            { item = 'weed_bag',         price = math.random(400, 650) },       -- 10 gram marihuana per pose
            -- { item = 'heroin_bag',       price = math.random(1500, 2100) },
        }
    },
}
