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
        -- Kartblip (show = true: vises på kartet). 523 = sportsbil, 3 = blå.
        blip = { coords = vec3(-32.574, -1095.277, 32.099), sprite = 523, color = 3, scale = 0.7, show = true },
        area = { coords = vec3(-40.0, -1096.0, 26.5), radius = 70.0 },

        buySpawn = vec4(-52.05, -1097.53, 25.87, 161.52),           -- kjøpte biler
        testDrive = {
            spawn = vec4(-56.42, -1117.06, 25.83, 2.99),
            returnTo = vec4(-52.05, -1097.53, 25.87, 161.52),
        },
        tradeIn = { coords = vec3(-30.5, -1089.5, 26.42), radius = 6.0 }, -- PLASSHOLDER: der kundens bil vurderes

        import = {
            truckSpawn = vec4(-15.6, -1106.4, 26.67, 160.0),     -- PLASSHOLDER
            pickup = vec4(1201.35, -3187.03, 5.98, 175.35),      -- samme hentested som mt_dealerships
            -- Hengeren med bilene står her og venter (settes ut når lastebilen er ca.
            -- 200 m unna). Uten denne brukes pickup. Sett med /forkoord om nødvendig.
            -- trailerSpot = vec4(x, y, z, heading),
            delivery = vec3(-15.41, -1093.52, 26.67),            -- blå sirkel: kjør lastebilen inn og trykk E (bilene til lager)
            store = vec3(-14.68, -1092.38, 26.67),               -- blå sirkel: kjør bilene inn her (lager +1)
        },

        -- Dreieskivene i MLO-en (fra cfx-fm-pdm-ph/config.lua). rotate = grader per
        -- bilde (negativ = med klokka). model/color er standard til en ansatt bytter.
        showroom = {
            { coords = vec4(-41.1539, -1092.4301, 26.5439, 151.4516), rotate = -0.4, model = 'growler', color = 0 },
            { coords = vec4(-44.5458, -1101.9790, 26.5439, 203.2284), rotate = -0.4, model = 'comet6', color = 70 },
            { coords = vec4(-29.8280, -1107.6960, 26.5439, 53.1797), rotate = -0.4, model = 'pariah', color = 111 },
            { coords = vec4(-26.2264, -1097.9742, 26.5439, 103.7298), rotate = -0.4, model = 'baller7', color = 12 },
        },
        kiosks = { 'fm_lsc_car_monitor_prop' },
        -- Stativene med katalogskjerm som står fast i MLO-en (cfx-fm-pdm-ph), regnet
        -- ut fra fm_lsc_interior.ytyp. Registreres automatisk; ingen
        -- /forskjerm plasser trengs. Skjermen og retningen finnes i spillet.
        kioskSpots = {
            vec3(-30.211, -1104.460, 26.466), -- flyttet 0,25 m ut og 0,1 m til venstre
            vec3(-43.578, -1099.286, 26.478),
            vec3(-28.239, -1100.056, 26.478),
            vec3(-42.130, -1095.224, 26.478),
        },
    },

    cardealer3 = {
        label = 'Route 68 Auto Sales',
        short = 'Route 68',
        brand = 'r68',
        categories = { 'muscle', 'offroad', 'classics', 'motorcycles', 'compacts' },
        weeklyGoal = 15,
        blip = { coords = vec3(1223.71, 2722.84, 38.01), sprite = 523, color = 47, scale = 0.7 },
        area = { coords = vec3(1224.0, 2725.0, 38.0), radius = 60.0 },

        buySpawn = vec4(1210.15, 2719.98, 38.01, 178.31),
        testDrive = {
            spawn = vec4(1223.21, 2688.7, 37.56, 108.43),
            returnTo = vec4(1223.71, 2722.84, 38.01, 180.0),
        },
        tradeIn = { coords = vec3(1216.5, 2708.0, 38.0), radius = 6.0 },  -- PLASSHOLDER

        import = {
            truckSpawn = vec4(1245.86, 2667.8, 37.55, 357.46),   -- fra mt_dealerships
            pickup = vec4(1183.69, -3236.67, 5.54, 90.93),       -- samme hentested som mt_dealerships
            delivery = vec3(1243.0, 2690.0, 37.6),               -- PLASSHOLDER
            store = vec3(1210.15, 2719.98, 38.01),               -- PLASSHOLDER
        },

        -- Faste utstillingsplasser (fra mt_dealerships). Ingen dreieskiver her.
        showroom = {
            { coords = vec4(1215.17, 2732.47, 37.1, 358.38), model = 'blade', color = 27 },
            { coords = vec4(1218.77, 2732.35, 37.1, 3.14), model = 'dominator', color = 0 },
            { coords = vec4(1229.48, 2733.08, 37.1, 356.21), model = 'kamacho', color = 38 },
            { coords = vec4(1233.06, 2732.51, 37.1, 0.95), model = 'tornado', color = 111 },
        },
        kiosks = { 'kiiya_dealer_prop_infostand' },
    },
}
