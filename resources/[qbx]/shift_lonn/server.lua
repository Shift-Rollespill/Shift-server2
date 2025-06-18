local skattRegister = {}

local function NormalizeCID(cid)
    return type(cid) == "string" and cid:upper() or nil
end

local function SendWebhookLog(message)
    if not Config.Webhook.enabled or not Config.Webhook.url then return end

    PerformHttpRequest(Config.Webhook.url, function() end, 'POST', json.encode({
        username = Config.Webhook.name or 'shift_lonn',
        embeds = {{
            title = '💸 Lønningsuttak',
            description = message,
            color = Config.Webhook.color or 16777215,
            footer = { text = os.date('%Y-%m-%d %H:%M:%S') }
        }}
    }), { ['Content-Type'] = 'application/json' })
end

CreateThread(function()
    exports.oxmysql:execute([[
        CREATE TABLE IF NOT EXISTS shift_lonn (
            citizenid VARCHAR(50) PRIMARY KEY,
            amount INT DEFAULT 0
        );
    ]])
end)

exports('AddToPaycheck', function(citizenid, amount)
    citizenid = NormalizeCID(citizenid)
    if not citizenid then return end

    exports.oxmysql:update(
        'INSERT INTO shift_lonn (citizenid, amount) VALUES (?, ?) ON DUPLICATE KEY UPDATE amount = amount + ?',
        { citizenid, amount, amount }
    )
end)

exports('GetPaycheck', function(citizenid)
    citizenid = NormalizeCID(citizenid)
    if not citizenid then return 0 end

    local result = exports.oxmysql:singleSync('SELECT amount FROM shift_lonn WHERE citizenid = ?', { citizenid })
    return result and result.amount or 0
end)

exports('WithdrawPaycheck', function(citizenid)
    citizenid = NormalizeCID(citizenid)
    if not citizenid then print("[SHIFT_LONN] ❌ Mangler citizenid!") return 0 end

    local result = exports.oxmysql:singleSync('SELECT amount FROM shift_lonn WHERE citizenid = ?', { citizenid })
    local amount = result and result.amount or 0

    exports.oxmysql:update('UPDATE shift_lonn SET amount = 0 WHERE citizenid = ?', { citizenid })
    return amount
end)

exports('GetPlayerSkatt', function(citizenid)
    return skattRegister[NormalizeCID(citizenid)] or 22.0
end)

RegisterNetEvent('shift_lonn:withdraw', function()
    local src = source
    local Player = exports.qbx_core:GetPlayer(src)
    if not Player then return end

    local citizenid = NormalizeCID(Player.PlayerData.citizenid)
    local amount = exports.shift_lonn:WithdrawPaycheck(citizenid)

    if amount > 0 then
        Player.Functions.AddMoney('bank', amount, 'Paycheck Withdraw')
        exports.qbx_core:Notify(src, ('Du tok ut $%s fra lønningskontoen.'):format(amount))

        SendWebhookLog(('[%s] (%s) tok ut $%s fra lønningskontoen.'):format(
            GetPlayerName(src),
            citizenid,
            amount
        ))
    else
        exports.qbx_core:Notify(src, 'Du har ingen lønnsslipper her nå.', 'error')
    end
end)

lib.callback.register('shift_lonn:getSkattOgBelop', function(src)
    local Player = exports.qbx_core:GetPlayer(src)
    if not Player then return { skatt = 0, belop = 0 } end

    local citizenid = string.upper(Player.PlayerData.citizenid)
    local skatt = exports.shift_lonn:GetPlayerSkatt(citizenid)
    local belop = exports.shift_lonn:GetPaycheck(citizenid)

    return { skatt = skatt, belop = belop }
end)
