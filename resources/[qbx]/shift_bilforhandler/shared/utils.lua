Utils = {}

local function categorySet(dealer)
    local cfg = Config.Dealerships[dealer]
    if not cfg then return {} end
    if not cfg._categorySet then
        local set = {}
        for _, id in ipairs(cfg.categories or {}) do set[id] = true end
        cfg._categorySet = set
    end
    return cfg._categorySet
end

---@return boolean
function Utils.Sells(dealer, model)
    local v = Config.vehicles[model]
    return v ~= nil and categorySet(dealer)[v.category] == true
end

function Utils.ImportPrice(price)
    return math.floor(price * Config.ImportPercent / 100)
end

function Utils.UsedPrice(price)
    return math.floor(price * Config.UsedPercent / 100)
end

function Utils.VehicleName(model)
    local v = Config.vehicles[model]
    return (v and v.name and v.name ~= '') and v.name or model
end

--- Katalogen til forhandleren, sortert på kategori og pris.
function Utils.Catalogue(dealer)
    local cfg = Config.Dealerships[dealer]
    if not cfg then return {} end
    if cfg._catalogue then return cfg._catalogue end
    local order = {}
    for i, id in ipairs(cfg.categories) do order[id] = i end
    local list = {}
    for model, v in pairs(Config.vehicles) do
        if order[v.category] then
            list[#list + 1] = {
                model = model,
                name = Utils.VehicleName(model),
                brand = v.brand,
                category = v.category,
                price = v.price,
                import = Utils.ImportPrice(v.price),
                class = v.class,
                seats = v.seats,
            }
        end
    end
    table.sort(list, function(a, b)
        if a.category ~= b.category then return order[a.category] < order[b.category] end
        if a.price ~= b.price then return a.price < b.price end
        return a.name < b.name
    end)
    cfg._catalogue = list
    return list
end

function Utils.Categories(dealer)
    local cfg = Config.Dealerships[dealer]
    local out = {}
    for _, id in ipairs(cfg and cfg.categories or {}) do
        out[#out + 1] = { id = id, label = Config.CategoryLabels[id] or id }
    end
    return out
end

--- Hvilken forhandler ligger nærmest (innenfor area)?
function Utils.DealerAt(coords)
    for key, cfg in pairs(Config.Dealerships) do
        if cfg.area and #(coords - cfg.area.coords) <= cfg.area.radius then return key, cfg end
    end
end

function Utils.Kr(amount)
    local s = tostring(math.floor(amount or 0))
    local out = s:reverse():gsub('(%d%d%d)', '%1 '):reverse()
    return (out:gsub('^ ', '')) .. ' kr'
end
