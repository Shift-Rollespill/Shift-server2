--[[------------------------------------------------------
----       For Support - discord.gg/threeamigos       ----
---- Do not edit if you do not know what you"re doing ----
--]]------------------------------------------------------
local function loadConfig()
    local resource = GetCurrentResourceName()
    local file = LoadResourceFile(resource, "data/config.lua")
    if not file then return end

    local chunk, err = load(file, ("@@%s/data/config.lua"):format(resource), "t")
    if not chunk then
        print(("[TAM_BetterRadioAnims] Failed to load config: %s"):format(err))
        return
    end

    local ok, result = pcall(chunk)
    if not ok then
        print(("[TAM_BetterRadioAnims] Failed to execute config: %s"):format(result))
        return
    end

    return result
end

local config <const> = loadConfig()

if not config then return end

local function infoPrint(message)
    print(("[TAM_BetterRadioAnims] %s"):format(message))
end

local function hasResource(resource)
    local state = GetResourceState(resource)
    return state == "starting" or state == "started"
end

local scully = hasResource("scully_emotemenu")
local rpemotes = hasResource("rpemotes-reborn")
local rpradio = hasResource("rp-radio")

-- infoPrint("-----------------------------------------------")
-- if scully and not rpemotes then
--     infoPrint("Successfully loaded TAM_BetterRadioAnims")
--     infoPrint("Successfully loaded scully_emotemenu integration!")
-- elseif not scully and rpemotes then
--     infoPrint("Successfully loaded TAM_BetterRadioAnims")
--     infoPrint("Successfully loaded rpemotes-reborn integration!")
-- elseif scully and rpemotes then
--     infoPrint("Successfully loaded TAM_BetterRadioAnims")
--     infoPrint("Both scully_emotemenu and rpemotes-reborn are running. TAM will prioritize scully_emotemenu.")
-- else
--     infoPrint("Successfully loaded TAM_BetterRadioAnims")
--     infoPrint("No emote resource detected at startup. TAM will wait for scully_emotemenu or rpemotes-reborn to start.")
-- end

-- if rpradio then
--     infoPrint("rp-radio is NOT compatible with this resource and this resource will NOT work with it. Please remove it to use this resource.")
-- end

-- if config.debug then
--     infoPrint("Debug mode is enabled!")
-- end

-- infoPrint("Join our Discord for support: discord.gg/threeamigos")
-- infoPrint("Documentation: docs.threeamigos.shop")
-- infoPrint("-----------------------------------------------")
