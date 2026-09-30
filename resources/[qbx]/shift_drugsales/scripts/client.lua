local Framework = require 'framework.client'

-- Lokal tilstand og tabeller.
local SoldPeds = {}
local CurrentZone = nil
local AllowedTarget = (not Config.ShouldToggleSelling)
local InitiateSellProgress = false
local Restricted = false
local TargetCreated = false
local TargetPeds = {}
local Trading = false

local function formatKroner(amount)
	local formatted = tostring(math.floor(tonumber(amount) or 0)):reverse():gsub('(%d%d%d)', '%1 '):reverse()
	return formatted:gsub('^ ', '') .. ' kr'
end

CreateThread(function()
	while true do
		if Trading then
			DisableAllControlActions(0)
			EnableControlAction(0, 1, true)
			EnableControlAction(0, 2, true)
			Wait(0)
		else
			Wait(500)
		end
	end
end)

local function createHandProp(model, ped, offset, rotation)
	if not IsModelInCdimage(model) or not IsModelValid(model) then
		if Config.Debug then print(('Ugyldig handelsprop %s, bruker reserveprop'):format(model)) end
		model = `prop_meth_bag_01`
	end
	if not IsModelInCdimage(model) or not IsModelValid(model) then return nil end
	lib.requestModel(model)
	local coords = GetEntityCoords(ped)
	local prop = CreateObject(model, coords.x, coords.y, coords.z, false, false, false)
	AttachEntityToEntity(prop, ped, GetPedBoneIndex(ped, 57005), offset.x, offset.y, offset.z,
		rotation.x, rotation.y, rotation.z, true, true, false, true, 1, true)
	SetModelAsNoLongerNeeded(model)
	return prop
end

local function playExchange(ped, item)
	if Trading or not DoesEntityExist(ped) then return false end
	Trading = true
	local player = cache.ped
	local handoffDuration = Config.Exchange.handoffDuration or 3000
	local props = {}

	lib.requestAnimDict('mp_common')
	TaskTurnPedToFaceEntity(ped, player, 1200)
	Wait(1200)
	FreezeEntityPosition(player, true)
	FreezeEntityPosition(ped, true)
	SetPedCanRagdoll(player, false)
	SetPedCanRagdoll(ped, false)

	local function startHandoffAnimation()
		TaskPlayAnim(player, 'mp_common', 'givetake2_a', 8.0, -8.0, handoffDuration, 50, 0.0, false, false, false)
		TaskPlayAnim(ped, 'mp_common', 'givetake2_a', 8.0, -8.0, handoffDuration, 50, 0.0, false, false, false)
	end

	local function waitMilliseconds(duration)
		local finishAt = GetGameTimer() + duration
		while GetGameTimer() < finishAt do Wait(25) end
	end

	-- Første naturlige animasjon: NPC-en gir pengene til spilleren.
	props.money = createHandProp(Config.Exchange.moneyProp, ped, vec3(0.10, 0.02, -0.02), vec3(-90.0, 0.0, 0.0))
	startHandoffAnimation()
	waitMilliseconds(handoffDuration * 0.5)
	if props.money and DoesEntityExist(props.money) then
		DetachEntity(props.money, true, true)
		AttachEntityToEntity(props.money, player, GetPedBoneIndex(player, 57005), 0.10, 0.02, -0.02,
			-90.0, 0.0, 0.0, true, true, false, true, 1, true)
	end
	waitMilliseconds(handoffDuration * 0.5)
	if props.money then DeleteEntity(props.money) end

	-- Andre naturlige animasjon: spilleren gir dopet til NPC-en.
	local drugModel = Config.Exchange.drugProps[item] or `prop_meth_bag_01`
	props.drug = createHandProp(drugModel, player, vec3(0.10, 0.02, -0.02), vec3(-90.0, 0.0, 0.0))
	startHandoffAnimation()
	waitMilliseconds(handoffDuration * 0.5)
	if props.drug and DoesEntityExist(props.drug) then
		DetachEntity(props.drug, true, true)
		AttachEntityToEntity(props.drug, ped, GetPedBoneIndex(ped, 57005), 0.10, 0.02, -0.02,
			-90.0, 0.0, 0.0, true, true, false, true, 1, true)
	end
	waitMilliseconds(handoffDuration * 0.5)
	if props.drug then DeleteEntity(props.drug) end

	ClearPedTasks(player)
	ClearPedTasks(ped)
	FreezeEntityPosition(player, false)
	FreezeEntityPosition(ped, false)
	SetPedCanRagdoll(player, true)
	SetPedCanRagdoll(ped, true)
	Trading = false
	return true
end

local function releasePed(ped)
	if not DoesEntityExist(ped) then return end
	FreezeEntityPosition(ped, false)
	SetPedCanRagdoll(ped, true)
	ClearPedTasks(ped)
	TaskWanderStandard(ped, 10.0, 10)
	SetPedAsNoLongerNeeded(ped)
end

-- Marker NPC-en som ferdig behandlet.
local function addSoldPed(entity)
    SoldPeds[entity] = true
end

-- Kontroller om NPC-en allerede er behandlet.
local function hasSoldPed(entity)
    return SoldPeds[entity] ~= nil
end

local function showSellMenu(ped, offer)
	InitiateSellProgress = true
	local title = ('%dx av %s for %s'):format(offer.amount, Framework:GetItemLabel(offer.item), formatKroner(offer.price))
	if Config.OxMenu then
		lib.registerMenu({
			id = 'caddrugsales_menu',
			title = title,
			position = 'top-right',
			onClose = function(keyPressed)
				if keyPressed then
					TriggerEvent('cad-drugsales:salesinitiate', { type = 'close', tped = ped })
				end
			end,
			options = {
				{label = 'Godta tilbudet', args = { type = 'buy', offer = offer, tped = ped }},
				{label = 'Foreslå en ny pris', args = { type = 'negotiate', offer = offer, tped = ped }},
				{label = 'Avslå tilbudet', args = { type = 'close', tped = ped }},
			}
		}, function(selected, scrollIndex, args)
			TriggerEvent('cad-drugsales:salesinitiate', args)
		end)
		lib.showMenu('caddrugsales_menu')
	else
		lib.registerContext({
			id = 'caddrugsales_menu',
			title = 'Tilbud mottatt',
			options = {
				{
					title = title,
					disabled = true,
				},
				{
					title = 'Godta tilbudet',
					icon = 'circle-check',
					onSelect = function()
						TriggerEvent('cad-drugsales:salesinitiate', { type = 'buy', offer = offer, tped = ped })
					end
				},
				{
					title = 'Foreslå en ny pris',
					icon = 'comments-dollar',
					onSelect = function()
						TriggerEvent('cad-drugsales:salesinitiate', { type = 'negotiate', offer = offer, tped = ped })
					end
				},
				{
					title = 'Avslå tilbudet',
					icon = 'circle-xmark',
					onSelect = function()
						TriggerEvent('cad-drugsales:salesinitiate', { type = 'close', tped = ped })
					end
				},
			}
		})
		lib.showContext('caddrugsales_menu')
	end
	SetTimeout(Config.SellTimeout*1000, function()
		if InitiateSellProgress then
			InitiateSellProgress = false
			if Config.OxMenu then lib.hideMenu() else lib.hideContext() end
			Framework:Notify("Du brukte for lang tid, så personen dro")
			releasePed(ped)
		end
	end)
end

local function initiateSell(ped)
	if not CurrentZone and not Config.SellAnywhere then return end
	local items = Framework:GetSellItems(CurrentZone)
	if not items then return end
	local sellAmt = Framework:GetRandomSell(CurrentZone)
	local randamt = math.random(sellAmt.min, sellAmt.max)
	local hasSold = false
	local foundItem = false
	for i=1, #items, 1 do
		Wait(200) -- don't change this
		local data = items[i]
		local amount = Framework:GetItemCount(data.item)
		if amount and amount > 0 then
			foundItem = true
				if randamt > amount then randamt = amount end
				local offer = lib.callback.await('cad-drugsales:prepareOffer', false, data.item, randamt)
				if offer then
					hasSold = true
					showSellMenu(ped, offer)
				end
				break
		end
	end
	if not hasSold then
		releasePed(ped)
		if foundItem then
			Framework:Notify('Tilbudet kunne ikke opprettes. Prøv igjen i salgssonen.')
			if Config.Debug then print('Serveren avviste tilbudet eller sonen') end
		else
			Framework:Notify('Personen var interessert, men du hadde ingen av varene de ønsket å kjøpe.')
			if Config.Debug then print('Du har ingen konfigurerte salgsvarer') end
		end
	end
end

-- Start samtalen med NPC-en.
local function InteractPed(ped)
	local Playerjob = Framework:GetCurrentJob()
	SetEntityAsMissionEntity(ped, true, true)
	TaskTurnPedToFaceEntity(ped, cache.ped, Config.SellTimeout*1000)
	Wait(1000)
	TaskStandStill(ped, 60000)
	if Playerjob.name == 'police' then
		Framework:Notify('De lokale vil ikke handle med politiet!')
		releasePed(ped)
		if Config.Debug then print('Politi ikke tillatt') end
		return
	end
	local percent = math.random(1, 100)
	if percent < Config.ChanceSell then
		initiateSell(ped)
	else
		if Config.Debug then print('Politiet har blitt varslet') end
		Framework:Notify('Kjøperen ringte politiet!')
		TaskUseMobilePhoneTimed(ped, 8000)
		Framework:PoliceAlert()
		SetTimeout(8000, function()
			releasePed(ped)
		end)
	end
end

-- Start et mulig gatesalg.
local function initiateSales(entity)
	local count = lib.callback.await('cad-drugsales:getCops', false)
	if count < Config.MinimumCops then
		Framework:Notify('Kjøperen er ikke interessert i å kjøpe nå!')
		if Config.Debug then print('Ikke nok politi på jobb') end
	else
		local isSoldtoPed = hasSoldPed(entity)
		if isSoldtoPed then Framework:Notify('Du har allerede snakket med denne personen') return false end
		addSoldPed(entity)
		InteractPed(entity)
		if Config.Debug then print('Narkosalg igangsatt, fortsetter med interaksjon') end
	end
end

-- Kontroller svartelistede NPC-modeller.
local function isPedBlacklisted(ped)
	local model = GetEntityModel(ped)
	for i = 1, #Config.BlacklistPeds do
		if model == GetHashKey(Config.BlacklistPeds[i]) then
			return true
		end
	end
	return false
end

local function canTarget(entity)
	if Trading or InitiateSellProgress or (not CurrentZone and not Config.SellAnywhere) or Restricted then return false end
	local isVehicle = Config.SellPedOnVehicle or not IsPedInAnyVehicle(entity, false)
	if not IsPedDeadOrDying(entity, false) and isVehicle and (GetPedType(entity)~=28) and (not IsPedAPlayer(entity)) and (not isPedBlacklisted(entity)) and not IsPedInAnyVehicle(cache.ped, false) then
		return true
	end
end

local function getPedTargetOption()
	return {
		name = 'drugTalkPed',
		label = 'Snakk',
		icon = 'fas fa-comments',
		distance = 4,
		promptOnly = true,
		action = function(entity)
			initiateSales(entity)
		end,
		onSelect = function(data)
			initiateSales(data.entity)
		end,
		canInteract = canTarget,
	}
end

-- Serverens tilpassede ox_target viser lokale entities, ikke globale ped-valg.
local function refreshLocalPedTargets()
	if Config.Target ~= 'ox' then return end

	local nearby = {}
	local playerCoords = GetEntityCoords(cache.ped)
	local handle, ped = FindFirstPed()
	local success = handle ~= -1

	while success do
		if ped ~= cache.ped and DoesEntityExist(ped) and #(GetEntityCoords(ped) - playerCoords) <= 12.0
			and canTarget(ped) and not hasSoldPed(ped) then
			nearby[ped] = true
			if not TargetPeds[ped] then
				Framework:AddLocalPed(ped, { getPedTargetOption() })
				TargetPeds[ped] = true
			end
		end
		success, ped = FindNextPed(handle)
	end

	EndFindPed(handle)

	for entity in pairs(TargetPeds) do
		if not nearby[entity] or not DoesEntityExist(entity) then
			Framework:RemoveLocalPed(entity, { 'drugTalkPed' })
			TargetPeds[entity] = nil
		end
	end
end

CreateThread(function()
	while true do
		if TargetCreated and Config.Target == 'ox' then
			refreshLocalPedTargets()
			Wait(500)
		else
			Wait(1000)
		end
	end
end)

-- Opprett target for NPC-er i salgssonen.
local function createTarget()
	if TargetCreated then return end
	TargetCreated = true

	if Config.Target == 'ox' then
		refreshLocalPedTargets()
		return
	end

	Framework:AddGlobalPed({
		{
			name = 'drugTalkPed',
			label = 'Snakk',
			icon = 'fas fa-comments',
			distance = 4,
			-- Hendelse for qb-target.
			action = function(entity)
				initiateSales(entity)
			end,
			-- Hendelse for ox_target.
			onSelect = function(data)
				local entity = data.entity
				initiateSales(entity)
			end,
			canInteract = canTarget,
		}
	})
	if Config.SellPedOnVehicle then
		Framework:AddGlobalVehicle({
			{
				name = 'drugTalkVehicle',
				label = 'Snakk',
				icon = 'fas fa-comments',
				-- Hendelse for qb-target.
				action = function(entity)
					local ped = GetPedInVehicleSeat(entity, -1)
					if ped == 0 then return end
					initiateSales(ped)
				end,
				-- Hendelse for ox_target.
				onSelect = function(data)
					local entity = data.entity
					local ped = GetPedInVehicleSeat(entity, -1)
					if ped == 0 then return end
					initiateSales(ped)
				end,
				canInteract = function(entity)
					local ped = GetPedInVehicleSeat(entity, -1)
					if ped == 0 then return false end
					return canTarget(ped)
				end,
			}
		})
	end
end
exports('CreateTarget', createTarget)

-- Fjern target fra NPC-er i salgssonen.
local function removeTarget()
	if not TargetCreated then return end
	TargetCreated = false

	if Config.Target == 'ox' then
		for entity in pairs(TargetPeds) do
			Framework:RemoveLocalPed(entity, { 'drugTalkPed' })
			TargetPeds[entity] = nil
		end
		return
	end

	Framework:RemoveGlobalPed({'Snakk', 'drugTalkPed'})
	if Config.SellPedOnVehicle then Framework:RemoveGlobalVehicle({'Snakk', 'drugTalkVehicle'}) end
end
exports('RemoveTarget', removeTarget)

-- Tillat eller sperr target, også inne i en salgssone.
local function IsTargetAllowed(value)
	AllowedTarget = value
end
exports('ToggleTarget', IsTargetAllowed)

-- Vis varsler sendt fra klienten eller serveren.
RegisterNetEvent('cad-drugsales:notify', function(msg)
	Framework:Notify(msg)
	if Config.Debug then print('Varsel:'..msg) end
end)

-- Behandle spillerens valg og send fullført handel til serveren.
RegisterNetEvent('cad-drugsales:salesinitiate', function(cad)
	if type(cad) ~= 'table' or not DoesEntityExist(cad.tped) then return end
	InitiateSellProgress = false
	if Config.OxMenu then lib.hideMenu() else lib.hideContext() end

	if cad.type == 'close' then
		Framework:Notify("Du avslo tilbudet")
		releasePed(cad.tped)
		return
	end

	if cad.type == 'negotiate' then
		local input = lib.inputDialog('Foreslå en ny pris', {
			{
				type = 'number',
				label = 'Ønsket totalpris i kroner',
				description = ('NPC-ens tilbud er %s'):format(formatKroner(cad.offer.price)),
				default = cad.offer.price,
				min = 1,
				required = true,
			}
		})

		if not input then
			releasePed(cad.tped)
			return
		end

		local result = lib.callback.await('cad-drugsales:negotiate', false, cad.offer.token, input[1])
		if not result or not result.accepted then
			if result and result.angry then
				Framework:Notify('NPC-en ble rasende av motbudet!')
				ClearPedTasksImmediately(cad.tped)
				FreezeEntityPosition(cad.tped, false)
				SetPedAsEnemy(cad.tped, true)
				TaskCombatPed(cad.tped, cache.ped, 0, 16)
			else
				Framework:Notify('NPC-en avslo motbudet')
				releasePed(cad.tped)
			end
			return
		end

		cad.offer.price = result.price
		Framework:Notify(('NPC-en godtok motbudet på %s'):format(formatKroner(result.price)))
	end

	if cad.type == 'buy' or cad.type == 'negotiate' then
		if playExchange(cad.tped, cad.offer.item) then
			TriggerServerEvent('cad-drugsales:initiatedrug', { token = cad.offer.token })
		end
		releasePed(cad.tped)
	end
end)

-- Slå gatesalg av eller på fra radialmenyen.
if Config.ShouldToggleSelling then
RegisterNetEvent('cad-drugsales:toggleselling', function()
	AllowedTarget = not AllowedTarget
	if AllowedTarget then
		createTarget()
		Framework:Notify("Salg aktivert")
	else
		removeTarget()
		Framework:Notify("Salg deaktivert")
	end
end)

Framework:AddRadial()

RegisterCommand('cornersell', function(source)
	TriggerEvent("cad-drugsales:toggleselling")
end, false)
TriggerEvent('chat:addSuggestion', '/cornersell', 'Slå gatesalg av eller på (kun i salgssoner)')
end

-- Opprett salgssoner.
if Config.SellAnywhere then
	if not Config.ShouldToggleSelling and Config.Target then
		createTarget()
	end
	for k, v in pairs(Config.RestrictedZones) do
		lib.zones.poly({
			points = v.points,
			thickness = v.thickness or 60.0,
			debug = Config.Debug,
			onEnter = function()
				Restricted = true
			end,
			onExit = function()
				Restricted = false
			end
		})
	end
else
for k, v in pairs(Config.SellZones) do
    lib.zones.poly({
		points = v.points,
		thickness = v.thickness or 60.0,
		debug = Config.Debug,
		onEnter = function()
			CurrentZone = v
			if not Config.ShouldToggleSelling and Config.Target then createTarget() end
			if Config.Debug then print("Target lagt til ["..k.."]") end
			if Config.Debug then print(json.encode(CurrentZone)) end
		end,
		onExit = function()
			if not CurrentZone then return end
			CurrentZone = nil
			if not Config.ShouldToggleSelling and Config.Target then removeTarget() end
			if Config.Debug then print("Target fjernet ["..k.."]") end
		end
	})
end
end

-- Vis 3D-tekst på NPC-er dersom target-systemet er deaktivert.
if not Config.Target then
CreateThread(function()
	local success = false
	while true do
		Wait(10)
		local handle, ped = FindFirstPed()
		repeat
			success, ped = FindNextPed(handle)
			if not cache.vehicle then
				if DoesEntityExist(ped) and canTarget(ped) then
					local myPos = GetEntityCoords(cache.ped)
					local pedPos = GetEntityCoords(ped)
					local distance = #(vec3(myPos.x, myPos.y, myPos.z)- vec3(pedPos.x, pedPos.y, pedPos.z))
					if distance < 2 and ped ~= cache.ped and not hasSoldPed(ped) then
						Framework:DrawText3D(pedPos.x, pedPos.y, pedPos.z, '[E] Snakk')
						if IsControlJustPressed(0, 38) then
							initiateSales(ped)
						end
					end
				end
			end
		until not success
		EndFindPed(handle)
	end
end)
end
