if not lib then return end

local Items = require 'modules.items.server'
local Inventory = require 'modules.inventory.server'
local TriggerEventHooks = require 'modules.hooks.server'
local Shops = {}
local locations = shared.target and 'targets' or 'locations'

-- Skatt på alle butikk-kjøp, fordelt på bedriftene i data/tax.lua -- se den filen for config.
local ShopTax = lib.load('data.tax') or { enabled = false, rate = 0, distribution = {} }

-- Reads/writes tgg_banking_accounts directly instead of going through the Renewed-Banking
-- export: that export's getAccountMoney() turned out to serve a stale in-memory balance
-- whenever another resource (shift-faktura, shift_nav) writes the table directly with SQL,
-- as both already do -- confirmed live (export reported 1 861 Kr for an account the DB had
-- at 500 307 Kr). Direct SQL is the pattern shift-faktura/shift_nav already rely on, so it's
-- also the only one guaranteed to see money those write.
local function getBusinessAccount(job)
	local rows = MySQL.query.await([[
		SELECT iban, balance FROM tgg_banking_accounts
		WHERE type = 'business' AND closed = 0
		  AND (ownerId = ? OR ownerId = ? OR ownerId = ?)
		ORDER BY balance DESC
		LIMIT 1
	]], { job, 'society_' .. job, 'society:' .. job })

	return rows and rows[1] or nil
end

local function getBusinessBalance(job)
	local account = getBusinessAccount(job)
	return account and math.floor(tonumber(account.balance) or 0) or 0
end

local function removeBusinessBalance(job, amount)
	local account = getBusinessAccount(job)
	if not account then return false end

	return (MySQL.update.await([[
		UPDATE tgg_banking_accounts
		SET balance = balance - ?
		WHERE iban = ? AND balance >= ?
	]], { amount, account.iban, amount }) or 0) > 0
end

---Same insert-with-retry as shift-faktura's createCompanyAccountRow, so a business that
---has simply never been opened yet (no boss login, no invoice) still gets its tax share
---instead of silently losing it to a missing account row.
local function ensureBusinessAccount(job)
	local account = getBusinessAccount(job)
	if account then return account end

	for _ = 1, 10 do
		local iban = tostring(math.random(100000, 999999))
		local inserted = MySQL.insert.await([[
			INSERT IGNORE INTO tgg_banking_accounts
				(iban, ownerId, name, type, balance, color, settings)
			VALUES (?, ?, ?, 'business', 0, '#00A8FF', ?)
		]], { iban, job, job, json.encode({ hideBalance = false }) })

		if inserted and inserted > 0 then
			return getBusinessAccount(job)
		end
	end

	return getBusinessAccount(job)
end

local function addBusinessBalance(job, amount)
	local account = ensureBusinessAccount(job)
	if not account then return false end

	return (MySQL.update.await([[
		UPDATE tgg_banking_accounts
		SET balance = balance + ?
		WHERE iban = ?
	]], { amount, account.iban }) or 0) > 0
end

---Konkursrammede bedrifter (shift_management/server/sv_economy.lua) får ikke skatteandel;
---andelen deres forsvinner ut av økonomien i stedet for å gå til de andre.
local function isBankrupt(job)
	if GetResourceState('shift_management') ~= 'started' then return false end
	local ok, bankrupt = pcall(function() return exports.shift_management:IsBankrupt(job) end)
	return ok and bankrupt == true
end

---Splits `amount` across ShopTax.distribution by percentage (last entry absorbs the
---rounding remainder) and deposits each share into that job's business account.
---@param amount number
local function distributeShopTax(amount)
	if not ShopTax.enabled or amount <= 0 then return end

	local accounts = ShopTax.distribution or {}
	local allocated = 0

	for index, account in ipairs(accounts) do
		local share = index == #accounts and (amount - allocated)
			or math.floor(amount * ((tonumber(account.percent) or 0) / 100))
		allocated += share

		if share > 0 and not isBankrupt(account.job) then
			addBusinessBalance(account.job, share)
		end
	end
end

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
			businessPay = properties.businessPay,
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
		businessPay = shop.businessPay,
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

---Buys a whole cart of shop items in a single atomic transaction: every line is validated
---(stock, license, grade, weight, affordability) before anything is charged or given, so a
---player can never end up partially charged if a later line in the cart fails.
---@param source number
---@param data { items: { fromSlot: number, count: number }[], payment?: 'money' | 'bank' | 'business' }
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

	-- 'business' is only honoured when the shop opted in (businessPay = true) AND the player
	-- currently holds one of the shop's groups -- server.hasGroup returns that job's name, which
	-- doubles as the business account to charge. Anyone else silently falls back to 'money',
	-- same as an unrecognised payment value always has.
	local businessJob = shop.businessPay and shop.groups and server.hasGroup(playerInv, shop.groups) or nil
	local payment = (data.payment == 'business' and businessJob and 'business')
		or (data.payment == 'bank' and 'bank')
		or 'money'

	---@type { fromSlot: number, fromData: OxShopItem, fromItem: table, metadata: table, count: number, price: number, currency: string, useBank: boolean, useBusiness: boolean }[]
	local resolved = {}
	local currencyTotals = {}
	-- Bank and business payments go through native balances (server.getBankBalance /
	-- server.removeBankMoney, tgg_banking_accounts directly) rather than ox_inventory's
	-- item-based currency system, so they're tracked separately from currencyTotals.
	local bankTotal = 0
	local businessTotal = 0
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

		-- Items.Metadata's 2nd return value clamps to 1 for anything that can't share a single
		-- slot with identical metadata (non-stackable items, containers, identification) --
		-- that's the correct behaviour for Inventory.AddItem, which calls Items.Metadata once
		-- per slot in its own splitting loop, but it means that value can NEVER be used as "how
		-- many did the player actually buy": doing so silently charged for 1 and gave 1 no
		-- matter how many of a non-stackable item (e.g. snus) were requested. `count` (the real,
		-- stock-clamped quantity) is what must drive price, weight, and Inventory.AddItem below --
		-- AddItem's own loop is what actually splits a non-stackable count into separate slots.
		local metadata = Items.Metadata(playerInv, fromItem, fromData.metadata and table.clone(fromData.metadata) or {}, count)
		local currency = fromData.currency or 'money'
		local useBank = currency == 'money' and payment == 'bank'
		local useBusiness = currency == 'money' and payment == 'business'

		local price = count * fromData.price

		if useBusiness then
			businessTotal += price
		elseif useBank then
			bankTotal += price
		else
			currencyTotals[currency] = (currencyTotals[currency] or 0) + price
		end

		totalWeight += (fromItem.weight + (metadata?.weight or 0)) * count

		resolved[i] = {
			fromSlot = line.fromSlot,
			fromData = fromData,
			fromItem = fromItem,
			metadata = metadata,
			count = count,
			price = price,
			currency = currency,
			useBank = useBank,
			useBusiness = useBusiness,
		}
	end

	local canCarry = Inventory.CanCarryWeight(playerInv, totalWeight)

	if not canCarry then
		return false, false, { type = 'error', description = locale('cannot_carry') }
	end

	if businessTotal > 0 then
		if getBusinessBalance(businessJob) < businessTotal then
			return false, false, { type = 'error', description = locale('cannot_afford', math.groupdigits(businessTotal) .. ' Kr') }
		end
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
	local actualBusinessCharge = 0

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
			if line.useBusiness then
				actualBusinessCharge += line.price
			elseif line.useBank then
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

	if actualBusinessCharge > 0 then
		removeBusinessBalance(businessJob, actualBusinessCharge)
	end

	if actualBankCharge > 0 then
		server.removeBankMoney(playerInv, actualBankCharge, ('shop:%s'):format(shop.label))

		local phone = GetResourceState('shift_telefon') == 'started' and 'shift_telefon' or GetResourceState('lb-phone') == 'started' and 'lb-phone'
		if phone then
			exports[phone]:SendNotification(source, {
				title = 'Bank',
				content = ('Betalt %s kr %s'):format(math.groupdigits(actualBankCharge), shop.label),
				icon = 'https://cfx-nui-shift-faktura/ui/bank.jpg',
				sound = true,
			})
		end
	end

	local taxableTotal = (currencyTotals.money or 0) + actualBankCharge + actualBusinessCharge

	if taxableTotal > 0 then
		-- Ytelse: fordelingen er ~2 DB-spørringer per bedrift i data/tax.lua (20 i dag), kjørt
		-- etter hverandre. Den kjøres nå i egen tråd så kjøpet svarer klienten med en gang;
		-- samme beløp havner på samme kontoer, bare noen millisekunder etter kvitteringen.
		local taxAmount = math.floor(taxableTotal * (ShopTax.rate or 0))
		CreateThread(function() distributeShopTax(taxAmount) end)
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

	if actualBusinessCharge > 0 then
		amountParts[#amountParts + 1] = math.groupdigits(actualBusinessCharge) .. ' Kr (bedrift)'
	end

	local message = locale('cart_purchased', totalItemCount, table.concat(amountParts, ', '))

	if server.loglevel > 0 then
		lib.logger(playerInv.owner, 'buyItems', ('"%s" %s'):format(playerInv.label, message:lower()), ('shop:%s'):format(shop.label))
	end

	return true, { items = playerItems, shopItems = shopItems, weight = playerInv.weight }, { type = 'success', description = message }
end)

server.shops = Shops
