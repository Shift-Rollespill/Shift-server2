-- Holder kartdata (steder, veier, punkter, aktive GTA-soner, kategorier) fra serveren og
-- sender den videre til NUI. Etikettlaget i kartet tegnes ut fra dette. Serveren sender
-- hele dataen på nytt når webkartskaperen har lagret.

local Data = nil

PM = PM or {}

function PM.KartData()
    return Data
end

RegisterNetEvent('cl-map:client:data', function(d)
    Data = d or { kart = {} }
    SendNUIMessage({ action = 'kartData', data = Data })
end)

CreateThread(function()
    Wait(2000)
    TriggerServerEvent('cl-map:server:hent')
end)
