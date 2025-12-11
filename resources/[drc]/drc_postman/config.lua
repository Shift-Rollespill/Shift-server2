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
  VehicleReturn = vec3(113.71, 94.36, 80.79)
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
            CustomerLocation = vec4(144.1, -113.27, 61.7, 76.3),
            Package = {
                name = "Mr. Randal",
                description = "Description for Mr. Randal's package",
                health = 100
            },
            Rewards = {
              Salary = { min = 260, max = 875 }, --between 100 and 500
              Experience = 1
            }
        },
        {
            CustomerLocation = vec4(-245.38, 156.24, 73.06, 271.47),
            Package = {
                name = "Mrs. Smith",
                description = "Description for Mrs. Smith's package",
                health = 100
            },
          Rewards = {
            Salary = { min = 240, max = 640 }, --between 100 and 500
            Experience = 1
          }
        },
        {
            CustomerLocation = vec4(-263.05, 95.31, 68.31, 275.2),
            Package = {
                name = "Ms. Johnson",
                description = "Description for Ms. Johnson's package",
                health = 100
            },
          Rewards = {
            Salary = { min = 230, max = 680 }, --between 100 and 500
            Experience = 1
          }
        },
        {
            CustomerLocation = vec4(-67.33, 29.25, 71.21, 332.24),
            Package = {
                name = "Mrs. Williams",
                description = "Description for Mrs. Williams's package",
                health = 100
            },
            Rewards = {
              Salary = { min = 235, max = 800 }, --between 100 and 500
              Experience = 1
            }
        },
        {
            CustomerLocation = vec4(349.32, 173.34, 102.09, 217.7),
            Package = {
                name = "Miss Thompson",
                description = "Description for Miss Thompson's package",
                health = 100
            },
          Rewards = {
            Salary = { min = 250, max = 1050 }, --between 100 and 500
            Experience = 1
          }
        },
        {
            CustomerLocation = vec4(318.51, 196.96, 103.32, 104.31),
            Package = {
                name = "Mr. Martinez",
                description = "Description for Mr. Martinez's package",
                health = 100
            },
            Rewards = {
              Salary = { min = 100, max = 500 }, --between 100 and 500
              Experience = 1
            }
        },
        {
            CustomerLocation = vec4(-159.62, 283.76, 92.76, 182.92),
            Package = {
                name = "Dr. Jenkins",
                description = "Description for Dr. Jenkins's package",
                health = 100
            },
          Rewards = {
            Salary = { min = 510, max = 1200 }, --between 100 and 500
            Experience = 1
          }
        },
        {
            CustomerLocation = vec4(-82.44, 146.22, 80.48, 74.34),
            Package = {
                name = "Prof. Rodriguez",
                description = "Description for Prof. Rodriguez's package",
                health = 100
            },
          Rewards = {
            Salary = { min = 200, max = 870 }, --between 100 and 500
            Experience = 1
          } 
        },
        {
            CustomerLocation = vec4(-16.99, 165.9, 94.0, 279.97),
            Package = {
                name = "Mr. Wilson",
                description = "Description for Mr. Wilson's package",
                health = 100
            },
            Rewards = {
              Salary = { min = 230, max = 980 }, --between 100 and 500
              Experience = 1
            }
        },
        {
            CustomerLocation = vec4(193.23, 103.09, 92.55, 161.84),
            Package = {
                name = "Mrs. Davis",
                description = "Description for Mrs. Davis's package",
                health = 100
            },
          Rewards = {
            Salary = { min = 120, max = 700 }, --between 100 and 500
            Experience = 1
          }
        },
        {
            CustomerLocation = vec4(-96.48, 43.6, 70.71, 329.11),
            Package = {
                name = "Mr. Taylor",
                description = "Description for Mr. Taylor's package",
                health = 100
            },
          Rewards = {
            Salary = { min = 300, max = 1350 }, --between 100 and 500
            Experience = 1
          }
        }
    },
}
    