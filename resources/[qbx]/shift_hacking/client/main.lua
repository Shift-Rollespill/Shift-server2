-- Breach-appen i FruitOS. Appen henter tilstanden (porter, varme, nettverk)
-- herfra; serveren regner alt ut. Tilskuere ved laptopen får samme tilstand.

local resourceName = GetCurrentResourceName()

local function register()
    if GetResourceState('shift_fruitos') ~= 'started' then return end
    exports.shift_fruitos:RegisterApp({
        id = Config.AppId,
        label = 'Breach',
        icon = ('nui://%s/html/icon.svg'):format(resourceName),
        color = { '#0b2a33', '#05121a' },
        -- ?v=… : ny adresse ved hver start, så FiveM ikke viser en gammel utgave
        url = ('nui://%s/html/index.html?v=%d'):format(resourceName, GetGameTimer()),
        width = 1000, height = 500,
        designWidth = 1080, designHeight = 540
    })
end
AddEventHandler('shift_fruitos:ready', register)
CreateThread(function() Wait(1000) register() end)

local function shareState(state)
    if state and GetResourceState('shift_fruitos') == 'started' then
        exports.shift_fruitos:SendAppMessage(Config.AppId, { action = 'state', payload = state }, true)
    end
end

RegisterNUICallback('getState', function(_, cb)
    local state = lib.callback.await('shift_hacking:getState', false)
    cb(state or {})
    shareState(state)
end)

-- Noen kom bort til laptopen: send tilstanden på nytt.
AddEventHandler('shift_fruitos:mirrorJoin', function()
    CreateThread(function() shareState(lib.callback.await('shift_hacking:getState', false)) end)
end)
