local openID,dataReady = false,false
local externalDocument = false
local animDict,anim = 'paper_1_rcm_alt1-9','player_one_dual-9'
local sharedConfig = require 'config.shared'

-- Functions

-- The state of the nui focus and openID control
---@param bool boolean
local function nuiFocus(bool)
    SetNuiFocusKeepInput(bool)
    SetNuiFocus(bool,false)
    openID = bool
end

--- Load animation dictionary
---@param dict string Animation dictionary
local function loadAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        RequestAnimDict(dict)
        Wait(5)
    end
end

-- Send config data to the nui
local function sendConfigData()
    SendNUIMessage({type = 'configData', configData = sharedConfig})
end

-- Events
RegisterNetEvent('um-idcard:client:sendData', function(playerData)
    if not openID and not dataReady then
        nuiFocus(true)
        SendNUIMessage({type = 'playerData', playerData = playerData})
    end
end)

RegisterNetEvent('um-idcard:client:startAnim', function(cardType)
    if not cardType or cardType == nil then return print('No Card Type') end
    if not sharedConfig.licenses[cardType] or not sharedConfig.licenses[cardType].prop or sharedConfig.licenses[cardType].prop == '' then return end
    local prop = sharedConfig.licenses[cardType].prop
    if prop then
        local playerCoords = GetEntityCoords(cache.ped)
        local createProp = CreateObject(GetHashKey(prop), playerCoords.x, playerCoords.y, playerCoords.z + 0.2, true, true, true)
        loadAnimDict(animDict)
        AttachEntityToEntity(createProp, cache.ped, GetPedBoneIndex(cache.ped, 57005), 0.1000, 0.0200, -0.0300, -90.000, 170.000, 78.999, true, true, false, true, 1, true)
        TaskPlayAnim(cache.ped, animDict, anim, 3.0, -1, -1, 50, -1, false, false, false)
        SetModelAsNoLongerNeeded(createProp)
        SetTimeout(3500, function()
            DeleteEntity(createProp)
            ClearPedTasks(cache.ped)
        end)
    end
end)

RegisterNetEvent('um-idcard:client:notifyOx', function(data)
    lib.notify({title = data.title, description = data.desc, icon = data.icon, iconColor = data.iconColor})
end)

-- Client Callback Register
lib.callback.register('um-idcard:client:callBack:getClosestPlayer', function()
    local closestPlayer = lib.getClosestPlayer(GetEntityCoords(cache.ped), 2.0, false)
    if not closestPlayer then return 0 end

    return GetPlayerServerId(closestPlayer)
end)

lib.callback.register('um-idcard:client:callBack:getMugShot', function()
    -- Felles transparent portrettfangst for ID-kort, førerkort og våpenlisens.
    return exports['MugShotBase64']:GetMugShotBase64(cache.ped, true)
end)

--- Nui Callback
RegisterNUICallback('closeIdCard', function(_,cb)
    cb(1)
    nuiFocus(false)
    if externalDocument then
        externalDocument = false
        TriggerEvent('shift_idcard:client:externalClosed')
    end
end)

-- Loaded
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    sendConfigData()
    TriggerServerEvent('shift_idcard:server:ensureDocuments')
end)

AddEventHandler('onClientResourceStart', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    dataReady = true
    SetTimeout(2000, function()
        sendConfigData()
        print('Config ready')
        dataReady = false
     end)
end)

exports.ox_inventory:displayMetadata({
    firstname = 'Navn',
    lastname = 'Etternavn',
    nationality = 'Nasjonalitet',
    birthdate = 'Fødselsdato',
    citizenid = 'eID',
    documentNumber = 'Dokumentnr.',
    classes = 'Klasser',
    expires = 'Gyldig til'
})

-- One viewer owns focus for all identity documents.
exports('ShowAccessDocument', function(message)
    if GetInvokingResource() ~= 'shift_accesscard' or openID or dataReady then return false end
    if type(message) ~= 'table' or (message.action ~= 'show' and message.action ~= 'showCertificate') then return false end
    externalDocument = true
    nuiFocus(true)
    SetNuiFocus(true, message.action == 'showCertificate')
    SendNUIMessage({ type = 'externalDocument', document = message })
    return true
end)

AddEventHandler('onClientResourceStop', function(resource)
    if resource == GetCurrentResourceName() or (resource == 'shift_accesscard' and externalDocument) then
        if openID then nuiFocus(false) end
        externalDocument = false
        SendNUIMessage({type = 'forceClose'})
        TriggerEvent('shift_idcard:client:externalClosed')
    end
end)
