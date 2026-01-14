-----------------For support, scripts, and more----------------
--------------- https://discord.gg/wasabiscripts  -------------
---------------------------------------------------------------
if not wsb then return Error(_L('no_wsb', GetCurrentResourceName())) end

--[[
    These events can be used to integrate other scripts etc.
--]]
RegisterNetEvent('wasabi_pacificrobbery:onRobberyStarted', function(playerId)
    -- Code here
end)

RegisterNetEvent('wasabi_pacificrobbery:onRobberyEnded', function(success, reason)
    -- Code here
end)

RegisterNetEvent('wasabi_pacificrobbery:onLootTaken', function(playerId, type, loot)
    -- Code here
end)

RegisterNetEvent('wasabi_pacificrobbery:onDoorOpened', function(playerId, door)
    -- Code here
end)

RegisterNetEvent('wasabi_pacificrobbery:onLaserZoneDeactivated', function(playerId, laserZone)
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
            TriggerClientEvent('wasabi_pacificrobbery:notifyCops', src, coords, msg)
        end
    end
end
