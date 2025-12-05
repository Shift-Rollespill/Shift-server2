Config = {}

Config = Config or {}

----------------------------------------------------------------------------------------------------
-- # BACKGROUND SECTION # --
----------------------------------------------------------------------------------------------------
-- Allows you to set the preferred background Color from a list of available options.
Config.Background = "background_blue"

-- Available Options --
-- background_blue
-- background_darkblue
-- background_darkerblue
-- background_darkgreen
-- background_green
-- background_other
-- background_pink
-- background_projectsloth
-- background_red
-- background_yellow

-- Allows you to change the opactiy of the Background
Config.Opacity = 100

----------------------------------------------------------------------------------------------------
-- # HEADER and OPTIONS SECTION # --
----------------------------------------------------------------------------------------------------

Config.Header = {
    -- LEFT MENU CONFIG
    ["TITLE"] = "SHIFT ROLLESPILL",
    ["SUBTITLE"] = "",

    ["MAP"] = "Map",
    ["GAME"] = "Exit Game",
    ["LEAVE"] = "Leave",
    ["QUIT"] = "Quit",
    ["INFO"] = "Information",
    ["STATS"] = "Statistics",
    ["SETTINGS"] = "Settings",
    ["GALLERY"] = "Gallery",
    ["KEYBIND"] = "FiveM Keybinds",
    ["EDITOR"] = "Rockstar Editor",

    -- RIGHT MENU CONFIG
    ["SERVER_NAME"] = "",
    ["SERVER_TEXT"] = "",
    ["SERVER_DISCORD"] = ""
}

--Allows you to Change the Colour ( Use this Website: https://rgbacolorpicker.com/ )
Config.RGBA = {
    LINE = { -- Line over the Options
        ["RED"] = 33,
        ["GREEN"] = 158,
        ["BLUE"] = 231,
        ["ALPHA"] = 1.000,
    },
    STYLE = { -- Pause Menu Options
        ["RED"] = 0,
        ["GREEN"] = 0,
        ["BLUE"] = 0,
        ["ALPHA"] = 186,
    },
    WAYPOINT = { -- Waypoint
        ["RED"] = 33,
        ["GREEN"] = 158,
        ["BLUE"] = 231,
        ["ALPHA"] = 1.000,
    },
}
Config.OneBagInInventory = true -- Allow only one bag in inventory?

Config.BackpackStorage = {
    slots = 8, -- Slots of backpack storage
    weight = 10000 -- Total weight for backpack
}

Strings = { -- Notification strings
    action_incomplete = 'Action Incomplete',
    one_backpack_only = 'You can only have 1x backpack!',
    backpack_in_backpack = 'You can\'t place a backpack within another!',

}

Config.CoreSettings = {
    Notify = {
        Type = 'ox', 
        --use 'ox' for ox_lib notify
    },
    Target = {
        Type = 'ox', 
        --use 'ox' for ox_target
    },    
    Inventory = { -- ox_inventory
        Type = 'ox',
        --use 'ox' for ox_inventory
    },
}
return {
    defaultKey = 'N',

    vehicleModes = { 
        [1] = 'B',
        [2] = 'A',
        [3] = 'A+',
        [4] = 'S',
        [5] = 'S+',
        [6] = 'X'
    },

    vehicleModifications = { 
        ['B'] = {
            turbo = false,
            engine = -1,
            suspension = -1,
            brakes = -1,
            transmission = -1,
            xenonHeadlights = true,
            xenonHeadlightsColor = 0,
        },
        ['A'] = {
            turbo = false,
            engine = 1,
            suspension = 1,
            brakes = 1,
            transmission = 1,
            xenonHeadlights = true,
            xenonHeadlightsColor = 2,
        },
        ['A+'] = {
            turbo = false,
            engine = 2,
            suspension = 2,
            brakes = 2,
            transmission = 2,
            xenonHeadlights = true,
            xenonHeadlightsColor = 1,
        },
        ['S'] = {
            turbo = true,
            engine = 3,
            suspension = 3,
            brakes = 3,
            transmission = 3,
            xenonHeadlights = true,
            xenonHeadlightsColor = 3,
        },
        ['S+'] = {
            turbo = true,
            engine = 4,
            suspension = 3,
            brakes = 3,
            transmission = 3,
            xenonHeadlights = true,
            xenonHeadlightsColor = 4,
        },
        ['X'] = {
            turbo = true,
            engine = 4,
            suspension = 3,
            brakes = 3,
            transmission = 4,
            xenonHeadlights = true,
            xenonHeadlightsColor = 8,
        }
    },

    vehicleConfig = {
        ['police'] = {
            ['B'] = {
                ['fMass'] = 1500.00,
                ['fInitialDragCoeff'] = 5.00,
                ['fInitialDriveForce'] = 0.30,
                ['fDriveInertia'] = 1.00,
                ['fClutchChangeRateScaleUpShift'] = 3.00,
                ['fClutchChangeRateScaleDownShift'] = 3.00,
                ['fInitialDriveMaxFlatVel'] = 120.00,
                ['fBrakeForce'] = 1.00,
                ['fBrakeBiasFront'] = 0.60,
                ['fTractionCurveMax'] = 2.20,
                ['fTractionCurveMin'] = 2.10,
                ['fLowSpeedTractionLossMult'] = 0.20,
                ['fTractionBiasFront'] = 0.486,
                ['fTractionLossMult'] = 0.60,
                ['fSuspensionForce'] = 2.50,
                ['fSuspensionCompDamp'] = 2.00
            },
            ['A'] = {
                ['fMass'] = 1600.00,
                ['fInitialDragCoeff'] = 5.00,
                ['fInitialDriveForce'] = 0.35,
                ['fDriveInertia'] = 1.10,
                ['fClutchChangeRateScaleUpShift'] = 4.00,
                ['fClutchChangeRateScaleDownShift'] = 4.00,
                ['fInitialDriveMaxFlatVel'] = 130.00,
                ['fBrakeForce'] = 1.00,
                ['fBrakeBiasFront'] = 0.60,
                ['fTractionCurveMax'] = 2.20,
                ['fTractionCurveMin'] = 2.10,
                ['fLowSpeedTractionLossMult'] = 0.20,
                ['fTractionBiasFront'] = 0.486,
                ['fTractionLossMult'] = 0.60,
                ['fSuspensionForce'] = 2.50,
                ['fSuspensionCompDamp'] = 2.00                
            },
            ['S'] = {
                ['fMass'] = 1650.00,
                ['fInitialDragCoeff'] = 5.00,
                ['fInitialDriveForce'] = 0.40,
                ['fDriveInertia'] = 1.20,
                ['fClutchChangeRateScaleUpShift'] = 5.00,
                ['fClutchChangeRateScaleDownShift'] = 5.00,
                ['fInitialDriveMaxFlatVel'] = 140.00,
                ['fBrakeForce'] = 1.00,
                ['fBrakeBiasFront'] = 0.60,
                ['fTractionCurveMax'] = 2.20,
                ['fTractionCurveMin'] = 2.10,
                ['fLowSpeedTractionLossMult'] = 0.20,
                ['fTractionBiasFront'] = 0.486,
                ['fTractionLossMult'] = 0.60,
                ['fSuspensionForce'] = 2.50,
                ['fSuspensionCompDamp'] = 2.00                
            },
            ['S+'] = {
                ['fMass'] = 1700.00,
                ['fInitialDragCoeff'] = 5.00,
                ['fInitialDriveForce'] = 10.45,
                ['fDriveInertia'] = 1.30,
                ['fClutchChangeRateScaleUpShift'] = 6.00,
                ['fClutchChangeRateScaleDownShift'] = 6.00,
                ['fInitialDriveMaxFlatVel'] = 150.00,
                ['fBrakeForce'] = 1.00,
                ['fBrakeBiasFront'] = 0.60,
                ['fTractionCurveMax'] = 2.20,
                ['fTractionCurveMin'] = 2.10,
                ['fLowSpeedTractionLossMult'] = 0.20,
                ['fTractionBiasFront'] = 0.486,
                ['fTractionLossMult'] = 0.60,
                ['fSuspensionForce'] = 2.50,
                ['fSuspensionCompDamp'] = 2.00                
            }
        },
    },

{
    -- Vehicle Driver / Passengers FPP Configs --
    forceDrivingFPP = true,                        -- Force FPP while driving
    forceAllPassengersFPP = true,                  -- Force passengers into FPP

    -- Aiming Weapons in Vehicle FPP Configs --
    forceVehicleAimingFPP = true,                   -- Force FPP while aiming in vehicle
    forceAllWeaponsVehicleAimingFPP = true,         -- All weapons force FPP while aiming in a vehicle
    forceVehicleAimingWeapons = {                   -- If forceAllWeaponsVehicleAimingFPP is false, only these weapons force FPP while aiming in a vehicle
        `WEAPON_PISTOL`,
        `WEAPON_COMBATPISTOL`,
        `WEAPON_APPISTOL`,
        `WEAPON_COMBATPDW`,
        `WEAPON_MACHINEPISTOL`,
        `WEAPON_MICROSMG`,
        `WEAPON_MINISMG`,
        `WEAPON_PISTOL_MK2`,
        `WEAPON_SNSPISTOL`,
        `WEAPON_SNSPISTOL_MK2`,
        `WEAPON_VINTAGEPISTOL`,
    },

    -- Aiming Weapons on Foot FPP Configs --
    forceAimingFPP = true,                          -- Force FPP while aiming
    forceAllWeaponsFPP = false,                     -- Force FPP while aiming for all weapons
    forceAimingWeapons = {                          -- If forceAllWeaponsFPP is false, only these weapons force FPP while aiming
        `WEAPON_PISTOL`,
        `WEAPON_COMBATPISTOL`,
        `WEAPON_APPISTOL`,
        `WEAPON_COMBATPDW`,
        `WEAPON_MACHINEPISTOL`,
        `WEAPON_MICROSMG`,
        `WEAPON_MINISMG`,
        `WEAPON_PISTOL_MK2`,
        `WEAPON_SNSPISTOL`,
        `WEAPON_SNSPISTOL_MK2`,
        `WEAPON_VINTAGEPISTOL`,
    },
},

return {

	useQBCore = true,

	useTarget = false, -- true uses ox_target, false uses 3dtext
	targeticon = 'fa-solid fa-arrow-up-right-from-square', -- FontAwesome https://fontawesome.com/search?o=r&m=free
	
	text = '~g~[E] ~w~Bruk Heis', -- text for 3dtext
	viewdistance = 5.0, -- for 3dtext
	textSize = 0.35, -- 0.35 is standard

	journeytime = 2000, -- 1000 is 1 second
	animation = 'e atm', -- animation after selecting floor

	interactSound = 'doorbell', -- interact-sound/client/html/sounds

	elevators = {
		['Sentrum Politihus'] = {
			{
				floortitle = 'Level 0', 
				label = 'Hovedinngang og resepsjon.',				
				coords = vector3(-564.5, -632.28, 32.56), 
				heading = 358.82,
				joblock = { 
					["police"] = 0,
				},
				itemlock = nil,
			},
			{
				floortitle = 'Level U', 
				label = 'Garasje og arrest.',				
				coords = vector3(-564.64, -632.37, 27.47), 
				heading = 91.48,
				joblock = { 
					["police"] = 0,
				},
				itemlock = nil,
			},
			{
				floortitle = 'Level 1', 
				label = 'Kontorer og møterom.',				
				coords = vector3(-564.41, -632.55, 36.63), 
				heading = 91.48,
				joblock = { 
					["police"] = 0,
				},
				itemlock = nil,
				itemlock = nil,
			},
		},
		['Sykehus'] = {
            {
				floortitle = 'Level H', 
				label = 'Helikopterlandingsplass.',				
				coords = vector3(-295.02, -591.39, 27.78), 
				heading = 2.07,
				joblock = { 
					["police"] = 0,
                    ["ambulance"] = 0,
				},
				itemlock = nil,
			},
            {
				floortitle = 'Level 2', 
				label = 'Intensivavdeling og operasjonsrom.',				
				coords = vector3(-304.56, -590.72, 37.34), 
				heading = 38.2,
				joblock = nil,
				itemlock = nil,
			},
			{ 
				floortitle = 'Level 0', 
				label = 'Hovedinngang og resepsjon.',				
				coords = vector3(-436.09, -359.8, 34.95), 
				heading = 355.05,
				joblock = nil,
				itemlock = nil,
			},
			{
				floortitle = 'Level U', 
				label = 'Garasje.',				
				coords = vector3(-295.02, -591.39, 27.78), 
				heading = 2.07,
				joblock = nil,
				itemlock = nil,
			},

		},
	},

Config.EnteringVehicle = true -- Forced First person if the player is driving a vehicle. (Only the Driver, not the other players.

Config.Options = {
    Vehicle = true, -- Forced First Person when you are aiming inside of a vehicle only.
    ForcedFirst = false, -- Forced First Person when the player is Aiming/Shooting.
    Bike = true, -- Enables forced first person when Aiming/Shooting On a Bike.
},
},
},