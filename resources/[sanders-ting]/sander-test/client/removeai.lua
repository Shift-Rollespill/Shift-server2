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
    end
end)
