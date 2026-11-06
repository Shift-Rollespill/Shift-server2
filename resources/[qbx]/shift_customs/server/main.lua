lib.versionCheck('Qbox-project/qbx_customs')
local sharedConfig = require 'config.shared'

---@return number?
local function getModPrice(mod, level)
    local entry = sharedConfig.prices[mod]
    if entry == nil then return nil end
    if mod == 'cosmetic' or mod == 'colors' or mod == 18 then
        return type(entry) == 'number' and entry or nil
    end
    if type(entry) ~= 'table' then return nil end
    local price = entry[level]
    return type(price) == 'number' and price or nil
end

---@param source number
---@param amount number
---@return boolean
local function removeMoney(source, amount)
    local player = exports.qbx_core:GetPlayer(source)
    if not player or type(amount) ~= 'number' or amount < 0 then return false end
    local cashBalance = player.Functions.GetMoney('cash')
    local bankBalance = player.Functions.GetMoney('bank')

    if cashBalance >= amount then
        player.Functions.RemoveMoney('cash', amount, locale('general.payReason'))
        return true
    elseif bankBalance >= amount then
        player.Functions.RemoveMoney('bank', amount, locale('general.payReason'))
        exports.qbx_core:Notify(source, locale('notifications.success.paid', amount), 'success')
        return true
    end

    return false
end

-- Won't charge money for mods if the player's job is in the list
lib.callback.register('qbx_customs:server:pay', function(source, mod, level)
    local zone = lib.callback.await('qbx_customs:client:zone', source)

    for i, v in ipairs(sharedConfig.zones) do
        if i == zone and v.freeMods then
            local playerJob = exports.qbx_core:GetPlayer(source)?.PlayerData?.job?.name
            for _, job in ipairs(v.freeMods) do
                if playerJob == job then
                    return true
                end
            end
        end
    end

    local price = getModPrice(mod, level)
    if not price then return false end
    return removeMoney(source, price)
end)

-- Won't charge money for repairs if the player's job is in the list
lib.callback.register('qbx_customs:server:repair', function(source, bodyHealth)
    local zone = lib.callback.await('qbx_customs:client:zone', source)

    for i, v in ipairs(sharedConfig.zones) do
        if i == zone and v.freeRepair then
            local playerJob = exports.qbx_core:GetPlayer(source)?.PlayerData?.job?.name
            for _, job in ipairs(v.freeRepair) do
                if playerJob == job then
                    return true
                end
            end
        end
    end

    local price = math.ceil(math.max(0, math.min(1000, 1000 - (tonumber(bodyHealth) or 0))))
    return removeMoney(source, price)
end)

local function IsVehicleOwned(plate)
    local result = MySQL.scalar.await('SELECT 1 from player_vehicles WHERE plate = ?', {plate})
    if result then
        return true
    else
        return false
    end
end

--Copied from qb-mechanicjob
RegisterNetEvent('qbx_customs:server:saveVehicleProps', function()
    local src = source --[[@as number]]
    local vehicleProps = lib.callback.await('qbx_customs:client:vehicleProps', src)
    -- Klienten leverer propsene selv: kreve at platen er platen på bilen spilleren faktisk sitter i,
    -- ellers kunne en modifisert klient skrevet mods over en vilkårlig eid bil.
    if type(vehicleProps) ~= 'table' or type(vehicleProps.plate) ~= 'string' then return end
    local vehicle = GetVehiclePedIsIn(GetPlayerPed(src), false)
    if vehicle == 0 then return end
    local actual = (GetVehicleNumberPlateText(vehicle) or ''):match('^%s*(.-)%s*$')
    if actual == '' or actual:upper() ~= vehicleProps.plate:match('^%s*(.-)%s*$'):upper() then return end
    if IsVehicleOwned(vehicleProps.plate) then
        MySQL.update.await('UPDATE player_vehicles SET mods = ? WHERE plate = ?', {json.encode(vehicleProps), vehicleProps.plate})
    end
end)
