local consumables = Consumables

if Config.Framework == 'ESX' then	
	RegisterServerEvent('ImmersiveConsumables:server:buyBarItem')
	AddEventHandler('ImmersiveConsumables:server:buyBarItem', function(itemName, zone, price, paySource, index)
		local _source = source
		local xPlayer = ESX.GetPlayerFromId(_source)
		local sourceItem = xPlayer.getInventoryItem(itemName)
		local config = Config

		if xPlayer.getMoney() >= price then
				-- can the player carry the said amount of x item?
					local wait = consumables[itemName].wait
					TriggerClientEvent('ImmersiveConsumables:client:sellAnimation', -1, index, itemName)
					Citizen.Wait(wait)
					TriggerClientEvent('ImmersiveConsumables:client:useItem', _source, itemName)
					xPlayer.removeMoney(price)

		elseif xPlayer.getAccount('bank').money >= price then
				-- can the player carry the said amount of x item?
					local wait = consumables[itemName].wait
					TriggerClientEvent('ImmersiveConsumables:client:sellAnimation', -1, index, itemName)
					Citizen.Wait(wait)
					TriggerClientEvent('ImmersiveConsumables:client:useItem', _source, itemName)
					xPlayer.removeAccountMoney("bank", price)
		else
			local missingMoney = price - xPlayer.getBank()
			TriggerClientEvent('esx:showNotification', _source, Translation('no_money'))
		end
	end)
elseif Config.Framework == 'QBCore' then	
	RegisterServerEvent('ImmersiveConsumables:server:buyBarItem')
	AddEventHandler('ImmersiveConsumables:server:buyBarItem', function(itemName, zone, price, paySource, index)	
		local src = source
		local Player = QBCore.Functions.GetPlayer(src)
		local config = Config
		local bankBalance = Player.PlayerData.money['bank']

		if Player.Functions.RemoveMoney('cash', price, 'itemshop-bought-item') then
			local wait = consumables[itemName].wait
			TriggerClientEvent('ImmersiveConsumables:client:sellAnimation', -1, index, itemName)
			Citizen.Wait(wait)
			TriggerClientEvent('ImmersiveConsumables:client:useItem', src, itemName)
		elseif bankBalance >= price then
			Player.Functions.RemoveMoney('bank', price, 'itemshop-bought-item')
			local wait = consumables[itemName].wait
			TriggerClientEvent('ImmersiveConsumables:client:sellAnimation', -1, index, itemName)
			Citizen.Wait(wait)
			TriggerClientEvent('ImmersiveConsumables:client:useItem', src, itemName)
		else
			QBCore.Functions.Notify(src, Translation('no_money'), 'error')
		end	
	end)
elseif not Config.Framework then
	RegisterServerEvent('ImmersiveConsumables:server:buyBarItem')
	AddEventHandler('ImmersiveConsumables:server:buyBarItem', function(itemName, zone, price, paySource, index)	
		local _source = source
		local config = Config
		local wait = consumables[itemName].wait
		TriggerClientEvent('ImmersiveConsumables:client:sellAnimation', -1, index, itemName)
		Citizen.Wait(wait)
		TriggerClientEvent('ImmersiveConsumables:client:useItem', _source, itemName)	
	end)
end