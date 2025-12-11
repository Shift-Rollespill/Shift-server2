local config = require('config')
lib.locale()


CreateThread(function()
	for elevatorName, elevatorFloors in pairs(config.elevators) do
		for index, floor in pairs(elevatorFloors) do
			local string = tostring(elevatorName .. index)
			local info = {
				elevator = elevatorName,
				floortitle = index
			}
			if config.useTarget then
				exports.ox_target:addBoxZone({
					coords = vec3(floor.coords.x, floor.coords.y, floor.coords.z),
					size = vec3(3, 3, 3),
					rotation = floor.heading,
					debug = drawZones,
					options = {
						{
							name = string,
							icon = config.targeticon,
							label = "Bruk heis",
							onSelect = function()
								TriggerEvent("shift_elevator:showOptions", info)
							end
						}
					}
				})
			else
				CreateThread(function()
					while true do
						Wait(0)
						local playerCoords = GetEntityCoords(PlayerPedId())
						local distance = #(playerCoords - floor.coords)
						if distance < config.viewdistance then
							Draw3DText(floor.coords.x, floor.coords.y, floor.coords.z + 1.0, config.text)
							if IsControlJustPressed(0, 38) then
								TriggerEvent("shift_elevator:showOptions", info)
							end
						end
					end
				end)
			end
		end
	end
end)


RegisterNetEvent("shift_elevator:showOptions", function(data)
    local elevator = {}
    local PlayerData = nil

    if config.useQBCore then
        QBCore = exports["qb-core"]:GetCoreObject()
        PlayerData = QBCore.Functions.GetPlayerData()
    end

	if config.elevators and config.elevators[data.elevator] then
		for index, floor in pairs(config.elevators[data.elevator]) do
			table.insert(elevator, {
				title = floor.floortitle,
				description = floor.label,
				disabled = isDisabled(index, floor, data),
				onSelect = function()
					TriggerEvent("shift_elevator:UseElevator", floor)
				end
			})
		end
		lib.registerContext({
			id = 'mainMenu',
			options = elevator,
			title = data.elevator,
			position = 'top-right',
		}) 
		lib.showContext('mainMenu')
	end
end)


RegisterNetEvent("shift_elevator:UseElevator", function(arg)
    local floor = arg
    local ped = PlayerPedId()

    ExecuteCommand(config.animation)
    Wait(2000)
    ExecuteCommand('e c')
    DoScreenFadeOut(100)
    Wait(1000)
    SetEntityCoords(ped, floor.coords.x, floor.coords.y, floor.coords.z)
    SetEntityHeading(ped, floor.heading)
    local client = GetPlayerServerId(PlayerId())
    Wait(100)
	lib.progressBar({
		duration = config.journeytime,
		label = "Tar heis til " .. floor.floortitle,
		useWhileDead = false,
		canCancel = false,
	})
    DoScreenFadeIn(1500)
    TriggerServerEvent("InteractSound_SV:PlayWithinDistance", 10, config.interactSound, 0.2)
    lib.notify({
        title = "Heis",
        description = "Du er på " .. floor.floortitle,
        type = "success"
    })
end)


function isDisabled(index, floor, data)
    local PlayerData = nil

    if config.useQBCore then
        PlayerData = QBCore.Functions.GetPlayerData()
        if index == data.floortitle then
            return true
        end
        local hasJob = false
        if floor.joblock ~= nil and next(floor.joblock) then
            for jobName, gradeLevel in pairs(floor.joblock) do
                if PlayerData.job.name == jobName and PlayerData.job.grade.level >= gradeLevel and PlayerData.job.onduty then
                    hasJob = true
                    break
                end
            end
        end
        local hasItem = false
        if floor.itemlock ~= nil and next(floor.itemlock) then
            for _, itemName in ipairs(floor.itemlock) do
                if exports.ox_inventory:Search("count", itemName) > 0 then
                    hasItem = true
                    break
                end
            end
        end
        if floor.joblock == nil and floor.itemlock == nil then
            return false
        end
        return not (hasJob or hasItem)
    else 
        PlayerData = ESX.GetPlayerData()
        if index == data.floortitle then
            return true
        end
        local hasJob = false
        if floor.joblock ~= nil and next(floor.joblock) then
            for jobName, gradeLevel in pairs(floor.joblock) do
                if PlayerData.job.name == jobName and PlayerData.job.grade >= gradeLevel then
                    hasJob = true
                    break
                end
            end
        end
        local hasItem = false
        if floor.itemlock ~= nil and next(floor.itemlock) then
            for _, itemName in ipairs(floor.itemlock) do
                if exports.ox_inventory:Search("count", itemName) > 0 then
                    hasItem = true
                    break
                end
            end
        end
        if floor.joblock == nil then
            return false
        end
        return not (hasJob or hasItem)
    end
end

local showing = false

CreateThread(function()
    while true do
        Wait(0)

        local ped = PlayerPedId()
        local pCoords = GetEntityCoords(ped)

        for elevatorName, floors in pairs(config.elevators) do
            for _, floor in ipairs(floors) do
                local dist = #(pCoords - floor.coords)

                if dist < config.viewdistance then
                    if not config.useTarget then
                        if not showing then
                            lib.showTextUI(config.text)
                            showing = true
                        end

                        if IsControlJustReleased(0, 38) then
                            TriggerEvent("shift_elevator:openElevatorMenu", elevatorName)
                        end
                    end
                else
                    if showing then
                        lib.hideTextUI()
                        showing = false
                    end
                end
            end
        end
    end
end)


function Draw3DText(x, y, z, text)
    SetDrawOrigin(x, y, z, 0)
    SetTextFont(4)
    SetTextProportional(1)
    lib.showTextUI(config.text)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry("STRING")
    SetTextCentre(1)
    AddTextComponentString(text)
    DrawText(0.0, 0.0)
    ClearDrawOrigin()
end
