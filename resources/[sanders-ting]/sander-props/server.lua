local QBCore = exports['qb-core']:GetCoreObject()

RegisterCommand("fjernprops", function(source, args, rawCommand)
    local Player = QBCore.Functions.GetPlayer(source)

    if Player and (Player.PlayerData.group == "admin" or Player.PlayerData.group == "god") then
        TriggerClientEvent("myprops:remove", source)
    else
        TriggerClientEvent("chat:addMessage", source, {
            args = {"System", "Du har ikke tilgang til denne kommandoen."}
        })
    end
end, false)
