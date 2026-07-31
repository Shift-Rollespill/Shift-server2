Config = {}

-- Integrations (recommended to leave as "auto")
Config.Framework = "Qbox" -- or "QBCore", "Qbox", "ESX"
Config.Inventory = "ox_inventory" -- or "ox_inventory", "qb-inventory", "esx_inventory", "codem-inventory", "qs-inventory"
Config.Notifications = "ox_lib" -- or "default", "ox_lib", "lation_ui", "ps-ui", "okokNotify", "nox_notify"
Config.ProgressBar = "ox-bar" -- or "ox-circle", "ox-bar", "lation_ui", "qb"
Config.SkillCheck = "ox" -- or "ox", "qb", "lation_ui"
Config.DrawText = "ox_lib" -- or "jg-textui", "ox_lib", "okokTextUI", "ps-ui", "lation_ui", "qb"
Config.SocietyBanking = "shift_banking" -- or "okokBanking", "fd_banking", "Renewed-Banking", "tgg-banking", "wasabi_banking", "qb-banking", "qb-management", "esx_addonaccount"
Config.Menus = "ox" -- or "ox", "lation_ui"

-- Localisation
Config.Locale = "no"
Config.NumberAndDateFormat = "nb-NO"
Config.Currency = "NOK"

-- Set to false to use built-in job system
Config.UseFrameworkJobs = true

-- Mechanic Tablet
Config.UseTabletCommand = false -- Tablet is bought from the mechanic equipment shop.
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
Config.NitrousExchange = {
  enabled = true,
  sellPrice = 1200, -- Cash paid for one empty bottle.
  refillPrice = 2600, -- Cash cost to exchange one empty bottle for one filled bottle.
  locations = {
    {
      coords = vector3(545.052, -178.279, 53.877),
      size = vector3(1.5, 1.5, 2.0),
      rotation = 0.0,
      distance = 2.0,
    },
  }
}

-- Stancing
Config.StanceMinSuspensionHeight = -0.3
Config.StanceMaxSuspensionHeight = 0.3
Config.StanceMinCamber = 0.0
Config.StanceMaxCamber = 0.5
Config.StanceMinTrackWidth = 0.5
Config.StanceMaxTrackWidth = 1.25
Config.StanceNearbyVehiclesFreqMs = 500

-- Repairs
Config.AllowFixingAtOwnedMechanicsIfNoOneOnDuty = false
Config.DuctTapeMinimumEngineHealth = 100.0
Config.DuctTapeEngineHealthIncrease = 150.0

-- Tuning
Config.TuningGiveInstalledItemBackOnRemoval = false

-- Locations
Config.UseCarLiftPrompt = "[E] Bruk billoft"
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
Config.SmoothFirstGear = false

-- If using a manual gearbox, show a notification with key binds when high RPMs 
-- have been detected for too long
Config.ManualHighRPMNotifications = true

-- Misc
Config.UniqueBlips = true
Config.ModsPricesAsPercentageOfVehicleValue = false -- Vehicle prices are not the balancing source for this server economy.
Config.AdminsHaveEmployeePermissions = false -- admins can use tablet & interact with mechanics like an owner
Config.MechanicEmployeesCanSelfServiceMods = false -- set to true to allow mechanic employees to bypass the "place order" system at their own mechanic
Config.FullRepairAdminCommand = "vfix"
Config.MechanicAdminCommand = "mechanicadmin"
Config.ChangePlateDuringPreview = "PREVIEW"
Config.RequireManagementForOrderDeletion = true
Config.UseCustomNamesInTuningMenu = false
Config.DisableNoPaymentOptionForEmployees = true
Config.MechanicCommissionDistribution = true -- Split configured mechanic commission through shift_nav.

-- Mechanic Locations
Config.MechanicLocations = {
  auto_bodyshop = {
    type = "owned",
    label = "Auto Bodyshop",
    job = "mechanic",
    jobManagementRanks = {4},
    logo = "ls_customs.png",
    commission = 10, -- %, redistributed through shift_nav for public services.
    locations = {
      {
        coords = vector3(545.387, -185.184, 53.877),
        size = 6.5,
        showBlip = true,
      },
      {
        coords = vector3(545.052, -178.279, 53.877),
        size = 3.0,
        showBlip = false,
        employeeOnly = false,
      },
      {
        coords = vector3(535.472, -168.036, 53.877),
        size = 3.0,
        showBlip = false,
        employeeOnly = false,
      }
    },
    blip = {
      id = 446,
      color = 47,
      scale = 0.7
    },
    mods = {
      repair      = { enabled = true, price = 2800, percentVehVal = 0.012 },
      performance = { enabled = true, price = 5200, percentVehVal = 0.025, priceMult = 0.28 },
      cosmetics   = { enabled = true, price = 1800, percentVehVal = 0.010, priceMult = 0.18 },
      stance      = { enabled = true, price = 2600, percentVehVal = 0.012 },
      respray     = { enabled = true, price = 2200, percentVehVal = 0.011 },
      wheels      = { enabled = true, price = 3000, percentVehVal = 0.014, priceMult = 0.18 },
      neonLights  = { enabled = true, price = 1800, percentVehVal = 0.008 },
      headlights  = { enabled = true, price = 1500, percentVehVal = 0.006 },
      tyreSmoke   = { enabled = true, price = 1200, percentVehVal = 0.005 },
      bulletproofTyres = { enabled = false, price = 0, percentVehVal = 0.0 },
      extras      = { enabled = true, price = 1000, percentVehVal = 0.004 }
    },
    tuning = {
      engineSwaps      = { enabled = true, requiresItem = true },
      drivetrains      = { enabled = false, requiresItem = true },
      turbocharging    = { enabled = true, requiresItem = true },
      tyres            = { enabled = true, requiresItem = true },
      brakes           = { enabled = true, requiresItem = true },
      driftTuning      = { enabled = true, requiresItem = true },
      gearboxes        = { enabled = true, requiresItem = true },
    },
    stashes = {
      {
        name = "Delekasse",
        coords = vector3(535.472, -168.036, 53.877),
        size = 2.0,
        usePed = false,
        pedModel = "s_m_m_lathandy_01",
        marker = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
        slots = 10,
        weight = 50000,
      },
    }
  },
  mechanic2 = {
    type = "owned",
    label = "Auto Repairs",
    job = "mechanic2",
    jobManagementRanks = {4},
    logo = "ls_customs.png",
    commission = 10,
    locations = {
      {
        coords = vector3(1180.202, 2639.327, 37.191),
        size = 6.5,
        showBlip = true,
      },
      {
        coords = vector3(1185.252, 2639.348, 37.191),
        size = 3.0,
        showBlip = false,
        employeeOnly = false,
      },
      {
        coords = vector3(1174.983, 2639.283, 37.191),
        size = 3.0,
        showBlip = false,
        employeeOnly = false,
      }
    },
    blip = {
      id = 446,
      color = 47,
      scale = 0.7
    },
    mods = {
      repair      = { enabled = true, price = 2800, percentVehVal = 0.012 },
      performance = { enabled = true, price = 5200, percentVehVal = 0.025, priceMult = 0.28 },
      cosmetics   = { enabled = true, price = 1800, percentVehVal = 0.010, priceMult = 0.18 },
      stance      = { enabled = true, price = 2600, percentVehVal = 0.012 },
      respray     = { enabled = true, price = 2200, percentVehVal = 0.011 },
      wheels      = { enabled = true, price = 3000, percentVehVal = 0.014, priceMult = 0.18 },
      neonLights  = { enabled = true, price = 1800, percentVehVal = 0.008 },
      headlights  = { enabled = true, price = 1500, percentVehVal = 0.006 },
      tyreSmoke   = { enabled = true, price = 1200, percentVehVal = 0.005 },
      bulletproofTyres = { enabled = false, price = 0, percentVehVal = 0.0 },
      extras      = { enabled = true, price = 1000, percentVehVal = 0.004 }
    },
    tuning = {
      engineSwaps      = { enabled = true, requiresItem = true },
      drivetrains      = { enabled = false, requiresItem = true },
      turbocharging    = { enabled = true, requiresItem = true },
      tyres            = { enabled = true, requiresItem = true },
      brakes           = { enabled = true, requiresItem = true },
      driftTuning      = { enabled = true, requiresItem = true },
      gearboxes        = { enabled = true, requiresItem = true },
    },
    stashes = {
      {
        name = "Delekasse",
        coords = vector3(1175.22, 2635.43, 37.83),
        size = 2.0,
        usePed = false,
        pedModel = "s_m_m_lathandy_01",
        marker = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
        slots = 100,
        weight = 10000000,
      },
    }
  },
  statens_vegvesen = {
    type = "owned",
    label = "Statens vegvesen",
    job = "statensvegvesen",
    jobManagementRanks = {4},
    logo = "ls_customs.png",
    commission = 10,
    locations = {
      {
        coords = vector3(-1091.339, -1259.834, 4.738),
        size = 6.5,
        showBlip = false,
      }
    },
    mods = {
      repair      = { enabled = true, price = 2400, percentVehVal = 0.010 },
      performance = { enabled = false, price = 0, percentVehVal = 0.0, priceMult = 0.0 },
      cosmetics   = { enabled = false, price = 0, percentVehVal = 0.0, priceMult = 0.0 },
      stance      = { enabled = false, price = 0, percentVehVal = 0.0 },
      respray     = { enabled = false, price = 0, percentVehVal = 0.0 },
      wheels      = { enabled = false, price = 0, percentVehVal = 0.0, priceMult = 0.0 },
      neonLights  = { enabled = false, price = 0, percentVehVal = 0.0 },
      headlights  = { enabled = false, price = 0, percentVehVal = 0.0 },
      tyreSmoke   = { enabled = false, price = 0, percentVehVal = 0.0 },
      bulletproofTyres = { enabled = false, price = 0, percentVehVal = 0.0 },
      extras      = { enabled = false, price = 0, percentVehVal = 0.0 }
    },
    tuning = {
      engineSwaps      = { enabled = false, requiresItem = true },
      drivetrains      = { enabled = false, requiresItem = true },
      turbocharging    = { enabled = false, requiresItem = true },
      tyres            = { enabled = false, requiresItem = true },
      brakes           = { enabled = false, requiresItem = true },
      driftTuning      = { enabled = false, requiresItem = true },
      gearboxes        = { enabled = false, requiresItem = true },
    }
  },
  self_service = {
    type = "self-service",
    label = "Selvbetjent verksted",
    locations = {
      {
        coords = vector3(-210.921, -1323.621, 30.282),
        size = 5.0,
        showBlip = false,
      } 
    },
    mods = {
      repair      = { enabled = true, price = 6500, percentVehVal = 0.025 },
      performance = { enabled = true, price = 9000, percentVehVal = 0.040, priceMult = 0.34 },
      cosmetics   = { enabled = true, price = 3200, percentVehVal = 0.016, priceMult = 0.22 },
      stance      = { enabled = true, price = 4400, percentVehVal = 0.020 },
      respray     = { enabled = true, price = 3800, percentVehVal = 0.018 },
      wheels      = { enabled = true, price = 5000, percentVehVal = 0.022, priceMult = 0.22 },
      neonLights  = { enabled = true, price = 3000, percentVehVal = 0.012 },
      headlights  = { enabled = true, price = 2600, percentVehVal = 0.010 },
      tyreSmoke   = { enabled = true, price = 2200, percentVehVal = 0.008 },
      bulletproofTyres = { enabled = false, price = 0, percentVehVal = 0.0 },
      extras      = { enabled = true, price = 1800, percentVehVal = 0.006 }
    },
    tuning = {
      engineSwaps      = { enabled = true, requiresItem = false },
      drivetrains      = { enabled = false, requiresItem = false },
      turbocharging    = { enabled = true, requiresItem = false },
      tyres            = { enabled = true, requiresItem = false },
      brakes           = { enabled = true, requiresItem = false },
      driftTuning      = { enabled = true, requiresItem = false },
      gearboxes        = { enabled = true, requiresItem = false },
    }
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
Config.DebugZones = false

-- Logging
-- Choose destination(s) per log type: "console", "ox_lib", or "discord".
-- Set enabled = false, or destinations = false, to disable a log type.
-- Discord webhook URLs are set in config.webhooks.lua.
-- Learn more: https://docs.jgscripts.com/mechanic/debug-and-event-logging
Config.Logs = {
  LOG = {
    enabled = true,
    destinations = { "console" }
  },
  EVENT = {
    enabled = true,
    destinations = { "ox_lib" }
  },
  SECURITY = {
    enabled = true,
    destinations = { "console", "ox_lib" }
  }
}
