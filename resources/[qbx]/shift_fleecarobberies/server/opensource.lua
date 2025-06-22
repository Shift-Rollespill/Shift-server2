-----------------For support, scripts, and more----------------
--------------- https://discord.gg/wasabiscripts  -------------
---------------------------------------------------------------
if not wsb then return Error(_L('no_wsb', GetCurrentResourceName())) end

Config.DiscordWebhook = ''

--[[
    These events can be used to integrate other scripts etc.
--]]
RegisterNetEvent('wasabi_fleecarobberies:onRobberyStarted', function(playerId)
    -- Code here
end)

RegisterNetEvent('wasabi_fleecarobberies:onRobberyEnded', function(success, reason)
    -- Code here
end)

RegisterNetEvent('wasabi_fleecarobberies:onLootTaken', function(playerId, type, loot)
    -- Code here
end)

RegisterNetEvent('wasabi_fleecarobberies:onDoorOpened', function(playerId, door)
    -- Code here
end)

RegisterNetEvent('wasabi_fleecarobberies:onLaserZoneDeactivated', function(playerId, laserZone)
    -- Code here
end)

function GetOnlineCopsAmount()
    local copJobs = Config.MinimumCops.jobs
    local total = 0

    local players = GetPlayers()

    for i = 1, #players do
        local src = tonumber(players[i])
        local hasJob, _grade = wsb.hasGroup(src, copJobs)
        if hasJob then
            total = total + 1
        end
    end

    return total
end

function NotifyCops(coords)
    local players = GetPlayers()
    local policeJobs = { 'police', 'sheriff' } -- legg til flere om nødvendig

    for i = 1, #players do
        local src = tonumber(players[i])
        local hasJob = wsb.hasGroup and wsb.hasGroup(src, policeJobs) -- tilpass hvis du bruker annet system

        if hasJob then
            TriggerClientEvent('wasabi_fleecarobberies:notifyCops', src, coords)
        end
    end
end

-- function NotifyCops(jobs, msg, desc, coords)
--     local players = GetPlayers()

--     for i = 1, #players do
--         local src = tonumber(players[i])
--         local hasJob, _grade = wsb.hasGroup(src, jobs)
--         if hasJob then
--             ---@diagnostic disable-next-line: param-type-mismatch
--             TriggerClientEvent('wasabi_fleecarobberies:notifyCops', src, coords, msg, desc)
--         end
--     end
-- end
