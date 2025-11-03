-- Event triggered on player died
RegisterNetEvent('qbx_medical:server:onPlayerDied', function()
    local src = source
    TriggerClientEvent(_e('client:setPlayerDeathStatus'), src, true)
end)

-- Event triggered on player spawn
RegisterNetEvent('qbx_medical:server:playerRespawned', function()
    local src = source
    TriggerClientEvent(_e('client:setPlayerDeathStatus'), src, false)
end)
