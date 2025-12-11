-----------------For support, scripts, and more----------------
--------------- https://discord.gg/wasabiscripts  -------------
---------------------------------------------------------------

Config = {}
Config.Robberies = {}

Config.CheckForUpdates = false -- Check for updates (Recommended)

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

Config.Cooldown = 86400
Config.AlwaysLocked = true   -- If true, the doors will be locked all the time, otherwise only when the robbery started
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
    coords = vector3(-2282.8491, 255.0210, 183.6015),
    npcModel = 'u_m_m_aldinapoli',
    heading = 30.6874,
    moneyType = 'cash',
    items = {                                                 -- Items that can be sold
    ['ruby_diamond']   = { label = 'Rubin-diamant',      price = 15000 },
    ['rembrandt']      = { label = 'Rembrandt-maleri',   price = 22000 },
    ['van_gogh']       = { label = 'Van Gogh-maleri',    price = 15000 },
    ['diamond_necklace'] = { label = 'Diamanthalskjede', price = 4500 },
    ['diamond_watch']  = { label = 'Diamantklokke',      price = 3000 },
    ['silver_watch']   = { label = 'Sølvklokke',         price = 1500 },
    ['diamond_ring']   = { label = 'Diamantring',        price = 2500 },
    ['golden_ring']    = { label = 'Gullring',           price = 1800 },
    ['silver_ring']    = { label = 'Sølvring',           price = 1200 },
    
    }
}

Config.CopsNotifications = {
    jobs = { 'police', },
    onRobbertyStart = {
        title = 'Aktivt juvelran',
        desc = 'Juvel butiken i sentrum er under ran!',
    }
}

Config.Disable = {
    drillingCam = false,  -- Disable drilling animation cam
    paintingCam = false,  -- Disable painting animation cam
    smashingCam = true,  -- Disable smashing animation cam
    glassHeatCam = false, -- Disable glass heating animation cam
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
   -- K4MB1 = 'gigz_jewel',
    FMMAP = 'cfx-fm-jewelry',
    MXC = 'cfx-mxc-jewelry',
}

IgnoreScriptFoundLogs = true
