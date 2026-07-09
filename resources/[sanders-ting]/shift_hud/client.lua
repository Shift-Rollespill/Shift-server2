local resourceName = GetCurrentResourceName()
local cinematicActive = false
local hudHidden = false
local lastCompass = nil
local lastStatus = nil
local lastVehicle = nil

-- framework-driven status values (default fallbacks)
local HUNGER = 100
local THIRST = 100

-- detect common framework resources
local hasEsx = GetResourceState('esx_status') == 'started' or GetResourceState('es_extended') == 'started'
local hasQb = GetResourceState('qb-core') == 'started' or GetResourceState('QBCore') == 'started'
local hasOxStatus = GetResourceState('ox_status') == 'started' or GetResourceState('ox_core') == 'started'

local function clamp(value, minValue, maxValue)
    if value < minValue then return minValue end
    if value > maxValue then return maxValue end
    return value
end

local function round(value)
    return math.floor(value + 0.5)
end

local function directionFromHeading(heading)
    heading = heading % 360.0

    if heading >= 337.5 or heading < 22.5 then return 'NORD' end
    if heading < 67.5 then return 'NORD-ØST' end
    if heading < 112.5 then return 'ØST' end
    if heading < 157.5 then return 'SØR-ØST' end
    if heading < 202.5 then return 'SØR' end
    if heading < 247.5 then return 'SØR-VEST' end
    if heading < 292.5 then return 'VEST' end
    return 'NORD-VEST'
end

local function getZoneLabel(coords)
    local zoneCode = GetNameOfZone(coords.x, coords.y, coords.z)
    if not zoneCode or zoneCode == '' then
        return ''
    end

    local label = GetLabelText(zoneCode)
    if not label or label == 'NULL' or label == zoneCode then
        return zoneCode
    end

    return label
end

local function getStreetLabel(coords)
    local streetHash, crossingHash = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
    local street = streetHash ~= 0 and GetStreetNameFromHashKey(streetHash) or ''
    local crossing = crossingHash ~= 0 and GetStreetNameFromHashKey(crossingHash) or ''

    return street, crossing
end

local function getStateValue(key, fallback)
    local state = LocalPlayer and LocalPlayer.state
    if state == nil then return fallback end

    local value = state[key]
    if type(value) == 'number' then
        return value
    end

    return fallback
end

-- Helper to push an immediate status update to the NUI
local function pushStatusUpdate(talking, health, hunger, thirst)
    SendNUIMessage({
        action = 'updateStatus',
        data = {
            talking = talking,
            health = health,
            hunger = hunger,
            thirst = thirst,
        },
    })
end

local function sendBootData()
    SendNUIMessage({
        action = 'boot',
        data = {
            resource = resourceName,
            speedUnit = Config.speedUnit,
            compassLocation = Config.compassLocation,
            cinematicBars = Config.cinematicBars,
        },
    })

    SendNUIMessage({ action = 'setHideAll', data = hudHidden })
    SendNUIMessage({ action = 'setCinematic', data = cinematicActive })
end

local function setHudHidden(state)
    hudHidden = state and true or false
    SendNUIMessage({ action = 'setHideAll', data = hudHidden })
end

local function setCinematic(state)
    cinematicActive = state and true or false
    SendNUIMessage({ action = 'setCinematic', data = cinematicActive })
    setHudHidden(cinematicActive)
end

exports('SetHudHidden', setHudHidden)
exports('ToggleHudHidden', function()
    setHudHidden(not hudHidden)
end)
exports('SetCinematic', setCinematic)
exports('ToggleCinematic', function()
    setCinematic(not cinematicActive)
end)

RegisterCommand('shifthud', function()
    setHudHidden(not hudHidden)
end, false)

RegisterCommand('shiftcinematic', function()
    setCinematic(not cinematicActive)
end, false)

CreateThread(function()
    while not NetworkIsPlayerActive(PlayerId()) do
        Wait(250)
    end

    TriggerServerEvent('sander:zone:request')
    sendBootData()
end)

CreateThread(function()
    while true do
        local ped = PlayerPedId()
        if ped ~= 0 then
            local coords = GetEntityCoords(ped)
            local heading = directionFromHeading(GetEntityHeading(ped))
            local area = getZoneLabel(coords)
            local street, crossing = getStreetLabel(coords)
            local current = table.concat({ heading, area, street, crossing }, '|')

            if current ~= lastCompass then
                lastCompass = current
                SendNUIMessage({
                    action = 'updateCompass',
                    data = {
                        heading = heading,
                        area = area,
                        street = street,
                        street2 = crossing,
                    },
                })
            end
        end

        Wait(450)
    end
end)

CreateThread(function()
    while true do
        local ped = PlayerPedId()
        if ped ~= 0 then
            local health = 0
            local maxHealth = GetEntityMaxHealth(ped)
            local rawHealth = GetEntityHealth(ped)
            if maxHealth > 100 then
                health = round(((rawHealth - 100) / (maxHealth - 100)) * 100)
            end
            health = clamp(health, 0, 100)

            local talking = NetworkIsPlayerTalking(PlayerId())
            -- prefer framework-driven values when available, otherwise fall back to LocalPlayer.state
            local hunger = clamp((hasEsx or hasQb or hasOxStatus) and HUNGER or getStateValue('hunger', 100), 0, 100)
            local thirst = clamp((hasEsx or hasQb or hasOxStatus) and THIRST or getStateValue('thirst', 100), 0, 100)

            local current = string.format('%s|%s|%s|%s', tostring(talking), tostring(health), tostring(hunger), tostring(thirst))
            if current ~= lastStatus then
                lastStatus = current
                SendNUIMessage({
                    action = 'updateStatus',
                    data = {
                        talking = talking,
                        health = health,
                        hunger = hunger,
                        thirst = thirst,
                    },
                })
            end
        end

        Wait(300)
    end
end)

-- ESX: poll esx_status if present (common pattern)
if hasEsx then
    CreateThread(function()
        while true do
            -- request hunger
            pcall(function()
                TriggerEvent('esx_status:getStatus', 'hunger', function(status)
                    if status and status.val then
                        -- esx_status often stores values in a 0..10000 range
                        local val = tonumber(status.val) or 0
                        HUNGER = clamp(round((val / 10000) * 100), 0, 100)
                        -- push an immediate update
                        pushStatusUpdate(NetworkIsPlayerTalking(PlayerId()),
                            clamp(round(((GetEntityHealth(PlayerPedId()) - 100) / (GetEntityMaxHealth(PlayerPedId()) - 100)) * 100), 0, 100),
                            HUNGER,
                            THIRST)
                    end
                end)

                TriggerEvent('esx_status:getStatus', 'thirst', function(status)
                    if status and status.val then
                        local val = tonumber(status.val) or 0
                        THIRST = clamp(round((val / 10000) * 100), 0, 100)
                        pushStatusUpdate(NetworkIsPlayerTalking(PlayerId()),
                            clamp(round(((GetEntityHealth(PlayerPedId()) - 100) / (GetEntityMaxHealth(PlayerPedId()) - 100)) * 100), 0, 100),
                            HUNGER,
                            THIRST)
                    end
                end)
            end)

            Wait(2000)
        end
    end)
end

-- QBCore: listen for PlayerData updates and extract metadata.hunger/thirst
if hasQb then
    RegisterNetEvent('QBCore:Player:SetPlayerData', function(newData)
        if type(newData) == 'table' and newData.metadata then
            if newData.metadata.hunger ~= nil then
                HUNGER = clamp(tonumber(newData.metadata.hunger) or HUNGER, 0, 100)
            end
            if newData.metadata.thirst ~= nil then
                THIRST = clamp(tonumber(newData.metadata.thirst) or THIRST, 0, 100)
            end

            pushStatusUpdate(NetworkIsPlayerTalking(PlayerId()),
                clamp(round(((GetEntityHealth(PlayerPedId()) - 100) / (GetEntityMaxHealth(PlayerPedId()) - 100)) * 100), 0, 100),
                HUNGER,
                THIRST)
        end
    end)
end

-- Generic ox_status support (best-effort): try exported API if available
if hasOxStatus then
    CreateThread(function()
        while true do
            pcall(function()
                if exports and exports.ox_status and type(exports.ox_status.GetStatus) == 'function' then
                    local h = exports.ox_status:GetStatus('hunger')
                    local t = exports.ox_status:GetStatus('thirst')
                    if h then HUNGER = clamp(round(tonumber(h) or HUNGER), 0, 100) end
                    if t then THIRST = clamp(round(tonumber(t) or THIRST), 0, 100) end
                    pushStatusUpdate(NetworkIsPlayerTalking(PlayerId()),
                        clamp(round(((GetEntityHealth(PlayerPedId()) - 100) / (GetEntityMaxHealth(PlayerPedId()) - 100)) * 100), 0, 100),
                        HUNGER,
                        THIRST)
                end
            end)

            Wait(2000)
        end
    end)
end

CreateThread(function()
    while true do
        local ped = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(ped, false)

        if vehicle ~= 0 and GetPedInVehicleSeat(vehicle, -1) == ped then
            local speed = round(GetEntitySpeed(vehicle) * 3.6)
            local rpm = round(GetVehicleCurrentRpm(vehicle) * 100)
            local fuel = round((Entity(vehicle).state and Entity(vehicle).state.fuel) or GetVehicleFuelLevel(vehicle))
            local engine = GetIsVehicleEngineRunning(vehicle)
            local belt = getStateValue('seatbelt', false)
            local _, lightsOn, highBeams = GetVehicleLightsState(vehicle)
            local lights = lightsOn == 1 or highBeams == 1
            local gear = GetVehicleCurrentGear(vehicle)

            if gear == 0 then
                gear = 'R'
            elseif gear == 1 then
                gear = 'D'
            end

            local current = string.format('%s|%s|%s|%s|%s|%s|%s', speed, rpm, fuel, tostring(engine), tostring(belt), tostring(lights), tostring(gear))
            if current ~= lastVehicle then
                lastVehicle = current
                SendNUIMessage({
                    action = 'updateVehicleHUD',
                    data = {
                        visible = true,
                        speed = speed,
                        rpm = rpm,
                        fuel = fuel,
                        engine = engine,
                        seatbelt = belt,
                        lights = lights,
                        gear = tostring(gear),
                    },
                })
            end
        else
            if lastVehicle ~= 'hidden' then
                lastVehicle = 'hidden'
                SendNUIMessage({
                    action = 'updateVehicleHUD',
                    data = {
                        visible = false,
                        speed = 0,
                        rpm = 0,
                        fuel = 0,
                        engine = false,
                        seatbelt = false,
                        lights = false,
                        gear = 'N',
                    },
                })
            end
        end

        Wait(150)
    end
end)

RegisterNetEvent('sander:zone:sync', function(data)
    if type(data) ~= 'table' then return end
    lastCompass = nil
end)
