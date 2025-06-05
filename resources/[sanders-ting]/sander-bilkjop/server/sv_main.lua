local function generateNorwegianPlate()
    local letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    local plate = ""

    if math.random(1, 10) > 8 then
        local elbil_prefixes = { "EL", "EK", "EV", "EB", "EC", "ED" }
        plate = elbil_prefixes[math.random(1, #elbil_prefixes)]
    else
        for i = 1, 2 do
            local randomIndex = math.random(1, #letters)
            plate = plate .. letters:sub(randomIndex, randomIndex)
        end
    end

    plate = plate .. " " .. string.format("%05d", math.random(0, 99999))
    return plate
end

---@param vehicle table
---@param spawnCoords table
RegisterNetEvent("custom:attemptPurchase", function(vehicle, spawnCoords)
    local src = source
    local Player = exports.qbx_core:GetPlayer(src)
    if not Player then return end

    if not spawnCoords or not spawnCoords.x then
        local ped = GetPlayerPed(src)
        local pos = GetEntityCoords(ped)
        local heading = GetEntityHeading(ped)
        spawnCoords = { x = pos.x, y = pos.y, z = pos.z, w = heading }
    end

    local money = Player.PlayerData.money[Config.PaymentMethod] or 0
    if money < vehicle.price then
        TriggerClientEvent('ox_lib:notify', src, { type = "error", description = "Du har ikke nok penger! (" .. money .. " kr)" })
        return
    end

    if not Player.Functions.RemoveMoney(Config.PaymentMethod, vehicle.price) then
        TriggerClientEvent('ox_lib:notify', src, { type = "error", description = "Betalingsfeil!" })
        return
    end

    local plate = generateNorwegianPlate()

    exports.oxmysql:insert("INSERT INTO player_vehicles (citizenid, vehicle, plate) VALUES (?, ?, ?)", {
        Player.PlayerData.citizenid,
        vehicle.vehicle,
        plate
    }, function(id)
        if id then
            TriggerClientEvent('ox_lib:notify', src, {
                type = "success",
                description = ("Du kjøpte en %s med skilt %s for %s kr!"):format(vehicle.label, plate, vehicle.price)
            })

            -- Send til klient for spawning
            TriggerClientEvent("custom:spawnPurchasedVehicle", src, vehicle.vehicle, plate, spawnCoords)
        else
            TriggerClientEvent('ox_lib:notify', src, {
                type = "error",
                description = "Feil ved lagring av kjøretøy!"
            })
        end
    end)
end)
