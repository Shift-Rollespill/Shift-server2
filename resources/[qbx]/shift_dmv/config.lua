local QBCore = exports['qb-core']:GetCoreObject() 

Config = {}
Config.DebugMode = false
Config.Framework = 'qb-core'    -- your framework name here
Config.Inventory = 'ox'         -- your inventory script here 'qb' - for 'qb-inventory' | 'ox' - for'ox_inventory'
Config.Target = 'ox'            -- your target script name here 'qb' - for 'qb-target' | 'ox' - for 'ox_target' | 'interact' for world interaction
Config.UseOxLibTheoryMenu = false -- true = ox_lib meny for teorivalg | false = tablet/NUI teorikatalog

Config.startingped = vector4(-1085.95, -1267.83, 5.77, 210.99)
Config.MaxErrors       = 6
Config.SpeedMultiplier =  3.6
Config.PlateText = "SV " -- Skilttekst for oppkjøringskjøretøy

Config.SpeedLimits = {
	residence = 85,
	town      = 85,
	freeway   = 125
}

Config.PostedSpeedLimits = {
	residence = 80,
	town = 80,
	freeway = 120
}

Config.MinimumSpeedLimits = {
	town = 45,
	freeway = 80
}

Config.LowSpeedWarningDelay = 5000
Config.LowSpeedPenaltyDelay = 10000
Config.CrashFinePerCrash = 750
Config.WrongVehicleFine = 5000
Config.FailReturnPoint = vector3(-1069.56, -1250.91, 5.13)

Config.VehicleByLicense = {
    am = 'faggio',
    a1 = 'bati',
    a2 = 'bati',
    a = 'bati',
    b = 'blista',
    be = 'bison',
    c1 = 'mule',
    c = 'pounder',
    d1 = 'rentalbus',
    d = 'bus'
}

Config.DriveSpawnDefault = vector4(-1069.53, -1250.93, 5.13, 120.59)
Config.HeavyVehicleSpawn = vector4(-1072.994, -1254.728, 5.73, 209.929)

Config.LicenseOrder = { 'b', 'am', 'a1', 'a2', 'a', 'be', 'c1', 'c', 'd1', 'd' }

Config.LicenseClasses = {
    am = {
        label = 'Klasse AM',
        group = 'moped',
        groupLabel = 'Moped',
        description = 'Moped. Krever normalt ikke oppkjøring her.',
        theory = 'teori_am',
        license = 'am',
        vehicle = 'faggio',
        theoryCost = 400,
        driveCost = 0,
        requiresDriveTest = false,
    },
    a1 = {
        label = 'Klasse A1',
        group = 'motorcycle',
        groupLabel = 'Motorsykkel',
        description = 'Lett motorsykkel opptil 125 ccm.',
        theory = 'teori_a1',
        license = 'a1',
        vehicle = 'bati',
        theoryCost = 550,
        driveCost = 2240,
        requiresDriveTest = true,
    },
    a2 = {
        label = 'Klasse A2',
        group = 'motorcycle',
        groupLabel = 'Motorsykkel',
        description = 'Mellomtung motorsykkel.',
        theory = 'teori_a2',
        license = 'a2',
        vehicle = 'bati',
        theoryCost = 650,
        driveCost = 2240,
        requiresDriveTest = true,
    },
    a = {
        label = 'Klasse A',
        group = 'motorcycle',
        groupLabel = 'Motorsykkel',
        description = 'Tung motorsykkel.',
        theory = 'teori_a',
        license = 'a',
        vehicle = 'bati',
        theoryCost = 750,
        driveCost = 2240,
        requiresDriveTest = true,
    },
    b = {
        label = 'Klasse B',
        group = 'car',
        groupLabel = 'Personbil',
        description = 'Personbil og varebil opptil 3 500 kg.',
        theory = 'teori_b',
        license = 'b',
        vehicle = 'blista',
        theoryCost = 700,
        driveCost = 1540,
        requiresDriveTest = true,
    },
    be = {
        label = 'Klasse BE',
        group = 'car',
        groupLabel = 'Personbil',
        description = 'Personbil med tyngre tilhenger. Krever klasse B.',
        license = 'be',
        vehicle = 'bison',
        driveCost = 1390,
        requiresTheory = false,
        requiresDriveTest = true,
        requiresLicense = 'b',
        trailer = 'trailersmall',
        trailerSpawn = vector4(-1072.997, -1244.333, 5.436, 116.169),
    },
    c1 = {
        label = 'Klasse C1',
        group = 'truck',
        groupLabel = 'Lastebil',
        description = 'Lett lastebil mellom 3 500 og 7 500 kg. Krever klasse B.',
        theory = 'teori_c1',
        license = 'c1',
        vehicle = 'mule',
        theoryCost = 900,
        driveCost = 1540,
        requiresDriveTest = true,
        requiresLicense = 'b',
        driveSpawn = Config.HeavyVehicleSpawn,
    },
    c = {
        label = 'Klasse C',
        group = 'truck',
        groupLabel = 'Lastebil',
        description = 'Lastebil over 3 500 kg. Krever klasse B.',
        theory = 'teori_c',
        license = 'c',
        vehicle = 'pounder',
        theoryCost = 1100,
        driveCost = 1540,
        requiresDriveTest = true,
        requiresLicense = 'b',
        driveSpawn = Config.HeavyVehicleSpawn,
        trailer = 'trailers',
        trailerSpawn = vector4(-1090.327, -1247.992, 5.199, 299.612),
    },
    d1 = {
        label = 'Klasse D1',
        group = 'bus',
        groupLabel = 'Buss og minibuss',
        description = 'Minibuss for inntil 16 passasjerer. Krever klasse B.',
        theory = 'teori_d1',
        license = 'd1',
        vehicle = 'rentalbus',
        theoryCost = 1000,
        driveCost = 1540,
        requiresDriveTest = true,
        requiresLicense = 'b',
        driveSpawn = Config.HeavyVehicleSpawn,
    },
    d = {
        label = 'Klasse D',
        group = 'bus',
        groupLabel = 'Buss og minibuss',
        description = 'Buss. Krever klasse B.',
        theory = 'teori_d',
        license = 'd',
        vehicle = 'bus',
        theoryCost = 1300,
        driveCost = 1540,
        requiresDriveTest = true,
        requiresLicense = 'b',
        driveSpawn = Config.HeavyVehicleSpawn,
    },
}

Config.FuelScript = 'cdn-fuel'
Config.TestCost = 10000 

Config.Zones = {              
	DMVSchool = {                         
		Pos   = {x = -1089.34, y = -1273.59, z = 5.76}
	}, 
}

Config.CheckPoints = {        

	{
		Pos = {x = -1062.53, y = -1267.83, z = 5.37},
		Action = function(playerPed, vehicle, setCurrentZoneType)
			setCurrentZoneType('town')
			QBCore.Functions.Notify('Ta til venstre og kjør videre til neste punkt, fartgrensen er 80 km/t', "success", 3500)
		end
	},
                           
	{
		Pos = {x = -889.92, y = -1194.27, z = 4.22},
		Action = function(playerPed, vehicle, setCurrentZoneType)
			Citizen.CreateThread(function()
				--DrawMissionText('stop_for_ped', 2500)
				QBCore.Functions.Notify('Stopp for fotgjenger', "success", 3000)
				PlaySound(-1, 'RACE_PLACED', 'HUD_AWARDS', false, 0, true)
				FreezeEntityPosition(vehicle, true)
				Citizen.Wait(4000)
				FreezeEntityPosition(vehicle, false)
				QBCore.Functions.Notify('Bra, kjør videre til neste punkt', "success", 3500)
			end)
		end
	}, 
                            
	{        
		Pos = {x = -630.53, y = -973.85, z = 20.73},
		Action = function(playerPed, vehicle, setCurrentZoneType)       
			setCurrentZoneType('town')

			Citizen.CreateThread(function()
				--DrawMissionText('stop_look_left', Config.SpeedLimits['town'], 2500)
			    QBCore.Functions.Notify('Stopp og se til venstre før du kjører videre, fartsgrensen er 80 km/t', "success", 3000)
				PlaySound(-1, 'RACE_PLACED', 'HUD_AWARDS', false, 0, true)
				FreezeEntityPosition(vehicle, true)
				Citizen.Wait(4000)

				FreezeEntityPosition(vehicle, false)
				--DrawMissionText('good_turn_right', 2500)
				QBCore.Functions.Notify('Bra, ta til høyre', "success", 3500)
			end)
		end
	},
                
	{               
		Pos = {x = -61.34, y = -950.26, z = 28.71},
		Action = function(playerPed, vehicle, setCurrentZoneType)
			--DrawMissionText('watch_traffic_lightson', 2500)
			QBCore.Functions.Notify('Ta til høyre, og kjør videre til neste punkt', "success", 3500)
		end
	},
                
	{     
		Pos = {x = -94.72, y = -1121.58, z = 25.19},
		Action = function(playerPed, vehicle, setCurrentZoneType)
			--DrawMissionText('go_next_point', 2500)
			QBCore.Functions.Notify('Ta til venstre og kjør videre til neste punkt', "success", 3500)
		end
	},

	{                 
		Pos = {x = 124.55, y = -1395.03, z = 28.66},
		Action = function(playerPed, vehicle, setCurrentZoneType)
			--DrawMissionText('stop_for_passing', 2500)
			QBCore.Functions.Notify('Stopp for fotgjenger', "success", 3500)
			PlaySound(-1, 'RACE_PLACED', 'HUD_AWARDS', false, 0, true)
			FreezeEntityPosition(vehicle, true)
			Citizen.Wait(4000)
			FreezeEntityPosition(vehicle, false)
		end
	},
         
	{          
		Pos = {x = -105.76, y = -1508.93, z = 33.14},
		Action = function(playerPed, vehicle, setCurrentZoneType)
			--DrawMissionText('go_next_point', 2500)
			QBCore.Functions.Notify('Ta til høyre og kjør videre til neste punkt', "success", 3500)
		end
	},

	{         
		Pos = {x = -441.2, y =  -1417.51, z = 28.71},
		Action = function(playerPed, vehicle, setCurrentZoneType)
			--DrawMissionText('go_next_point', 2500)
			QBCore.Functions.Notify('Ta til venstre og kjør videre til neste punkt', "success", 3500)
		end
	}, 
 
	{     
		Pos = {x = -464.01, y =-1594.24, z = 38.54},
		Action = function(playerPed, vehicle, setCurrentZoneType)
			setCurrentZoneType('freeway')

			--DrawMissionText('hway_time', Config.SpeedLimits['freeway'], 2500)
			QBCore.Functions.Notify('Nå starter motorveidelen av oppkjøringen, fartgrensen er 120 km/t', "success", 3500)
			PlaySound(-1, 'RACE_PLACED', 'HUD_AWARDS', false, 0, true)
			FreezeEntityPosition(vehicle, true)
			Citizen.Wait(3000)
			FreezeEntityPosition(vehicle, false)
		end
	},

	{          
		Pos = {x = 232.47, y = -2672.4, z = 17.66},
		Action = function(playerPed, vehicle, setCurrentZoneType)
			--DrawMissionText('go_next_point', 2500)
			QBCore.Functions.Notify('Kjør videre til neste punkt', "success", 3500)
		end
	},       

	{
		Pos = {x = 1253.48, y = -2069.97, z =  43.8},
		Action = function(playerPed, vehicle, setCurrentZoneType)
			setCurrentZoneType('town')
			--DrawMissionText('go_next_point', 2500)
			QBCore.Functions.Notify('Ta til venstre og kjør videre til neste punkt, fartgrensen er 80 km/t', "success", 3500)
		end
	},
                  
	{
		Pos = {x = 190.01, y = -1772.6, z = 28.53},
		Action = function(playerPed, vehicle, setCurrentZoneType)
			--DrawMissionText('in_town_speed', Config.SpeedLimits['town'], 2500)
			QBCore.Functions.Notify('Kjør videre til neste punkt', "success", 3500)
		end
	},
             
	{
		Pos = {x = -617.44, y = -955.32, z =  20.89},
		Action = function(playerPed, vehicle, setCurrentZoneType)
			--DrawMissionText('in_town_speed', Config.SpeedLimits['town'], 2500)
			QBCore.Functions.Notify('Ta til venstre, ikke langt igjen nå', "success", 3500)
		end
	},
                
	{     
		Pos = {x = -1064.41, y = -1265.53, z = 5.42},
		Action = function(playerPed, vehicle, setCurrentZoneType)
			--DrawMissionText('gratz_stay_alert', 2500)
			QBCore.Functions.Notify('Vennligst parker kjøretøyet fint', "success", 3500)
		end
	},

	{     
		Pos = {x = -1069.56, y = -1250.91, z =5.13},
		Action = function(playerPed, vehicle, setCurrentZoneType)
			DeleteVehicle(vehicle)
		end
	}

}
