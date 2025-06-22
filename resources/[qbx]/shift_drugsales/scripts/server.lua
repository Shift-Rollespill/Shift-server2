local Framework = require 'framework.server'

lib.callback.register('cad-drugsales:getCops', function(source)
    return Framework:GetCops() or 0
end)

RegisterNetEvent('cad-drugsales:initiatedrug', function(data)
	local src = source
	local price = data.price * data.amt
	if Config.GiveBonusOnPolice then
		price = Framework:GetCopBonus(price)
	end
	price = lib.math.round(price)
	local item = tostring(data.item)
	if Framework:RemoveItem(src, item, data.amt) then
		Framework:AddMoney(src, Config.Money.name, price)
		TriggerClientEvent('cad-drugsales:notify', src, 'Du mottok ' .. price .. ' (' .. Config.Money.name .. ')')
		if Config.Debug then print('Du fikk ' .. data.amt .. ' ' .. data.item .. ' for ' .. price .. ' (' .. Config.Money.name .. ')') end
		else
			TriggerClientEvent('cad-drugsales:notify', src, 'Du kunne ikke selge ' .. data.item .. ' (ikke nok av varen)')		
	end
end)