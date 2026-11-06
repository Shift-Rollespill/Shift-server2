QBCore = exports['qb-core']:GetCoreObject()
-- Shift: standardform så job/charinfo/metadata aldri er nil før spilleren er lastet
PlayerData = { charinfo = {}, metadata = {}, job = {} }
inHuntingZone, inNoDispatchZone = false, false
local huntingZones, nodispatchZones, huntingBlips = {} , {}, {}

local blips = {}
local radius2 = {}
local alertsMuted = false
local alertsDisabled = false
local waypointCooldown = false
local pinnedDispatchId = nil
local pinnedDispatchCoords = nil

-- Functions
---@param bool boolean Toggles visibilty of the menu
local function toggleUI(bool)
    SetNuiFocus(bool, bool)
    SendNUIMessage({ action = "setVisible", data = bool })
end

-- Zone Functions --
local function removeZones()
    -- Hunting Zone --
    for i = 1, #huntingZones do
        huntingZones[i]:remove()
    end
    -- No Dispatch Zone --
    for i = 1, #nodispatchZones do
        nodispatchZones[i]:remove()
    end
    -- Hunting Blips --
    for i = 1, #huntingBlips do
        RemoveBlip(huntingBlips[i])
    end
    -- Reset the stored values too
    huntingZones, nodispatchZones, huntingBlips = {} , {}, {}
end

local function createZones()
    -- Hunting Zone --
    if Config.Locations['HuntingZones'][1] then
    	for _, hunting in pairs(Config.Locations["HuntingZones"]) do
            -- Creates the Blips
            if Config.EnableHuntingBlip then
                local blip = AddBlipForCoord(hunting.coords.x, hunting.coords.y, hunting.coords.z)
                local huntingradius = AddBlipForRadius(hunting.coords.x, hunting.coords.y, hunting.coords.z, hunting.radius)
                SetBlipSprite(blip, 442)
                SetBlipAsShortRange(blip, true)
                SetBlipScale(blip, 0.8)
                SetBlipColour(blip, 0)
                SetBlipColour(huntingradius, 0)
                SetBlipAlpha(huntingradius, 40)
                BeginTextCommandSetBlipName("STRING")
                AddTextComponentString(hunting.label)
                EndTextCommandSetBlipName(blip)
                huntingBlips[#huntingBlips+1] = blip
                huntingBlips[#huntingBlips+1] = huntingradius
            end
            -- Creates the Sphere --
            local huntingZone = lib.zones.sphere({
                coords = hunting.coords,
                radius = hunting.radius,
                debug = Config.Debug,
                onEnter = function()
                    inHuntingZone = true
                end,
                onExit = function()
                    inHuntingZone = false
                end
            })
            huntingZones[#huntingZones+1] = huntingZone
    	end
    end
    -- No Dispatch Zone --
    if Config.Locations['NoDispatchZones'][1] then
    	for _, nodispatch in pairs(Config.Locations["NoDispatchZones"]) do
            local nodispatchZone = lib.zones.box({
                coords = nodispatch.coords,
                size = vec3(nodispatch.length, nodispatch.width, nodispatch.maxZ - nodispatch.minZ),
                rotation = nodispatch.heading,
                debug = Config.Debug,
                onEnter = function()
                    inNoDispatchZone = true
                end,
                onExit = function()
                    inNoDispatchZone = false
                end
            })
            nodispatchZones[#nodispatchZones+1] = nodispatchZone
    	end
    end
end

local function setupDispatch()
    local playerInfo = QBCore.Functions.GetPlayerData()
    -- Shift: ikke lastet enda (karaktervalg / ressurs-restart) – OnPlayerLoaded kjører oss igjen
    if not playerInfo or not playerInfo.job or not playerInfo.charinfo then return end
    playerInfo.metadata = playerInfo.metadata or {}
    local locales = lib.getLocales()
    PlayerData = {
        charinfo = {
            firstname = playerInfo.charinfo.firstname,
            lastname = playerInfo.charinfo.lastname
        },
        metadata = {
            callsign = playerInfo.metadata.callsign
        },
        citizenid = playerInfo.citizenid,
        job = {
            type = playerInfo.job.type,
            name = playerInfo.job.name,
            label = playerInfo.job.label
        },
    }

    Wait(1000)

    SendNUIMessage({
        action = "setupUI",
        data = {
            locales = locales,
            player = PlayerData,
            keybind = Config.RespondKeybind,
            maxCallList = Config.MaxCallList,
            shortCalls = Config.ShortCalls,
        }
    })
end

---@param data string | table -- The player job or an array of jobs to check against
---@return boolean -- Returns true if the job is valid
local function isJobValid(data)
    if not PlayerData.job or not PlayerData.job.name then return false end
    local jobType = PlayerData.job.type
    local jobName = PlayerData.job.name

    if type(data) == "string" then
        return lib.table.contains(Config.Jobs, data) or lib.table.contains(Config.Jobs, jobName)
    elseif type(data) == "table" then
        return lib.table.contains(data, jobType) or lib.table.contains(data, jobName)
    end

    return false
end

local function openMenu()
    if not isJobValid(PlayerData.job.type) then return end

    local calls = lib.callback.await('ps-dispatch:callback:getCalls', false)
    if #calls == 0 then
        lib.notify({ description = locale('no_calls'), position = 'top', type = 'error' })
    else
        SendNUIMessage({ action = 'setDispatchs', data = calls, })
        toggleUI(true)
    end
end

local function setWaypoint()
    if not isJobValid(PlayerData.job.type) then return end
    if not IsOnDuty() then return end

    local data = lib.callback.await('ps-dispatch:callback:getLatestDispatch', false)

    if not data then return end

    if data.alertTime == nil then data.alertTime = Config.AlertTime end
    local timer = data.alertTime * 1000

    if not waypointCooldown and lib.table.contains(data.jobs, PlayerData.job.type) then
        PlayerData.metadata.callsign = QBCore.Functions.GetPlayerData().metadata.callsign
        SetNewWaypoint(data.coords.x, data.coords.y)
        TriggerServerEvent('ps-dispatch:server:attach', data.id, PlayerData)
        SendNUIMessage({ action = 'pinDispatch', data = { id = data.id } })
        pinnedDispatchId = data.id
        pinnedDispatchCoords = data.coords
        local localId = data.id
        local localCoords = data.coords
        CreateThread(function()
            while pinnedDispatchId == localId do
                Wait(2000)
                if localCoords == nil then break end
                local playerCoords = GetEntityCoords(cache.ped)
                local dist = #(playerCoords - vector3(localCoords.x, localCoords.y, localCoords.z))
                if dist <= 200.0 then
                    TriggerServerEvent('ps-dispatch:server:setUnitStatus', localId, PlayerData.citizenid, 'pastedet')
                    break
                end
            end
        end)
        lib.notify({ description = locale('waypoint_set'), position = 'top', type = 'success' })
        waypointCooldown = true
        SetTimeout(timer, function()
            waypointCooldown = false
        end)
    end
end

local function randomOffset(baseX, baseY, offset)
    local randomX = baseX + math.random(-offset, offset)
    local randomY = baseY + math.random(-offset, offset)

    return randomX, randomY
end

local function createBlipData(coords, radius, sprite, color, scale, flash)
    local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
    local radiusBlip = AddBlipForRadius(coords.x, coords.y, coords.z, radius)

    SetBlipFlashes(blip, flash)
    SetBlipSprite(blip, sprite or 161)
    SetBlipHighDetail(blip, true)
    SetBlipScale(blip, scale or 1.0)
    SetBlipColour(blip, color or 84)
    SetBlipAlpha(blip, 255)
    SetBlipAsShortRange(blip, false)
    SetBlipCategory(blip, 2)
    SetBlipColour(radiusBlip, color or 84)
    SetBlipAlpha(radiusBlip, 128)

    return blip, radiusBlip
end

local function createBlip(data, blipData)
    local blip, radius = nil, nil
    local sprite = blipData.sprite or blipData.alert.sprite or 161
    local color = blipData.color or blipData.alert.color or 84
    local scale = blipData.scale or blipData.alert.scale or 1.0
    local flash = blipData.flash or false
    local alpha = 255
    local radiusAlpha = 128
    local blipWaitTime = ((blipData.length or blipData.alert.length) * 60000) / radiusAlpha

    if blipData.offset then
        local offsetX, offsetY = randomOffset(data.coords.x, data.coords.y, Config.MaxOffset)
        blip, radius = createBlipData({ x = offsetX, y = offsetY, z = data.coords.z }, blipData.radius, sprite, color, scale, flash)
        blips[data.id] = blip
        radius2[data.id] = radius
    else
        blip, radius = createBlipData(data.coords, blipData.radius, sprite, color, scale, flash)
        blips[data.id] = blip
        radius2[data.id] = radius
    end

    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString(data.code .. ' - ' .. data.message)
    EndTextCommandSetBlipName(blip)

    while radiusAlpha > 0 do
        Wait(blipWaitTime)
        radiusAlpha = math.max(0, radiusAlpha - 1)
        SetBlipAlpha(radius, radiusAlpha)
    end

    RemoveBlip(radius)
    RemoveBlip(blip)
end

local function addBlip(data, blipData)
    CreateThread(function()
        createBlip(data, blipData)
    end)
    if not alertsMuted then
        if blipData.sound == "Lose_1st" then
            PlaySound(-1, blipData.sound, blipData.sound2, 0, 0, 1)
        else
            TriggerServerEvent("InteractSound_SV:PlayOnSource", blipData.sound or (blipData.alert and blipData.alert.sound), 0.4)
        end
    end
end

-- Keybind
local holdTimer = nil
local respondUntil = 0 -- Shift: når utrykningsvinduet for siste varsel lukkes
local holdId = 0
local HOLD_MS = 1500

local RespondToDispatch = lib.addKeybind({
    name = 'RespondToDispatch',
    description = 'Hold to set waypoint to last call location',
    defaultKey = Config.RespondKeybind,
    onPressed = function()
        if not isJobValid(PlayerData.job.type) then return end
        if not IsOnDuty() then return end
        if pinnedDispatchId ~= nil then
            lib.notify({ description = 'Du er allerede tilknyttet et oppdrag. Meld deg av nåværende oppdrag først.', position = 'top', type = 'error' })
            return
        end
        -- Shift: hold hornet av så lenge E holdes inne. Se client/hornblock.lua.
        if BlockDispatchHorn then BlockDispatchHorn(HOLD_MS + 500) end
        if holdTimer then ClearTimeout(holdTimer) end
        holdId = holdId + 1
        local myId = holdId
        SendNUIMessage({ action = 'startHold', data = { duration = HOLD_MS } })
        holdTimer = SetTimeout(HOLD_MS, function()
            holdTimer = nil
            if myId ~= holdId then return end
            SendNUIMessage({ action = 'endHold', data = {} })
            setWaypoint()
        end)
    end,
    onReleased = function()
        if holdTimer then
            ClearTimeout(holdTimer)
            holdTimer = nil
        end
        holdId = holdId + 1
        SendNUIMessage({ action = 'cancelHold', data = {} })
    end,
})

local OpenDispatchMenu = lib.addKeybind({
    name = 'OpenDispatchMenu',
    description = 'Open Dispatch Menu',
    defaultKey = Config.OpenDispatchMenu,
    onPressed = openMenu,
})

-- Events
RegisterNetEvent('ps-dispatch:client:notify', function(data, source)
    if data.alertTime == nil then data.alertTime = Config.AlertTime end
    local timer = data.alertTime * 1000

    if alertsDisabled then return end
    if not isJobValid(data.jobs) then return end
    if not IsOnDuty() then return end

    timerCheck = true

    SendNUIMessage({
        action = 'newCall',
        data = {
            data = data,
            timer = timer,
        }
    })

    addBlip(data, Config.Blips[data.codeName] or data.alert)

    RespondToDispatch:disable(false)
    OpenDispatchMenu:disable(true)

    -- Shift: blokker bilhornet (samme tast som "rykk ut") mens varselet vises. Se client/hornblock.lua.
    if BlockDispatchHorn then BlockDispatchHorn(timer) end

    -- Shift: utrykningsvinduet varer til det SISTE varselet er borte. Før
    -- avsluttet det første varselet vinduet også for nyere varsler.
    local myUntil = GetGameTimer() + timer
    respondUntil = math.max(respondUntil, myUntil)
    while GetGameTimer() < myUntil do
        Wait(250)
    end
    if GetGameTimer() < respondUntil then return end -- et nyere varsel er fortsatt på skjermen

    timerCheck = false
    OpenDispatchMenu:disable(false)
    RespondToDispatch:disable(true)

    -- Shift: rakk du ikke å holde E ferdig før varselet forsvant, avbrytes
    -- utrykningen og ringen rundt E fjernes. Da må du melde deg på via /dispatch.
    if holdTimer then
        ClearTimeout(holdTimer)
        holdTimer = nil
    end
    holdId = holdId + 1
    SendNUIMessage({ action = 'cancelHold', data = {} })
end)

RegisterNetEvent('ps-dispatch:client:openMenu', function(data)
    if not isJobValid(PlayerData.job.type) then return end
    if not IsOnDuty() then return end

    if #data == 0 then
        lib.notify({ description = locale('no_calls'), position = 'top', type = 'error' })
    else
        toggleUI(true)
        SendNUIMessage({ action = 'setDispatchs', data = data, })
    end
end)

-- EventHandlers
RegisterNetEvent("QBCore:Client:OnJobUpdate", setupDispatch)

AddEventHandler('QBCore:Client:OnPlayerLoaded', function()
    setupDispatch()
    createZones()
end)

AddEventHandler('QBCore:Client:OnPlayerUnload', removeZones)

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    setupDispatch()
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    removeZones()
end)

RegisterCommand("toggleoffdispatch", function()
    SendNUIMessage({ action = 'hideDispatchPin', data = {} })
end, false)

RegisterCommand("toggleondispatch", function()
    SendNUIMessage({ action = 'showDispatchPin', data = {} })
end, false)

RegisterNetEvent('ps-dispatch:client:updateUnits', function(id, units)
    SendNUIMessage({ action = 'updateDispatchUnits', data = { id = id, units = units } })
end)

RegisterNetEvent('ps-dispatch:client:dispatchExpired', function(id)
    if pinnedDispatchId == id then
        pinnedDispatchId = nil
        pinnedDispatchCoords = nil
        SendNUIMessage({ action = 'removeDispatchPin', data = {} })
        lib.notify({
            description = 'Oppdraget er automatisk avsluttet etter 30 minutter. Alle tilknyttede enheter er meldt av via dispatchen.',
            position = 'top',
            type = 'inform'
        })
    end
end)

RegisterCommand("coords", function()
    local coords = GetEntityCoords(cache.ped)
    local zone = GetStreetAndZone(coords)
    lib.notify({
        description = string.format("X: %.0f  Y: %.0f\nSone: %s", coords.x, coords.y, zone),
        position = "top",
        type = "info",
        duration = 6000
    })
end, false)

-- NUICallbacks
RegisterNUICallback("hideUI", function(_, cb)
    toggleUI(false)
    cb("ok")
end)

RegisterNUICallback("attachUnit", function(data, cb)
    if pinnedDispatchId ~= nil and pinnedDispatchId ~= data.id then
        lib.notify({ description = 'Du er allerede tilknyttet et oppdrag. Meld deg av nåværende oppdrag først.', position = 'top', type = 'error' })
        cb("ok")
        return
    end

    local age = (GetCloudTimeAsInt() * 1000) - (data.time or 0)
    if age > 600000 then
        lib.notify({ description = 'Oppdraget er utløpt og anses som løst', position = 'top', type = 'error' })
        cb("ok")
        return
    end

    -- coords may arrive as named-key table {x,y,z} or array-style {[1],[2],[3]} after the NUI round-trip
    local c = data.coords or {}
    local cx = tonumber(c.x or c[1]) or 0.0
    local cy = tonumber(c.y or c[2]) or 0.0
    local cz = tonumber(c.z or c[3]) or 0.0

    PlayerData.metadata.callsign = QBCore.Functions.GetPlayerData().metadata.callsign
    TriggerServerEvent('ps-dispatch:server:attach', data.id, PlayerData)
    SetNewWaypoint(cx, cy)

    pinnedDispatchId = data.id
    pinnedDispatchCoords = { x = cx, y = cy, z = cz }

    SendNUIMessage({
        action = 'attachFromMenu',
        data = {
            call = { data = data, timer = 86400000 },
            id = data.id
        }
    })

    local localId = data.id
    local localCoords = { x = cx, y = cy, z = cz }
    CreateThread(function()
        while pinnedDispatchId == localId do
            Wait(2000)
            local playerCoords = GetEntityCoords(cache.ped)
            local dist = #(playerCoords - vector3(localCoords.x, localCoords.y, localCoords.z))
            if dist <= 200.0 then
                TriggerServerEvent('ps-dispatch:server:setUnitStatus', localId, PlayerData.citizenid, 'pastedet')
                break
            end
        end
    end)

    lib.notify({ description = locale('waypoint_set'), position = 'top', type = 'success' })
    cb("ok")
end)

RegisterNUICallback("detachUnit", function(data, cb)
    TriggerServerEvent('ps-dispatch:server:detach', data.id, PlayerData)
    DeleteWaypoint()
    if pinnedDispatchId == data.id then
        pinnedDispatchId = nil
        pinnedDispatchCoords = nil
        SendNUIMessage({ action = 'removeDispatchPin', data = {} })
    end
    lib.notify({ description = 'Du har valgt å trekke deg fra et oppdrag', position = 'top', type = 'inform' })
    cb("ok")
end)

RegisterNUICallback("toggleMute", function(data, cb)
    local muteStatus = data.boolean and locale('muted') or locale('unmuted')
    lib.notify({ description = locale('alerts') .. muteStatus, position = 'top', type = 'warning' })
    alertsMuted = data.boolean
    cb("ok")
end)

RegisterNUICallback("toggleAlerts", function(data, cb)
    local muteStatus = data.boolean and locale('disabled') or locale('enabled')
    lib.notify({ description = locale('alerts') .. muteStatus, position = 'top', type = 'warning' })
    alertsDisabled = data.boolean
    cb("ok")
end)

RegisterNUICallback("clearBlips", function(data, cb)
    lib.notify({ description = locale('blips_cleared'), position = 'top', type = 'success' })
    for k, v in pairs(blips) do
        RemoveBlip(v)
    end
    for k, v in pairs(radius2) do
        RemoveBlip(v)
    end
    cb("ok")
end)

RegisterNUICallback("refreshAlerts", function(data, cb)
    local data = lib.callback.await('ps-dispatch:callback:getCalls', false)
    SendNUIMessage({ action = 'setDispatchs', data = data, })
    cb("ok")
end)
