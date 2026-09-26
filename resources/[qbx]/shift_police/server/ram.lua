-- Rambukk. Bruker exports.ox_doorlock:editDoor(...) (samme eksport ox_doorlock sin egen
-- /doorlock-admin-meny bruker til å redigere dører) for å tvinge opp døren - dette går IKKE
-- via ox_doorlock sin egen isAuthorised()-sjekk, så en rambukk fungerer på ALLE ox_doorlock-
-- dører uansett characters/groups/items/passcode. Vi bruker bevisst IKKE
-- TriggerEvent('ox_doorlock:setState', ...) (som xt-prison sin prisonbreak-modul gjør) -
-- den funksjonen spiller alltid av den vanlige låse/opplåse-lyden for alle i nærheten uansett
-- hvem som kaller den, og vi vil kun ha vår egen bryte-opp-lyd. editDoor sin klient-side
-- (ox_doorlock:editDoorlock) setter dørstatusen med samme native uten den lyden.
-- ALDRI rediger ox_doorlock sine egne filer for dette - se shift_accesscard/server/doorhook.lua
-- for samme prinsipp brukt til legitim tilgang.

local Config = lib.load('data.config')
local RamConfig = Config.BatteringRam

local lastAttempt = {} -- [source] = GetGameTimer() ved forrige godkjente bruk (spam-beskyttelse)
local EFFECT_RANGE <const> = 60.0 -- meter - matcher lyden sin egen range-parameter (50) + litt margin

--- Sender lyd/partikkel-eventet kun til spillere faktisk innen hørevidde, istedenfor
--- TriggerClientEvent(-1, ...) til absolutt alle på serveren uansett avstand.
local function notifyNearbyOfBreach(coords)
    local players = GetPlayers()

    for i = 1, #players do
        local playerId = tonumber(players[i])
        local ped = GetPlayerPed(playerId)

        if ped ~= 0 and #(GetEntityCoords(ped) - coords) <= EFFECT_RANGE then
            TriggerClientEvent('shift_police:ram:breached', playerId, { coords = coords })
        end
    end
end

RegisterNetEvent('shift_police:ram:hit', function(doorId)
    local src = source
    doorId = tonumber(doorId)
    if not doorId then return end

    if not Bridge.hasJobs(src, Config.policeGroups) then return end

    local now = GetGameTimer()
    if lastAttempt[src] and (now - lastAttempt[src]) < (RamConfig.hitDuration - 500) then return end
    lastAttempt[src] = now

    if GetResourceState('ox_doorlock') ~= 'started' then
        return Bridge.notify(src, { title = 'Rambukk', description = 'Dørsystemet svarer ikke akkurat nå.', type = 'error' })
    end

    local door = exports.ox_doorlock:getDoor(doorId)
    if not door or not door.coords then
        return Bridge.notify(src, { title = 'Rambukk', description = 'Fant ikke døren lenger.', type = 'error' })
    end

    if door.state ~= 1 then
        return Bridge.notify(src, { title = 'Rambukk', description = 'Døren er allerede ulåst.', type = 'inform' })
    end

    local ped = GetPlayerPed(src)
    if ped == 0 then return end

    local coords = GetEntityCoords(ped)
    local doorCoords = vector3(door.coords.x, door.coords.y, door.coords.z)

    if #(coords - doorCoords) > RamConfig.maxReach + 2.0 then
        return Bridge.notify(src, { title = 'Rambukk', description = 'Du er for langt unna døren.', type = 'error' })
    end

    local slotData = exports.ox_inventory:Search(src, 'slots', RamConfig.item)[1]
    if not slotData then
        return Bridge.notify(src, { title = 'Rambukk', description = 'Du har ikke lenger rambukken.', type = 'error' })
    end

    -- Rambukken tåler RamConfig.usesPerRam dører før den ryker (holdbarhet trekkes ned per bruk).
    local durability = slotData.metadata?.durability or 100
    if durability > 100 then durability = 100 end
    durability -= (100 / RamConfig.usesPerRam)

    if durability <= 0 then
        exports.ox_inventory:RemoveItem(src, RamConfig.item, 1, nil, slotData.slot)
    else
        exports.ox_inventory:SetDurability(src, slotData.slot, durability)
    end

    exports.ox_doorlock:editDoor(doorId, { state = 0 })

    -- Bruker spillerens faktiske ståsted (der rambukken ble brukt), ikke dørens lagrede
    -- DB-koordinat - den kan avvike litt fra hvor spilleren faktisk sto og svingte.
    notifyNearbyOfBreach(coords)
    Bridge.notify(src, { title = 'Rambukk', description = 'Døren ble brutt opp!', type = 'success' })
end)
