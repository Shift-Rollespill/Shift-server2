discordLog = {
    enabled = false,
    webhook = 'https://discord.com/api/webhooks/1273230382594003019/FqPU9b0FqkRO',
}

local colors = {
    green = 10741301,
    red = 16729344,
    purple = 8388736,
}
local os_date = os.date
discordLog.sendLog = function(player, action, data)
    local title = ''
    local description = ''
    local color = colors.green

    if action == 'buy' then
        title = 'Item bought'
        color = colors.green
        description = ('**Server ID:** %s\n**Identifier:** %s\n**Name:** %s\n\n**Item:** %sx %s\n**Price:** %s'):format(player.playerId, player.identifier, player.name, data.quantity, data.name, data.price * data.quantity)
    elseif action == 'sell' then
        title = 'Item sold'
        color = colors.red
        description = ('**Server ID:** %s\n**Identifier:** %s\n**Name:** %s\n\n**Item:** %sx %s\n**Price:** %s'):format(player.playerId, player.identifier, player.name, data.quantity, data.name, data.price * data.quantity)
    elseif action == 'trade' then
        title = 'Item traded'
        color = colors.red
        description = ('**Server ID:** %s\n**Identifier:** %s\n**Name:** %s\n\n**Item:** %sx %s\n**Received Item(s):** \n%s'):format(player.playerId, player.identifier, player.name, data.quantity, data.name, data.tradeItemsStr)
    elseif action == 'job_start' then
        title = 'Job received'
        color = colors.green
        description = ('**Server ID:** %s\n**Identifier:** %s\n**Name:** %s\n**House Type:** %s\n**House Index:** %s\n**House Coords:** %s'):format(player.playerId, player.identifier, player.name, data.type, data.houseIndex, data.coords)
    elseif action == 'job_cancel' then
        title = 'Job canceled'
        color = colors.red
        description = ('**Server ID:** %s\n**Identifier:** %s\n**Name:** %s'):format(player.playerId, player.identifier, player.name)
    elseif action == 'safe_open' then
        title = 'Safe opened'
        color = colors.purple
        description = ('**Server ID:** %s\n**Identifier:** %s\n**Name:** %s\n**House Type:** %s\n**House Index:** %s\n**Item(s):** \n%s'):format(player.playerId, player.identifier, player.name, data.type, data.houseIndex, data.rewardsStr)
    elseif action == 'location_search' then
        title = 'Location searched'
        color = colors.purple
        description = ('**Server ID:** %s\n**Identifier:** %s\n**Name:** %s\n**House Type:** %s\n**House Index:** %s\n**Item(s):** \n%s'):format(player.playerId, player.identifier, player.name, data.type, data.houseIndex, data.rewardsStr)
    elseif action == 'object_collect' then
        title = 'Object collected'
        color = colors.purple
        description = ('**Server ID:** %s\n**Identifier:** %s\n**Name:** %s\n**House Type:** %s\n**House Index:** %s\n**Item:** %s'):format(player.playerId, player.identifier, player.name, data.type, data.houseIndex, data.itemStr)
    end

    PerformHttpRequest(discordLog.webhook, function() end, 'POST', json.encode({ embeds = { { title = title, color = color, description = description, timestamp = os_date('!%Y-%m-%dT%H:%M:%SZ') } } }), { ['Content-Type'] = 'application/json' })
end
