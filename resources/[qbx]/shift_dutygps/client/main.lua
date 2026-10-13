-- Nettverkslaget pa klienten. Tar imot ferdig GPS-state og sender den videre til
-- blip-laget. Klienten sender ingenting om egen jobb, vakt eller kallesignal -
-- serveren henter alt selv.

RegisterNetEvent('shift_dutygps:sync', function(data)
    if type(data) ~= 'table' then return end

    local now = GetGameTimer()

    -- Full resync: mottakeren har byttet scope (routing bucket eller jobb), og
    -- enheter fra det gamle scopet skal ikke bli liggende igjen.
    if data.f then Blips.clear() end

    if data.m then
        for id, meta in pairs(data.m) do
            Blips.meta(id, meta[1], meta[2], meta[3])
        end
    end

    if data.p then
        local positions = data.p

        for i = 1, #positions, 4 do
            Blips.position(positions[i], positions[i + 1], positions[i + 2], positions[i + 3], now)
        end
    end

    if data.r then
        for i = 1, #data.r do
            Blips.remove(data.r[i])
        end
    end
end)

RegisterNetEvent('shift_dutygps:clear', function()
    Blips.clear()
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end

    Blips.clear()
end)

-- Kopierer utseendet til en faktisk spiller over pa test-peden. Serveren kan bare gi
-- oss modellen (f.eks. mp_m_freemode_01) - klaer, ansikt og har bor klient-side i
-- illenium-appearance, sa selve kopieringen ma skje her.
local function copyAppearance(ped, sourceServerId)
    if GetResourceState('illenium-appearance') ~= 'started' then return end

    local player = GetPlayerFromServerId(sourceServerId)
    if player == -1 then return end

    local sourcePed = GetPlayerPed(player)
    if not sourcePed or sourcePed == 0 or not DoesEntityExist(sourcePed) then return end

    pcall(function()
        local appearance = exports['illenium-appearance']:getPedAppearance(sourcePed)

        if appearance then
            exports['illenium-appearance']:setPedAppearance(ped, appearance)
        end
    end)
end

-- Test-peder (kun i debug). Serveren oppretter peden, men a kopiere utseende, roe den
-- ned og sette den i et sete ma gjores av en klient som har kontroll over entiteten.
RegisterNetEvent('shift_dutygps:setupTestPed', function(pedNet, vehicleNet, seat, modelSource)
    local deadline = GetGameTimer() + 5000
    local ped = 0

    while GetGameTimer() < deadline do
        if NetworkDoesNetworkIdExist(pedNet) then
            ped = NetToPed(pedNet)

            if ped ~= 0 and DoesEntityExist(ped) then break end
        end

        Wait(50)
    end

    if ped == 0 or not DoesEntityExist(ped) then return end

    NetworkRequestControlOfEntity(ped)

    local control = GetGameTimer() + 1000

    while not NetworkHasControlOfEntity(ped) and GetGameTimer() < control do
        Wait(10)
    end

    if modelSource then copyAppearance(ped, modelSource) end

    -- Peden skal sta stille og ikke reagere pa noe. Den er en markor, ikke en NPC.
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetPedCanRagdoll(ped, false)
    SetPedFleeAttributes(ped, 0, false)
    SetPedCombatAttributes(ped, 46, false)

    if not vehicleNet or not seat then return end

    local vehicle = 0
    deadline = GetGameTimer() + 5000

    while GetGameTimer() < deadline do
        if NetworkDoesNetworkIdExist(vehicleNet) then
            vehicle = NetToVeh(vehicleNet)

            if vehicle ~= 0 and DoesEntityExist(vehicle) then break end
        end

        Wait(50)
    end

    if vehicle == 0 or not DoesEntityExist(vehicle) then return end

    SetPedIntoVehicle(ped, vehicle, seat)
end)

-- Setenummer rapporteres KUN hvis serveren mangler GetPedInVehicleSeat server-side.
-- Serveren validerer uansett kjoretoyet selv, sa dette pavirker i verste fall hvilket
-- kallesignal som navngir en gruppe - aldri hvem som er synlig eller hvor de er.
CreateThread(function()
    Wait(1500)

    local needed = lib.callback.await('shift_dutygps:needsSeatReport', false)
    if not needed then return end

    local function report()
        TriggerServerEvent('shift_dutygps:reportSeat', cache.seat or nil)
    end

    lib.onCache('seat', report)
    lib.onCache('vehicle', report)

    report()
end)
