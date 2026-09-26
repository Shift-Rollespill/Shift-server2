Utils = {}

---@param vehicleCfg table
---@param dealer string
---@return boolean
function Utils.VehicleBelongsToDealer(vehicleCfg, dealer)
    if not vehicleCfg or not vehicleCfg.shop then return false end
    if type(vehicleCfg.shop) == 'string' then
        return vehicleCfg.shop == dealer
    end
    for _, shopId in ipairs(vehicleCfg.shop) do
        if shopId == dealer then return true end
    end
    return false
end

---@param dealer string
---@return table[] list of { model, name, brand, price, category, class, seats }
function Utils.GetDealerVehicles(dealer)
    local list = {}
    for model, vehicleCfg in pairs(Config.vehicles) do
        if Utils.VehicleBelongsToDealer(vehicleCfg, dealer) then
            list[#list + 1] = {
                model = model,
                name = (vehicleCfg.name and vehicleCfg.name ~= '') and vehicleCfg.name or model,
                brand = vehicleCfg.brand,
                price = vehicleCfg.price,
                category = vehicleCfg.category,
                class = vehicleCfg.class,
                seats = vehicleCfg.seats,
            }
        end
    end
    table.sort(list, function(a, b) return a.price < b.price end)
    return list
end

---@param dealer string
---@param model string
---@return table?
function Utils.GetDealerVehicle(dealer, model)
    local vehicleCfg = Config.vehicles[model]
    if not vehicleCfg or not Utils.VehicleBelongsToDealer(vehicleCfg, dealer) then return nil end
    return vehicleCfg
end
