-- Modern command suggestions for clients
local function refreshCommands(player)
    local registered = GetRegisteredCommands and GetRegisteredCommands() or {}
    local suggestions = {}
    for _, cmd in ipairs(registered) do
        if IsPlayerAceAllowed(player, 'command.'..cmd.name) then
            suggestions[#suggestions+1] = { name='/'..cmd.name, help='' }
        end
    end
    TriggerClientEvent('chat:addSuggestions', player, suggestions)
end

AddEventHandler('chat:init', function() refreshCommands(source) end)

AddEventHandler('onServerResourceStart', function()
    Wait(500)
    for _, player in ipairs(GetPlayers()) do
        refreshCommands(player)
    end
end)

-- Message event (holdes til du migrerer)
AddEventHandler('_chat:messageEntered', function(author, color, message)
    if message and author then
        TriggerEvent('chatMessage', source, author, message)
    end
end)

-- Modern fallback
AddEventHandler('__cfx_internal:commandFallback', function(command)
    local name = GetPlayerName(source)
    TriggerEvent('chatMessage', source, name, '/'..command)
    if not WasEventCanceled() then
        TriggerClientEvent('chatMessage', -1, name, false, '/'..command)
    end
    CancelEvent()
end)
