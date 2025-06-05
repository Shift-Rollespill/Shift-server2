Config = {}

Config.Debug = false
Config.RequireItems = false -- Enable the items requirements and usage
Config.KitchenSpecificJobs = true -- Enable kitchen specific job requirements (if you dont have kitchen specific jobs you can disable this to improve performance)
Config.CheckItems = true -- Check if items are available in your inventory (do not disable if you do not know what you are doing)
Config.FirePropagateToPlayers = false -- Fire will propagate to all players (also causing fire damage)

Config.Recovery = true -- When a player with a pickup in hand left the server, the server will try to retrieve the pickup and reposition it where it was taken, if that slot is not empty it will be cleared.

Config.RenderScaleforms = 20
Config.CookingAnimationSmoothness = 120 -- higher = smoother but more resource intensive (between 100 and 200 is a good balance, this is the steps of the animations)

-- Help us translate!
--  You can contribute by improving existing translations or adding translations for new languages
--  https://localazy.com/p/mxc
Config.Language = "en"

-- Uncomment only if you want to ovverride the default translations provided by localazy
Config.Translations = {
    --["error_no_space"] = "~r~You dont have enough space in your inventory",
    --["error_hamburger_layers"] = "~r~You can't add more layers to this hamburger",

    --["pizza_pizzabox_interactions"] = "~INPUT_PICKUP~ Slice the pizza\n~INPUT_JUMP~ Open/close the pizza box\n\n~INPUT_CELLPHONE_CANCEL~ Put away the pizza",
    --["pizza_pizza_station"] = "~y~ %d~w~/30 Toppings\n\n~INPUT_WEAPON_WHEEL_PREV~~INPUT_WEAPON_WHEEL_NEXT~ Rotate topping\n~INPUT_VEH_MELEE_LEFT~ Add selected topping\n~INPUT_MAP_POI~ Remove closest topping\n\n~INPUT_CELLPHONE_CANCEL~ Exit"
}

-- Used only if Config.RequireItems = true
Config.Containers = {
    label = "Container",
    maxWeight = 6000
}

Config.Expansions = {}

-- Internal items, not referencing any real inventory item
-- Duration is the cooking time in milliseconds 
-- (includes burning, so the actual cooking time [raw to cooked] is 73% of the duration)
Config.CookingItems = {
    ["Fries"] = {
        duration = 60000
    },
    ["BurgerMeat"] = {
        duration = 60000
    }
}

-- Global job checking
-- Leave empty to disable
Config.Jobs = {
    -- ["mechanic"] = 1, -- [job_name] = job_grade
    -- ["mechanic2"] = 1
    --
    -- OR
    -- 
    -- "mechanic", -- job_name
    -- "mechanic2"
}