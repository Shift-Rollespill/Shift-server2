QBX = {}

---@diagnostic disable-next-line: missing-fields
QBX.PlayerData = {}
QBX.Shared = require 'shared.main'
QBX.IsLoggedIn = false

---@return table<string, Vehicle>
---@overload fun(key: string): Vehicle
function GetVehiclesByName(key)
    local vehicles = QBX.Shared.Vehicles
    return vehicles[key] or vehicles
end

exports('GetVehiclesByName', GetVehiclesByName)

---@return table<number, Vehicle>
---@overload fun(key: number): Vehicle
function GetVehiclesByHash(key)
    local vehicles = QBX.Shared.VehicleHashes
    return vehicles[key] or vehicles
end

exports('GetVehiclesByHash', GetVehiclesByHash)

---@return table<string, Vehicle[]>
function GetVehiclesByCategory()
    return qbx.table.mapBySubfield(QBX.Shared.Vehicles, 'category')
end

exports('GetVehiclesByCategory', GetVehiclesByCategory)

---@return table<number, Weapon>
---@overload fun(key: number): Weapon
function GetWeapons(key)
    local weapons = QBX.Shared.Weapons
    return weapons[key] or weapons
end

exports('GetWeapons', GetWeapons)

---@deprecated
---@return table<string, vector4>
function GetLocations()
    return QBX.Shared.Locations
end

---@diagnostic disable-next-line: deprecated
exports('GetLocations', GetLocations)

AddStateBagChangeHandler('isLoggedIn', ('player:%s'):format(cache.serverId), function(_, _, value)
    QBX.IsLoggedIn = value
end)

lib.callback.register('qbx_core:client:setHealth', function(health)
    SetEntityHealth(cache.ped, health)
end)

local mapText = require 'config.client'.pauseMapText
if mapText == '' or type(mapText) ~= 'string' then mapText = 'FiveM' end
AddTextEntry('FE_THDR_GTAO', mapText)

CreateThread(function()
    local pending = {}

    for _, v in pairs(GetVehiclesByName()) do
        if v.model and v.name then
            pending[#pending + 1] = v
        end
    end

    -- Addon vehicle packs (everything under [biler]) are `ensure`d after
    -- qbx_core in server.cfg, so on this very first tick most of them
    -- haven't registered their vehicles.meta with the game yet --
    -- GetDisplayNameFromVehicleModel reports CARNOTFOUND for all of them
    -- even though the model is fine, just not loaded yet. Retry with a
    -- delay instead of judging on the first attempt, and only warn about
    -- whatever's still unresolved once the server has clearly finished
    -- starting everything.
    for _ = 1, 10 do
        if #pending == 0 then break end

        local stillPending = {}

        for i = 1, #pending do
            local v = pending[i]
            local gameName = GetDisplayNameFromVehicleModel(v.model)

            if gameName and gameName ~= 'CARNOTFOUND' then
                AddTextEntryByHash(joaat(gameName), v.name)
            else
                stillPending[#stillPending + 1] = v
            end
        end

        pending = stillPending

        if #pending > 0 then Wait(5000) end
    end

    for i = 1, #pending do
        lib.print.warn(('Could not find gameName value in vehicles.meta for vehicle model %s'):format(pending[i].model))
    end
end)

lib.callback.register('qbx_core:client:getVehicleClasses', function()
    local models = GetAllVehicleModels()
    local classes = {}
    for i = 1, #models do
        local model = models[i]
        local class = GetVehicleClassFromName(model)
        classes[joaat(model)] = class
    end
    return classes
end)
