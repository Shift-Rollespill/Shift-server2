if IsDuplicityVersion() then
	RegisterServerEvent('ImmersiveConsumables:server:bite')
	AddEventHandler('ImmersiveConsumables:server:bite', function(calories)
		local _source = source
		if Config.Framework == 'QBCore' then
	    	local Player = QBCore.Functions.GetPlayer(_source)
	    	if not Player then return end
	    	local amount = Player.PlayerData.metadata.hunger+calories
	    	Player.Functions.SetMetaData('hunger', amount)
	    	TriggerClientEvent('hud:client:UpdateNeeds', _source, amount, Player.PlayerData.metadata.thirst)		
		elseif Config.Framework == 'ESX' then
			local xPlayer = ESX.GetPlayerFromId(_source)
			local status = calories*10000
			TriggerClientEvent("esx_status:add", _source, "hunger", status)
		end
	end)
	
	RegisterServerEvent('ImmersiveConsumables:server:sip')
	AddEventHandler('ImmersiveConsumables:server:sip', function(water)
		if Config.Framework == 'QBCore' then
	    	local Player = QBCore.Functions.GetPlayer(source)
	    	if not Player then return end
	    	local amount = Player.PlayerData.metadata.thirst+water
	    	Player.Functions.SetMetaData('thirst', amount)
	    	TriggerClientEvent('hud:client:UpdateNeeds', source, Player.PlayerData.metadata.hunger, amount)		
		elseif Config.Framework == 'ESX' then
			local xPlayer = ESX.GetPlayerFromId(_source)
			local status = water*10000
			TriggerClientEvent("esx_status:add", source, "thirst", status)
		end	
	end)
else
	QBCore          = nil
	ESX             = nil

    if Config.Framework == 'ESX' then
        while ESX == nil do
            ESX = exports['es_extended']:getSharedObject()
            Citizen.Wait(0)
        end
    elseif Config.Framework == 'QBCore' then
        QBCore = exports['qb-core']:GetCoreObject()
    end

	AddEventHandler('ImmersiveConsumables:client:notification', function(message)
    	AddTextEntry('wcNotifications', message)
    	SetNotificationTextEntry('wcNotifications')
    	DrawNotification(false, true)
	end)

	AddEventHandler('ImmersiveConsumables:client:relieveStress', function(antistress)
		if Config.Framework == 'QBCore' then	
			TriggerServerEvent('hud:server:RelieveStress', antistress)
		end
	end)

	AddEventHandler('ImmersiveConsumables:client:characterIsSober', function()	
    	ResetPedMovementClipset(PlayerPedId())
	end)

	AddEventHandler('ImmersiveConsumables:client:drunk', function(alcohol)
		if Config.Framework == 'QBCore' then	
        	if alcohol >= 0.63 then
        	    TriggerEvent('evidence:client:SetStatus', 'alcohol', 200)
        	elseif alcohol >= 2.38 then
        	    TriggerEvent('evidence:client:SetStatus', 'heavyalcohol', 200)
        	end			
		end
	end)	

	AddEventHandler('ImmersiveConsumables:client:checkIfCanConsume', function(cb)
		local canConsume = true
		if Config.Framework == 'QBCore' then
			local PlayerData = QBCore.Functions.GetPlayerData()
			canConsume = not PlayerData.metadata['isdead'] and not PlayerData.metadata['inlaststand'] and not PlayerData.metadata['ishandcuffed'] and not IsPauseMenuActive() 
		elseif Config.Framework == 'ESX' then
			canConsume = not ESX.PlayerData.dead
		end

		cb(canConsume)
	end)

	if Config.Framework == 'QBCore' then
		RegisterNetEvent('hospital:client:Revive')
		AddEventHandler('hospital:client:Revive', function()
			TriggerEvent('ImmersiveConsumables:client:sober')
		end)
	end

	if Config.Framework == 'ESX' then
		RegisterNetEvent('esx_ambulancejob:revive')
		AddEventHandler('esx_ambulancejob:revive', function()
			TriggerEvent('ImmersiveConsumables:client:sober')
		end)
	end
end
