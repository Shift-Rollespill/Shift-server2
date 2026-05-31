local bridge = {}

function bridge.notify(src, info)
    if type(src) == 'table' then
        info = src
        src = source
    end

    if not src or not info then return end

    TriggerClientEvent('ox_lib:notify', src, info)
end

function bridge.hasJobs(src, groups)
    if not groups then return end

    local player = exports.qbx_core:GetPlayer(src)
    local job = player and player.PlayerData and player.PlayerData.job
    local jobName = job and job.name

    for i = 1, #groups do
        if jobName == groups[i] then
            return true
        end
    end
end

return bridge
