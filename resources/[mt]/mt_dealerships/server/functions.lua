webhooks = {
    vehicleImported = 'https://discord.com/api/webhooks/1429910172867760249/Hfb0n_xsxT5EsexAfVHHJnC1U-OyET7-kHkbTRIqSBXhAD65dA-LKMWrnD3n2sgTqgiZ',
    vehicleBought = 'https://discord.com/api/webhooks/1429910266040156201/KrxzxYC_ez0TlGcWcAnaegRLvlI70gK2CrDfWq4oy24IL9BDdfJ2L9Tz4ItTqGs4501w',
    adminCommand = 'https://discord.com/api/webhooks/1429910224944369664/U3-Knn_ZaoZONdIGdzjbt176PTHQIvegZh2DKgZXNDn3PiaqNJm_KNOGj96o1YKQP9LC'
}

local function getVehiclePrice(modelOrHash)
    if not modelOrHash or type(Config.vehicles) ~= 'table' then return false end

    if type(modelOrHash) == 'string' then
        local vehicle = Config.vehicles[modelOrHash:lower()]
        return vehicle and tonumber(vehicle.price) or false
    end

    for model, vehicle in pairs(Config.vehicles) do
        if joaat(model) == modelOrHash then
            return vehicle and tonumber(vehicle.price) or false
        end
    end

    return false
end

exports('GetVehiclePrice', getVehiclePrice)

---@param account string
---@param amount integer
addAccountMoney = function(account, amount)
    if type(account) ~= 'string' or account == '' then return false end

    if Config.banking == 'Renewed-Banking' then
        exports['Renewed-Banking']:addAccountMoney(account, amount)

    elseif Config.banking == 'esx_addonaccount' then
        TriggerEvent('esx_addonaccount:getSharedAccount', 'society_' .. account, function(acc)
            acc.addMoney(amount)
        end)

    elseif Config.banking == 'shift_banking' then
        -- account = society name (police, mechanic, etc.)
        exports['shift_banking']:AddSocietyMoney(account, amount)

    else
        exports[Config.banking]:AddMoney(account, amount)
    end
end


---@param account string
---@param amount integer
removeAccountMoney = function(account, amount)
    if type(account) ~= 'string' or account == '' then return false end

    if Config.banking == 'Renewed-Banking' then
        exports['Renewed-Banking']:removeAccountMoney(account, amount)

    elseif Config.banking == 'esx_addonaccount' then
        TriggerEvent('esx_addonaccount:getSharedAccount', 'society_' .. account, function(acc)
            acc.removeMoney(amount)
        end)

    elseif Config.banking == 'shift_banking' then
        -- account = society name (police, mechanic, etc.)
        exports['shift_banking']:RemoveSocietyMoney(account, amount)

    else
        exports[Config.banking]:RemoveMoney(account, amount)
    end
end


---@param account string
---@return number
getAccountMoney = function(account)
    if type(account) ~= 'string' or account == '' then return 0 end

    local value = 0

    if Config.banking == 'Renewed-Banking' then
        value = exports['Renewed-Banking']:getAccountMoney(account)

    elseif Config.banking == 'esx_addonaccount' then
        TriggerEvent('esx_addonaccount:getSharedAccount', 'society_' .. account, function(acc)
            value = acc.money or 0
        end)

    elseif Config.banking == 'shift_banking' then
        -- account = society name (police, mechanic, etc.)
        value = exports['shift_banking']:GetSocietyAccountMoney(account) or 0

    elseif Config.banking == 'qb-management' then
        value = exports[Config.banking]:GetMoney(account)

    else
        value = exports[Config.banking]:GetAccountBalance(account)
    end

    return value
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


-- ✅ Legg kjøretøy til spillerens garasje (QBX-kompatibel)
---@param PlayerData table
---@param model string
---@param mods table
---@param plate string
---@param dealership table
addVehicleToGarage = function(PlayerData, model, mods, plate, dealership)
    local src = source

    if Config.framework == 'qbx' then
        -- Opprett kjøretøy via QBX vehicle-systemet
        local vehicleId, err = exports.shift_vehicles:CreatePlayerVehicle({
            model = model,
            citizenid = PlayerData.citizenid,
            props = mods,
            plate = plate
        })

        if err then
            print('[mt_dealerships] Failed to create vehicle:', err)
            return
        end

        -- Forsikring / vognkort
        if Config.mInsurance.enable then
            local info = {
                name = PlayerData.charinfo.firstname .. " " .. PlayerData.charinfo.lastname,
                plate = plate,
                model = model
            }

            if Config.mInsurance.inventory == "qb" then
                local Player = exports.qbx_core:GetPlayer(src)
                Player.Functions.AddItem('car_registration', 1, false, info)

            elseif Config.mInsurance.inventory == "ox" then
                local metadata = {
                    description =
                        'Name: ' .. info.name ..
                        '\nPlate: ' .. plate ..
                        '\nModel: ' .. model
                }
                exports.ox_inventory:AddItem(src, 'car_registration', 1, metadata)
            end
        end

    elseif Config.framework == 'qb' then
        -- Legacy QB (om du fortsatt støtter det)
        MySQL.insert(
            'INSERT INTO `player_vehicles` (license, citizenid, vehicle, hash, mods, plate) VALUES (?, ?, ?, ?, ?, ?)',
            {
                PlayerData.license,
                PlayerData.citizenid,
                model,
                GetHashKey(model),
                json.encode(mods),
                plate
            }
        )

    elseif Config.framework == 'esx' then
        MySQL.insert(
            'INSERT INTO `owned_vehicles` (owner, plate, vehicle) VALUES (?, ?, ?)',
            {
                PlayerData.identifier,
                plate,
                json.encode({ model = joaat(model), plate = plate })
            }
        )

        if Config.mInsurance.enable then
            local metadata = {
                description =
                    'Name: ' .. PlayerData.charinfo.firstname .. " " .. PlayerData.charinfo.lastname ..
                    '\nPlate: ' .. plate ..
                    '\nModel: ' .. model
            }
            exports.ox_inventory:AddItem(src, 'car_registration', 1, metadata)
        end
    end
end

