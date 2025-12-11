Config = Config or {}

Config.Companies = {}
Config.RefreshInterval = 120                            -- 120 seconds(default). Recommended: 60 seconds or higher.
Config.Companies.MaxEmployeesToCall = 2                 -- The maximum number of employees(random) to call when calling a company.

Config.Companies.PoliceAlwaysAvailable = false          -- If true, the police company will always appear as online.
Config.Companies.AppearAsAlwaysAvailable = { 'police' } -- The job name of the police job. -- This is used to determine if the police company should always appear as online.

-- Deprecated - Set your job name manually in the config below. This option will be removed in the future.
Config.Companies.PoliceJob = 'police' -- The job name of the police job.

--[[
    The name of the script that will be used for companies funds.
    [*RECOMMENDED*] tgg-banking: If you are using the latest version of tgg-banking. - https://store.teamsgg.com/package/6545202
    * esx_society: If you are using esx_society.
    * qb-management: If you are using qb-management.
    * qb-banking: If you are using the latest version of qb-banking.
    * okokBanking: If you are using the latest version of okokBanking.
    * renewed-banking: If you are using the latest version of renewed-banking.
    * custom: If you are using a custom or not supported banking script. NOTE: You need to implement the banking functions for your script.
]]
Config.Companies.Banking = 'tgg-banking'

Config.Companies.Services = {
    {
        job = Config.Companies.PoliceJob,
        name = "Politiet",
        icon = "https://cdn-icons-png.flaticon.com/512/5600/5600529.png",
        canCall = true,    -- if true, players can call the company
        canMessage = true, -- if true, players can message the company
        location = {
            name = "Sentrum Politistasjon",
            coords = {
                x = -608.11,
                y = -632.92,
            }
        },
        hasJobActions = true,  -- if true, and the player job is configured here they can see the job actions
        hasBossActions = true, -- if true, and the player job is configured here they can see the boss actions(only if the player hash boss rank)
        management = {
            duty = true,       -- if true, employees can go on/off duty
            -- Boss actions
            deposit = true,    -- if true, the boss can d|eposit money into the company
            withdraw = true,   -- if true, the boss can withdraw money from the company
            hire = true,       -- if true, the boss can hire employees
            fire = true,       -- if true, the boss can fire employees
            promote = true,    -- if true, the boss can promote employees
            block = true,      -- if true, the boss can block callers
        }
    },
    {
        job = "ambulance",
        name = "Helse Sør-Øst",
        icon = "https://r2.fivemanage.com/dVfWqCEJEihssDYYSSiAq/3209005.png",
        canCall = true,    -- if true, players can call the company
        canMessage = true, -- if true, players can message the company
        location = {
            name = "Ullevål Sykehus",
            coords = {
                x = -306.85,
                y = -609.35
            }
        },
        hasJobActions = true,  -- if true, and the player job is configured here they can see the job actions
        hasBossActions = true, -- if true, and the player job is configured here they can see the boss actions(only if the player hash boss rank)
        management = {
            duty = true,       -- if true, employees can go on/off duty
            -- Boss actions
            deposit = true,    -- if true, the boss can deposit money into the company
            withdraw = true,   -- if true, the boss can withdraw money from the company
            hire = true,       -- if true, the boss can hire employees
            fire = true,       -- if true, the boss can fire employees
            promote = true,    -- if true, the boss can promote employees
            block = true,      -- if true, the boss can block callers
        }
    },
    {
        job = "mechanic",
        name = "Auto Exotic",
        icon = "https://r2.fivemanage.com/dVfWqCEJEihssDYYSSiAq/1995470.png",
        canCall = true,    -- if true, players can call the company
        canMessage = true, -- if true, players can message the company
        location = {
            name = "Auto Exotic",
            coords = {
                x = 557.08,
                y = -183.55
            }
        },
        hasJobActions = true,  -- if true, and the player job is configured here they can see the job actions
        hasBossActions = true, -- if true, and the player job is configured here they can see the boss actions(only if the player hash boss rank)
        management = {
            duty = true,       -- if true, employees can go on/off duty
            -- Boss actions
            deposit = true,    -- if true, the boss can deposit money into the company
            withdraw = true,   -- if true, the boss can withdraw money from the company
            hire = true,       -- if true, the boss can hire employees
            fire = true,       -- if true, the boss can fire employees
            promote = true,    -- if true, the boss can promote employees
            block = true,      -- if true, the boss can block callers
        }
    },
    -- {
    --     job = "taxi",
    --     name = "Taxi",
    --     icon = "https://cdn-icons-png.flaticon.com/64/2282/2282410.png",
    --     canCall = true,    -- if true, players can call the company
    --     canMessage = true, -- if true, players can message the company
    --     location = {
    --         name = "Taxi HQ",
    --         coords = {
    --             x = 984.2,
    --             y = -219.0
    --         }
    --     },
    --     hasJobActions = true,  -- if true, and the player job is configured here they can see the job actions
    --     hasBossActions = true, -- if true, and the player job is configured here they can see the boss actions(only if the player hash boss rank)
    --     management = {
    --         duty = true,       -- if true, employees can go on/off duty
    --         -- Boss actions
    --         deposit = true,    -- if true, the boss can deposit money into the company
    --         withdraw = true,   -- if true, the boss can withdraw money from the company
    --         hire = true,       -- if true, the boss can hire employees
    --         fire = true,       -- if true, the boss can fire employees
    --         promote = true,    -- if true, the boss can promote employees
    --         block = true,      -- if true, the boss can block callers
    --     }
    -- },
        {
        job = "mechanic2",
        name = "Hayes Auto",
        icon = "https://r2.fivemanage.com/dVfWqCEJEihssDYYSSiAq/8598957.png",
        canCall = true,    -- if true, players can call the company
        canMessage = true, -- if true, players can message the company
        location = {
            name = "Hayes Auto",
            coords = {
                x = 268.67,
                y = -1810.53
            }
        },
        hasJobActions = true,  -- if true, and the player job is configured here they can see the job actions
        hasBossActions = true, -- if true, and the player job is configured here they can see the boss actions(only if the player hash boss rank)
        management = {
            duty = true,       -- if true, employees can go on/off duty
            -- Boss actions
            deposit = true,    -- if true, the boss can deposit money into the company
            withdraw = true,   -- if true, the boss can withdraw money from the company
            hire = true,       -- if true, the boss can hire employees
            fire = true,       -- if true, the boss can fire employees
            promote = true,    -- if true, the boss can promote employees
            block = true,      -- if true, the boss can block callers
        }
    },
        {
        job = "mechanic3",
        name = "Rex diner & Auto",
        icon = " https://r2.fivemanage.com/dVfWqCEJEihssDYYSSiAq/4452757.png",
        canCall = true,    -- if true, players can call the company
        canMessage = true, -- if true, players can message the company
        location = {
            name = "Rex diner & Auto",
            coords = {
                x = 2545.63,
                y = 2617.21
            }
        },
        hasJobActions = true,  -- if true, and the player job is configured here they can see the job actions
        hasBossActions = true, -- if true, and the player job is configured here they can see the boss actions(only if the player hash boss rank)
        management = {
            duty = true,       -- if true, employees can go on/off duty
            -- Boss actions
            deposit = true,    -- if true, the boss can deposit money into the company
            withdraw = true,   -- if true, the boss can withdraw money from the company
            hire = true,       -- if true, the boss can hire employees
            fire = true,       -- if true, the boss can fire employees
            promote = true,    -- if true, the boss can promote employees
            block = true,      -- if true, the boss can block callers
        }
    },
        {
        job = "catcafe",
        name = "UwU Kafé",
        icon = "https://r2.fivemanage.com/dVfWqCEJEihssDYYSSiAq/9288684.png",
        canCall = true,    -- if true, players can call the company
        canMessage = true, -- if true, players can message the company
        location = {
            name = "UwU Kafé",
            coords = {
                x = -581.06,
                y = -1066.22
            }
        },
        hasJobActions = true,  -- if true, and the player job is configured here they can see the job actions
        hasBossActions = true, -- if true, and the player job is configured here they can see the boss actions(only if the player hash boss rank)
        management = {
            duty = true,       -- if true, employees can go on/off duty
            -- Boss actions
            deposit = true,    -- if true, the boss can deposit money into the company
            withdraw = true,   -- if true, the boss can withdraw money from the company
            hire = true,       -- if true, the boss can hire employees
            fire = true,       -- if true, the boss can fire employees
            promote = true,    -- if true, the boss can promote employees
            block = true,      -- if true, the boss can block callers
        }
    },
        {
        job = "cardealer",
        name = "PDM",
        icon = "https://r2.fivemanage.com/dVfWqCEJEihssDYYSSiAq/2554936.webp",
        canCall = true,    -- if true, players can call the company
        canMessage = true, -- if true, players can message the company
        location = {
            name = "Premium Deluxe Motorsport",
            coords = {
                x = -1036.9,
                y = -1372.28
            }
        },
        hasJobActions = true,  -- if true, and the player job is configured here they can see the job actions
        hasBossActions = true, -- if true, and the player job is configured here they can see the boss actions(only if the player hash boss rank)
        management = {
            duty = true,       -- if true, employees can go on/off duty
            -- Boss actions
            deposit = true,    -- if true, the boss can deposit money into the company
            withdraw = true,   -- if true, the boss can withdraw money from the company
            hire = true,       -- if true, the boss can hire employees
            fire = true,       -- if true, the boss can fire employees
            promote = true,    -- if true, the boss can promote employees
            block = true,      -- if true, the boss can block callers
        }
    },
        {
        job = "cardealer2",
        name = "Luxury Autos",
        icon = "https://r2.fivemanage.com/dVfWqCEJEihssDYYSSiAq/222222222222222222222222222222222222222.png",
        canCall = true,    -- if true, players can call the company
        canMessage = true, -- if true, players can message the company
        location = {
            name = "Luxury Autos",
            coords = {
                x = -799.0, 
                y = -221.26
            }
        },
        hasJobActions = true,  -- if true, and the player job is configured here they can see the job actions
        hasBossActions = true, -- if true, and the player job is configured here they can see the boss actions(only if the player hash boss rank)
        management = {
            duty = true,       -- if true, employees can go on/off duty
            -- Boss actions
            deposit = true,    -- if true, the boss can deposit money into the company
            withdraw = true,   -- if true, the boss can withdraw money from the company
            hire = true,       -- if true, the boss can hire employees
            fire = true,       -- if true, the boss can fire employees
            promote = true,    -- if true, the boss can promote employees
            block = true,      -- if true, the boss can block callers
        }
    },
        {
        job = "lawyer",
        name = "Oslo Advokatbyrå",
        icon = "https://cdn-icons-png.flaticon.com/512/7238/7238393.png",
        canCall = true,    -- if true, players can call the company
        canMessage = true, -- if true, players can message the company
        location = {
            name = "Oslo Advokatbyrå",
            coords = {
                x = -589.61,
                y = -716.7
            }
        },
        hasJobActions = true,  -- if true, and the player job is configured here they can see the job actions
        hasBossActions = true, -- if true, and the player job is configured here they can see the boss actions(only if the player hash boss rank)
        management = {
            duty = true,       -- if true, employees can go on/off duty
            -- Boss actions
            deposit = true,    -- if true, the boss can deposit money into the company
            withdraw = true,   -- if true, the boss can withdraw money from the company
            hire = true,       -- if true, the boss can hire employees
            fire = true,       -- if true, the boss can fire employees
            promote = true,    -- if true, the boss can promote employees
            block = true,      -- if true, the boss can block callers
        }
    },
        {
        job = "taco",
        name = "Taco Farmer",
        icon = "https://r2.fivemanage.com/dVfWqCEJEihssDYYSSiAq/10342492.png",
        canCall = true,    -- if true, players can call the company
        canMessage = true, -- if true, players can message the company
        location = {
            name = "Taco Farmer",
            coords = {
                x = 10.51,
                y = -1604.76
            }
        },
        hasJobActions = true,  -- if true, and the player job is configured here they can see the job actions
        hasBossActions = true, -- if true, and the player job is configured here they can see the boss actions(only if the player hash boss rank)
        management = {
            duty = true,       -- if true, employees can go on/off duty
            -- Boss actions
            deposit = true,    -- if true, the boss can deposit money into the company
            withdraw = true,   -- if true, the boss can withdraw money from the company
            hire = true,       -- if true, the boss can hire employees
            fire = true,       -- if true, the boss can fire employees
            promote = true,    -- if true, the boss can promote employees
            block = true,      -- if true, the boss can block callers
        }
    },
        {
        job = "outlaw",
        name = "Outlaw Motors",
        icon = "https://r2.fivemanage.com/dVfWqCEJEihssDYYSSiAq/c5f4390c69b1c5113cec24502b46cc8e-classic-motorcycle-icon.webp",
        canCall = true,    -- if true, players can call the company
        canMessage = true, -- if true, players can message the company
        location = {
            name = "Outlaw Motors",
            coords = {
                x = -422.18,
                y = 6155.34
            }
        },
        hasJobActions = true,  -- if true, and the player job is configured here they can see the job actions
        hasBossActions = true, -- if true, and the player job is configured here they can see the boss actions(only if the player hash boss rank)
        management = {
            duty = true,       -- if true, employees can go on/off duty
            -- Boss actions
            deposit = true,    -- if true, the boss can deposit money into the company
            withdraw = true,   -- if true, the boss can withdraw money from the company
            hire = true,       -- if true, the boss can hire employees
            fire = true,       -- if true, the boss can fire employees
            promote = true,    -- if true, the boss can promote employees
            block = true,      -- if true, the boss can block callers
        }
    },
            {
        job = "lienlink",
        name = "LienLink",
        icon = " https://r2.fivemanage.com/dVfWqCEJEihssDYYSSiAq/222.png",
        canCall = true,    -- if true, players can call the company
        canMessage = true, -- if true, players can message the company
        location = {
            name = "LienLink",
            coords = {
                x = 1130.19,
                y = -1301.93
            }
        },
        hasJobActions = true,  -- if true, and the player job is configured here they can see the job actions
        hasBossActions = true, -- if true, and the player job is configured here they can see the boss actions(only if the player hash boss rank)
        management = {
            duty = true,       -- if true, employees can go on/off duty
            -- Boss actions
            deposit = true,    -- if true, the boss can deposit money into the company
            withdraw = true,   -- if true, the boss can withdraw money from the company
            hire = true,       -- if true, the boss can hire employees
            fire = true,       -- if true, the boss can fire employees
            promote = true,    -- if true, the boss can promote employees
            block = true,      -- if true, the boss can block callers
        }
    },
                {
        job = "pizzathis",
        name = "PizzaThis",
        icon = "https://r2.fivemanage.com/dVfWqCEJEihssDYYSSiAq/6978255.webp",
        canCall = true,    -- if true, players can call the company
        canMessage = true, -- if true, players can message the company
        location = {
            name = "PizzaThis",
            coords = {
                x = 542.35,
                y = 103.85
            }
        },
        hasJobActions = true,  -- if true, and the player job is configured here they can see the job actions
        hasBossActions = true, -- if true, and the player job is configured here they can see the boss actions(only if the player hash boss rank)
        management = {
            duty = true,       -- if true, employees can go on/off duty
            -- Boss actions
            deposit = true,    -- if true, the boss can deposit money into the company
            withdraw = true,   -- if true, the boss can withdraw money from the company
            hire = true,       -- if true, the boss can hire employees
            fire = true,       -- if true, the boss can fire employees
            promote = true,    -- if true, the boss can promote employees
            block = true,      -- if true, the boss can block callers
        }
    },
                    {
        job = "burgershot",
        name = "BurgerShot",
        icon = "https://r2.fivemanage.com/dVfWqCEJEihssDYYSSiAq/5787016.png",
        canCall = true,    -- if true, players can call the company
        canMessage = true, -- if true, players can message the company
        location = {
            name = "BurgerShot",
            coords = {
                x = -1190.27, 
                y = -893.27
            }
        },
        hasJobActions = true,  -- if true, and the player job is configured here they can see the job actions
        hasBossActions = true, -- if true, and the player job is configured here they can see the boss actions(only if the player hash boss rank)
        management = {
            duty = true,       -- if true, employees can go on/off duty
            -- Boss actions
            deposit = true,    -- if true, the boss can deposit money into the company
            withdraw = true,   -- if true, the boss can withdraw money from the company
            hire = true,       -- if true, the boss can hire employees
            fire = true,       -- if true, the boss can fire employees
            promote = true,    -- if true, the boss can promote employees
            block = true,      -- if true, the boss can block callers
        }
    },
                {
        job = "realestate",
        name = "Dynast 8",
        icon = "https://r2.fivemanage.com/dVfWqCEJEihssDYYSSiAq/942089.webp",
        canCall = true,    -- if true, players can call the company
        canMessage = true, -- if true, players can message the company
        location = {
            name = "Dynast 8",
            coords = {
                x = 69.2,
                y = -262.91
            }
        },
        hasJobActions = true,  -- if true, and the player job is configured here they can see the job actions
        hasBossActions = true, -- if true, and the player job is configured here they can see the boss actions(only if the player hash boss rank)
        management = {
            duty = true,       -- if true, employees can go on/off duty
            -- Boss actions
            deposit = true,    -- if true, the boss can deposit money into the company
            withdraw = true,   -- if true, the boss can withdraw money from the company
            hire = true,       -- if true, the boss can hire employees
            fire = true,       -- if true, the boss can fire employees
            promote = true,    -- if true, the boss can promote employees
            block = true,      -- if true, the boss can block callers
        }
    },
            {
        job = "vanilla",
        name = "Vanilla Unicorn",
        icon = "https://r2.fivemanage.com/dVfWqCEJEihssDYYSSiAq/cHJpdmF0ZS9sci9pbWFnZXMvd2Vic2l0ZS8yMDIyLTA1L3JtNTMzYmF0Y2gyLWNvbG9yLTAyNi5wbmc-removebg-preview.png ",
        canCall = true,    -- if true, players can call the company
        canMessage = true, -- if true, players can message the company
        location = {
            name = "Vanilla Unicorn",
            coords = {
                x = 124.7,
                y = -1289.34
            }
        },
        hasJobActions = true,  -- if true, and the player job is configured here they can see the job actions
        hasBossActions = true, -- if true, and the player job is configured here they can see the boss actions(only if the player hash boss rank)
        management = {
            duty = true,       -- if true, employees can go on/off duty
            -- Boss actions
            deposit = true,    -- if true, the boss can deposit money into the company
            withdraw = true,   -- if true, the boss can withdraw money from the company
            hire = true,       -- if true, the boss can hire employees
            fire = true,       -- if true, the boss can fire employees
            promote = true,    -- if true, the boss can promote employees
            block = true,      -- if true, the boss can block callers
        }
    },
                {
        job = "raceauto",
        name = "Race & Auto",
        icon = "https://r2.fivemanage.com/dVfWqCEJEihssDYYSSiAq/ssss.png",
        canCall = true,    -- if true, players can call the company
        canMessage = true, -- if true, players can message the company
        location = {
            name = "Race & Auto",
            coords = {
                x = 147.92,
                y = -3027.59
            }
        },
        hasJobActions = true,  -- if true, and the player job is configured here they can see the job actions
        hasBossActions = true, -- if true, and the player job is configured here they can see the boss actions(only if the player hash boss rank)
        management = {
            duty = true,       -- if true, employees can go on/off duty
            -- Boss actions
            deposit = true,    -- if true, the boss can deposit money into the company
            withdraw = true,   -- if true, the boss can withdraw money from the company
            hire = true,       -- if true, the boss can hire employees
            fire = true,       -- if true, the boss can fire employees
            promote = true,    -- if true, the boss can promote employees
            block = true,      -- if true, the boss can block callers
        }
    },
    
}
