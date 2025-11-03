
Citizen.CreateThread(function()
    for i = 1, 12 do
        EnableDispatchService(i, false)
    end


    local idleDelay = 5000

    while true do
        local playerId = PlayerId()
        local wantedLevel = GetPlayerWantedLevel(playerId)

        if wantedLevel > 0 then
            SetPlayerWantedLevel(playerId, 0, false)
            SetPlayerWantedLevelNow(playerId, false)
            SetPlayerWantedLevelNoDrop(playerId, 0, false)
            idleDelay = 1000
        else
            idleDelay = 5000
        end

        Wait(idleDelay)

    while true do
        local playerId = PlayerId()
        if GetPlayerWantedLevel(playerId) > 0 then
            SetPlayerWantedLevel(playerId, 0, false)
            SetPlayerWantedLevelNow(playerId, false)
            SetPlayerWantedLevelNoDrop(playerId, 0, false)
        end
        Wait(1000)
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

 main
    end
end)
