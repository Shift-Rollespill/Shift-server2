return {
    updateInterval = 5, -- how often to update player data in minutes

    money = {
        ---@alias MoneyType 'cash' | 'bank' | 'crypto'
        ---@alias Money {cash: number, bank: number, crypto: number}
        ---@type Money
        moneyTypes = { cash = 0, bank = 0, crypto = 0 }, -- type = startamount - Add or remove money types for your server (for ex. blackmoney = 0), remember once added it will not be removed from the database!
        dontAllowMinus = { 'cash', 'crypto' }, -- Money that is not allowed going in minus
        paycheckTimeout = 40, -- The time in minutes that it will give the paycheck
        paycheckSociety = false -- If true paycheck will come from the society account that the player is employed at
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
        {'properties', 'owner_citizenid'},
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
        playersNumberOfCharacters = { -- Define maximum amount of player characters by rockstar license (you can find this license in your server's database in the player table)
            ['license2:xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx'] = 5,
        },

        defaultNumberOfCharacters = 3, -- Define maximum amount of default characters (maximum 3 characters defined by default)
    },

    -- this configuration is for core events only. putting other webhooks here will have no effect
    logging = {
        webhook = {
            ['default'] = "https://discord.com/api/webhooks/1386759824116809870/cuZK9BCR479DKtHQ6Ivc-y7x6r7RVmnstTJBJqWLfwTIy-6ypwoxL6dB7hbzHItRd2hp", -- default
            ['joinleave'] = "https://discord.com/api/webhooks/1386759895340023979/v1vVIODXlLKaXoQy4sgqnJNDy5KLKN5wyUGlJH6AmxVXqVkwZhpVuFY6zea2avpywAwA", -- default
            ['ooc'] = "https://discord.com/api/webhooks/1386759944732283011/ne1ngMBLLeon82YXs79rmnE9wuUYJTnmUoPE2GgskhV7Z9-xnwVspkQsImMXDerxq2VW", -- default
            ['anticheat'] = "https://discord.com/api/webhooks/1386759992455204954/zQ0167nAcXIoD8D03wOamS481Jn0YVuWMonzlBwp8oTxWvse-quwVk34hiDBGRMuS-lH", -- default
            ['playermoney'] = "https://discord.com/api/webhooks/1386760041259864074/mOTaYJ6Jw2xOMDs3zUinI5K65013WeVhyUL8lWHdXgEMf99JuNieLlzFNbncUo8Q8zji", -- default
            ['shift_adminmenu'] = 'https://discord.com/api/webhooks/1457058318995554415/mqpM_00nO_vDEY88cOh1yPIAhypI8CPE2X55R-b7rN4PLbL2tdQYKGFndj_kEb8STm45'
        },
        role = {} -- Role to tag for high priority logs. Roles use <@%roleid> and users/channels are <@userid/channelid>
    },

    giveVehicleKeys = function(src, plate, vehicle)
        return exports.shift_vehiclekeys:GiveKeys(src, vehicle)
    end,

    getSocietyAccount = function(society)
        return exports['tgg-banking']:GetSocietyAccountMoney(society)
    end,

    removeSocietyMoney = function(society, amount)
        return exports['tgg-banking']:RemoveSocietyMoney(society, amount)
    end,

    ---Paycheck function
    ---@param player Player Player object
    ---@param payment number Payment amount
    sendPaycheck = function(player, payment)
        local citizenid = player.citizenid or (player.PlayerData and player.PlayerData.citizenid)
        if not citizenid then
            print('⚠️ [shift_lonn] Klarte ikke hente citizenid for spiller.')
            return
        end
    
        citizenid = string.upper(citizenid)
    
        local skatt = exports.shift_lonn:GetPlayerSkatt(citizenid)
        local netto = math.floor(payment - (payment * (skatt / 100)))
    
        -- Legg til lønn
        exports.shift_lonn:AddToPaycheck(citizenid, netto)
    
        -- Hent ny saldo
        local saldo = exports.shift_lonn:GetPaycheck(citizenid)
    
        -- Din ønskede tekst:
        local melding = ('Du fikk %s Kr, etter %.2f%% i skatt har du %s kr på lønningskontoret!'):format(payment, skatt, saldo)
    
        exports.qbx_core:Notify(player.PlayerData.source or player.source, melding, 'success', 15000)
    end,
    
}
