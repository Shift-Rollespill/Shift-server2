-- Speiler ACE-tilgangen 'admin' (group.admin) til en replikert statebag.
-- Klientkommandoer kan ikke bruke restricted, så de sjekker
-- LocalPlayer.state.shiftAdmin i stedet. Det stopper vanlige spillere, men alt
-- som endrer noe på serveren må fortsatt sjekke IsPlayerAceAllowed selv.

local function oppdater(src)
    src = tonumber(src)
    if not src or not GetPlayerName(src) then return end

    local erAdmin = IsPlayerAceAllowed(tostring(src), 'admin')
    local state = Player(src).state
    if state.shiftAdmin ~= erAdmin then
        state:set('shiftAdmin', erAdmin, true)
    end
end

AddEventHandler('playerJoining', function()
    oppdater(source)
end)

-- Fanger opp spillere som allerede er inne ved restart, og principals som
-- legges til/fjernes mens serveren kjører.
CreateThread(function()
    while true do
        for _, src in ipairs(GetPlayers()) do
            oppdater(src)
        end
        Wait(30000)
    end
end)
