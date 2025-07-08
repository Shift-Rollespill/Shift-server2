 --[[
     THIS CONFIG FILE IS PURELY FOR THE K4MB1 MAP CONFIGURATION
     Are you using any different map? Make sure to edit the other config.
 ]]

 Config.Robberies.K4MB1 = {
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
      --Loot under here is started when the robbery is started, we recommend putting the loot in the doors below, to prevent hackers to exploit.
      --Unless there is no specific door for the loot, the loot will be set in here
     startLoot = {
         smashes = {
             {
                 coords = vector3(1648.7893066406, 4882.515625, 42.1),
                 requiredItems = {
         { item = 'WEAPON_CROWBAR', label = 'Brekkjern', amount = 1, remove = false },
                 },
                 rewards = {
                      money = { type = 'bank', min = 0, max = 5000 },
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
                      money = { type = 'bank', min = 0, max = 5000 },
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
                      money = { type = 'bank', min = 0, max = 5000 },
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
                      money = { type = 'bank', min = 0, max = 5000 },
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
                      money = { type = 'bank', min = 0, max = 5000 },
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
                      money = { type = 'bank', min = 0, max = 5000 },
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
                      money = { type = 'bank', min = 0, max = 5000 },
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
                      money = { type = 'bank', min = 0, max = 5000 },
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
                          { item = 'silver_watch', label = 'Silver Watch', min = 1, max = 4 },
                          { item = 'diamond_watch', label = 'Diamond Watch', min = 1, max = 2 },
                     }
                 }
             },
         },
     },
      --Loot is mostly setupped within the doors below, so it spawns when a door has been opened, in order to prevent hackers from exploiting.
     doors = {
         entrance = {
             action = 'c4',
             requiredItems = {
                 { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
             },
             scene = {  --Scene settings are required for c4
                 coords = vector3(1653.83, 4883.62, 42.16),
                 rotation = vector3(0.0, 0.0, 38.0),
             }
         },
         insideLeft = {
             action = 'thermite',
             requiredItems = {
                 { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = true },
             },
             scene = {  --Scene settings are required for thermite
                 coords = vector3(1647.58, 4877.81, 42.16),
                 rotation = vector3(0.0, 0.0, -20.0),
             },
             displays = {
                 {
                     glassCoords = vector3(1652.9228515625, 4878.9750976562, 41.050109863281), -- Coords for the glass
                     glassHeading = 310.0,                              --Heading for the glass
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
     vaults = {
        vaultDoor = {
            action = 'usb',
            requiredItems = {
                { item = 'usb_stick', label = 'USB Stick', amount = 1, remove = false },
            },
            safes = {
                {
                    coords = vector3(-442.1389, -69.4040, 40.2904),
                    heading = 218.7551,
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
    },
    laserZones = { -- Uses mka_lasers
        {
            deactivate = vector3(-450.121, -57.776, 41.184),
            lasers = { -- Only change these lasers if you have experience setting it up with mka_lasers
                {
                    {vector3(-453.44, -78.225, 43.862), vector3(-461.223, -68.696, 43.862), vector3(-458.176, -66.155, 43.862), vector3(-461.241, -68.706, 43.862), vector3(-453.435, -78.195, 43.862)},
                    {vector3(-453.45, -78.3, 40.289), vector3(-461.403, -68.683, 40.289), vector3(-458.293, -66.24, 40.288), vector3(-461.404, -68.658, 40.289), vector3(-453.43, -78.291, 40.289)},
                    {travelTimeBetweenTargets = {1.0, 1.0}, waitTimeAtTargets = {0.0, 0.0}, name = "laser1"}
                },
                {
                    {vector3(-447.167, -73.106, 43.862), vector3(-454.934, -63.621, 43.862), vector3(-458.176, -66.156, 43.862), vector3(-454.939, -63.616, 43.862), vector3(-447.165, -73.116, 43.862)},
                    {vector3(-446.979, -73.312, 40.289), vector3(-455.159, -63.62, 40.289), vector3(-458.398, -66.51, 40.288), vector3(-455.175, -63.623, 40.289), vector3(-446.954, -73.312, 40.289)},
                    {travelTimeBetweenTargets = {1.0, 1.0}, waitTimeAtTargets = {0.0, 0.0}, name = "laser2"}
                },
                {
                    {vector3(-453.614, -73.665, 44.036), vector3(-451.598, -72.047, 44.036), vector3(-449.641, -74.543, 44.036), vector3(-451.549, -76.13, 44.036), vector3(-453.596, -73.68, 44.036)},
                    {vector3(-454.192, -74.147, 40.285), vector3(-451.117, -71.75, 40.285), vector3(-449.012, -74.846, 40.287), vector3(-451.529, -76.507, 40.287), vector3(-454.192, -74.151, 40.285)},
                    {travelTimeBetweenTargets = {1.0, 1.0}, waitTimeAtTargets = {0.0, 0.0}, name = "laser3"}
                },
                {
                    {vector3(-457.347, -69.048, 44.036), vector3(-455.384, -67.421, 44.036), vector3(-453.358, -69.909, 44.036), vector3(-455.285, -71.483, 44.036), vector3(-457.35, -69.052, 44.036)},
                    {vector3(-457.68, -68.791, 40.287), vector3(-455.419, -67.217, 40.287), vector3(-453.156, -69.47, 40.285), vector3(-456.073, -71.732, 40.285), vector3(-457.677, -68.792, 40.287)},
                    {travelTimeBetweenTargets = {1.0, 1.0}, waitTimeAtTargets = {0.0, 0.0}, name = "laser4"}
                },
            }
        },
    },
    cameras = { -- Viewable cameras when the robbery is started
        enabled = true,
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
    }
}
