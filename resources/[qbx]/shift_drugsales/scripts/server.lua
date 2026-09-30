local Framework = require 'framework.server'
local PendingOffers = {}

local function formatKroner(amount)
	local formatted = tostring(math.floor(tonumber(amount) or 0)):reverse():gsub('(%d%d%d)', '%1 '):reverse()
	return formatted:gsub('^ ', '') .. ' kr'
end

lib.callback.register('cad-drugsales:getCops', function(source)
    return Framework:GetCops() or 0
end)

-- Finn serverstyrt pris for en vare, og kontroller at spilleren står i riktig sone.
-- Klientens pris kan aldri brukes fordi den kan forfalskes og avvike fra serverens pris.
local function isInsideZone(coords, zone)
	local points = zone.points
	if not points or #points < 3 then return false end

	local inside = false
	local previous = #points
	for current = 1, #points do
		local a, b = points[current], points[previous]
		if ((a.y > coords.y) ~= (b.y > coords.y))
			and coords.x < (b.x - a.x) * (coords.y - a.y) / (b.y - a.y) + a.x then
			inside = not inside
		end
		previous = current
	end

	return inside
end

local function getServerPrice(src, item)
	if Config.SellAnywhere then
		for _, entry in ipairs(Config.SellItems) do
			if entry.item == item then return entry.price end
		end
		return nil
	end

	local playerCoords = GetEntityCoords(GetPlayerPed(src))
	for _, zone in pairs(Config.SellZones) do
		if isInsideZone(playerCoords, zone) then
			for _, entry in ipairs(zone.items) do
				if entry.item == item then return entry.price, zone end
			end
		end
	end
	return nil
end


lib.callback.register('cad-drugsales:prepareOffer', function(source, item, amount)
	item = tostring(item or '')
	amount = math.floor(tonumber(amount) or 0)
	if item == '' or amount < 1 or amount > 10 then return nil end

	local unitPrice, zone = getServerPrice(source, item)
	if not unitPrice then return nil end
	local maxAmount = zone and zone.randomSellAmount and zone.randomSellAmount.max or Config.RandomSell.max or 6
	amount = math.min(amount, maxAmount)

	local total = unitPrice * amount
	if Config.GiveBonusOnPolice then total = Framework:GetCopBonus(total) end
	total = lib.math.round(total)

	local token = ('%s:%s:%s'):format(source, os.time(), math.random(100000, 999999))
	PendingOffers[source] = {
		token = token,
		item = item,
		amount = amount,
		basePrice = total,
		agreedPrice = total,
		expires = os.time() + 90,
	}

	return { token = token, item = item, amount = amount, price = total }
end)

lib.callback.register('cad-drugsales:negotiate', function(source, token, requestedPrice)
	local offer = PendingOffers[source]
	requestedPrice = math.floor(tonumber(requestedPrice) or 0)
	if not offer or offer.token ~= token or offer.expires < os.time() or requestedPrice < 1 then return nil end

	local markup = ((requestedPrice / offer.basePrice) - 1.0) * 100.0
	local maxMarkup = Config.Negotiation.maxMarkup or 50
	local acceptChance
	if markup <= 10 then
		acceptChance = 85
	elseif markup <= 25 then
		acceptChance = 60
	elseif markup <= maxMarkup then
		acceptChance = 30
	else
		acceptChance = 0
	end

	if math.random(100) <= acceptChance then
		offer.agreedPrice = requestedPrice
		return { accepted = true, price = requestedPrice }
	end

	local angryChance = math.min(90, (Config.Negotiation.angryOnReject or 35) + math.max(0, math.floor(markup / 2)))
	PendingOffers[source] = nil
	return { accepted = false, angry = math.random(100) <= angryChance }
end)

RegisterNetEvent('cad-drugsales:initiatedrug', function(data)
	local src = source
	if type(data) ~= 'table' then return end

	local offer = PendingOffers[src]
	PendingOffers[src] = nil
	if not offer or offer.token ~= data.token or offer.expires < os.time() then return end
	if not getServerPrice(src, offer.item) then return end

	if Framework:RemoveItem(src, offer.item, offer.amount) then
		Framework:AddMoney(src, Config.Money.name, offer.agreedPrice)
		TriggerClientEvent('cad-drugsales:notify', src, 'Du mottok ' .. formatKroner(offer.agreedPrice) .. ' kontant')
		if Config.Debug then print('Du solgte ' .. offer.amount .. ' ' .. offer.item .. ' for ' .. formatKroner(offer.agreedPrice)) end
		else
			TriggerClientEvent('cad-drugsales:notify', src, 'Du kunne ikke selge ' .. offer.item .. ' (ikke nok av varen)')
	end
end)

AddEventHandler('playerDropped', function()
	PendingOffers[source] = nil
end)
