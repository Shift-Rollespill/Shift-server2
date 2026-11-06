-----------------------------------------------------------------------------------
-- WAIT! Before editing this file manually, try our new easy configuration tool! --
--            https://configurator.jgscripts.com/advanced-garages                --
-----------------------------------------------------------------------------------
Config = {}

-- Localisation
Config.Locale = "no" -- locales/no.lua
Config.NumberAndDateFormat = "nb-NO"
Config.Currency = "NOK"

-- Framework & Integrations
Config.Framework = "Qbox" -- or "QBCore", "Qbox", "ESX"
Config.FuelSystem = "cdn-fuel" -- or "LegacyFuel", "ps-fuel", "lj-fuel", "ox_fuel", "cdn-fuel", "hyon_gas_station", "okokGasStation", "nd_fuel", "myFuel", "ti_fuel", "Renewed-Fuel", "rcore_fuel", "lc_fuel", "none"
Config.VehicleKeys = "qb-vehiclekeys" -- or "qb-vehiclekeys", "MrNewbVehicleKeys", "jaksam-vehicles-keys", "jc_vehiclekeys", "qs-vehiclekeys", "mk_vehiclekeys", "wasabi_carlock", "cd_garage", "okokGarage", "t1ger_keys", "Renewed", "tgiann-hotwire" "none"
Config.Notifications = "ox_lib" -- or "default", "RxNotify", "okokNotify", "ox_lib", "ps-ui"
Config.Banking = "shift_banking" -- or "RxBanking", "qb-banking", "qb-management", "esx_addonaccount", "Renewed-Banking", "okokBanking", "fd_banking", "tgg-banking"
Config.Gangs = "auto" -- "qb-gangs", "rcore_gangs"

-- Draw text UI prompts (key binding control IDs here: https://docs.fivem.net/docs/game-references/controls/)
Config.DrawText = "ox_lib" -- or "jg-textui", "qb-DrawText", "okokTextUI", "ox_lib", "ps-ui"
Config.OpenGarageKeyBind = 38
Config.OpenGaragePrompt = "[E] Åpne garasje"
Config.OpenImpoundKeyBind = 38
Config.OpenImpoundPrompt = "Åpne inntauing"
Config.InsertVehicleKeyBind = 38
Config.InsertVehiclePrompt = "[E] Parker kjøretøy"
Config.ExitInteriorKeyBind = 38
Config.ExitInteriorPrompt = "[E] Gå ut av garasje"

-- Target
Config.UseTarget = false
Config.Target = "ox_target" -- or "qb-target"
Config.TargetPed = "s_m_y_valet_01"

-- Radial
Config.UseRadialMenu = false
Config.RadialMenu = "ox_lib"

-- Little vehicle preview images in the garage UI - learn more/add custom images: https://docs.jgscripts.com/advanced-garages/vehicle-images
Config.ShowVehicleImages = true
Config.UseJGVehicleStudio = true
Config.JGVehicleStudioImageSet = "default"

-- Vehicle Spawning & Storing
Config.DoNotSpawnInsideVehicle = false
Config.SaveVehicleDamage = true -- Save and apply body and engine damage when taking the vehicle out a garage
Config.AdvancedVehicleDamage = true -- use Kiminaze's VehicleDeformation
Config.SaveVehiclePropsOnInsert = true
Config.CheckVehicleModel = true -- Extra security

-- If you don't know what this means, don't touch this
-- If you know what this means, I do recommend enabling it but be aware you may experience reliability issues on more populated servers
-- Having significant issues? I beg you to just set it back to false before opening a ticket with us
-- HIGHLY recommended that you set Config.DoNotSpawnInsideVehicle = false if you decide to enable this
-- Want to read my rant about server spawned vehicles? https://docs.jgscripts.com/advanced-garages/misc/why-are-you-not-using-createvehicleserversetter-by-default
Config.SpawnVehiclesWithServerSetter = false

-- Vehicle Transfers
Config.GarageVehicleTransferCost = 5000 -- Cost to transfer between garages
Config.TransferHidePlayerNames = false
Config.EnableTransfers = {
  betweenGarages = true,
  betweenPlayers = true
}
Config.DisableTransfersToUnregisteredGarages = false -- Potential hacking protection for vigilant servers - unregistered garages are ones created via events in third-party script integrations, such as housing scripts, and therefore could be prone to script kiddie attacks.

-- Prevent vehicle duplication
-- Learn more: https://docs.jgscripts.com/advanced-garages/vehicle-duplication-prevention
Config.AllowInfiniteVehicleSpawns = false -- Public & private garages
Config.JobGaragesAllowInfiniteVehicleSpawns = false -- Job garages
Config.GangGaragesAllowInfiniteVehicleSpawns = false -- Gang garages
Config.GarageVehicleReturnCost = 2500 -- "towing" tax if not placed back in garage after server restart; or if destroyed or underwater while left out
Config.GarageVehicleReturnCostSocietyFund = false -- Job name of society fund to pay return fees into (optional)

-- Public Garages
Config.GarageShowBlips = true
Config.GarageUniqueBlips = false
Config.GarageUniqueLocations = true
Config.GarageEnableInteriors = true
Config.GarageLocations = { -- IMPORTANT - Every garage name must be unique
["Oslo Torg"] = { -- If you change the name of this garage from Legion Square, you must change the default value of `garage_id` to the same name in the SQL table `players_vehicles`
coords = vector3(215.09, -805.17, 30.81),
spawn = {vector4(216.84, -802.02, 30.78, 69.82), vector4(218.09, -799.42, 30.76, 66.17), vector4(219.29, -797.23, 30.75, 65.4), vector4(219.59, -794.44, 30.75, 69.35), vector4(220.63, -792.03, 30.75, 63.76), vector4(206.81, -798.35, 30.99, 248.53)}, --  you can add multiple spawn locations into a table
distance = 15,
type = "car",
hideBlip = false,
blip = {
  id = 357,
  color = 15,
  scale = 0.6
},
hideMarkers = true,
markers = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
},
["Ullevål sør"] = {
coords = vector3(273.0, -343.85, 44.91),
spawn = vector4(270.75, -340.51, 44.92, 342.03),
distance = 15,
type = "car",
hideBlip = false,
blip = {
  id = 357,
  color = 15,
  scale = 0.6
},
hideMarkers = true,
markers = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
},
["Jernia Grønland parkering"] = {
coords = vector3(14.66, -1728.52, 29.3),
spawn = vector4(23.93, -1722.9, 29.3, 310.58),
distance = 15,
type = "car",
hideBlip = false,
blip = {
  id = 357,
  color = 15,
  scale = 0.6
},
hideMarkers = true,
markers = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
},
["Ensjø parkering"] = {
coords = vector3(1032.84, -765.1, 58.18),
spawn = vector4(1023.2, -764.27, 57.96, 319.66),
distance = 15,
type = "car",
hideBlip = false,
blip = {
  id = 357,
  color = 15,
  scale = 0.6
},
hideMarkers = true,
markers = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
},
["Sandvika sør parkeringsplass"] = {
coords = vector3(-2961.58, 375.93, 15.02),
spawn = vector4(-2964.96, 372.07, 14.78, 86.07),
distance = 15,
type = "car",
hideBlip = false,
blip = {
  id = 357,
  color = 15,
  scale = 0.6
},
hideMarkers = true,
markers = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
},

['Lillestrøm sør parkeringsplass'] = {
coords = vector3(614.3709, 2730.8711, 41.6683),
spawn = vector4(618.0836, 2724.0322, 41.5920, 3.7431),
distance = 12,
type = 'car',
hideBlip = false,
blip = {
  id = 357,
  color = 15,
  scale = 0.6
},
},
['Majorstuen'] = {
coords = vector3(-667.98, -171.9, 37.68),
spawn = vector4(-668.53, -172.24, 37.68, 120.42),
distance = 6,
type = 'car',
hideBlip = false,
blip = {
  id = 357,
  color = 15,
  scale = 0.6
},
},

['Premium Deluxe Motorsport kundeparkering'] = {
coords = vector3(-56.168, -1116.927, 25.839),
spawn = vector4(-56.168, -1116.927, 25.839, 5.165),
distance = 5,
type = 'car',
hideBlip = false,
blip = {
  id = 357,
  color = 15,
  scale = 0.6
},
},

['Frogner'] = {
coords = vector3(-1562.7432, -256.1815, 48.2770),
spawn = vector4(-1561.8591, -254.9854, 48.2771, 153.2968),
distance = 9,
type = 'car',
hideBlip = false,
blip = {
  id = 357,
  color = 15,
  scale = 0.6
},
},
["Kjeller sentrum parkeringsplass"] = {
coords = vector3(1461.32, 3739.029, 32.94),
spawn = vector4(1473.783, 3726.973, 33.379, 296.874),
distance = 15,
type = "car",
hideBlip = false,
blip = {
  id = 357,
  color = 15,
  scale = 0.6
},
hideMarkers = true,
markers = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
},
["Bislett sør parkeringsplass"] = {
coords = vector3(365.21, 295.65, 103.46),
spawn = vector4(364.84, 289.73, 103.42, 164.23),
distance = 15,
type = "car",
hideBlip = false,
blip = {
  id = 357,
  color = 15,
  scale = 0.6
},
hideMarkers = true,
markers = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
},
['Jessheim sør parkeringsplass'] = {
coords = vector3(2485.4778, 4119.1533, 37.8048),
spawn = vector4(2483.9609, 4113.1074, 37.8053, 338.8493),
distance = 15,
type = 'car',
hideBlip = false,
blip = {
  id = 357,
  color = 15,
  scale = 0.6
},
},
['Hamar parkeringsplass'] = {
coords = vector3(152.47, 6602.65, 31.98),
spawn = vector4(138.65, 6595.22, 31.25, 223.51),
distance = 15,
type = 'car',
hideBlip = false,
blip = {
  id = 357,
  color = 15,
  scale = 0.6
},
},
["Jessheim parkering"] = {
coords = vector3(1713.06, 4745.32, 41.96),
spawn = vector4(1710.64, 4746.94, 41.95, 90.11),
distance = 15,
type = "car",
hideBlip = false,
blip = {
  id = 357,
  color = 15,
  scale = 0.6
},
hideMarkers = true,
markers = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
},
['Rødt parkeringshus'] = {
coords = vector3(-341.9422, -756.7981, 33.9694),
spawn = vector4(-331.7577, -750.7338, 33.7082, 0.7270),
distance = 30,
type = 'car',
hideBlip = false,
blip = {
  id = 357,
  color = 15,
  scale = 0.6
},
},
["Sjølyst Marina"] = {
coords = vector3(-795.15, -1510.79, 1.6),
spawn = vector4(-798.66, -1507.73, -0.47, 102.23),
distance = 20,
type = "sea",
hideBlip = false,
blip = {
  id = 356,
  color = 15,
  scale = 0.6
},
hideMarkers = true,
markers = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
},
['Hamar sør båthavn'] = {
coords = vector3(-1614.3533, 5259.9248, 3.9993),
spawn = vector4(-1616.5426, 5254.8433, -0.4756, 177.1692),
distance = 20,
type = 'sea',
hideBlip = false,
blip = {
  id = 357,
  color = 15,
  scale = 0.6
},
},
['Helse Sør-Øst kundeparkering'] = {
coords = vector3(296.131, -610.991, 42.747),
spawn = vector4(296.131, -610.991, 42.747, 70.442),
distance = 9,
type = 'car',
hideBlip = true,
blip = {
  id = 357,
  color = 15,
  scale = 0.6
},
},
['Hangar 1, Oslo'] = {
coords = vector3(-1657.8410644531, -3152.8989257813, 13.992039680481),
spawn = vector4(-1657.8410644531, -3152.8989257813, 13.992039680481, 329.66116333008),
distance = 5,
type = 'air',
hideBlip = false,
blip = {
  id = 357,
  color = 15,
  scale = 0.6
},
},
['Oslo Pier parkeringsplass'] = {
coords = vector3(-1604.39453125, -884.55120849609, 9.55748462677),
spawn = vector4(-1598.0316162109, -881.48760986328, 9.7804412841797, 315.13861083984),
distance = 5,
type = 'car',
hideBlip = false,
blip = {
  id = 357,
  color = 15,
  scale = 0.6
},
},
-- Shift 2026-10-26: av – garasjen her er nå shift_bilkjop (felles tjenestebiler + egne biler).
--[==[
['Oslo sykehus ansattparkering'] = {
coords = vector3(329.384, -541.82, 28.581),
spawn = vector4(329.384, -541.82, 28.581, 180.167),
distance = 9,
type = 'car',
hideBlip = true,
blip = {},
},
]==]
["Auto bodyshop Kundeparkering"] = {
coords = vector3(540.748, -136.575, 58.817),
spawn = vector4(540.748, -136.575, 58.817, 181.047),
distance = 13,
type = "car",
hideBlip = false,
blip = {
  id = 357,
  color = 15,
  scale = 0.6
},
},
-- Shift 2026-10-26: av – garasjen her er nå shift_bilkjop (felles tjenestebiler + egne biler).
--[==[
["Oslo politistasjon ansattparkering"] = {
-- Midt mellom de to tilgangspunktene (Config.GarageAccessPoints). Garasjeskriptet
-- avviser åpning når spilleren står lenger enn `distance` fra coords, så begge
-- punktene (11 m unna hver) må ligge innenfor.
coords = vec3(442.297, -984.058, 25.705),
spawn = {vec4(438.59, -991.546, 25.314, 269.315), vec4(445.289, -991.67, 25.315, 268.745), vec4(438.971, -995.467, 25.314, 88.487), vec4(446.416, -995.255, 25.314, 89.534), vec4(438.873, -998.854, 25.314, 90.772), vec4(446.208, -998.734, 25.314, 90.482)},
distance = 25,
type = "car",
hideBlip = true,
blip = {},
hideMarkers = true,
markers = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
},
]==]

["Paragrafen garasje"] = {
coords = vector3(-580.66, -728.48, 26.73),
spawn = vector4(-580.66, -728.48, 26.73, 7.36),
distance = 6,
type = "car",
hideBlip = true,
blip = {},
hideMarkers = true,
markers = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
},
['Oslo-S Parkering'] = {
coords = vector3(-307.232, -986.637, 30.486),
spawn = vector4(-307.232, -986.637, 30.486, 340.1),
distance = 10,
type = 'car',
hideBlip = false,
blip = {
  id = 357,
  color = 15,
  scale = 0.6
},
},
}

-- Ekstra tilgangspunkter: samme garasje (samme kjøretøy) fra flere steder, hvert med egne spawnpunkter.
-- Når denne finnes for en garasje erstatter punktene her garasjens egen coords/spawn (se client/cl-locations.lua).
Config.GarageAccessPoints = {
-- Shift 2026-10-26: av – garasjen her er nå shift_bilkjop (felles tjenestebiler + egne biler).
--[==[
["Oslo politistasjon ansattparkering"] = {
  { -- Sør
    coords = vec3(442.181, -995.218, 25.705),
    spawn = {vec4(438.59, -991.546, 25.314, 269.315), vec4(445.289, -991.67, 25.315, 268.745), vec4(438.971, -995.467, 25.314, 88.487), vec4(446.416, -995.255, 25.314, 89.534), vec4(438.873, -998.854, 25.314, 90.772), vec4(446.208, -998.734, 25.314, 90.482)},
  },
  { -- Nord
    coords = vec3(442.412, -972.898, 25.705),
    spawn = {vec4(446.113, -976.764, 25.445, 90.485), vec4(438.634, -976.473, 25.446, 91.092), vec4(438.564, -973.373, 25.445, 88.384), vec4(438.529, -969.535, 25.446, 89.043)},
  },
},
]==]
}

-- Private Garages
Config.PrivGarageCreateCommand = "privategarages"
Config.PrivGarageCreateJobRestriction = {"realestate"}
Config.PrivGarageEnableInteriors = true
Config.PrivGarageHideBlips = true
Config.PrivGarageBlip = {
  id = 357,
  color = 15,
  scale = 0.6
}

-- Job Garages
Config.JobGarageShowBlips = false
Config.JobGarageSetVehicleCommand = "setjobvehicle" -- admin only
Config.JobGarageRemoveVehicleCommand = "removejobvehicle" -- admin only
Config.JobGarageUniqueBlips = false
Config.JobGarageUniqueLocations = true
Config.JobGarageEnableInteriors = true
Config.JobGarageLocations = { -- IMPORTANT - Every garage name must be unique
-- ["Mechanic"] = {
--   coords = vector3(157.86, -3005.9, 7.03),
--   spawn = vector4(165.26, -3014.94, 5.9, 268.8),
--   distance = 15,
--   job = {"mechanic"},
--   type = "car",
--   hideBlip = false,
--   blip = {
--     id = 357,
--     color = 15,
--     scale = 0.6
--   },
--   hideMarkers = true,
--   markers = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
--   vehiclesType = "owned", -- Use owned vehicles that can anyone in this society can access - more details: https://docs.jgscripts.com/advanced-garages/job-and-gang-garages
-- },



}

-- Gang Garages (QBCore/Qbox only by default)
Config.GangEnableCustomESXIntegration = false -- Set to true if you've added a custom system to cl/sv-functions.lua
Config.GangGarageShowBlips = true
Config.GangGarageSetVehicleCommand = "setgangvehicle" -- admin only
Config.GangGarageRemoveVehicleCommand = "removegangvehicle" -- admin only
Config.GangGarageUniqueBlips = false
Config.GangGarageUniqueLocations = true
Config.GangGarageEnableInteriors = true
Config.GangGarageLocations = { -- IMPORTANT - Every garage name must be unique
  ["The Lost MC"] = {
    coords = vector3(439.18, -1518.48, 29.28),
    spawn = vector4(439.18, -1518.48, 29.28, 139.06),
    distance = 15,
    gang = {"lostmc"},
    type = "car",
    hideBlip = false,
    blip = {
      id = 357,
      color = 15,
      scale = 0.6
    },
    hideMarkers = true,
    markers = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
    vehiclesType = "personal", -- Use personal vehicles
  },
    ["Tangen garasje"] = {
    coords = vector3(-1775.21, 459.12, 127.67),
    spawn = vector4(-1775.21, 459.12, 127.67, 88.62),
    distance = 15,
    gang = {"tangen"},
    type = "car",
    hideBlip = false,
    blip = {
      id = 357,
      color = 15,
      scale = 0.6
    },
    hideMarkers = true,
    markers = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
    vehiclesType = "personal", -- Use personal vehicles
  },
    ["Tangen garasje 2"] = {
    coords = vector3(-1793.83, 433.75, 113.32),
    spawn = vector4(-1793.83, 433.75, 113.32, 182.21),
    distance = 15,
    gang = {"tangen"},
    type = "car",
    hideBlip = false,
    blip = {
      id = 357,
      color = 15,
      scale = 0.6
    },
    hideMarkers = true,
    markers = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
    vehiclesType = "personal", -- Use personal vehicles
  },
    ["Unitk02"] = {
    coords = vector3(-1553.77, 27.72, 57.89),
    spawn = vector4(-1555.97, 22.07, 58.62, 347.31),
    distance = 7,
    gang = {"unitk02"},
    type = "car",
    hideBlip = true,
    blip = {
      id = 357,
      color = 15,
      scale = 0.6
    },
    hideMarkers = true,
    markers = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
    vehiclesType = "personal", -- Use personal vehicles
  },
}

-- Impound
Config.ImpoundCommand = "iv_jg" -- /iv eies av shift_berging (bestiller tauing når Trygg Berging er på vakt, ellers åpnes dette skjemaet)
Config.ImpoundFeesSocietyFund = "police" -- Job name of society fund to pay impound fees into (optional)
Config.ImpoundShowBlips = true
Config.ImpoundUniqueBlips = false
Config.ImpoundTimeOptions = {0, 1, 4, 12, 24, 72, 168} -- in hours
Config.ImpoundLocations = { -- IMPORTANT - Every impound name must be unique
  ["Bergning Inntauing"] = {
    coords = vector3(410.8, -1626.26, 29.29),
    spawn = vector4(408.44, -1630.88, 29.29, 136.88),
    distance = 15,
    type = "car",
    job = {"police"},
    hideBlip = false,
    blip = {
      id = 68,
      color = 15,
      scale = 0.6
    },
    hideMarkers = true,
    markers = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
  },
  ["POLITIETS INNTAUING"] = {
    coords = vector3(1649.71, 3789.61, 34.79),
    spawn = vector4(1643.66, 3798.36, 34.49, 216.16),
    distance = 15,
    type = "car",
    job = {"police"},
    hideBlip = false,
    blip = {
      id = 68,
      color = 15,
      scale = 0.6
    },
    hideMarkers = true,
    markers = { id = 21, size = { x = 0.3, y = 0.3, z = 0.3 }, color = { r = 255, g = 255, b = 255, a = 120 }, bobUpAndDown = 0, faceCamera = 0, rotate = 1, drawOnEnts = 0 },
  }
}

-- Garage Interior
Config.GarageInteriorEntrance = vector4(227.96, -1003.06, -99.0, 0.0)
Config.GarageInteriorCameraCutscene = {
  vector4(227.96, -977.81, -98.99, 0.0), -- from
  vector4(227.96, -1006.96, -98.99, 0.0), -- to (this should be the entrance, or slightly further back from the entrance coords for a better final player transition)
}
Config.GarageInteriorVehiclePositions = {
  vector4(233.000000, -984.000000, -99.410004, 118.000000),
  vector4(233.000000, -988.500000, -99.410004, 118.000000),
  vector4(233.000000, -993.000000, -99.410004, 118.000000),
  vector4(233.000000, -997.500000, -99.410004, 118.000000),
  vector4(233.000000, -1002.000000, -99.410004, 118.000000),
  vector4(223.600006, -979.000000, -99.410004, 235.199997),
  vector4(223.600006, -983.599976, -99.410004, 235.199997),
  vector4(223.600006, -988.200012, -99.410004, 235.199997),
  vector4(223.600006, -992.799988, -99.410004, 235.199997),
  vector4(223.600006, -997.400024, -99.410004, 235.199997),
  vector4(223.600006, -1002.000000, -99.410004, 235.199997),
}

-- Staff Commands
Config.ChangeVehiclePlate = "vplate" -- admin only
Config.DeleteVehicleFromDB = "dvdb" -- admin only
Config.ReturnVehicleToGarage = "vreturn" -- admin only

-- Add your import vehicle's spawn name and desired label here for pretty vehicle names in the garage
-- This is mainly designed for ESX - if you are using QB, do this in shared!
Config.VehicleLabels = {
  ["spawnName"] = "Pretty Vehicle Label"
}

-- Block certain vehicles from being transferred to other players
Config.PlayerTransferBlacklist = {
  "spawnName"
}

Config.AutoRunSQL = true
Config.ReturnToPreviousRoutingBucket = false
Config.HideWatermark = false
Config.__v3Config = true
Config.Debug = false
