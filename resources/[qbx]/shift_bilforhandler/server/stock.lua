local stockCache = {} -- stockCache[dealer][model] = count

local function loadStock()
    local rows = MySQL.query.await('SELECT dealer, model, stock FROM shift_bilforhandler_stock', {})
    for _, row in ipairs(rows or {}) do
        stockCache[row.dealer] = stockCache[row.dealer] or {}
        stockCache[row.dealer][row.model] = row.stock
    end
end

CreateThread(loadStock)

---@param dealer string
---@param model string
---@return integer
local function getStock(dealer, model)
    local dealerStock = stockCache[dealer]
    if not dealerStock or dealerStock[model] == nil then
        -- Ingen rad enda betyr aldri restocket/solgt av -> start med default lagerbeholdning
        -- fremfor 0, så katalogen ikke starter tom for alle ~200 modellene.
        return Config.defaultStock
    end
    return dealerStock[model]
end

---@param dealer string
---@return table<string, integer>
local function getDealerStock(dealer)
    return stockCache[dealer] or {}
end

---@param dealer string
---@param model string
---@param delta integer
---@return integer newStock
local function addStock(dealer, model, delta)
    local current = getStock(dealer, model)
    stockCache[dealer] = stockCache[dealer] or {}
    local newStock = math.max(0, current + delta)
    stockCache[dealer][model] = newStock

    MySQL.insert(
        'INSERT INTO shift_bilforhandler_stock (dealer, model, stock) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE stock = ?',
        { dealer, model, newStock, newStock }
    )

    return newStock
end

---@param dealer string
---@return boolean
local function dealerUsesStock(dealer)
    local dealerConfig = Config.Dealerships[dealer]
    if not dealerConfig then return false end
    local useStock = dealerConfig.useStock
    if useStock == nil then useStock = Config.useStock end
    return useStock and true or false
end

---@param dealer string
---@param model string
---@return boolean
local function tryConsumeStock(dealer, model)
    if not dealerUsesStock(dealer) then return true end

    local current = getStock(dealer, model)
    if current <= 0 then return false end

    addStock(dealer, model, -1)
    return true
end

---Reverserer én tryConsumeStock() etter en feilet handling (f.eks. betaling som feilet i etterkant).
---Gjør ingenting dersom forhandleren ikke bruker lager, siden tryConsumeStock da aldri trakk fra.
---@param dealer string
---@param model string
local function releaseStock(dealer, model)
    if not dealerUsesStock(dealer) then return end
    addStock(dealer, model, 1)
end

exports('GetStock', getStock)
exports('GetDealerStock', getDealerStock)
exports('AddStock', addStock)

Stock = {
    get = getStock,
    getAll = getDealerStock,
    add = addStock,
    tryConsume = tryConsumeStock,
    release = releaseStock,
}
