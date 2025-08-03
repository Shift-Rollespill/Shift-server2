local QBCore = exports[Config.CoreFolder]:GetCoreObject()

RegisterNetEvent("QBCore:Client:OnPlayerLoaded")
AddEventHandler('QBCore:Client:OnPlayerLoaded', function()
    local playerPed = PlayerPedId()
    SetPedRelationshipGroupHash(playerPed, "PLAYER")
    SetEntityCanBeDamagedByRelationshipGroup(playerPed, true, "PLAYER")
end)



function AddWeapon()
	GiveWeaponToPed(PlayerPedId(), GetHashKey(Config.Weapon), Config.Ammo, false, true)
end

function Revive()
	TriggerEvent('hospital:client:Revive')
end

function RefreshSkin()
	ExecuteCommand('loadskin')
	ExecuteCommand('refreshskin')
end

function DisplayNotification(msg)
    TriggerEvent('QBCore:Notify', msg, 'info')
end


function OnGameStart()

	-- Add anything like disable inventory 
	
end

function OnGameEnd()
	-- Add anything like enable inventory 
	
end

Citizen.CreateThread(function()
	if Config.TargetSystem == 'qb' then
		exports[Config.TargetExport]:AddBoxZone("paintball1", vector3(-271.12, -2040.02, 30.15), 1.2, 1, {
			name="paintball1",
			heading=300,
			minZ=26.95,
			maxZ=30.95
			}, {
			options = {
				{
					icon = 'fas fa-gun',
					label = 'Join Game',
					action = function(entity)
						OpenLobbyMenu(true)
					end,
				},
			},
			distance = 1.5
		})
		exports[Config.TargetExport]:AddBoxZone("paintball2", vector3(-265.73, -2036.4, 30.15), 1.2, 1, {
			name="paintball2",
			heading=305,
			minZ=26.95,
			maxZ=30.95
			}, {
			options = {
				{
					icon = 'fas fa-gun',
					label = 'Join Game',
					action = function(entity)
						OpenLobbyMenu(true)
					end,
				},
			},
			distance = 1.5
		})
		exports[Config.TargetExport]:AddBoxZone("paintball3", vector3(-247.3, -2014.42, 30.15), 1, 1.2, {
			name="paintball3",
			heading=245,
			--debugPoly=true,
			minZ=27.15,
			maxZ=31.15
			}, {
			options = {
				{
					icon = 'fas fa-gun',
					label = 'Join Game',
					action = function(entity)
						OpenLobbyMenu(true)
					end,
				},
			},
			distance = 1.5
		})
	
		exports[Config.TargetExport]:AddBoxZone("paintball4", vector3(-244.91, -2008.47, 30.15), 1, 1.2, {
			name="paintball4",
			heading=245,
			--debugPoly=true,
			minZ=27.15,
			maxZ=31.15
			}, {
			options = {
				{
					icon = 'fas fa-gun',
					label = 'Join Game',
					action = function(entity)
						OpenLobbyMenu(true)
					end,
				},
			},
			distance = 1.5
		})

	elseif Config.TargetSystem == 'ox' then
		exports[Config.TargetExport]:addBoxZone({
			name = 'paintball1',
			coords = vec3(-271.12, -2040.02, 30.15),
			size = vec3(1.7, 1.3, 1.7),
			rotation = 300,
			debug = false,  
			options = {
				{
					icon = 'fas fa-gun',
					label = 'Join Game',
					onSelect = function(data)
						OpenLobbyMenu(true)
					end,
				},
			}
		})
		exports[Config.TargetExport]:addBoxZone({
			name = 'paintball2',
			coords = vec3(-265.73, -2036.4, 30.15),
			size = vec3(1.7, 1.3, 1.7),
			rotation = 300,
			debug = false,  
			options = {
				{
					icon = 'fas fa-gun',
					label = 'Join Game',
					onSelect = function(data)
						OpenLobbyMenu(true)
					end,
				},
			}
		})
		exports[Config.TargetExport]:addBoxZone({
			name = 'paintball3',
			coords = vec3(-247.3, -2014.42, 30.15),
			size = vec3(1.7, 1.3, 1.7),
			rotation = 300,
			debug = false,  
			options = {
				{
					icon = 'fas fa-gun',
					label = 'Join Game',
					onSelect = function(data)
						OpenLobbyMenu(true)
					end,
				},
			}
		})
		exports[Config.TargetExport]:addBoxZone({
			name = 'paintball4',
			coords = vec3(-244.91, -2008.47, 30.15),
			size = vec3(1.7, 1.3, 1.7),
			rotation = 300,
			debug = false,  
			options = {
				{
					icon = 'fas fa-gun',
					label = 'Join Game',
					onSelect = function(data)
						OpenLobbyMenu(true)
					end,
				},
			}
		})
	end
end)


Citizen.CreateThread(function()
	local blip = AddBlipForCoord(Config.QuitLocation.x, Config.QuitLocation.y, Config.QuitLocation.z)
	SetBlipSprite(blip, Config.Blips.Number)
	SetBlipColour(blip, Config.Blips.Color)
	SetBlipAsShortRange(blip, true)
    SetBlipScale(blip, 0.8)
	BeginTextCommandSetBlipName("STRING")
	AddTextComponentString(Config.Blips.Text)
	EndTextCommandSetBlipName(blip)
end)


