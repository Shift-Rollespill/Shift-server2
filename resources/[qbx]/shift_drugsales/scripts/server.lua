local Framework = require 'framework.server'

lib.callback.register('cad-drugsales:getCops', function(source)
    return Framework:GetCops() or 0
end)

-- Finn server-side pris for et item, og verifiser at spilleren står i riktig sone.
-- Klientens pris kan ALDRI brukes (den kan forfalskes, og randomiseres uansett ulikt på klient/server).
local function getServerPrice(src, item)
	if Config.SellAnywhere then
		for _, entry in ipairs(Config.SellItems) do
			if entry.item == item then return entry.price end
		end
		return nil
	end

	local playerCoords = GetEntityCoords(GetPlayerPed(src))
	for _, zone in pairs(Config.SellZones) do
		local inZone = false
		for _, point in ipairs(zone.points) do
			if #(playerCoords - point) <= (zone.thickness or 60.0) + 60.0 then
				inZone = true
				break
			end
		end
		if inZone then
			for _, entry in ipairs(zone.items) do
				if entry.item == item then return entry.price, zone end
			end
		end
	end
	return nil
end

RegisterNetEvent('cad-drugsales:initiatedrug', function(data)
	local src = source
	if type(data) ~= 'table' then return end

	local item = tostring(data.item or '')
	local amt = math.floor(tonumber(data.amt) or 0)
	if item == '' or amt < 1 or amt > 10 then return end

	local unitPrice, zone = getServerPrice(src, item)
	if not unitPrice then return end

	local maxAmt = zone and zone.randomSellAmount and zone.randomSellAmount.max or Config.RandomSell.max or 6
	if amt > maxAmt then amt = maxAmt end

	local price = unitPrice * amt
	if Config.GiveBonusOnPolice then
		price = Framework:GetCopBonus(price)
	end
	price = lib.math.round(price)
	if Framework:RemoveItem(src, item, amt) then
		Framework:AddMoney(src, Config.Money.name, price)
		TriggerClientEvent('cad-drugsales:notify', src, 'Du mottok ' .. price .. ' (' .. Config.Money.name .. ')')
		if Config.Debug then print('Du fikk ' .. amt .. ' ' .. item .. ' for ' .. price .. ' (' .. Config.Money.name .. ')') end
		else
			TriggerClientEvent('cad-drugsales:notify', src, 'Du kunne ikke selge ' .. item .. ' (ikke nok av varen)')
	end
end)