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

-- Function to start the initial robbery process
local function InitiateRegisterRobbery(storeId)
    local canStart = lib.callback.await('lation_247robbery:StartRobbery', false)
    if not canStart then activeRegister = false return end
    activeStoreId = storeId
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
    local coords = GetEntityCoords(cache.ped)
    local data = {
        coords = coords,
        street = GetStreetNameFromHashKey(GetStreetNameAtCoord(coords.x, coords.y, coords.z))
    }
    PoliceDispatch(data)
    if ProgressBar(client.anims.register) then
        TriggerServerEvent('lation_247robbery:CompleteRegisterRobbery')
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
    ShowNotification('Hack PC-en for å få kodelappen til safen.', 'inform')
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
                        InitiateRegisterRobbery(key)
                    end,
                    onSelect = function()
                        activeRegister = true
                        InitiateRegisterRobbery(key)
                    end,
                    distance = 2
                }
            }
        }
        AddCircleZone(data)
    end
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
