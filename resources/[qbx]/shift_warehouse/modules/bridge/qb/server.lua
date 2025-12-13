local bridge = {}
local QBCore = exports['qb-core']:GetCoreObject()

-- Klient-event for når spilleren har lastet inn
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    -- Her kan du f.eks. sette en flagg eller kjøre kode
    print("Player loaded!")
    LocalPlayer.state.isLoggedIn = true
end)

-- Klient-event for når spilleren logger ut
RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    print("Player unloaded!")
    LocalPlayer.state.isLoggedIn = false
end)

-- Sjekk om spilleren har lastet inn
function bridge.hasPlayerLoaded()
    return LocalPlayer.state.isLoggedIn
end

-- Hent spillerdata fra serveren via QB
function bridge.getPlayer(source)
    return QBCore.Functions.GetPlayer(source)
end

-- Sjekk antall politi på vakt
function bridge.checkCopCount()
    local amount = 0
    local players = QBCore.Functions.GetQBPlayers()

    for _, player in pairs(players) do
        if player.PlayerData.job.type == 'leo' and player.PlayerData.job.onduty then
            amount += 1
        end
    end
    return amount
end

-- Sjekk om spiller har politi-jobb
function bridge.hasPoliceJob(source)
    local player = QBCore.Functions.GetPlayer(source)
    if player and player.PlayerData.job.name == 'police' then
        return true
    end
    return false
end

return bridge
