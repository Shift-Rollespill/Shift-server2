if cfg.minigame ~= 'rm_minigames' then return end

minigames = {}
minigames['placement_start'] = function()
    return exports['rm_minigames']:quickTimeEvent('normal')
end

-- -- remove from comment lines to activate

-- minigames[cfg.items.c4] = function()
--     return exports['rm_minigames']:quickTimeEvent('normal')
-- end

-- minigames[cfg.items.hackdevice] = function()
--     return exports['rm_minigames']:quickTimeEvent('normal')
-- end

-- minigames[cfg.items.gastank] = function()
--     return exports['rm_minigames']:quickTimeEvent('normal')
-- end
