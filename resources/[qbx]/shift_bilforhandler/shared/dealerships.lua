-- Forhandlere. Nøkkelen er job-IDen (samme som brukes i qbx_core/shared/jobs.lua,
-- lb-phone, lb-tablet, shift_nav og ox_inventory sin avgiftsfil).
--
-- screens   = kiosk-skjermer (cr-3dnui). Kunder kan bla i hele katalogen der;
--             ansatte på jobb får i tillegg "Åpne dashbord" på samme skjerm.
-- showroom  = fysiske utstillingsbiler ute på plassen. ox_target på bilen viser
--             spesifikasjoner + kjøp/prøvekjør uten å måtte inn på skjermen.
Config.Dealerships = {

    cardealer = {
        label = 'Premium Deluxe Motorsports',
        blip = { coords = vec3(-1036.89, -1372.29, 5.57), sprite = 523, color = 3, scale = 0.6, display = 4 },
        testDriveSpawn = vec4(-1048.7, -1396.13, 5.32, 74.93),
        buySpawn = vec4(-1029.67, -1397.35, 5.45, 164.49),
        truckSpawn = vec4(-1066.37, -1393.34, 5.07, 76.79),
        commission = { buyBackPercent = 50, sellCommissionPercent = 4 },
        screens = {
            { coords = vec3(-1036.95, -1385.84, 5.35), normal = vec3(0.0, 1.0, 0.0), up = vec3(0.0, 0.0, 1.0), radius = 1.0 },
            { coords = vec3(-1029.27, -1358.95, 9.26), normal = vec3(0.0, -1.0, 0.0), up = vec3(0.0, 0.0, 1.0), radius = 1.0 },
        },
        showroom = {
            { coords = vec3(-1023.56, -1368.08, 5.55), vehicleCoords = vec4(-1020.98, -1367.11, 5.3, 92.25), vehicle = 'hachura', color = 54 },
            { coords = vec3(-1024.17, -1372.45, 5.55), vehicleCoords = vec4(-1021.48, -1371.09, 5.29, 88.99), vehicle = 'issi3', color = 53 },
            { coords = vec3(-1026.19, -1363.14, 5.55), vehicleCoords = vec4(-1026.79, -1360.37, 5.29, 150.26), vehicle = 'rhinehart', color = 62 },
            { coords = vec3(-1030.5, -1361.64, 5.55), vehicleCoords = vec4(-1030.44, -1358.43, 5.3, 151.98), vehicle = 'asteropers', color = 4 },
            { coords = vec3(-1042.12, -1363.44, 5.55), vehicleCoords = vec4(-1045.19, -1363.8, 5.3, 255.9), vehicle = 'toros', color = 147 },
            { coords = vec3(-1043.01, -1366.68, 5.55), vehicleCoords = vec4(-1046.25, -1367.22, 5.29, 255.09), vehicle = 'buffalo4', color = 73 },
            { coords = vec3(-1044.09, -1370.67, 5.55), vehicleCoords = vec4(-1047.35, -1371.25, 5.29, 255.93), vehicle = 'growler', color = 65 },
            { coords = vec3(-1020.54, -1359.99, 5.0), vehicleCoords = vec4(-1027.44, -1403.47, 4.95, 164.4), vehicle = 'dubsta4x4', color = 147 },
            { coords = vec3(-1021.54, -1377.55, 5.01), vehicleCoords = vec4(-1025.09, -1395.09, 4.95, 164.39), vehicle = 'dubsta3', color = 147 },
        },
        categories = {
            { label = 'Kompakt', id = 'compacts' },
            { label = 'Sedan', id = 'sedans' },
            { label = 'SUV', id = 'suvs' },
            { label = 'Coupe', id = 'coupes' },
            { label = 'Muskel', id = 'muscle' },
            { label = 'Sport', id = 'sports' },
            { label = 'Super', id = 'super' },
            { label = 'Terreng', id = 'offroad' },
            { label = 'Motorsykler', id = 'motorcycles' },
            { label = 'Sykler', id = 'cycles' },
        },
    },

    cardealer2 = {
        label = 'Luxury Autos',
        blip = { coords = vec3(-799.0, -221.26, 37.25), sprite = 523, color = 70, scale = 0.6, display = 4 },
        testDriveSpawn = vec4(-767.96, -233.24, 36.7, 206.89),
        buySpawn = vec4(-773.14, -234.16, 36.7, 203.69),
        truckSpawn = vec4(-757.8, -235.76, 36.75, 209.24),
        commission = { buyBackPercent = 50, sellCommissionPercent = 4 },
        screens = {
            { coords = vec3(-804.67, -206.24, 37.05), normal = vec3(1.0, 0.0, 0.0), up = vec3(0.0, 0.0, 1.0), radius = 1.0 },
            { coords = vec3(-800.48, -204.13, 37.05), normal = vec3(1.0, 0.0, 0.0), up = vec3(0.0, 0.0, 1.0), radius = 1.0 },
        },
        showroom = {
            { coords = vec3(-801.17, -216.98, 37.37), vehicleCoords = vec4(-803.69, -215.05, 36.78, 247.56), vehicle = 'sentinel5', color = 147 },
            { coords = vec3(-793.09, -211.26, 37.34), vehicleCoords = vec4(-794.64, -208.73, 36.78, 158.2), vehicle = 'gbneonct', color = 111 },
            { coords = vec3(-793.25, -221.47, 37.37), vehicleCoords = vec4(-793.94, -218.82, 36.78, 241.26), vehicle = 'gbtenfr', color = 0 },
            { coords = vec3(-793.82, -226.84, 37.36), vehicleCoords = vec4(-795.21, -229.45, 36.78, 291.72), vehicle = 'gbsentinelgts', color = 88 },
            { coords = vec3(-788.64, -224.69, 37.41), vehicleCoords = vec4(-785.66, -223.87, 36.79, 54.05), vehicle = 'gbstarlight', color = 111 },
            { coords = vec3(-790.29, -233.26, 37.36), vehicleCoords = vec4(-791.57, -235.77, 36.65, 278.55), vehicle = 'sunrise1', color = 1 },
            { coords = vec3(-786.19, -240.3, 37.36), vehicleCoords = vec4(-787.36, -242.79, 36.65, 274.25), vehicle = 'gbsapphire', color = 4 },
            { coords = vec3(-786.19, -240.3, 3.36), vehicleCoords = vec4(-784.67, -213.15, 36.96, 120.22), vehicle = 'H4RxST2', color = 73 },
        },
        categories = {
            { label = 'Sedan', id = 'sedans' },
            { label = 'SUV', id = 'suvs' },
            { label = 'Coupe', id = 'coupes' },
            { label = 'Muskel', id = 'muscle' },
            { label = 'Sport', id = 'sports' },
            { label = 'Super', id = 'super' },
        },
    },

    cardealer3 = {
        label = "Larry's Cars",
        blip = { coords = vec3(1223.71, 2722.84, 38.01), sprite = 523, color = 3, scale = 0.6, display = 4 },
        testDriveSpawn = vec4(1223.21, 2688.7, 37.56, 108.43),
        buySpawn = vec4(1210.15, 2719.98, 38.01, 178.31),
        truckSpawn = vec4(1245.86, 2667.8, 37.55, 357.46),
        commission = { buyBackPercent = 50, sellCommissionPercent = 4 },
        screens = {
            { coords = vec3(1225.45, 2739.45, 38.25), normal = vec3(0.0, -1.0, 0.0), up = vec3(0.0, 0.0, 1.0), radius = 1.0 },
        },
        showroom = {
            { coords = vec3(1216.1, 2735.45, 38.15), vehicleCoords = vec4(1215.17, 2732.47, 37.1, 358.38), vehicle = 'casco', color = 54 },
            { coords = vec3(1218.8, 2735.45, 38.15), vehicleCoords = vec4(1218.77, 2732.35, 37.1, 3.14), vehicle = 'infernus2', color = 0 },
            { coords = vec3(1229.35, 2735.4, 38.1), vehicleCoords = vec4(1229.48, 2733.08, 37.1, 356.21), vehicle = 'viseris', color = 73 },
            { coords = vec3(1232.95, 2735.5, 38.15), vehicleCoords = vec4(1233.06, 2732.51, 38.1, 0.95), vehicle = 'coquette2', color = 4 },
        },
        categories = {
            { label = 'Kompakt', id = 'compacts' },
            { label = 'Sedan', id = 'sedans' },
            { label = 'SUV', id = 'suvs' },
            { label = 'Coupe', id = 'coupes' },
            { label = 'Muskel', id = 'muscle' },
            { label = 'Klassiske sportsbiler', id = 'classics' },
            { label = 'Terreng', id = 'offroad' },
        },
    },
}
