RegisterNetEvent('police:server:policeAlert', function(message)
    TriggerClientEvent('shift_police:client:legacyPoliceAlert', source, message)
end)
