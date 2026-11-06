return {
    updateInterval = 5, -- how often to update player data in minutes

    money = {
        ---@alias MoneyType 'cash' | 'bank' | 'crypto'
        ---@alias Money {cash: number, bank: number, crypto: number}
        ---@type Money
        moneyTypes = { cash = 3000, bank = 2500, crypto = 0 }, -- type = startamount (Shift: cash dekker klasse B hos shift_dmv 700+1540, bank dekker leiebil 500+1000 depositum) - Add or remove money types for your server (for ex. blackmoney = 0), remember once added it will not be removed from the database!
        dontAllowMinus = { 'cash', 'crypto' }, -- Money that is not allowed going in minus
        paycheckTimeout = 30, -- The time in minutes that it will give the paycheck (Shift: payment i jobs.lua er per 30 min)
        paycheckSociety = true -- If true paycheck will come from the society account that the player is employed at
    },

    player = {
        hungerRate = 4.0, -- Rate at which hunger goes down.
        thirstRate = 3.4, -- Rate at which thirst goes down.

        ---@enum BloodType
        bloodTypes = {
            'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-',
        },

        ---@alias UniqueIdType 'citizenid' | 'AccountNumber' | 'PhoneNumber' | 'FingerId' | 'WalletId' | 'SerialNumber'
        ---@type table<UniqueIdType, {valueFunction: function}>
        identifierTypes = {
            citizenid = {
                valueFunction = function()
                    return lib.string.random('A.......')
                end,
            },
            AccountNumber = {
                valueFunction = function()
                    return 'US0' .. math.random(1, 9) .. 'QBX' .. math.random(1111, 9999) .. math.random(1111, 9999) .. math.random(11, 99)
                end,
            },
            PhoneNumber = {
                valueFunction = function()
                    return math.random(100,999) .. math.random(1000000,9999999)
                end,
            },
            FingerId = {
                valueFunction = function()
                    return lib.string.random('...............')
                end,
            },
            WalletId = {
                valueFunction = function()
                    return 'QB-' .. math.random(11111111, 99999999)
                end,
            },
            SerialNumber = {
                valueFunction = function()
                    return math.random(11111111, 99999999)
                end,
            },
        }
    },

    ---@alias TableName string
    ---@alias ColumnName string
    ---@type [TableName, ColumnName][]
    characterDataTables = {
        -- Removed: the live `properties` table has neither `owner_citizenid`
        -- nor `owner` (verified via `SHOW COLUMNS FROM properties`) -- it
        -- actually has `ownerid` (int), plus `buildingid`/`renterid`/
        -- `priceid`/`rentpriceid`, a different/more normalized schema than
        -- shift_properties/property.sql's simple `owner varchar` column.
        -- shift_properties' own Lua (server/property.lua) queries `owner`
        -- too, so it's very likely ALSO broken against this live table --
        -- that's a separate, bigger pre-existing issue worth its own
        -- investigation, out of scope to guess-fix here. Character deletion
        -- just needs this cascade removed so it stops failing the whole
        -- transaction; it does NOT clean up that character's properties
        -- rows anymore -- those would need their own cleanup path once the
        -- real schema/ownership mismatch is sorted out.
        {'bank_accounts_new', 'id'},
        {'playerskins', 'citizenid'},
        {'player_mails', 'citizenid'},
        {'player_outfits', 'citizenid'},
        {'player_vehicles', 'citizenid'},
        {'player_groups', 'citizenid'},
        {'players', 'citizenid'},
    }, -- Rows to be deleted when the character is deleted

    server = {
        pvp = true, -- Enable or disable pvp on the server (Ability to shoot other players)
        closed = false, -- Set server closed (no one can join except people with ace permission 'qbadmin.join')
        closedReason = 'Server Closed', -- Reason message to display when people can't join the server
        whitelist = false, -- Enable or disable whitelist on the server
        whitelistPermission = 'admin', -- Permission that's able to enter the server when the whitelist is on
        discord = 'https://discord.gg/nGgsDwUYQC', -- Discord invite link
        checkDuplicateLicense = false, -- Check for duplicate rockstar license on join
        ---@deprecated use cfg ACE system instead
        permissions = { 'god', 'admin', 'mod' }, -- Add as many groups as you want here after creating them in your server.cfg
    },

    characters = {
        playersNumberOfCharacters = {
            ['license2:xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx'] = 5,
        },

        -- TEMPORARY: bumped 2 -> 3 for testing shift_charselect's create/delete flow.
        -- Revert to 2 once the extra test character has been deleted.
        defaultNumberOfCharacters = 3,
    },

    logging = {
        webhook = {
            ['default'] = "https://discord.com/api/webhooks/1386759824116809870/cuZK9BCR479DKtHQ6Ivc-y7x6r7RVmnstTJBJqWLfwTIy-6ypwoxL6dB7hbzHItRd2hp",
            ['joinleave'] = "https://discord.com/api/webhooks/1386759895340023979/v1vVIODXlLKaXoQy4sgqnJNDy5KLKN5wyUGlJH6AmxVXqVkwZhpVuFY6zea2avpywAwA",
            ['ooc'] = "https://discord.com/api/webhooks/1386759944732283011/ne1ngMBLLeon82YXs79rmnE9wuUYJTnmUoPE2GgskhV7Z9-xnwVspkQsImMXDerxq2VW",
            ['anticheat'] = "https://discord.com/api/webhooks/1386759992455204954/zQ0167nAcXIoD8D03wOamS481Jn0YVuWMonzlBwp8oTxWvse-quwVk34hiDBGRMuS-lH",
            ['playermoney'] = "https://discord.com/api/webhooks/1386760041259864074/mOTaYJ6Jw2xOMDs3zUinI5K65013WeVhyUL8lWHdXgEMf99JuNieLlzFNbncUo8Q8zji",
            ['shift_adminmenu'] = 'https://discord.com/api/webhooks/1457058318995554415/mqpM_00nO_vDEY88cOh1yPIAhypI8CPE2X55R-b7rN4PLbL2tdQYKGFndj_kEb8STm45'
        },
        role = {}
    },

    giveVehicleKeys = function(src, plate, vehicle)
        return exports.shift_vehiclekeys:GiveKeys(src, vehicle)
    end,

    ---Shift: trekker lønna fra bedriftskontoen (shift_management/server/sv_economy.lua).
    ---Offentlige etater dekkes av staten når kontoen er tom; private bedrifter kan gå konkurs.
    ---@return boolean paid true hvis lønna skal utbetales
    payFromSociety = function(player, society, amount)
        if type(society) ~= 'string' or society == '' then return false end
        local data = player.PlayerData
        local name = data.charinfo and ('%s %s'):format(data.charinfo.firstname or '', data.charinfo.lastname or '') or nil
        local ok, paid = pcall(function()
            return exports.shift_management:PayWage(society, amount, data.source, name)
        end)
        if not ok then lib.print.error(('payFromSociety: %s'):format(paid)) end
        return ok and paid == true
    end,

    ---Paycheck function
    ---@param player Player Player object
    ---@param payment number Payment amount
    sendPaycheck = function(player, payment)
        local data = player.PlayerData or player
        local source = data.source or player.source
        local job = data.job or {}
        local jobName = job.name
        local jobLabel = job.label or jobName or 'NAV'
        local paycheckTitle = ('Lønn fra %s'):format(jobLabel)
        local gross = math.floor(tonumber(payment) or 0)
        if gross <= 0 then return end

        local paycheck = exports.shift_nav:CalculatePaycheck(data.citizenid, jobName, gross)
        local net = paycheck.net or gross
        local tax = paycheck.tax or 0

        if player.Functions and player.Functions.AddMoney then
            player.Functions.AddMoney('bank', net, 'shift-nav-paycheck')
            TriggerClientEvent('shift_banking:client:refresh', source)
        end

        local message = ('%s Kr'):format(net)
        local phone = GetResourceState('shift_telefon') == 'started' and 'shift_telefon' or GetResourceState('lb-phone') == 'started' and 'lb-phone'
        if phone then
            exports[phone]:SendNotification(source, {
                app = 'shift-faktura',
                title = paycheckTitle,
                content = message,
                icon = 'nui://shift-faktura/ui/bank.jpg',
                sound = true,
            })
        else
            exports.qbx_core:Notify(source, ('%s: %s'):format(paycheckTitle, message), 'success', 15000)
        end
        exports.shift_nav:SendPaycheckLog(('[%s] fikk %s Kr i lønn fra %s%s.'):format(
            GetPlayerName(source) or 'Ukjent',
            net,
            jobLabel,
            tax > 0 and (' etter %s Kr skatt'):format(tax) or ''
        ))
    end,
}
