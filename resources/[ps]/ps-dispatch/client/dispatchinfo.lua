-- /dispatchinfo: viser en forklaring av hvordan dispatchen fungerer.
-- Panelet ligger i html/shift-info.js og bruker samme design som dispatchkortene.

local infoOpen = false

local function closeInfo()
    if not infoOpen then return end
    infoOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'shiftDispatchInfo', data = { open = false } })
end

RegisterCommand('dispatchinfo', function()
    if infoOpen then return closeInfo() end
    infoOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'shiftDispatchInfo',
        data = {
            open = true,
            respondKey = Config.RespondKeybind or 'E',
            menuKey = Config.OpenDispatchMenu or 'J',
        }
    })
end, false)

RegisterNUICallback('closeDispatchInfo', function(_, cb)
    closeInfo()
    cb('ok')
end)

CreateThread(function()
    TriggerEvent('chat:addSuggestion', '/dispatchinfo', 'Forklaring av hvordan dispatchen fungerer')
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and infoOpen then SetNuiFocus(false, false) end
end)
