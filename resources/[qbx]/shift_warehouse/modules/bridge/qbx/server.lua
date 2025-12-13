local bridge = {}

-- Spilleren har lastet inn
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    LocalPlayer.state.isLoggedIn = true
    print("Player loaded!")
end)

-- Spilleren logger ut
RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    LocalPlayer.state.isLoggedIn = false
    print("Player unloaded!")
end)

-- Sjekk om spilleren har lastet inn
function bridge.hasPlayerLoaded()
    return LocalPlayer.state.isLoggedIn
end

-- Hent spillerdata
function bridge.getPlayer(source)
    return exports.qbx_core:GetPlayer(source)
end

-- Sjekk antall politi på vakt
function bridge.checkCopCount()
    return exports.qbx_core:GetDutyCountType('leo')
end

-- Sjekk om spiller har politi-jobb
function bridge.hasPoliceJob(source)
    return exports.qbx_core:HasPrimaryGroup(source, 'police') or false
end

return bridge
