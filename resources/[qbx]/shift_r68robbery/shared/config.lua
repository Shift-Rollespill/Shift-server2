Config = Config or {}


--#### Minigame difficulties can be changed in client/functions_open.lua

Config.Robtype = "bomb" --- bomb/drilling

------ / Police Required To Start Robbery
Config.CopsNeeded = 0

Config.PoliceJobs =  {
    'police',
 }

Config.Target = "ox"  -- qtarget or ox (both supported since ox uses qtarget functions), feel free to edit targets in client/functions_open.lua
Config.inventory = "ox" --"ox"/"other"
Config.Lang = 'EN' --- Can be added more from shared/locales.lua
Config.Notifications = 'ox_lib' -- ox_lib or custom or add yours

 ---- Cooldown between robberies
 Config.cooldown = 86400 -- 3600 (seconds) = 60 minutes.
 Config.Bankclear = 55 --- minutes (plus - minus one minute for despawning), set this less than cooldown
 -- untill bank deletes trolleys, vitrines, locks doors and refreshes drill stuses

 ---### Money types ONLY 1 type  can be active at once ###----
 Config.dirty = true --- If turned to true, you will recieve only dirty money, without bombs.
 Config.clean = false --- If turned to true you will recieve only clean money, without bombs.

 --#########OX/QS/QB/OTHER####################################
 Config.Blackmoneytoitem = true --- if set to to false it triggers event (xPlayer.Functions.AddMoney("black_money", reward))
 -- if true  then: (xPlayer.Functions.AddItem(Config.Moneyitem, reward))
 Config.Marked = false -- set this to true only when using 'markedbills'
 Config.Moneyitem = "black_money" --- example item to give, can be changed
 --############################################################
  

 ---## Webhook info
Config.URL = "https://discord.com/api/webhooks/1452638159845462168/y1cGvMOReTAPOohrW6HNEykL-CWFz365ezIGW-MdzBRCc5e8XRdlUbm2B5OX9_0Moy_B"

 --- Trolley Configuration
Config.MinTrolleys = 6 -- Minimum amount of trolleys (Suggesting not to change as some trollies spawn in garage also for extra rewards)
Config.MaxTrolleys = 6 -- Maxiumum amount of trolleys (Suggesting not to change as some trollies spawn in garage also for extra rewards)
Config.GoldChance = 30 -- Procent that it will spawn trolley with gold on it
Config.Trollymin = 13000 --- Minimum amount of cash from Trolley
Config.Trollymax = 20000 --- Maximum amount of cash from Trolley

 --- Gold trolley reward configuration ------------
Config.GoldTrolley = { --- Gold trolleys
[1] = {
    ['item'] = 'gold_bar',
    ['amount'] = {
        ['min'] = 10,
        ['max'] = 30
    },
},
}
 ------ / robbery progressbars
Config.durationenablepanel = 9000 --- Progressbar time to Enable Panels 
Config.durationauthorising = 15000 -- Progressbar time to authorise the request
Config.durationhacking = 18000 -- Progressbar time to open vault door
Config.durationcode = 18500 --- Code Entering duration
Config.DrillVault = 25000 --- Time of drilling extended vault door

--- ## Remove drill on failed drill minigame
Config.removedrill = false
Config.removecutter = false --- if plasmacutter should be removed after vitrine cutting

Config.BoxRewards = { --- Safe deposit boxes, more items can be added
[1] = {
    ['item'] = 'watch',
    ['amount'] = {
        ['min'] = 2,
        ['max'] = 7
    },
},
[2] = {
    ['item'] = 'rolex',
    ['amount'] = {
        ['min'] = 1,
        ['max'] = 7
    },
},
[3] = {
    ['item'] = 'gold_ring',
    ['amount'] = {
        ['min'] = 2,
        ['max'] = 7
    },
},
[4] = {
    ['item'] = 'ring',
    ['amount'] = {
        ['min'] = 2,
        ['max'] = 7
    },
},
}

---## PCS ## --- 
Config.PCS = {
    [1] = {
        ['coords'] = vector3(978.56, 2646.97, 38.72),
        ['size'] = vector2(1.25, 0.7),
        ['heading'] = 0,
        ["minZ"] = 36.0,
        ["maxZ"] = 38.0,
        ['isHacked'] = false,
        ['isBusy'] = false,
    }, 
}

--- Creating panels for fingerprint scanners (do not change)
Config.Panels = {
   [1] = { -- Panel main floor security section
        ['coords'] = vector4(979.85, 2654.62, 39.72, 0.0),
        ["PropPos"] = vector3(979.836, 2654.660, 39.890),
        ["size"] = vector2(0.25, 0.11),
        ["minZ"] = 39.0,
        ["maxZ"] = 39.8,
        ["PropModel"] = 'ch_prop_fingerprint_scanner_01d',
        ["Heading"] = 89.46,
        ['isOpened'] = false,
        ['isBusy'] = false,
    }, 
    [2] = {-- Panel main floor security section
        ['coords'] = vector4(974.9, 2650.44, 39.73, 90.0),
        ["PropPos"] = vector3(974.909, 2650.416, 39.890),
        ["size"] = vector2(0.25, 0.11),
        ["minZ"] = 39.0,
        ["maxZ"] = 39.8,
        ["PropModel"] = 'ch_prop_fingerprint_scanner_01d',
        ["Heading"] = -179.949,
        ['isOpened'] = false,
        ['isBusy'] = false,
    }, 
    [3] = { -- Panel main floor security section
        ['coords'] = vector4(997.11, 2647.75, 39.72, 90.0),
        ["PropPos"] = vector3(997.115, 2647.727, 39.890),
        ["size"] = vector2(0.25, 0.11),
        ["minZ"] = 39.0,
        ["maxZ"] = 39.8,
        ["PropModel"] = 'ch_prop_fingerprint_scanner_01d',
        ["Heading"] = 180.0,
        ['isOpened'] = false,
        ['isBusy'] = false,
    }, 
}


----- Drilling targets --------
Config.Targets = {
    [1] = {
        ['coords'] = vector3(965.6, 2644.37, 38.72),
        ['size'] = vector2(0.25, 4.0),
        ['heading'] = 0,
        ["minZ"] = 38.0,
        ["maxZ"] = 40.0,
        ['vaultpos'] = vector3(965.6357, 2644.6667, 39.7185),
        ['vaultRot'] = vector3(0.0, 0.0, 177.5527),
        ['isOpened'] = false,
        ['isBusy'] = false,
        bank = 1
    }, 
    [2] = {
        ['coords'] = vector3(963.04, 2645.77, 38.72),
        ['size'] = vector2(2.1, 0.2),
        ['heading'] = 0,
        ["minZ"] = 38.0,
        ["maxZ"] = 40.0,
        ['vaultpos'] = vector3(963.3096, 2645.7319, 39.7185),
        ['vaultRot'] = vector3(0.0, 0.0, 88.0327),
        ['isOpened'] = false,
        ['isBusy'] = false,
        bank = 1
    },
    [3] = {
        ['coords'] = vector3(961.29, 2650.42, 38.72),
        ['size'] = vector2(0.25, 4.4),
        ['heading'] = 90,
        ["minZ"] = 38.0,
        ["maxZ"] = 40.0,
        ['vaultpos'] = vector3(961.4952, 2650.4282, 39.7185),
        ['vaultRot'] = vector3(0.0, 0.0, 86.0288),
        ['isOpened'] = false,
        ['isBusy'] = false,
        bank = 1
    },
    [4] = {
        ['coords'] = vector3(967.41, 2650.39, 38.72),
        ['size'] = vector2(0.25, 4.4),
        ['heading'] = 90,
        ["minZ"] = 38.0,
        ["maxZ"] = 40.0,
        ['vaultpos'] = vector3(967.2163, 2650.4441, 39.7185),
        ['vaultRot'] = vector3(0.0, 0.0, 268.6850),
        ['isOpened'] = false,
        ['isBusy'] = false,
        bank = 1
    },
    [5] = {
        ['coords'] = vector3(961.62, 2656.65, 38.72),
        ['size'] = vector2(0.25, 4.4),
        ['heading'] = 90,
        ["minZ"] = 38.0,
        ["maxZ"] = 40.0,
        ['vaultpos'] = vector3(961.9868, 2656.6711, 39.7185),
        ['vaultRot'] = vector3(0.0, 0.0, 93.6168),
        ['isOpened'] = false,
        ['isBusy'] = false,
        bank = 1
    },
    [6] = {
        ['coords'] = vector3(967.05, 2656.53, 38.72),
        ['size'] = vector2(0.25, 4.4),
        ['heading'] = 90,
        ["minZ"] = 38.0,
        ["maxZ"] = 40.0,
        ['vaultpos'] = vector3(966.7550, 2656.6399, 39.7185),
        ['vaultRot'] = vector3(0.0, 0.0, 275.1216),
        ['isOpened'] = false,
        ['isBusy'] = false,
        bank = 1
    }, 
}

Drillanims = {
    ['anims'] = {
        {'intro', 'bag_intro', 'intro_drill_bit'},
        {'drill_straight_start', 'bag_drill_straight_start', 'drill_straight_start_drill_bit'},
        {'drill_straight_end_idle', 'bag_drill_straight_idle', 'drill_straight_idle_drill_bit'},
        {'drill_straight_fail', 'bag_drill_straight_fail', 'drill_straight_fail_drill_bit'},
        {'drill_straight_end', 'bag_drill_straight_end', 'drill_straight_end_drill_bit'},
        {'exit', 'bag_exit', 'exit_drill_bit'},
    },
    ['scenes'] = {}
}

VitrineAnims = {
    ['items'] = {
        'hei_p_m_bag_var22_arm_s',
        'h4_prop_h4_cutter_01a',
    },
    ['anims'] = {
        {'enter', 'enter_bag', 'enter_cutter', 'enter_glass_display'},
        {'idle', 'idle_bag', 'idle_cutter', 'idle_glass_display'},
        {'cutting_loop', 'cutting_loop_bag', 'cutting_loop_cutter', 'cutting_loop_glass_display'},
        {'overheat_react_01', 'overheat_react_01_bag', 'overheat_react_01_cutter', 'overheat_react_01_glass_display'},
        {'success', 'success_bag', 'success_cutter', 'success_glass_display_cut'},
    },
    ['scenes'] = {},
    ['sceneitems'] = {},
}

Config.ThermiteLocations = {
    [1] = {
        ['coords'] = vector3(964.68, 2646.88, 39.72),
        ['size'] = vector2(0.08, 1.45),
        ['heading'] = 0,
        ["minZ"] = 39.0,
        ["maxZ"] = 39.8,
        ['isPlaced'] = false,
        ['isBusy'] = false,
    }, 
    [2] = {
        ['coords'] = vector3(964.37, 2653.73, 39.72),
        ['size'] = vector2(0.05, 1.45),
        ['heading'] = 0,
        ["minZ"] = 39.0,
        ["maxZ"] = 39.8,
        ['isPlaced'] = false,
        ['isBusy'] = false,
    }, 
}
--- Thermal charge planting
Config.Pacificthermite = {
    Planting = {
        ['items'] = {
            'hei_p_m_bag_var22_arm_s'
        },
        ['anims'] = {
            {'thermal_charge', 'bag_thermal_charge'}
        },
        ['scenecoords'] = {
        [1] = {
            scene = {pos = vector3(965.189, 2646.908, 40.083), 
            rot = vector3(0.0, 0.000, 0.000), 
            ptfx = vector3(965.189, 2647.908, 40.083)},
         },
         [2] = {
            scene = {pos = vector3(963.838, 2653.729, 39.916), 
            rot = vector3(0.0, 0.000, 0.000), 
            ptfx = vector3(963.838, 2654.729, 39.916)},
        },
    },
        ['scenes'] = {},
        ['sceneitems'] = {}
    },
    }

----
Config.Safesetup = {
    trollys = {
        Trolly1 = { vector3(961.932, 2652.897, 39.191), Trolly1heading = -153.239},
        Trolly2 = { vector3(963.278, 2650.308, 39.191), Trolly2heading = 90.868 },
        Trolly3 = { vector3(962.308, 2654.555, 39.191), Trolly3heading = -63.072},
        Trolly4 = { vector3(966.365, 2654.522, 39.191), Trolly4heading = 53.412 },
        Trolly5 = { vector3(1005.809, 2647.963, 39.191), Trolly5heading = -169.126 },
        Trolly6 = { vector3(1009.223, 2647.900, 39.191), Trolly6heading = 143.036 },
    },
    Vitrine = {
    displayPos = vector3(964.394, 2656.730, 38.585),
    displayHeading = 0,
    rewardPos = vector3(964.394, 2656.730, 39.605),
    rewardRot = vector3(360.0, 0.0, 90.0),
    rewards = {
        {
            object = {model = 'h4_prop_h4_diamond_01a', rot = -53.06},
            vitrineobject = {model = 'h4_prop_h4_diamond_disp_01a', rot = vector3(360.0, 0.0, 70.0)},
            reward = 'pinkdiamond',
        },
        {
            object = {model = 'h4_prop_h4_art_pant_01a', rot = -53.06},
            vitrineobject = nil,
            reward = 'panther',
        },
        {
            object = {model = 'h4_prop_h4_necklace_01a', rot = 340.06},
            vitrineobject = {model = 'h4_prop_h4_neck_disp_01a', rot = vector3(360.0, 0.0, 340.0)},
            reward = 'pnecklace',
        },
        {
            object = {model = 'h4_prop_h4_t_bottle_02a', rot = 340.06},
            vitrineobject = nil,
            reward = 'pbottle',
        },
        {
            object = {model = 'vw_prop_vw_pogo_gold_01a', rot = 340.06},
            vitrineobject = nil,
            reward = 'pmonkey',
        },
    },      
  },
}

-- Guards
Config.EnableGuards = true -- Do you want Guards for Pacific Bank robbery?

Config.PedParameters = { -- Guard Settings
    Ped = "mp_s_m_armoured_01",             -- The Model of the Ped, you'd like to use.
    Health = 100,                        -- The health of guards
    Weapon = {"WEAPON_PISTOL"}, -- List of Weapons that the guards can have.
    MinArmor = 50,                       -- Minimum Amount of Armor the gurard 
    MaxArmor = 100,                      -- Maximum Amount of Armor the gurard
    Headshots = true,                    -- Headshots are critical?
    CombatAbility = 10,                 -- The combat ability of guards, 100 is highest
    Accuracy = 10,                       -- The accuracy of guard shots 100 is highest
    CombatRange = 1,                     -- The combat range of guards, 0 = short, 1 = medium, 2 = long
    CombatMovement = 1,                  -- The combat movement style of guards 0 = calm, 1 = normal, 2 = aggressive
}

Config.Guards = {
    {
        coords = { -- Coordinates for each Ped Spawn
            vector4(1010.0975, 2647.2087, 39.7185, 113.6984),
            vector4(1008.0077, 2647.5376, 39.7185, 145.5291),
            vector4(1004.8673, 2648.5317, 39.7185, 138.7653),
        }
    },
}


---Notifications
function Notifi(data)
    if Config.Notifications == 'ox_lib' then
        lib.defaultNotify({
            title = Config.title,
            description = data.text or data,
            duration = data.duration or 9000,
            icon = data.icon or 'car',
            iconColor = data.color or '#d46363'
        })
    elseif Config.Notifications == 'custom' then
    end
end

function NotifiServ(src, data)
    if Config.Notifications == 'ox_lib' then
        TriggerClientEvent('ox_lib:notify', src, {
            title = " " or Config.title,
            description = data.text or data,
            duration = 9000,
            icon = data.icon or "car",
            iconColor = data.color or '#d46363'
        })
    elseif Config.Notifications == 'esx' then
    end
end
