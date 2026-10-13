-- Ytelse: ClearAreaOfPeds (en tung native) kjørte hver frame for ALLE spillere, uansett hvor
-- på kartet de var. Nå bare mens du er i nærheten av bygget (hvert 100. ms nær, hvert 500. ms
-- litt lenger ut), og sover helt ellers. Samme område og samme flagg som før.
local center = vector3(387.1764, -828.0369, 29.3054)
local radius = 46.9588

Citizen.CreateThread(function()
    while true do
        local dist = #(GetEntityCoords(PlayerPedId()) - center)
        if dist < 150.0 then
            ClearAreaOfPeds(center.x, center.y, center.z, radius, 5)
            Citizen.Wait(dist < 90.0 and 100 or 500)
        else
            Citizen.Wait(1500)
        end
    end
end)
