-----------------For support, scripts, and more----------------
--------------- https://discord.gg/wasabiscripts  -------------
---------------------------------------------------------------

Config = {}
Config.Robberies = {}

Config.CheckForUpdates = true -- Check for updates (Recommended, if you want to be notified when a new version is released)

Config.ImgDirectory = 'ox_inventory/web/images/'

-- Locale Options are
-- 'en' (English)
-- 'fr' (French)
-- 'cn' (Chinese Simplified)
-- 'tw' (Chinese Traditional)
-- 'de' (German)
-- 'it' (Italian)
-- 'jp' (Japanese)
-- 'ko' (Korean)
-- 'pl' (Polish)
-- 'pt' (Portuguese)
-- 'es' (Spanish)
-- 'hi' (Hindi)
-- 'nl' (Dutch)
-- 'da' (Danish)
-- 'cs' (Czech)
-- If you would like us to add a language, join our discord and create a ticket!
-- All locale strings can be found in /config/locales/
Config.Locale = 'en'


Config.Cooldown = 60 * 60 * 1 -- Cooldown in seconds
Config.GlobalCooldown = true  -- If true, the cooldown will be global & only 1 fleeca can be robbed at a time, if false, cooldown is per fleeca
Config.AlwaysLocked = false   -- If true, the doors will be locked all the time, otherwise only when the robbery started
Config.ThermiteTime = 5000    -- Time in ms to burn the door after all animations are done
Config.C4Time = 5000          -- Time in ms to detonate the C4 after placement animations are done

Config.MinimumCops = {        -- Minimum amount of cops required to start the robbery
    jobs = { 'police', },
    amount = 0,
}

Config.End = {
    death = { -- End robbery if player dies
        enabled = true
    },
    distance = {       -- End robbery if player goes out of distance
        enabled = true,
        radius = 150.0 -- Out of distance radius
    },
    timer = {          -- End robbery if timer runs out
        enabled = false,
        seconds = 600,
        show = true, -- Show timer to the robber
    }
}

Config.Selling = {
    enabled = true,
    coords = vector3(147.7744, -2201.8948, 3.6880),
    npcModel = 'u_m_m_aldinapoli',
    heading = 86.5151,
    moneyType = 'bank',
    items = {                                              -- Items that can be sold
        ['diamond'] = { label = 'Diamond', price = 5000 }, -- Price is per 1
        ['gold_bar'] = { label = 'Gold Bar', price = 2500 },
    }
}

Config.CopsNotifications = {
    jobs = { 'police', },
    onRobbertyStart = {
        title = 'Active Robbery',
        desc = 'Fleeca Bank is being robbed! Hurry!',
    },
}

--[[
    ONLY CHANGE THIS PART IF YOU HAVE RENAMED SCRIPTS SUCH AS FRAMEWORK, TARGET, INVENTORY ETC
    RENAME THE SCRIPT NAME TO THE NEW NAME
--]]
---@type table Only change these if you have changed the name of a resource
Resources = {
    OXTarget = { name = 'ox_target', export = 'all' },
    QBTarget = { name = 'qb-target', export = 'all' },
    MKALasers = { name = 'mka-lasers', export = false },
}

--[[
    Only change this, if you have changed the name of a map you're using.
    The name must be the same as the name of the map in the [resources].
    Inserting a different name will break the script.

    Key of MapNames MUST be the same of the Config.Robberies.KEYHERE in order to detect.
    Do NOT change the value of the key, only the value of the map.
--]]
MapNames = {
    -- FM = 'cfx-fm-fleeca-banks-v2',
    GABZ = 'cfx-gabz-fleeca',
    -- K4MB1 = 'k4mb1-fleecas',
    -- TSTUDIO = 'tstudio_fleeca'
}

IgnoreScriptFoundLogs = false
