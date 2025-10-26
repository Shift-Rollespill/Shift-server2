Config.dealerships = Config.dealerships or {}

Config.dealerships.cardealer2 = { -- Dealership ID, NEEDS TO BE THE SAME AS THE JOB!!!
    enabled = true, -- true or false to enable or disable the dealership
    label = 'Luxury Autos', -- Dealership label
    logo = '', -- Dealership logo that'll show on UI
    job = "cardealer2", -- Dealership job or false to not player owned dealerships, NEEDS TO BE THE SAME AS THE ID!!!
    lockCatalogueJob = false, -- can be false for everyone to open the catalogue or a job if you want to lock it to some job
    currency = 'cash', -- bank, cash or money to ESX (Also to QBCore you can choose other currency like crypto and etc)
    useStock = true, -- When using job = false this will be ignored
    allowBuyCatalogue = true, -- If true players will be able to buy the vehicles on the catalogue
    allowChangeVehicle = true, -- If true players will be able to change the vehicles on the catalogue witout job
    needsMission = true, -- Set to false or true to disable/disable the needing of going pick up the car
    testDriveRoutingBucket = true, -- Set this to false if you don't want the test drive to be inside of a Routing Bucket
    testDriveTime = 50, -- Test drive time in seconds
    testDriveSpawn = vec4(-767.96, -233.24, 36.7, 206.89), -- Test drive spawn coords
    truck = 'packer', -- The truck used on importation
    trailer = 'tr4', -- The trailer used on importation
    truckSpawn = vec4(-757.8, -235.76, 36.75, 209.24), -- Importation truck spawn coords
    buySpawn = vec4(-773.14, -234.16, 36.7, 203.69), -- Vehicle buy spawn coords
    comissions = { buyPercentage = 50, sellComission = 10 }, -- The dealership commisions (buyPercentage is the percentage of vehicle price that the dealership will buy it and the sellComission is the comission that the employee will earn on selling vehicles to players)
    blip = { enabled = true, coords = vec3(-799.0, -221.26, 37.25), sprite = 523, color = 70, scale = 0.6, display = 4 }, -- Dealership map blip
    dashboards = { -- Dealership dashboards to import vehicles and see transations and etc
        { coords = vec3(-804.67, -206.24, 37.05), radius = 0.2, includeBossMenu = true },
        { coords = vec3(-800.48, -204.13, 37.05), radius = 0.2, includeBossMenu = true },
    },
    catalogues = { -- The catalogues to the players see the vehicle and emplooyes change the vehicle on showrrom
        { coords = vec3(-798.92, -220.45, 37.4), radius = 0.2, },
        { coords = vec3(-799.27, -219.78, 37.4), radius = 0.2, },
        { coords = vec3(-787.05, -209.68, 36.73), radius = 0.2, },
        { coords = vec3(-782.96, -216.78, 36.73), radius = 0.2, },
        { coords = vec3(-783.13, -229.02, 36.62), radius = 0.2, },
        { coords = vec3(-780.47, -238.24, 36.59), radius = 0.2, },
        { coords = vec3(-777.48, -238.02, 37.31), radius = 0.2, },
        { coords = vec3(-777.16, -238.67, 37.31), radius = 0.2, },


        { coords = vec3(-801.17, -216.98, 37.37), radius = 0.3, vehicleCoords = vec4(-803.69, -215.05, 36.78, 247.56), vehicle = 'sentinel5', vehicleColor = 147 },
        { coords = vec3(-793.09, -211.26, 37.34), radius = 0.3, vehicleCoords = vec4(-794.64, -208.73, 36.78, 158.2), vehicle = 'gbneonct', vehicleColor = 111 },

        { coords = vec3(-793.25, -221.47, 37.37), radius = 0.3, vehicleCoords = vec4(-793.94, -218.82, 36.78, 241.26), vehicle = 'gbtenfr', vehicleColor = 0 },

        { coords = vec3(-793.82, -226.84, 37.36), radius = 0.3, vehicleCoords = vec4(-795.21, -229.45, 36.78, 291.72), vehicle = 'gbsentinelgts', vehicleColor = 88 },
        
        { coords =vec3(-788.64, -224.69, 37.41), radius = 0.3, vehicleCoords = vec4(-785.66, -223.87, 36.79, 54.05), vehicle = 'gbstarlight', vehicleColor = 111 },

        { coords = vec3(-790.29, -233.26, 37.36), radius = 0.3, vehicleCoords = vec4(-791.57, -235.77, 36.65, 278.55), vehicle = 'sunrise1', vehicleColor = 1 },

        { coords = vec3(-786.19, -240.3, 37.36), radius = 0.3, vehicleCoords = vec4(-787.36, -242.79, 36.65, 274.25), vehicle = 'gbsapphire', vehicleColor = 4 },

        { coords = vec3(-786.19, -240.3, 3.36), radius = 0.3, vehicleCoords = vec4(-784.67, -213.15, 36.96, 120.22), vehicle = 'H4RxST2', vehicleColor = 73 },
    },
    categories = { -- The categories that will show on the catalogue and dashboard (need to add the shop with the job name to the vehicles.lua too on the shops field otherwise it'll not show the vehicles!!)
        { label = 'Sedan', id = 'sedans' },
        { label = 'SUV', id = 'suvs' },
        { label = 'Coupes', id = 'coupes' },
        { label = 'Muskel', id = 'muscle' },
        { label = 'Sport', id = 'sports' },
        { label = 'Super', id = 'super' },

    },
    pickups = {
        vec4(1201.35, -3187.03, 5.98, 175.35)
    }
}
