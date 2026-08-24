if not lib then return end

local Items = require 'modules.items.server'
local Inventory = require 'modules.inventory.server'
local TriggerEventHooks = require 'modules.hooks.server'
local Shops = {}
local locations = shared.target and 'targets' or 'locations'

---@class OxShopItem
---@field slot number
---@field weight number

local function setupShopItems(id, shopType, shopName, groups)
	local shop = id and Shops[shopType][id] or Shops[shopType] --[[@as OxShop]]

	for i = 1, shop.slots do
		local slot = shop.items[i]

		if slot.grade and not groups then
			print(('^1attempted to restrict slot %s (%s) to grade %s, but %s has no job restriction^0'):format(id, slot.name, json.encode(slot.grade), shopName))
			slot.grade = nil
		end

		local Item = Items(slot.name)

		if Item then
			---@type OxShopItem
			slot = {
				name = Item.name,
				slot = i,
				weight = Item.weight,
				count = slot.count,
				price = (server.randomprices and (not slot.currency or slot.currency == 'money')) and (math.ceil(slot.price * (math.random(80, 120)/100))) or slot.price or 0,
				metadata = slot.metadata,
				license = slot.license,
				currency = slot.currency,
				grade = slot.grade,
				category = slot.kategori
			}

			if slot.metadata then
				slot.weight = Inventory.SlotWeight(Item, slot, true)
			end

			shop.items[i] = slot
		end
	end
end

---@param shopType string
---@param properties OxShop
local function registerShopType(shopType, properties)
	local shopLocations = properties[locations] or properties.locations

	if shopLocations then
		Shops[shopType] = properties
	else
		Shops[shopType] = {
			label = properties.name,
			id = shopType,
			groups = properties.groups or properties.jobs,
			items = properties.inventory,
			slots = #properties.inventory,
			type = 'shop',
			categories = properties.categories,
		}

		setupShopItems(nil, shopType, properties.name, properties.groups or properties.jobs)
	end
end

---@param shopType string
---@param id number
local function createShop(shopType, id)
	local shop = Shops[shopType]

	if not shop then return end

	local store = (shop[locations] or shop.locations)?[id]

	if not store then return end

	local groups = shop.groups or shop.jobs
    local coords

    if shared.target then
        if store.length then
            local z = store.loc.z + math.abs(store.minZ - store.maxZ) / 2
            coords = vec3(store.loc.x, store.loc.y, z)
        else
            coords = store.coords or store.loc
        end
    else
        coords = store
    end

	shop[id] = {
		label = shop.name,
		id = shopType..' '..id,
		groups = groups,
		items = table.clone(shop.inventory),
		slots = #shop.inventory,
		type = 'shop',
		coords = coords,
		distance = shared.target and shop.targets?[id]?.distance,
		categories = shop.categories,
	}

	setupShopItems(id, shopType, shop.name, groups)

	return shop[id]
end

for shopType, shopDetails in pairs(lib.load('data.shops') or {}) do
	registerShopType(shopType, shopDetails)
end

---@param shopType string
---@param shopDetails OxShop
exports('RegisterShop', function(shopType, shopDetails)
	registerShopType(shopType, shopDetails)
end)

lib.callback.register('ox_inventory:openShop', function(source, data)
	local playerInv, shop = Inventory(source)

	if not playerInv then return end

	if data then
		shop = Shops[data.type]

		if not shop then return end

		if not shop.items then
			shop = (data.id and shop[data.id] or createShop(data.type, data.id))

			if not shop then return end
		end

		---@cast shop OxShop

		if shop.groups then
			local group = server.hasGroup(playerInv, shop.groups)
			if not group then return end
		end

		if type(shop.coords) == 'vector3' and #(GetEntityCoords(GetPlayerPed(source)) - shop.coords) > 10 then
			return
		end

		local shopType, shopId = shop.id:match('^(.-) (%d+)$')

        local hookPayload = {
            source = source,
            shopId = shopId or shop.id,
			shopType = shopType or shop.id,
            label = shop.label,
            slots = shop.slots,
            items = shop.items,
            groups = shop.groups,
            coords = shop.coords,
            distance = shop.distance
        }

        local hooks <close> = TriggerEventHooks('openShop', hookPayload)

		if not hooks.success then return end

		---@diagnostic disable-next-line: assign-type-mismatch
		playerInv:openInventory(playerInv)
		playerInv.currentShop = shop.id
	end

	return { label = playerInv.label, type = playerInv.type, slots = playerInv.slots, weight = playerInv.weight, maxWeight = playerInv.maxWeight }, shop
end)

local function canAffordItem(inv, currency, price)
	local canAfford = price >= 0 and Inventory.GetItemCount(inv, currency) >= price

	return canAfford or {
		type = 'error',
		description = locale('cannot_afford', ('%s%s'):format((currency == 'money' and locale('$') or math.groupdigits(price)), (currency == 'money' and math.groupdigits(price) or ' '..Items(currency).label)))
	}
end

local function removeCurrency(inv, currency, price)
	Inventory.RemoveItem(inv, currency, price)
end

local function isRequiredGrade(grade, rank)
	if type(grade) == "table" then
		for i=1, #grade do
			if grade[i] == rank then
				return true
			end
		end
		return false
	else
		return rank >= grade
	end
end

lib.callback.register('ox_inventory:buyItem', function(source, data)
	if data.toType == 'player' then
		data.count = math.max(1, math.floor(data.count or 1))

		local playerInv = Inventory(source)

		if not playerInv or not playerInv.currentShop then return end

		local shopType, shopId = playerInv.currentShop:match('^(.-) (%d-)$')

		if not shopType then shopType = playerInv.currentShop end

		if shopId then shopId = tonumber(shopId) end

		local shop = shopId and Shops[shopType][shopId] or Shops[shopType]
		local fromData = shop.items[data.fromSlot]
		local toData = playerInv.items[data.toSlot]

		if fromData then
			if fromData.count then
				if fromData.count < 1 then
					return false, false, { type = 'error', description = locale('shop_nostock') }
				elseif data.count > fromData.count then
					data.count = fromData.count
				end
			end

			if fromData.license and server.hasLicense and not server.hasLicense(playerInv, fromData.license) then
				return false, false, { type = 'error', description = locale('item_unlicensed') }
			end

			if fromData.grade then
				local _, rank = server.hasGroup(playerInv, shop.groups)
				if not isRequiredGrade(fromData.grade, rank) then
					return false, false, { type = 'error', description = locale('stash_lowgrade') }
				end
			end

			local currency = fromData.currency or 'money'
			local fromItem = Items(fromData.name)

			local result = fromItem.cb and fromItem.cb('buying', fromItem, playerInv, data.fromSlot, shop)
			if result == false then return false end

			local toItem = toData and Items(toData.name)

			local metadata, count = Items.Metadata(playerInv, fromItem, fromData.metadata and table.clone(fromData.metadata) or {}, data.count)
			local price = count * fromData.price

			if toData == nil or (fromItem.name == toItem?.name and fromItem.stack and table.matches(toData.metadata, metadata)) then
				local newWeight = playerInv.weight + (fromItem.weight + (metadata?.weight or 0)) * count

				if newWeight > playerInv.maxWeight then
					return false, false, { type = 'error', description = locale('cannot_carry') }
				end

				local canAfford = canAffordItem(playerInv, currency, price)

				if canAfford ~= true then
					return false, false, canAfford
				end

				if fromData.count then
					fromData.count -= count
				end

				local hooks <close> = TriggerEventHooks('buyItem', {
					source = source,
					shopType = shopType,
					shopId = shopId,
					toInventory = playerInv.id,
					toSlot = data.toSlot,
					fromSlot = fromData,
					itemName = fromData.name,
					metadata = metadata,
					count = count,
					price = fromData.price,
					totalPrice = price,
					currency = currency,
				})

				if not hooks.success or not Inventory.SetSlot(playerInv, fromItem, count, metadata, data.toSlot) then
					if fromData.count then
						fromData.count += count
					end

					return false
				end

				playerInv.weight = newWeight
				removeCurrency(playerInv, currency, price)

				if server.syncInventory then server.syncInventory(playerInv) end

				local message = locale('purchased_for', count, metadata?.label or fromItem.label, (currency == 'money' and locale('$') or math.groupdigits(price)), (currency == 'money' and math.groupdigits(price) or ' '..Items(currency).label))

				if server.loglevel > 0 then
					if server.loglevel > 1 or fromData.price >= 500 then
						lib.logger(playerInv.owner, 'buyItem', ('"%s" %s'):format(playerInv.label, message:lower()), ('shop:%s'):format(shop.label))
					end
				end

				return true, {data.toSlot, playerInv.items[data.toSlot], shop.items[data.fromSlot].count and shop.items[data.fromSlot], playerInv.weight}, { type = 'success', description = message }
			end

			return false, false, { type = 'error', description = locale('unable_stack_items') }
		end
	end
end)

---Buys a whole cart of shop items in a single atomic transaction: every line is validated
---(stock, license, grade, weight, affordability) before anything is charged or given, so a
---player can never end up partially charged if a later line in the cart fails.
---@param source number
---@param data { items: { fromSlot: number, count: number }[], payment?: 'money' | 'bank' }
lib.callback.register('ox_inventory:buyItems', function(source, data)
	local cartItems = data?.items

	if not cartItems or #cartItems == 0 then return false end

	local playerInv = Inventory(source)

	if not playerInv or not playerInv.currentShop then return false end

	local shopType, shopId = playerInv.currentShop:match('^(.-) (%d-)$')

	if not shopType then shopType = playerInv.currentShop end

	if shopId then shopId = tonumber(shopId) end

	local shop = shopId and Shops[shopType][shopId] or Shops[shopType]

	if not shop then return false end

	local payment = (data.payment == 'bank') and 'bank' or 'money'

	---@type { fromSlot: number, fromData: OxShopItem, fromItem: table, metadata: table, count: number, price: number, currency: string, useBank: boolean }[]
	local resolved = {}
	local currencyTotals = {}
	-- Bank payments go through the framework's native bank balance (server.getBankBalance /
	-- server.removeBankMoney) rather than ox_inventory's item-based currency system, so they're
	-- tracked separately from currencyTotals.
	local bankTotal = 0
	local totalWeight = 0

	-- Validation pass -- nothing is mutated here, so any early return leaves the
	-- player and shop state completely untouched.
	for i = 1, #cartItems do
		local line = cartItems[i]
		local fromData = shop.items[line.fromSlot]

		if not fromData then
			return false, false, { type = 'error', description = locale('cannot_perform') }
		end

		local count = math.max(1, math.floor(line.count or 1))

		if fromData.count then
			if fromData.count < 1 then
				return false, false, { type = 'error', description = locale('shop_nostock') }
			elseif count > fromData.count then
				count = fromData.count
			end
		end

		if fromData.license and server.hasLicense and not server.hasLicense(playerInv, fromData.license) then
			return false, false, { type = 'error', description = locale('item_unlicensed') }
		end

		if fromData.grade then
			local _, rank = server.hasGroup(playerInv, shop.groups)

			if not isRequiredGrade(fromData.grade, rank) then
				return false, false, { type = 'error', description = locale('stash_lowgrade') }
			end
		end

		local fromItem = Items(fromData.name)

		if not fromItem then
			return false, false, { type = 'error', description = locale('cannot_perform') }
		end

		local result = fromItem.cb and fromItem.cb('buying', fromItem, playerInv, line.fromSlot, shop)

		if result == false then return false end

		local metadata, resolvedCount = Items.Metadata(playerInv, fromItem, fromData.metadata and table.clone(fromData.metadata) or {}, count)
		local currency = fromData.currency or 'money'
		local useBank = currency == 'money' and payment == 'bank'

		local price = resolvedCount * fromData.price

		if useBank then
			bankTotal += price
		else
			currencyTotals[currency] = (currencyTotals[currency] or 0) + price
		end

		totalWeight += (fromItem.weight + (metadata?.weight or 0)) * resolvedCount

		resolved[i] = {
			fromSlot = line.fromSlot,
			fromData = fromData,
			fromItem = fromItem,
			metadata = metadata,
			count = resolvedCount,
			price = price,
			currency = currency,
			useBank = useBank,
		}
	end

	local canCarry = Inventory.CanCarryWeight(playerInv, totalWeight)

	if not canCarry then
		return false, false, { type = 'error', description = locale('cannot_carry') }
	end

	if bankTotal > 0 then
		local bankBalance = server.getBankBalance and server.getBankBalance(playerInv) or 0

		if bankBalance < bankTotal then
			return false, false, { type = 'error', description = locale('cannot_afford', math.groupdigits(bankTotal) .. ' Kr') }
		end
	end

	for currency, total in pairs(currencyTotals) do
		local canAfford = canAffordItem(playerInv, currency, total)

		if canAfford ~= true then
			return false, false, canAfford
		end
	end

	-- All checks passed, so this cart is guaranteed to succeed -- proceed to commit.
	local hooks <close> = TriggerEventHooks('buyItems', {
		source = source,
		shopType = shopType,
		shopId = shopId,
		toInventory = playerInv.id,
		items = resolved,
	})

	if not hooks.success then return false end

	local playerItems, shopItems = {}, {}
	local totalItemCount = 0
	local actualBankCharge = 0

	for i = 1, #resolved do
		local line = resolved[i]

		if line.fromData.count then
			line.fromData.count -= line.count
		end

		local success, response = Inventory.AddItem(playerInv, line.fromItem, line.count, line.metadata)

		if not success then
			if line.fromData.count then
				line.fromData.count += line.count
			end
		else
			if line.useBank then
				actualBankCharge += line.price
			else
				removeCurrency(playerInv, line.currency, line.price)
			end

			totalItemCount += line.count

			-- Stackable items resolve to a single slot; non-stackable items (e.g. weapons) resolve
			-- to one slot per unit when count > 1, so the response needs flattening in that case.
			if line.fromItem.stack then
				playerItems[#playerItems + 1] = response
			else
				for j = 1, #response do
					playerItems[#playerItems + 1] = response[j]
				end
			end

			if line.fromData.count then
				shopItems[#shopItems + 1] = line.fromData
			end
		end
	end

	if actualBankCharge > 0 then
		server.removeBankMoney(playerInv, actualBankCharge, ('shop:%s'):format(shop.label))

		if GetResourceState('lb-phone') == 'started' then
			exports['lb-phone']:SendNotification(source, {
				title = 'Bank',
				content = ('Betalt %s kr %s'):format(math.groupdigits(actualBankCharge), shop.label),
				icon = 'https://cfx-nui-shift-faktura/ui/bank.jpg',
				sound = true,
			})
		end
	end

	if server.syncInventory then server.syncInventory(playerInv) end

	local amountParts = {}

	for currency, total in pairs(currencyTotals) do
		amountParts[#amountParts + 1] = currency == 'money' and (math.groupdigits(total) .. ' Kr')
			or (math.groupdigits(total) .. ' ' .. Items(currency).label)
	end

	if actualBankCharge > 0 then
		amountParts[#amountParts + 1] = math.groupdigits(actualBankCharge) .. ' Kr (bank)'
	end

	local message = locale('cart_purchased', totalItemCount, table.concat(amountParts, ', '))

	if server.loglevel > 0 then
		lib.logger(playerInv.owner, 'buyItems', ('"%s" %s'):format(playerInv.label, message:lower()), ('shop:%s'):format(shop.label))
	end

	return true, { items = playerItems, shopItems = shopItems, weight = playerInv.weight }, { type = 'success', description = message }
end)

server.shops = Shops
