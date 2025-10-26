webhooks = {
    vehicleImported = 'https://discord.com/api/webhooks/1429910172867760249/Hfb0n_xsxT5EsexAfVHHJnC1U-OyET7-kHkbTRIqSBXhAD65dA-LKMWrnD3n2sgTqgiZ',
    vehicleBought = 'https://discord.com/api/webhooks/1429910266040156201/KrxzxYC_ez0TlGcWcAnaegRLvlI70gK2CrDfWq4oy24IL9BDdfJ2L9Tz4ItTqGs4501w',
    adminCommand = 'https://discord.com/api/webhooks/1429910224944369664/U3-Knn_ZaoZONdIGdzjbt176PTHQIvegZh2DKgZXNDn3PiaqNJm_KNOGj96o1YKQP9LC'
}

addAccountMoney = function(account, amount)
    local src = source
    if Config.banking == 'shift_banking' then
        local acc = exports['shift_banking']:GetSocietyAccount(account)
        if not acc then
            local created = exports['shift_banking']:CreateBusinessAccount(account, 0, account, "#00A8FF")
            if not created or not created.success then
                print(('[shift_banking] Klarte ikke å opprette konto for %s'):format(account))
                return
            end
        end

        exports['shift_banking']:AddSocietyMoney(account, amount)
    end
end


removeAccountMoney = function(account, amount)
    local src = source
    if Config.banking == 'shift_banking' then
        local acc = exports['shift_banking']:GetSocietyAccount(account)
        if not acc then
            print(('[shift_banking] Ingen konto funnet for %s - prøver å opprette...'):format(account))
            local created = exports['shift_banking']:CreateBusinessAccount(account, 0, account, "#00A8FF")
            if not created or not created.success then
                print(('[shift_banking] Feil: kunne ikke opprette konto for %s'):format(account))
                return
            end
        end

        exports['shift_banking']:RemoveSocietyMoney(account, amount)
    end
end


-- ✅ Hent saldo fra konto
---@param account string
---@return number
getAccountMoney = function(account)
    local value = 0

    if Config.banking == 'shift_banking' then
        local acc = exports['shift_banking']:GetSocietyAccount(account)
        if acc and acc.balance then
            value = acc.balance
        else
            -- Konto finnes ikke, prøv å opprette
            local created = exports['shift_banking']:CreateBusinessAccount(account, 0, account, "#00A8FF")
            if created and created.account then
                value = created.account.balance or 0
            else
                print(('[shift_banking] Konto %s finnes ikke og kunne ikke opprettes.'):format(account))
            end
        end

    elseif Config.banking == 'Renewed-Banking' then
        value = exports['Renewed-Banking']:getAccountMoney(account) or 0

    elseif Config.banking == 'esx_addonaccount' then
        local p = promise.new()
        TriggerEvent('esx_addonaccount:getSharedAccount', 'society_'..account, function(acc)
            p:resolve((acc and acc.money) or 0)
        end)
        value = Citizen.Await(p)

    elseif Config.banking == 'qb-management' then
        value = exports[Config.banking]:GetMoney(account) or 0

    else
        value = exports[Config.banking]:GetAccountBalance(account) or 0
    end

    return value or 0
end


-- ✅ Logger til Discord
---@param webhook string
---@param title string
---@param message string
---@param image string
createLog = function(webhook, title, message, image)
    PerformHttpRequest(webhook, function(err, text, headers) end, 'POST', json.encode({
        embeds = {
            {
                title = title,
                author = {
                    name = "MT Scripts - Dealerships",
                    icon_url = 'https://cdn.discordapp.com/attachments/1014907105733517442/1141400655450361916/Logo_PNG_8K.png',
                    url = 'https://mt-scripts.tebex.io/',
                },
                color = 3447003,
                description = message,
                image = { url = image or '' },
                footer = { text = 'mt-scripts.tebex.io' },
            }
        }
    }), { ['Content-Type'] = 'application/json' })
end


-- ✅ Legg kjøretøy til spillerens garasje
---@param PlayerData table
---@param model string
---@param mods table
---@param plate string
---@param dealership table
addVehicleToGarage = function(PlayerData, model, mods, plate, dealership)
    local src = source
    if Config.framework == 'qb' or Config.framework == 'qbx' then
        MySQL.insert('INSERT INTO `player_vehicles` (license, citizenid, vehicle, hash, mods, plate) VALUES (?, ?, ?, ?, ?, ?)', { PlayerData.license, PlayerData.citizenid, model, GetHashKey(model), json.encode(mods), plate })

        if Config.mInsurance.enable then
            local info = {}
            info.name = PlayerData.charinfo.firstname .. " " .. PlayerData.charinfo.lastname
            info.plate = plate
            info.model = model

            if Config.mInsurance.inventory == "qb" then
                local Player = Config.core.Functions.GetPlayer(src)
                Player.Functions.AddItem('car_registration', 1, false, info)
            elseif Config.mInsurance.inventory == "ox" then
                local metadata = { description = 'Name: '..PlayerData.charinfo.firstname .. " " .. PlayerData.charinfo.lastname..'   \nPlate: '..plate..'   \nModel: '..model }
                exports.ox_inventory:AddItem(src, 'car_registration', 1, metadata)
            end
        end

    elseif Config.framework == 'esx' then
        MySQL.insert('INSERT INTO `owned_vehicles` (owner, plate, vehicle) VALUES (?, ?, ?)', { PlayerData.identifier, plate, json.encode({model = joaat(model), plate = plate}) })

        if Config.mInsurance.enable then
            local metadata = { description = 'Name: '..PlayerData.charinfo.firstname .. " " .. PlayerData.charinfo.lastname..'   \nPlate: '..plate..'   \nModel: '..model }
            exports.ox_inventory:AddItem(src, 'car_registration', 1, metadata)
        end
    end
end
