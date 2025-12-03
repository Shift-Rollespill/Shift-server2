--- Utility functions for tgg-markets resource

-- ============================= --
--- Rate Limit Configuration ---
-- ============================= --
local rateLimitConfig = {
    MaxSymbolsPerType = 20, -- Maximum 20 crypto + 20 stocks
    RequestDelay = 200,     -- 200ms delay between API calls
    SafetyThreshold = 50    -- Warn if projected calls/min exceeds this value
}

if not IsDuplicityVersion() then
    local lastInteraction = 0

    --- Checks if enough time has passed since the last interaction to allow a new one.
    --- Prevents rapid-fire interactions.
    --- @return boolean True if interaction is allowed, false otherwise.
    function CanInteract()
        if lastInteraction + 500 > GetGameTimer() then
            return false
        end

        lastInteraction = GetGameTimer()
        return true
    end
end

Config.ExtendedDebugPrint = true -- Include file and line numbers in debug prints

--- Prints debug messages to the console with optional file and line number information.
--- @param ... any Variable number of arguments to print.
function debugPrint(...)
    if not Config?.DebugPrint then
        return
    end

    local args = { ... }
    local appendStr = ''
    for _, v in ipairs(args) do
        appendStr = appendStr .. ' ' .. tostring(v or 'nil')
    end

    -- If the first argument is a table, print it as a table.
    if type(args[1]) == "table" then
        debugTable(args[1])
        return
    end

    -- Only get file and line info if extended debug is enabled
    if Config.ExtendedDebugPrint then
        local info = debug.getinfo(2, "Sl")
        local fileName = "unknown"

        if info and info.source then
            fileName = info.source:match("@?([^/\\]-)$") or "unknown"
            fileName = fileName:gsub(".lua", "")
        end

        local lineNumber = info.currentline or 0
        local finalMsg = string.format("^2[%s:%d]^0%s", fileName, lineNumber, appendStr)
        print(finalMsg)
    else
        -- Simple debug print without file and line info
        print(appendStr)
    end
end

--- Prints a table in JSON-like format to the console.
--- @param tbl table The table to print.
function debugTable(tbl)
    if not Config.DebugPrint then
        return
    end

    if type(tbl) ~= "table" then
        debugPrint("Invalid input. Expected a table.")
        return
    end

    local function printTableHelper(tbl, indent)
        indent = indent or 0
        local indentStr = string.rep("  ", indent)

        for key, value in pairs(tbl) do
            if type(value) == "table" then
                print(indentStr .. key .. " = {")
                printTableHelper(value, indent + 1)
                print(indentStr .. "}")
            else
                print(indentStr .. key .. " = " .. tostring(value))
            end
        end
    end

    printTableHelper(tbl)
end

--- Converts an integer value to a boolean.
--- @param value number The integer value to convert (1 = true, anything else = false).
--- @return boolean The boolean representation of the integer.
function IntToBool(value)
    return value == 1
end

--- Trims a string to a maximum length, appending "..." if truncated.
--- @param s string The string to trim.
--- @param maxLength number The maximum length of the string.
--- @return string The trimmed string.
function trimString(s, maxLength)
    if #s > maxLength then
        return s:sub(1, maxLength) .. "..."
    else
        return s
    end
end

-- ============================= --
--- Market Price Helper Functions ---
-- ============================= --

--- Get list of enabled symbols for tracking
---@param type string 'crypto' or 'stocks'
---@return table symbols Array of enabled symbol strings
function GetEnabledSymbols(type)
    local symbols = {}
    local config = type == 'crypto' and Config.Crypto.Currencies or Config.Stocks.Symbols
    for symbol, data in pairs(config) do
        if data.enabled then
            symbols[#symbols + 1] = symbol
        end
    end
    return symbols
end

--- Count enabled symbols
---@param type string 'crypto' or 'stocks'
---@return number count Number of enabled symbols
function CountEnabledSymbols(type)
    return #GetEnabledSymbols(type)
end

--- Validate rate limit configuration
---@return boolean success True if configuration is valid
---@return string? errorMessage Error message if validation fails
function ValidateRateLimitConfig()
    local cryptoCount = CountEnabledSymbols('crypto')
    local stocksCount = CountEnabledSymbols('stocks')

    -- Check max symbols per type
    if cryptoCount > rateLimitConfig.MaxSymbolsPerType then
        return false, string.format('Too many enabled cryptocurrencies: %d (max: %d)',
            cryptoCount, rateLimitConfig.MaxSymbolsPerType)
    end

    if stocksCount > rateLimitConfig.MaxSymbolsPerType then
        return false, string.format('Too many enabled stocks: %d (max: %d)',
            stocksCount, rateLimitConfig.MaxSymbolsPerType)
    end

    -- Calculate projected calls per minute
    local totalSymbols = cryptoCount + stocksCount
    local updateIntervalMin = Config.Cache.CryptoTTL / 60000 -- Convert ms to minutes
    local projectedCallsPerMin = totalSymbols / updateIntervalMin

    if projectedCallsPerMin > rateLimitConfig.SafetyThreshold then
        return false, string.format('Projected API calls/min (%.1f) exceeds safety threshold (%d)',
            projectedCallsPerMin, rateLimitConfig.SafetyThreshold)
    end

    return true, nil
end
