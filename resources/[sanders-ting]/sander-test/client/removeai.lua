CreateThread(function()
    for i = 1, 12 do
        EnableDispatchService(i, false)
    end

    while true do
        Wait(5000) -- sjekk hvert 5. sekund i stedet for hvert frame
        local playerId = PlayerId()
        if GetPlayerWantedLevel(playerId) > 0 then
            ClearPlayerWantedLevel(playerId)
        end
    end
end)
