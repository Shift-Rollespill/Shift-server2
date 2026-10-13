if GetResourceState('qbx_core') ~= 'started' then
    return {}
end

local Bridge = {}

-- Ytelse: PlayerData caches lokalt og oppdateres av qbx_core sin egen
-- SetPlayerData-event (samme monster som qbx_core/modules/playerdata.lua).
-- HUD-en leste den via export 4 ganger i sekundet, og hver gang ble hele
-- PlayerData-tabellen kopiert mellom ressursene. Er cachen ikke fylt enna
-- (ikke innlogget / eventen ikke kommet), faller den tilbake til exporten.
local playerData

local function fetch()
    return exports.qbx_core:GetPlayerData() or {}
end

RegisterNetEvent('QBCore:Player:SetPlayerData', function(value)
    if type(value) == 'table' then playerData = value end
end)

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    playerData = nil
end)

function Bridge.GetPlayerData()
    if not playerData or not playerData.metadata then
        playerData = fetch()
    end
    return playerData
end

function Bridge.RefreshPlayerData()
    playerData = fetch()
end

return Bridge
