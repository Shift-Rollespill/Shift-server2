Framework = exports["qb-core"]:GetCoreObject()

Functions = {
	ShowHelpText = function(text, coords)
		AddTextEntry("zerio-cardealer", text)
		SetFloatingHelpTextWorldPosition(1, coords.x, coords.y, coords.z)
		SetFloatingHelpTextStyle(1, 1, 2, -1, 3, 0)
		BeginTextCommandDisplayHelp("zerio-cardealer")
		EndTextCommandDisplayHelp(2, false, false, -1)
	end,

	Open = function()
		Framework.Functions.TriggerCallback(
			"zerio-cardealer:server:getCars",
			function(result)
				local allow = false
				if Config.AllowDiscount ~= nil and type(Config.AllowDiscount) == "boolean" then
					allow = Config.AllowDiscount
				end

				OpenedIndex = CurrentIndex
				SetNuiFocus(true, true)
				SendNUIMessage({
					action = "open",

					data = {
						categories = result,
						label = Config.Positions[CurrentIndex].label,
						job = Config.Positions[CurrentIndex].job,
						allowdiscount = allow,
					},
				})
			end,
			Config.Positions[CurrentIndex].job,
			Config.Positions[CurrentIndex].categories,
			Config.Positions[CurrentIndex].customname
		)
	end,

	GeneratePlate = function()
		local space = ""
		if Config.PlateUseSpace then
			space = " "
		end
		local plate = ""
		for i = 1, Config.PlateFirstString do
			plate = plate .. string.upper(string.char(math.random(97, 122)))
		end
		plate = plate .. space
		for i = 1, Config.PlateLastString do
			plate = plate .. tonumber(math.random(1, 9))
		end
		return plate
	end,

	AddVehicleKeys = function(veh, plate, model)
		TriggerEvent("vehiclekeys:client:SetOwner", plate)
		TriggerEvent("mh-vehiclekeyitem:client:CreateVehicleOwnerKey", veh)
		TriggerServerEvent(
			"qb-vehiclekeys:server:BuyVehicle",
			plate,
			GetLabelText(GetDisplayNameFromVehicleModel(GetEntityModel(veh)))
		)
		TriggerServerEvent("vehiclekeys:server:givekey", plate, model)
		TriggerServerEvent("qb-vehiclekeys:server:AddVehicleKey", plate, model)
		TriggerServerEvent("gutso-vehiclekeys:server:AddVehicleKey", plate, veh)
		if GetResourceState("mk_vehiclekeys") == "started" then
			exports["mk_vehiclekeys"]:AddKey(veh)
		end
		if GetResourceState("qs-vehiclekeys") == "started" then
			exports["qs-vehiclekeys"]:GiveKeys(plate, model)
		end
		if GetResourceState("r_vehiclelocks") == "started" then
			exports["r_vehiclelocks"]:SetVehicleOwner(veh)
			exports["r_vehiclelocks"]:AddVehicleKeys(veh)
		end

		if GetResourceState("vrp-autocare") == "started" then
			exports["vrp-autocare"]:SetupVehicleData(plate)
		end
		if GetResourceState("vrp-vehiclekeys") == "started" then
			exports["vrp-vehiclekeys"]:SetVehicleKeys(plate, true, false)
		end
		if GetResourceState("cd_garage") == "started" then
			TriggerEvent("cd_garage:AddKeys", exports["cd_garage"]:GetPlate(veh))
		end
	end,

	SetFuel = function(veh, amount)
		if GetResourceState("LegacyFuel") == "started" then
			exports["LegacyFuel"]:SetFuel(veh, amount)
		end
		if GetResourceState("if-fuel") == "started" then
			exports["if-fuel"]:SetFuel(veh, amount)
		end

		if GetResourceState("vrp-fuel") == "started" then
			exports["vrp-fuel"]:SetFuelLevel(veh, Framework.Functions.GetPlate(veh), 100, false)
		end
	end,

	RemoveVehicleKeys = function(veh, plate, model)
		TriggerServerEvent("qb-vehiclekeys:server:RemoveKey", plate)
		TriggerEvent("mh-vehiclekeyitem:client:DeleteKey", plate)
		if GetResourceState("qs-vehiclekeys") == "started" then
			exports["qs-vehiclekeys"]:RemoveKeys(plate, model)
		end
	end,

	ShowcaseMenu = function()
		Framework.Functions.TriggerCallback("zerio-cardealer:server:getshowcasecars", function(result)
			OpenedIndex = CurrentIndex
			SetNuiFocus(true, true)
			SendNUIMessage({
				action = "openshowcase",

				data = {
					cars = result,
					job = Config.Positions[CurrentIndex].job,
					label = Config.Positions[CurrentIndex].label,
				},
			})
		end, Config.Positions[CurrentIndex].job, Config.Positions[CurrentIndex].customname)
	end,

	CatalogueMenu = function()
		Framework.Functions.TriggerCallback(
			"zerio-cardealer:server:getcataloguecars",
			function(result)
				OpenedIndex = CurrentIndex
				SetNuiFocus(true, true)
				SendNUIMessage({
					action = "opencatalogue",

					data = {
						label = Config.Positions[CurrentIndex].label,
						job = Config.Positions[CurrentIndex].job,
						cars = result,
					},
				})
			end,
			Config.Positions[CurrentIndex].job,
			Config.Positions[CurrentIndex].categories,
			Config.Positions[CurrentIndex].customname
		)
	end,

	TestdriveMenu = function()
		Framework.Functions.TriggerCallback(
			"zerio-cardealer:server:gettestdrivedata",
			function(result)
				OpenedIndex = CurrentIndex
				SetNuiFocus(true, true)
				SendNUIMessage({
					action = "opentestdrive",

					data = {
						label = Config.Positions[CurrentIndex].label,
						job = Config.Positions[CurrentIndex].job,
						cars = result.cars,
						players = result.players,
					},
				})
			end,
			Config.Positions[CurrentIndex].job,
			Config.Positions[CurrentIndex].categories,
			Config.Positions[CurrentIndex].customname
		)
	end,

	OpenAdminMenu = function()
		OpenedIndex = CurrentIndex
		SetNuiFocus(true, true)
		SendNUIMessage({ action = "openadminmenu", data = {} })
	end,

	ChangeDuty = function()
		TriggerServerEvent("QBCore:ToggleDuty")
	end,

	Close = function()
		OpenedIndex = nil
		SendNUIMessage({ action = "close" })
	end,
}
