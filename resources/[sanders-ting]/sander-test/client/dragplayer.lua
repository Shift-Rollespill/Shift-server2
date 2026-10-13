-- Ytelse: var JustPressed/JustReleased hvert 10ms (som dessuten kunne bomme, de
-- er bare sanne i én frame). Nå tilstandssjekk hvert 100ms, og relasjonen
-- settes bare når holdt/sluppet faktisk endrer seg.
Citizen.CreateThread(function()
    local held = false
    while true do
        local pressed = IsControlPressed(0, 21)
        if pressed ~= held then
            held = pressed
            SetRelationshipBetweenGroups(pressed and 2 or 1, 'player', 'player')
        end
        Citizen.Wait(100)
    end
end)
