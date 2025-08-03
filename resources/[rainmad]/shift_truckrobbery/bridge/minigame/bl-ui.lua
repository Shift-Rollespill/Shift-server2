if cfg.minigame ~= 'bl_ui' then return end

minigames = {}
minigames['placement_start'] = function()
    return exports['bl_ui']:CircleProgress(1, 50)
end

-- -- remove from comment lines to activate

-- minigames[cfg.items.c4] = function()
--     return exports['bl_ui']:CircleProgress(1, 50)
-- end

-- minigames[cfg.items.hackdevice] = function()
--     return exports['bl_ui']:CircleProgress(1, 50)
-- end

-- minigames[cfg.items.gastank] = function()
--     return exports['bl_ui']:CircleProgress(1, 50)
-- end
