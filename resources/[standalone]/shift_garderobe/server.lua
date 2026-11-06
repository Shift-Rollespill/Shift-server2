-- Admin-kommando for å åpne garderoben hvor som helst (ACE: command.garderobe).
if Config.Command and Config.Command ~= "" then
    RegisterCommand(Config.Command, function(source)
        if source <= 0 then return end
        TriggerClientEvent("shift_garderobe:client:open", source)
    end, true)
end
