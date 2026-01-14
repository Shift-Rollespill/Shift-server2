if not lib then return end

-- server.lua
local ox = exports.ox_inventory

RegisterNetEvent('sunflower:useBox', function()
    local src = source
    if not src or src == 0 then return end

    print(('[sunflower] useBox triggered by %s'):format(src))

    -- 1) Prøv GetItemCount (finnes i nyere ox_inventory)
    local count = nil
    if ox.GetItemCount then
        local ok, res = pcall(function() return ox:GetItemCount(src, 'sunflower_oil_box') end)
        if ok then count = res end
    end

    -- 2) Fallback: Search('count', ...)
    if not count and ox.Search then
        local ok, res = pcall(function() return ox:Search(src, 'count', 'sunflower_oil_box') end)
        if ok then count = res end
    end

    -- 3) Siste fallback: GetItem (kan returnere et table med count)
    if not count and ox.GetItem then
        local ok, res = pcall(function() return ox:GetItem(src, 'sunflower_oil_box', nil, true) end)
        if ok and type(res) == 'table' and res.count then count = res.count end
    end

    count = tonumber(count) or 0
    print(('[sunflower] player %s has %s boxes'):format(src, count))

    if count <= 0 then
        -- valgfritt: gi spiller beskjed (bruk din notify-funksjon)
        TriggerClientEvent('ox_lib:notify', src, {type = 'error', description = 'Du har ingen solsikkeolje-boks.'})
        return
    end

    -- Fjern boksen (RemoveItem returnerer success, response)
    local okRemove, removeResp = ox:RemoveItem(src, 'sunflower_oil_box', 1)
    if not okRemove then
        print(('[sunflower] failed to remove box for %s: %s'):format(src, tostring(removeResp)))
        TriggerClientEvent('ox_lib:notify', src, {type = 'error', description = 'Kunne ikke fjerne boksen.'})
        return
    end

    -- Gi olje (AddItem kan returnere success, response)
    local okAdd, addResp = ox:AddItem(src, 'sunflower_oil', 10)
    if not okAdd then
        print(('[sunflower] failed to add oil for %s: %s - attempting rollback'):format(src, tostring(addResp)))
        -- rollback: prøv å gi tilbake boksen (best effort)
        local okRollback, rbResp = ox:AddItem(src, 'sunflower_oil_box', 1)
        if not okRollback then
            print(('[sunflower] rollback failed for %s: %s'):format(src, tostring(rbResp)))
        end
        TriggerClientEvent('ox_lib:notify', src, {type = 'error', description = 'Kunne ikke gi solsikkeolje.'})
        return
    end

    -- Succes
    TriggerClientEvent('ox_lib:notify', src, {type = 'success', description = 'Du åpnet boksen og fikk solsikkeolje.'})
    print(('[sunflower] success: %s got 10 sunflower_oil'):format(src))
end)


local Items = {}
local ItemList = require 'modules.items.shared' --[[@as table<string, OxServerItem>]]
local Utils = require 'modules.utils.server'

TriggerEvent('ox_inventory:itemList', ItemList)

Items.containers = require 'modules.items.containers'

-- Possible metadata when creating garbage
local trash = {
	{description = 'A discarded burger carton.', weight = 50, image = 'trash_burger'},
	{description = 'An empty soda can.', weight = 20, image = 'trash_can'},
	{description = 'A mouldy piece of bread.', weight = 70, image = 'trash_bread'},
	{description = 'An empty chips bag.', weight = 5, image = 'trash_chips'},
	{description = 'A slightly used pair of panties.', weight = 20, image = 'panties'},
	{description = 'An old rolled up newspaper.', weight = 200, image = 'WEAPON_ACIDPACKAGE'},
}

---@param _ table?
---@param name string?
---@return table?
local function getItem(_, name)
    if not name then return ItemList end

	if type(name) ~= 'string' then return end

    name = name:lower()

    if name:sub(0, 7) == 'weapon_' then
        name = name:upper()
    end

    return ItemList[name]
end

setmetatable(Items --[[@as table]], {
	__call = getItem
})

---@cast Items +fun(itemName: string): OxServerItem
---@cast Items +fun(): table<string, OxServerItem>

-- Support both names
exports('Items', function(item) return getItem(nil, item) end)
exports('ItemList', function(item) return getItem(nil, item) end)

local Inventory

CreateThread(function()
	Inventory = require 'modules.inventory.server'

    if not lib then return end

	if shared.framework == 'esx' then
		local success, items = pcall(MySQL.query.await, 'SELECT * FROM items')

		if success and items and next(items) then
			local dump = {}
			local count = 0

			for i = 1, #items do
				local item = items[i]

				if not ItemList[item.name] then
					item.close = item.closeonuse == nil and true or item.closeonuse
					item.stack = item.stackable == nil and true or item.stackable
					item.description = item.description
					item.weight = item.weight or 0
					dump[i] = item
					count += 1
				end
			end

			if table.type(dump) ~= "empty" then
				local file = {string.strtrim(LoadResourceFile(shared.resource, 'data/items.lua'))}
				file[1] = file[1]:gsub('}$', '')

				---@todo separate into functions for reusability, properly handle nil values
				local itemFormat = [[

	[%q] = {
		label = %q,
		weight = %s,
		stack = %s,
		close = %s,
		description = %q
	},
]]
				local fileSize = #file

				for _, item in pairs(dump) do
					if not ItemList[item.name] then
						fileSize += 1

						local itemStr = itemFormat:format(item.name, item.label, item.weight, item.stack, item.close, item.description and json.encode(item.description) or 'nil')
						-- temporary solution for nil values
						itemStr = itemStr:gsub('[%s]-[%w]+ = "?nil"?,?', '')
						file[fileSize] = itemStr
						ItemList[item.name] = item
					end
				end

				file[fileSize+1] = '}'

				SaveResourceFile(shared.resource, 'data/items.lua', table.concat(file), -1)
				shared.info(count, 'items have been copied from the database.')
				shared.info('You should restart the resource to load the new items.')
			end

			shared.info('Database contains', #items, 'items.')
		end

		Wait(500)
	end

	local count = 0

	Wait(1000)

	for _ in pairs(ItemList) do
		count += 1
	end

	shared.info(('Inventory has loaded %d items'):format(count))
	collectgarbage('collect') -- clean up from initialisation
	shared.ready = true
end)

local function GenerateText(num)
	local str
	repeat str = {}
		for i = 1, num do str[i] = string.char(math.random(65, 90)) end
		str = table.concat(str)
	until str ~= 'POL' and str ~= 'EMS'
	return str
end

local function GenerateSerial(text)
	if text and text:len() > 3 then
		return text
	end

	return ('%s%s%s'):format(math.random(100000,999999), text == nil and GenerateText(3) or text, math.random(100000,999999))
end

local function setItemDurability(item, metadata)
	local degrade = item.degrade

	if degrade then
		metadata.durability = os.time()+(degrade * 60)
		metadata.degrade = degrade
	elseif item.durability then
		metadata.durability = 100
	end

	return metadata
end

local TriggerEventHooks = require 'modules.hooks.server'

---@param inv inventory
---@param item OxServerItem
---@param metadata any
---@param count number
---@return table, number
---Generates metadata for new items being created through AddItem, buyItem, etc.
function Items.Metadata(inv, item, metadata, count)
	if type(inv) ~= 'table' then inv = Inventory(inv) end
	if not item.weapon then metadata = not metadata and {} or type(metadata) == 'string' and {type=metadata} or metadata end
	if not count then count = 1 end

	---@cast metadata table<string, any>

	if item.weapon then
		if type(metadata) ~= 'table' then metadata = {} end
		if not metadata.durability then metadata.durability = 100 end
		if not metadata.ammo and item.ammoname then metadata.ammo = 0 end
		if not metadata.components then metadata.components = {} end

		if metadata.registered ~= false and (metadata.ammo or item.name == 'WEAPON_STUNGUN') then
			local registered = type(metadata.registered) == 'string' and metadata.registered or inv?.player?.name
			metadata.registered = registered
			metadata.serial = GenerateSerial(metadata.serial)
		end

		if item.hash == `WEAPON_PETROLCAN` or item.hash == `WEAPON_HAZARDCAN` or item.hash == `WEAPON_FERTILIZERCAN` or item.hash == `WEAPON_FIREEXTINGUISHER` then
			metadata.ammo = metadata.durability
		end
	else
		local container = Items.containers[item.name]

		if container then
			count = 1
			metadata.container = metadata.container or GenerateText(3)..os.time()
			metadata.size = container.size
		elseif not next(metadata) then
			if item.name == 'identification' then
				count = 1
				metadata = {
					type = inv.player.name,
					description = locale('identification', (inv.player.sex) and locale('male') or locale('female'), inv.player.dateofbirth)
				}
			elseif item.name == 'garbage' then
				local trashType = trash[math.random(1, #trash)]
				metadata.image = trashType.image
				metadata.weight = trashType.weight
				metadata.description = trashType.description
			end
		end

		if not metadata.durability then
			metadata = setItemDurability(ItemList[item.name], metadata)
		end
	end

	if count > 1 and not item.stack then
		count = 1
	end

	local response = TriggerEventHooks('createItem', {
		inventoryId = inv and inv.id,
		metadata = metadata,
		item = item,
		count = count,
	})

	if type(response) == 'table' then
		metadata = response
	end

	if metadata.imageurl and Utils.IsValidImageUrl then
		if Utils.IsValidImageUrl(metadata.imageurl) then
			Utils.DiscordEmbed('Valid image URL', ('Created item "%s" (%s) with valid url in "%s".\n%s\nid: %s\nowner: %s'):format(metadata.label or item.label, item.name, inv.label, metadata.imageurl, inv.id, inv.owner, metadata.imageurl), metadata.imageurl, 65280)
		else
			Utils.DiscordEmbed('Invalid image URL', ('Created item "%s" (%s) with invalid url in "%s".\n%s\nid: %s\nowner: %s'):format(metadata.label or item.label, item.name, inv.label, metadata.imageurl, inv.id, inv.owner, metadata.imageurl), metadata.imageurl, 16711680)
			metadata.imageurl = nil
		end
	end

	return metadata, count
end

---@param metadata table<string, any>
---@param item OxServerItem
---@param name string
---@param ostime number
---Validate (and in some cases convert) item metadata when an inventory is being loaded.
function Items.CheckMetadata(metadata, item, name, ostime)
	if metadata.bag then
		metadata.container = metadata.bag
		metadata.size = Items.containers[name]?.size or {5, 1000}
		metadata.bag = nil
	end

	local durability = metadata.durability

	if durability then
		if durability < 0 or durability > 100 and ostime >= durability then
			metadata.durability = 0
		end
	else
		metadata = setItemDurability(item, metadata)
	end

	if item.weapon then
		if metadata.components then
			if table.type(metadata.components) == 'array' then
				for i = #metadata.components, 1, -1 do
					if not ItemList[metadata.components[i]] then
						table.remove(metadata.components, i)
					end
				end
			else
				local components = {}
				local size = 0

				for _, component in pairs(metadata.components) do
					if component and ItemList[component] then
						size += 1
						components[size] = component
					end
				end

				metadata.components = components
			end
		end

		if metadata.serial and item.throwable then
			metadata.serial = nil
		end

		if metadata.specialAmmo and type(metadata.specialAmmo) ~= 'string' then
			metadata.specialAmmo = nil
		end
	end

	return metadata
end

---Update item durability, and call `Inventory.RemoveItem` if it was removed from decay.
---@param inv OxInventory
---@param slot SlotWithItem
---@param item OxServerItem
---@param value? number
---@param ostime? number
---@return boolean? removed
function Items.UpdateDurability(inv, slot, item, value, ostime)
    local durability = slot.metadata.durability or value

    if not durability then return end

    if value then
        durability = value
    elseif ostime and durability > 100 and ostime >= durability then
        durability = 0
    end

    if item.decay and durability == 0 then
        return Inventory.RemoveItem(inv, slot.name, slot.count, nil, slot.slot)
    end

    if slot.metadata.durability == durability then return end

    inv.changed = true
    slot.metadata.durability = durability

    inv:syncSlotsWithClients({
        {
            item = slot,
            inventory = inv.id
        }
    }, true)
end

---@deprecated
---Use the 'ox_inventory:usedItem' event or the 'usingItem' or 'buyItem' hooks
local function Item(name, cb)
	local item = ItemList[name]

	if item and not item.cb then
		item.cb = cb
	end
end

-----------------------------------------------------------------------------------------------
-- Serverside item functions
-----------------------------------------------------------------------------------------------

-- Item('testburger', function(event, item, inventory, slot, data)
-- 	if event == 'usingItem' then
-- 		if Inventory.GetItem(inventory, item, inventory.items[slot].metadata, true) > 0 then
-- 			-- if we return false here, we can cancel item use
-- 			return {
-- 				inventory.label, event, 'external item use poggies'
-- 			}
-- 		end

-- 	elseif event == 'usedItem' then
-- 		print(('%s just ate a %s from slot %s'):format(inventory.label, item.label, slot))

-- 	elseif event == 'buying' then
-- 		print(data.id, data.coords, json.encode(data.items[slot], {indent=true}))
-- 	end
-- end)

-- Pizza
Item('box_pizza_chs', function(event, item, inventory, data, slot)
	if event == 'usedItem' then
    	Inventory.AddItem(inventory, 'pizza_chs', 8)
	end
end)

Item('box_pizza_pep', function(event, item, inventory, data, slot)
	if event == 'usedItem' then
    	Inventory.AddItem(inventory, 'pizza_pep', 8)
	end
end)

Item('box_pizza_msh', function(event, item, inventory, data, slot)
	if event == 'usedItem' then
    	Inventory.AddItem(inventory, 'pizza_msh', 8)
	end
end)

Item('box_pizza_mgt', function(event, item, inventory, data, slot)
	if event == 'usedItem' then
    	Inventory.AddItem(inventory, 'pizza_mgt', 8)
	end
end)

Item('box_pizza_dmt', function(event, item, inventory, data, slot)
	if event == 'usedItem' then
    	Inventory.AddItem(inventory, 'pizza_dmt', 8)
	end
end)


-- Sunflower oil
Item('sunflower_oil_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'sunflower_oil', 10)
        Inventory.RemoveItem(inventory, 'sunflower_oil_box', 1, nil, slot)
    end
end)

-- Frozen fries
Item('frozen_fries_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'frozen_fries', 10)
        Inventory.RemoveItem(inventory, 'frozen_fries_box', 1, nil, slot)
    end
end)

-- Ham
Item('ham_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'rawham', 10)
        Inventory.RemoveItem(inventory, 'ham_box', 1, nil, slot)
    end
end)
--pizza_box_box
Item('pizza_box_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'pizza_box', 10)
        Inventory.RemoveItem(inventory, 'pizza_box_box', 1, nil, slot)
    end
end)

-- Rucola
Item('rucola_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'rucola', 10)
        Inventory.RemoveItem(inventory, 'rucola_box', 1, nil, slot)
    end
end)

-- Sausage
Item('sausage_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'sausage', 10)
        Inventory.RemoveItem(inventory, 'sausage_box', 1, nil, slot)
    end
end)

-- Tomato
Item('tomato_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'tomato', 10)
        Inventory.RemoveItem(inventory, 'tomato_box', 1, nil, slot)
    end
end)

-- Tuna
Item('tuna_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'tuna', 10)
        Inventory.RemoveItem(inventory, 'tuna_box', 1, nil, slot)
    end
end)

-- Wurstel
Item('wurstel_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'wurstel', 10)
        Inventory.RemoveItem(inventory, 'wurstel_box', 1, nil, slot)
    end
end)

-- Artichoke
Item('artichoke_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'artichoke', 10)
        Inventory.RemoveItem(inventory, 'artichoke_box', 1, nil, slot)
    end
end)

-- Basil
Item('basil_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'basil', 10)
        Inventory.RemoveItem(inventory, 'basil_box', 1, nil, slot)
    end
end)


-- Tomatos (plural item)
Item('tomatos_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'tomatos', 10)
        Inventory.RemoveItem(inventory, 'tomatos_box', 1, nil, slot)
    end
end)

-- Dough
Item('dough_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'dough', 10)
        Inventory.RemoveItem(inventory, 'dough_box', 1, nil, slot)
    end
end)

-- Fries pizza
Item('fries_pizza_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'fries_pizza', 10)
        Inventory.RemoveItem(inventory, 'fries_pizza_box', 1, nil, slot)
    end
end)

-- Lettuce 1
Item('lettuce_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'lettuce', 10)
        Inventory.RemoveItem(inventory, 'lettuce_box', 1, nil, slot)
    end
end)



-- Mushroom
Item('mushroom_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'mushroom', 10)
        Inventory.RemoveItem(inventory, 'mushroom_box', 1, nil, slot)
    end
end)

-- Olive
Item('olive_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'olive', 10)
        Inventory.RemoveItem(inventory, 'olive_box', 1, nil, slot)
    end
end)

-- Onion
Item('onion_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'onion', 10)
        Inventory.RemoveItem(inventory, 'onion_box', 1, nil, slot)
    end
end)

-- Patty
Item('patty_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'patty', 10)
        Inventory.RemoveItem(inventory, 'patty_box', 1, nil, slot)
    end
end)

-- Pepper
Item('pepper_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'pepper', 10)
        Inventory.RemoveItem(inventory, 'pepper_box', 1, nil, slot)
    end
end)

-- Pepperoni
Item('pepperoni_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'pepperoni', 10)
        Inventory.RemoveItem(inventory, 'pepperoni_box', 1, nil, slot)
    end
end)

-- Bacon
Item('bacon_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'bacon', 10)
        Inventory.RemoveItem(inventory, 'bacon_box', 1, nil, slot)
    end
end)

-- Pickle
Item('pickle_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'pickle', 10)
        Inventory.RemoveItem(inventory, 'pickle_box', 1, nil, slot)
    end
end)

-- Chips
Item('chips_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'chips', 10)
        Inventory.RemoveItem(inventory, 'chips_box', 1, nil, slot)
    end
end)

-- Chocolate
Item('chocolate_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'chocolate', 10)
        Inventory.RemoveItem(inventory, 'chocolate_box', 1, nil, slot)
    end
end)

-- Cubasil
Item('cubasil_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'cubasil', 10)
        Inventory.RemoveItem(inventory, 'cubasil_box', 1, nil, slot)
    end
end)

-- Lemon
Item('lemon_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'lemon', 10)
        Inventory.RemoveItem(inventory, 'lemon_box', 1, nil, slot)
    end
end)

Item('mintleaf_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'mintleaf', 10)
        Inventory.RemoveItem(inventory, 'mintleaf_box', 1, nil, slot)
    end
end)

-- Lime
Item('lime_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'lime', 10)
        Inventory.RemoveItem(inventory, 'lime_box', 1, nil, slot)
    end
end)

-- Meat
Item('meat_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'meat', 10)
        Inventory.RemoveItem(inventory, 'meat_box', 1, nil, slot)
    end
end)

-- Mint
Item('mint_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'mint', 10)
        Inventory.RemoveItem(inventory, 'mint_box', 1, nil, slot)
    end
end)

-- Nachos
Item('nachos_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'nachos', 10)
        Inventory.RemoveItem(inventory, 'nachos_box', 1, nil, slot)
    end
end)

-- Orange
Item('orange_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'orange', 10)
        Inventory.RemoveItem(inventory, 'orange_box', 1, nil, slot)
    end
end)

-- Peach
Item('peach_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'peach', 10)
        Inventory.RemoveItem(inventory, 'peach_box', 1, nil, slot)
    end
end)

-- Potatoes
Item('potatoes_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'potatoes', 10)
        Inventory.RemoveItem(inventory, 'potatoes_box', 1, nil, slot)
    end
end)

-- Strawberry
Item('strawberry_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'strawberry', 10)
        Inventory.RemoveItem(inventory, 'strawberry_box', 1, nil, slot)
    end
end)

Item('cheddar_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'cheddar', 10)
        Inventory.RemoveItem(inventory, 'cheddar_box', 1, nil, slot)
    end
end)

Item('chips_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'chips', 10)
        Inventory.RemoveItem(inventory, 'chips_box', 1, nil, slot)
    end
end)

Item('chocolate_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'chocolate', 10)
        Inventory.RemoveItem(inventory, 'chocolate_box', 1, nil, slot)
    end
end)


Item('lemon_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'lemon', 10)
        Inventory.RemoveItem(inventory, 'lemon_box', 1, nil, slot)
    end
end)

Item('lettuce_box_2', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'lettuce_2', 10)
        Inventory.RemoveItem(inventory, 'lettuce_box_2', 1, nil, slot)
    end
end)

Item('lime_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'lime', 10)
        Inventory.RemoveItem(inventory, 'lime_box', 1, nil, slot)
    end
end)

Item('meat_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'meat', 10)
        Inventory.RemoveItem(inventory, 'meat_box', 1, nil, slot)
    end
end)

Item('mint_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'mint', 10)
        Inventory.RemoveItem(inventory, 'mint_box', 1, nil, slot)
    end
end)

Item('nachos_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'nachos', 10)
        Inventory.RemoveItem(inventory, 'nachos_box', 1, nil, slot)
    end
end)

Item('orange_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'orange', 10)
        Inventory.RemoveItem(inventory, 'orange_box', 1, nil, slot)
    end
end)

Item('peach_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'peach', 10)
        Inventory.RemoveItem(inventory, 'peach_box', 1, nil, slot)
    end
end)

Item('potatoes_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'potatoes', 10)
        Inventory.RemoveItem(inventory, 'potatoes_box', 1, nil, slot)
    end
end)

Item('strawberry_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'strawberry', 10)
        Inventory.RemoveItem(inventory, 'strawberry_box', 1, nil, slot)
    end
end)

Item('blueberry_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'blueberry', 10)
        Inventory.RemoveItem(inventory, 'blueberry_box', 1, nil, slot)
    end
end)

Item('boba_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'boba', 10)
        Inventory.RemoveItem(inventory, 'boba_box', 1, nil, slot)
    end
end)

Item('burger-milk_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'milk', 10)
        Inventory.RemoveItem(inventory, 'burger-milk_box', 1, nil, slot)
    end
end)

Item('burger-onion_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'burger-onion', 10)
        Inventory.RemoveItem(inventory, 'burger-onion_box', 1, nil, slot)
    end
end)

Item('flour_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'flour', 10)
        Inventory.RemoveItem(inventory, 'flour_box', 1, nil, slot)
    end
end)

Item('matcha_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'matcha', 10)
        Inventory.RemoveItem(inventory, 'matcha_box', 1, nil, slot)
    end
end)

Item('noodles_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'noodles', 10)
        Inventory.RemoveItem(inventory, 'noodles_box', 1, nil, slot)
    end
end)

Item('nori_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'nori', 10)
        Inventory.RemoveItem(inventory, 'nori_box', 1, nil, slot)
    end
end)

Item('orange_cat_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'orange_cat', 10)
        Inventory.RemoveItem(inventory, 'orange_cat_box', 1, nil, slot)
    end
end)

Item('rice_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'rice', 10)
        Inventory.RemoveItem(inventory, 'rice_box', 1, nil, slot)
    end
end)

Item('sake_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'sake', 10)
        Inventory.RemoveItem(inventory, 'sake_box', 1, nil, slot)
    end
end)

Item('strawberry_cat_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'strawberry_cat', 10)
        Inventory.RemoveItem(inventory, 'strawberry_cat_box', 1, nil, slot)
    end
end)

Item('sugar_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'sugar', 10)
        Inventory.RemoveItem(inventory, 'sugar_box', 1, nil, slot)
    end
end)

Item('tofu_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'tofu', 10)
        Inventory.RemoveItem(inventory, 'tofu_box', 1, nil, slot)
    end
end)

Item('motor_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'i4_engine', 10)
        Inventory.AddItem(inventory, 'v6_engine', 10)
        Inventory.AddItem(inventory, 'v8_engine', 10)
        Inventory.AddItem(inventory, 'v12_engine', 10)
        Inventory.AddItem(inventory, 'manual_gearbox', 10)

        Inventory.RemoveItem(inventory, 'motor_box', 1, nil, slot)
    end
end)

Item('drivetrain_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'awd_drivetrain', 10)
        Inventory.AddItem(inventory, 'rwd_drivetrain', 10)
        Inventory.AddItem(inventory, 'fwd_drivetrain', 10)

        Inventory.AddItem(inventory, 'slick_tyres', 10)
        Inventory.AddItem(inventory, 'semi_slick_tyres', 10)
        Inventory.AddItem(inventory, 'offroad_tyres', 10)
        Inventory.AddItem(inventory, 'vehicle_wheels', 10)

        Inventory.RemoveItem(inventory, 'drivetrain_box', 1, nil, slot)
    end
end)

Item('ev_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'ev_motor', 10)
        Inventory.AddItem(inventory, 'ev_battery', 10)
        Inventory.AddItem(inventory, 'ev_coolant', 10)

        Inventory.RemoveItem(inventory, 'ev_box', 1, nil, slot)
    end
end)

Item('tuning_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'turbocharger', 10)
        Inventory.AddItem(inventory, 'drift_tuning_kit', 10)
        Inventory.AddItem(inventory, 'performance_part', 10)

        --Inventory.AddItem(inventory, 'nitrous_bottle', 10)
       -- Inventory.AddItem(inventory, 'empty_nitrous_bottle', 10)
       Inventory.AddItem(inventory, 'nitrous_install_kit', 10)

        Inventory.RemoveItem(inventory, 'tuning_box', 1, nil, slot)
    end
end)

Item('service_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'engine_oil', 10)
        Inventory.AddItem(inventory, 'air_filter', 10)
        Inventory.AddItem(inventory, 'spark_plug', 10)
        Inventory.AddItem(inventory, 'brakepad_replacement', 10)
        Inventory.AddItem(inventory, 'suspension_parts', 10)
        Inventory.AddItem(inventory, 'clutch_replacement', 10)
        Inventory.AddItem(inventory, 'tyre_replacement', 10)
        Inventory.AddItem(inventory, 'ceramic_brakes', 10)

        Inventory.AddItem(inventory, 'cleaning_kit', 10)
        Inventory.AddItem(inventory, 'repair_kit', 10)
        Inventory.AddItem(inventory, 'duct_tape', 10)

        Inventory.RemoveItem(inventory, 'service_box', 1, nil, slot)
    end
end)

Item('cosmetic_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'cosmetic_part', 10)
        Inventory.AddItem(inventory, 'respray_kit', 10)
        Inventory.AddItem(inventory, 'stancing_kit', 10)
        Inventory.AddItem(inventory, 'lighting_controller', 10)
        Inventory.AddItem(inventory, 'extras_kit', 10)
        Inventory.AddItem(inventory, 'tyre_smoke_kit', 10)

        Inventory.RemoveItem(inventory, 'cosmetic_box', 1, nil, slot)
    end
end)

Item('kontroll_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'mechanic_tablet', 10)

        Inventory.RemoveItem(inventory, 'kontroll_box', 1, nil, slot)
    end
end)

Item('raw_meat_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'raw_meat', 10)
        Inventory.RemoveItem(inventory, 'raw_meat_box', 1, nil, slot)
    end
end)

Item('meat_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'raw_meat', 10)
        Inventory.RemoveItem(inventory, 'meat_box', 1, nil, slot)
    end
end)

Item('lettuce_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'lettuce', 10)
        Inventory.RemoveItem(inventory, 'lettuce_box', 1, nil, slot)
    end
end)

Item('cucumber_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'cucumber', 10)
        Inventory.RemoveItem(inventory, 'cucumber_box', 1, nil, slot)
    end
end)

Item('avocado_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'avocado', 10)
        Inventory.RemoveItem(inventory, 'avocado_box', 1, nil, slot)
    end
end)

Item('dressing_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'dressing', 10)
        Inventory.RemoveItem(inventory, 'dressing_box', 1, nil, slot)
    end
end)

Item('tortilla_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'tortilla', 10)
        Inventory.RemoveItem(inventory, 'tortilla_box', 1, nil, slot)
    end
end)

Item('taco_shell_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'taco_shell', 10)
        Inventory.RemoveItem(inventory, 'taco_shell_box', 1, nil, slot)
    end
end)

Item('cheese_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'cheese', 10)
        Inventory.RemoveItem(inventory, 'cheese_box', 1, nil, slot)
    end
end)

Item('taco_chips_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'taco_chips', 10)
        Inventory.RemoveItem(inventory, 'taco_chips_box', 1, nil, slot)
    end
end)

Item('chicken_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'chicken', 10)
        Inventory.RemoveItem(inventory, 'chicken_box', 1, nil, slot)
    end
end)

Item('box_racing', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'usb_racing', 10)
        Inventory.RemoveItem(inventory, 'box_racing', 1, nil, slot)
    end
end)


-----------------------------------------------------------------------------------------------

return Items
