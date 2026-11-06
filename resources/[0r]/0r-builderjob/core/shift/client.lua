-- ===========================================================================
-- Shift: «Spillere i nærheten» i lobbyen (brukes av ui/build/shift-nearby.js)
-- Returnerer spillere som står i nærheten, med karakternavn fra serveren.
-- Selve invitasjonen går som før gjennom nui:lobby:hireTeamMember.
-- ===========================================================================
local NEARBY_DISTANCE = 10.0

RegisterNUICallback("shift:nearbyPlayers", function(_, cb)
    local myPed = PlayerPedId()
    local myCoords = GetEntityCoords(myPed)
    local me = PlayerId()
    local ids = {}

    for _, pid in ipairs(GetActivePlayers()) do
        if pid ~= me then
            local ped = GetPlayerPed(pid)
            if ped ~= 0 and #(GetEntityCoords(ped) - myCoords) <= NEARBY_DISTANCE then
                ids[#ids + 1] = GetPlayerServerId(pid)
            end
        end
    end

    if #ids == 0 then return cb({}) end

    local names = lib.callback.await("shift_builderjob:getNames", false, ids) or {}
    local result = {}
    for _, id in ipairs(ids) do
        local name = names[tostring(id)]
        if not name then
            local pid = GetPlayerFromServerId(id)
            name = pid ~= -1 and GetPlayerName(pid) or ("Spiller " .. id)
        end
        result[#result + 1] = { source = id, name = name }
    end
    cb(result)
end)
