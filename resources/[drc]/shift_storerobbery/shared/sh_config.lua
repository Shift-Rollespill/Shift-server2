lib.locale()
Config = {}

Config.Debug = false
--SERVER SETTINGS
Config.Framework = "qbox" -- Framework | types: auto-detect, qbcore, qbox, ESX, ox, standalone
Config.NewESX = true
Config.Inventory = "ox_inventory" -- Inventory | types: auto-detect, qbcore, ESX, ox, standalone
Config.InteractionType = "target" -- target or textui or 3dtext | which type of interaction you want
Config.Target = "ox_target" -- Target | types: auto-detect, qb-target, qtarget, ox_target
Config.Dispatch = { enabled = true, script = "ps-dispatch" } -- cd_dispatch, linden_outlawalert, ps-dispatch, sonoran_dispatch, qb-dispatch
Config.PoliceJobs = { 'police', 'sheriff' }
Config.NotificationType = "ox_lib" -- Notifications | types: ESX, ox_lib, qbcore, qbox, mythic_notify, t_notify, pNotify, okokNotify
Config.Progress = "ox_lib" -- ProgressBar | types: progressBars, ox_lib, qbcore, qbox
Config.TextUI = "default" -- TextUIs | types: default, esx, ox_lib, luke, scaleform (scaleform supports only drill and reward taking, this can be used only with target or 3dtext)
Config.Input = "ox_lib" -- Input | types: ox_lib, qb-input
Config.Context = "ox_lib" -- Context | types: ox_lib, qbcore
Config.Locale = "en"
Config.ResetTime = 180 -- in minutes
Config.RemoveAlert = 50 -- in minutes
Config.Tablet = {
    Command = { enabled = true, command = "cctv" },
    Item = { enabled = false, name = "tablet" } 
}

Config.NeededPolice = 0

Config.DistractTime = { min = 100, max = 140 } --seconds

Config.takeRewardCooldown = 1100

Config.fingerprint = { item = "fingerprint_tape", remove = true, chance = 100 }
Config.hackset = { item = "hack_set", remove = true, chance = 100 }
Config.Lockpick = { enabled = false, item = "crowbar", remove = true, chance = 100 }

Config.DirtyMoney = { enabled = false, item = "framework" }

Config.QuasarLockpickMinigame = true -- if you use lockpick resource from quasar set this to true

Config.Clerk = {
    SpeedMultiplier = 1, -- 2 makes it 2x faster | 0.5 makes it 2x slower
    ShootCooldown = 10000, -- after which time will shooting count
    SilencedShotBonus = 4,
    NotsilencedShotBonus = 10
}

Config.Attack = {
    ZeroAmmo = true,    -- Ped will attack when player has 0 ammo in weapon
    AfterHoldup = true  -- Ped can attack after completing holdup (instead of giving money)
}

Config.EnableOneStoreAtATime = false   -- If true, only one store robbery can run at once
Config.OneStoreGlobalCooldown = 600  -- In seconds, how long to wait after finishing a robbery for the next store to be robbable

Config.ActivateCooldown = {
    ShopkeeperAttack = true,
    Cashier = true,
    Regals = true,
    Drilling = true,
    Fingerprint = true,
    Welding = true
}

-- Stores Config
Config.Stores = {
    ["24/7 Supermarkt Alhambra Dr."] = {
        Location = {
            Coords = vec3(1963.65, 3743.71, 31.34), -- Location coords used for dispatch etc.
            Zone = { -- Inside of the store zone
                Height = { minZ = 28.0, maxZ = 34.5 },
                Points = { -- Corners of interior connecting to each other.
                    vec3(1969.86, 3743.68, 32.66), 
                    vec3(1960.09, 3738.12, 32.58),
                    vec3(1954.86, 3747.35, 32.89),
                    vec3(1961.48, 3751.08, 29.13),
                    vec3(1963.77, 3748.41, 32.08),
                    vec3(1966.11, 3749.53, 32.03),
                }
            },
            BackStorePath = { -- Walking to backstore
                { pos = vec3(1958.97, 3741.66, 31.34), time = 1000 },
            },
            BackStoreCoords = vec4(1957.99, 3743.23, 31.34, 116.58), -- final destination after walking       
            DispatchEvents = {
                Shooting         = { Message =  locale("dispatch_shooting"), Label = locale("label_shooting"), Chance = 90.0 },
                Armed            = { Message = locale("dispatch_armed"), Label = locale("label_armed"), Chance = 100.0 },
                Keypad           = { Message = locale("dispatch_keypad"), Label = locale("label_alarm"), Chance = 40.0 },
                HackingFailed    = { Message = locale("dispatch_hacking_failed"), Label = locale("label_hacking_failed"), Chance = 100.0 },
                AlarmCodeIncorrect = { Message = locale("dispatch_alarm_code_incorrect"), Label = locale("label_alarm_code_incorrect"), Chance = 100.0 }
            }
        },

        Keypad = {
            Coords = vec3(1966.254, 3741.528, 32.678), -- Keypad object position
            Heading = -151.6, -- Heading of Keypad
            Model = `prop_ld_keypad_01b` -- Keypad Model
        },
        Ped = { -- Shopkeeper
            Coords = vec4(1959.69, 3740.91, 32.34, 301.17), -- Shopkeeper position
            InteractZone = vec4(1961.02, 3741.83, 32.34, 119.75), -- Distract ped position
            Model = `MP_M_ShopKeep_01`, MoneyReward = {Min = 20000, Max = 50000}, -- Model and Money reward
            ResetTime = 180, AttackChance = 7, DistractTimeout = 600, -- reset time in minutes | AttackChance ped start shooting % | DistractTimeout in seconds
            DispatchEvents = {
                RobberyStart = { Message = locale("dispatch_robbery_start"), Label = locale("label_robbery"), Chance = 100.0 },
            }
        },

        Regals = {
            {
                Coords = vector3(1962.87, 3744.07, 32.42), -- Postion of regal
                ChanceOfPedCanSeeYou = 100, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "apple_juice",  Amount = 1 },
                    { Item = "chips",        Amount = 2 },
                    { Item = "ecola_small",  Amount = 1 },
                    { Item = "orange_big",   Amount = 1 },
                    { Item = "fishsticks",   Amount = 2 },
                    { Item = "flour",        Amount = 1 },
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
            {
                Coords = vector3(1964.83, 3745.24, 32.47),
                ChanceOfPedCanSeeYou = 100,
                Rewards = {
                     { Item = "beer_box",     Amount = 1 },
                    { Item = "cig_pack",     Amount = 1 },
                    { Item = "coke",         Amount = 2 },
                    { Item = "sweetcorn",    Amount = 2 },
                    { Item = "mayo",         Amount = 1 },
                    { Item = "milk",         Amount = 1 },
                },
                DispatchEvents = {
                    Stealing   = { Message = "Shoplifter at regals", Label = locale("label_shoplifter"), Chance = 100.0 },
                }
            },
        },

        Cashier = {
            Coords = vec3(1960.12, 3741.89, 32.53), InteractZone = vec3(1959.43, 3741.48, 31.34), Heading = 295.11, -- Cashier position (object) | InteractZone where player will start animation there | heading to Cashier
            Rewards = {
                { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
            },
            Minigame = { oxlib = true, Memorygame = false, lockpick = false },
            DispatchEvents = {
                Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
            }
        },

        ExtraCashier = {
            {
                Coords = vec3(1961.26, 3740.17, 32.57), -- Cashier position (object)
                InteractZone = vec3(1960.5, 3739.61, 31.34), -- InteractZone where player will start animation there
                Heading = 295.11, -- heading to Cashier
                Rewards = {
                    { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
                },
                Minigame = { oxlib = true, Memorygame = false, lockpick = false},
                DispatchEvents = {
                    Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                    FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                    Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                    UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                    Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
                }
            },
        },

        Drill = {
            coords = vector3(1961.52, 3750.08, 31.34), heading = 297.25,
            targetCoords = vector3(1962.21, 3750.48, 32.68), crouch = false,
            interactionType = nil,  Difficulty = 'normal', 
            ResetTime = 180, CooldownTime = 0,
            RequiredItems = {
                { item = "drill", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 20000, MaxCount = 30000 },
                { Item = "diamond", Chance = 50.5, MinCount = 1, MaxCount = 2 },
                { Item = "gold", Chance = 50.5, MinCount = 3, MaxCount = 9 }  
            },
            cameraConfig = { offsetRight = 1.7, offsetForward = -1.0, offsetUp = 0.7,
                rotationOffset = 0.0, rotationX = -15.0, fov = 50.0 },

            duiOffset = { up = -0.17, forward = 0.34, left = -0.62 },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 30.0 },
                Failed = { Message = locale("dispatch_safe_breached"), Chance = 100.0 }
            }
        },
        Welding = {
            coords = vector3(1958.91, 3747.45, 31.34),
            targetCoords = vector3(1959.235, 3746.615, 32.526), heading = 216.82,
            interactionType = nil, offset = { forward = 0.0, left= 0.5, up = 0.28},
            weldingDuration = 45000, CooldownTime = 0, ResetTime = 180,
            prop = { name = "prop_weld_torch", bone = 28422, adjustment = {-0.01, 0.03, 0.02, 0.0, 0.0, -1.5} },
            RequiredItems = {
                { item = "weld_set", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 10000, MaxCount = 20000 },
                { Item = "jewels", Chance = 100.0, MinCount = 1, MaxCount = 2 },
                { Item = "coke", Chance = 50.0, MinCount = 3, MaxCount = 9 }
            },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 100.0 },
            },
            SafeObject = {
                { coords = vec4(1959.235, 3746.615, 32.526, -150.5) }
            }
        }
    },
    ["24/7 Supermarkt Senora Fwy"] = {
        Location = {
            Coords = vec3(2678.85, 3285.32, 54.98), -- Location coords used for dispatch etc.
            Zone = { -- Inside of the store zone
                Height = { minZ = 51.0, maxZ = 57.5 },
                Points = { -- Corners of interior connecting to each other.
                    vec3(2684.19, 3286.94, 55.5),
                    vec3(2679.16, 3278.09, 55.88),
                    vec3(2669.74, 3283.04, 55.88),
                    vec3(2673.49, 3289.87, 55.97),
                    vec3(2678.64, 3290.51, 57.14),
                }
            },
            BackStorePath = { -- Walking to backstore
                { pos = vec3(2676.12, 3280.39, 54.24), time = 1000 },
            },
            BackStoreCoords = vec4(2674.67, 3281.16, 54.24, 148.98), -- final destination after walking       
            DispatchEvents = {
                Shooting         = { Message =  locale("dispatch_shooting"), Label = locale("label_shooting"), Chance = 90.0 },
                Armed            = { Message = locale("dispatch_armed"), Label = locale("label_armed"), Chance = 100.0 },
                Keypad           = { Message = locale("dispatch_keypad"), Label = locale("label_alarm"), Chance = 40.0 },
                HackingFailed    = { Message = locale("dispatch_hacking_failed"), Label = locale("label_hacking_failed"), Chance = 100.0 },
                AlarmCodeIncorrect = { Message = locale("dispatch_alarm_code_incorrect"), Label = locale("label_alarm_code_incorrect"), Chance = 100.0 }
            }
        },

        Keypad = {
            Coords = vec3(2682.548, 3283.856, 55.447), -- Keypad object position
            Heading = -121.22, -- Heading of Keypad
            Model = `prop_ld_keypad_01b` -- Keypad Model
        },
        Ped = { -- Shopkeeper
            Coords = vec4(2677.13, 3280.01, 55.24, 330.77), -- Shopkeeper position
            InteractZone = vec4(2677.85, 3281.71, 55.24, 146.0), -- Distract ped position
            Model = `MP_M_ShopKeep_01`, MoneyReward = {Min = 20000, Max = 50000}, -- Model and Money reward
            ResetTime = 180, AttackChance = 7, DistractTimeout = 600, -- reset time in minutes | AttackChance ped start shooting % | DistractTimeout in seconds
            DispatchEvents = {
                RobberyStart = { Message = locale("dispatch_robbery_start"), Label = locale("label_robbery"), Chance = 100.0 },
            }
        },

        Regals = {
            {
                Coords = vector3(2678.84, 3284.08, 55.41), -- Postion of regal
                ChanceOfPedCanSeeYou = 100, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "champ",        Amount = 1 },
                    { Item = "mustard",      Amount = 1 },
                    { Item = "ecola_big",    Amount = 1 },
                    { Item = "seafood",      Amount = 2 },
                    { Item = "sprunk_big",   Amount = 1 },
                    { Item = "fishsticks",   Amount = 1 },
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
            {
                Coords = vector3(2679.53, 3286.27, 55.34),
                ChanceOfPedCanSeeYou = 100,
                Rewards = {
                    { Item = "apple_juice",  Amount = 2 },
                    { Item = "chips",        Amount = 1 },
                    { Item = "coke",         Amount = 1 },
                    { Item = "sweetcorn",    Amount = 1 },
                    { Item = "mayo",         Amount = 1 },
                    { Item = "orange_big",   Amount = 2 },
                },
                DispatchEvents = {
                    Stealing   = { Message = "Shoplifter at regals", Label = locale("label_shoplifter"), Chance = 100.0 },
                }
            },
        },

        Cashier = {
            Coords = vec3(2677.19, 3281.09, 55.46), InteractZone = vec3(2676.71, 3280.23, 54.24), Heading = 330.25, -- Cashier position (object) | InteractZone where player will start animation there | heading to Cashier
            Rewards = {
                { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
            },
            Minigame = { oxlib = true, Memorygame = false, lockpick = false },
            DispatchEvents = {
                Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
            }
        },

        ExtraCashier = {
            {
                Coords = vec3(2678.9, 3280.11, 55.44), -- Cashier position (object)
                InteractZone = vec3(2677.85, 3279.04, 54.24), -- InteractZone where player will start animation there
                Heading = 326.7, -- heading to Cashier
                Rewards = {
                    { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
                },
                Minigame = { oxlib = true, Memorygame = false, lockpick = false},
                DispatchEvents = {
                    Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                    FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                    Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                    UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                    Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
                }
            },
        },

        Drill = {
            coords = vector3(2674.03, 3288.74, 54.24), heading = 325.34,
            targetCoords = vector3(2674.59, 3289.74, 55.67), crouch = false,
            interactionType = nil,  Difficulty = 'normal', 
            ResetTime = 180, CooldownTime = 0,
            RequiredItems = {
                { item = "drill", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 20000, MaxCount = 30000 },
                { Item = "diamond", Chance = 50.5, MinCount = 1, MaxCount = 2 },
                { Item = "gold", Chance = 50.5, MinCount = 3, MaxCount = 9 }  
            },
            cameraConfig = { offsetRight = 1.7, offsetForward = -1.0, offsetUp = 0.7,
                rotationOffset = 0.0, rotationX = -15.0, fov = 50.0 },

            duiOffset = { up = -0.20, forward = 0.34, left = -0.55 },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 30.0 },
                Failed = { Message = locale("dispatch_safe_breached"), Chance = 100.0 }
            }
        },
        Welding = {
            coords = vector3(2673.05, 3284.95, 54.24),
            targetCoords = vector3(2673.951, 3284.655, 55.367), heading = 257.79,
            interactionType = nil, offset = { forward = 0.0, left= 0.5, up = 0.28},
            weldingDuration = 45000, CooldownTime = 0, ResetTime = 180,
            prop = { name = "prop_weld_torch", bone = 28422, adjustment = {-0.01, 0.03, 0.02, 0.0, 0.0, -1.5} },
            RequiredItems = {
                { item = "weld_set", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 10000, MaxCount = 20000 },
                { Item = "jewels", Chance = 100.0, MinCount = 1, MaxCount = 2 },
                { Item = "coke", Chance = 50.0, MinCount = 3, MaxCount = 9 }
            },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 100.0 },
            },
            SafeObject = {
                { coords = vec4(2673.951, 3284.655, 55.367, -118.5) }
            }
        }
    },
    ["24/7 Supermarkt Senora, Chiliad"] = {
        Location = {
            Coords = vec3(1733.13, 6414.55, 34.04), -- Location coords used for dispatch etc.
            Zone = { -- Inside of the store zone
                Height = { minZ = 30.0, maxZ = 37.5 },
                Points = { -- Corners of interior connecting to each other.
                    vec3(1736.49, 6408.72, 36.69),
                    vec3(1726.07, 6414.16, 36.63),
                    vec3(1730.88, 6424.19, 37.06),
                    vec3(1738.19, 6420.29, 37.28),
                    vec3(1739.58, 6415.48, 37.28),
                }
            },
            BackStorePath = { -- Walking to backstore
                { pos = vec3(1728.98, 6417.59, 34.04), time = 1000 },
            },
            BackStoreCoords = vec4(1729.56, 6418.93, 35.04, 64.81), -- final destination after walking       
            DispatchEvents = {
                Shooting         = { Message =  locale("dispatch_shooting"), Label = locale("label_shooting"), Chance = 90.0 },
                Armed            = { Message = locale("dispatch_armed"), Label = locale("label_armed"), Chance = 100.0 },
                Keypad           = { Message = locale("dispatch_keypad"), Label = locale("label_alarm"), Chance = 40.0 },
                HackingFailed    = { Message = locale("dispatch_hacking_failed"), Label = locale("label_hacking_failed"), Chance = 100.0 },
                AlarmCodeIncorrect = { Message = locale("dispatch_alarm_code_incorrect"), Label = locale("label_alarm_code_incorrect"), Chance = 100.0 }
            }
        },

        Keypad = {
            Coords = vec3(1732.537, 6410.927, 35.346), -- Keypad object position
            Heading = 150.202, -- Heading of Keypad
            Model = `prop_ld_keypad_01b` -- Keypad Model
        },
        Ped = { -- Shopkeeper
            Coords = vec4(1728.42, 6416.2, 35.04, 238.32), -- Shopkeeper position
            InteractZone = vec4(1729.95, 6415.44, 35.04, 62.05), -- Distract ped position
            Model = `MP_M_ShopKeep_01`, MoneyReward = {Min = 20000, Max = 50000}, -- Model and Money reward
            ResetTime = 180, AttackChance = 7, DistractTimeout = 600, -- reset time in minutes | AttackChance ped start shooting % | DistractTimeout in seconds
            DispatchEvents = {
                RobberyStart = { Message = locale("dispatch_robbery_start"), Label = locale("label_robbery"), Chance = 100.0 },
            }
        },

        Regals = {
            {
                Coords = vector3(1732.85, 6415.21, 35.06), -- Postion of regal
                ChanceOfPedCanSeeYou = 100, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "beer_box",     Amount = 1 },
                    { Item = "cig_pack",     Amount = 1 },
                    { Item = "coke",         Amount = 2 },
                    { Item = "sweetcorn",    Amount = 2 },
                    { Item = "mayo",         Amount = 1 },
                    { Item = "milk",         Amount = 1 },
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
            {
                Coords = vector3(1734.98, 6414.48, 35.35),
                ChanceOfPedCanSeeYou = 100,
                Rewards = {
                    { Item = "apple_juice",  Amount = 2 },
                    { Item = "chips",        Amount = 1 },
                    { Item = "coke",         Amount = 1 },
                    { Item = "sweetcorn",    Amount = 1 },
                    { Item = "mayo",         Amount = 1 },
                    { Item = "orange_big",   Amount = 2 },
                },
                DispatchEvents = {
                    Stealing   = { Message = "Shoplifter at regals", Label = locale("label_shoplifter"), Chance = 100.0 },
                }
            },
        },

        Cashier = {
            Coords = vec3(1729.44, 6416.23, 35.22), InteractZone = vec3(1728.76, 6416.6, 34.04), Heading = 240.94, -- Cashier position (object) | InteractZone where player will start animation there | heading to Cashier
            Rewards = {
                { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
            },
            Minigame = { oxlib = true, Memorygame = false, lockpick = false },
            DispatchEvents = {
                Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
            }
        },

        ExtraCashier = {
            {
                Coords = vec3(1728.5, 6414.29, 35.22), -- Cashier position (object)
                InteractZone = vec3(1727.8, 6414.64, 34.04), -- InteractZone where player will start animation there
                Heading = 240.94, -- heading to Cashier
                Rewards = {
                    { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
                },
                Minigame = { oxlib = true, Memorygame = false, lockpick = false},
                DispatchEvents = {
                    Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                    FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                    Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                    UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                    Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
                }
            },
        },

        Drill = {
            coords = vector3(1737.17, 6419.57, 34.04), heading = 241.8,
            targetCoords = vector3(1737.94, 6419.2, 35.3), crouch = false,
            interactionType = nil,  Difficulty = 'normal', 
            ResetTime = 180, CooldownTime = 0,
            RequiredItems = {
                { item = "drill", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 20000, MaxCount = 30000 },
                { Item = "diamond", Chance = 50.5, MinCount = 1, MaxCount = 2 },
                { Item = "gold", Chance = 50.5, MinCount = 3, MaxCount = 9 }  
            },
            cameraConfig = { offsetRight = 1.7, offsetForward = -1.0, offsetUp = 0.7,
                rotationOffset = 0.0, rotationX = -15.0, fov = 50.0 },

            duiOffset = { up = -0.20, forward = 0.34, left = -0.55 },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 30.0 },
                Failed = { Message = locale("dispatch_safe_breached"), Chance = 100.0 }
            }
        },
        Welding = {
            coords = vector3(1733.42, 6420.36, 34.04),
            targetCoords = vector3(1732.994, 6419.524, 35.235), heading = 164.96,
            interactionType = nil, offset = { forward = 0.0, left= 0.5, up = 0.28},
            weldingDuration = 45000, CooldownTime = 0, ResetTime = 180,
            prop = { name = "prop_weld_torch", bone = 28422, adjustment = {-0.01, 0.03, 0.02, 0.0, 0.0, -1.5} },
            RequiredItems = {
                { item = "weld_set", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 10000, MaxCount = 20000 },
                { Item = "jewels", Chance = 100.0, MinCount = 1, MaxCount = 2 },
                { Item = "coke", Chance = 50.0, MinCount = 3, MaxCount = 9 }
            },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 100.0 },
            },
            SafeObject = {
                { coords = vec4(1732.994, 6419.524, 35.235, 152.550) }
            }
        }
    },
    ["24/7 Supermarkt Route 68"] = {
        Location = {
            Coords = vec3(544.21, 2668.33, 42.69), -- Location coords used for dispatch etc.
            Zone = { -- Inside of the store zone
                Height = { minZ = 40.0, maxZ = 45.5 },
                Points = { -- Corners of interior connecting to each other.
                    vec3(539.41, 2671.74, 42.39),
                    vec3(549.6, 2673.2, 42.72),
                    vec3(551.0, 2662.53, 42.78),
                    vec3(543.53, 2661.58, 42.72),
                    vec3(539.69, 2664.8, 43.85),
                }
            },
            BackStorePath = { -- Walking to backstore
                { pos = vec3(549.44, 2668.73, 41.16), time = 1000 },
            },
            BackStoreCoords = vec4(549.75, 2667.52, 41.16, 278.54), -- final destination after walking       
            DispatchEvents = {
                Shooting         = { Message =  locale("dispatch_shooting"), Label = locale("label_shooting"), Chance = 90.0 },
                Armed            = { Message = locale("dispatch_armed"), Label = locale("label_armed"), Chance = 100.0 },
                Keypad           = { Message = locale("dispatch_keypad"), Label = locale("label_alarm"), Chance = 40.0 },
                HackingFailed    = { Message = locale("dispatch_hacking_failed"), Label = locale("label_hacking_failed"), Chance = 100.0 },
                AlarmCodeIncorrect = { Message = locale("dispatch_alarm_code_incorrect"), Label = locale("label_alarm_code_incorrect"), Chance = 100.0 }
            }
        },

        Keypad = {
            Coords = vec3(542.787, 2672.298, 42.456), -- Keypad object position
            Heading = 6.778, -- Heading of Keypad
            Model = `prop_ld_keypad_01b` -- Keypad Model
        },
        Ped = { -- Shopkeeper
            Coords = vec4(549.03, 2670.19, 42.16, 96.63), -- Shopkeeper position
            InteractZone = vec4(547.4, 2670.06, 42.16, 273.46), -- Distract ped position
            Model = `MP_M_ShopKeep_01`, MoneyReward = {Min = 20000, Max = 50000}, -- Model and Money reward
            ResetTime = 180, AttackChance = 7, DistractTimeout = 600, -- reset time in minutes | AttackChance ped start shooting % | DistractTimeout in seconds
            DispatchEvents = {
                RobberyStart = { Message = locale("dispatch_robbery_start"), Label = locale("label_robbery"), Chance = 100.0 },
            }
        },

        Regals = {
            {
                Coords = vector3(544.9, 2668.68, 41.9), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "apple_juice",  Amount = 1 },
                    { Item = "chips",        Amount = 2 },
                    { Item = "ecola_small",  Amount = 1 },
                    { Item = "orange_big",   Amount = 1 },
                    { Item = "fishsticks",   Amount = 2 },
                    { Item = "flour",        Amount = 1 },
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
            {
                Coords = vector3(542.65, 2668.56, 41.97),
                ChanceOfPedCanSeeYou = 8,
                Rewards = {
                    { Item = "champ",        Amount = 1 },
                    { Item = "mustard",      Amount = 1 },
                    { Item = "ecola_big",    Amount = 1 },
                    { Item = "seafood",      Amount = 2 },
                    { Item = "sprunk_big",   Amount = 1 },
                    { Item = "fishsticks",   Amount = 1 },
                },
                DispatchEvents = {
                    Stealing   = { Message = "Shoplifter at regals", Label = locale("label_shoplifter"), Chance = 100.0 },
                }
            },
        },

        Cashier = {
            Coords = vec3(548.32, 2669.62, 42.34), InteractZone = vec3(549.09, 2669.7, 41.16), Heading = 92.88, -- Cashier position (object) | InteractZone where player will start animation there | heading to Cashier
            Rewards = {
                { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
            },
            Minigame = { oxlib = true, Memorygame = false, lockpick = false },
            DispatchEvents = {
                Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
            }
        },

        ExtraCashier = {
            {
                Coords = vec3(548.01, 2671.76, 42.34), -- Cashier position (object)
                InteractZone = vec3(548.75, 2671.79, 41.16), -- InteractZone where player will start animation there
                Heading = 92.48, -- heading to Cashier
                Rewards = {
                    { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
                },
                Minigame = { oxlib = true, Memorygame = false, lockpick = false},
                DispatchEvents = {
                    Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                    FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                    Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                    UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                    Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
                }
            },
        },

        Drill = {
            coords = vector3(544.01, 2662.6, 41.16), heading = 97.08,
            targetCoords = vector3(542.99, 2662.45, 42.44), crouch = false,
            interactionType = nil,  Difficulty = 'normal', 
            ResetTime = 180, CooldownTime = 0,
            RequiredItems = {
                { item = "drill", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 20000, MaxCount = 30000 },
                { Item = "diamond", Chance = 50.5, MinCount = 1, MaxCount = 2 },
                { Item = "gold", Chance = 50.5, MinCount = 3, MaxCount = 9 }  
            },
            cameraConfig = { offsetRight = 1.7, offsetForward = -1.0, offsetUp = 0.7,
                rotationOffset = 0.0, rotationX = -15.0, fov = 50.0 },

            duiOffset = { up = -0.17, forward = 0.34, left = -0.55 },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 30.0 },
                Failed = { Message = locale("dispatch_safe_breached"), Chance = 100.0 }
            }
        },
        Welding = {
            coords = vector3(547.66, 2664.08, 41.16),
            targetCoords = vector3(547.302, 2664.918, 42.314), heading = 29.09,
            interactionType = nil, offset = { forward = 0.0, left= 0.5, up = 0.28},
            weldingDuration = 45000, CooldownTime = 0, ResetTime = 180,
            prop = { name = "prop_weld_torch", bone = 28422, adjustment = {-0.01, 0.03, 0.02, 0.0, 0.0, -1.5} },
            RequiredItems = {
                { item = "weld_set", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 10000, MaxCount = 20000 },
                { Item = "jewels", Chance = 100.0, MinCount = 1, MaxCount = 2 },
                { Item = "coke", Chance = 50.0, MinCount = 3, MaxCount = 9 }
            },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 100.0 },
            },
            SafeObject = {
                { coords = vec4(547.302, 2664.918, 42.314, 4.8) }
            }
        }
    },
    ["24/7 Supermarkt Barbareno Rd."] = {
        Location = {
            Coords = vec3(-3244.3, 1005.79, 12.9), -- Location coords used for dispatch etc.
            Zone = { -- Inside of the store zone
                Height = { minZ = 8.0, maxZ = 15.5 },
                Points = { -- Corners of interior connecting to each other.
                    vec3(-3239.64, 1009.45, 13.23),
                    vec3(-3240.61, 998.89, 13.27),
                    vec3(-3251.64, 999.61, 13.31),
                    vec3(-3250.72, 1007.65, 13.88),
                    vec3(-3247.06, 1007.59, 14.94),
                    vec3(-3246.66, 1010.57, 14.45),
                }
            },
            BackStorePath = { -- Walking to backstore
                { pos = vec3(-3244.91, 1000.15, 11.83), time = 1000 },
            },
            BackStoreCoords = vec4(-3246.29, 1000.22, 11.83, 171.39), -- final destination after walking       
            DispatchEvents = {
                Shooting         = { Message =  locale("dispatch_shooting"), Label = locale("label_shooting"), Chance = 90.0 },
                Armed            = { Message = locale("dispatch_armed"), Label = locale("label_armed"), Chance = 100.0 },
                Keypad           = { Message = locale("dispatch_keypad"), Label = locale("label_alarm"), Chance = 40.0 },
                HackingFailed    = { Message = locale("dispatch_hacking_failed"), Label = locale("label_hacking_failed"), Chance = 100.0 },
                AlarmCodeIncorrect = { Message = locale("dispatch_alarm_code_incorrect"), Label = locale("label_alarm_code_incorrect"), Chance = 100.0 }
            }
        },

        Keypad = {
            Coords = vec3(-3239.975, 1005.915, 12.99), -- Keypad object position
            Heading = -90.4, -- Heading of Keypad
            Model = `prop_ld_keypad_01b` -- Keypad Model
        },
        Ped = { -- Shopkeeper
            Coords = vec4(-3243.36, 1000.17, 12.83, 353.33), -- Shopkeeper position
            InteractZone = vec4(-3243.23, 1001.81, 12.83, 177.27), -- Distract ped position
            Model = `MP_M_ShopKeep_01`, MoneyReward = {Min = 20000, Max = 50000}, -- Model and Money reward
            ResetTime = 180, AttackChance = 7, DistractTimeout = 600, -- reset time in minutes | AttackChance ped start shooting % | DistractTimeout in seconds
            DispatchEvents = {
                RobberyStart = { Message = locale("dispatch_robbery_start"), Label = locale("label_robbery"), Chance = 100.0 },
            }
        },

        Regals = {
            {
                Coords = vector3(-3244.07, 1004.63, 12.74), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "champ",        Amount = 1 },
                    { Item = "mustard",      Amount = 1 },
                    { Item = "ecola_big",    Amount = 1 },
                    { Item = "seafood",      Amount = 2 },
                    { Item = "sprunk_big",   Amount = 1 },
                    { Item = "fishsticks",   Amount = 1 },
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
            {
                Coords = vector3(-3243.81, 1006.85, 12.8),
                ChanceOfPedCanSeeYou = 8,
                Rewards = {
                    { Item = "beer_box",     Amount = 1 },
                    { Item = "cig_pack",     Amount = 2 },
                    { Item = "champ",        Amount = 1 },
                    { Item = "flour",        Amount = 2 },
                    { Item = "fishsticks",   Amount = 1 },
                    { Item = "ecola_small",  Amount = 1 },
                },
                DispatchEvents = {
                    Stealing   = { Message = "Shoplifter at regals", Label = locale("label_shoplifter"), Chance = 100.0 },
                }
            },
        },

        Cashier = {
            Coords = vec3(-3243.78, 1001.08, 13.02), InteractZone = vec3(-3243.79, 1000.15, 11.83), Heading = 353.93, -- Cashier position (object) | InteractZone where player will start animation there | heading to Cashier
            Rewards = {
                { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
            },
            Minigame = { oxlib = true, Memorygame = false, lockpick = false },
            DispatchEvents = {
                Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
            }
        },

        ExtraCashier = {
            {
                Coords = vec3(-3241.63, 1000.92, 13.02), -- Cashier position (object)
                InteractZone = vec3(-3241.66, 1000.1, 11.83), -- InteractZone where player will start animation there
                Heading = 352.44, -- heading to Cashier
                Rewards = {
                    { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
                },
                Minigame = { oxlib = true, Memorygame = false, lockpick = false},
                DispatchEvents = {
                    Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                    FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                    Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                    UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                    Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
                }
            },
        },

        Drill = {
            coords = vector3(-3249.75, 1006.84, 11.83), heading = 355.95,
            targetCoords = vector3(-3249.62, 1007.86, 13.15), crouch = false,
            interactionType = nil,  Difficulty = 'normal', 
            ResetTime = 180, CooldownTime = 0,
            RequiredItems = {
                { item = "drill", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 20000, MaxCount = 30000 },
                { Item = "diamond", Chance = 50.5, MinCount = 1, MaxCount = 2 },
                { Item = "gold", Chance = 50.5, MinCount = 3, MaxCount = 9 }  
            },
            cameraConfig = { offsetRight = 1.7, offsetForward = -1.0, offsetUp = 0.7,
                rotationOffset = 0.0, rotationX = -15.0, fov = 50.0 },

            duiOffset = { up = -0.17, forward = 0.34, left = -0.55 },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 30.0 },
                Failed = { Message = locale("dispatch_safe_breached"), Chance = 100.0 }
            }
        },
        Welding = {
            coords = vector3(-3249.13, 1003.05, 11.83),
            targetCoords = vector3(-3248.177, 1003.031, 13.046), heading = 278.87,
            interactionType = nil, offset = { forward = 0.0, left= 0.5, up = 0.28},
            weldingDuration = 45000, CooldownTime = 0, ResetTime = 180,
            prop = { name = "prop_weld_torch", bone = 28422, adjustment = {-0.01, 0.03, 0.02, 0.0, 0.0, -1.5} },
            RequiredItems = {
                { item = "weld_set", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 10000, MaxCount = 20000 },
                { Item = "jewels", Chance = 100.0, MinCount = 1, MaxCount = 2 },
                { Item = "coke", Chance = 50.0, MinCount = 3, MaxCount = 9 }
            },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 100.0 },
            },
            SafeObject = {
                { coords = vec4(-3248.177, 1003.031, 13.046, -95.259) }
            }
        }
    },
    ["24/7 Supermarkt Ineseno Road"] = {
        Location = {
            Coords = vec3(-3042.56, 589.33, 7.88), -- Location coords used for dispatch etc.
            Zone = { -- Inside of the store zone
                Height = { minZ = 6.0, maxZ = 10.5 },
                Points = { -- Corners of interior connecting to each other.
                    vec3(-3037.19, 584.37, 8.36),
                    vec3(-3047.35, 580.98, 8.44),
                    vec3(-3049.58, 588.09, 8.31),
                    vec3(-3046.5, 589.62, 10.0),
                    vec3(-3046.94, 592.33, 9.871),
                    vec3(-3040.33, 593.9, 8.7),
                }
            },
            BackStorePath = { -- Walking to backstore
                { pos = vec3(-3041.41, 583.69, 6.91), time = 1000 },
            },
            BackStoreCoords = vec4(-3042.81, 583.11, 6.91, 198.7), -- final destination after walking       
            DispatchEvents = {
                Shooting         = { Message =  locale("dispatch_shooting"), Label = locale("label_shooting"), Chance = 90.0 },
                Armed            = { Message = locale("dispatch_armed"), Label = locale("label_armed"), Chance = 100.0 },
                Keypad           = { Message = locale("dispatch_keypad"), Label = locale("label_alarm"), Chance = 40.0 },
                HackingFailed    = { Message = locale("dispatch_hacking_failed"), Label = locale("label_hacking_failed"), Chance = 100.0 },
                AlarmCodeIncorrect = { Message = locale("dispatch_alarm_code_incorrect"), Label = locale("label_alarm_code_incorrect"), Chance = 100.0 }
            }
        },

        Keypad = {
            Coords = vec3(-3039.139, 590.868, 8.149), -- Keypad object position
            Heading = -78.04, -- Heading of Keypad
            Model = `prop_ld_keypad_01b` -- Keypad Model
        },
        Ped = { -- Shopkeeper
            Coords = vec4(-3040.14, 584.2, 7.91, 17.67), -- Shopkeeper position
            InteractZone = vec4(-3040.57, 585.92, 7.91, 193.13), -- Distract ped position
            Model = `MP_M_ShopKeep_01`, MoneyReward = {Min = 20000, Max = 50000}, -- Model and Money reward
            ResetTime = 180, AttackChance = 7, DistractTimeout = 600, -- reset time in minutes | AttackChance ped start shooting % | DistractTimeout in seconds
            DispatchEvents = {
                RobberyStart = { Message = locale("dispatch_robbery_start"), Label = locale("label_robbery"), Chance = 100.0 },
            }
        },

        Regals = {
            {
                Coords = vector3(-3042.28, 588.22, 7.89), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "apple_juice",  Amount = 1 },
                    { Item = "chips",        Amount = 2 },
                    { Item = "ecola_small",  Amount = 1 },
                    { Item = "orange_big",   Amount = 1 },
                    { Item = "fishsticks",   Amount = 2 },
                    { Item = "flour",        Amount = 1 },
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
            {
                Coords = vector3(-3042.9, 590.29, 7.81),
                ChanceOfPedCanSeeYou = 8,
                Rewards = {
                    { Item = "apple_juice",  Amount = 1 },
                    { Item = "chips",        Amount = 2 },
                    { Item = "ecola_small",  Amount = 1 },
                    { Item = "orange_big",   Amount = 1 },
                    { Item = "fishsticks",   Amount = 2 },
                    { Item = "flour",        Amount = 1 },
                },
                DispatchEvents = {
                    Stealing   = { Message = "Shoplifter at regals", Label = locale("label_shoplifter"), Chance = 100.0 },
                }
            },
        },

        Cashier = {
            Coords = vec3(-3040.79, 584.96, 8.09), InteractZone = vec3(-3040.48, 584.2, 6.91), Heading = 24.93, -- Cashier position (object) | InteractZone where player will start animation there | heading to Cashier
            Rewards = {
                { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
            },
            Minigame = { oxlib = true, Memorygame = false, lockpick = false },
            DispatchEvents = {
                Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
            }
        },

        ExtraCashier = {
            {
                Coords = vec3(-3038.75, 585.65, 8.09), -- Cashier position (object)
                InteractZone = vec3(-3038.63, 584.91, 6.91), -- InteractZone where player will start animation there
                Heading = 24.93, -- heading to Cashier
                Rewards = {
                    { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
                },
                Minigame = { oxlib = true, Memorygame = false, lockpick = false},
                DispatchEvents = {
                    Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                    FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                    Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                    UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                    Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
                }
            },
        },

        Drill = {
            coords = vector3(-3048.45, 587.97, 6.91), heading = 17.98,
            targetCoords = vector3(-3048.78, 588.86, 8.12), crouch = false,
            interactionType = nil,  Difficulty = 'normal', 
            ResetTime = 180, CooldownTime = 0,
            RequiredItems = {
                { item = "drill", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 20000, MaxCount = 30000 },
                { Item = "diamond", Chance = 50.5, MinCount = 1, MaxCount = 2 },
                { Item = "gold", Chance = 50.5, MinCount = 3, MaxCount = 9 }  
            },
            cameraConfig = { offsetRight = 1.7, offsetForward = -1.0, offsetUp = 0.7,
                rotationOffset = 0.0, rotationX = -15.0, fov = 50.0 },

            duiOffset = { up = -0.00, forward = 0.34, left = -0.6 },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 30.0 },
                Failed = { Message = locale("dispatch_safe_breached"), Chance = 100.0 }
            }
        },
        Welding = {
            coords = vector3(-3046.46, 584.82, 6.91),
            targetCoords = vector3(-3045.591, 585.063, 8.021), heading = 304.25,
            interactionType = nil, offset = { forward = 0.0, left= 0.5, up = 0.28},
            weldingDuration = 45000, CooldownTime = 0, ResetTime = 180,
            prop = { name = "prop_weld_torch", bone = 28422, adjustment = {-0.01, 0.03, 0.02, 0.0, 0.0, -1.5} },
            RequiredItems = {
                { item = "weld_set", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 10000, MaxCount = 20000 },
                { Item = "jewels", Chance = 100.0, MinCount = 1, MaxCount = 2 },
                { Item = "coke", Chance = 50.0, MinCount = 3, MaxCount = 9 }
            },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 100.0 },
            },
            SafeObject = {
                { coords = vec4(-3045.591, 585.063, 8.021, -73.717) }
            }
        }
    },
    ["Rob's Liquor Great Ocean Hwy"] = {
        Location = {
            Coords = vec3(-2969.62, 390.14, 15.47), -- Location coords used for dispatch etc.
            Zone = { -- Inside of the store zone
                Height = { minZ = 13.0, maxZ = 17.5 },
                Points = { -- Corners of interior connecting to each other.
                    vec3(-2972.49, 387.38, 15.65),
                    vec3(-2972.12, 394.18, 15.85),
                    vec3(-2962.76, 393.84, 15.69),
                    vec3(-2957.14, 390.09, 15.18),
                    vec3(-2957.44, 386.05, 14.83),
                }
            },
            BackStorePath = { -- Walking to backstore
                { pos = vec3(-2965.81, 392.77, 14.041), time = 1000 },
            },
            BackStoreCoords = vec4(-2964.93, 392.93, 14.04, 259.57), -- final destination after walking       
            DispatchEvents = {
                Shooting         = { Message =  locale("dispatch_shooting"), Label = locale("label_shooting"), Chance = 90.0 },
                Armed            = { Message = locale("dispatch_armed"), Label = locale("label_armed"), Chance = 100.0 },
                Keypad           = { Message = locale("dispatch_keypad"), Label = locale("label_alarm"), Chance = 40.0 },
                HackingFailed    = { Message = locale("dispatch_hacking_failed"), Label = locale("label_hacking_failed"), Chance = 100.0 },
                AlarmCodeIncorrect = { Message = locale("dispatch_alarm_code_incorrect"), Label = locale("label_alarm_code_incorrect"), Chance = 100.0 }
            }
        },

        Keypad = {
            Coords = vec3(-2972.497, 391.981, 15.210), -- Keypad object position
            Heading = 89.64, -- Heading of Keypad
            Model = `prop_ld_keypad_01b` -- Keypad Model
        },
        Ped = { -- Shopkeeper
            Coords = vec4(-2966.01, 391.3, 15.04, 87.93), -- Shopkeeper position
            InteractZone = vec4(-2967.76, 391.18, 15.04, 271.01), -- Distract ped position
            Model = `MP_M_ShopKeep_01`, MoneyReward = {Min = 20000, Max = 50000}, -- Model and Money reward
            ResetTime = 180, AttackChance = 7, DistractTimeout = 600, -- reset time in minutes | AttackChance ped start shooting % | DistractTimeout in seconds
            DispatchEvents = {
                RobberyStart = { Message = locale("dispatch_robbery_start"), Label = locale("label_robbery"), Chance = 100.0 },
            }
        },

        Regals = {
            {
                Coords = vector3(-2970.03, 391.92, 15.06), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "beer_box",     Amount = 2 },
                    { Item = "champ",     Amount = 2 },
                    { Item = "cig_pack",         Amount = 2 },
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
        },

        Cashier = {
            Coords = vec3(-2966.98, 390.9, 15.15), InteractZone = vec3(-2966.98, 390.9, 15.15), Heading = 83.36, -- Cashier position (object) | InteractZone where player will start animation there | heading to Cashier
            Rewards = {
                { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
            },
            Minigame = { oxlib = true, Memorygame = false, lockpick = false },
            DispatchEvents = {
                Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
            }
        },

        Drill = {
            coords = vector3(-2959.53, 387.62, 13.04), heading = 176.03,
            targetCoords = vector3(-2959.63, 386.64, 13.67), crouch = true,
            interactionType = nil,  Difficulty = 'normal', 
            ResetTime = 180, CooldownTime = 0,
            RequiredItems = {
                { item = "drill", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 20000, MaxCount = 30000 },
                { Item = "diamond", Chance = 50.5, MinCount = 1, MaxCount = 2 },
                { Item = "gold", Chance = 50.5, MinCount = 3, MaxCount = 9 }  
            },
            duiOffset = {up = 0.1, forward = 0.3, left = 0.35},
            cameraConfig = { offsetRight = -1.3, offsetForward = -1.0, offsetUp = 0.5,
                rotationOffset = 0.0, rotationX = -15.0, fov = 50.0 },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 30.0 },
                Failed = { Message = locale("dispatch_safe_breached"), Chance = 100.0 }
            }
        },
        Welding = {
            coords = vector3(-2959.89, 389.83, 13.04),
            targetCoords = vector3(-2959.580, 390.486, 14.015), heading = 355.6,
            interactionType = nil, offset = { forward = 0.0, left= 0.5, up = 0.28},
            weldingDuration = 45000, CooldownTime = 0, ResetTime = 180,
            prop = { name = "prop_weld_torch", bone = 28422, adjustment = {-0.01, 0.03, 0.02, 0.0, 0.0, -1.5} },
            RequiredItems = {
                { item = "weld_set", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 10000, MaxCount = 20000 },
                { Item = "jewels", Chance = 100.0, MinCount = 1, MaxCount = 2 },
                { Item = "coke", Chance = 50.0, MinCount = 3, MaxCount = 9 }
            },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 100.0 },
            },
            SafeObject = {
                { coords = vec4(-2959.580, 390.486, 14.015, -4.449) }
            }
        }
    },
    ["Limited Ltd Banham Canyon Dr."] = {
        Location = {
            Coords = vec3(-1824.84, 791.1, 138.24), -- Location coords used for dispatch etc.
            Zone = { -- Inside of the store zone
                Height = { minZ = 136.0, maxZ = 140.5 },
                Points = { -- Corners of interior connecting to each other.
                    vec3(-1817.38, 793.09, 138.05),
                    vec3(-1827.42, 783.84, 138.5),
                    vec3(-1832.54, 789.42, 138.47),
                    vec3(-1830.17, 798.89, 140.13),
                    vec3(-1826.07, 802.88, 138.81),
                }
            },
            BackStorePath = { -- Walking to backstore
                { pos = vec3(-1821.57, 796.08, 137.09), time = 1000 },
                { pos = vec3(-1823.31, 798.24, 137.1), time = 2000 },
            },
            BackStoreCoords = vec4(-1825.69, 801.09, 138.11, 39.41), -- final destination after walking       
            DispatchEvents = {
                Shooting         = { Message =  locale("dispatch_shooting"), Label = locale("label_shooting"), Chance = 90.0 },
                Armed            = { Message = locale("dispatch_armed"), Label = locale("label_armed"), Chance = 100.0 },
                Keypad           = { Message = locale("dispatch_keypad"), Label = locale("label_alarm"), Chance = 40.0 },
                HackingFailed    = { Message = locale("dispatch_hacking_failed"), Label = locale("label_hacking_failed"), Chance = 100.0 },
                AlarmCodeIncorrect = { Message = locale("dispatch_alarm_code_incorrect"), Label = locale("label_alarm_code_incorrect"), Chance = 100.0 }
            }
        },

        Keypad = {
            Coords = vec3(-1823.511, 787.390, 138.436), -- Keypad object position
            Heading = -143.23, -- Heading of Keypad
            Model = `prop_ld_keypad_01b` -- Keypad Model
        },
        Ped = { -- Shopkeeper
            Coords = vec4(-1820.06, 794.94, 138.08, 131.52), -- Shopkeeper position
            InteractZone = vec4(-1821.36, 793.73, 138.11, 310.55), -- Distract ped position
            Model = `MP_M_ShopKeep_01`, MoneyReward = {Min = 20000, Max = 50000}, -- Model and Money reward
            ResetTime = 180, AttackChance = 7, DistractTimeout = 600, -- reset time in minutes | AttackChance ped start shooting % | DistractTimeout in seconds
            DispatchEvents = {
                RobberyStart = { Message = locale("dispatch_robbery_start"), Label = locale("label_robbery"), Chance = 100.0 },
            }
        },

        Regals = {
            {
                Coords = vector3(-1823.8, 792.1, 138.21), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "champ",        Amount = 1 },
                    { Item = "mustard",      Amount = 1 },
                    { Item = "ecola_big",    Amount = 1 },
                    { Item = "seafood",      Amount = 2 },
                    { Item = "sprunk_big",   Amount = 1 },
                    { Item = "fishsticks",   Amount = 1 },
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
            {
                Coords = vector3(-1826.11, 790.52, 137.97), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "champ",        Amount = 1 },
                    { Item = "mustard",      Amount = 1 },
                    { Item = "ecola_big",    Amount = 1 },
                    { Item = "seafood",      Amount = 2 },
                    { Item = "sprunk_big",   Amount = 1 },
                    { Item = "fishsticks",   Amount = 1 },
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
            {
                Coords = vector3(-1826.19, 789.08, 138.19), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "champ",        Amount = 1 },
                    { Item = "mustard",      Amount = 1 },
                    { Item = "ecola_big",    Amount = 1 },
                    { Item = "seafood",      Amount = 2 },
                    { Item = "sprunk_big",   Amount = 1 },
                    { Item = "fishsticks",   Amount = 1 },
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
            {
                Coords = vector3(-1828.34, 789.13, 138.19), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "champ",        Amount = 1 },
                    { Item = "mustard",      Amount = 1 },
                    { Item = "ecola_big",    Amount = 1 },
                    { Item = "seafood",      Amount = 2 },
                    { Item = "sprunk_big",   Amount = 1 },
                    { Item = "fishsticks",   Amount = 1 },
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
        },

        Cashier = {
            Coords = vec3(-1820.47, 793.82, 138.21), InteractZone = vec3(-1819.79, 794.5, 137.08), Heading = 126.58, -- Cashier position (object) | InteractZone where player will start animation there | heading to Cashier
            Rewards = {
                { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
            },
            Minigame = { oxlib = true, Memorygame = false, lockpick = false },
            DispatchEvents = {
                Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
            }
        },

        ExtraCashier = {
            {
                Coords = vec3(-1819.09, 792.32, 138.21), -- Cashier position (object)
                InteractZone = vec3(-1818.8, 793.21, 137.08), -- InteractZone where player will start animation there
                Heading = 166.7, -- heading to Cashier
                Rewards = {
                    { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
                },
                Minigame = { oxlib = true, Memorygame = false, lockpick = false},
                DispatchEvents = {
                    Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                    FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                    Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                    UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                    Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
                }
            },
        },

        Drill = {
            coords = vector3(-1828.87, 799.17, 137.18), heading = 136.62,
            targetCoords = vector3(-1829.57, 798.39, 137.5), crouch = true,
            interactionType = nil,  Difficulty = 'normal', 
            ResetTime = 180, CooldownTime = 0,
            RequiredItems = {
                { item = "drill", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 20000, MaxCount = 30000 },
                { Item = "diamond", Chance = 50.5, MinCount = 1, MaxCount = 2 },
                { Item = "gold", Chance = 50.5, MinCount = 3, MaxCount = 9 }  
            },
            duiOffset = {up = 0.33, forward = 0.35, left = 0.4},
            cameraConfig = { offsetRight = -1.2, offsetForward = -1.0, offsetUp = 0.5,
                rotationOffset = 0.0, rotationX = -15.0, fov = 50.0 },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 30.0 },
                Failed = { Message = locale("dispatch_safe_breached"), Chance = 100.0 }
            }
        },
        Welding = {
            coords = vector3(-1829.14, 798.97, 137.19),
            targetCoords = vector3(-1829.540, 799.753, 138.300), heading = 42.79,
            interactionType = nil, offset = { forward = 0.0, left= 0.5, up = 0.28},
            weldingDuration = 45000, CooldownTime = 0, ResetTime = 180,
            prop = { name = "prop_weld_torch", bone = 28422, adjustment = {-0.01, 0.03, 0.02, 0.0, 0.0, -1.5} },
            RequiredItems = {
                { item = "weld_set", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 10000, MaxCount = 20000 },
                { Item = "jewels", Chance = 100.0, MinCount = 1, MaxCount = 2 },
                { Item = "coke", Chance = 50.0, MinCount = 3, MaxCount = 9 }
            },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 100.0 },
            },
            SafeObject = {
                { coords = vec4(-1829.540, 799.753, 138.300, 42.187) }
            }
        }
    },
    ["24/7 Supermarkt Clinton Ave"] = {
        Location = {
            Coords = vec3(382.11, 322.23, 106.02), -- Location coords used for dispatch etc.
            Zone = { -- Inside of the store zone
                Height = { minZ = 101.0, maxZ = 106.5 },
                Points = { -- Corners of interior connecting to each other.
                    vec3(382.11, 322.23, 106.02),
                    vec3(371.36, 324.96, 106.05),
                    vec3(373.97, 335.44, 104.05),
                    vec3(381.55, 333.57, 103.83),
                    vec3(380.96, 329.86, 105.67),
                    vec3(383.81, 329.08, 106.21),
                }
            },
            BackStorePath = { -- Walking to backstore
                { pos = vec3(373.22, 328.96, 102.57), time = 1000 },
            },
            BackStoreCoords = vec4(373.4, 330.37, 103.57, 71.86), -- final destination after walking       
            DispatchEvents = {
                Shooting         = { Message =  locale("dispatch_shooting"), Label = locale("label_shooting"), Chance = 90.0 },
                Armed            = { Message = locale("dispatch_armed"), Label = locale("label_armed"), Chance = 100.0 },
                Keypad           = { Message = locale("dispatch_keypad"), Label = locale("label_alarm"), Chance = 40.0 },
                HackingFailed    = { Message = locale("dispatch_hacking_failed"), Label = locale("label_hacking_failed"), Chance = 100.0 },
                AlarmCodeIncorrect = { Message = locale("dispatch_alarm_code_incorrect"), Label = locale("label_alarm_code_incorrect"), Chance = 100.0 },
            }
        },

        Keypad = {
            Coords = vec3(378.038, 323.217, 103.902), -- Keypad object position
            Heading = 162.23, -- Heading of Keypad
            Model = `prop_ld_keypad_01b` -- Keypad Model
        },
        Ped = { -- Shopkeeper
            Coords = vec4(372.74, 327.45, 103.57, 257.8), -- Shopkeeper position
            InteractZone = vec4(374.57, 326.99, 103.57, 73.5), -- Distract ped position
            Model = `MP_M_ShopKeep_01`, MoneyReward = {Min = 20000, Max = 50000}, -- Model and Money reward
            ResetTime = 180, AttackChance = 7, DistractTimeout = 600, -- reset time in minutes | AttackChance ped start shooting % | DistractTimeout in seconds
            DispatchEvents = {
                RobberyStart = { Message = locale("dispatch_robbery_start"), Label = locale("label_robbery"), Chance = 100.0 },
            }
        },

        Regals = {
            {
                Coords = vector3(377.36, 327.25, 103.46), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "apple_juice",  Amount = 1 },
                    { Item = "chips",        Amount = 2 },
                    { Item = "ecola_small",  Amount = 1 },
                    { Item = "orange_big",   Amount = 1 },
                    { Item = "fishsticks",   Amount = 2 },
                    { Item = "flour",        Amount = 1 },
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
            {
                Coords = vector3(379.58, 326.79, 103.46), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "apple_juice",  Amount = 1 },
                    { Item = "chips",        Amount = 2 },
                    { Item = "ecola_small",  Amount = 1 },
                    { Item = "orange_big",   Amount = 1 },
                    { Item = "fishsticks",   Amount = 2 },
                    { Item = "flour",        Amount = 1 },
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
        },

        Cashier = {
            Coords = vec3(373.89, 327.74, 103.75), InteractZone = vec3(373.06, 327.86, 102.57), Heading = 255.48, -- Cashier position (object) | InteractZone where player will start animation there | heading to Cashier
            Rewards = {
                { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
            },
            Minigame = { oxlib = true, Memorygame = false, lockpick = false },
            DispatchEvents = {
                Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
            }
        },

        ExtraCashier = {
            {
                Coords = vec3(373.39, 325.64, 103.75), -- Cashier position (object)
                InteractZone = vec3(372.78, 325.79, 102.57), -- InteractZone where player will start animation there
                Heading = 255.48, -- heading to Cashier
                Rewards = {
                    { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
                },
                Minigame = { oxlib = true, Memorygame = false, lockpick = false},
                DispatchEvents = {
                    Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                    FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                    Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                    UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                    Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
                }
            },
        },

        Drill = {
            coords = vector3(380.58, 332.67, 102.57), heading = 260.36,
            targetCoords = vector3(381.29, 332.49, 103.89), crouch = false,
            interactionType = nil,  Difficulty = 'normal', 
            ResetTime = 180, CooldownTime = 0,
            RequiredItems = {
                { item = "drill", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 20000, MaxCount = 30000 },
                { Item = "diamond", Chance = 50.5, MinCount = 1, MaxCount = 2 },
                { Item = "gold", Chance = 50.5, MinCount = 3, MaxCount = 9 }  
            },
            cameraConfig = { offsetRight = 1.7, offsetForward = -1.0, offsetUp = 0.7,
                rotationOffset = 0.0, rotationX = -15.0, fov = 50.0 },

            duiOffset = { up = -0.17, forward = 0.24, left = -0.57 },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 30.0 },
                Failed = { Message = locale("dispatch_safe_breached"), Chance = 100.0 }
            }
        },
        Welding = {
            coords = vector3(376.69, 332.7, 102.57),
            targetCoords = vector3(376.533, 331.750, 103.637), heading = 181.88,
            interactionType = nil, offset = { forward = 0.0, left= 0.5, up = 0.28},
            weldingDuration = 45000, CooldownTime = 0, ResetTime = 180,
            prop = { name = "prop_weld_torch", bone = 28422, adjustment = {-0.01, 0.03, 0.02, 0.0, 0.0, -1.5} },
            RequiredItems = {
                { item = "weld_set", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 10000, MaxCount = 20000 },
                { Item = "jewels", Chance = 100.0, MinCount = 1, MaxCount = 2 },
                { Item = "coke", Chance = 50.0, MinCount = 3, MaxCount = 9 }
            },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 100.0 },
            },
            SafeObject = {
                { coords = vec4(376.533, 331.750, 103.637, 165.9) }
            }
        }
    },
    ["Limited Ltd West Mirror Drive"] = {
        Location = {
            Coords = vec3(1157.89, -323.94, 69.1), -- Location coords used for dispatch etc.
            Zone = { -- Inside of the store zone
                Height = { minZ = 65.0, maxZ = 71.5 },
                Points = { -- Corners of interior connecting to each other.
                    vec3(1153.09, -327.5, 68.91),
                    vec3(1151.77, -320.2, 68.88),
                    vec3(1159.16, -318.48, 71.3),
                    vec3(1158.41, -313.25, 70.91),
                    vec3(1164.4, -312.13, 71.24),
                    vec3(1166.27, -324.97, 69.74),
                }
            },
            BackStorePath = { -- Walking to backstore
                { pos = vec3(1164.47, -320.75, 68.21), time = 1000 },
                { pos = vec3(1164.14, -317.18, 68.21), time = 2000 },
            },
            BackStoreCoords = vec4(1163.82, -313.83, 69.21, 8.97), -- final destination after walking       
            DispatchEvents = {
                Shooting         = { Message =  locale("dispatch_shooting"), Label = locale("label_shooting"), Chance = 90.0 },
                Armed            = { Message = locale("dispatch_armed"), Label = locale("label_armed"), Chance = 100.0 },
                Keypad           = { Message = locale("dispatch_keypad"), Label = locale("label_alarm"), Chance = 40.0 },
                HackingFailed    = { Message = locale("dispatch_hacking_failed"), Label = locale("label_hacking_failed"), Chance = 100.0 },
                AlarmCodeIncorrect = { Message = locale("dispatch_alarm_code_incorrect"), Label = locale("label_alarm_code_incorrect"), Chance = 100.0 }
            }
        },

        Keypad = {
            Coords = vec3(1158.145, -326.684, 69.584), -- Keypad object position
            Heading = -169.23, -- Heading of Keypad
            Model = `prop_ld_keypad_01b` -- Keypad Model
        },
        Ped = { -- Shopkeeper
            Coords = vec4(1165.12, -322.14, 69.21, 94.41), -- Shopkeeper position
            InteractZone = vec4(1163.44, -322.4, 69.21, 291.11), -- Distract ped position
            Model = `MP_M_ShopKeep_01`, MoneyReward = {Min = 20000, Max = 50000}, -- Model and Money reward
            ResetTime = 180, AttackChance = 7, DistractTimeout = 600, -- reset time in minutes | AttackChance ped start shooting % | DistractTimeout in seconds
            DispatchEvents = {
                RobberyStart = { Message = locale("dispatch_robbery_start"), Label = locale("label_robbery"), Chance = 100.0 },
            }
        },

        Regals = {
            {
                Coords = vector3(1160.9, -322.05, 69.26), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "apple_juice",  Amount = 2 },
                    { Item = "chips",        Amount = 1 },
                    { Item = "coke",         Amount = 1 },
                    { Item = "sweetcorn",    Amount = 1 },
                    { Item = "mayo",         Amount = 1 },
                    { Item = "orange_big",   Amount = 2 },
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
            {
                Coords = vector3(1158.34, -321.67, 69.07), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "apple_juice",  Amount = 2 },
                    { Item = "chips",        Amount = 1 },
                    { Item = "coke",         Amount = 1 },
                    { Item = "sweetcorn",    Amount = 1 },
                    { Item = "mayo",         Amount = 1 },
                    { Item = "orange_big",   Amount = 2 },
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
            {
                Coords = vector3(1157.48, -322.96, 69.06), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "apple_juice",  Amount = 2 },
                    { Item = "chips",        Amount = 1 },
                    { Item = "coke",         Amount = 1 },
                    { Item = "sweetcorn",    Amount = 1 },
                    { Item = "mayo",         Amount = 1 },
                    { Item = "orange_big",   Amount = 2 },
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
            {
                Coords = vector3(1155.1, -322.55, 68.96), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "apple_juice",  Amount = 2 },
                    { Item = "chips",        Amount = 1 },
                    { Item = "coke",         Amount = 1 },
                    { Item = "sweetcorn",    Amount = 1 },
                    { Item = "mayo",         Amount = 1 },
                    { Item = "orange_big",   Amount = 2 },
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
        },

        Cashier = {
            Coords = vec3(1164.21, -322.89, 69.32), InteractZone = vec3(1165.17, -322.69, 68.21), Heading = 102.0, -- Cashier position (object) | InteractZone where player will start animation there | heading to Cashier
            Rewards = {
                { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
            },
            Minigame = { oxlib = true, Memorygame = false, lockpick = false },
            DispatchEvents = {
                Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
            }
        },

        ExtraCashier = {
            {
                Coords = vec3(1164.44, -324.54, 69.2), -- Cashier position (object)
                InteractZone = vec3(1165.38, -324.43, 68.211), -- InteractZone where player will start animation there
                Heading = 123.98, -- heading to Cashier
                Rewards = {
                    { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
                },
                Minigame = { oxlib = true, Memorygame = false, lockpick = false},
                DispatchEvents = {
                    Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                    FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                    Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                    UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                    Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
                }
            },
        },

        Drill = {
            coords = vector3(1160.01, -313.87, 68.21), heading = 105.39,
            targetCoords = vector3(1159.23, -314.11, 68.58), crouch = true,
            interactionType = nil,  Difficulty = 'normal', 
            ResetTime = 180, CooldownTime = 0,
            RequiredItems = {
                { item = "drill", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 20000, MaxCount = 30000 },
                { Item = "diamond", Chance = 50.5, MinCount = 1, MaxCount = 2 },
                { Item = "gold", Chance = 50.5, MinCount = 3, MaxCount = 9 }  
            },
            duiOffset = {up = 0.3, forward = 0.35, left = 0.5},
            cameraConfig = { offsetRight = -1.2, offsetForward = -1.0, offsetUp = 0.5,
                rotationOffset = 0.0, rotationX = -15.0, fov = 50.0 },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 30.0 },
                Failed = { Message = locale("dispatch_safe_breached"), Chance = 100.0 }
            }
        },
        Welding = {
            coords = vector3(1159.75, -313.79, 68.21),
            targetCoords = vector3(1159.754, -312.998, 69.375), heading = 7.87,
            interactionType = nil, offset = { forward = 0.0, left= 0.5, up = 0.28},
            weldingDuration = 45000, CooldownTime = 0, ResetTime = 180,
            prop = { name = "prop_weld_torch", bone = 28422, adjustment = {-0.01, 0.03, 0.02, 0.0, 0.0, -1.5} },
            RequiredItems = {
                { item = "weld_set", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 10000, MaxCount = 20000 },
                { Item = "jewels", Chance = 100.0, MinCount = 1, MaxCount = 2 },
                { Item = "coke", Chance = 50.0, MinCount = 3, MaxCount = 9 }
            },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 100.0 },
            },
            SafeObject = {
                { coords = vec4(1159.754, -312.998, 69.375, 7.9) }
            }
        }
    },
    ["Rob's Liquor El Rancho Blvd."] = {
        Location = {
            Coords = vec3(1136.47, -981.66, 45.4), -- Location coords used for dispatch etc.
            Zone = { -- Inside of the store zone
                Height = { minZ = 44.0, maxZ = 49.1 },
                Points = { -- Corners of interior connecting to each other.
                    vec3(1139.41, -977.76, 46.2),
                    vec3(1140.63, -984.63, 46.24),
                    vec3(1125.14, -986.47, 46.11),
                    vec3(1124.15, -979.12, 45.26),
                }
            },
            BackStorePath = { -- Walking to backstore
                { pos = vec3(1134.23, -983.94, 45.42), time = 1000 },
            },
            BackStoreCoords = vec4(1133.13, -984.37, 46.42, 94.73), -- final destination after walking       
            DispatchEvents = {
                Shooting         = { Message =  locale("dispatch_shooting"), Label = locale("label_shooting"), Chance = 90.0 },
                Armed            = { Message = locale("dispatch_armed"), Label = locale("label_armed"), Chance = 100.0 },
                Keypad           = { Message = locale("dispatch_keypad"), Label = locale("label_alarm"), Chance = 40.0 },
                HackingFailed    = { Message = locale("dispatch_hacking_failed"), Label = locale("label_hacking_failed"), Chance = 100.0 },
                AlarmCodeIncorrect = { Message = locale("dispatch_alarm_code_incorrect"), Label = locale("label_alarm_code_incorrect"), Chance = 100.0 }
            }
        },

        Keypad = {
            Coords = vec3(1140.419, -982.321, 46.704), -- Keypad object position
            Heading = -81.93, -- Heading of Keypad
            Model = `prop_ld_keypad_01b` -- Keypad Model
        },
        Ped = { -- Shopkeeper
            Coords = vec4(1133.87, -982.99, 46.42, 276.74), -- Shopkeeper position
            InteractZone = vec4(1135.75, -982.79, 46.42, 97.93), -- Distract ped position
            Model = `MP_M_ShopKeep_01`, MoneyReward = {Min = 20000, Max = 50000}, -- Model and Money reward
            ResetTime = 180, AttackChance = 7, DistractTimeout = 600, -- reset time in minutes | AttackChance ped start shooting % | DistractTimeout in seconds
            DispatchEvents = {
                RobberyStart = { Message = locale("dispatch_robbery_start"), Label = locale("label_robbery"), Chance = 100.0 },
            }
        },

        Regals = {
            {
                Coords = vector3(1137.67, -982.78, 46.12), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "beer_box",     Amount = 3 },
                    { Item = "cig_pack",     Amount = 2 },
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
            {
                Coords = vector3(1136.73, -978.31, 46.51), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "beer_box",     Amount = 3 },
                    { Item = "cig_pack",     Amount = 2 },
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
        },

        Cashier = {
            Coords = vec3(1134.76, -982.37, 46.52), InteractZone = vec3(1133.83, -982.54, 45.421), Heading = 273.15, -- Cashier position (object) | InteractZone where player will start animation there | heading to Cashier
            Rewards = {
                { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
            },
            Minigame = { oxlib = true, Memorygame = false, lockpick = false },
            DispatchEvents = {
                Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
            }
        },

        Drill = {
            coords = vector3(1126.89, -980.65, 44.42), heading = 5.49,
            targetCoords = vector3(1126.76, -979.75, 44.97), crouch = true,
            interactionType = nil,  Difficulty = 'normal', 
            ResetTime = 180, CooldownTime = 0,
            RequiredItems = {
                { item = "drill", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 20000, MaxCount = 30000 },
                { Item = "diamond", Chance = 50.5, MinCount = 1, MaxCount = 2 },
                { Item = "gold", Chance = 50.5, MinCount = 3, MaxCount = 9 }  
            },
            duiOffset = {up = 0.1, forward = 0.3, left = 0.45},
            cameraConfig = { offsetRight = -1.3, offsetForward = -1.0, offsetUp = 0.5,
                rotationOffset = 0.0, rotationX = -15.0, fov = 50.0 },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 30.0 },
                Failed = { Message = locale("dispatch_safe_breached"), Chance = 100.0 }
            }
        },
        Welding = {
            coords = vector3(1127.41, -982.71, 44.42),
            targetCoords = vector3(1127.244, -983.446, 45.437), heading = -172.767,
            interactionType = nil, offset = { forward = 0.0, left= 0.5, up = 0.28},
            weldingDuration = 45000, CooldownTime = 0, ResetTime = 180,
            prop = { name = "prop_weld_torch", bone = 28422, adjustment = {-0.01, 0.03, 0.02, 0.0, 0.0, -1.5} },
            RequiredItems = {
                { item = "weld_set", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 10000, MaxCount = 20000 },
                { Item = "jewels", Chance = 100.0, MinCount = 1, MaxCount = 2 },
                { Item = "coke", Chance = 50.0, MinCount = 3, MaxCount = 9 }
            },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 100.0 },
            },
            SafeObject = {
                { coords = vec4(1127.244, -983.446, 45.437, -172.767) }
            }
        }
    },
    ["Limited Ltd Ginger St."] = {
        Location = {
            Coords = vec3(-711.83, -913.05, 18.22), -- Location coords used for dispatch etc.
            Zone = { -- Inside of the store zone
                Height = { minZ = 14.5, maxZ = 21.5 },
                Points = { -- Corners of interior connecting to each other.
                    vec3(-718.48, -916.32, 18.81),
                    vec3(-718.5, -908.58, 21.52),
                    vec3(-710.6, -908.75, 19.4),
                    vec3(-711.02, -903.27, 21.06),
                    vec3(-704.75, -903.27, 19.53),
                    vec3(-704.87, -916.24, 19.71),
                }
            },
            BackStorePath = { -- Walking to backstore
                { pos = vec3(-705.94, -911.8, 18.22), time = 1000 },
                { pos = vec3(-705.77, -908.3, 18.22), time = 2000 },
            },
            BackStoreCoords = vec4(-705.52, -904.71, 19.22, 355.84), -- final destination after walking       
            DispatchEvents = {
                Shooting         = { Message =  locale("dispatch_shooting"), Label = locale("label_shooting"), Chance = 90.0 },
                Armed            = { Message = locale("dispatch_armed"), Label = locale("label_armed"), Chance = 100.0 },
                Keypad           = { Message = locale("dispatch_keypad"), Label = locale("label_alarm"), Chance = 40.0 },
                HackingFailed    = { Message = locale("dispatch_hacking_failed"), Label = locale("label_hacking_failed"), Chance = 100.0 },
                AlarmCodeIncorrect = { Message = locale("dispatch_alarm_code_incorrect"), Label = locale("label_alarm_code_incorrect"), Chance = 100.0 }
            }
        },

        Keypad = {
            Coords = vec3(-713.257, -916.371, 19.573), -- Keypad object position
            Heading = -179.893, -- Heading of Keypad
            Model = `prop_ld_keypad_01b` -- Keypad Model
        },
        Ped = { -- Shopkeeper
            Coords = vec4(-705.65, -913.07, 19.22, 89.07), -- Shopkeeper position
            InteractZone = vec4(-707.34, -913.11, 19.22, 267.89), -- Distract ped position
            Model = `MP_M_ShopKeep_01`, MoneyReward = {Min = 20000, Max = 50000}, -- Model and Money reward
            ResetTime = 180, AttackChance = 7, DistractTimeout = 600, -- reset time in minutes | AttackChance ped start shooting % | DistractTimeout in seconds
            DispatchEvents = {
                RobberyStart = { Message = locale("dispatch_robbery_start"), Label = locale("label_robbery"), Chance = 100.0 },
            }
        },

        Regals = {
            {
                Coords = vector3(-709.75, -912.28, 18.87), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "mayo",         Amount = 1 },
                    { Item = "milk",         Amount = 1 },
                    { Item = "apple_juice",  Amount = 1 },
                    { Item = "chips",        Amount = 2 },
                    { Item = "ecola_small",  Amount = 1 },
                    { Item = "orange_big",   Amount = 1 },
                    { Item = "fishsticks",   Amount = 2 },
                    { Item = "flour",        Amount = 1 },
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
            {
                Coords = vector3(-712.18, -911.47, 18.94), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "mayo",         Amount = 1 },
                    { Item = "milk",         Amount = 1 },
                    { Item = "apple_juice",  Amount = 1 },
                    { Item = "chips",        Amount = 2 },
                    { Item = "ecola_small",  Amount = 1 },
                    { Item = "orange_big",   Amount = 1 },
                    { Item = "fishsticks",   Amount = 2 },
                    { Item = "flour",        Amount = 1 },
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
            {
                Coords = vector3(-714.05, -913.36, 18.79), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "mayo",         Amount = 1 },
                    { Item = "milk",         Amount = 1 },
                    { Item = "apple_juice",  Amount = 1 },
                    { Item = "chips",        Amount = 2 },
                    { Item = "ecola_small",  Amount = 1 },
                    { Item = "orange_big",   Amount = 1 },
                    { Item = "fishsticks",   Amount = 2 },
                    { Item = "flour",        Amount = 1 },
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
            {
                Coords = vector3(-715.49, -911.69, 18.84), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "mayo",         Amount = 1 },
                    { Item = "milk",         Amount = 1 },
                    { Item = "apple_juice",  Amount = 1 },
                    { Item = "chips",        Amount = 2 },
                    { Item = "ecola_small",  Amount = 1 },
                    { Item = "orange_big",   Amount = 1 },
                    { Item = "fishsticks",   Amount = 2 },
                    { Item = "flour",        Amount = 1 },
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
        },

        Cashier = {
            Coords = vec3(-706.64, -913.69, 19.33), InteractZone = vec3(-705.71, -913.68, 18.22), Heading = 88.11, -- Cashier position (object) | InteractZone where player will start animation there | heading to Cashier
            Rewards = {
                { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
            },
            Minigame = { oxlib = true, Memorygame = false, lockpick = false },
            DispatchEvents = {
                Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
            }
        },

        ExtraCashier = {
            {
                Coords = vec3(-706.64, -915.72, 19.33), -- Cashier position (object)
                InteractZone = vec3(-705.79, -915.32, 18.22), -- InteractZone where player will start animation there
                Heading = 117.81, -- heading to Cashier
                Rewards = {
                    { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
                },
                Minigame = { oxlib = true, Memorygame = false, lockpick = false},
                DispatchEvents = {
                    Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                    FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                    Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                    UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                    Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
                }
            },
        },

        Drill = {
            coords = vector3(-709.16, -904.08, 18.22), heading = 93.93,
            targetCoords = vector3(-710.12, -904.12, 18.58), crouch = true,
            interactionType = nil,  Difficulty = 'normal', 
            ResetTime = 180, CooldownTime = 0,
            RequiredItems = {
                { item = "drill", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 20000, MaxCount = 30000 },
                { Item = "diamond", Chance = 50.5, MinCount = 1, MaxCount = 2 },
                { Item = "gold", Chance = 50.5, MinCount = 3, MaxCount = 9 }  
            },
            duiOffset = {up = 0.33, forward = 0.35, left = 0.49},
            cameraConfig = { offsetRight = -1.2, offsetForward = -1.0, offsetUp = 0.5,
                rotationOffset = 0.0, rotationX = -15.0, fov = 50.0 },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 30.0 },
                Failed = { Message = locale("dispatch_safe_breached"), Chance = 100.0 }
            }
        },
        Welding = {
            coords = vector3(-709.54, -903.98, 18.22),
            targetCoords = vector3(-709.302, -903.183, 19.329), heading = 0.0,
            interactionType = nil, offset = { forward = 0.0, left= 0.5, up = 0.28},
            weldingDuration = 45000, CooldownTime = 0, ResetTime = 180,
            prop = { name = "prop_weld_torch", bone = 28422, adjustment = {-0.01, 0.03, 0.02, 0.0, 0.0, -1.5} },
            RequiredItems = {
                { item = "weld_set", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 10000, MaxCount = 20000 },
                { Item = "jewels", Chance = 100.0, MinCount = 1, MaxCount = 2 },
                { Item = "coke", Chance = 50.0, MinCount = 3, MaxCount = 9 }
            },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 100.0 },
            },
            SafeObject = {
                { coords = vec4(-709.302, -903.183, 19.329, 0.0) }
            }
        }
    },
    ["Rob's Liquor San Andreas Ave."] = {
        Location = {
            Coords = vec3(-1223.84, -906.6, 11.33), -- Location coords used for dispatch etc.
            Zone = { -- Inside of the store zone
                Height = { minZ = 10.5, maxZ = 15.5 },
                Points = { -- Corners of interior connecting to each other.
                    vec3(-1228.59, -905.69, 12.04),
                    vec3(-1222.73, -901.72, 12.32),
                    vec3(-1212.46, -914.21, 12.21),
                    vec3(-1220.63, -918.8, 11.28)
                }
            },
            BackStorePath = { -- Walking to backstore
                { pos = vec3(-1220.85, -907.64, 11.33), time = 1000 },
            },
            BackStoreCoords = vec4(-1219.82, -908.19, 12.33, 210.2), -- final destination after walking       
            DispatchEvents = {
                Shooting         = { Message =  locale("dispatch_shooting"), Label = locale("label_shooting"), Chance = 90.0 },
                Armed            = { Message = locale("dispatch_armed"), Label = locale("label_armed"), Chance = 100.0 },
                Keypad           = { Message = locale("dispatch_keypad"), Label = locale("label_alarm"), Chance = 40.0 },
                HackingFailed    = { Message = locale("dispatch_hacking_failed"), Label = locale("label_hacking_failed"), Chance = 100.0 },
                AlarmCodeIncorrect = { Message = locale("dispatch_alarm_code_incorrect"), Label = locale("label_alarm_code_incorrect"), Chance = 100.0 }
            }
        },

        Keypad = {
            Coords = vec3(-1224.861, -902.826, 12.649), -- Keypad object position
            Heading = 30.636, -- Heading of Keypad
            Model = `prop_ld_keypad_01b` -- Keypad Model
        },
        Ped = { -- Shopkeeper
            Coords = vec4(-1221.4, -908.45, 12.33, 33.43), -- Shopkeeper position
            InteractZone = vec4(-1222.38, -906.95, 12.33, 213.57), -- Distract ped position
            Model = `MP_M_ShopKeep_01`, MoneyReward = {Min = 20000, Max = 50000}, -- Model and Money reward
            ResetTime = 180, AttackChance = 7, DistractTimeout = 600, -- reset time in minutes | AttackChance ped start shooting % | DistractTimeout in seconds
            DispatchEvents = {
                RobberyStart = { Message = locale("dispatch_robbery_start"), Label = locale("label_robbery"), Chance = 100.0 },
            }
        },

        Regals = {
            {
                Coords = vector3(-1223.16, -905.06, 12.13), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "beer_box",     Amount = 3 },
                    { Item = "cig_pack",     Amount = 3 }
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
            {
                Coords = vector3(-1227.23, -907.67, 12.26), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "beer_box",     Amount = 3 },
                    { Item = "cig_pack",     Amount = 3 }
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
        },

        Cashier = {
            Coords = vec3(-1222.3, -907.87, 12.43), InteractZone = vec3(-1221.87, -908.56, 11.33), Heading = 835.08, -- Cashier position (object) | InteractZone where player will start animation there | heading to Cashier
            Rewards = {
                { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
            },
            Minigame = { oxlib = true, Memorygame = false, lockpick = false },
            DispatchEvents = {
                Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
            }
        },

        Drill = {
            coords = vector3(-1220.4, -915.7, 10.33), heading = 118.33,
            targetCoords = vector3(-1221.31, -916.3, 10.83), crouch = true,
            interactionType = nil,  Difficulty = 'normal', 
            ResetTime = 180, CooldownTime = 0,
            RequiredItems = {
                { item = "drill", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 20000, MaxCount = 30000 },
                { Item = "diamond", Chance = 50.5, MinCount = 1, MaxCount = 2 },
                { Item = "gold", Chance = 50.5, MinCount = 3, MaxCount = 9 }  
            },
            duiOffset = {up = 0.1, forward = 0.3, left = 0.40},
            cameraConfig = { offsetRight = -1.3, offsetForward = -1.0, offsetUp = 0.5,
                rotationOffset = 0.0, rotationX = -15.0, fov = 50.0 },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 30.0 },
                Failed = { Message = locale("dispatch_safe_breached"), Chance = 100.0 }
            }
        },
        Welding = {
            coords = vector3(-1218.54, -914.39, 10.33),
            targetCoords = vector3(-1217.938, -914.294, 11.407), heading = -54.180,
            interactionType = nil, offset = { forward = 0.0, left= 0.5, up = 0.28},
            weldingDuration = 45000, CooldownTime = 0, ResetTime = 180,
            prop = { name = "prop_weld_torch", bone = 28422, adjustment = {-0.01, 0.03, 0.02, 0.0, 0.0, -1.5} },
            RequiredItems = {
                { item = "weld_set", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 10000, MaxCount = 20000 },
                { Item = "jewels", Chance = 100.0, MinCount = 1, MaxCount = 2 },
                { Item = "coke", Chance = 50.0, MinCount = 3, MaxCount = 9 }
            },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 100.0 },
            },
            SafeObject = {
                { coords = vec4(-1217.938, -914.294, 11.407, -54.180) }
            }
        }
    },
    ["Rob's Liquor Prosperity St."] = {
        Location = {
            Coords = vec3(-1486.48, -379.75, 39.18), -- Location coords used for dispatch etc.
            Zone = { -- Inside of the store zone
                Height = { minZ = 36.5, maxZ = 42.5 },
                Points = { -- Corners of interior connecting to each other.
                    vec3(-1487.31, -386.84, 42.41),
                    vec3(-1493.64, -380.42, 42.65),
                    vec3(-1481.74, -369.31, 40.08),
                    vec3(-1476.31, -374.59, 38.25)
                }
            },
            BackStorePath = { -- Walking to backstore
                { pos = vec3(-1487.15, -377.03, 39.16), time = 1000 },
            },
            BackStoreCoords = vec4(-1486.54, -375.95, 40.16, 315.63), -- final destination after walking       
            DispatchEvents = {
                Shooting         = { Message =  locale("dispatch_shooting"), Label = locale("label_shooting"), Chance = 90.0 },
                Armed            = { Message = locale("dispatch_armed"), Label = locale("label_armed"), Chance = 100.0 },
                Keypad           = { Message = locale("dispatch_keypad"), Label = locale("label_alarm"), Chance = 40.0 },
                HackingFailed    = { Message = locale("dispatch_hacking_failed"), Label = locale("label_hacking_failed"), Chance = 100.0 },
                AlarmCodeIncorrect = { Message = locale("dispatch_alarm_code_incorrect"), Label = locale("label_alarm_code_incorrect"), Chance = 100.0 }
            }
        },

        Keypad = {
            Coords = vec3(-1491.101, -381.900, 40.479), -- Keypad object position
            Heading = 133.482, -- Heading of Keypad
            Model = `prop_ld_keypad_01b` -- Keypad Model
        },
        Ped = { -- Shopkeeper
            Coords = vec4(-1486.31, -377.45, 40.16, 134.72), -- Shopkeeper position
            InteractZone = vec4(-1487.58, -378.67, 40.16, 312.16), -- Distract ped position
            Model = `MP_M_ShopKeep_01`, MoneyReward = {Min = 20000, Max = 50000}, -- Model and Money reward
            ResetTime = 180, AttackChance = 7, DistractTimeout = 600, -- reset time in minutes | AttackChance ped start shooting % | DistractTimeout in seconds
            DispatchEvents = {
                RobberyStart = { Message = locale("dispatch_robbery_start"), Label = locale("label_robbery"), Chance = 100.0 },
            }
        },

        Regals = {
            {
                Coords = vector3(-1489.28, -379.89, 39.83), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "beer_box",     Amount = 3 },
                    { Item = "cig_pack",     Amount = 3 }
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
            {
                Coords = vector3(-1485.88, -382.85, 40.2), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "beer_box",     Amount = 3 },
                    { Item = "cig_pack",     Amount = 3 }
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
        },

        Cashier = {
            Coords = vec3(-1486.64, -378.43, 40.27), InteractZone = vec3(-1485.99, -377.79, 39.16), Heading = 129.79, -- Cashier position (object) | InteractZone where player will start animation there | heading to Cashier
            Rewards = {
                { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
            },
            Minigame = { oxlib = true, Memorygame = false, lockpick = false },
            DispatchEvents = {
                Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
            }
        },

        Drill = {
            coords = vector3(-1479.48, -374.97, 38.16), heading = 220.97,
            targetCoords = vector3(-1478.66, -375.71, 38.54), crouch = true,
            interactionType = nil,  Difficulty = 'normal', 
            ResetTime = 180, CooldownTime = 0,
            RequiredItems = {
                { item = "drill", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 20000, MaxCount = 30000 },
                { Item = "diamond", Chance = 50.5, MinCount = 1, MaxCount = 2 },
                { Item = "gold", Chance = 50.5, MinCount = 3, MaxCount = 9 }  
            },
            duiOffset = {up = 0.1, forward = 0.3, left = 0.4},
            cameraConfig = { offsetRight = -1.3, offsetForward = -1.0, offsetUp = 0.5,
                rotationOffset = 0.0, rotationX = -15.0, fov = 50.0 },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 30.0 },
                Failed = { Message = locale("dispatch_safe_breached"), Chance = 100.0 }
            }
        },
        Welding = {
            coords = vector3(-1480.96, -373.57, 38.16),
            targetCoords = vector3(-1481.219, -372.956, 39.185), heading = 43.814,
            interactionType = nil, offset = { forward = 0.0, left= 0.5, up = 0.28},
            weldingDuration = 45000, CooldownTime = 0, ResetTime = 180,
            prop = { name = "prop_weld_torch", bone = 28422, adjustment = {-0.01, 0.03, 0.02, 0.0, 0.0, -1.5} },
            RequiredItems = {
                { item = "weld_set", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 10000, MaxCount = 20000 },
                { Item = "jewels", Chance = 100.0, MinCount = 1, MaxCount = 2 },
                { Item = "coke", Chance = 50.0, MinCount = 3, MaxCount = 9 }
            },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 100.0 },
            },
            SafeObject = {
                { coords = vec4(-1481.219, -372.956, 39.185, 43.814) }
            }
        }
    },
    ["Rob's Liquor Route 68"] = {
        Location = {
            Coords = vec3(1166.2, 2707.48, 37.16), -- Location coords used for dispatch etc.
            Zone = { -- Inside of the store zone
                Height = { minZ = 34.5, maxZ = 40.5 },
                Points = { -- Corners of interior connecting to each other.
                    vec3(1170.39, 2704.01, 40.46),
                    vec3(1162.88, 2704.79, 40.53),
                    vec3(1161.71, 2720.42, 40.22),
                    vec3(1171.52, 2720.27, 38.82)
                }
            },
            BackStorePath = { -- Walking to backstore
                { pos = vec3(1164.39, 2711.1, 37.16), time = 1000 },
            },
            BackStoreCoords = vec4(1164.42, 2712.15, 38.16, 355.95), -- final destination after walking       
            DispatchEvents = {
                Shooting         = { Message =  locale("dispatch_shooting"), Label = locale("label_shooting"), Chance = 90.0 },
                Armed            = { Message  = locale("dispatch_armed"), Label = locale("label_armed"), Chance = 100.0 },
                Keypad           = { Message = locale("dispatch_keypad"), Label = locale("label_alarm"), Chance = 40.0 },
                HackingFailed    = { Message = locale("dispatch_hacking_failed"), Label = locale("label_hacking_failed"), Chance = 100.0 },
                AlarmCodeIncorrect = { Message = locale("dispatch_alarm_code_incorrect"), Label = locale("label_alarm_code_incorrect"), Chance = 100.0 }
            }
        },

        Keypad = {
            Coords = vec3(1165.243, 2704.642, 38.473), -- Keypad object position
            Heading = 179.691, -- Heading of Keypad
            Model = `prop_ld_keypad_01b` -- Keypad Model
        },
        Ped = { -- Shopkeeper
            Coords = vec4(1165.44, 2711.33, 38.16, 178.25), -- Shopkeeper position
            InteractZone = vec4(1165.51, 2709.39, 38.16, 6.81), -- Distract ped position
            Model = `MP_M_ShopKeep_01`, MoneyReward = {Min = 20000, Max = 50000}, -- Model and Money reward
            ResetTime = 180, AttackChance = 7, DistractTimeout = 600, -- reset time in minutes | AttackChance ped start shooting % | DistractTimeout in seconds
            DispatchEvents = {
                RobberyStart = { Message = locale("dispatch_robbery_start"), Label = locale("label_robbery"), Chance = 100.0 },
            }
        },

        Regals = {
            {
                Coords = vector3(1165.19, 2706.9, 37.72), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "beer_box",     Amount = 3 },
                    { Item = "cig_pack",     Amount = 3 }
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
            {
                Coords = vector3(1169.89, 2708.28, 38.33), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "beer_box",     Amount = 3 },
                    { Item = "cig_pack",     Amount = 3 }
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
        },

        Cashier = {
            Coords = vec3(1165.96, 2710.25, 38.26), InteractZone = vec3(1166.0, 2711.07, 37.16), Heading = 182.82, -- Cashier position (object) | InteractZone where player will start animation there | heading to Cashier
            Rewards = {
                { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
            },
            Minigame = { oxlib = true, Memorygame = false, lockpick = false },
            DispatchEvents = {
                Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
            }
        },

        Drill = {
            coords = vector3(1168.67, 2717.85, 36.16), heading = 269.2,
            targetCoords = vector3(1169.89, 2717.84, 36.42), crouch = true,
            interactionType = nil,  Difficulty = 'normal', 
            ResetTime = 180, CooldownTime = 0,
            RequiredItems = {
                { item = "drill", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 20000, MaxCount = 30000 },
                { Item = "diamond", Chance = 50.5, MinCount = 1, MaxCount = 2 },
                { Item = "gold", Chance = 50.5, MinCount = 3, MaxCount = 9 }  
            },
            duiOffset = {up = 0.1, forward = 0.42, left = 0.3},
            cameraConfig = { offsetRight = -1.3, offsetForward = -1.0, offsetUp = 0.5,
                rotationOffset = 0.0, rotationX = -15.0, fov = 50.0 },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 30.0 },
                Failed = { Message = locale("dispatch_safe_breached"), Chance = 100.0 }
            }
        },
        Welding = {
            coords = vector3(1166.7, 2717.91, 36.16),
            targetCoords = vector3(1165.901, 2718.063, 37.160), heading = 89.818,
            interactionType = nil, offset = { forward = 0.0, left= 0.5, up = 0.28},
            weldingDuration = 45000, CooldownTime = 0, ResetTime = 180,
            prop = { name = "prop_weld_torch", bone = 28422, adjustment = {-0.01, 0.03, 0.02, 0.0, 0.0, -1.5} },
            RequiredItems = {
                { item = "weld_set", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 10000, MaxCount = 20000 },
                { Item = "jewels", Chance = 100.0, MinCount = 1, MaxCount = 2 },
                { Item = "coke", Chance = 50.0, MinCount = 3, MaxCount = 9 }
            },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 100.0 },
            },
            SafeObject = {
                { coords = vec4(1165.901, 2718.063, 37.160, 89.818) }
            }
        }
    },
    ["24/7 Supermarkt Innocence Blvd."] = {
        Location = {
            Coords = vec3(29.15, -1343.7, 30.0), -- Location coords used for dispatch etc.
            Zone = { -- Inside of the store zone
                Height = { minZ = 23.0, maxZ = 34.5 },
                Points = { -- Corners of interior connecting to each other.
                    vec3(34.81, -1349.24, 31.72),
                    vec3(23.15, -1349.05, 32.11),
                    vec3(23.19, -1337.98, 31.89),
                    vec3(31.95, -1337.76, 31.88),
                    vec3(34.95, -1341.97, 31.79),
                }
            },
            BackStorePath = { -- Walking to backstore
                { pos = vec3(24.37, -1344.48, 28.5), time = 1000 },
            },
            BackStoreCoords = vec4(24.34, -1343.19, 29.5, 92.35), -- final destination after walking       
            DispatchEvents = {
                Shooting         = { Message =  locale("dispatch_shooting"), Label = locale("label_shooting"), Chance = 90.0 },
                Armed            = { Message = locale("dispatch_armed"), Label = locale("label_armed"), Chance = 100.0 },
                Keypad           = { Message = locale("dispatch_keypad"), Label = locale("label_alarm"), Chance = 40.0 },
                HackingFailed    = { Message = locale("dispatch_hacking_failed"), Label = locale("label_hacking_failed"), Chance = 100.0 },
                AlarmCodeIncorrect = { Message = locale("dispatch_alarm_code_incorrect"), Label = locale("label_alarm_code_incorrect"), Chance = 100.0 }
            }
        },

        Keypad = {
            Coords = vec3(30.567, -1349.083, 29.865 ), -- Keypad object position
            Heading = -178.106, -- Heading of Keypad
            Model = `prop_ld_keypad_01b` -- Keypad Model
        },
        Ped = { -- Shopkeeper
            Coords = vec4(24.45, -1346.22, 29.5, 264.92), -- Shopkeeper position
            InteractZone = vec4(26.18, -1346.34, 29.5, 90.5), -- Distract ped position
            Model = `MP_M_ShopKeep_01`, MoneyReward = {Min = 20000, Max = 50000}, -- Model and Money reward
            ResetTime = 180, AttackChance = 7, DistractTimeout = 600, -- reset time in minutes | AttackChance ped start shooting % | DistractTimeout in seconds
            DispatchEvents = {
                RobberyStart = { Message = locale("dispatch_robbery_start"), Label = locale("label_robbery"), Chance = 100.0 },
            }
        },

        Regals = {
            {
                Coords = vector3(28.94, -1345.01, 29.26), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "apple_juice",  Amount = 1 },
                    { Item = "chips",        Amount = 2 },
                    { Item = "ecola_small",  Amount = 1 },
                    { Item = "orange_big",   Amount = 1 },
                    { Item = "fishsticks",   Amount = 2 },
                    { Item = "flour",        Amount = 1 },
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
            {
                Coords = vector3(31.18, -1345.32, 29.35), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "apple_juice",  Amount = 1 },
                    { Item = "chips",        Amount = 2 },
                    { Item = "ecola_small",  Amount = 1 },
                    { Item = "orange_big",   Amount = 1 },
                    { Item = "fishsticks",   Amount = 2 },
                    { Item = "flour",        Amount = 1 },
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
        },

        Cashier = {
            Coords = vec3(25.44, -1345.7, 29.68), InteractZone = vec3(24.22, -1345.03, 28.5), Heading = 268.33, -- Cashier position (object) | InteractZone where player will start animation there | heading to Cashier
            Rewards = {
                { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
            },
            Minigame = { oxlib = true, Memorygame = false, lockpick = false },
            DispatchEvents = {
                Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
            }
        },

        ExtraCashier = {
            {
                Coords = vec3(25.46, -1347.86, 29.68), -- Cashier position (object)
                InteractZone = vec3(24.1, -1347.35, 28.5), -- InteractZone where player will start animation there
                Heading = 268.33, -- heading to Cashier
                Rewards = {
                    { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
                },
                Minigame = { oxlib = true, Memorygame = false, lockpick = false},
                DispatchEvents = {
                    Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                    FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                    Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                    UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                    Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
                }
            },
        },

        Drill = {
            coords = vector3(30.7, -1339.28, 28.5), heading = 267.38,
            targetCoords = vector3(31.51, -1339.3, 29.79), crouch = false,
            interactionType = nil,  Difficulty = 'normal', 
            ResetTime = 180, CooldownTime = 0,
            RequiredItems = {
                { item = "drill", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 20000, MaxCount = 30000 },
                { Item = "diamond", Chance = 50.5, MinCount = 1, MaxCount = 2 },
                { Item = "gold", Chance = 50.5, MinCount = 3, MaxCount = 9 }  
            },
            cameraConfig = { offsetRight = 1.7, offsetForward = -1.0, offsetUp = 0.7,
                rotationOffset = 0.0, rotationX = -15.0, fov = 50.0 },

            duiOffset = { up = -0.14, forward = 0.24, left = -0.57 },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 30.0 },
                Failed = { Message = locale("dispatch_safe_breached"), Chance = 100.0 }
            }
        },
        Welding = {
            coords = vector3(26.8, -1340.26, 28.5),
            targetCoords = vector3(26.746, -1341.172, 29.518), heading = 187.39,
            interactionType = nil, offset = { forward = 0.0, left= 0.5, up = 0.28},
            weldingDuration = 45000, CooldownTime = 0, ResetTime = 180,
            prop = { name = "prop_weld_torch", bone = 28422, adjustment = {-0.01, 0.03, 0.02, 0.0, 0.0, -1.5} },
            RequiredItems = {
                { item = "weld_set", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 10000, MaxCount = 20000 },
                { Item = "jewels", Chance = 100.0, MinCount = 1, MaxCount = 2 },
                { Item = "coke", Chance = 50.0, MinCount = 3, MaxCount = 9 }
            },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 100.0 },
            },
            SafeObject = {
                { coords = vec4(26.746, -1341.172, 29.518, -179.861) }
            }
        }
    },
    ["24/7 Supermarkt Palomino Freeway"] = {
        Location = {
            Coords = vec3(2555.4, 386.09, 107.62), -- Location coords used for dispatch etc.
            Zone = { -- Inside of the store zone
                Height = { minZ = 105.0, maxZ = 110.5 },
                Points = { -- Corners of interior connecting to each other.
                    vec3(2559.41, 391.04, 110.37),
                    vec3(2558.9, 379.8, 110.23),
                    vec3(2547.81, 379.75, 110.75),
                    vec3(2548.29, 388.66, 110.74),
                    vec3(2551.95, 391.66, 110.79),
                }
            },
            BackStorePath = { -- Walking to backstore
                { pos = vec3(2554.5, 380.82, 107.62), time = 1000 },
            },
            BackStoreCoords = vec4(2553.17, 380.83, 108.62, 175.96), -- final destination after walking       
            DispatchEvents = {
                Shooting         = { Message =  locale("dispatch_shooting"), Label = locale("label_shooting"), Chance = 90.0 },
                Armed            = { Message = locale("dispatch_armed"), Label = locale("label_armed"), Chance = 100.0 },
                Keypad           = { Message = locale("dispatch_keypad"), Label = locale("label_alarm"), Chance = 40.0 },
                HackingFailed    = { Message = locale("dispatch_hacking_failed"), Label = locale("label_hacking_failed"), Chance = 100.0 },
                AlarmCodeIncorrect = { Message = locale("dispatch_alarm_code_incorrect"), Label = locale("label_alarm_code_incorrect"), Chance = 100.0 }
            }
        },

        Keypad = {
            Coords = vec3(2559.225, 386.833, 108.926), -- Keypad object position
            Heading = -90.106, -- Heading of Keypad
            Model = `prop_ld_keypad_01b` -- Keypad Model
        },
        Ped = { -- Shopkeeper
            Coords = vec4(2556.2, 380.96, 108.62, 357.03), -- Shopkeeper position
            InteractZone = vec4(2556.16, 382.67, 108.62, 181.499), -- Distract ped position
            Model = `MP_M_ShopKeep_01`, MoneyReward = {Min = 20000, Max = 50000}, -- Model and Money reward
            ResetTime = 180, AttackChance = 7, DistractTimeout = 600, -- reset time in minutes | AttackChance ped start shooting % | DistractTimeout in seconds
            DispatchEvents = {
                RobberyStart = { Message = locale("dispatch_robbery_start"), Label = locale("label_robbery"), Chance = 100.0 },
            }
        },

        Regals = {
            {
                Coords = vector3(2555.07, 385.4, 108.43), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "apple_juice",  Amount = 1 },
                    { Item = "chips",        Amount = 2 },
                    { Item = "ecola_small",  Amount = 1 },
                    { Item = "orange_big",   Amount = 1 },
                    { Item = "fishsticks",   Amount = 2 },
                    { Item = "flour",        Amount = 1 },
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
            {
                Coords = vector3(2555.06, 387.63, 108.52), -- Postion of regal
                ChanceOfPedCanSeeYou = 8, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "apple_juice",  Amount = 1 },
                    { Item = "chips",        Amount = 2 },
                    { Item = "ecola_small",  Amount = 1 },
                    { Item = "orange_big",   Amount = 1 },
                    { Item = "fishsticks",   Amount = 2 },
                    { Item = "flour",        Amount = 1 },
                    { Item = "sprunk_big",   Amount = 1 },
                    { Item = "sweetcorn",    Amount = 2 },
                    { Item = "champ",        Amount = 1 },
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
        },

        Cashier = {
            Coords = vec3(2555.64, 381.85, 108.81), InteractZone = vec3(2555.69, 380.97, 107.62), Heading = 357.63, -- Cashier position (object) | InteractZone where player will start animation there | heading to Cashier
            Rewards = {
                { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
            },
            Minigame = { oxlib = true, Memorygame = false, lockpick = false },
            DispatchEvents = {
                Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
            }
        },

        ExtraCashier = {
            {
                Coords = vec3(2557.8, 381.79, 108.81), -- Cashier position (object)
                InteractZone = vec3(2557.78, 381.05, 107.62), -- InteractZone where player will start animation there
                Heading = 357.63, -- heading to Cashier
                Rewards = {
                    { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
                },
                Minigame = { oxlib = true, Memorygame = false, lockpick = false},
                DispatchEvents = {
                    Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                    FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                    Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                    UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                    Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
                }
            },
        },

        Drill = {
            coords = vector3(2549.3, 387.36, 107.62), heading = 359.11,
            targetCoords = vector3(2549.49, 388.64, 108.9), crouch = false,
            interactionType = nil,  Difficulty = 'normal', 
            ResetTime = 180, CooldownTime = 0,
            RequiredItems = {
                { item = "drill", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 20000, MaxCount = 30000 },
                { Item = "diamond", Chance = 50.5, MinCount = 1, MaxCount = 2 },
                { Item = "gold", Chance = 50.5, MinCount = 3, MaxCount = 9 }  
            },
            cameraConfig = { offsetRight = 1.7, offsetForward = -1.0, offsetUp = 0.7,
                rotationOffset = 0.0, rotationX = -15.0, fov = 50.0 },

            duiOffset = { up = -0.17, forward = 0.54, left = -0.42 },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 30.0 },
                Failed = { Message = locale("dispatch_safe_breached"), Chance = 100.0 }
            }
        },
        Welding = {
            coords = vector3(2550.3, 383.83, 107.62),
            targetCoords = vector3(2551.186, 383.658, 108.727), heading = 270.019,
            interactionType = nil, offset = { forward = 0.0, left= 0.5, up = 0.28},
            weldingDuration = 45000, CooldownTime = 0, ResetTime = 180,
            prop = { name = "prop_weld_torch", bone = 28422, adjustment = {-0.01, 0.03, 0.02, 0.0, 0.0, -1.5} },
            RequiredItems = {
                { item = "weld_set", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 10000, MaxCount = 20000 },
                { Item = "jewels", Chance = 100.0, MinCount = 1, MaxCount = 2 },
                { Item = "coke", Chance = 50.0, MinCount = 3, MaxCount = 9 }
            },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 100.0 },
            },
            SafeObject = {
                { coords = vec4(2551.186, 383.658, 108.727, 270.019) }
            }
        }
    },
   ["Limited Ltd Grove St."] = {
        Location = {
            Coords = vec3(-49.67, -1753.45, 28.42), -- Location coords used for dispatch etc.
            Zone = { -- Inside of the store zone
                Height = { minZ = 28.0, maxZ = 31.7 },
                Points = { -- Corners of interior connecting to each other.
                    vec3(-47.3, -1760.91, 29.71), 
                    vec3(-57.95, -1751.99, 29.99),
                    vec3(-52.85, -1745.96, 29.89),
                    vec3(-46.63, -1750.3, 29.46),
                    vec3(-43.39, -1747.49, 29.76),
                    vec3(-39.22, -1751.26, 29.67),
                }
            },
            BackStorePath = { -- Walking to backstore
                { pos = vec3(-44.95, -1756.33, 28.42), time = 1400 },
                { pos = vec3(-42.74, -1753.68, 28.47), time = 1400 },
            },
            BackStoreCoords = vec4(-40.85, -1751.58, 28.42, 316.49), -- final destination after walking       
            DispatchEvents = {
                Shooting         = { Message =  locale("dispatch_shooting"), Label = locale("label_shooting"), Chance = 90.0 },
                Armed            = { Message = locale("dispatch_armed"), Label = locale("label_armed"), Chance = 100.0 },
                Keypad           = { Message = locale("dispatch_keypad"), Label = locale("label_alarm"), Chance = 40.0 },
                HackingFailed    = { Message = locale("dispatch_hacking_failed"), Label = locale("label_hacking_failed"), Chance = 100.0 },
                AlarmCodeIncorrect = { Message = locale("dispatch_alarm_code_incorrect"), Label = locale("label_alarm_code_incorrect"), Chance = 100.0 }
            }
        },

        Keypad = {
            Coords = vec3(-53.982, -1755.475, 29.703), -- Keypad object position
            Heading = 139.2, -- Heading of Keypad
            Model = `prop_ld_keypad_01b` -- Keypad Model
        },
        Ped = { -- Shopkeeper
            Coords = vec4(-46.19, -1757.77, 29.42, 48.95), -- Shopkeeper position
            InteractZone = vec3(-47.44, -1756.7, 28.42), -- Distract ped position
            Model = `MP_M_ShopKeep_01`, MoneyReward = {Min = 20000, Max = 50000}, -- Model and Money reward
            ResetTime = 180, AttackChance = 7, DistractTimeout = 600, -- reset time in minutes | AttackChance ped start shooting % | DistractTimeout in seconds
            DispatchEvents = {
                RobberyStart = { Message = locale("dispatch_robbery_start"), Label = locale("label_robbery"), Chance = 100.0 },
            }
        },

        Regals = {
            {
                Coords = vector3(-52.77, -1750.42, 29.15), -- Postion of regal
                ChanceOfPedCanSeeYou = 100, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "chips",       Amount = 1 },
                    { Item = "apple_juice",  Amount = 1 },
                    { Item = "chips",        Amount = 2 },
                    { Item = "ecola_small",  Amount = 1 },
                    { Item = "orange_big",   Amount = 1 },
                    { Item = "fishsticks",   Amount = 2 },
                    { Item = "flour",        Amount = 1 },
                },
                DispatchEvents = {
                    Stealing   = { Message = locale("dispatch_regal_stealing"), Label = locale("label_shoplifter"), Chance = 100.0 }, -- Chance that call / dispatch gets to police
                }
            },
            {
                Coords = vector3(-52.69, -1752.71, 29.24),
                ChanceOfPedCanSeeYou = 100, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way  
                Rewards = {
                    { Item = "chips",       Amount = 1 },
                    { Item = "apple_juice",  Amount = 1 },
                    { Item = "chips",        Amount = 2 },
                    { Item = "ecola_small",  Amount = 1 },
                    { Item = "orange_big",   Amount = 1 },
                    { Item = "fishsticks",   Amount = 2 },
                    { Item = "flour",        Amount = 1 },
                },
                ChanceOfPedCanSeeYou = 100,
                DispatchEvents = {
                    Stealing   = { Message = "Shoplifter at regals", Label = locale("label_shoplifter"), Chance = 100.0 },
                }
            },
            {
                Coords = vector3(-48.67, -1754.58, 29.32),
                ChanceOfPedCanSeeYou = 100, -- Chance when taking 1 reward
                wallPenalty  = 2, -- how much does chance lower by 1 object in the way 
                Rewards = {
                    { Item = "chips",       Amount = 1 },
                    { Item = "apple_juice",  Amount = 1 },
                    { Item = "chips",        Amount = 2 },
                    { Item = "ecola_small",  Amount = 1 },
                    { Item = "orange_big",   Amount = 1 },
                    { Item = "fishsticks",   Amount = 2 },
                    { Item = "flour",        Amount = 1 },
                },
                ChanceOfPedCanSeeYou = 100,
                DispatchEvents = {
                    Stealing   = { Message = "Shoplifter at regals", Label = locale("label_shoplifter"), Chance = 100.0 },
                }
            },
        },

        Cashier = {
            Coords = vec3(-47.199, -1757.670, 29.535), InteractZone = vec3(-46.34, -1758.16, 28.42), Heading = 50.12, -- Cashier position (object) | InteractZone where player will start animation there | heading to Cashier
            Rewards = {
                { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
                { Item = "tablet", Amount = 1, RemovePerTake = 1 }
            },
            Minigame = { oxlib = true, Memorygame = false, lockpick = false },
            DispatchEvents = {
                Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
            }
        },

        ExtraCashier = {
            {
                Coords = vec3(-48.507, -1759.229, 29.535), -- Cashier position (object)
                InteractZone = vec3(-47.52, -1759.54, 28.42), -- InteractZone where player will start animation there
                Heading = 84.98, -- heading to Cashier
                Rewards = {
                    { Item = "money", Amount = {Min = 5000, Max = 8000}, RemovePerTake = 300 },
                },
                Minigame = { oxlib = true, Memorygame = false, lockpick = false},
                DispatchEvents = {
                    Start         = { Message = locale("dispatch_cashier_start"), Label = locale("label_robbery"), Chance = 10.0 },
                    FailedLockpick= { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 100.0 },
                    Taking        = { Message = locale("dispatch_cashier_looting"), Label = locale("label_robbery"), Chance = 30.0 },
                    UseKey        = { Message = locale("dispatch_cashier_use_key"), Label = locale("label_robbery"), Chance = 30.0 },
                    Success       = { Message = locale("dispatch_cashier_alarm"), Label = locale("label_robbery"), Chance = 30.0 },
                }
            },
        },

        Drill = {
            coords = vector3(-43.05, -1748.65, 28.42), heading = 50.03,
            targetCoords = vector3(-43.78, -1748.15, 28.89), crouch = true,
            interactionType = nil,  Difficulty = 'normal', 
            ResetTime = 180, CooldownTime = 0,
            RequiredItems = {
                { item = "drill", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 20000, MaxCount = 30000 },
                { Item = "diamond", Chance = 50.5, MinCount = 1, MaxCount = 2 },
                { Item = "gold", Chance = 50.5, MinCount = 3, MaxCount = 9 }  
            },
            duiOffset = {up = 0.3, forward = 0.35, left = 0.4},
            cameraConfig = { offsetRight = -1.2, offsetForward = -1.0, offsetUp = 0.5,
                rotationOffset = 0.0, rotationX = -15.0, fov = 50.0 },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 30.0 },
                Failed = { Message = locale("dispatch_safe_breached"), Chance = 100.0 }
            }
        },
        Welding = {
            coords = vector3(-42.91, -1748.51, 28.42),
            targetCoords = vector3(-42.71, -1748.08, 29.77), heading = 317.36,
            interactionType = nil, offset = { forward = 0.0, left= 0.5, up = 0.28},
            weldingDuration = 45000, CooldownTime = 0, ResetTime = 180,
            prop = { name = "prop_weld_torch", bone = 28422, adjustment = {-0.01, 0.03, 0.02, 0.0, 0.0, -1.5} },
            RequiredItems = {
                { item = "weld_set", count = 1, remove = true, chance = 50 }
            },
            AddItems = {
                { Item = "money", Chance = 100.0, MinCount = 10000, MaxCount = 20000 },
                { Item = "jewels", Chance = 100.0, MinCount = 1, MaxCount = 2 },
                { Item = "coke", Chance = 50.0, MinCount = 3, MaxCount = 9 }
            },
            DispatchEvents = {
                PedSpot = { Message = locale("dispatch_shopkeeper_reported"), Chance = 100.0 },
                Alarm = { Message = locale("dispatch_alarm_triggered"), Chance = 50.0 },
                Success = { Message = locale("dispatch_safe_breached"), Chance = 100.0 },
            },
            SafeObject = {
                { coords = vec4(-42.401, -1747.989, 29.594, -38.975) }
            }
        }
    },
}

-- 1. Security Camera Configuration
Config.SecurityCameras = {
    hideradar = false, -- Set to true to hide the radar when cameras are active
    OccupyCameras = false, -- only one per person
    stores = {
        ["Limited Ltd Grove St."] = {
            cameras = {
                {
                    label = '1/4',
                    coords = vector3(-57.27, -1751.65, 31.75),
                    r = { x = -35.0, y = 0.0, z = 268.21 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '2/4',
                    coords = vector3(-43.29, -1755.19, 31.49),
                    r = { x = -35.0, y = 0.0, z = 91.79 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '3/4',
                    coords = vector3(-39.47, -1751.07, 31.15),
                    r = { x = -35.0, y = 0.0, z = 119.11 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '4/4',
                    coords = vector3(-44.0, -1747.85, 31.19),
                    r = { x = -35.0, y = 0.0, z = 184.98 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
            },
        },

        ["Rob's Liquor Prosperity St."] = {
            cameras = {
                {
                    label = '1/1',
                    coords = vector3(-1483.42, -380.3, 42.33),
                    r = { x = -35.0, y = 0.0, z = 85.62 },
                    canRotate = true, isOnline = true, canOccupy = true,
                },
            },
        },

        ["Rob's Liquor San Andreas Ave."] = {
            cameras = {
                {
                    label = '1/1',
                    coords = vector3(-1224.81, -910.83, 14.58),
                    r = { x = -35.0, y = 0.0, z = 353.97 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
            },
        },

        ['Limited Ltd Ginger St.'] = {
            cameras = {
                {
                    label = '1/4',
                    coords = vector3(-717.8, -915.77, 21.39),
                    r = { x = -35.0, y = 0.0, z = 308.99 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '2/4',
                    coords = vector3(-705.43, -909.59, 21.29),
                    r = { x = -35.0, y = 0.0, z = 133.01 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '3/4',
                    coords = vector3(-704.98, -903.77, 20.96),
                    r = { x = -35.0, y = 0.0, z = 156.19 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '4/4',
                    coords = vector3(-710.37, -904.25, 20.9),
                    r = { x = -35.0, y = 0.0, z = 219.27 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
            },
        },

        ['24/7 Supermarkt Innocence Blvd.'] = {
            cameras = {
                {
                    label = '1/4',
                    coords = vector3(23.92, -1348.83, 31.76),
                    r = { x = -35.0, y = 0.0, z =297.32 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '2/4',
                    coords = vector3(34.01, -1343.2, 31.62),
                    r = { x = -35.0, y = 0.0, z = 120.31 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '3/4',
                    coords = vector3(24.01, -1338.5, 31.69),
                    r = { x = -35.0, y = 0.0, z = 245.15 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '4/4',
                    coords = vector3(30.85, -1338.44, 31.72),
                    r = { x = -35.0, y = 0.0, z = 111.69 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
            },
        },

        ["Rob's Liquor El Rancho Blvd."] = {
            cameras = {
                {
                    label = '1/1',
                    coords = vector3(1133.45, -979.07, 48.51),
                    r = { x = -35.0, y = 0.0, z = 231.76 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
            },
        },

        ['Limited Ltd West Mirror Drive'] = {
            cameras = {
                {
                    label = '1/4',
                    coords = vector3(1153.73, -326.66, 71.38),
                    r = { x = -35.0, y = 0.0, z = 322.18 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '2/4',
                    coords = vector3(1164.83, -318.35, 71.42),
                    r = { x = -35.0, y = 0.0, z = 144.66 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '3/4',
                    coords = vector3(1164.0, -313.06, 71.02),
                    r = { x = -35.0, y = 0.0, z =169.66 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '4/4',
                    coords = vector3(1158.85, -314.35, 70.86),
                    r = { x = -35.0, y = 0.0, z = 238.95 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
            },
        },

        ['24/7 Supermarkt Clinton Ave'] = {
            cameras = {
                {
                    label = '1/4',
                    coords = vector3(371.73, 325.16, 105.8),
                    r = { x = -35.0, y = 0.0, z = 288.79 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '2/4',
                    coords = vector3(383.23, 328.22, 105.85),
                    r = { x = -35.0, y = 0.0, z = 115.29 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '3/4',
                    coords = vector3(374.4, 335.15, 105.78),
                    r = { x = -35.0, y = 0.0, z = 231.59 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '4/4',
                    coords = vector3(380.91, 333.46, 105.8),
                    r = { x = -35.0, y = 0.0, z = 102.49 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
            },
        },

        ['Limited Ltd Banham Canyon Dr.'] = {
            cameras = {
                {
                    label = '1/4',
                    coords = vector3(-1827.28, 784.76, 140.48),
                    r = { x = -35.0, y = 0.0, z = 346.85 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '2/4',
                    coords = vector3(-1822.42, 797.71, 139.92),
                    r = { x = -35.0, y = 0.0, z = 167.09 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '3/4',
                    coords = vector3(-1825.95, 802.21, 139.79),
                    r = { x = -35.0, y = 0.0, z = 200.43 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '4/4',
                    coords = vector3(-1829.51, 798.3, 139.86),
                    r = { x = -35.0, y = 0.0, z = 266.34 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
            },
        },

        ["Rob's Liquor Great Ocean Hwy"] = {
            cameras = {
                {
                    label = '1/2',
                    coords = vector3(-2974.27, 395.33, 17.44),
                    r = { x = -35.0, y = 0.0, z = 137.33 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '2/2',
                    coords = vector3(-2966.47, 387.21, 17.26),
                    r = { x = -35.0, y = 0.0, z = 44.14 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
            },
        },

        ['24/7 Supermarkt Ineseno Road'] = {
            cameras = {
                {
                    label = '1/4',
                    coords = vector3(-3037.56, 584.57, 10.15),
                    r = { x = -35.0, y = 0.0, z = 52.13 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '2/4',
                    coords = vector3(-3046.07, 592.39, 10.23),
                    r = { x = -35.0, y = 0.0, z = 230.76 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '3/4',
                    coords = vector3(-3047.32, 581.44, 10.12),
                    r = { x = -35.0, y = 0.0, z = 353.55 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '4/4',
                    coords = vector3(-3049.27, 587.82, 10.1),
                    r = { x = -35.0, y = 0.0, z = 224.77 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
            },
        },

        ['24/7 Supermarkt Barbareno Rd.'] = {
            cameras = {
                {
                    label = '1/4',
                    coords = vector3(-3240.94, 999.49, 15.03),
                    r = { x = -35.0, y = 0.0, z = 32.97 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '2/4',
                    coords = vector3(-3245.64, 1010.09, 15.05),
                    r = { x = -35.0, y = 0.0, z = 210.45 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '3/4',
                    coords = vector3(-3251.13, 1000.42, 15.07),
                    r = { x = -35.0, y = 0.0, z = 326.6 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '4/4',
                    coords = vector3(-3250.59, 1007.22, 15.07),
                    r = { x = -35.0, y = 0.0, z = 205.65 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
            },
        },

        ['24/7 Supermarkt Route 68'] = {
            cameras = {
                {
                    label = '1/4',
                    coords = vector3(549.33, 2672.79, 44.37),
                    r = { x = -35.0, y = 0.0, z = 128.61 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '2/4',
                    coords = vector3(539.76, 2665.7, 44.45),
                    r = { x = -35.0, y = 0.0, z = 319.95 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '3/4',
                    coords = vector3(550.68, 2662.55, 44.38),
                    r = { x = -35.0, y = 0.0, z = 73.77 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '4/4',
                    coords = vector3(543.95, 2661.77, 44.34),
                    r = { x = -35.0, y = 0.0, z = 295.38 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
            },
        },

        ["Rob's Liquor Route 68"] = {
            cameras = {
                {
                    label = '1/1',
                    coords = vector3(1169.67, 2711.34, 40.41),
                    r = { x = -35.0, y = 0.0, z = 135.11 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
            },
        },

        ['24/7 Supermarkt Senora Fwy'] = {
            cameras = {
                {
                    label = '1/4',
                    coords = vector3(2679.06, 3278.26, 57.47),
                    r = { x = -35.0, y = 0.0, z = 3.77 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '2/4',
                    coords = vector3(2679.13, 3289.89, 57.39),
                    r = { x = -35.0, y = 0.0, z = 184.87 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '3/4',
                    coords = vector3(2669.94, 3283.27, 57.62),
                    r = { x = -35.0, y = 0.0, z = 309.99 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '4/4',
                    coords = vector3(2673.43, 3289.06, 57.34),
                    r = { x = -35.0, y = 0.0, z = 176.13 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
            },
        },

        ['24/7 Supermarkt Alhambra Dr.'] = {
            cameras = {
                {
                    label = '1/4',
                    coords = vector3(1960.4, 3738.54, 34.56),
                    r = { x = -35.0, y = 0.0, z = 331.48 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '2/4',
                    coords = vector3(1966.41, 3748.6, 34.54),
                    r = { x = -35.0, y = 0.0, z = 153.17 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '3/4',
                    coords = vector3(1955.16, 3747.47, 34.55),
                    r = { x = -35.0, y = 0.0, z = 266.79 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
                {
                    label = '4/4',
                    coords = vector3(1961.1, 3750.82, 34.54),
                    r = { x = -35.0, y = 0.0, z = 143.64 },
                    canRotate = false, isOnline = true, canOccupy = true,
                },
            },
        },
    }
}

-- 2. Map Points Configuration
Config.mapPoints = {
    { name = 'Limited Ltd Grove St.', top = '82.42%', left = '42.06%' }, 
    { name = "Rob's Liquor Prosperity St.", top = '70.35%', left = '28.59%' },
    { name = "Rob's Liquor San Andreas Ave.", top = '75.28%', left = '30.28%' },
    { name = 'Limited Ltd Ginger St.', top = '75.23%', left = '35.83%' },
    { name = '24/7 Supermarkt Innocence Blvd.', top = '79.44%', left = '43.38%' },
    { name = '24/7 Supermarkt Palomino Freeway',  top = '64.14%', left = '71.98%' },
    { name = "Rob's Liquor El Rancho Blvd.", top = '76.18%', left = '56.16%' },
    { name = 'Limited Ltd West Mirror Drive', top = '70.12%', left = '56.35%' },
    { name = '24/7 Supermarkt Clinton Ave', top = '64.06%', left = '47.38%' },
    { name = 'Limited Ltd Banham Canyon Dr.', top = '61.35%', left = '23.48%' },
    { name = "Rob's Liquor Great Ocean Hwy", top = '64.51%', left = '10.35%' },
    { name = '24/7 Supermarkt Ineseno Road ', top = '63.44%', left = '9.38%' },
    { name = '24/7 Supermarkt Barbareno Rd.', top = '59.11%', left = '9.35%' },
    { name = '24/7 Supermarkt Route 68', top = '46.17%', left = '47.13%' },
    { name = "Rob's Liquor Route 68", top = '45.85%', left = '54.67%' },
    { name = '24/7 Supermarkt Senora Fwy', top = '41.17%', left = '72.68%' },
    { name = '24/7 Supermarkt Senora, Chiliad', top = '14.17%', left = '59.68%' },
    { name = '24/7 Supermarkt Alhambra Dr.', top = '37.83%', left = '65.76%' },
}

-- 3. Alerts Data Configuration
Config.AlertsData = {}


Config.Map = {
    link = 'https://i.postimg.cc/5NPWw2zb/DALL-E-2024-09-09-10-12-24-A-realistic-slightly-crumpled-blank-sheet-of-paper-with-no-text-place.png',
}

Config.StartMission = {
    type = "start",
    time = { enabled = false, from = 22, to = 6 },
    Ped = { model = `s_m_y_dealer_01`, coords = vec4(47.62, -1874.88, 20.89, 201.41), scenario = "PROP_HUMAN_SEAT_CHAIR" },
    Plan = { label = "plan", item = 'plan', price = 2000 },
    Vehicle = {
        enabled = true,
        Model = "burrito3",
        Price = 1000,
        SpawnPoints = {
            { Coords = vector3(52.4, -1877.92, 21.83 ), Heading = 136.17, Radius = 3.0 },
            --{ Coords = vector3(-167.9, -1697.58, 30.89), Heading = 50.37, Radius = 3.0 },
        },
    }
}

Config.TechGuy = {
    type = "tech",
    time = { enabled = false, from = 22, to = 6 },
    Ped = {  model = `cs_josef`, coords = vec4(-528.37, -1784.16, 20.56, 328.65), scenario = "WORLD_HUMAN_SMOKING" },
    Header = locale("tech_guy_shop"),
    Items = {
        {
            label = locale("buy_tape_label"),
            icon = "fas fa-fingerprint",
            item = 'fingerprint_tape',
            prop = `hei_prop_hei_cs_stape_01`,
            price = 500,
            MinAmount = 1,
            MaxAmount = 20
        },
        {
            label = locale("buy_weld_label"),
            icon = "fas fa-tools",
            item = 'weld_set',
            prop = `prop_welding_mask_01`,
            price = 500,
            MinAmount = 1,
            MaxAmount = 2
        },
        {
            label = locale("buy_drill_label"),
            icon = "fas fa-screwdriver",
            item = 'drill',
            prop = `hei_prop_heist_drill`,
            price = 500,
            MinAmount = 1,
            MaxAmount = 2
        },
        {
            label = locale("buy_lockpick_label"),
            icon = "fas fa-key",
            item = 'lockpick',
            prop = `prop_ing_crowbar`,
            price = 300,
            MinAmount = 1,
            MaxAmount = 5
        },
        {
            label = locale("buy_devices_label"),
            icon = "fas fa-laptop-code",
            item = 'hack_set',
            prop = `ba_prop_battle_laptop_dj`,
            price = 500,
            MinAmount = 1,
            MaxAmount = 2
        },
    },
}

Config.DifficultySettings = {
    easy = {
        overheatMultiplier = 0.7,
        speedMultiplier = 1.5,
    },
    normal = {
        overheatMultiplier = 0.8,
        speedMultiplier = 1.2,
    },
    hard = {
        overheatMultiplier = 1.3,
        speedMultiplier = 0.8,
    },
}

Config.SellShop = {
    enabled = true,   
    EnabledSellAll = true,
    Header = locale("sell"),
    Items = { 
        { label = 'Apple Juice',      item = 'apple_juice',     description = locale("sell_for"), price = 35,  MinAmount = 1, MaxAmount = 20},
        { label = 'Beer Box',         item = 'beer_box',        description = locale("sell_for"), price = 120, MinAmount = 1, MaxAmount = 20},
        { label = 'Champagne',        item = 'champ',           description = locale("sell_for"), price = 150, MinAmount = 1, MaxAmount = 20},
        { label = 'Potato Chips',     item = 'chips',           description = locale("sell_for"), price = 25,  MinAmount = 1, MaxAmount = 20},
        { label = 'Cigarette Pack',   item = 'cig_pack',        description = locale("sell_for"), price = 75,  MinAmount = 1, MaxAmount = 20},
        { label = 'Coke',             item = 'coke',            description = locale("sell_for"), price = 1000,  MinAmount = 1, MaxAmount = 20},
        { label = 'Diamond',          item = 'diamond',         description = locale("sell_for"), price = 4000,MinAmount = 1, MaxAmount = 20},
        { label = 'E-Cola Bottle',    item = 'ecola_big',       description = locale("sell_for"), price = 70,  MinAmount = 1, MaxAmount = 20},
        { label = 'E-Cola Can',       item = 'ecola_small',     description = locale("sell_for"), price = 40,  MinAmount = 1, MaxAmount = 20},
        { label = 'Fish Sticks',      item = 'fishsticks',      description = locale("sell_for"), price = 25,  MinAmount = 1, MaxAmount = 20},
        { label = 'Flour Bag',        item = 'flour',           description = locale("sell_for"), price = 20,  MinAmount = 1, MaxAmount = 20},
        { label = 'Gold Bar',         item = 'gold',            description = locale("sell_for"), price = 3000,MinAmount = 1, MaxAmount = 20},
        { label = 'Jewels',           item = 'jewels',          description = locale("sell_for"), price = 4200,MinAmount = 1, MaxAmount = 20},
        { label = 'Mayonnaise Jar',   item = 'mayo',            description = locale("sell_for"), price = 25,  MinAmount = 1, MaxAmount = 20},
        { label = 'Milk Bottle',      item = 'milk',            description = locale("sell_for"), price = 40,  MinAmount = 1, MaxAmount = 20},
        { label = 'Mustard',          item = 'mustard',         description = locale("sell_for"), price = 25,  MinAmount = 1, MaxAmount = 20},
        { label = 'Large Orange',     item = 'orange_big',      description = locale("sell_for"), price = 45,  MinAmount = 1, MaxAmount = 20},
        { label = 'Seafood Package',  item = 'seafood',         description = locale("sell_for"), price = 80,  MinAmount = 1, MaxAmount = 20},
        { label = 'Sprunk Bottle',    item = 'sprunk_big',      description = locale("sell_for"), price = 60,  MinAmount = 1, MaxAmount = 20},
        { label = 'Sweet Corn',       item = 'sweetcorn',       description = locale("sell_for"), price = 35,  MinAmount = 1, MaxAmount = 20},
    },
    Ped = {
        model = `a_m_m_eastsa_01`, 
        coords = vec4(1088.42, -776.17, 57.27, 2.98), 
        scenario = "WORLD_HUMAN_AA_COFFEE"
    },
}