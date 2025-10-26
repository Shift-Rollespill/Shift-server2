Config = {}

Config.Locale = 'en'
Config.Framework = 'qbcore' --qbcore or esx
Config.Debug = false 
Config.NewESX = true 
Config.RequireJob = false -- if player must have job to use job !
Config.HaveToReturnVehicle = true
Config.Job = 'postman' -- Job that player need only if RequireJob = true 
Config.MustCollectMail = 2 -- how many mailboxes player have to search to deliver
Config.MenuSystem = 'ox_lib' -- ox_lib or qb-menu
Config.Progress = 'ox_lib'  -- progressbar qbcore or ox_lib
Config.InteractionType = 'target'
Config.FrameworkTarget = 'ox_target'
Config.TextUI = 'ox_lib' 
Config.KeySystem        = 'qbcore'     -- 'none' | 'qs' | 'wasabi' | 'fivecode' | 'qbcore'

Config.Blip = {
  Pos = {133.0846, 96.6472, 82.5077},
  Sprite = 478,
  Display = 4,
  Scale = 0.7, 
  Colour = 28,
  ShortRange = true,
  Name = "Post Jobb"
}

Config.JobBlips = {
  NewsPaperJob = {
    Sprite = 677,
    Scale = 0.7,
    Colour = 3,
    Name = 'Kunde'
  }
}


Config.Models = { [`prop_postbox_01a`] = true } 


Config.Station = {
  StartJob = vec4(133.0846, 96.6472, 82.5077, 165.9935),
  VehicleReturn = vec3(0.0, 0.0, 0.0)
}


Config.PackageMissions = {
  VehModel = "boxville2",
      SpawningLocation = {
        vec4(116.5942, 99.3684, 80.9223, 253.9421),
         vec4(116.5942, 99.3684, 80.9223, 253.9421),
          vec4(116.5942, 99.3684, 80.9223, 253.9421),
           vec4(116.5942, 99.3684, 80.9223, 253.9421)
    },
    Missions = {
  {
    CustomerLocation = vec4(144.0351, -113.3718, 62.6999, 72.9381),
    Package = {
        name = "Mr. Randal",
        description = "Beskrivelse for Mr. Randals pakke",
        health = 100
    },
    Rewards = {
        Salary = { min = 500, max = 1450 }, -- mellom 200 og 450
        Experience = 1
    }
},
{
    CustomerLocation = vec4(-245.8687, 156.3511, 74.0553, 271.4615),
    Package = {
        name = "Mrs. Smith",
        description = "Beskrivelse for Mrs. Smiths pakke",
        health = 100
    },
    Rewards = {
        Salary = { min = 550, max = 1500 }, -- mellom 250 og 500
        Experience = 1
    }
},
{
    CustomerLocation = vec4(-264.1396, 92.0514, 68.2702, 277.5085),
    Package = {
        name = "Ms. Johnson",
        description = "Beskrivelse for Ms. Johnsons pakke",
        health = 100
    },
    Rewards = {
        Salary = { min = 220, max = 1280 }, -- mellom 220 og 480
        Experience = 1
    }
},
{
    CustomerLocation = vec4(-67.7084, 28.5968, 71.2096, 337.2853),
    Package = {
        name = "Mrs. Williams",
        description = "Beskrivelse for Mrs. Williams pakke",
        health = 100
    },
    Rewards = {
        Salary = { min = 450, max = 1320 }, -- mellom 250 og 520
        Experience = 1
    }
},
{
    CustomerLocation = vec4(349.3533, 173.3884, 102.0949, 212.1818),
    Package = {
        name = "Miss Thompson",
        description = "Beskrivelse for Miss Thompsons pakke",
        health = 100
    },
    Rewards = {
        Salary = { min = 530, max = 1170 }, -- mellom 230 og 470
        Experience = 1
    }
},
{
    CustomerLocation = vec4(320.5, 200.1, 104.2, 180.0),
    Package = {
        name = "Mr. Martinez",
        description = "Beskrivelse for Mr. Martinez pakke",
        health = 100
    },
    Rewards = {
        Salary = { min = 240, max = 900 }, -- mellom 240 og 500
        Experience = 1
    }
},
{
    CustomerLocation = vec4(-158.47, 285.43, 93.76, 178.41),
    Package = {
        name = "Dr. Jenkins",
        description = "Beskrivelse for Dr. Jenkins pakke",
        health = 100
    },
    Rewards = {
        Salary = { min = 420, max = 1060 }, -- mellom 220 og 460
        Experience = 1
    }
},
{
    CustomerLocation = vec4(-100.4, 140.9, 81.5, 260.0),
    Package = {
        name = "Prof. Rodriguez",
        description = "Beskrivelse for Prof. Rodriguezs pakke",
        health = 100
    },
    Rewards = {
        Salary = { min = 360, max = 1140 }, -- mellom 260 og 540
        Experience = 1
    }
},
{
    CustomerLocation = vec4(21.13, 174.63, 100.72, 78.84),
    Package = {
        name = "Mr. Wilson",
        description = "Beskrivelse for Mr. Wilsons pakke",
        health = 100
    },
    Rewards = {
        Salary = { min = 430, max = 780 }, -- mellom 230 og 480
        Experience = 1
    }
},
{
    CustomerLocation = vec4(191.17, 84.06, 88.04, 74.0),
    Package = {
        name = "Mrs. Davis",
        description = "Beskrivelse for Mrs. Davis pakke",
        health = 100
    },
    Rewards = {
        Salary = { min = 310, max = 860 }, -- mellom 210 og 460
        Experience = 1
    }
},
{
    CustomerLocation = vec4(-52.86, 79.59, 71.62, 342.14),
    Package = {
        name = "Mr. Taylor",
        description = "Beskrivelse for Mr. Taylors pakke",
        health = 100
    },
    Rewards = {
        Salary = { min = 340, max = 590 }, -- mellom 240 og 490
        Experience = 1
    }
},
{
    CustomerLocation = vec4(-732.92, 593.91, 142.24, 330.18),
    Package = {
        name = "Mr. Lenes",
        description = "Beskrivelse for Oliver Lenes pakke",
        health = 100
    },
    Rewards = {
        Salary = { min = 280, max = 690 }, -- mellom 240 og 490
        Experience = 1
    }
}
      },
    
    }
    