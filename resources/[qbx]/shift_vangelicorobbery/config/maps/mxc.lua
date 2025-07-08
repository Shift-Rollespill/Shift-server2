--[[
    THIS CONFIG FILE IS PURELY FOR THE MXC MAP CONFIGURATION
    Are you using any different map? Make sure to edit the other config.
--]]

Config.Robberies.MXC = {
    start = {
        door = {
            model = 107887591,
            coords = vector3(-628.520264, -236.646790, 37.169476),
        },
        requiredItems = { -- Required items to start the robbery, when remove = true, the item(s) will be removed when the robbery starts
            { item = 'drill', label = 'Drill', amount = 1, remove = false },
            { item = 'WEAPON_SWITCHBLADE', label = 'Switchblade', amount = 1, remove = false },
            { item = 'c4_bomb',       label = 'C4 Bomb', amount = 1, remove = true },
            { item = 'thermite_bomb',       label = 'Thermite Bomb', amount = 2, remove = false },
            { item = 'usb_stick',       label = 'USB Stick', amount = 1, remove = true },
            { item = 'glass_cutter',       label = 'Glass Cutter', amount = 1, remove = false },
            { item = 'safe_cracker',       label = 'Safe Cracker', amount = 1, remove = true },

            { item = 'WEAPON_CROWBAR', label = 'Brekkjern', amount = 1, remove = false },
        },
    },
    -- Loot under here is started when the robbery is started, we recommend putting the loot in the doors below, to prevent hackers to exploit.
    -- Unless there is no specific door for the loot, the loot will be set in here
    startLoot = {
        smashes = {
            {
                coords = vector3(-622.256, -241.722, 38.339),
                requiredItems = {
                    { item = 'WEAPON_CROWBAR', label = 'Brekkjern', amount = 1, remove = false },
                },
                rewards = {
                    -- money = { type = 'bank', min = 0, max = 5000 },
                    items = {
                        { item = 'silver_watch', label = 'Silver Watch', min = 1, max = 4 },
                        { item = 'diamond_watch', label = 'Diamond Watch', min = 1, max = 2 },
                    }
                },
                scene = {
                    coords = vector3(-622.8815, -242.0470, 37.1702),
                    rotation = vector3(0.0, 0.0, -61.0),
                }
            },
            {
                coords = vector3(-622.901, -240.585, 38.339),
                requiredItems = {
                    { item = 'WEAPON_CROWBAR', label = 'Brekkjern', amount = 1, remove = false },
                },
                rewards = {
                    -- money = { type = 'bank', min = 0, max = 5000 },
                    items = {
                        { item = 'golden_ring', label = 'Golden Ring', min = 1, max = 4 },
                        { item = 'silver_ring', label = 'Silver Ring', min = 1, max = 4 },
                        { item = 'diamond_ring', label = 'Diamond Ring', min = 1, max = 2 },
                    }
                },
                scene = {
                    coords = vector3(-623.5585, -241.0154, 37.1702),
                    rotation = vector3(0.0, 0.0, -61.0),
                }
            },
            {
                coords = vector3(-621.137, -233.869, 38.339),
                requiredItems = {
                    { item = 'WEAPON_CROWBAR', label = 'Brekkjern', amount = 1, remove = false },
                },
                rewards = {
                    -- money = { type = 'bank', min = 0, max = 5000 },
                    items = {
                        { item = 'silver_ring', label = 'Silver Ring', min = 1, max = 4 },
                        { item = 'silver_watch', label = 'Silver Watch', min = 1, max = 4 },
                    }
                },
                scene = {
                    coords = vector3(-621.4186, -233.1639, 37.1702),
                    rotation = vector3(0.0, 0.0, -150.0),
                }
            },
            {
                coords = vector3(-619.999, -233.25, 38.339),
                requiredItems = {
                    { item = 'WEAPON_CROWBAR', label = 'Brekkjern', amount = 1, remove = false },
                },
                rewards = {
                    -- money = { type = 'bank', min = 0, max = 5000 },
                    items = {
                        { item = 'diamond_ring', label = 'Diamond Ring', min = 1, max = 2 },
                        { item = 'diamond_watch', label = 'Diamond Watch', min = 1, max = 2 },
                    }
                },
                scene = {
                    coords = vector3(-620.3760, -232.5040, 37.1702),
                    rotation = vector3(0.0, 0.0, -150.0),
                }
            },
            {
                coords = vector3(-617.26, -234.072, 38.338),
                requiredItems = {
                    { item = 'WEAPON_CROWBAR', label = 'Brekkjern', amount = 1, remove = false },
                },
                rewards = {
                    -- money = { type = 'bank', min = 0, max = 5000 },
                    items = {
                        { item = 'golden_ring', label = 'Golden Ring', min = 1, max = 4 },
                        { item = 'silver_ring', label = 'Silver Ring', min = 1, max = 4 },
                    }
                },
                scene = {
                    coords = vector3(-616.4938, -233.6346, 37.1702),
                    rotation = vector3(0.0, 0.0, 119.0),
                }
            },
            {
                coords = vector3(-616.677, -235.073, 38.338),
                requiredItems = {
                    { item = 'WEAPON_CROWBAR', label = 'Brekkjern', amount = 1, remove = false },
                },
                rewards = {
                    -- money = { type = 'bank', min = 0, max = 5000 },
                    items = {
                        { item = 'golden_ring', label = 'Golden Ring', min = 1, max = 4 },
                        { item = 'silver_ring', label = 'Silver Ring', min = 1, max = 4 },
                    }
                },
                scene = {
                    coords = vector3(-615.9141, -234.6830, 37.1702),
                    rotation = vector3(0.0, 0.0, 119.0),
                }
            },
            {
                coords = vector3(-618.406, -241.746, 38.338),
                requiredItems = {
                    { item = 'WEAPON_CROWBAR', label = 'Brekkjern', amount = 1, remove = false },
                },
                rewards = {
                    -- money = { type = 'bank', min = 0, max = 5000 },
                    items = {
                        { item = 'silver_watch', label = 'Silver Watch', min = 1, max = 4 },
                        { item = 'diamond_watch', label = 'Diamond Watch', min = 1, max = 2 },
                    }
                },
                scene = {
                    coords = vector3(-617.9020, -242.5177, 37.1702),
                    rotation = vector3(0.0, 0.0, 32.0),
                }
            },
            {
                coords = vector3(-619.448, -242.355, 38.338),
                requiredItems = {
                    { item = 'WEAPON_CROWBAR', label = 'Brekkjern', amount = 1, remove = false },
                },
                rewards = {
                    -- money = { type = 'bank', min = 0, max = 5000 },
                    items = {
                        { item = 'silver_ring', label = 'Silver Ring', min = 1, max = 4 },
                        { item = 'silver_watch', label = 'Silver Watch', min = 1, max = 4 },
                    }
                },
                scene = {
                    coords = vector3(-619.0272, -243.1507, 37.1702),
                    rotation = vector3(0.0, 0.0, 32.0),
                }
            },
        },
        lockers = {
            {
                coords = vector3(-623.15, -239.639, 38.104),
                rotation = vector3(0.0, 0.0, 120.0),
                requiredItems = {
                    { item = 'drill', label = 'Drill', amount = 1, remove = false },
                },
                rewards = {
                    money = { type = 'bank', min = 2500, max = 10000 },
                    items = {
                        -- { item = 'silver_watch', label = 'Silver Watch', min = 1, max = 4 },
                        -- { item = 'diamond_watch', label = 'Diamond Watch', min = 1, max = 2 },
                    }
                }
            },
            {
                coords = vector3(-621.759, -234.606, 38.09),
                rotation = vector3(0.0, 0.0, 29.0),
                requiredItems = {
                    { item = 'drill', label = 'Drill', amount = 1, remove = false },
                },
                rewards = {
                    money = { type = 'bank', min = 2500, max = 10000 },
                    items = {
                        -- { item = 'silver_watch', label = 'Silver Watch', min = 1, max = 4 },
                        -- { item = 'diamond_watch', label = 'Diamond Watch', min = 1, max = 2 },
                    }
                }
            },
            {
                coords = vector3(-618.54, -252.912, 38.764),
                rotation = vector3(0.0, 0.0, -152.0),
                requiredItems = {
                    { item = 'drill', label = 'Drill', amount = 1, remove = false },
                },
                rewards = {
                    -- money = { type = 'bank', min = 2500, max = 10000 },
                    items = {
                        { item = 'silver_watch', label = 'Silver Watch', min = 1, max = 4 },
                        { item = 'diamond_watch', label = 'Diamond Watch', min = 1, max = 2 },
                    }
                }
            },
            {
                coords = vector3(-617.687, -252.419, 38.781),
                rotation = vector3(0.0, 0.0, -152.0),
                requiredItems = {
                    { item = 'drill', label = 'Drill', amount = 1, remove = false },
                },
                rewards = {
                    -- money = { type = 'bank', min = 2500, max = 10000 },
                    items = {
                        { item = 'silver_watch', label = 'Silver Watch', min = 1, max = 4 },
                        { item = 'diamond_watch', label = 'Diamond Watch', min = 1, max = 2 },
                    }
                }
            },
        },
        displays = {
            {
                glassCoords = vector3(-605.8965, -241.5814, 37.1696), -- Coords for the glass
                glassHeading = 253.0841,                             -- Heading for the glass
                valuables = {                                     -- It takes a random valuable out of this list, if you always want it to be 1, just remove the others
                    {
                        model = 'h4_prop_h4_necklace_01a',
                        heading = 253.0841,
                        displayRotation = vector3(360.0, 0.0, 253.0841),
                        rewards = {
                            items = {
                                { item = 'diamond_necklace', label = 'Diamond Necklace', min = 1, max = 1 },
                            }
                        },
                    },
                },
                requiredItems = {
                    { item = 'glass_cutter', label = 'Glass Cutter', amount = 1, remove = false },
                },
            },
        },
        safes = {
            {
                coords = vector3(-610.5897, -229.1123, 37.1695),
                heading = 277.7834,
                grabModel = 'h4_prop_h4_diamond_01a',
                requiredItems = {
                    { item = 'safe_cracker', label = 'Safe Cracker', amount = 1, remove = false },
                },
                rewards = {
                    -- money = { type = 'bank', min = 0, max = 5000 },
                    items = {
                        { item = 'ruby_diamond', label = 'Ruby Diamond', min = 1, max = 1 },
                    }
                }
            },
        }
    },
    -- Loot is mostly setupped within the doors below, so it spawns when a door has been opened, in order to prevent hackers from exploiting.
    doors = {
        entrance = {
            action = 'c4',
            requiredItems = {
                { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
            },
            scene = { -- Scene settings are required for c4
                coords = vector3(-628.2871, -235.7657, 38.1718),
                rotation = vector3(0.0, 0.0, -107.0),
            }
        },
        office = {
            action = 'thermite',
            requiredItems = {
                { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = true },
            },
            scene = { -- Scene settings are required for thermite
                coords = vector3(-615.7927, -228.8812, 38.1695),
                rotation = vector3(0.0, 0.0, -65.0),
            }
        },
        work = {
            action = 'thermite',
            requiredItems = {
                { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = true },
            },
            scene = { -- Scene settings are required for thermite
                coords = vector3(-620.3889, -247.3910, 38.1696),
                rotation = vector3(0.0, 0.0, -149.0),
            }
        },
    },
    movingDoors = {
        vault = {
            action = 'usb',
            requiredItems = {
                { item = 'usb_stick', label = 'USB Stick', amount = 1, remove = false },
            },
        },
    },
    laserZones = { -- Uses mka_lasers
        {
            deactivate = vector3(-623.405, -236.835, 38.132),
            lasers = { -- Only change these lasers if you have experience setting it up with mka_lasers
                {
                    {vector3(-627.284, -232.98, 41.044), vector3(-623.792, -235.803, 41.341), vector3(-624.128, -238.676, 41.341), vector3(-628.619, -238.516, 41.301)},
                    {vector3(-627.275, -232.944, 37.192), vector3(-623.632, -235.194, 37.17), vector3(-624.535, -238.186, 37.17), vector3(-628.707, -238.365, 37.173)},
                    {travelTimeBetweenTargets = {1.0, 1.0}, waitTimeAtTargets = {0.0, 0.0}, name = "laser1"}
                },
                {
                    {vector3(-616.851, -227.256, 41.246), vector3(-617.641, -232.207, 41.341), vector3(-615.022, -237.284, 41.341), vector3(-611.978, -236.973, 41.091)},
                    {vector3(-617.053, -227.589, 37.17), vector3(-618.095, -231.877, 37.211), vector3(-615.068, -236.995, 37.17), vector3(-612.301, -236.431, 37.17)},
                    {travelTimeBetweenTargets = {1.0, 1.0}, waitTimeAtTargets = {0.0, 0.0}, name = "laser2"}
                },
                {
                    {vector3(-612.031, -236.736, 41.261), vector3(-615.215, -236.503, 41.341), vector3(-616.323, -240.789, 41.143), vector3(-613.914, -242.845, 41.141)},
                    {vector3(-612.395, -237.026, 37.472), vector3(-615.146, -236.88, 37.17), vector3(-616.061, -241.179, 37.17), vector3(-614.036, -242.352, 37.402)},
                    {travelTimeBetweenTargets = {1.0, 1.0}, waitTimeAtTargets = {0.0, 0.0}, name = "laser3"}
                },
                {
                    {vector3(-622.765, -248.609, 41.274), vector3(-620.803, -243.598, 41.341), vector3(-624.375, -237.575, 41.341), vector3(-628.692, -238.232, 41.249)},
                    {vector3(-622.605, -247.736, 37.17), vector3(-621.4, -244.006, 37.17), vector3(-624.606, -238.135, 37.17), vector3(-627.889, -238.453, 37.17)},
                    {travelTimeBetweenTargets = {1.0, 1.0}, waitTimeAtTargets = {0.0, 0.0}, name = "laser4"}
                },
            }
        },
        {
            deactivate = vector3(-614.068, -226.667, 38.003),
            lasers = { -- Only change these lasers if you have experience setting it up with mka_lasers
                {
                    vector3(-612.229, -233.234, 40.216),
                    {vector3(-615.906, -226.77, 37.17), vector3(-612.948, -225.062, 37.17), vector3(-611.183, -229.1, 37.17), vector3(-610.078, -231.708, 37.17), vector3(-612.117, -232.878, 37.17)},
                    {travelTimeBetweenTargets = {1.0, 1.0}, waitTimeAtTargets = {0.0, 0.0}, randomTargetSelection = false, name = "laser5"},
                },
                {
                    vector3(-605.404, -238.327, 40.466),
                    {vector3(-607.426, -244.558, 37.17)},
                    {travelTimeBetweenTargets = {1.0, 1.0}, waitTimeAtTargets = {0.0, 0.0}, randomTargetSelection = false, name = "laser6"},
                },
                {
                    vector3(-607.135, -244.665, 40.466),
                    {vector3(-605.584, -238.331, 37.17)},
                    {travelTimeBetweenTargets = {1.0, 1.0}, waitTimeAtTargets = {0.0, 0.0}, randomTargetSelection = true, name = "laser7"}
                },
            }
        },
    },
    cameras = { -- Viewable cameras when the robbery is started
        enabled = true,
        open = {
            everyone = false, -- If true, everyone can view the cameras, otherwise only the jobs below
            jobs = { 'police', },
            coords = vector3(-615.8306, -246.0075, 53.5509),
            rotation = vector3(0.0, 0.0, -58.0),
        },
        cams = {
            { x = -617.25421142578, y = -228.41719055176, z = 40.953232574463, r = { x = -35.0, y = -0.0, z = 157.81945800781 } },
            { x = -618.85589599609, y = -232.91200256348, z = 40.647358703613, r = { x = -35.0, y = -0.0, z = 161.95315551758 } },
            { x = -626.06988525391, y = -242.32113647461, z = 40.80857925415, r = { x = -35.0, y = -0.0, z = -52.810810089111 } },
            { x = -622.1142578125, y = -242.8395690918, z = 40.773129272461, r = { x = -35.0, y = 0.0, z = 37.150081634521 } },
            { x = -615.86083984375, y = -240.16215515137, z = 40.862438964844, r = { x = -35.0, y = -0.0, z = -84.582611083984 } },
            { x = -612.17620849609, y = -233.12512207031, z = 40.553921508789, r = { x = -35.0, y = -0.0, z = -15.723436355591 } },
            { x = -615.32916259766, y = -250.73469543457, z = 40.618359375, r = { x = -35.0, y = 0.0, z = 68.883071899414 } },
        }
    },

    two = {
        start = {
            door = {
                model = 9467943,
                coords = vector3(1653.83, 4883.62, 42.16),
            },
            requiredItems = { -- Required items to start the robbery, when remove = true, the item(s) will be removed when the robbery starts
            { item = 'drill', label = 'Drill', amount = 1, remove = false },
            { item = 'WEAPON_SWITCHBLADE', label = 'Switchblade', amount = 1, remove = false },
            { item = 'c4_bomb',       label = 'C4 Bomb', amount = 1, remove = true },
            { item = 'thermite_bomb',       label = 'Thermite Bomb', amount = 2, remove = false },
            { item = 'usb_stick',       label = 'USB Stick', amount = 1, remove = true },
            { item = 'glass_cutter',       label = 'Glass Cutter', amount = 1, remove = false },
            { item = 'safe_cracker',       label = 'Safe Cracker', amount = 1, remove = true },
    
            { item = 'WEAPON_CROWBAR', label = 'Brekkjern', amount = 1, remove = false },
            },
        },
        -- Loot under here is started when the robbery is started, we recommend putting the loot in the doors below, to prevent hackers to exploit.
        -- Unless there is no specific door for the loot, the loot will be set in here
        startLoot = {
            smashes = {
                {
                    coords = vector3(1648.7893066406, 4882.515625, 42.1),
                    requiredItems = {
            { item = 'WEAPON_CROWBAR', label = 'Brekkjern', amount = 1, remove = false },
                    },
                    rewards = {
                        -- money = { type = 'bank', min = 0, max = 5000 },
                        items = {
                            { item = 'golden_ring', label = 'Golden Ring', min = 1, max = 4 },
                            { item = 'silver_ring', label = 'Silver Ring', min = 1, max = 4 },
                            { item = 'diamond_ring', label = 'Diamond Ring', min = 1, max = 2 },
                        }
                    },
                    scene = {
                        coords = vector3(1648.7893066406, 4883.515625, 41.1),
                        rotation = vector3(0.0, 0.0, 129.0),
                    }
                },
                {
                    coords = vector3(1647.5035400391, 4882.3305664062, 42.1),
                    requiredItems = {
            { item = 'WEAPON_CROWBAR', label = 'Brekkjern', amount = 1, remove = false },
                    },
                    rewards = {
                        -- money = { type = 'bank', min = 0, max = 5000 },
                        items = {
                            { item = 'silver_watch', label = 'Silver Watch', min = 1, max = 4 },
                            { item = 'diamond_watch', label = 'Diamond Watch', min = 1, max = 2 },
                        }
                    },
                    scene = {
                        coords = vector3(1647.7893066406, 4883.515625, 41.1),
                        rotation = vector3(0.0, 0.0, 129.0),
                    }
                },
                {
                    coords = vector3(1648.8819580078, 4881.87109375, 42.1),
                    requiredItems = {
            { item = 'WEAPON_CROWBAR', label = 'Brekkjern', amount = 1, remove = false },
                    },
                    rewards = {
                        -- money = { type = 'bank', min = 0, max = 5000 },
                        items = {
                            { item = 'silver_ring', label = 'Silver Ring', min = 1, max = 4 },
                            { item = 'silver_watch', label = 'Silver Watch', min = 1, max = 4 },
                        }
                    },
                    scene = {
                        coords = vector3(1648.8819580078, 4882.87109375, 41.1),
                        rotation = vector3(0.0, 0.0, 129.0),
                    }
                },
                {
                    coords = vector3(1647.5963134766, 4881.6865234375, 42.1),
                    requiredItems = {
            { item = 'WEAPON_CROWBAR', label = 'Brekkjern', amount = 1, remove = false },
                    },
                    rewards = {
                        -- money = { type = 'bank', min = 0, max = 5000 },
                        items = {
                            { item = 'diamond_ring', label = 'Diamond Ring', min = 1, max = 2 },
                            { item = 'diamond_watch', label = 'Diamond Watch', min = 1, max = 2 },
                        }
                    },
                    scene = {
                        coords = vector3(1647.5963134766, 4882.87109375, 41.1),
                        rotation = vector3(0.0, 0.0, 129.0),
                    }
                },
                {
                    coords = vector3(1649.9447021484, 4886.6049804688, 42.1),
                    requiredItems = {
            { item = 'WEAPON_CROWBAR', label = 'Brekkjern', amount = 1, remove = false },
                    },
                    rewards = {
                        -- money = { type = 'bank', min = 0, max = 5000 },
                        items = {
                            { item = 'golden_ring', label = 'Golden Ring', min = 1, max = 4 },
                            { item = 'silver_ring', label = 'Silver Ring', min = 1, max = 4 },
                        }
                    },
                    scene = {
                        coords = vector3(1649.9447021484, 4886.0, 41.1),
                        rotation = vector3(0.0, 0.0, 129.0),
                    }
                },
                {
                    coords = vector3(1648.6596679688, 4886.4204101562, 42.1),
                    requiredItems = {
            { item = 'WEAPON_CROWBAR', label = 'Brekkjern', amount = 1, remove = false },
                    },
                    rewards = {
                        -- money = { type = 'bank', min = 0, max = 5000 },
                        items = {
                            { item = 'golden_ring', label = 'Golden Ring', min = 1, max = 4 },
                            { item = 'silver_ring', label = 'Silver Ring', min = 1, max = 4 },
                        }
                    },
                    scene = {
                        coords = vector3(1648.6596679688, 4886.0, 41.1),
                        rotation = vector3(0.0, 0.0, 129.0),
                    }
                },
                {
                    coords = vector3(1645.7513427734, 4883.8974609375, 42.1),
                    requiredItems = {
            { item = 'WEAPON_CROWBAR', label = 'Brekkjern', amount = 1, remove = false },
                    },
                    rewards = {
                        -- money = { type = 'bank', min = 0, max = 5000 },
                        items = {
                            { item = 'silver_watch', label = 'Silver Watch', min = 1, max = 4 },
                            { item = 'diamond_watch', label = 'Diamond Watch', min = 1, max = 2 },
                        }
                    },
                    scene = {
                        coords = vector3(1645.7513427734, 4883.8974609375, 41.1),
                        rotation = vector3(0.0, 0.0, 36.0),
                    }
                },
                {
                    coords = vector3(1646.3526611328, 4879.6577148438, 42.1),
                    requiredItems = {
            { item = 'WEAPON_CROWBAR', label = 'Brekkjern', amount = 1, remove = false },
                    },
                    rewards = {
                        -- money = { type = 'bank', min = 0, max = 5000 },
                        items = {
                            { item = 'silver_ring', label = 'Silver Ring', min = 1, max = 4 },
                            { item = 'silver_watch', label = 'Silver Watch', min = 1, max = 4 },
                        }
                    },
                    scene = {
                        coords = vector3(1646.96, 4879.6577148438, 42.1),
                        rotation = vector3(0.0, 0.0, 36.0),
                    }
                },
            },
    
            lockers = {
                {
                    coords = vector3(1648.6381835938, 4874.7080078125, 41.630123138428),
                    rotation = vector3(0.0, 0.0, -140.0),
                    requiredItems = {
                        { item = 'drill', label = 'Drill', amount = 1, remove = false },
                    },
                    rewards = {
                        money = { type = 'bank', min = 2500, max = 10000 },
                        items = {
                            -- { item = 'silver_watch', label = 'Silver Watch', min = 1, max = 4 },
                            -- { item = 'diamond_watch', label = 'Diamond Watch', min = 1, max = 2 },
                        }
                    }
                },
            },
        },
        -- Loot is mostly setupped within the doors below, so it spawns when a door has been opened, in order to prevent hackers from exploiting.
        doors = {
            entrance = {
                action = 'c4',
                requiredItems = {
                    { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
                },
                scene = { -- Scene settings are required for c4
                    coords = vector3(1653.83, 4883.62, 42.16),
                    rotation = vector3(0.0, 0.0, 38.0),
                }
            },
            insideLeft = {
                action = 'thermite',
                requiredItems = {
                    { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = true },
                },
                scene = { -- Scene settings are required for thermite
                    coords = vector3(1647.58, 4877.81, 42.16),
                    rotation = vector3(0.0, 0.0, -20.0),
                },
                displays = {
                    {
                        glassCoords = vector3(1652.9228515625, 4878.9750976562, 41.050109863281), -- Coords for the glass
                        glassHeading = 310.0,                             -- Heading for the glass
                        valuables = {                                     -- It takes a random valuable out of this list, if you always want it to be 1, just remove the others
                            {
                                model = 'h4_prop_h4_necklace_01a',
                                heading = 282.83,
                                displayRotation = vector3(1652.33, 4878.88, 42.16),
                                rewards = {
                                    items = {
                                        { item = 'diamond_necklace', label = 'Diamond Necklace', min = 1, max = 1 },
                                    }
                                },
                            },
                        },
                        requiredItems = {
                            { item = 'glass_cutter', label = 'Glass Cutter', amount = 1, remove = false },
                        },
                    },
                },
            },
    
        },
        vaults = {},
        laserZones = { -- Uses mka_lasers
            -- {
            --     deactivate = vector3(1645.24, 4867.65, 42.03),
            --     lasers = { -- Only change these lasers if you have experience setting it up with mka_lasers
            --         {
            --             {vector3(1647.7, 4878.49, 42.16), vector3(1652.58, 4879.67, 42.16), vector3(1650.59, 4885.28, 42.16), vector3(1646.24, 4885.75, 42.16), vector3(1646.41, 4881.88, 42.16)},
            --             {vector3(1649.02, 4880.23, 42.16), vector3(1652.02, 4882.85, 42.16), vector3(1647.67, 4883.49, 42.16)},
            --             {travelTimeBetweenTargets = {1.0, 1.0}, waitTimeAtTargets = {0.0, 0.0}, name = "laser1"}
            --         },
            --         {
            --             {vector3(-447.167, -73.106, 43.862), vector3(-454.934, -63.621, 43.862), vector3(-458.176, -66.156, 43.862), vector3(-454.939, -63.616, 43.862), vector3(-447.165, -73.116, 43.862)},
            --             {vector3(-446.979, -73.312, 40.289), vector3(-455.159, -63.62, 40.289), vector3(-458.398, -66.51, 40.288), vector3(-455.175, -63.623, 40.289), vector3(-446.954, -73.312, 40.289)},
            --             {travelTimeBetweenTargets = {1.0, 1.0}, waitTimeAtTargets = {0.0, 0.0}, name = "laser2"}
            --         },
            --     }
            -- },
        },
        cameras = { -- Viewable cameras when the robbery is started
            enabled = false,
            open = {
                everyone = false, -- If true, everyone can view the cameras, otherwise only the jobs below
                jobs = { 'police', },
                coords = vector3(-461.908, -66.894, 44.783),
                rotation = vector3(0.0, 0.0, -149.0),
            },
            cams = {
                { x = -444.57061767578, y = -72.81893157959, z = 44.053528594971, r = { x = -35.0, y = 0.0, z = 74.939277648926 } },
                { x = -454.48120117188, y = -80.914535522461, z = 44.252041625977, r = { x = -35.0, y = -0.0, z = -2.2258901596069 } },
                { x = -463.28787231445, y = -69.816940307617, z = 44.314839172363, r = { x = -35.0, y = -0.0, z = -96.674835205078 } },
                { x = -453.95159912109, y = -62.196212768555, z = 44.259762573242, r = { x = -35.0, y = -0.0, z = 177.77383422852 } },
                { x = -449.78897094727, y = -56.765819549561, z = 44.262818145752, r = { x = -35.0, y = -0.0, z = 158.36546325684 } },
                { x = -445.90460205078, y = -61.849758148193, z = 44.026947784424, r = { x = -35.0, y = -0.0, z = 156.47560119629 } },
                { x = -443.92803955078, y = -70.473945617676, z = 43.555531311035, r = { x = -35.0, y = -0.0, z = -19.194046020508 } },
            }
        },
    }
}