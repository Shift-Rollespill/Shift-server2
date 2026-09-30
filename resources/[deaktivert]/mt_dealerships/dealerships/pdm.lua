Config.dealerships = Config.dealerships or {}

Config.dealerships.cardealer = { -- Dealership ID, NEEDS TO BE THE SAME AS THE JOB!!!
    enabled = true, -- true or false to enable or disable the dealership
    label = 'Premium Deluxe Motorsports', -- Dealership label
    logo = 'https://i.ibb.co/nkBN3bs/logo.png', -- Dealership logo that'll show on UI
    job = 'cardealer', -- Dealership job or false to not player owned dealerships, NEEDS TO BE THE SAME AS THE ID!!!
    lockCatalogueJob = false, -- can be false for everyone to open the catalogue or a job if you want to lock it to some job
    currency = 'bank', -- bank, cash or money to ESX (Also to QBCore you can choose other currency like crypto and etc)
    useStock = true, -- When using job = false this will be ignored
    allowBuyCatalogue = true, -- If true players will be able to buy the vehicles on the catalogue
    allowChangeVehicle = true, -- If true players will be able to change the vehicles on the catalogue witout job
    needsMission = true, -- Set to false or true to disable/disable the needing of going pick up the car
    testDriveRoutingBucket = true, -- Set this to false if you don't want the test drive to be inside of a Routing Bucket
    testDriveTime = 50, -- Test drive time in seconds
    testDriveSpawn = vec4(-1048.7, -1396.13, 5.32, 74.93), -- Test drive spawn coords
    truck = 'packer', -- The truck used on importation
    trailer = 'tr4', -- The trailer used on importation
    truckSpawn = vec4(-1066.37, -1393.34, 5.07, 76.79), -- Importation truck spawn coords
    buySpawn = vec4(-1029.67, -1397.35, 5.45, 164.49), -- Vehicle buy spawn coords
    comissions = { buyPercentage = 50, sellComission = 4 }, -- The dealership commisions (buyPercentage is the percentage of vehicle price that the dealership will buy it and the sellComission is the comission that the employee will earn on selling vehicles to players)
    blip = { enabled = true, coords = vec3(-1036.89, -1372.29, 5.57), sprite = 523, color = 3, scale = 0.6, display = 4 }, -- Dealership map blip
    dashboards = { -- Dealership dashboards to import vehicles and see transations and etc


        { coords = vec3(-1036.95, -1385.84, 5.35), radius = 0.5, includeBossMenu = true },
        { coords = vec3(-1039.59, -1385.15, 5.35), radius = 0.5, includeBossMenu = true },
        { coords = vec3(-1045.58, -1383.56, 5.35), radius = 0.5, includeBossMenu = true },
        { coords = vec3(-1048.24, -1382.8, 5.35), radius = 0.5, includeBossMenu = true },
        
        { coords = vec3(-1029.27, -1358.95, 9.26), radius = 0.5, includeBossMenu = true },
    },
    catalogues = { -- The catalogues to the players see the vehicle and emplooyes change the vehicle on showrrom
        { coords = vec3(-1023.56, -1368.08, 5.55), radius = 0.3, vehicleCoords = vec4(-1020.98, -1367.11, 5.3, 92.25), vehicle = 'hachura', vehicleColor = 54, propCoords = vec4(-1023.56, -1368.08, 4.55, 254.53), prop = 'xm_prop_x17_lectern_01' },
        { coords = vec3(-1024.1700439453, -1372.4499511719, 5.55), radius = 0.3, vehicleCoords = vec4(-1021.48, -1371.09, 5.29, 88.99), vehicle = 'issi3', vehicleColor = 53, propCoords = vec4(-1024.1700439453, -1372.4499511719, 4.5555396080017, 255.47), prop = 'xm_prop_x17_lectern_01' },

        { coords = vec3(-1026.1899414062, -1363.1400146484, 5.55), radius = 0.3, vehicleCoords = vec4(-1026.79, -1360.37, 5.29, 150.26), vehicle = 'rhinehart', vehicleColor = 62, propCoords = vec4(-1026.1899414062, -1363.1400146484, 4.5555396080017, 348.3), prop = 'xm_prop_x17_lectern_01' },
        { coords = vec3(-1030.4997558594, -1361.6434326172, 5.55), radius = 0.3, vehicleCoords = vec4(-1030.44, -1358.43, 5.3, 151.98), vehicle = 'asteropers', vehicleColor = 4, propCoords = vec4(-1030.4997558594, -1361.6434326172, 4.5555396080017, 341.86), prop = 'xm_prop_x17_lectern_01' },

        { coords = vec3(-1042.123, -1363.440, 5.55), radius = 0.3, vehicleCoords = vec4(-1045.19, -1363.8, 5.3, 255.9), vehicle = 'toros', vehicleColor = 147, propCoords = vec4(-1042.123, -1363.440, 4.556, 76.357), prop = 'xm_prop_x17_lectern_01' },
        { coords = vec3(-1043.0053710938, -1366.6812744141, 5.55), radius = 0.3, vehicleCoords = vec4(-1046.25, -1367.22, 5.29, 255.09), vehicle = 'buffalo4', vehicleColor = 73, propCoords = vec4(-1043.0053710938, -1366.6812744141, 4.5555396080017, 77.322), prop = 'xm_prop_x17_lectern_01' },
        { coords = vec3(-1044.091, -1370.668, 5.55), radius = 0.3, vehicleCoords = vec4(-1047.35, -1371.25, 5.29, 255.93), vehicle = 'growler', vehicleColor = 65, propCoords = vec4(-1044.091, -1370.668, 4.556, 75.538), prop = 'xm_prop_x17_lectern_01' },
        
        { coords = vec3(-1020.54, -1359.99, 5.0), radius = 0.3, vehicleCoords = vec4(-1027.44, -1403.47, 4.95, 164.4), vehicle = 'dubsta4x4', vehicleColor = 147},
        { coords = vec3(-1021.54, -1377.55, 5.01), radius = 0.3, vehicleCoords = vec4(-1025.09, -1395.09, 4.95, 164.39), vehicle = 'dubsta3', vehicleColor = 147},
        
        { coords = vec3(-1050.9, -1381.78, 5.02), radius = 0.3},
        { coords = vec3(-1021.28, -1374.12, 8.86), radius = 0.3},
        { coords = vec3(-1032.68, -1373.34, 8.93), radius = 0.3},
        { coords = vec3(-1027.2, -1364.27, 8.91), radius = 0.3},
    },
    categories = { -- The categories that will show on the catalogue and dashboard (need to add the shop with the job name to the vehicles.lua too on the shops field otherwise it'll not show the vehicles!!)
        { label = 'Kompakt', id = 'compacts' },
        { label = 'Sedan', id = 'sedans' },
        { label = 'SUV', id = 'suvs' },
        { label = 'Coupes', id = 'coupes' },
        { label = 'Muskel', id = 'muscle' },
        { label = 'Sport', id = 'sports' },
        { label = 'Super', id = 'super' },
        { label = 'Off-road', id = 'offroad' },
        { label = 'Motorsykler', id = 'motorcycles' },
        { label = 'Sykler', id = 'cycles' },
    },
    pickups = {
        vec4(1201.35, -3187.03, 5.98, 175.35)
    }
}
vec4(-1045.19, -1363.8, 5.3, 255.9)
