local QBCore = exports['qb-core']:GetCoreObject() 

Config = {}
Config.DebugMode = false
Config.Framework = 'qb-core'    -- your framework name here
Config.Inventory = 'ox'         -- your inventory script here 'qb' - for 'qb-inventory' | 'ox' - for'ox_inventory'
Config.Target = 'ox'            -- your target script name here 'qb' - for 'qb-target' | 'ox' - for 'ox_target' | 'interact' for world interaction

Config.startingped = vector4(-1085.95, -1267.83, 5.77, 210.99)
Config.MaxErrors       = 6
Config.SpeedMultiplier =  3.6
Config.PlateText = "SV" -- Skilttekst for oppkjøringskjøretøy

Config.SpeedLimits = {
	residence = 85,
	town      = 85,
	freeway   = 125
}

Config.VehicleByLicense = {
    b = 'blista',         -- Bil
    a = 'bati',           -- Motorsykkel
    d = 'bus',             -- Buss
	c = 'gbvoyager'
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