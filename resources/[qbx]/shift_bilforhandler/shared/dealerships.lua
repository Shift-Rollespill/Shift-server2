-- Forhandlerne. Nøkkelen er jobb-IDen (qbx_core/shared/jobs.lua). IDene brukes også
-- av lb-phone, lb-tablet, shift_nav og ox_inventory (avgift), så ikke endre dem.
--
-- Sortimentet styres av categories: alle biler i shared/vehicles.lua med en av
-- kategoriene selges hos forhandleren.
--
-- !! Punkter merket PLASSHOLDER er gjettet og må settes i spillet. Stå på stedet
-- og bruk /forkoord – da kopieres vec4(x, y, z, heading) til utklippstavlen.

Config.CategoryLabels = {
    compacts = 'Kompakt', sedans = 'Sedan', suvs = 'SUV', coupes = 'Coupé', muscle = 'Muskel',
    sports = 'Sport', super = 'Super', offroad = 'Offroad', classics = 'Klassiker',
    motorcycles = 'Motorsykler', cycles = 'Sykler', vans = 'Varebil'
}

Config.Dealerships = {
    cardealer = {
        label = 'Premium Deluxe Motorsport',
        short = 'PDM',
        brand = 'pdm',
        categories = { 'sports', 'super', 'suvs', 'sedans', 'coupes' },
        weeklyGoal = 20,
        blip = { coords = vec3(-45.67, -1098.34, 26.42), sprite = 832, color = 3, scale = 0.8 },   -- 832 = bilforhandler (Simeon)
        area = { coords = vec3(-40.0, -1096.0, 26.5), radius = 70.0 },

        buySpawn = vec4(-56.79, -1109.85, 26.43, 71.5),           -- kjøpte biler
        testDrive = {
            spawn = vec4(-7.84, -1081.35, 26.67, 121.83),
            returnTo = vec4(-45.2, -1098.0, 26.42, 70.0),
        },
        tradeIn = { coords = vec3(-30.5, -1089.5, 26.42), radius = 6.0 }, -- PLASSHOLDER: der kundens bil vurderes

        import = {
            truckSpawn = vec4(-15.6, -1106.4, 26.67, 160.0),     -- PLASSHOLDER
            trailer = vec4(1201.35, -3187.03, 5.98, 175.35),     -- hengeren med bilene står her (hentestedet til mt_dealerships)
            park = vec4(-20.5, -1112.0, 26.67, 160.0),           -- PLASSHOLDER: parkeringsfeltet for hengeren (/forparkering)
        },

        -- Dreieskivene i MLO-en (fra cfx-fm-pdm-ph/config.lua). rotate = grader per
        -- bilde (negativ = med klokka). model/color er standard til en ansatt bytter.
        -- Flere plasser legges til i spillet med /forshowroom plasser.
        showroom = {
            { coords = vec4(-41.1539, -1092.4301, 26.5439, 151.4516), rotate = -0.4, model = 'growler', color = 0 },
            { coords = vec4(-44.5458, -1101.9790, 26.5439, 203.2284), rotate = -0.4, model = 'comet6', color = 70 },
            { coords = vec4(-29.8280, -1107.6960, 26.5439, 53.1797), rotate = -0.4, model = 'pariah', color = 111 },
            { coords = vec4(-26.2264, -1097.9742, 26.5439, 103.7298), rotate = -0.4, model = 'baller7', color = 12 },
        },
        kiosks = { 'shift_monitor_pdm_kat' },            -- katalogskjermen til PDM
    },

    cardealer3 = {
        label = 'Route 68 Auto Sales',
        short = 'Route 68',
        brand = 'r68',
        categories = { 'muscle', 'offroad', 'classics', 'motorcycles', 'compacts' },
        weeklyGoal = 15,
        blip = { coords = vec3(1223.71, 2722.84, 38.01), sprite = 831, color = 47, scale = 0.8 },  -- 831 = bilforhandler
        area = { coords = vec3(1224.0, 2725.0, 38.0), radius = 60.0 },

        buySpawn = vec4(1210.15, 2719.98, 38.01, 178.31),
        testDrive = {
            spawn = vec4(1223.21, 2688.7, 37.56, 108.43),
            returnTo = vec4(1223.71, 2722.84, 38.01, 180.0),
        },
        tradeIn = { coords = vec3(1216.5, 2708.0, 38.0), radius = 6.0 },  -- PLASSHOLDER

        import = {
            truckSpawn = vec4(1245.86, 2667.8, 37.55, 357.46),   -- fra mt_dealerships
            trailer = vec4(1183.69, -3236.67, 5.54, 90.93),      -- hengeren med bilene står her (hentestedet til mt_dealerships)
            park = vec4(1243.0, 2690.0, 37.6, 0.0),              -- PLASSHOLDER: parkeringsfeltet for hengeren (/forparkering)
        },

        -- Faste utstillingsplasser (fra mt_dealerships). Ingen dreieskiver her.
        -- Flere plasser legges til i spillet med /forshowroom plasser.
        showroom = {
            { coords = vec4(1215.17, 2732.47, 37.1, 358.38), model = 'blade', color = 27 },
            { coords = vec4(1218.77, 2732.35, 37.1, 3.14), model = 'dominator', color = 0 },
            { coords = vec4(1229.48, 2733.08, 37.1, 356.21), model = 'kamacho', color = 38 },
            { coords = vec4(1233.06, 2732.51, 37.1, 0.95), model = 'tornado', color = 111 },
        },
        kiosks = { 'shift_monitor_li_kat' },               -- katalogskjermen til Route 68
    },
}
