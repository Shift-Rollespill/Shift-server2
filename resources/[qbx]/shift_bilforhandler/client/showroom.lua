-- Utstillingsbilene: settes ut lokalt når man er i nærheten av butikken. Plassene
-- (dreieskiver, faste plasser og ekstra plasser fra /forshowroom) kommer fra
-- serveren. På dreieskivene snurrer bilene (bare mens man er nær nok til å se det).
-- NB: cfx-fm-pdm-ph sin egen FMVehicles er tømt, så MLO-en ikke setter ut egne biler.

local slots = {}       -- [dealer] = { { slot, coords, rotate, model, color } }
local spawned = {}     -- [dealer] = { [slot] = { entity, model, color, heading, rotate, t0 } }
-- Ytelse: en bil som ikke lot seg laste ble forsøkt på nytt hvert 2. sekund (og blokkerte opptil 8 s
-- hver gang), som holdt strømmingen opptatt. Nå prøves den igjen først etter 30 sekunder.
local RETRY_AFTER_MS = 30000
local failedUntil = {} -- ["dealer:slot:modell"] = tidspunkt

local function despawnDealer(dealer)
    for _, s in pairs(spawned[dealer] or {}) do
        if DoesEntityExist(s.entity) then DeleteEntity(s.entity) end
    end
    spawned[dealer] = nil
end

local function spawnSlot(dealer, data)
    local cfg = Config.Dealerships[dealer]
    local hash = joaat(data.model)
    local failKey = ('%s:%s:%s'):format(dealer, data.slot, data.model)
    if failedUntil[failKey] and GetGameTimer() < failedUntil[failKey] then return end
    if not IsModelInCdimage(hash) or not lib.requestModel(hash, 8000) then
        failedUntil[failKey] = GetGameTimer() + RETRY_AFTER_MS
        return
    end
    failedUntil[failKey] = nil
    local c = data.coords
    local veh = CreateVehicle(hash, c.x, c.y, c.z, c.w, false, false)
    SetModelAsNoLongerNeeded(hash)
    SetEntityAsMissionEntity(veh, true, true)
    SetVehicleOnGroundProperly(veh)
    SetEntityInvincible(veh, true)
    SetVehicleDoorsLocked(veh, 2)
    SetVehicleDirtLevel(veh, 0.0)
    SetVehicleNumberPlateText(veh, cfg.short:upper():sub(1, 8))
    SetVehicleColours(veh, data.color or 0, data.color or 0)
    SetVehicleEngineOn(veh, false, true, true)
    FreezeEntityPosition(veh, true)
    spawned[dealer] = spawned[dealer] or {}
    spawned[dealer][data.slot] = { entity = veh, model = data.model, color = data.color, heading = c.w, rotate = data.rotate, t0 = GetGameTimer() }
end

local function syncDealer(dealer)
    local want = {}
    for _, s in ipairs(slots[dealer] or {}) do want[s.slot] = s end
    spawned[dealer] = spawned[dealer] or {}
    for slot, have in pairs(spawned[dealer]) do
        local w = want[slot]
        if not w or have.model ~= w.model or have.color ~= w.color or not DoesEntityExist(have.entity) then
            if DoesEntityExist(have.entity) then DeleteEntity(have.entity) end
            spawned[dealer][slot] = nil
        end
    end
    for slot, w in pairs(want) do
        if not spawned[dealer][slot] then spawnSlot(dealer, w) end
    end
end

RegisterNetEvent('shift_bilforhandler:showroom', function(data)
    slots = data or {}
    for dealer in pairs(spawned) do syncDealer(dealer) end
end)

CreateThread(function()
    Wait(2500)
    slots = lib.callback.await('shift_bilforhandler:getShowroom', false) or {}
end)

-- Setter ut / fjerner bilene etter avstand.
CreateThread(function()
    while true do
        local pos = GetEntityCoords(cache.ped)
        for dealer, cfg in pairs(Config.Dealerships) do
            local d = #(pos - cfg.area.coords)
            if d < cfg.area.radius + 40.0 then
                syncDealer(dealer)
            elseif spawned[dealer] and d > cfg.area.radius + 70.0 then
                despawnDealer(dealer)
            end
        end
        Wait(2000)
    end
end)

-- Dreieskivene.
-- Ytelse: før kjørte dette hver frame for alle skivene innen 90 m, uansett om du så på dem.
-- Nå regnes retningen ut fra klokka (samme fart: `rotate` grader per 1/60 s), bare skiver som er
-- på skjermen oppdateres, ca. 30 ganger i sekundet, og hvilke som er synlige sjekkes hvert 250. ms.
-- Skiver utenfor skjermen står stille, og får riktig retning med en gang de kommer til syne.
CreateThread(function()
    local visible = {}
    local nextScan = 0
    while true do
        local now = GetGameTimer()
        if now >= nextScan then
            nextScan = now + 250
            visible = {}
            local pos = GetEntityCoords(cache.ped)
            for dealer, list in pairs(spawned) do
                local cfg = Config.Dealerships[dealer]
                if #(pos - cfg.area.coords) < 90.0 then
                    for _, s in pairs(list) do
                        if s.rotate and DoesEntityExist(s.entity) and IsEntityOnScreen(s.entity) then
                            visible[#visible + 1] = s
                        end
                    end
                end
            end
        end

        if #visible > 0 then
            for i = 1, #visible do
                local s = visible[i]
                if DoesEntityExist(s.entity) then
                    s.current = (s.heading + s.rotate * 0.06 * (now - s.t0)) % 360.0
                    SetEntityHeading(s.entity, s.current)
                end
            end
            Wait(30)
        else
            Wait(250)
        end
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for dealer in pairs(spawned) do despawnDealer(dealer) end
end)
