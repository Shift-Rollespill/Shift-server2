local bridge = {}

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    LocalPlayer.state.isLoggedIn = true
end)

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    OnPlayerUnload()
end)

function bridge.hasPlayerLoaded()
    return LocalPlayer.state.isLoggedIn
end

return bridge