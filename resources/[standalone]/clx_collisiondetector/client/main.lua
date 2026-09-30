local uiOpen = false
local nextRequestId = 0
local pendingRequests = {}

-- Uses a lightweight GTA feed notification instead of adding notify dependencies.
local function notify(data)
    if type(data) ~= 'table' then
        return
    end

    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(data.description or '')
    EndTextCommandThefeedPostTicker(false, false)
end

-- Wraps NUI-to-server requests with request ids and a timeout for long scans.
local function requestServer(action, cb)
    nextRequestId = nextRequestId + 1
    local requestId = nextRequestId

    pendingRequests[requestId] = cb
    TriggerServerEvent('clx_collisiondetector:server:request', requestId, action)

    SetTimeout(300000, function()
        local pending = pendingRequests[requestId]

        if not pending then
            return
        end

        pendingRequests[requestId] = nil
        pending({
            ok = false,
            error = 'No response received from the server.'
        })
    end)
end

-- Centralizes NUI focus changes so command and export toggles behave the same.
local function setUiOpen(open)
    uiOpen = open == true
    SetNuiFocus(uiOpen, uiOpen)

    SendNUIMessage({
        action = uiOpen and 'open' or 'close'
    })
end

-- Server-authorized UI state changes are the only way to open the panel.
RegisterNetEvent('clx_collisiondetector:client:setUiOpen', function(open)
    setUiOpen(open == true)
end)

-- Toggle support is kept client-side only after the server has already approved the action.
RegisterNetEvent('clx_collisiondetector:client:toggleUi', function()
    setUiOpen(not uiOpen)
end)

-- Notification payloads stay minimal so the server controls the roleplay-friendly text.
RegisterNetEvent('clx_collisiondetector:client:notify', function(data)
    notify(data)
end)

-- Matches async server responses back to the original NUI callback.
RegisterNetEvent('clx_collisiondetector:client:response', function(requestId, response)
    local cb = pendingRequests[requestId]

    if not cb then
        return
    end

    pendingRequests[requestId] = nil
    cb(response)
end)

-- Streams scan progress into the NUI without letting the browser trigger trusted logic directly.
RegisterNetEvent('clx_collisiondetector:client:scanProgress', function(payload)
    SendNUIMessage({
        action = 'scanProgress',
        payload = payload or {}
    })
end)

-- Closing the browser panel only changes local focus; access checks remain server-side for opening/scanning.
RegisterNUICallback('close', function(_, cb)
    setUiOpen(false)
    cb({ ok = true })
end)

-- All scan work is requested from the server because filesystem access and permissions must be trusted.
RegisterNUICallback('scan', function(_, cb)
    requestServer('scan', function(result)
        cb(result or {
            ok = false,
            error = 'No response received from the server.'
        })
    end)
end)

-- Loads the in-memory server report when an admin reopens the UI.
RegisterNUICallback('getLastReport', function(_, cb)
    requestServer('getLastReport', function(result)
        cb(result or {
            ok = false,
            error = 'No response received from the server.'
        })
    end)
end)

-- Cancel requests are forwarded to the server-side scan state.
RegisterNUICallback('cancelScan', function(_, cb)
    requestServer('cancelScan', function(result)
        cb(result or {
            ok = false,
            error = 'No response received from the server.'
        })
    end)
end)

-- The ready callback lets the NUI bootstrap without depending on any immediate server response.
RegisterNUICallback('ready', function(_, cb)
    cb({ ok = true })
end)

-- Always release focus when this resource stops while the panel is open.
AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() or not uiOpen then
        return
    end

    SetNuiFocus(false, false)
end)
