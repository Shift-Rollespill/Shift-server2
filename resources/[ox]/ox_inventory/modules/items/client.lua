if not lib then return end

local Items = require 'modules.items.shared' --[[@as table<string, OxClientItem>]]

local function sendDisplayMetadata(data)
    SendNUIMessage({
		action = 'displayMetadata',
		data = data
	})
end

--- use array of single key value pairs to dictate order
---@param metadata string | table<string, string> | table<string, string>[]
---@param value? string
local function displayMetadata(metadata, value)
	local data = {}

	if type(metadata) == 'string' then
        if not value then return end

        data = { { metadata = metadata, value = value } }
	elseif table.type(metadata) == 'array' then
		for i = 1, #metadata do
			for k, v in pairs(metadata[i]) do
				data[i] = {
					metadata = k,
					value = v,
				}
			end
		end
	else
		for k, v in pairs(metadata) do
			data[#data + 1] = {
				metadata = k,
				value = v,
			}
		end
	end

    if client.uiLoaded then
        return sendDisplayMetadata(data)
    end

    CreateThread(function()
        repeat Wait(100) until client.uiLoaded

        sendDisplayMetadata(data)
    end)
end

exports('displayMetadata', displayMetadata)

---@param _ table?
---@param name string?
---@return table?
local function getItem(_, name)
    if not name then return Items end

	if type(name) ~= 'string' then return end

    name = name:lower()

    if name:sub(0, 7) == 'weapon_' then
        name = name:upper()
    end

    return Items[name]
end

setmetatable(Items --[[@as table]], {
	__call = getItem
})

---@cast Items +fun(itemName: string): OxClientItem
---@cast Items +fun(): table<string, OxClientItem>

local function Item(name, cb)
	local item = Items[name]
	if item then
		if not item.client?.export and not item.client?.event then
			item.effect = cb
		end
	end
end

local ox_inventory = exports[shared.resource]
-----------------------------------------------------------------------------------------------
-- Clientside item use functions
-----------------------------------------------------------------------------------------------

Item('bandage', function(data, slot)
	local maxHealth = GetEntityMaxHealth(cache.ped)
	local health = GetEntityHealth(cache.ped)
	ox_inventory:useItem(data, function(data)
		if data then
			SetEntityHealth(cache.ped, math.min(maxHealth, math.floor(health + maxHealth / 16)))
			lib.notify({ description = 'You feel better already' })
		end
	end)
end)

Item('armour', function(data, slot)
	if GetPedArmour(cache.ped) < 100 then
		ox_inventory:useItem(data, function(data)
			if data then
				SetPlayerMaxArmour(PlayerData.id, 100)
				SetPedArmour(cache.ped, 100)
			end
		end)
	end
end)

client.parachute = false
Item('parachute', function(data, slot)
	if not client.parachute then
		ox_inventory:useItem(data, function(data)
			if data then
				local chute = `GADGET_PARACHUTE`
				SetPlayerParachuteTintIndex(PlayerData.id, -1)
				GiveWeaponToPed(cache.ped, chute, 0, true, false)
				SetPedGadget(cache.ped, chute, true)
				lib.requestModel(1269906701)
				client.parachute = {CreateParachuteBagObject(cache.ped, true, true), slot?.metadata?.type or -1}
				if slot.metadata.type then
					SetPlayerParachuteTintIndex(PlayerData.id, slot.metadata.type)
				end
			end
		end)
	end
end)

Item('phone', function(data, slot)
	local success, result = pcall(function()
		return exports.npwd:isPhoneVisible()
	end)

	if success then
		exports.npwd:setPhoneVisible(not result)
	end
end)

Item('clothing', function(data, slot)
	local metadata = slot.metadata

	if not metadata.drawable then return print('Clothing is missing drawable in metadata') end
	if not metadata.texture then return print('Clothing is missing texture in metadata') end

	if metadata.prop then
		if not SetPedPreloadPropData(cache.ped, metadata.prop, metadata.drawable, metadata.texture) then
			return print('Clothing has invalid prop for this ped')
		end
	elseif metadata.component then
		if not IsPedComponentVariationValid(cache.ped, metadata.component, metadata.drawable, metadata.texture) then
			return print('Clothing has invalid component for this ped')
		end
	else
		return print('Clothing is missing prop/component id in metadata')
	end

	ox_inventory:useItem(data, function(data)
		if data then
			metadata = data.metadata

			if metadata.prop then
				local prop = GetPedPropIndex(cache.ped, metadata.prop)
				local texture = GetPedPropTextureIndex(cache.ped, metadata.prop)

				if metadata.drawable == prop and metadata.texture == texture then
					return ClearPedProp(cache.ped, metadata.prop)
				end

				-- { prop = 0, drawable = 2, texture = 1 } = grey beanie
				SetPedPropIndex(cache.ped, metadata.prop, metadata.drawable, metadata.texture, false);
			elseif metadata.component then
				local drawable = GetPedDrawableVariation(cache.ped, metadata.component)
				local texture = GetPedTextureVariation(cache.ped, metadata.component)

				if metadata.drawable == drawable and metadata.texture == texture then
					return -- item matches (setup defaults so we can strip?)
				end

				-- { component = 4, drawable = 4, texture = 1 } = jeans w/ belt
				SetPedComponentVariation(cache.ped, metadata.component, metadata.drawable, metadata.texture, 0);
			end
		end
	end)
end)

Item('badge_fib', function(data, slot)
	local pos = GetEntityCoords(GetPlayerPed(-1))
    local rped = GetRandomPedAtCoord(pos['x'], pos['y'], pos['z'], 20.05, 20.05, 20.05, 6, _r)
	ox_inventory:useItem(data, function(data)
		if DoesEntityExist(rped) then
            TaskReactAndFleePed(rped, PlayerPedId())
        end
	end)
end)

Item('badge_lspd', function(data, slot)
	local pos = GetEntityCoords(GetPlayerPed(-1))
    local rped = GetRandomPedAtCoord(pos['x'], pos['y'], pos['z'], 20.05, 20.05, 20.05, 6, _r)
	ox_inventory:useItem(data, function(data)
		if DoesEntityExist(rped) then
            TaskReactAndFleePed(rped, PlayerPedId())
        end
	end)
end)

Item('badge_bcso', function(data, slot)
	local pos = GetEntityCoords(GetPlayerPed(-1))
    local rped = GetRandomPedAtCoord(pos['x'], pos['y'], pos['z'], 20.05, 20.05, 20.05, 6, _r)
	ox_inventory:useItem(data, function(data)
		if DoesEntityExist(rped) then
            TaskReactAndFleePed(rped, PlayerPedId())
        end
	end)
end)

Item('badge_lssd', function(data, slot)
	local pos = GetEntityCoords(GetPlayerPed(-1))
    local rped = GetRandomPedAtCoord(pos['x'], pos['y'], pos['z'], 20.05, 20.05, 20.05, 6, _r)
	ox_inventory:useItem(data, function(data)
		if DoesEntityExist(rped) then
            TaskReactAndFleePed(rped, PlayerPedId())
        end
	end)
end)

Item('cigarette', function(data, slot) -- Will lightly damage heath on use
	local maxHealth = GetEntityMaxHealth(cache.ped)
	local health = GetEntityHealth(cache.ped)
	ox_inventory:useItem(data, function(data)
		if data then
			SetEntityHealth(cache.ped, math.min(maxHealth, math.floor(health - maxHealth / 128)))
			lib.notify({ description = 'You feel better already' })
		end
	end)
end)

Item('cigar', function(data, slot) -- Will lightly damage heath on use
	local maxHealth = GetEntityMaxHealth(cache.ped)
	local health = GetEntityHealth(cache.ped)
	ox_inventory:useItem(data, function(data)
		if data then
			SetEntityHealth(cache.ped, math.min(maxHealth, math.floor(health - maxHealth / 128)))
			lib.notify({ description = 'You feel better already' })
		end
	end)
end)

Item('vape', function(data, slot)
    local ped = cache.ped
    local maxHealth = GetEntityMaxHealth(ped)
    local health = GetEntityHealth(ped)

    -- Optional: Load and play animation while vaping
    lib.requestAnimDict('amb@world_human_smoking@male@male_a@enter')
    TaskPlayAnim(ped, 'amb@world_human_smoking@male@male_a@enter', 'enter', 8.0, -8.0, -1, 49, 0, false, false, false)

    -- Show ox_lib progress bar
    local success = lib.progressBar({
        duration = 3500,
        label = 'Vaping...',
        useWhileDead = false,
        canCancel = true,
        disable = {
            move = true,
            car = true,
            combat = true
        },
        anim = {
            dict = 'amb@world_human_smoking@male@male_a@enter',
            clip = 'enter',
            flags = 49
        }
    })

    -- Stop animation and apply effect
    ClearPedTasks(ped)

    if success then
        SetEntityHealth(ped, math.min(maxHealth, math.floor(health - maxHealth / 128)))
        lib.notify({ description = 'You feel better already' })
    else
        lib.notify({ type = 'error', description = 'You cancelled the vape.' })
    end
end)

Item('bodyarmor_1', function(data, slot) -- Adds 30% of body armor
	if GetPedArmour(cache.ped) < 100 then
		ox_inventory:useItem(data, function(data)
			if data then
				SetPlayerMaxArmour(PlayerData.id, 100)
				SetPedArmour(cache.ped, 30)
			end
		end)
	end
end)

Item('bodyarmor_2', function(data, slot) -- Adds 60% of body armor
	if GetPedArmour(cache.ped) < 100 then
		ox_inventory:useItem(data, function(data)
			if data then
				SetPlayerMaxArmour(PlayerData.id, 100)
				SetPedArmour(cache.ped, 60)
			end
		end)
	end
end)

Item('bodyarmor_3', function(data, slot) -- Adds 100% of body armor
	if GetPedArmour(cache.ped) < 100 then
		ox_inventory:useItem(data, function(data)
			if data then
				SetPlayerMaxArmour(PlayerData.id, 100)
				SetPedArmour(cache.ped, 100)
			end
		end)
	end
end)


Item('raw_meat_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'raw_meat', 10)
        Inventory.RemoveItem(inventory, 'raw_meat_box', 1, nil, slot)
    end
end)

Item('lettuce_box_3', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'lettuce', 10)
        Inventory.RemoveItem(inventory, 'lettuce_box_3', 1, nil, slot)
    end
end)

Item('cucumber_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'cucumber', 10)
        Inventory.RemoveItem(inventory, 'cucumber_box', 1, nil, slot)
    end
end)

Item('dressing_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'dressing', 10)
        Inventory.RemoveItem(inventory, 'dressing_box', 1, nil, slot)
    end
end)

Item('avocado_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'avocado', 10)
        Inventory.RemoveItem(inventory, 'avocado_box', 1, nil, slot)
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

Item('tacopose_box', function(event, item, inventory, data, slot)
    if event == 'usedItem' then
        Inventory.AddItem(inventory, 'tacopose', 1)
        Inventory.RemoveItem(inventory, 'tacopose_box', 1, nil, slot)
    end
end)



-----------------------------------------------------------------------------------------------

exports('Items', function(item) return getItem(nil, item) end)
exports('ItemList', function(item) return getItem(nil, item) end)

return Items
