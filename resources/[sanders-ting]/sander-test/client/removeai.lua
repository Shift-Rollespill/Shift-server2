local function disableDispatch()
    for i = 1, 12 do
        EnableDispatchService(i, false)
    end
end

local function enforceWantedLevel()
    local playerId = PlayerId()
    local wantedLevel = GetPlayerWantedLevel(playerId)

    if wantedLevel ~= 0 then
        ClearPlayerWantedLevel(playerId)
        SetPlayerWantedLevelNow(playerId, false)
        SetPlayerWantedLevelNoDrop(playerId, 0, false)
        return true
    end

    return false
end

local function initialise()
    disableDispatch()
    SetMaxWantedLevel(0)
    enforceWantedLevel()
end

AddEventHandler('onResourceStart', function(resource)
    if resource == GetCurrentResourceName() then
        initialise()
    end
end)

CreateThread(function()
    initialise()

    while true do
        local wantedWasCleared = enforceWantedLevel()

        if wantedWasCleared then
            Wait(1000)
        else
            Wait(5000)
        end
    end
end)
