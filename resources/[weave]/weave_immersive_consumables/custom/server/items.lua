ESX = nil
QBCore = nil
local config = Config
local consumables = Consumables
if config.Framework == 'ESX' then	
	ESX = exports['es_extended']:getSharedObject()
	while ESX == nil do
		Wait(100)
	end

	for k, v in pairs(consumables) do
		if k == 'w_cigarettes' then
			ESX.RegisterUsableItem(k, function(source)
				local _source = source
				local xPlayer = ESX.GetPlayerFromId(_source)
				xPlayer.removeInventoryItem(k, 1)		
				xPlayer.addInventoryItem('w_cigarette', 20)
			end)	
		elseif k == 'w_alcotester' then	
			ESX.RegisterUsableItem('w_alcotester', function(source)
				local _source = source
				local xPlayer = ESX.GetPlayerFromId(_source)
					
				TriggerClientEvent('ImmersiveConsumables:client:useAlcotester', _source)
			end)
		else
			ESX.RegisterUsableItem(k, function(source)
				local _source = source
				local xPlayer = ESX.GetPlayerFromId(_source)
				xPlayer.removeInventoryItem(k, 1)		
				TriggerClientEvent('ImmersiveConsumables:client:useItem', _source, k)
			end)
		end
	end
elseif config.Framework == 'QBCore' then
	QBCore = exports['qb-core']:GetCoreObject()
	for k, v in pairs(consumables) do
		--if not v.itemlist_ignore then
		--	QBCore.Functions.AddItem(k, 
		--	{
		--		name = k,
		--		label = v.label[Config.Language], 
		--		weight = v.qbWeight or 200, 
		--		type = "item", 
		--		image = v.image or 'tosti.png', 
		--		unique = false, 
		--		useable = true, 
		--		shouldClose = true, 
		--		combinable = nil, 
		--		description = v.description or 'Nice to eat'
		--	})
		--end
		
		if k == 'w_cigarettes' then
	    	QBCore.Functions.CreateUseableItem(k, function(source, item)
	    	    local Player = QBCore.Functions.GetPlayer(source)
	    	    if not Player.Functions.RemoveItem(item.name, 1, item.slot) then return end
	    	    if not Player.Functions.AddItem('w_cigarette', 20) then return end
	    	end)	
	    elseif k == 'w_alcotester' then	
			QBCore.Functions.CreateUseableItem('w_alcotester', function(source, item)
			    local Player = QBCore.Functions.GetPlayer(source)
			    
			    TriggerClientEvent('ImmersiveConsumables:client:useAlcotester', source)
			end)
		else
	    	QBCore.Functions.CreateUseableItem(k, function(source, item)
	    	    local Player = QBCore.Functions.GetPlayer(source)
	    	    if not Player.Functions.RemoveItem(item.name, 1, item.slot) then return end
	    	    TriggerClientEvent('ImmersiveConsumables:client:useItem', source, item.name, item.metadata and item.metadata.consumeCount)
	    	end)
	    end
	end
end




