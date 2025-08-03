---@type boolean
local chatInputActive, chatInputActivating, chatHidden, chatLoaded = false, false, true, false

-- Register events in batch
for _, eventName in ipairs({
    'chatMessage', 'chat:addTemplate', 'chat:addMessage', 'chat:addSuggestion',
    'chat:addSuggestions', 'chat:removeSuggestion', 'chat:clear', '__cfx_internal:serverPrint',
    '_chat:messageEntered'
}) do
    RegisterNetEvent(eventName)
end

---@param author string
---@param ctype string|false
---@param text string
AddEventHandler('chatMessage', function(author, ctype, text)
    SendNUIMessage({
        type = 'ON_MESSAGE',
        message = {
            template = string.format('<div class="chat-message %s"><div class="chat-message-body"><strong>{0}:</strong> {1}</div></div>', ctype or "normal"),
            args = { author, text }
        }
    })
end)

AddEventHandler('__cfx_internal:serverPrint', function(msg)
    SendNUIMessage({ type = 'ON_MESSAGE', message = { templateId = 'print', multiline = true, args = { msg } } })
end)

AddEventHandler('chat:addMessage', function(message)
    SendNUIMessage({ type = 'ON_MESSAGE', message = message })
end)

AddEventHandler('chat:addSuggestion', function(name, help, params)
    SendNUIMessage({ type = 'ON_SUGGESTION_ADD', suggestion = { name = name, help = help, params = params or nil } })
end)

AddEventHandler('chat:addSuggestions', function(suggestions)
    for _, suggestion in ipairs(suggestions) do
        SendNUIMessage({ type = 'ON_SUGGESTION_ADD', suggestion = suggestion })
    end
end)

AddEventHandler('chat:removeSuggestion', function(name)
    SendNUIMessage({ type = 'ON_SUGGESTION_REMOVE', name = name })
end)

AddEventHandler('chat:addTemplate', function(id, html)
    SendNUIMessage({ type = 'ON_TEMPLATE_ADD', template = { id = id, html = html } })
end)

AddEventHandler('chat:clear', function()
    SendNUIMessage({ type = 'ON_CLEAR' })
end)

---@param data table
---@param cb function
RegisterNUICallback('chatResult', function(data, cb)
    chatInputActive = false
    SetNuiFocus(false, false)

    if not data.canceled and data.message then
        local message = data.message
        local playerId = PlayerId()
        if message:sub(1,1) == '/' then
            ExecuteCommand(message:sub(2))
        else
            TriggerServerEvent('_chat:messageEntered', GetPlayerName(playerId), {0, 153, 255}, message)
        end
    end
    cb('ok')
end)

local function refreshCommands()
    local commands = GetRegisteredCommands and GetRegisteredCommands() or {}
    local suggestions = {}
    for _, cmd in ipairs(commands) do
        if IsAceAllowed(('command.%s'):format(cmd.name)) then
            suggestions[#suggestions+1] = { name = '/' .. cmd.name, help = '' }
        end
    end
    TriggerEvent('chat:addSuggestions', suggestions)
end

local function refreshThemes()
    local themes = {}
    for i = 0, GetNumResources() - 1 do
        local res = GetResourceByFindIndex(i)
        if GetResourceState(res) == 'started' then
            local themeName = GetResourceMetadata(res, 'chat_theme')
            if themeName then
                local extra = json.decode(GetResourceMetadata(res, 'chat_theme_extra') or '{}')
                extra.baseUrl = 'nui://'..res..'/'
                themes[themeName] = extra
            end
        end
    end
    SendNUIMessage({ type = 'ON_UPDATE_THEMES', themes = themes })
end

-- Combined resource handlers
AddEventHandler('onClientResourceStart', function() refreshCommands(); refreshThemes() end)
AddEventHandler('onClientResourceStop', function() refreshCommands(); refreshThemes() end)

RegisterNUICallback('loaded', function(_, cb)
    TriggerServerEvent('chat:init')
    refreshCommands()
    refreshThemes()
    chatLoaded = true
    cb('ok')
end)

RegisterCommand('limpar', function() TriggerEvent('chat:clear') end, false)

CreateThread(function()
    SetTextChatEnabled(false)
    SetNuiFocus(false, false)
    while true do
        Wait(0)
        if not chatInputActive and IsControlPressed(0, 245) then
            chatInputActive, chatInputActivating = true, true
            SendNUIMessage({ type = 'ON_OPEN' })
        elseif chatInputActivating and not IsControlPressed(0, 245) then
            SetNuiFocus(true, false)
            chatInputActivating = false
        end

        if chatLoaded then
            local hiddenNow = IsPauseMenuActive() or IsScreenFadedOut()
            if chatHidden ~= hiddenNow then
                chatHidden = hiddenNow
                SendNUIMessage({ type = 'ON_SCREEN_STATE_CHANGE', shouldHide = chatHidden })
            end
        end
    end
end)
