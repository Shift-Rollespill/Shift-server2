if cfg.minigame ~= 'qb-minigames' then return end

minigames = {}
minigames['placement_start'] = function()
    local results = exports['qb-minigames']:KeyMinigame(10)

    return not result.quit and result.faults < 3 or false
end

-- -- remove from comment lines to activate

-- minigames[cfg.items.c4] = function()
--     local results = exports['qb-minigames']:KeyMinigame(10)

--     return not result.quit and result.faults < 3 or false
-- end

-- minigames[cfg.items.hackdevice] = function()
--     local results = exports['qb-minigames']:KeyMinigame(10)

--     return not result.quit and result.faults < 3 or false
-- end

-- minigames[cfg.items.gastank] = function()
--     local results = exports['qb-minigames']:KeyMinigame(10)

--     return not result.quit and result.faults < 3 or false
-- end
