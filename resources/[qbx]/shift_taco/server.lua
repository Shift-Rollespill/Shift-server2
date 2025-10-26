-- server.lua
local QBCore = exports['qb-core']:GetCoreObject()

-- Discord webhook optional
local DISCORD_WEBHOOK = "https://discord.com/api/webhooks/1425086374167707782/oFqqEpIOTq6eCFrKJC070ujQBHuPxDPymrKa8wH4kKQgDLqH_BErnqu3YOg805YATUyj"

local function sendToDiscord(playerName, action, data)
    if not DISCORD_WEBHOOK or DISCORD_WEBHOOK == "" then return end
    local embed = {{
        title = "Taco Shop Log",
        description = ("**Spiller:** %s\n**Handling:** %s\n**Data:** %s"):format(playerName, action or "-", json.encode(data or {})),
        color = 65280
    }}
    PerformHttpRequest(DISCORD_WEBHOOK, function() end, "POST", json.encode({embeds = embed}), {["Content-Type"] = "application/json"})
end

-- Generic log event (accepts client calling both forms)
RegisterNetEvent('taco:server:log', function(a, b)
    local src = source
    local playerName = GetPlayerName(src) or ("id:"..tostring(src))
    local action, data

    if type(a) == 'string' then
        action = a
        data = b
    elseif type(a) == 'number' and type(b) == 'string' then
        -- legacy calls: (playerServerId, action)
        src = a
        action = b
    end

    print(('[TacoShop] %s utførte %s: %s'):format(playerName, tostring(action or "nil"), json.encode(data or {})))
    sendToDiscord(playerName, action, data)
end)

-- Ingredients check (callback)
lib.callback.register('taco:server:checkIngredients', function(source, recipeKey, amount)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return false end
    local recipe = Config.recipes[recipeKey]
    if not recipe then return false end
    amount = tonumber(amount) or 1
    if amount < 1 then return false end

    for item, count in pairs(recipe.ingredients) do
        local total = count * amount
        local invItem = Player.Functions.GetItemByName(item)
        if not invItem or (invItem.amount or 0) < total then
            return false
        end
    end
    return true
end)

-- Attempt cook
RegisterNetEvent('taco:server:attemptCook', function(recipeKey, amount)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end
    amount = tonumber(amount) or 1
    if amount < 1 then return end

    if not Player.PlayerData or not Player.PlayerData.job or Player.PlayerData.job.name ~= Config.jobName then
        TriggerClientEvent('QBCore:Notify', src, 'Du jobber ikke her!', 'error')
        return
    end

    local recipe = Config.recipes[recipeKey]
    if not recipe then
        TriggerClientEvent('QBCore:Notify', src, 'Ugyldig oppskrift', 'error')
        return
    end

    -- final ingredients check
    for item, count in pairs(recipe.ingredients) do
        local total = count * amount
        local invItem = Player.Functions.GetItemByName(item)
        if not invItem or (invItem.amount or 0) < total then
            TriggerClientEvent('QBCore:Notify', src, 'Du mangler ingredienser!', 'error')
            return
        end
    end

    -- remove ingredients
    for item, count in pairs(recipe.ingredients) do
        local total = count * amount
        Player.Functions.RemoveItem(item, total)
    end

    -- give results
    local resultItem = recipe.result.item
    local resultCount = (recipe.result.count or 1) * amount
    Player.Functions.AddItem(resultItem, resultCount)

    TriggerClientEvent('QBCore:Notify', src, ('Du lagde %s x%d'):format(resultItem, resultCount), 'success')
    TriggerEvent('taco:server:log', src, 'cook', { recipe = recipeKey, amount = amount })
end)

-- Toggle duty via QBCore server event (calls client toggle)
RegisterNetEvent('taco:server:toggleDuty', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end
    if not Player.PlayerData or not Player.PlayerData.job or Player.PlayerData.job.name ~= Config.jobName then
        TriggerClientEvent('QBCore:Notify', src, 'Du jobber ikke her!', 'error')
        return
    end
    -- Trigger QBCore client event to toggle duty (QBCore handles server side status)
    TriggerClientEvent('QBCore:Client:ToggleDuty', src)
    TriggerEvent('taco:server:log', src, 'toggle_duty')
end)

-- Open storage (only job)
RegisterNetEvent('taco:server:openStorage', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end
    if not Player.PlayerData or not Player.PlayerData.job or Player.PlayerData.job.name ~= Config.jobName then
        TriggerClientEvent('QBCore:Notify', src, 'Du jobber ikke her!', 'error')
        return
    end
    -- open stash on client
    TriggerClientEvent('ox_inventory:openInventory', src, 'stash', { id = Config.storageName })
    TriggerEvent('taco:server:log', src, 'open_storage', { stash = Config.storageName })
end)

-- Open tray (everyone)
RegisterNetEvent('taco:server:openTray', function(trayId)
    local src = source
    if not trayId or type(trayId) ~= 'string' then
        TriggerClientEvent('QBCore:Notify', src, 'Ugyldig brett', 'error')
        return
    end
    TriggerClientEvent('ox_inventory:openInventory', src, 'stash', { id = trayId })
    TriggerEvent('taco:server:log', src, 'open_tray', { tray = trayId })
end)

-- Attempt auto-register stash on resource start if RegisterStash is available
AddEventHandler('onResourceStart', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    local ok, _ = pcall(function()
        if exports.ox_inventory and type(exports.ox_inventory.RegisterStash) == 'function' then
            exports.ox_inventory:RegisterStash(Config.storageName, 'Taco Storage', Config.storageSlots, Config.storageWeight, { groups = { [Config.jobName] = 0 } })
            for _, t in ipairs(Config.trays or {}) do
                exports.ox_inventory:RegisterStash(t.id, t.label or t.id, 10, 20000, { shared = true })
            end
        end
    end)
    if ok then print("[taco_server] Attempted auto-register stash.") end
end)
