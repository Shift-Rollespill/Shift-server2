-----------------For support, scripts, and more----------------
--------------- https://discord.gg/wasabiscripts  -------------
---------------------------------------------------------------
Config.DiscordWebhook = ''

--[[
    These events can be used to integrate other scripts etc.
--]]
RegisterNetEvent('wasabi_vangelicorobbery:onRobberyStarted', function(playerId)
    -- Code here
end)

RegisterNetEvent('wasabi_vangelicorobbery:onRobberyEnded', function(success, reason)
    -- Code here
end)

RegisterNetEvent('wasabi_vangelicorobbery:onLootTaken', function(playerId, type, loot)
    -- Code here
end)

RegisterNetEvent('wasabi_vangelicorobbery:onDoorOpened', function(playerId, door)
    -- Code here
end)

RegisterNetEvent('wasabi_vangelicorobbery:onLaserZoneDeactivated', function(playerId, laserZone)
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


function NotifyCops(jobs, msg, coords)
    local players = GetPlayers()

    for i = 1, #players do
        local src = tonumber(players[i])
        local hasJob, _grade = wsb.hasGroup(src, jobs)
        if hasJob then
            ---@diagnostic disable-next-line: param-type-mismatch
            TriggerClientEvent('wasabi_vangelicorobbery:notifyCops', src, coords, msg)
        end
    end
end