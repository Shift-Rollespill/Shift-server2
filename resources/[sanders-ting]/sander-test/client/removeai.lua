Citizen.CreateThread(function()
    for i = 1, 12 do
        EnableDispatchService(i, false)
    end

    while true do
        local playerId = PlayerId()
        if GetPlayerWantedLevel(playerId) > 0 then
            SetPlayerWantedLevel(playerId, 0, false)
            SetPlayerWantedLevelNow(playerId, false)
            SetPlayerWantedLevelNoDrop(playerId, 0, false)
        end
        Wait(1000)
    end
end)
