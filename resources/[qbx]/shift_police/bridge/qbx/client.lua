local bridge = {}

function bridge.notify(info)
    lib.notify(info)
end

function bridge.hasGroup(groups)
    if not groups then return end

    local player = exports.qbx_core:GetPlayerData()
    local jobName = player and player.job and player.job.name

    for i = 1, #groups do
        if jobName == groups[i] then
            return true
        end
    end
end

function bridge.getPlayer()
    return exports.qbx_core:GetPlayerData()
end

function bridge.doesPlayerHaveJob(player, job)
    return player and player.job and player.job.name == job
end

return bridge
