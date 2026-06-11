Dispatch = {}

function Dispatch.Send(coords, radius, washerType)
    if not Config.Dispatch.enabled or GetResourceState('ps-dispatch') ~= 'started' then
        return false
    end

    local dispatchData = {
        message = Config.Dispatch.message,
        codeName = Config.Dispatch.codeName,
        code = Config.Dispatch.code,
        icon = 'fas fa-money-bill-wave',
        priority = 2,
        coords = coords,
        street = nil,
        information = Config.Dispatch.description .. ' (' .. tostring(washerType) .. ')',
        informationLabel = 'Tips',
        alertTime = Config.Dispatch.alertTime,
        alert = {
            radius = radius or 0,
            recipientList = Config.Dispatch.jobs,
            sprite = Config.Dispatch.sprite,
            color = Config.Dispatch.color,
            scale = Config.Dispatch.scale,
            length = Config.Dispatch.length,
            sound = Config.Dispatch.sound or false,
            sound2 = nil,
            offset = true,
            flash = Config.Dispatch.flash or false,
        },
        jobs = Config.Dispatch.jobs,
    }

    TriggerEvent('ps-dispatch:server:notify', dispatchData)
    return true
end
