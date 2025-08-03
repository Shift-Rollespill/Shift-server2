if cfg.minigame ~= 'ps-ui' then return end

minigames = {}
minigames['placement_start'] = function()
    local p = promise:new()

    exports['ps-ui']:Circle('normal', function(success)
        p:resolve(success)
    end)

    return Citizen.Await(p)
end

-- -- remove from comment lines to activate

-- minigames[cfg.items.c4] = function()
--     local p = promise:new()

--     exports['ps-ui']:Circle('normal', function(success)
--         p:resolve(success)
--     end)

--     return Citizen.Await(p)
-- end

-- minigames[cfg.items.hackdevice] = function()
--     local p = promise:new()

--     exports['ps-ui']:Circle('normal', function(success)
--         p:resolve(success)
--     end)

--     return Citizen.Await(p)
-- end

-- minigames[cfg.items.gastank] = function()
--     local p = promise:new()

--     exports['ps-ui']:Circle('normal', function(success)
--         p:resolve(success)
--     end)

--     return Citizen.Await(p)
-- end
