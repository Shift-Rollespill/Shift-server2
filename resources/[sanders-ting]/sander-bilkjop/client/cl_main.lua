---@type table
QBCore = exports['qb-core']:GetCoreObject()
local Player = QBCore.Functions.GetPlayerData() or {}
local pedDealers = {}

local function spawnDealers()
    for _, dealer in ipairs(Config.Dealers) do
        local spawnType = dealer.spawnType or "ped"
        local model = dealer.model
        local entity

        if spawnType == "none" then
            print("🚫 Skipper spawning av " .. dealer.name)
        else
            lib.requestModel(model)

            if spawnType == "ped" then
                entity = CreatePed(0, model, dealer.coords.xyz, dealer.coords.w, false, true)
                SetEntityInvincible(entity, true)
                SetBlockingOfNonTemporaryEvents(entity, true)
                FreezeEntityPosition(entity, true)
            elseif spawnType == "prop" then
                entity = CreateObject(model, dealer.coords.xyz, false, true, true)
                FreezeEntityPosition(entity, true)
            end

            if entity and DoesEntityExist(entity) then
                print("✅ Entity spawnet for: " .. dealer.name)
                table.insert(pedDealers, {
                    entity = entity,
                    entityType = spawnType,
                    group = dealer.group,
                    groupType = dealer.groupType,
                    spawnCoords = dealer.spawnCoords,
                    key = dealer.key
                })
            else
                print("❌ FEIL: Klarte ikke å spawne " .. dealer.name)
            end
        end
    end
end



local function registerDealerTargets()
    local Player = QBCore.Functions.GetPlayerData()
    if not Player then return end

    for _, dealer in ipairs(pedDealers) do
        local match = false
        if dealer.groupType == "job" and Player.job.name == dealer.group then
            match = true
        elseif dealer.groupType == "gang" and Player.gang and Player.gang.name == dealer.group then
            match = true
        elseif dealer.group == false then
            match = true
        end

        if match then
            exports.ox_target:addLocalEntity(dealer.entity, {
                {
                    name = "car_dealer_" .. dealer.key,
                    label = "Snakk med bilforhandler",
                    icon = "fa-solid fa-car",
                    event = "custom:openDealerMenu",
                    args = {
                        spawnCoords = dealer.spawnCoords,
                        dealerKey = dealer.key
                    }
                }
            })
        end
    end
end



-- 🌐 Player loaded event
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    CreateThread(function()
        Wait(5000)
        registerDealerTargets()
    end)
end)

-- 🌐 Script startet etter at spilleren er logget inn
CreateThread(function()
    Wait(5000)
    local Player = QBCore.Functions.GetPlayerData()
    if Player and Player.job then
        registerDealerTargets()
    end
end)

-- 📜 Åpner bilforhandler-meny
RegisterNetEvent("custom:openDealerMenu", function(data)
    local spawnCoords = data.args.spawnCoords
    local dealerKey = data.args.dealerKey
    openDealerMenu(spawnCoords, dealerKey)
end)

-- 📋 Viser meny for kjøretøy som matcher dealer
function openDealerMenu(spawnCoords, dealerKey)
    local options = {}
    local Player = QBCore.Functions.GetPlayerData()
    local data = Config.Vehicles[dealerKey]

    if data then
        local match = false
        if data.groupType == "job" and Player.job.name == data.group then
            match = true
        elseif data.groupType == "gang" and Player.gang and Player.gang.name == data.group then
            match = true
        elseif data.group == false then
            match = true
        end

        if match then
            for _, vehicle in ipairs(data.vehicles) do
                table.insert(options, {
                    title = "Kjøp " .. vehicle.label,
                    description = "Pris: " .. vehicle.price .. " kr",
                    icon = "fa-solid fa-car",
                    onSelect = function()
                        buyVehicle(vehicle, spawnCoords)
                    end
                })
            end
        end
    end

    lib.registerContext({
        id = 'vehicle_purchase_menu',
        title = 'Bilforhandler',
        options = options
    })

    lib.showContext('vehicle_purchase_menu')
end

function buyVehicle(vehicle, spawnCoords)
    local input = lib.alertDialog({
        header = "Bekreft kjøp",
        content = "Er du sikker på at du vil kjøpe en " .. vehicle.label .. " for " .. vehicle.price .. " kr?",
        centered = true,
        cancel = true
    })

    if input == "confirm" then
        TriggerServerEvent("custom:attemptPurchase", vehicle, spawnCoords)
    end
end

RegisterNetEvent("custom:spawnPurchasedVehicle", function(model, plate, coords)
    print("🚗 Spawner kjøretøy på:", coords.x, coords.y, coords.z, coords.w)
    lib.requestModel(model)

    local veh = CreateVehicle(joaat(model), coords.x, coords.y, coords.z, coords.w, true, false)

    SetVehicleNumberPlateText(veh, plate)
    SetEntityAsMissionEntity(veh, true, true)
    SetVehicleHasBeenOwnedByPlayer(veh, true)
    SetVehRadioStation(veh, 'OFF')
    SetVehicleFuelLevel(veh, 100.0)

    TaskWarpPedIntoVehicle(cache.ped, veh, -1)

    TriggerEvent("vehiclekeys:client:SetOwner", plate)
end)

CreateThread(spawnDealers)
