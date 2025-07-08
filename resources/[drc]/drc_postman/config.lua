Config = {}

Config.Locale = 'en'
Config.Framework = 'qbcore' --qbcore or esx
Config.Debug = false 
Config.NewESX = false 
Config.RequireJob = false -- if player must have job to use job !
Config.HaveToReturnVehicle = true
Config.qsKeys = false -- If you are using quasar keys then turn this on / REQUIRE HaveToReturnVehicle TRUE !
Config.Job = 'postman' -- Job that player need only if RequireJob = true 
Config.postBox = {'prop_postbox_01a'}
Config.MustCollectMail = 2 -- how many mailboxes player have to search to deliver
Config.VehicleModel = "boxville2"
Config.MenuSystem = 'ox_lib' -- ox_lib or qb-menu
Config.Progress = 'ox_lib'  -- progressbar qbcore or ox_lib
Config.InteractionType = 'target' -- target / textui / 3dtext
Config.FrameworkTarget = 'ox_target' -- ox_target / qb-target / qtarget
Config.TextUI = 'ox_lib' 
Config.FuelType = 'cdn-fuel' -- legacy_fuel / ox_fuel / ps_fuel

Config.Blip = {
  Pos = {133.0846, 96.6472, 82.5077},
  Sprite = 478,
  Display = 4,
  Scale = 1.0, 
  Colour = 28,
  ShortRange = true,
  Name = "PostMan Jobb"
}

Config.PostVehicleSpawn = vector3(116.5942, 99.3684, 80.9223)
Config.Offset = vec3(0.0, 0.0, 0.0) -- offset insert package 3DTEXT !
Config.OffsetCheckMail = vec3(0.0, 0.0, 0.0) -- offset Check package 3DTEXT !
Config.Heading = 253.9421

Config.Models = { [`prop_postbox_01a`] = true } 

Config.NPCCoords = vector3(133.0846, 96.6472, 82.5077)
Config.NPCHeading = 165.9935


Config.Reward = {
  MinReward = 800,
  MaxReward = 2000 
}


Config.Locations = {
  {coords = vector3(-1922.0983, 160.1223, 83.8420), heading = 299.73979},
  {coords = vector3(-1081.8950, -315.3439, 36.8237), heading = 88.0030},
  {coords = vector3(90.1512, -1099.8041, 28.2862), heading = 72.9395},
  {coords = vector3(906.1949, -489.4034, 58.4362), heading = 195.7282},
  {coords = vector3(1219.5331, -667.9587, 62.0792), heading = 105.4017},
  {coords = vector3(952.7959, -252.5242, 66.9655), heading = 72.2126},
  {coords = vector3(932.0905, -245.7700, 68.0034), heading = 166.7399},
  {coords = vector3(875.3920, -204.7478, 69.7814), heading = 136.6709},

  -- ...
}

Config.packages = {
        {
          name = "Mr. Randal",
          description = "Beskrivelse for Mr. Randal sin pakke",
          health = 100  -- 100% health by default
      },
      {
          name = "Mrs. Smith",
          description = "Beskrivelse for Mrs. Smith sin pakke",
          health = 100
      },
      {
        name = "Ms. Johnson",
        description = "Beskrivelse for Ms. Johnson sin pakke",
        health = 100
      },
      {
        name = "Mrs. Williams",
        description = "Beskrivelse for Mrs. Williams sin pakke",
        health = 100
      },
      {
        name = "Miss Thompson",
        description = "Beskrivelse for Miss Thompson sin pakke",
        health = 100
      },
      {
        name = "Mr. Martinez",
        description = "Beskrivelse for Mr. Martinez sin pakke",
        health = 100
      },
      {
        name = "Dr. Jenkins",
        description = "Beskrivelse for Dr. Jenkins sin pakke",
        health = 100
      },
      {
        name = "Prof. Rodriguez",
        description = "Beskrivelse for Prof. Rodriguez sin pakke",
        health = 100
      },
      {
        name = "Mr. Wilson",
        description = "Beskrivelse for Mr. Wilson sin pakke",
        health = 100
      },
      {
        name = "Mrs. Davis",
        description = "Beskrivelse for Mrs. Davis sin pakke",
        health = 100
      },
      {
        name = "Mr. Taylor",
        description = "Beskrivelse for Mr. Taylor sin pakke",
        health = 100
      },
      {
        name = "Oliver Lenes",
        description = "Beskrivelse for Mis. Lenes sin pakke",
        health = 100
      },
    
    }
    