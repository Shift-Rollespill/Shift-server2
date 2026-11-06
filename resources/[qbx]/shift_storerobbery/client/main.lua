-- Initialize config(s)
local shared = require 'config.shared'
local client = require 'config.client'
local icons = require 'config.icons'

-- Initialize variables to track active locations
local activeRegister, activeComputer, activeSafe = false, false, false
local activeStoreId

-- Initialize variables to store code & pin
local safePin

-- Initialize variables to track failed attempts
local wrongPIN, failedHack = 0, 0

RegisterNetEvent('shift_storerobbery:resetRobbery', function()
    activeRegister, activeComputer, activeSafe = false, false, false
    activeStoreId = nil
    safePin, wrongPIN, failedHack = nil, 0, 0
    if lib.progressActive() then lib.cancelProgress() end
end)

-- Rane sammen: du er koblet til et ran som allerede er i gang i butikken
RegisterNetEvent('shift_storerobbery:joined', function(storeId, stage)
    activeStoreId = storeId
    if stage == 'safe' then activeComputer, activeSafe = false, true end
end)

-- Safekoden er knekt av en annen i ranet: alle i butikken kan åpne safen
RegisterNetEvent('shift_storerobbery:safeReady', function(storeId)
    activeStoreId = storeId
    activeComputer, activeSafe = false, true
    wrongPIN = 0
    ShowNotification('Safekoden er knekt. Koden står på kodelappen, gå til safen.', 'inform')
end)

-- Function to start the initial robbery process
local function InitiateRegisterRobbery(storeId, tillCoords)
    local canStart, mode = lib.callback.await('lation_247robbery:StartRobbery', false, tillCoords)
    if not canStart then activeRegister = false return end
    local resume = mode == true
    -- Neste kasse i samme ran: egen skillcheck og belønning, ingen ny varsling
    if mode == 'extra' then
        local dict, anim = client.anims.lockpick.dict, client.anims.lockpick.clip
        lib.requestAnimDict(dict)
        TaskPlayAnim(cache.ped, dict, anim, 8.0, 8.0, -1, 51, 1.0, false, false, false)
        local ok = Minigame(shared.registers.minigame)
        ClearPedTasks(cache.ped)
        if not ok then
            activeRegister = false
            ShowNotification('Du klarte ikke å dirke opp kassa. Prøv igjen.', 'error')
            return
        end
        TriggerServerEvent('shift_storerobbery:extraTillOpen')
        if ProgressBar(client.anims.register) then
            TriggerServerEvent('shift_storerobbery:completeExtraTill')
        else
            ShowNotification(locale('notify.cancel-rob'), 'error')
        end
        activeRegister = false
        return
    end
    activeStoreId = storeId
    -- resume = tømmingen ble avbrutt tidligere: kassa er allerede åpen og politiet varslet
    if not resume then
        local dict, anim = client.anims.lockpick.dict, client.anims.lockpick.clip
        lib.requestAnimDict(dict)
        while not HasAnimDictLoaded(dict) do Wait(0) end
        TaskPlayAnim(cache.ped, dict, anim, 8.0, 8.0, -1, 51, 1.0, false, false, false)
        local skillcheck = Minigame(shared.registers.minigame)
        ClearPedTasks(cache.ped)
        if not skillcheck then
            TriggerServerEvent('lation_247robbery:DoesLockpickBreak')
            activeRegister = false
            return
        end
        TriggerServerEvent('shift_storerobbery:lockpickSuccess', tillCoords) -- portene går ned
        local coords = GetEntityCoords(cache.ped)
        local data = {
            coords = coords,
            street = GetStreetNameFromHashKey(GetStreetNameAtCoord(coords.x, coords.y, coords.z))
        }
        PoliceDispatch(data)
    end
    if ProgressBar(client.anims.register) then
        TriggerServerEvent('lation_247robbery:CompleteRegisterRobbery')
        activeRegister = false -- så neste kasse kan ranes
    else
        activeRegister = false
        TriggerServerEvent('shift_storerobbery:cancelRegister')
        ShowNotification(locale('notify.cancel-rob'), 'error')
    end
end

RegisterNetEvent('shift_storerobbery:registerReady',function()
    activeComputer=true
    activeSafe=false
    wrongPIN,failedHack=0,0
    ShowNotification(shared.computers.useFruitOS and 'Gå til PC-en på bakrommet og knekk koden til safen.' or 'Hack PC-en for å få kodelappen til safen.', 'inform')
end)

local function InitiateComputerHack()
    if not activeComputer then return end
    activeComputer=false
    if Minigame(shared.computers.minigame) then
        local accepted,message=lib.callback.await('shift_storerobbery:computerNote',false)
        activeSafe=accepted==true
        activeComputer=not accepted
        ShowNotification(accepted and 'Du fikk kodelappen. Åpne den i inventaret.'
            or message or 'Kunne ikke hente kodelappen.',accepted and 'success' or 'error')
    else
        failedHack=failedHack+1
        if failedHack>=shared.computers.maxAttempts then
            activeRegister,activeComputer,activeSafe=false,false,false
            TriggerServerEvent('lation_247robbery:FailedRobbery')
            ShowNotification(locale('notify.failed-limit'), 'error')
        else
            activeComputer=true
            ShowNotification('Hackingen mislyktes. Prøv igjen.', 'error')
        end
    end
end

-- Safekoden er knekt på PC-en og lappen skrevet ut (server/main.lua: giveNote)
RegisterNetEvent('shift_storerobbery:noteReady', function()
    activeComputer, activeSafe = false, true
    ShowNotification('Kodelappen er skrevet ut. Åpne den i inventaret og gå til safen.', 'success')
end)

-- Function to handle the safe robbery
local function InitiateSafeRobbery()
    activeSafe = false
    if wrongPIN >= shared.safes.maxAttempts then
        activeRegister = false
        activeSafe = false
        wrongPIN = 0
        ShowNotification(locale('notify.failed-limit'), 'error')
        TriggerServerEvent('lation_247robbery:FailedRobbery')
        return
    end
    local inputCode = ShowInput({
        title = locale('inputs.safe.header'),
        options = {
            {
                type = 'input',
                label = locale('inputs.safe.label'),
                description = locale('inputs.safe.desc'),
                placeholder = locale('inputs.safe.placeholder'),
                icon = icons.safe_pin,
                required = true
            }
        }
    })
    if not inputCode then activeSafe = true return end
    local convertedCode = tostring(inputCode[1])
    local accepted=lib.callback.await('shift_storerobbery:checkSafeCode',false,convertedCode)
    if not accepted then
        wrongPIN = wrongPIN + 1
        activeSafe = true
        ShowNotification(locale('notify.wrong-pin'), 'error')
    else
        activeSafe = false
        wrongPIN = 0
        if ProgressBar(client.anims.safe) then
            activeRegister = false
            TriggerServerEvent('lation_247robbery:CompleteSafeRobbery')
            safePin = nil
        else
            activeSafe = true
        end
    end
end

-- Kassemodeller som kan ranes (også åpne/ødelagte varianter)
local tillModels = { `prop_till_01`, `prop_till_01_dam`, `prop_till_02`, `prop_till_02_dam`, `prop_till_03`, `prop_till_03_dam` }
local tillTargetAdded = false
-- Kiiya Route 68 (15/16): kassepunktene treffer ikke kassene, så her brukes bare
-- kassemodellen (begge kassene får target der de faktisk står)
local MODEL_ONLY = { [15] = true, [16] = true }
-- LTD: bare de vanlige kassene (ikke kortterminalene)
local LTD_STORES = { [5] = true, [11] = true, [12] = true, [13] = true, [14] = true }

-- Create interactions
AddEventHandler('lation_247robbery:onPlayerLoaded', function()
    local gabz = GetResourceState('cfx-gabz-247') == 'started'
    local fm = GetResourceState('cfx-fm-supermarkets') == 'started'
    local coords = gabz and require 'data.gabz' or fm and require 'data.fmshop' or require 'data.default'
    for key, coord in pairs(coords.registers) do
        local data = {
            name = 'cash_register' ..key,
            coords = coord,
            radius = 0.35,
            debug = shared.setup.debug,
            options = {
                {
                    label = locale('target.register'),
                    icon = icons.register,
                    iconColor = icons.register_color,
                    canInteract = function()
                        if not activeRegister then
                            return true
                        end
                        return false
                    end,
                    action = function()
                        activeRegister = true
                        InitiateRegisterRobbery(key, coord)
                    end,
                    onSelect = function()
                        activeRegister = true
                        InitiateRegisterRobbery(key, coord)
                    end,
                    distance = 2
                }
            }
        }
        if not MODEL_ONLY[key] then AddCircleZone(data) end
    end
    -- Kasse 2 (og andre kasser) i butikkene: finnes automatisk via kassemodellen
    if not tillTargetAdded then
        tillTargetAdded = true
        -- Bare kasser av samme type som hovedkassa i butikken (LTD har også kortterminaler)
        local baseModel = {
            [`prop_till_01`] = `prop_till_01`, [`prop_till_01_dam`] = `prop_till_01`,
            [`prop_till_02`] = `prop_till_02`, [`prop_till_02_dam`] = `prop_till_02`,
            [`prop_till_03`] = `prop_till_03`, [`prop_till_03_dam`] = `prop_till_03`,
        }
        local mainModels = {}
        local function mainTillModel(key, c)
            if mainModels[key] then return mainModels[key] end
            local best, bestDist
            for _, model in ipairs(tillModels) do
                -- 4 m: i noen MLO-er (Kiiya Route 68) står kassepunktet et stykke fra selve kassa
                local obj = GetClosestObjectOfType(c.x, c.y, c.z, 4.0, model, false, false, false)
                if obj ~= 0 then
                    local d = #(GetEntityCoords(obj) - c)
                    if not bestDist or d < bestDist then best, bestDist = baseModel[model], d end
                end
            end
            if best then mainModels[key] = best end
            return best
        end
        local function storeForTill(entity)
            local pos = GetEntityCoords(entity)
            local best, bestDist
            for key, c in pairs(coords.registers) do
                local d = #(pos - c)
                if d < 0.8 and not MODEL_ONLY[key] then return nil end -- denne kassa har allerede egen sone
                local range = MODEL_ONLY[key] and 10.0 or 4.0 -- Kiiya: kassene står et stykke fra punktet
                if d <= range and (not bestDist or d < bestDist) then best, bestDist = key, d end
            end
            if not best then return nil end
            if not LTD_STORES[best] then return best end
            local main = mainTillModel(best, coords.registers[best])
            if not main or baseModel[GetEntityModel(entity)] ~= main then return nil end
            return best
        end
        exports.ox_target:addModel(tillModels, {
            {
                name = 'shift_storerobbery_till',
                label = locale('target.register'),
                icon = icons.register,
                iconColor = icons.register_color,
                distance = 2,
                canInteract = function(entity)
                    return not activeRegister and storeForTill(entity) ~= nil
                end,
                onSelect = function(data)
                    local key = storeForTill(data.entity)
                    if not key then return end
                    activeRegister = true
                    InitiateRegisterRobbery(key, GetEntityCoords(data.entity))
                end
            }
        })
    end
    -- PC-en: med useFruitOS brukes FruitOS-appen (client/safehack.lua) i stedet
    if not shared.computers.useFruitOS then
    for key, coord in pairs(coords.computers) do
        local data = {
            name = 'computer' ..key,
            coords = coord,
            radius = 0.35,
            debug = shared.setup.debug,
            options = {
                {
                    label = 'Hack PC-en for å hente kodelappen',
                    icon = icons.computer,
                    iconColor = icons.computer_color,
                    canInteract = function()
                        if activeComputer and activeStoreId == key then
                            return true
                        end
                        return false
                    end,
                    action = InitiateComputerHack,
                    onSelect = InitiateComputerHack,
                    distance = 2
                }
            }
        }
        AddCircleZone(data)
    end
    end
    for key, coord in pairs(coords.safes) do
        local data = {
            name = 'safe' ..key,
            coords = coord,
            radius = 0.45,
            debug = shared.setup.debug,
            options = {
                {
                    label = locale('target.safe'),
                    icon = icons.safe,
                    iconColor = icons.safe_color,
                    canInteract = function()
                        if activeSafe and activeStoreId == key then
                            return true
                        end
                        return false
                    end,
                    action = InitiateSafeRobbery,
                    onSelect = InitiateSafeRobbery,
                    distance = 2
                }
            }
        }
        AddCircleZone(data)
    end
end)

