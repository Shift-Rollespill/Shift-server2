local QBCore = exports['qb-core']:GetCoreObject()
local CurrentTest, CurrentVehicle, CurrentCheckPoint, DriveErrors = nil, nil, 0, 0
local LastCheckPoint, CurrentBlip, CurrentZoneType, IsAboveSpeedLimit, LastVehicleHealth = -1, nil, nil, false, nil

-- START TEORI
function StartTheoryTest()
    CurrentTest = 'theory'
    SendNUIMessage({ openQuestion = true })
    SetNuiFocus(true, true)
    SetNuiFocusKeepInput(true)
end

function StopTheoryTest(success)
    CurrentTest = nil
    SendNUIMessage({ openQuestion = false })
    SetNuiFocus(false)
    SetNuiFocusKeepInput(false)

    if success then
        -- 📌 Lagre teori som bestått i metadata
        local ok = lib.callback.await('drivingschool:setTeoriPassed', false)
        if not ok then
            QBCore.Functions.Notify("Kunne ikke lagre teoriprøven!", "error")
            return
        end

        QBCore.Functions.Notify("Bestått teoriprøven! Start oppkjøringen nå.", "success", 5000)
        StartDriveTest('b')
    else
        QBCore.Functions.Notify("Strøket på teoriprøven", "error")
    end
end

-- Create Blips
CreateThread(function()
	local blip = AddBlipForCoord(Config.Zones.DMVSchool.Pos.x, Config.Zones.DMVSchool.Pos.y, Config.Zones.DMVSchool.Pos.z)
	SetBlipSprite(blip, 380)
	SetBlipDisplay(blip, 4)
	SetBlipScale(blip, 0.7)
	SetBlipColour(blip, 1) -- Endret fra 0.8 til 0 (heltall)
	SetBlipAsShortRange(blip, true)

	BeginTextCommandSetBlipName("STRING")
	AddTextComponentString('Statens vegvesen')
	EndTextCommandSetBlipName(blip)
end)


CreateThread(function()
    while true do
        if CurrentTest == 'theory' then
            DisableControlAction(0, 1, true)  -- Look left/right
            DisableControlAction(0, 2, true)  -- Look up/down
            DisableControlAction(0, 106, true) -- Vehicle mouse override
            DisableControlAction(0, 142, true) -- Melee attack
            DisableControlAction(0, 22, true)  -- Jump
            DisableControlAction(0, 24, true)  -- Attack
            DisableControlAction(0, 25, true)  -- Aim
            DisableControlAction(0, 37, true)  -- Weapon wheel
            DisableControlAction(0, 44, true)  -- Cover
            DisablePlayerFiring(PlayerPedId(), true)
            Wait(1)
        else
            Wait(500)
        end
    end
end)

-- NUI callbacks
function SetCurrentZoneType(type)
	CurrentZoneType = type
end

RegisterNUICallback('question', function(data, cb)
	SendNUIMessage({ openSection = 'question' })
	cb()
end)

RegisterNUICallback('close', function(data, cb)
	StopTheoryTest(true)
	cb()
end)

RegisterNUICallback('kick', function(data, cb)
	StopTheoryTest(false)
	cb()
end)

-- OPPKJØRING
function StartDriveTest(class)
    local testType = class or 'b'
    local model = Config.VehicleByLicense[testType] or Config.VehicleByLicense['b']
    local coords = { x = -1069.53, y = -1250.93, z = 5.13, h = 120.59 }
    local plate = Config.PlateText .. math.random(10000, 99999)

    QBCore.Functions.SpawnVehicle(model, function(vehicle)
        SetVehicleNumberPlateText(vehicle, plate)
        SetEntityHeading(vehicle, coords.h)

        if Config.FuelScript == 'cdn-fuel' then
            Entity(vehicle).state.fuel = 100
        else
            exports[Config.FuelScript]:SetFuel(vehicle, 100.0)
        end

        TaskWarpPedIntoVehicle(PlayerPedId(), vehicle, -1)
        TriggerEvent("vehiclekeys:client:SetOwner", QBCore.Functions.GetPlate(vehicle))
        SetVehicleEngineOn(vehicle, true, true)
        SetVehicleDirtLevel(vehicle, 0)
        SetVehicleUndriveable(vehicle, false)
        WashDecalsFromVehicle(vehicle, 1.0)

        CurrentTest = 'drive'
        CurrentCheckPoint, DriveErrors, IsAboveSpeedLimit = 0, 0, false
        CurrentVehicle, LastVehicleHealth = vehicle, GetEntityHealth(vehicle)
        CurrentZoneType, LastCheckPoint = 'residence', -1
    end, coords, true)
end


-- BETALING OG LISENS
function ConfirmAndStartAdvancedTest(class, cost)
    local input = lib.alertDialog({
        header = 'Bekreft betaling',
        content = ('Denne testen koster %s kr. Vil du fortsette?'):format(cost),
        centered = true,
        cancel = true
    })

    if input == 'confirm' then
        local hasMoney = lib.callback.await('drivingschool:canAfford', false, cost)
        if not hasMoney then
            lib.notify({ title = 'Ikke nok penger', description = 'Du har ikke råd til denne oppkjøringen.', type = 'error' })
            return
        end

        local success = lib.callback.await('drivingschool:payAndSetLicense', false, class, cost)
        if success then
            QBCore.Functions.Notify("Starter oppkjøring for klasse " .. class:upper(), "success")
            StartDriveTest(class)
        end
    end
end

CreateThread(function()
	while true do
		if CurrentTest == 'drive' then
			local playerPed = PlayerPedId()
			local coords = GetEntityCoords(playerPed)
			local nextCheckPoint = CurrentCheckPoint + 1

			if not Config.CheckPoints[nextCheckPoint] then
				if DoesBlipExist(CurrentBlip) then
					RemoveBlip(CurrentBlip)
				end
				CurrentTest = nil
				QBCore.Functions.Notify("Driving Test Complete", "error")
				StopDriveTest(DriveErrors < Config.MaxErrors)
			else
				if CurrentCheckPoint ~= LastCheckPoint then
					if DoesBlipExist(CurrentBlip) then
						RemoveBlip(CurrentBlip)
					end
					CurrentBlip = AddBlipForCoord(Config.CheckPoints[nextCheckPoint].Pos.x, Config.CheckPoints[nextCheckPoint].Pos.y, Config.CheckPoints[nextCheckPoint].Pos.z)
					SetBlipRoute(CurrentBlip, 1)
					LastCheckPoint = CurrentCheckPoint
				end

				local distance = GetDistanceBetweenCoords(coords, Config.CheckPoints[nextCheckPoint].Pos.x, Config.CheckPoints[nextCheckPoint].Pos.y, Config.CheckPoints[nextCheckPoint].Pos.z, true)

				if distance <= 100.0 then
					DrawMarker(1, Config.CheckPoints[nextCheckPoint].Pos.x, Config.CheckPoints[nextCheckPoint].Pos.y, Config.CheckPoints[nextCheckPoint].Pos.z, 0.0, 0.0, 0.0, 0, 0.0, 0.0, 1.5, 1.5, 1.5, 102, 204, 102, 100, false, true, 2, false, false, false, false)
				end

				if distance <= 3.0 then
					Config.CheckPoints[nextCheckPoint].Action(playerPed, CurrentVehicle, SetCurrentZoneType)
					CurrentCheckPoint = CurrentCheckPoint + 1
				end
			end
			Wait(0)
		else
			Wait(500)
		end
	end
end)

CreateThread(function()
	while true do
		if CurrentTest == 'drive' then
			local playerPed = PlayerPedId()
			if IsPedInAnyVehicle(playerPed, false) then
				local vehicle = GetVehiclePedIsIn(playerPed, false)
				local speed = GetEntitySpeed(vehicle) * Config.SpeedMultiplier
				local tooMuchSpeed = false

				for k, v in pairs(Config.SpeedLimits) do
					if CurrentZoneType == k and speed > v then
						tooMuchSpeed = true
						if not IsAboveSpeedLimit then
							DriveErrors = DriveErrors + 1
							IsAboveSpeedLimit = true
							QBCore.Functions.Notify("Rolig på pedalen!", "error")
							QBCore.Functions.Notify("Feil - " .. DriveErrors .. " / " .. Config.MaxErrors, "error")
						end
					end
				end

				if not tooMuchSpeed then
					IsAboveSpeedLimit = false
				end

				local health = GetEntityHealth(vehicle)
				if health < LastVehicleHealth then
					DriveErrors = DriveErrors + 1
					QBCore.Functions.Notify("Ikke kræsj så mye!", "error")
					LastVehicleHealth = health
					Wait(1500) -- avoid stacking faults
				end
			end
			Wait(10)
		else
			Wait(500)
		end
	end
end)

-- KJØRETEST STOPP
function StopDriveTest(success)
    if success then
        lib.notify({ title = 'Oppkjøring bestått!', type = 'success' })
        
        if CurrentVehicle then
            local model = GetEntityModel(CurrentVehicle)
            if model == GetHashKey(Config.VehicleByLicense.a) then
                TriggerServerEvent('gg-drivingschool:setLicenseA')
            elseif model == GetHashKey(Config.VehicleByLicense.d) then
                TriggerServerEvent('gg-drivingschool:setLicenseD')
            elseif model == GetHashKey(Config.VehicleByLicense.C) then
                TriggerServerEvent('gg-drivingschool:setLicenseC')
            else
                TriggerServerEvent('gg-drivingschool:setLicenseB')
            end
        end
    else
        lib.notify({ title = 'Du strøk på oppkjøring.', type = 'error' })
    end

    SetEntityCoords(PlayerPedId(), Config.startingped.x, Config.startingped.y, Config.startingped.z)
    SetEntityHeading(PlayerPedId(), Config.startingped.w)
    CurrentTest = nil
end



RegisterNetEvent('drivingtest:start', function()
    local hasItem = false

    if Config.Inventory == 'ox' then
        hasItem = exports.ox_inventory:Search('count', 'driver_license') >= 1
    elseif Config.Inventory == 'qb' then
        hasItem = QBCore.Functions.HasItem('driver_license')
    end

    if hasItem then
        QBCore.Functions.Notify("Du har allerede førerkort!", "error")
        return
    end

    local cost = Config.TestCost or 10000
    local canAfford = lib.callback.await('drivingschool:canAfford', false, cost)
    if not canAfford then
        lib.notify({ title = 'Feil', description = ('Du trenger %s kr for å ta teoriprøven.'):format(cost), type = 'error' })
        return
    end

    lib.callback.await('gg-drivingschool:payment')
end)

RegisterNetEvent('gg-drivingschool:paymentSuccess', function()
    StartTheoryTest()
end)

RegisterNetEvent('drivingtest:selectNextTest', function()
    lib.registerContext({
        id = 'next_license_menu',
        title = 'Utvid førerkort',
        options = {
            {
                title = 'Motorsykkel – 5000 kr',
                icon = 'fas fa-motorcycle',
                onSelect = function()
                    ConfirmAndStartAdvancedTest('a', 5000)
                end
            },
            {
                title = 'Buss – 8000 kr',
                icon = 'fas fa-bus',
                onSelect = function()
                    ConfirmAndStartAdvancedTest('d', 8000)
                end
            },
                        {
                title = 'Lastebil – 12000 kr',
                icon = 'fas fa-truck',
                onSelect = function()
                    ConfirmAndStartAdvancedTest('c', 12000)
                end
            }
        }
    })
    lib.showContext('next_license_menu')
end)

exports.ox_target:addSphereZone({
    coords = vec3(-1093.62, -1277.77, 5.91),
    radius = 1.5,
    options = {
        {
            name = 'dmv_menu',
            label = 'Teori',
            icon = 'fas fa-id-card',
            canInteract = function()
                return not IsPedInAnyVehicle(PlayerPedId(), false)
            end,
            onSelect = function()
                lib.showContext('driving_school_menu')
            end
        }
    }
})



RegisterNetEvent('gg-drivingschool:client:confirmLicenseReplace', function(data)
    local choice = lib.alertDialog({
        header = 'Erstatt førerkort?',
        content = ('Du har nå tilgang til nye klasser:\n**%s**\n\nVil du betale 700 kr for å oppdatere førerkortet ditt?'):format(data.type),
        centered = true,
        cancel = true
    })

    if choice == 'confirm' then
        local ok = lib.callback.await('gg-drivingschool:server:ReplaceLicense', false, data)
        if ok then
            lib.notify({ title = 'Førerkort oppdatert', type = 'success' })
        else
            lib.notify({ title = 'Du har ikke råd til å kjøpe nytt førerkort.', type = 'error' })
        end
    else
        lib.notify({ title = 'Avbrutt', type = 'info' })
    end
end)

-- PED + MENY
CreateThread(function()
    local startmodel = `cs_carbuyer`
    RequestModel(startmodel)
    while not HasModelLoaded(startmodel) do Wait(10) end

    local ped = CreatePed(0, startmodel, Config.startingped.x, Config.startingped.y, Config.startingped.z - 1.0, Config.startingped.w, false, false)
    TaskStartScenarioInPlace(ped, 'WORLD_HUMAN_CLIPBOARD', true)
    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)

    exports.ox_target:addLocalEntity(ped, {
        {
            name = 'dmv_menu',
            label = 'Åpne meny',
            icon = 'fas fa-clipboard',
            onSelect = function()
                lib.showContext('driving_school_menu')
            end
        },
		{
			name = 'get_license',
			label = 'Hent førerkort',
			icon = 'fas fa-id-card',
			canInteract = function()
				local licenses = lib.callback.await('drivingschool:test:checkLicenses', false)
				-- Sjekk at minst én relevant lisens er fullført
				return licenses and (
					(licenses.teori and licenses.b) or 
					(licenses.a) or 
					(licenses.d)
				)
			end,
			onSelect = function()
				lib.callback.await('gg-drivingschool:server:GetLicense', false)
			end
		}
		,		
        {
            name = 'expand_licenses',
            label = 'Ta utvidet førerkort',
            icon = 'fas fa-car',
            canInteract = function()
                local licenses = lib.callback.await('drivingschool:test:checkLicenses', false)
                return licenses and licenses.b
            end,
            onSelect = function()
                TriggerEvent('drivingtest:selectNextTest')
            end
        }
    })

    lib.registerContext({
        id = 'driving_school_menu',
        title = 'Statens Vegvesen',
        options = {
            {
                title = 'Ta teori prøven',
                icon = 'fas fa-book',
                onSelect = function()
                    TriggerEvent('drivingtest:start')
                end
            }
        }
    })
end)

-- KOMMANDOER
RegisterCommand('giLisenser', function()
    TriggerServerEvent('drivingschool:test:giveLicenses')
end, false)

RegisterCommand('sjekkLisenser', function()
    lib.callback('drivingschool:test:checkLicenses', false, function(licenses)
        if not licenses then
            lib.notify({ title = 'Feil', description = 'Fant ingen metadata', type = 'error' })
            return
        end

        local message = '📋 Dine lisenser:\n'
        for k, v in pairs(licenses) do
            message = message .. string.format('• %s: %s\n', k, v and '✔️' or '❌')
        end

        lib.notify({ title = 'Lisensstatus', description = message, duration = 7000 })
    end)
end, false)


	
	RegisterCommand('nullstillLisenser', function()
		local src = source
		local Player = QBCore.Functions.GetPlayer(src)
		if not Player then return end
	
		Player.Functions.SetMetaData('licences', {})
		TriggerClientEvent('QBCore:Notify', src, 'Alle lisenser nullstilt', 'success')
	end, false)
	
	RegisterNetEvent('gg-drivingschool:client:confirmLicenseReplace', function(data)
		lib.print.debug('[DEBUG] Mottatt forespørsel om kort-oppdatering:')
		lib.print.debug(json.encode(data))
	
		local choice = lib.alertDialog({
			header = 'Erstatt førerkort?',
			content = ('Du har nå tilgang til nye klasser:\n**%s**\n\nVil du betale 700 kr for å oppdatere førerkortet ditt?'):format(data.type),
			centered = true,
			cancel = true
		})
	
		if choice == 'confirm' then
			local ok = lib.callback.await('gg-drivingschool:server:ReplaceLicense', false, data)
			lib.print.debug('[DEBUG] ReplaceLicense callback svar:', ok)
	
			if ok then
				lib.notify({ title = 'Førerkort oppdatert', type = 'success' })
			else
				lib.notify({ title = 'Du har ikke råd til å kjøpe nytt førerkort.', type = 'error' })
			end
		else
			lib.print.debug('[DEBUG] Bruker avbrøt utskifting')
			lib.notify({ title = 'Avbrutt', type = 'info' })
		end
	end)

	

	
	