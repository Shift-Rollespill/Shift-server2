Config.dealerships = Config.dealerships or {}

Config.dealerships.outlaw = { -- Dealership ID, NEEDS TO BE THE SAME AS THE JOB!!!
    enabled = true, -- true or false to enable or disable the dealership
    label = 'Outlaw Motor', -- Dealership label
    logo = '', -- Dealership logo that'll show on UI
    job = 'outlaw', -- Dealership job or false to not player owned dealerships, NEEDS TO BE THE SAME AS THE ID!!!
    lockCatalogueJob = false, -- can be false for everyone to open the catalogue or a job if you want to lock it to some job
    currency = 'cash', -- bank, cash or money to ESX (Also to QBCore you can choose other currency like crypto and etc)
    useStock = true, -- When using job = false this will be ignored
    allowBuyCatalogue = true, -- If true players will be able to buy the vehicles on the catalogue
    allowChangeVehicle = true, -- If true players will be able to change the vehicles on the catalogue witout job
    needsMission = true, -- Set to false or true to disable/disable the needing of going pick up the car
    testDriveRoutingBucket = true, -- Set this to false if you don't want the test drive to be inside of a Routing Bucket
    testDriveTime = 50, -- Test drive time in seconds
    testDriveSpawn = vec4(-412.82, 6177.33, 31.48, 225.15), -- Test drive spawn coords
    truck = 'packer', -- The truck used on importation
    trailer = 'tr4', -- The trailer used on importation
    truckSpawn = vec4(-412.82, 6177.33, 31.48, 225.15), -- Importation truck spawn coords
    buySpawn = vec4(-412.82, 6177.33, 31.48, 225.15), -- Vehicle buy spawn coords
    comissions = { buyPercentage = 50, sellComission = 10 }, -- The dealership commisions (buyPercentage is the percentage of vehicle price that the dealership will buy it and the sellComission is the comission that the employee will earn on selling vehicles to players)
    blip = { enabled = true, coords = vec3(-422.18, 6155.34, 31.48), sprite = 494, color = 3, scale = 0.6, display = 4 }, -- Dealership map blip
    dashboards = { -- Dealership dashboards to import vehicles and see transations and etc


        { coords = vec3(-423.09, 6157.08, 31.33), radius = 0.5, includeBossMenu = false },
        { coords = vec3(-424.71, 6155.47, 31.33), radius = 0.5, includeBossMenu = false },

        { coords = vec3(-419.88, 6173.11, 31.31), radius = 0.5, includeBossMenu = true },
        { coords = vec3(-423.51, 6169.37, 31.31), radius = 0.5, includeBossMenu = true },
    },
    catalogues = { -- The catalogues to the players see the vehicle and emplooyes change the vehicle on showrrom

        { coords = vec3(-414.86, 6159.69, 31.71), radius = 0.3, vehicleCoords = vec4(-413.59, 6158.12, 30.83, 75.42), vehicle = 'bati901', vehicleColor = 147 },
        { coords = vec3(-416.64, 6157.92, 31.71), radius = 0.3, vehicleCoords = vec4(-415.18, 6156.06, 30.82, 70.61), vehicle = 'cliffhanger', vehicleColor = 147 },
        { coords = vec3(-418.35, 6156.23, 31.71), radius = 0.3, vehicleCoords = vec4(-416.87, 6154.3, 30.83, 69.4), vehicle = 'reever', vehicleColor = 147 },
        { coords = vec3(-419.9, 6154.69, 31.72), radius = 0.3, vehicleCoords = vec4(-418.4, 6152.54, 30.83, 66.74), vehicle = 'shinobi', vehicleColor = 147 },
        { coords = vec3(-422.49, 6152.07, 31.72), radius = 0.3, vehicleCoords = vec4(-420.67, 6150.11, 30.82, 65.99), vehicle = 'carbonrs', vehicleColor = 147 },
        { coords = vec3(-423.94, 6150.57, 31.72), radius = 0.3, vehicleCoords = vec4(-421.98, 6148.94, 30.82, 63.59), vehicle = 'manchez3', vehicleColor = 147 },
        { coords = vec3(-425.17, 6149.41, 31.72), radius = 0.3, vehicleCoords = vec4(-423.59, 6147.44, 30.83, 63.52), vehicle = 'bf400', vehicleColor = 147 },
        { coords = vec3(-426.45, 6148.04, 31.72), radius = 0.3, vehicleCoords = vec4(-424.93, 6146.08, 30.82, 61.72), vehicle = 'hussar', vehicleColor = 147 },
        { coords = vec3(-429.01, 6145.64, 31.64), radius = 0.3, vehicleCoords = vec4(-427.36, 6143.68, 30.82, 60.05), vehicle = 'chingon', vehicleColor = 147 },
        { coords = vec3(-430.5, 6144.05, 31.72), radius = 0.3, vehicleCoords = vec4(-428.85, 6142.24, 30.82, 61.71), vehicle = 'springer', vehicleColor = 147 },

        { coords = vec3(-408.6, 6161.64, 30.88), radius = 0.3},

    },
    categories = { -- The categories that will show on the catalogue and dashboard (need to add the shop with the job name to the vehicles.lua too on the shops field otherwise it'll not show the vehicles!!)
        { label = 'Motorsykkel', id = 'motorcycles' },
        { label = 'Sykkel', id = 'cycles' },
    },
    pickups = {
        vec4(1201.35, -3187.03, 5.98, 175.35)
    }
}
vec4(-1045.19, -1363.8, 5.3, 255.9)