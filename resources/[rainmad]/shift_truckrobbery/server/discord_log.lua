discordLog = {
    enabled = false,
    webhook = 'https://discord.com/api/webhooks/1273230382594003019/FqPU9b0Fq',
}

local colors = {
    green = 10741301,
    red = 16729344,
}
local os_date = os.date
discordLog.sendLog = function(player, action, data)
    local title = ''
    local description = ''
    local color = colors.green

    if action == 'money_collected' then
        title = 'Money collected'
        color = colors.red
        description = ('**Server ID:** %s\n**Identifier:** %s\n**Name:** %s\n**Plate:** %s\n**Money:** %s'):format(player.playerId, player.identifier, player.name, data.plate, data.money)
    elseif action == 'buy' then
        title = 'Item bought'
        color = colors.green
        description = ('**Server ID:** %s\n**Identifier:** %s\n**Name:** %s\n\n**Item:** %sx %s\n**Price:** %s'):format(player.playerId, player.identifier, player.name, data.quantity, data.name, data.price * data.quantity)
    elseif action == 'item_collected' then
        title = 'Item bought'
        color = colors.green
        description = ('**Server ID:** %s\n**Identifier:** %s\n**Name:** %s\n\n**Items:** %s'):format(player.playerId, player.identifier, player.name, data.itemListStr)
    end

    PerformHttpRequest(discordLog.webhook, function() end, 'POST', json.encode({ embeds = { { title = title, color = color, description = description, timestamp = os_date('!%Y-%m-%dT%H:%M:%SZ') } } }), { ['Content-Type'] = 'application/json' })
end
