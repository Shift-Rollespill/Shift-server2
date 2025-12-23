Config = {}

-- Integrations (recommended to leave as "auto")
Config.Framework = "Qbox" -- or "QBCore", "Qbox", "ESX"
Config.Inventory = "ox_inventory" -- or "ox_inventory", "qb-inventory", "esx_inventory", "codem-inventory", "qs-inventory"
Config.Notifications = "ox_lib" -- or "default", "ox_lib", "ps-ui", "okokNotify", "nox_notify"
Config.ProgressBar = "ox-bar" -- or "ox-circle", "ox-bar", "qb"
Config.SkillCheck = "ox" -- or "ox", "qb"
Config.DrawText = "ox_lib" -- or "jg-textui", "ox_lib", "okokTextUI", "ps-ui", "qb"
Config.SocietyBanking = "shift_banking" -- or "okokBanking", "fd_banking", "Renewed-Banking", "shift_banking", "qb-banking", "qb-management", "esx_addonaccount"

-- Localisation
Config.Locale = "en"
Config.NumberAndDateFormat = "nb-NO"
Config.Currency = "NOK"

-- Set to false to use built-in job system
Config.UseFrameworkJobs = true

-- Mechanic Tablet
Config.UseTabletCommand = "false" -- set to false to disable command
Config.TabletConnectionMaxDistance = 4.0

-- Shops
Config.Target = "ox_target" -- (shops/stashes only) "qb-target" or "ox_target"
Config.UseSocietyFund = true -- set to false to use player balance
Config.PlayerBalance = "bank" -- or "bank" or "cash"

-- Skill Bars
Config.UseSkillbars = true -- set to false to use progress bars instead of skill bars for installations
Config.ProgressBarDuration = 10000 -- if not using skill bars, this is the progress bar duration in ms (10000 = 10 seconds)
Config.MaximumSkillCheckAttempts = 3 -- How many times the player can attempt a skill check before the skill check fails
Config.SkillCheckDifficulty = { "easy", "easy", "easy", "easy", "easy" } -- for ox only
Config.SkillCheckInputs = { "w", "a", "s", "d" } -- for ox only

-- Servicing
Config.EnableVehicleServicing = true
Config.ServiceRequiredThreshold = 20 -- [%] if any of the servicable parts hit this %, it will flag that the vehicle needs servicing 
Config.ServicingBlacklist = {
  "police", "police2" -- Vehicles that are excluded from servicing damage
}

-- Nitrous
Config.NitrousScreenEffects = true
Config.NitrousRearLightTrails = true -- Only really visible at night
Config.NitrousPowerIncreaseMult = 2.0
Config.NitrousDefaultKeyMapping = "RMENU"
Config.NitrousMaxBottlesPerVehicle = 3 -- The UI can't really handle more than 7, more than that would be unrealistic anyway
Config.NitrousBottleDuration = 10 -- [in seconds] How long a nitrous tank lasts
Config.NitrousBottleCooldown = 5 -- [in seconds] How long until player can start using the next bottle
Config.NitrousPurgeDrainRate = 0.1 -- purging drains bottle only 10% as fast as actually boosting - set to 1 to drain at the same rate 

-- Stancing
Config.StanceMinSuspensionHeight = -0.3
Config.StanceMaxSuspensionHeight = 0.3
Config.StanceMinCamber = 0.0
Config.StanceMaxCamber = 0.5
Config.StanceMinTrackWidth = 0.5
Config.StanceMaxTrackWidth = 1.25
Config.StanceNearbyVehiclesFreqMs = 0

-- Repairs
Config.AllowFixingAtOwnedMechanicsIfNoOneOnDuty = false
Config.DuctTapeMinimumEngineHealth = 100.0
Config.DuctTapeEngineHealthIncrease = 150.0

-- Tuning
Config.TuningGiveInstalledItemBackOnRemoval = false

-- Locations
Config.UseCarLiftPrompt = "[E] Bruk bilheis"
Config.UseCarLiftKey = 38
Config.CustomiseVehiclePrompt = "[E] Tilpass kjøretøy"
Config.CustomiseVehicleKey = 38

-- Update vehicle props whenever they are changed [probably should not touch]
-- You can set to false to leave saving any usual props vehicle changes such as
-- GTA performance, cosmetic, colours, wheels, etc to the garage or other scripts
-- that persist the props data to the database. Additional data from this script,
-- such as engine swaps, servicing etc is not affected as it's saved differently
Config.UpdatePropsOnChange = true

-- Stops vehicles from immediately going to redline, for a slightly more realistic feel and
-- reduced liklihood of wheelspin. Can make vehicle launch (slightly) slower.
-- No effect on electric vehicles!
-- May not work immediately for all vehicles; see: https://docs.jgscripts.com/mechanic/manual-transmissions-and-smooth-first-gear#smooth-first-gear
Config.SmoothFirstGear = true

-- If using a manual gearbox, show a notification with key binds when high RPMs 
-- have been detected for too long
Config.ManualHighRPMNotifications = true

-- Misc
Config.UniqueBlips = true
Config.ModsPricesAsPercentageOfVehicleValue = false -- Enable pricing tuning items as % of vehicle value - it tries jg-dealerships, then QBShared, then the vehicles meta file automagically for pricing data
Config.AdminsHaveEmployeePermissions = true -- admins can use tablet & interact with mechanics like an owner
Config.MechanicEmployeesCanSelfServiceMods = false -- set to true to allow mechanic employees to bypass the "place order" system at their own mechanic
Config.FullRepairAdminCommand = "vfix"
Config.MechanicAdminCommand = "mechanicadmin"
Config.ChangePlateDuringPreview = "PREVIEW"
Config.RequireManagementForOrderDeletion = false 
Config.UseCustomNamesInTuningMenu = false

-- Mechanic Locations
Config.MechanicLocations = {
 --[[ bennys = {
    type = "self-service",
    logo = "bennys.png", -- logos go in /logos
    locations = {
      {
        coords = vector3(-211.6, -1324.73, 30.23),
        size = 8.0,
        showBlip = true,
      }
    },
    blip = {
      id = 446,
      color = 47,
      scale = 0.7
    },
    mods = {
      repair           = { enabled = true, price = 0, percentVehVal = 0.01 },
      performance      = { enabled = true, price = 0, percentVehVal = 0.01, priceMult = 0.1 },
      cosmetics        = { enabled = true, price = 0, percentVehVal = 0.01, priceMult = 0.1 },
      stance           = { enabled = true, price = 0, percentVehVal = 0.01 },
      respray          = { enabled = true, price = 0, percentVehVal = 0.01 },
      wheels           = { enabled = true, price = 0, percentVehVal = 0.01, priceMult = 0.1 },
      neonLights       = { enabled = true, price = 0, percentVehVal = 0.01 },
      headlights       = { enabled = true, price = 0, percentVehVal = 0.01 },
      tyreSmoke        = { enabled = true, price = 0, percentVehVal = 0.01 },
      bulletproofTyres = { enabled = true, price = 0, percentVehVal = 0.01 },
      extras           = { enabled = true, price = 0, percentVehVal = 0.01 }
    },
  },]]
  AutoExotic = {
    type = "owned",
    job = "mechanic",
    jobManagementRanks = {4},
    logo = "ls_customs.png",
    commission = 0, -- %, 10 = 10%
    locations = {
      {
        coords = vector3(557.08, -183.54, 54.51),
        size = 6.5,
        showBlip = true,
      },
      {
        coords = vector3(555.67, -190.85, 54.51),
        size = 3.0,
        showBlip = false,
        employeeOnly = false,
      }
    },
    blip = {
      id = 446,
      color = 3,
      scale = 0.7
    },
    mods = {
      repair           = { enabled = true, price = 0, percentVehVal = 0.01 },
      performance      = { enabled = true, price = 0, percentVehVal = 0.01, priceMult = 0.1 },
      cosmetics        = { enabled = true, price = 0, percentVehVal = 0.01, priceMult = 0.1 },
      stance           = { enabled = false, price = 0, percentVehVal = 0.01 },
      respray          = { enabled = true, price = 0, percentVehVal = 0.01 },
      wheels           = { enabled = true, price = 0, percentVehVal = 0.01, priceMult = 0.1 },
      neonLights       = { enabled = false, price = 0, percentVehVal = 0.01 },
      headlights       = { enabled = false, price = 0, percentVehVal = 0.01 },
      tyreSmoke        = { enabled = false, price = 0, percentVehVal = 0.01 },
      bulletproofTyres = { enabled = false, price = 0, percentVehVal = 0.01 },
      extras           = { enabled = true, price = 0, percentVehVal = 0.01 }
    },
    tuning = {
      engineSwaps      = { enabled = true, requiresItem = true },
      drivetrains      = { enabled = true, requiresItem = true },
      turbocharging    = { enabled = false, requiresItem = true },
      tyres            = { enabled = true, requiresItem = true },
      brakes           = { enabled = true, requiresItem = true },
      driftTuning      = { enabled = false, requiresItem = true },
      gearboxes        = { enabled = true, requiresItem = true },
    },
    -- carLifts = { -- only usable by employees
    --   vector4(555.61, -190.76, 54.51, 269.56)
    -- },
    -- shops = {
    --   {
    --     name = "Servicing Supplies",
    --     coords = vector3(0, 0, 0),
    --     size = 2.0,
    --     usePed = false,
    --     pedModel = "s_m_m_lathandy_01",
    --     marker = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
    --     items = {
    --       { name = "engine_oil", label = "Engine Oil", price = 50 },
    --       { name = "tyre_replacement", label = "Tyre Replacement", price = 20 },
    --       { name = "clutch_replacement", label = "Clutch Replacement", price = 3000 },
    --       { name = "air_filter", label = "Air Filter", price = 300 },
    --       { name = "spark_plug", label = "Spark Plug", price = 100 },
    --       { name = "suspension_parts", label = "Suspension Parts", price = 20 },
    --       { name = "brakepad_replacement", label = "Brakepad Replacement", price = 10 },
    --     },
    --   },
    --   {
    --     name = "Advanced Upgrades",
    --     coords = vector3(-343.79, -139.92, 39.01),
    --     size = 2.0,
    --     usePed = false,
    --     pedModel = "s_m_m_lathandy_01",
    --     marker = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
    --     items = {
    --       { name = "turbocharger", label = "Turbo Charger", price = 200 },
    --       { name = "v8_engine", label = "V8 Engine Upgrade", price = 40000 },
    --       { name = "ceramic_brakes", label = "Ceramic Brakes", price = 100 },
    --     },
    --   }
    -- },
    -- stashes = {
    --   {
    --     name = "Parts Bin",
    --     coords = vector3(-339.24, -132.2, 39.01),
    --     size = 2.0,
    --     usePed = false,
    --     pedModel = "s_m_m_lathandy_01",
    --     marker = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
    --     slots = 10,
    --     weight = 000,
    --   },
    -- }
  },

  HayesAuto = {
    type = "owned",
    job = "mechanic2",
    jobManagementRanks = {4},
    logo = "ls_customs.png",
    commission = 0, -- %, 10 = 10%
    locations = {
      {
        coords = vector3(268.67, -1810.53, 26.24),
        size = 6.5,
        showBlip = true,
      },
      {
        coords = vector3(272.52, -1813.94, 26.24),
        size = 3.0,
        showBlip = false,
        employeeOnly = false,
      }
    },
    blip = {
      id = 446,
      color = 3,
      scale = 0.7
    },
    mods = {
      repair           = { enabled = true, price = 0, percentVehVal = 0.01 },
      performance      = { enabled = true, price = 0, percentVehVal = 0.01, priceMult = 0.1 },
      cosmetics        = { enabled = true, price = 0, percentVehVal = 0.01, priceMult = 0.1 },
      stance           = { enabled = false, price = 0, percentVehVal = 0.01 },
      respray          = { enabled = true, price = 0, percentVehVal = 0.01 },
      wheels           = { enabled = true, price = 0, percentVehVal = 0.01, priceMult = 0.1 },
      neonLights       = { enabled = false, price = 0, percentVehVal = 0.01 },
      headlights       = { enabled = false, price = 0, percentVehVal = 0.01 },
      tyreSmoke        = { enabled = false, price = 0, percentVehVal = 0.01 },
      bulletproofTyres = { enabled = false, price = 0, percentVehVal = 0.01 },
      extras           = { enabled = true, price = 0, percentVehVal = 0.01 }
    },
    tuning = {
      engineSwaps      = { enabled = true, requiresItem = true },
      drivetrains      = { enabled = true, requiresItem = true },
      turbocharging    = { enabled = false, requiresItem = true },
      tyres            = { enabled = true, requiresItem = true },
      brakes           = { enabled = true, requiresItem = true },
      driftTuning      = { enabled = false, requiresItem = true },
      gearboxes        = { enabled = true, requiresItem = true },
    },
    -- carLifts = { -- only usable by employees
    --   vector4(0, 0, 0, 0)
    -- },
    -- shops = {
    --   {
    --     name = "Servicing Supplies",
    --     coords = vector3(0, 0, 0),
    --     size = 2.0,
    --     usePed = false,
    --     pedModel = "s_m_m_lathandy_01",
    --     marker = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
    --     items = {
    --       { name = "engine_oil", label = "Engine Oil", price = 50 },
    --       { name = "tyre_replacement", label = "Tyre Replacement", price = 20 },
    --       { name = "clutch_replacement", label = "Clutch Replacement", price = 3000 },
    --       { name = "air_filter", label = "Air Filter", price = 300 },
    --       { name = "spark_plug", label = "Spark Plug", price = 100 },
    --       { name = "suspension_parts", label = "Suspension Parts", price = 20 },
    --       { name = "brakepad_replacement", label = "Brakepad Replacement", price = 10 },
    --     },
    --   },
    --   {
    --     name = "Advanced Upgrades",
    --     coords = vector3(-343.79, -139.92, 39.01),
    --     size = 2.0,
    --     usePed = false,
    --     pedModel = "s_m_m_lathandy_01",
    --     marker = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
    --     items = {
    --       { name = "turbocharger", label = "Turbo Charger", price = 200 },
    --       { name = "v8_engine", label = "V8 Engine Upgrade", price = 40000 },
    --       { name = "ceramic_brakes", label = "Ceramic Brakes", price = 100 },
    --     },
    --   }
    -- },
    -- stashes = {
    --   {
    --     name = "Parts Bin",
    --     coords = vector3(-339.24, -132.2, 39.01),
    --     size = 2.0,
    --     usePed = false,
    --     pedModel = "s_m_m_lathandy_01",
    --     marker = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
    --     slots = 10,
    --     weight = 000,
    --   },
    -- }
  },

RexAuto = {
    type = "owned",
    job = "mechanic3",
    jobManagementRanks = {4},
    logo = "ls_customs.png",
    commission = 0, -- %, 10 = 10%
    locations = {
      {
        coords = vector3(2526.43, 2635.91, 37.34),
        size = 6.5,
        showBlip = true,
      },
      {
        coords = vector3(2523.78, 2631.33, 37.34),
        size = 3.0,
        showBlip = false,
        employeeOnly = false,
      }
    },
    blip = {
      id = 446,
      color = 3,
      scale = 0.7
    },
    mods = {
      repair           = { enabled = true, price = 0, percentVehVal = 0.01 },
      performance      = { enabled = true, price = 0, percentVehVal = 0.01, priceMult = 0.1 },
      cosmetics        = { enabled = true, price = 0, percentVehVal = 0.01, priceMult = 0.1 },
      stance           = { enabled = false, price = 0, percentVehVal = 0.01 },
      respray          = { enabled = true, price = 0, percentVehVal = 0.01 },
      wheels           = { enabled = true, price = 0, percentVehVal = 0.01, priceMult = 0.1 },
      neonLights       = { enabled = false, price = 0, percentVehVal = 0.01 },
      headlights       = { enabled = false, price = 0, percentVehVal = 0.01 },
      tyreSmoke        = { enabled = false, price = 0, percentVehVal = 0.01 },
      bulletproofTyres = { enabled = false, price = 0, percentVehVal = 0.01 },
      extras           = { enabled = true, price = 0, percentVehVal = 0.01 }
    },
    tuning = {
      engineSwaps      = { enabled = true, requiresItem = true },
      drivetrains      = { enabled = true, requiresItem = true },
      turbocharging    = { enabled = false, requiresItem = true },
      tyres            = { enabled = true, requiresItem = true },
      brakes           = { enabled = true, requiresItem = true },
      driftTuning      = { enabled = false, requiresItem = true },
      gearboxes        = { enabled = true, requiresItem = true },
    },
    -- carLifts = { -- only usable by employees
    --   vector4(0, 0, 0, 0)
    -- },
    -- shops = {
    --   {
    --     name = "Servicing Supplies",
    --     coords = vector3(0, 0, 0),
    --     size = 2.0,
    --     usePed = false,
    --     pedModel = "s_m_m_lathandy_01",
    --     marker = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
    --     items = {
    --       { name = "engine_oil", label = "Engine Oil", price = 50 },
    --       { name = "tyre_replacement", label = "Tyre Replacement", price = 20 },
    --       { name = "clutch_replacement", label = "Clutch Replacement", price = 3000 },
    --       { name = "air_filter", label = "Air Filter", price = 300 },
    --       { name = "spark_plug", label = "Spark Plug", price = 100 },
    --       { name = "suspension_parts", label = "Suspension Parts", price = 20 },
    --       { name = "brakepad_replacement", label = "Brakepad Replacement", price = 10 },
    --     },
    --   },
    --   {
    --     name = "Advanced Upgrades",
    --     coords = vector3(-343.79, -139.92, 39.01),
    --     size = 2.0,
    --     usePed = false,
    --     pedModel = "s_m_m_lathandy_01",
    --     marker = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
    --     items = {
    --       { name = "turbocharger", label = "Turbo Charger", price = 200 },
    --       { name = "v8_engine", label = "V8 Engine Upgrade", price = 40000 },
    --       { name = "ceramic_brakes", label = "Ceramic Brakes", price = 100 },
    --     },
    --   }
    -- },
    -- stashes = {
    --   {
    --     name = "Parts Bin",
    --     coords = vector3(-339.24, -132.2, 39.01),
    --     size = 2.0,
    --     usePed = false,
    --     pedModel = "s_m_m_lathandy_01",
    --     marker = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
    --     slots = 10,
    --     weight = 000,
    --   }
    -- }
  },

Raceauto = {
    type = "owned",
    job = "raceauto",
    jobManagementRanks = {4},
    logo = "ls_customs.png",
    commission = 0, -- %, 10 = 10%
    locations = {
      {
        coords = vector3(145.05, -3030.26, 6.44),
        size = 6.5,
        showBlip = true,
      },
      {
        coords = vector3(135.96, -3030.89, 6.43),
        size = 3.0,
        showBlip = false,
        employeeOnly = false,
      },
      {
        coords = vector3(125.02, -3047.55, 6.43),
        size = 3.0,
        showBlip = false,
        employeeOnly = false,
      }
    },
    blip = {
      id = 446,
      color = 3,
      scale = 0.7
    },
    mods = {
      repair           = { enabled = true, price = 0, percentVehVal = 0.01 },
      performance      = { enabled = true, price = 0, percentVehVal = 0.01, priceMult = 1.3 },
      cosmetics        = { enabled = true, price = 0, percentVehVal = 0.01, priceMult = 0.1 },
      stance           = { enabled = true, price = 0, percentVehVal = 0.01 },
      respray          = { enabled = false, price = 0, percentVehVal = 0.01 },
      wheels           = { enabled = false, price = 0, percentVehVal = 0.01, priceMult = 0.1 },
      neonLights       = { enabled = true, price = 0, percentVehVal = 0.01 },
      headlights       = { enabled = true, price = 0, percentVehVal = 0.01 },
      tyreSmoke        = { enabled = false, price = 0, percentVehVal = 0.01 },
      bulletproofTyres = { enabled = false, price = 0, percentVehVal = 0.01 },
      extras           = { enabled = true, price = 0, percentVehVal = 0.01 }
    },
    tuning = {
      engineSwaps      = { enabled = true, requiresItem = true },
      drivetrains      = { enabled = false, requiresItem = true },
      turbocharging    = { enabled = true, requiresItem = true },
      tyres            = { enabled = true, requiresItem = true },
      brakes           = { enabled = false, requiresItem = true },
      driftTuning      = { enabled = true, requiresItem = true },
      gearboxes        = { enabled = false, requiresItem = true },
    },
    -- carLifts = { -- only usable by employees
    --   vector4(0, 0, 0, 0)
    -- },
    -- shops = {
    --   {
    --     name = "Servicing Supplies",
    --     coords = vector3(0, 0, 0),
    --     size = 2.0,
    --     usePed = false,
    --     pedModel = "s_m_m_lathandy_01",
    --     marker = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
    --     items = {
    --       { name = "engine_oil", label = "Engine Oil", price = 50 },
    --       { name = "tyre_replacement", label = "Tyre Replacement", price = 20 },
    --       { name = "clutch_replacement", label = "Clutch Replacement", price = 3000 },
    --       { name = "air_filter", label = "Air Filter", price = 300 },
    --       { name = "spark_plug", label = "Spark Plug", price = 100 },
    --       { name = "suspension_parts", label = "Suspension Parts", price = 20 },
    --       { name = "brakepad_replacement", label = "Brakepad Replacement", price = 10 },
    --     },
    --   },
    --   {
    --     name = "Advanced Upgrades",
    --     coords = vector3(-343.79, -139.92, 39.01),
    --     size = 2.0,
    --     usePed = false,
    --     pedModel = "s_m_m_lathandy_01",
    --     marker = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
    --     items = {
    --       { name = "turbocharger", label = "Turbo Charger", price = 200 },
    --       { name = "v8_engine", label = "V8 Engine Upgrade", price = 40000 },
    --       { name = "ceramic_brakes", label = "Ceramic Brakes", price = 100 },
    --     },
    --   }
    -- },
    -- stashes = {
    --   {
    --     name = "Parts Bin",
    --     coords = vector3(-339.24, -132.2, 39.01),
    --     size = 2.0,
    --     usePed = false,
    --     pedModel = "s_m_m_lathandy_01",
    --     marker = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
    --     slots = 10,
    --     weight = 000,
    --   }
    -- }
  }
}


-- Add electric vehicles to disable combustion engine features
-----------------------------------------------------------------------
-- PLEASE NOTE: In b3258 (Bottom Dollar Bounties) and newer, electric
-- vehicles are detected automatically, so this list is not used! 
Config.ElectricVehicles = {
  "Airtug",     "buffalo5",   "caddy",
  "Caddy2",     "caddy3",     "coureur",
  "cyclone",    "cyclone2",   "imorgon",
  "inductor",   "iwagen",     "khamelion",
  "metrotrain", "minitank",   "neon",
  "omnisegt",   "powersurge", "raiden",
  "rcbandito",  "surge",      "tezeract",
  "virtue",     "vivanite",   "voltic",
  "voltic2",
}

-- Nerd options
Config.DisableSound = false
Config.AutoRunSQL = true
Config.Debug = false