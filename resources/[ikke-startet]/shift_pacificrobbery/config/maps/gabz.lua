-----------------For support, scripts, and more----------------
--------------- https://discord.gg/wasabiscripts  -------------
---------------------------------------------------------------
--[[
    THIS CONFIG FILE IS PURELY FOR THE GABZ MAP CONFIGURATION
    Are you using any different map? Make sure to edit the other config.
--]]

Config.Robberies.GABZ = {
    start = {
        door = {
            model = -2121568016,
            coords = vector3(251.2464, 216.4044, 106.2822),
        },
        requiredItems = { -- Required items to start the robbery, when remove = true, the item(s) will be removed when the robbery starts
            { item = 'WEAPON_SWITCHBLADE',  label = 'Switchblade',   amount = 1, remove = false },
            { item = 'thermite_bomb',       label = 'Thermite Bomb', amount = 7, remove = false },
            { item = 'c4_bomb',             label = 'C4 Bomb',       amount = 6, remove = false },
            { item = 'usb_stick',           label = 'USB Stick',     amount = 1, remove = false },
            { item = 'laptop',              label = 'Laptop',        amount = 1, remove = false },
            { item = 'drill',               label = 'Drill',         amount = 1, remove = false },
        },
    },
    -- Loot under here is started when the robbery is started, we recommend putting the loot in the doors below, to prevent hackers to exploit.
    -- Unless there is no specific door for the loot, the loot will be set in here
    startLoot = {
        trollies = {
            -- RIGHT ROOM TROLLIES
            {
                model = 'imp_prop_impexp_coke_trolly',
                coords = vector3(248.9924, 235.5826, 96.1171),
                heading = 296.2,
                rewards = {
                    items = {
                        { item = 'platinum_bar', label = 'Platinum Bar', min = 10, max = 45 },
                    }
                }
            },
            {
                model = 'imp_prop_impexp_coke_trolly',
                coords = vector3(253.3764, 239.2214, 96.1171),
                heading = 123.6,
                rewards = {
                    items = {
                        { item = 'platinum_bar', label = 'Platinum Bar', min = 10, max = 45 },
                    }
                }
            },
            -- LEFT ROOM TROLLIES
            {
                model = 'imp_prop_impexp_coke_trolly',
                coords = vector3(242.0974, 216.1714, 96.1171),
                heading = 194.7,
                rewards = {
                    items = {
                        { item = 'platinum_bar', label = 'Platinum Bar', min = 10, max = 45 },
                    }
                }
            },
            {
                model = 'imp_prop_impexp_coke_trolly',
                coords = vector3(240.5963, 211.2600, 96.1171),
                heading = 294.5,
                rewards = {
                    items = {
                        { item = 'platinum_bar', label = 'Platinum Bar', min = 10, max = 45 },
                    }
                }
            },
        },
        lockers = {
            -- OFFICE LOCKER
            {
                coords = vector3(278.481, 217.62, 110.344),
                rotation = vector3(0.0, 0.0, -20.0),
                requiredItems = {
                    { item = 'drill', label = 'Drill', amount = 1, remove = false },
                },
                rewards = {
                    money = { type = 'cash', min = 90000, max = 200000 },
                    items = {
                        { item = 'gold_bar', label = 'Gold Bar', min = 5, max = 15 },
                    }
                }
            },
            -- LEFT ROOM LOCKERS
            {
                coords = vector3(245.325, 214.066, 97.489),
                rotation = vector3(0.0, 0.0, -109.0),
                requiredItems = {
                    { item = 'drill', label = 'Drill', amount = 1, remove = false },
                },
                rewards = {
                    money = { type = 'cash', min = 2000, max = 15000 },
                    items = {
                        { item = 'platinum_bar', label = 'Platinum Bar', min = 10, max = 30 },
                    }
                }
            },
            {
                coords = vector3(245.034, 213.267, 97.485),
                rotation = vector3(0.0, 0.0, -109.0),
                requiredItems = {
                    { item = 'drill', label = 'Drill', amount = 1, remove = false },
                },
                rewards = {
                    money = { type = 'cash', min = 2000, max = 15000 },
                    items = {
                        { item = 'gold_bar', label = 'Gold Bar', min = 5, max = 15 },
                    }
                }
            },
            {
                coords = vector3(244.762, 212.52, 97.483),
                rotation = vector3(0.0, 0.0, -109.0),
                requiredItems = {
                    { item = 'drill', label = 'Drill', amount = 1, remove = false },
                },
                rewards = {
                    money = { type = 'cash', min = 2000, max = 15000 },
                    items = {
                        { item = 'gold_bar', label = 'Gold Bar', min = 5, max = 15 },
                    }
                }
            },
            {
                coords = vector3(244.483, 211.754, 97.492),
                rotation = vector3(0.0, 0.0, -109.0),
                requiredItems = {
                    { item = 'drill', label = 'Drill', amount = 1, remove = false },
                },
                rewards = {
                    money = { type = 'cash', min = 2000, max = 15000 },
                    items = {
                        { item = 'platinum_bar', label = 'Platinum Bar', min = 10, max = 30 },
                    }
                }
            },
            {
                coords = vector3(241.501, 209.809, 97.472),
                rotation = vector3(0.0, 0.0, 155.0),
                requiredItems = {
                    { item = 'drill', label = 'Drill', amount = 1, remove = false },
                },
                rewards = {
                    money = { type = 'cash', min = 2000, max = 15000 },
                    items = {
                        { item = 'gold_bar', label = 'Gold Bar', min = 5, max = 15 },
                    }
                }
            },
            {
                coords = vector3(239.912, 212.866, 97.456),
                rotation = vector3(0.0, 0.0, 67.0),
                requiredItems = {
                    { item = 'drill', label = 'Drill', amount = 1, remove = false },
                },
                rewards = {
                    money = { type = 'cash', min = 2000, max = 15000 },
                    items = {
                        { item = 'platinum_bar', label = 'Platinum Bar', min = 10, max = 30 },
                    }
                }
            },
            {
                coords = vector3(240.746, 215.157, 97.666),
                rotation = vector3(0.0, 0.0, 67.0),
                requiredItems = {
                    { item = 'drill', label = 'Drill', amount = 1, remove = false },
                },
                rewards = {
                    money = { type = 'cash', min = 2000, max = 15000 },
                    items = {
                        { item = 'gold_bar', label = 'Gold Bar', min = 5, max = 15 },
                    }
                }
            },
            -- RIGHT ROOM LOCKERS
            {
                coords = vector3(248.709, 237.036, 97.287),
                rotation = vector3(0.0, 0.0, 67.0),
                requiredItems = {
                    { item = 'drill', label = 'Drill', amount = 1, remove = false },
                },
                rewards = {
                    money = { type = 'cash', min = 2000, max = 15000 },
                    items = {
                        { item = 'platinum_bar', label = 'Platinum Bar', min = 10, max = 30 },
                    }
                }
            },
            {
                coords = vector3(249.396, 238.924, 97.49),
                rotation = vector3(0.0, 0.0, 67.0),
                requiredItems = {
                    { item = 'drill', label = 'Drill', amount = 1, remove = false },
                },
                rewards = {
                    money = { type = 'cash', min = 2000, max = 15000 },
                    items = {
                        { item = 'gold_bar', label = 'Gold Bar', min = 5, max = 15 },
                    }
                }
            },
            {
                coords = vector3(253.819, 237.404, 97.45),
                rotation = vector3(0.0, 0.0, -110.0),
                requiredItems = {
                    { item = 'drill', label = 'Drill', amount = 1, remove = false },
                },
                rewards = {
                    money = { type = 'cash', min = 2000, max = 15000 },
                    items = {
                        { item = 'gold_bar', label = 'Gold Bar', min = 5, max = 15 },
                    }
                }
            },
            {
                coords = vector3(253.135, 235.524, 97.655),
                rotation = vector3(0.0, 0.0, -110.0),
                requiredItems = {
                    { item = 'drill', label = 'Drill', amount = 1, remove = false },
                },
                rewards = {
                    money = { type = 'cash', min = 2000, max = 15000 },
                    items = {
                        { item = 'platinum_bar', label = 'Platinum Bar', min = 10, max = 30 },
                    }
                }
            },
        },
        paintings = {
            {
                model = 'h4_prop_h4_painting_01e',
                coords = vector3(272.727, 215.57, 97.500),
                heading = 50.0,
                requiredItems = {
                    { item = 'WEAPON_SWITCHBLADE', label = 'Switchblade', amount = 1, remove = false },
                },
                rewards = {
                    items = {
                        { item = 'van_gogh', label = 'Van Gogh', min = 1, max = 1 },
                    }
                },
                scene = { -- Scene settings are required for stealing paintings
                    coords = vector3(272.727 - 0.450, 215.57 + 0.020, 97.500 - 0.190)
                }
            },
            {
                model = 'h4_prop_h4_painting_01f',
                coords = vector3(260.852, 213.056, 97.000),
                heading = 250.0,
                requiredItems = {
                    { item = 'WEAPON_SWITCHBLADE', label = 'Switchblade', amount = 1, remove = false },
                },
                rewards = {
                    items = {
                        { item = 'rembrandt', label = 'Rembrandt', min = 1, max = 1 },
                    }
                },
                scene = {
                    coords = vector3(260.852 - 0.450, 213.056 + 0.020, 97.000 - 0.190)
                }
            },
        },
        displays = {
            -- ENTRANCE ROOM DISPLAY
            {
                glassCoords = vector3(268.3966, 222.1730, 96.1171), -- Coords for the glass
                glassHeading = 160.0,                               -- Heading for the glass
                valuables = {                                       -- It takes a random valuable out of this list, if you always want it to be 1, just remove the others
                    {
                        model = 'h4_prop_h4_diamond_01a',
                        heading = -53.06,                            -- Heading for the valuable
                        displayRotation = vector3(360.0, 0.0, 70.0), -- Rotation for the display
                        rewards = {
                            items = {
                                { item = 'ruby_diamond', label = 'Ruby Diamond', min = 1, max = 1 },
                            }
                        },
                    },
                    {
                        model = 'h4_prop_h4_necklace_01a',
                        heading = 180.06,
                        displayRotation = vector3(360.0, 0.0, 180.0),
                        rewards = {
                            items = {
                                { item = 'diamond_necklace', label = 'Diamond Necklace', min = 1, max = 1 },
                            }
                        },
                    },
                },
                requiredItems = {
                    { item = 'WEAPON_SWITCHBLADE', label = 'Switchblade', amount = 1, remove = false },
                },
            },
            -- OFFICE DISPLAY
            {
                glassCoords = vector3(281.7447, 212.6929, 109.1731), -- Coords for the glass
                glassHeading = 250.0,                                -- Heading for the glass
                valuables = {                                        -- It takes a random valuable out of this list, if you always want it to be 1, just remove the others
                    {
                        model = 'h4_prop_h4_t_bottle_02a',
                        heading = 250.06,
                        rewards = {
                            items = {
                                { item = 'antique_bottle', label = 'Antique Bottle', min = 1, max = 1 },
                            }
                        },
                    },
                    {
                        model = 'vw_prop_vw_pogo_gold_01a',
                        heading = 250.06,
                        rewards = {
                            items = {
                                { item = 'gold_monkey', label = 'Gold Monkey', min = 1, max = 1 },
                            }
                        },
                    },
                    {
                        model = 'h4_prop_h4_art_pant_01a',
                        heading = -53.06,
                        rewards = {
                            items = {
                                { item = 'lapis_panther', label = 'Lapis Panther', min = 1, max = 1 },
                            }
                        },
                    },
                },
                requiredItems = {
                    { item = 'WEAPON_SWITCHBLADE', label = 'Switchblade', amount = 1, remove = false },
                },
            },
        },
    },
    -- Loot is mostly setupped within the doors below, so it spawns when a door has been opened, in order to prevent hackers from exploiting.
    woodenDoors = {
        startDoor = {
            action = 'thermite',
            requiredItems = {
                { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = true },
            },
            scene = { -- Scene settings are required for thermite
                coords = vector3(251.749863, 216.613144, 106.270248),
                rotation = vector3(0.00, -0.00, -113.0),
            }
        },
        doorTwo = {
            action = 'thermite',
            requiredItems = {
                { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = true },
            },
            scene = { -- Scene settings are required for thermite
                coords = vector3(256.166823, 228.789615, 106.270248),
                rotation = vector3(0.0, 0.0, -113.0),
            }
        },
        doorThree = {
            action = 'thermite',
            requiredItems = {
                { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = true },
            },
            scene = { -- Scene settings are required for thermite
                coords = vector3(267.599976, 214.307983, 106.270248),
                rotation = vector3(0.0, 0.0, -113.0),
            }
        },
        doorFour = {
            action = 'thermite',
            requiredItems = {
                { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = true },
            },
            scene = { -- Scene settings are required for thermite
                coords = vector3(269.870652, 220.467303, 106.170247),
                rotation = vector3(0.0, 0.0, -113.0),
            }
        },
        officeDoorOne = {
            action = 'thermite',
            requiredItems = {
                { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = true },
            },
            scene = { -- Scene settings are required for thermite
                coords = vector3(272.702118, 215.807266, 110.180519),
                rotation = vector3(0.0, 0.0, -113.0),
            }
        },
        officeDoorTwo = {
            action = 'thermite',
            requiredItems = {
                { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = true },
            },
            scene = { -- Scene settings are required for thermite
                coords = vector3(272.823899, 216.062823, 110.080518),
                rotation = vector3(0.0, 0.0, -113.0),
            }
        },
        backDoor = {
            action = 'thermite',
            requiredItems = {
                { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = true },
            },
            scene = { -- Scene settings are required for thermite
                coords = vector3(271.61, 206.84, 106.4),
                rotation = vector3(0.0, 0.0, 340.33),
            }
        }
    },
    ironDoors = {
        doorOne = {
            action = 'c4',
            requiredItems = {
                { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
            },
            scene = { -- Scene settings are required for c4
                coords = vector3(269.103210, 213.252928, 97.317978),
                rotation = vector3(0.0, 0.0, -20.0),
            }
        },
        doorTwo = {
            action = 'c4',
            requiredItems = {
                { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
            },
            scene = {
                coords = vector3(271.542151, 220.398712, 97.317978),
                rotation = vector3(0.0, 0.0, 155.0),
            }
        },
        doorThree = {
            action = 'c4',
            requiredItems = {
                { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
            },
            scene = {
                coords = vector3(265.4144, 224.8739, 97.2407),
                rotation = vector3(0.0, 0.0, -112.0),
            }
        },
        doorFour = {
            action = 'c4',
            requiredItems = {
                { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
            },
            scene = {
                coords = vector3(243.458014, 217.397278, 97.317978),
                rotation = vector3(0.0, 0.0, 155.0),
            }
        },
        doorFive = {
            action = 'c4',
            requiredItems = {
                { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
            },
            scene = {
                coords = vector3(249.564209, 233.699384, 97.317978),
                rotation = vector3(0.0, 0.0, -16.0),
            }
        },
        doorSix = {
            action = 'usb',
            requiredItems = {
                { item = 'usb_stick', label = 'USB Stick', amount = 1, remove = false },
            },
        },
        doorSeven = {
            action = 'drill',
            requiredItems = {
                { item = 'drill', label = 'Drill', amount = 1, remove = false },
            },
        },
    },
    vaults = {
        mainVault = {
            action = 'laptop',
            requiredItems = {
                { item = 'laptop', label = 'Laptop', amount = 1, remove = false },
            },
            lockers = {
                {
                    coords = vector3(225.437, 229.903, 97.693),
                    rotation = vector3(0.0, 0.0, 68.0),
                    requiredItems = {
                        { item = 'drill', label = 'Drill', amount = 1, remove = false },
                    },
                    rewards = {
                        money = { type = 'cash', min = 2000, max = 15000 },
                        items = {
                            { item = 'diamond', label = 'Diamond', min = 5, max = 10 },
                        }
                    }
                },
                {
                    coords = vector3(225.723, 230.689, 97.693),
                    rotation = vector3(0.0, 0.0, 68.0),
                    requiredItems = {
                        { item = 'drill', label = 'Drill', amount = 1, remove = false },
                    },
                    rewards = {
                        money = { type = 'cash', min = 2000, max = 15000 },
                        items = {
                            { item = 'diamond', label = 'Diamond', min = 5, max = 10 },
                        }
                    }
                },
                {
                    coords = vector3(226.013, 231.485, 97.482),
                    rotation = vector3(0.0, 0.0, 68.0),
                    requiredItems = {
                        { item = 'drill', label = 'Drill', amount = 1, remove = false },
                    },
                    rewards = {
                        money = { type = 'cash', min = 2000, max = 15000 },
                        items = {
                            { item = 'diamond', label = 'Diamond', min = 5, max = 10 },
                        }
                    }
                },
                {
                    coords = vector3(226.811, 233.677, 97.476),
                    rotation = vector3(0.0, 0.0, 68.0),
                    requiredItems = {
                        { item = 'drill', label = 'Drill', amount = 1, remove = false },
                    },
                    rewards = {
                        money = { type = 'cash', min = 2000, max = 15000 },
                        items = {
                            { item = 'diamond', label = 'Diamond', min = 5, max = 10 },
                        }
                    }
                },
                {
                    coords = vector3(227.105, 234.484, 97.481),
                    rotation = vector3(0.0, 0.0, 68.0),
                    requiredItems = {
                        { item = 'drill', label = 'Drill', amount = 1, remove = false },
                    },
                    rewards = {
                        money = { type = 'cash', min = 2000, max = 15000 },
                        items = {
                            { item = 'diamond', label = 'Diamond', min = 5, max = 10 },
                        }
                    }
                },
            },
            stacks = { -- Stacks gets spawned when this door is opened
                {
                    model = 'h4_prop_h4_cash_stack_01a',
                    coords = vector3(228.9468, 231.6007, 97.0317),
                    heading = 247.0,
                    rewards = {
                        money = { type = 'cash', min = 10000, max = 25000 },
                    }
                },
            },
            trollies = { -- Trollies gets spawned when this door is opened
                {
                    model = 'ch_prop_diamond_trolly_01c',
                    coords = vector3(232.2295, 229.2311, 96.1171),
                    heading = 340.0,
                    rewards = {
                        items = {
                            { item = 'diamond', label = 'Diamond', min = 10, max = 25 },
                        }
                    },
                },
                {
                    model = 'ch_prop_diamond_trolly_01c',
                    coords = vector3(233.0591, 231.8252, 96.1171),
                    heading = 160.0,
                    rewards = {
                        items = {
                            { item = 'diamond', label = 'Diamond', min = 10, max = 25 },
                        }
                    },
                },
                {
                    model = 'hei_prop_hei_cash_trolly_01',
                    coords = vector3(227.868607, 235.043671, 96.589325),
                    heading = 260.0,
                    rewards = {
                        money = { type = 'cash', min = 10000, max = 25000 },
                    },
                    skipSpawn = true, -- Skip the spawn of this trolley (because trolly already exists on the coords)
                },
                {
                    model = 'hei_prop_hei_cash_trolly_01',
                    coords = vector3(232.347061, 233.375992, 96.588112),
                    heading = 45.0,
                    rewards = {
                        money = { type = 'cash', min = 10000, max = 25000 },
                    },
                    skipSpawn = true,
                },
                {
                    model = 'ch_prop_gold_trolly_01c',
                    coords = vector3(224.717606, 226.616760, 96.589325),
                    heading = 330.0,
                    rewards = {
                        { item = 'gold_bar', label = 'Gold Bar', min = 10, max = 25 },
                    },
                    skipSpawn = true,
                },
                {
                    model = 'ch_prop_gold_trolly_01c',
                    coords = vector3(225.975769, 226.139038, 96.589325),
                    heading = 340.0,
                    rewards = {
                        { item = 'gold_bar', label = 'Gold Bar', min = 10, max = 25 },
                    },
                    skipSpawn = true,
                },
                {
                    model = 'ch_prop_gold_trolly_01c',
                    coords = vector3(229.188004, 224.986237, 96.589325),
                    heading = 350.0,
                    rewards = {
                        { item = 'gold_bar', label = 'Gold Bar', min = 10, max = 25 },
                    },
                    skipSpawn = true,
                },
                {
                    model = 'ch_prop_gold_trolly_01c',
                    coords = vector3(227.938293, 225.423065, 96.589325),
                    heading = 335.0,
                    rewards = {
                        { item = 'gold_bar', label = 'Gold Bar', min = 10, max = 25 },
                    },
                    skipSpawn = true,
                },
            },
        },
    },
    laserZones = { -- Uses mka_lasers
        {
            deactivate = vector3(278.8372, 213.1429, 110.0888),
            lasers = { -- Only change these lasers if you have experience setting it up with mka_lasers
                {
                    vector3(283.352, 216.675, 113.137),
                    { vector3(273.043, 212.013, 109.759) },
                    { travelTimeBetweenTargets = { 1.0, 1.0 }, waitTimeAtTargets = { 0.0, 0.0 }, randomTargetSelection = false, name = "office_1" }
                },
                {
                    vector3(280.163, 208.35, 113.226),
                    { vector3(274.993, 219.169, 109.227) },
                    { travelTimeBetweenTargets = { 1.0, 1.0 }, waitTimeAtTargets = { 0.0, 0.0 }, randomTargetSelection = false, name = "office_2" }
                },
                {
                    vector3(285.777, 223.592, 103.07),
                    { vector3(281.526, 225.043, 99.16),      vector3(272.236, 226.755, 96.322), vector3(280.269, 221.607, 99.16), vector3(284.575, 220.044, 99.155), vector3(280.535, 215.415, 102.237), vector3(277.297, 212.391, 104.054) },
                    { travelTimeBetweenTargets = { 1.0, 1.0 }, waitTimeAtTargets = { 0.0, 0.0 }, randomTargetSelection = false,   name = "cash_laser_1" }
                },
                {
                    vector3(277.743, 201.689, 103.048),
                    { vector3(273.68, 203.263, 99.16),       vector3(265.52, 208.303, 96.295), vector3(275.423, 206.511, 99.159), vector3(279.976, 213.365, 102.237), vector3(278.641, 215.65, 103.962) },
                    { travelTimeBetweenTargets = { 1.0, 1.0 }, waitTimeAtTargets = { 0.0, 0.0 }, randomTargetSelection = false,   name = "cash_laser2" }
                },
            }
        },
        {
            deactivate = vector3(269.7852, 223.7531, 97.1130),
            lasers = {
                {
                    vector3(239.957, 211.213, 99.544),
                    { vector3(245.178, 215.696, 96.125) },
                    { travelTimeBetweenTargets = { 1.0, 1.0 }, waitTimeAtTargets = { 0.0, 0.0 }, randomTargetSelection = true, name = "locker_room_1" }
                },
                {
                    vector3(241.494, 217.037, 100.056),
                    { vector3(243.149, 210.051, 97.026) },
                    { travelTimeBetweenTargets = { 1.0, 1.0 }, waitTimeAtTargets = { 0.0, 0.0 }, randomTargetSelection = true, name = "locker_laser_2" }
                },
                {
                    vector3(250.624, 240.648, 99.84),
                    { vector3(251.853, 233.941, 96.117) },
                    { travelTimeBetweenTargets = { 1.0, 1.0 }, waitTimeAtTargets = { 0.0, 0.0 }, randomTargetSelection = true, name = "locker_laser_3" }
                },
                {
                    vector3(253.912, 239.451, 99.97),
                    { vector3(248.665, 235, 96.158) },
                    { travelTimeBetweenTargets = { 1.0, 1.0 }, waitTimeAtTargets = { 0.0, 0.0 }, randomTargetSelection = true, name = "locker_laser_4" }
                },
                {
                    vector3(229.256, 231.93, 99.814),
                    { vector3(229.739, 234.178, 96.117),     vector3(231.429, 233.062, 96.117), vector3(231.174, 231.027, 96.117), vector3(229.875, 228.628, 96.117), vector3(228.101, 229.47, 96.117), vector3(226.597, 230.063, 96.117), vector3(227.543, 232.439, 96.117), vector3(228.416, 234.686, 96.117) },
                    { travelTimeBetweenTargets = { 0.5, 0.5 }, waitTimeAtTargets = { 0.0, 0.0 }, randomTargetSelection = false,    name = "vault_laser1" }
                },
                {
                    vector3(231.276, 233.174, 99.814),
                    { vector3(230.6, 227.627, 97.387),       vector3(228.025, 224.789, 97.345), vector3(227.935, 228.414, 97.54), vector3(225.068, 225.865, 97.544), vector3(225.274, 229.454, 97.494) },
                    { travelTimeBetweenTargets = { 0.5, 0.5 }, waitTimeAtTargets = { 0.0, 0.0 }, randomTargetSelection = false,   name = "vault_laser2" }
                },
            },
        },
    },
    cameras = { -- Viewable cameras when the robbery is started
        enabled = false,
        open = {
            everyone = false, -- If true, everyone can view the cameras, otherwise only the jobs below
            jobs = { 'police', },
            coords = vector3(267.910, 258.8341, 138.1536),
            rotation = vector3(0.0, 0.0, 66.0),
        },
        cams = {
            { x = 232.86,          y = 221.46,          z = 107.83,          r = { x = -25.0, y = 0.0, z = -140.91 } },
            { x = 261.50,          y = 218.08,          z = 107.95,          r = { x = -25.0, y = 0.0, z = -149.49 } },
            { x = 269.66,          y = 223.67,          z = 113.23,          r = { x = -30.0, y = 0.0, z = 111.29 } },
            { x = 261.98,          y = 217.92,          z = 113.25,          r = { x = -40.0, y = 0.0, z = -159.49 } },
            { x = 254.72,          y = 206.06,          z = 113.28,          r = { x = -35.0, y = 0.0, z = 44.70 } },

            { x = 245.37660217285, y = 226.04750061035, z = 116.37750701904, r = { x = -35.0, y = -0.0, z = -108.18949127197 } },
            { x = 266.80212402344, y = 205.94873046875, z = 100.87228088379, r = { x = -35.0, y = -0.0, z = -18.896085739136 } },
            { x = 252.52110290527, y = 223.22526550293, z = 100.36880950928, r = { x = -35.0, y = 0.0, z = 70.9462890625 } },
            { x = 243.52540588379, y = 215.98300170898, z = 100.51664428711, r = { x = -35.0, y = -0.0, z = 159.52879333496 } },
            { x = 250.38227844238, y = 234.74789428711, z = 100.40522460937, r = { x = -35.0, y = -0.0, z = -19.014932632446 } },
            { x = 232.54261779785, y = 233.62098693848, z = 99.510899353027, r = { x = -35.0, y = -0.0, z = 116.02448272705 } },
        }
    }
}
