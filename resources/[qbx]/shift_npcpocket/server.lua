---@class Config
local Config = Config

RegisterServerEvent('my_pickpocket_qbox:giveItem', function()
    local src = source
    local xPlayer = exports.qbx_core:GetPlayer(src)

    -- Trekker random item fra listen
    local itemData = Config.Items[math.random(#Config.Items)]

    if itemData.name == 'money' then
        -- Gi penger
        local amount = math.random(itemData.min, itemData.max)
        xPlayer.Functions.AddMoney(itemData.account, amount, 'Pickpocket reward')

        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Pickpocket',
            description = ('Du fikk $%s!'):format(amount),
            type = 'success'
        })
    else
        -- Gi vanlig item
        exports.ox_inventory:AddItem(src, itemData.name, itemData.min, itemData.max)

        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Pickpocket',
            description = ('Du stjal en %s!'):format(itemData.name),
            type = 'success'
        })
    end
end)

RegisterServerEvent('my_pickpocket_qbox:fail', function(pedNetId)
    local src = source

    if math.random(100) <= Config.AngerChance then
        -- NPC angriper
        TriggerClientEvent('my_pickpocket_qbox:npcAttack', src, pedNetId)
    elseif math.random(100) <= Config.DispatchChance then
        -- NPC ringer politiet
        TriggerClientEvent('my_pickpocket_qbox:client:npcDispatch', src)
    end
end)
