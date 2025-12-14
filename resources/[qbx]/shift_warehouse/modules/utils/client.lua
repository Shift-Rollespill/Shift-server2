local utils = {}

--- @param message string
--- @param type string
function utils.notify(message, type)
    lib.notify({ 
        description = message, 
        type = type 
    })
end

function utils.thermiteMinigame()
    local success = exports['tgg-minigames']:Echo({
    numberOfStages = 3,           -- Total stages to complete
    gridSize = 8,                 -- Grid size
    timePerStage = 12,            -- Time per stage in seconds
    colorRanges = {
        red = { min = 2, max = 5 },    -- Minimum and maximum number of red boxes
        green = { min = 2, max = 5 },  -- Minimum and maximum number of green boxes
        blue = { min = 2, max = 5 },   -- Minimum and maximum number of blue boxes
        yellow = { min = 2, max = 5 }, -- Minimum and maximum number of yellow boxes
    },
})
    return success
end

function utils.laptopMinigame()
    local success = exports['tgg-minigames']:CutIt({
    numberOfStages = 3,           -- Total stages to complete
    numberOfCables = 10,          -- Total cables
    cablesToCut = 3,              -- Cables to cut per stage
    cablesToCutVariation = 1,     -- Variation in the number of cables to cut (+/- X)
    revealAreaSize = 60,          -- Size of reveal area
    timePerStage = 45,            -- Time per stage in seconds
    maxRevealSpeed = 300,         -- Maximum reveal speed
})

    return success
end


return utils