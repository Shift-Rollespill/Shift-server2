--[[
    THIS CONFIG FILE IS PURELY FOR THE FM MAP CONFIGURATION
    Are you using any different map? Make sure to edit the other config.
--]]

Config.Robberies.FMMAP = {
    start = {
        door = {
            model = 356916122,
            coords = vector3(-630.505798, -238.302765, 38.206398),
        },
        requiredItems = { -- Required items to start the robbery, when remove = true, the item(s) will be removed when the robbery starts
            { item = 'WEAPON_ASSAULTRIFLE', label = 'Assault Rifle', amount = 1, remove = false },
            { item = 'WEAPON_SWITCHBLADE', label = 'Switchblade', amount = 1, remove = false },
            { item = 'drill', label = 'Drill', amount = 1, remove = false },
            { item = 'c4_bomb',       label = 'C4 Bomb', amount = 2, remove = false },
            { item = 'thermite_bomb',       label = 'Thermite Bomb', amount = 2, remove = false },
            { item = 'glass_cutter',       label = 'Glass Cutter', amount = 1, remove = false },
        },
    },
    -- Loot under here is started when the robbery is started, we recommend putting the loot in the doors below, to prevent hackers to exploit.
    -- Unless there is no specific door for the loot, the loot will be set in here
    startLoot = {
        smashes = {
            {
                coords = vector3(-632.436, -229.983, 38.222),
                model = 'fm_jewelry_glass_base_02a',
                requiredItems = {
                    { item = 'WEAPON_ASSAULTRIFLE', label = 'Assault Rifle', amount = 1, remove = false },
                },
                rewards = {
                    -- money = { type = 'bank', min = 0, max = 5000 },
                    items = {
                        { item = 'diamond_ring', label = 'Diamond Ring', min = 1, max = 2 },
                        { item = 'diamond_watch', label = 'Diamond Watch', min = 1, max = 2 },
                    }
                },
                scene = {
                    coords = vector3(-632.1838, -230.6032, 37.0569),
                    rotation = vector3(0.0, 0.0, 35.0),
                }
            },
            {
                coords = vector3(-624.502, -240.991, 38.222),
                requiredItems = {
                    { item = 'WEAPON_ASSAULTRIFLE', label = 'Assault Rifle', amount = 1, remove = false },
                },
                rewards = {
                    -- money = { type = 'bank', min = 0, max = 5000 },
                    items = {
                        { item = 'golden_ring', label = 'Golden Ring', min = 1, max = 4 },
                    }
                },
                scene = {
                    coords = vector3(-625.0944, -240.0298, 37.0569),
                    rotation = vector3(0.0, 0.0, -140.0),
                }
            },
            {
                coords = vector3(-626.668, -232.601, 38.219),
                requiredItems = {
                    { item = 'WEAPON_ASSAULTRIFLE', label = 'Assault Rifle', amount = 1, remove = false },
                },
                rewards = {
                    -- money = { type = 'bank', min = 0, max = 5000 },
                    items = {
                        { item = 'silver_ring', label = 'Silver Ring', min = 1, max = 4 },
                        { item = 'silver_watch', label = 'Silver Watch', min = 1, max = 4 },
                    }
                },
            },
            {
                coords = vector3(-625.247, -234.522, 38.219),
                requiredItems = {
                    { item = 'WEAPON_ASSAULTRIFLE', label = 'Assault Rifle', amount = 1, remove = false },
                },
                rewards = {
                    -- money = { type = 'bank', min = 0, max = 5000 },
                    items = {
                        { item = 'golden_ring', label = 'Golden Ring', min = 1, max = 4 },
                        { item = 'silver_ring', label = 'Silver Ring', min = 1, max = 4 },
                        { item = 'diamond_ring', label = 'Diamond Ring', min = 1, max = 2 },
                    }
                },
            },
            {
                coords = vector3(-623.172, -229.99, 38.219),
                requiredItems = {
                    { item = 'WEAPON_ASSAULTRIFLE', label = 'Assault Rifle', amount = 1, remove = false },
                },
                rewards = {
                    -- money = { type = 'bank', min = 0, max = 5000 },
                    items = {
                        { item = 'silver_watch', label = 'Silver Watch', min = 1, max = 4 },
                        { item = 'diamond_watch', label = 'Diamond Watch', min = 1, max = 2 },
                    }
                },
            },
            {
                coords = vector3(-621.682, -231.936, 38.219),
                requiredItems = {
                    { item = 'WEAPON_ASSAULTRIFLE', label = 'Assault Rifle', amount = 1, remove = false },
                },
                rewards = {
                    -- money = { type = 'bank', min = 0, max = 5000 },
                    items = {
                        { item = 'diamond_ring', label = 'Diamond Ring', min = 1, max = 2 },
                        { item = 'diamond_watch', label = 'Diamond Watch', min = 1, max = 2 },
                    }
                },
            },
            {
                coords = vector3(-627.46, -230.124, 38.342),
                requiredItems = {
                    { item = 'WEAPON_ASSAULTRIFLE', label = 'Assault Rifle', amount = 1, remove = false },
                },
                rewards = {
                    -- money = { type = 'bank', min = 0, max = 5000 },
                    items = {
                        { item = 'silver_ring', label = 'Silver Ring', min = 1, max = 4 },
                        { item = 'silver_watch', label = 'Silver Watch', min = 1, max = 4 },
                    }
                },
                scene = {
                    coords = vector3(-626.9730, -231.1029, 37.0569),
                    rotation = vector3(0.0, 0.0, 36.0),
                }
            },
            {
                coords = vector3(-624.958, -228.207, 38.342),
                requiredItems = {
                    { item = 'WEAPON_ASSAULTRIFLE', label = 'Assault Rifle', amount = 1, remove = false },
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
                    coords = vector3(-624.3731, -229.3601, 37.0569),
                    rotation = vector3(0.0, 0.0, 36.0),
                }
            },
            {
                coords = vector3(-620.661, -228.051, 38.342),
                requiredItems = {
                    { item = 'WEAPON_ASSAULTRIFLE', label = 'Assault Rifle', amount = 1, remove = false },
                },
                rewards = {
                    -- money = { type = 'bank', min = 0, max = 5000 },
                    items = {
                        { item = 'golden_ring', label = 'Golden Ring', min = 1, max = 4 },
                        { item = 'silver_ring', label = 'Silver Ring', min = 1, max = 4 },
                    }
                },
                scene = {
                    coords = vector3(-621.5761, -228.5808, 37.0569),
                    rotation = vector3(0.0, 0.0, -57.0),
                }
            },
            {
                coords = vector3(-619.104, -230.325, 38.342),
                requiredItems = {
                    { item = 'WEAPON_ASSAULTRIFLE', label = 'Assault Rifle', amount = 1, remove = false },
                },
                rewards = {
                    -- money = { type = 'bank', min = 0, max = 5000 },
                    items = {
                        { item = 'silver_ring', label = 'Silver Ring', min = 1, max = 4 },
                        { item = 'diamond_ring', label = 'Diamond Ring', min = 1, max = 2 },
                        { item = 'silver_watch', label = 'Silver Watch', min = 1, max = 4 },
                        { item = 'diamond_watch', label = 'Diamond Watch', min = 1, max = 2 },
                    }
                },
                scene = {
                    coords = vector3(-619.7913, -230.8568, 37.0569),
                    rotation = vector3(0.0, 0.0, -57.0),
                }
            },
            {
                coords = vector3(-620.685, -234.372, 38.342),
                requiredItems = {
                    { item = 'WEAPON_ASSAULTRIFLE', label = 'Assault Rifle', amount = 1, remove = false },
                },
                rewards = {
                    -- money = { type = 'bank', min = 0, max = 5000 },
                    items = {
                        { item = 'golden_ring', label = 'Golden Ring', min = 1, max = 4 },
                        { item = 'silver_ring', label = 'Silver Ring', min = 1, max = 4 },
                    }
                },
                scene = {
                    coords = vector3(-620.9624, -233.7430, 37.0569),
                    rotation = vector3(0.0, 0.0, -149.0),
                }
            },
            {
                coords = vector3(-623.186, -236.212, 38.342),
                requiredItems = {
                    { item = 'WEAPON_ASSAULTRIFLE', label = 'Assault Rifle', amount = 1, remove = false },
                },
                rewards = {
                    -- money = { type = 'bank', min = 0, max = 5000 },
                    items = {
                        { item = 'silver_watch', label = 'Silver Watch', min = 1, max = 4 },
                        { item = 'diamond_watch', label = 'Diamond Watch', min = 1, max = 2 },
                    }
                },
                scene = {
                    coords = vector3(-623.5727, -235.5025, 37.0569),
                    rotation = vector3(0.0, 0.0, -149.0),
                }
            },
        },
        lockers = {
            {
                coords = vector3(-619.539, -228.947, 38.157),
                rotation = vector3(0.0, 0.0, 127.0),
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
                coords = vector3(-621.262, -235.252, 38.157),
                rotation = vector3(0.0, 0.0, 35.0),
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
                coords = vector3(-626.177, -228.649, 38.157),
                rotation = vector3(0.0, 0.0, -152.0),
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
                coords = vector3(-631.1906, -237.6438, 38.0814),
                rotation = vector3(0.0, 0.0, -56.0),
            }
        },
        officeOne = {
            action = 'thermite',
            requiredItems = {
                { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = true },
            },
            scene = { -- Scene settings are required for thermite
                coords = vector3(-615.3592, -234.9077, 38.0569),
                rotation = vector3(0.0, 0.0, -146.0),
            },
            displays = {
                {
                    glassCoords = vector3(-617.7330, -243.0558, 37.0569), -- Coords for the glass
                    glassHeading = 220.0,                             -- Heading for the glass
                    valuables = {                                     -- It takes a random valuable out of this list, if you always want it to be 1, just remove the others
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
                        {
                            model = 'h4_prop_h4_diamond_01a',
                            heading = -53.06,                             -- Heading for the valuable
                            displayRotation = vector3(360.0, 0.0, 70.0),  -- Rotation for the display
                            rewards = {
                                items = {
                                    { item = 'ruby_diamond', label = 'Ruby Diamond', min = 1, max = 1 },
                                }
                            },
                        },
                    },
                    requiredItems = {
                        { item = 'glass_cutter', label = 'Glass Cutter', amount = 1, remove = false },
                    },
                },
            },
            paintings = {
                {
                    model = 'h4_prop_h4_painting_01e',
                    coords = vector3(-614.968, -241.841, 38.308),
                    heading = 216.0,
                    requiredItems = {
                        { item = 'WEAPON_SWITCHBLADE', label = 'Switchblade', amount = 1, remove = false },
                    },
                    rewards = {
                        items = {
                            { item = 'van_gogh', label = 'Van Gogh', min = 1, max = 1 },
                        }
                    },
                    scene = { -- Scene settings are required for stealing paintings
                        coords = vector3(-615.2812, -241.5363, 38.1569)

                    }
                },
            },
        },
        officeTwo = {
            action = 'thermite',
            requiredItems = {
                { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = true },
            },
            scene = { -- Scene settings are required for thermite
                coords = vector3(-616.1324, -237.0170, 38.0569),
                rotation = vector3(0.0, 0.0, 124.0),
            }
        },
    },
    laserZones = { -- Uses mka_lasers
        {
            deactivate = vector3(-615.74, -235.462, 38.473),
            lasers = { -- Only change these lasers if you have experience setting it up with mka_lasers
                {
                    {vector3(-626.267, -241.235, 40.497), vector3(-628.515, -238.033, 40.497), vector3(-628.356, -237.004, 40.497), vector3(-627.881, -236.432, 40.497), vector3(-629.263, -234.58, 40.497), vector3(-630.32, -234.941, 40.497), vector3(-633.377, -231.103, 40.497), vector3(-630.586, -228.859, 40.497), vector3(-629.663, -229.48, 40.497), vector3(-625.178, -226.582, 40.497), vector3(-624.955, -226.032, 40.497), vector3(-625.323, -225.159, 40.497), vector3(-622.834, -222.965, 40.497), vector3(-622.154, -223.028, 40.497), vector3(-619.912, -225.954, 40.497), vector3(-619.999, -226.727, 40.497), vector3(-620.577, -227.421, 40.497), vector3(-618.724, -230.23, 40.497), vector3(-617.414, -230.018, 40.497), vector3(-614.732, -233.418, 40.497), vector3(-617.338, -235.643, 40.497), vector3(-618.208, -235.298, 40.497), vector3(-618.711, -234.912, 40.497), vector3(-622.97, -237.869, 40.497), vector3(-623.125, -238.367, 40.497), vector3(-622.862, -239.281, 40.497), vector3(-625.169, -241.384, 40.497), vector3(-626.269, -241.186, 40.497)},
                    {vector3(-626.366, -241.047, 37.057), vector3(-628.499, -238.088, 37.057), vector3(-628.316, -236.954, 37.057), vector3(-627.742, -236.172, 37.057), vector3(-629.136, -234.321, 37.057), vector3(-630.231, -234.77, 37.057), vector3(-631.754, -231.574, 37.617), vector3(-630.098, -229.704, 38.342), vector3(-629.243, -230.353, 38.342), vector3(-624.337, -227.678, 38.342), vector3(-624.247, -226.537, 38.342), vector3(-625.207, -224.839, 37.057), vector3(-622.904, -223.224, 37.057), vector3(-622.122, -223.543, 37.073), vector3(-620.083, -225.988, 37.057), vector3(-620.255, -226.648, 37.057), vector3(-621.068, -227.758, 38.295), vector3(-619.043, -230.529, 38.227), vector3(-616.999, -230.151, 37.057), vector3(-614.945, -233.247, 37.057), vector3(-617.198, -235.644, 37.057), vector3(-618.597, -234.373, 38.342), vector3(-618.961, -234.103, 38.342), vector3(-623.66, -237.023, 38.342), vector3(-624.038, -237.775, 38.342), vector3(-623.609, -238.845, 38.331), vector3(-625.397, -240.866, 37.057), vector3(-626.289, -241.146, 37.057)},
                    {travelTimeBetweenTargets = {1.0, 1.0}, waitTimeAtTargets = {0.0, 0.0}, name = "laser1"}
                },
                {
                    {vector3(-625.8, -234.68, 40.497), vector3(-626.958, -233.171, 40.497), vector3(-622.732, -229.866, 40.497), vector3(-621.411, -231.693, 40.497), vector3(-625.737, -234.657, 40.497)},
                    {vector3(-625.517, -235.189, 37.057), vector3(-627.52, -232.472, 37.057), vector3(-622.878, -229.111, 37.057), vector3(-620.823, -232.1, 37.057), vector3(-625.503, -235.229, 37.057)},
                    {travelTimeBetweenTargets = {1.0, 1.0}, waitTimeAtTargets = {0.0, 0.0}, name = "laser2"}
                }
            }
        },
    },
    cameras = { -- Viewable cameras when the robbery is started
        enabled = true,
        open = {
            everyone = false, -- If true, everyone can view the cameras, otherwise only the jobs below
            jobs = { 'police', },
            coords = vector3(-624.8384, -242.7618, 55.9574),
            rotation = vector3(0.0, 0.0, -59.0),
        },
        cams = {
            { x = -622.22369384766, y = -222.6831817627, z = 40.684868621826, r = { x = -35.0, y = -0.0, z = 168.37014770508 } },
            { x = -614.35748291016, y = -233.28176879883, z = 40.645561981201, r = { x = -35.0, y = 0.0, z = 84.472595214844 } },
            { x = -626.06066894531, y = -242.26817321777, z = 40.780136871338, r = { x = -35.0, y = -0.0, z = -13.676838874817 } },
            { x = -633.68115234375, y = -231.52180480957, z = 40.58199005127, r = { x = -35.0, y = -0.0, z = -98.598213195801 } },
            { x = -618.15319824219, y = -242.64122009277, z = 40.729542541504, r = { x = -35.0, y = -0.0, z = -16.118221282959 } },
            { x = -612.08770751953, y = -236.21022033691, z = 40.576718139648, r = { x = -35.0, y = -0.0, z = 92.897705078125 } },
        }
    }
}