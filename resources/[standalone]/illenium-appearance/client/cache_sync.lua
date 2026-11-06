-- Shift: ox_lib's cache.ped in this resource could get stuck at false (it is
-- only fetched once and then updated by change events; if the first fetch came
-- before ox_lib knew the ped, it never recovered). ox_lib zones read the player
-- position from cache.ped, so with false every shop zone and wardrobe thought
-- the player stood at 0,0,0: no E/G hint anywhere, and clothes code that uses
-- cache.ped worked on "no ped". Keep ped and vehicle in sync ourselves.
local function syncCache()
    local ped = PlayerPedId()
    if ped == 0 then return end
    if cache.ped ~= ped then cache.ped = ped end
    local vehicle = GetVehiclePedIsIn(ped, false)
    vehicle = vehicle > 0 and vehicle or false
    if cache.vehicle ~= vehicle then cache.vehicle = vehicle end
end

syncCache()
CreateThread(function()
    while true do
        syncCache()
        Wait(250)
    end
end)
