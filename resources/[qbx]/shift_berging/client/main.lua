-- shift_berging - klient: politiets bestilling (/iv og ox_target), levering på inntauingsplassen
-- og exporten App(...) som iFruit-appen Berging (shift_telefon) går gjennom.

local function trimPlate(plate)
    return (tostring(plate or ''):gsub('^%s+', ''):gsub('%s+$', ''))
end

local function modelLabel(veh)
    local name = GetDisplayNameFromVehicleModel(GetEntityModel(veh))
    local label = GetLabelText(name)
    return (label ~= 'NULL' and label or name) or ''
end

-- Gate og område der du står (samme områdenavn som kartet bruker).
local function placeOf(coords)
    local place = GetStreetNameFromHashKey(GetStreetNameAtCoord(coords.x, coords.y, coords.z))
    local ok, area = pcall(function() return exports['sander-test']:GetZoneName(coords) end)
    area = ok and type(area) == 'string' and area ~= '' and area or GetLabelText(GetNameOfZone(coords.x, coords.y, coords.z))
    return place or '', area or ''
end

local function vehicleAhead()
    if cache.vehicle then return cache.vehicle end
    local veh = lib.getClosestVehicle(GetEntityCoords(cache.ped), Config.VehicleRange, false)
    return veh
end

---------------------------------------------------------------------------------------------------
-- Politiet
---------------------------------------------------------------------------------------------------

local function hoursOptions()
    local out = {}
    for _, h in ipairs(Config.ImpoundHours) do
        out[#out + 1] = { value = tostring(h), label = h == 0 and 'Kan hentes med en gang' or (h .. ' timer') }
    end
    return out
end

local function policeOrder(veh)
    if not veh or veh == 0 then
        return lib.notify({ title = 'Inntauing', description = 'Fant ikke noe kjøretøy i nærheten.', type = 'error' })
    end
    if not NetworkGetEntityIsNetworked(veh) then
        return lib.notify({ title = 'Inntauing', description = 'Dette kjøretøyet kan ikke taues inn.', type = 'error' })
    end
    local netId = NetworkGetNetworkIdFromEntity(veh)

    local status = lib.callback.await('shift_berging:status', false)
    if not status or not status.police then
        return lib.notify({ title = 'Inntauing', description = 'Du må være på vakt i politiet.', type = 'error' })
    end

    -- Ingen bergere på vakt, eller bestillingen har stått for lenge: politiet tauer inn selv.
    local fallback = lib.callback.await('shift_berging:policeFallback', false, netId)
    if fallback == 'taken' then
        return lib.notify({ title = 'Inntauing', description = 'En berger er allerede på vei etter kjøretøyet.', type = 'inform' })
    elseif fallback == 'waiting' then
        return lib.notify({ title = 'Inntauing', description = ('Bestillingen venter på en berger. Prøv igjen om %d minutter for å taue inn selv.'):format(Config.FallbackMinutes), type = 'inform' })
    end
    if fallback == 'released' or status.available < 1 then
        return ExecuteCommand(Config.JgCommand)
    end

    local plate = trimPlate(GetVehicleNumberPlateText(veh))
    local input = lib.inputDialog(('Bestill tauing · %s'):format(plate), {
        { type = 'input', label = 'Begrunnelse', placeholder = 'Feilparkert, beslag ...', max = 120 },
        { type = 'select', label = 'Inntauingstid', options = hoursOptions(), default = tostring(Config.DefaultHours), required = true },
        { type = 'number', label = 'Gebyr for eier (kr)', default = Config.DefaultFee, min = 0, max = Config.MaxFee },
        { type = 'checkbox', label = 'Eier kan hente kjøretøyet selv', checked = true },
    })
    if not input then return end

    local place, area = placeOf(GetEntityCoords(veh))
    local res = lib.callback.await('shift_berging:policeOrder', false, {
        netId = netId, reason = input[1] or '', hours = tonumber(input[2]), fee = tonumber(input[3]),
        retrievable = input[4] == true, model = modelLabel(veh), place = place, area = area,
    })
    if type(res) == 'table' and res.ok then
        lib.notify({ title = 'Inntauing', description = ('%s har fått bestillingen på %s.'):format(Config.CompanyName, plate), type = 'success' })
    else
        lib.notify({ title = 'Inntauing', description = type(res) == 'table' and res.error or 'Noe gikk galt.', type = 'error' })
    end
end

RegisterCommand(Config.Command, function()
    policeOrder(vehicleAhead())
end, false)

---------------------------------------------------------------------------------------------------
-- Bergeren: levering på inntauingsplassen
---------------------------------------------------------------------------------------------------

local function canDeliver(entity)
    local job = LocalPlayer.state.bergingJob
    if not job or job.kind ~= 'politi' then return false end
    if #(GetEntityCoords(cache.ped) - Config.Yard.coords) > Config.Yard.radius then return false end
    return trimPlate(GetVehicleNumberPlateText(entity)) == job.plate
end

local function deliver(entity)
    if not lib.progressCircle({ duration = 4000, label = 'Registrerer kjøretøyet', position = 'bottom', canCancel = true, disable = { move = true, car = true, combat = true } }) then return end
    local res = lib.callback.await('shift_berging:deliver', false, {
        netId = NetworkGetNetworkIdFromEntity(entity),
        fuel = GetVehicleFuelLevel(entity),
    })
    if type(res) == 'table' and res.ok then
        lib.notify({ title = Config.CompanyName, description = ('Kjøretøyet er levert. Firmaet fikk %d kr.'):format(res.payout or 0), type = 'success' })
    else
        lib.notify({ title = Config.CompanyName, description = type(res) == 'table' and res.error or 'Noe gikk galt.', type = 'error' })
    end
end

CreateThread(function()
    -- ox_target vil ha { jobb = minstegrad }.
    local policeGroups = {}
    for name in pairs(Config.PoliceJobs) do policeGroups[name] = 0 end

    exports.ox_target:addGlobalVehicle({
        {
            name = 'shift_berging:order',
            icon = 'fas fa-truck-pickup',
            label = 'Bestill tauing',
            groups = policeGroups,
            distance = 3.0,
            onSelect = function(data) policeOrder(data.entity) end,
        },
        {
            name = 'shift_berging:deliver',
            icon = 'fas fa-warehouse',
            label = 'Lever til inntauing',
            groups = Config.Job,
            distance = 3.0,
            canInteract = canDeliver,
            onSelect = function(data) deliver(data.entity) end,
        },
    })
end)

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    exports.ox_target:removeGlobalVehicle({ 'shift_berging:order', 'shift_berging:deliver' })
end)

---------------------------------------------------------------------------------------------------
-- iFruit-appen
---------------------------------------------------------------------------------------------------

local function setWaypoint(c)
    if type(c) == 'table' and c.x then SetNewWaypoint(c.x + 0.0, c.y + 0.0) return true end
    return false
end

local actions = {
    init = function() return lib.callback.await('shift_berging:init', false) end,
    order = function(data)
        data = type(data) == 'table' and data or {}
        local c = GetEntityCoords(cache.ped)
        local place, area = placeOf(c)
        local veh = vehicleAhead()
        local out = { reason = data.reason, note = data.note, place = place, area = area }
        if veh and veh ~= 0 then
            out.plate = trimPlate(GetVehicleNumberPlateText(veh))
            out.model = modelLabel(veh)
        end
        return lib.callback.await('shift_berging:order', false, out)
    end,
    nearby = function()
        local c = GetEntityCoords(cache.ped)
        local place, area = placeOf(c)
        local veh = vehicleAhead()
        local out = { place = place, area = area }
        if veh and veh ~= 0 then
            out.plate = trimPlate(GetVehicleNumberPlateText(veh))
            out.model = modelLabel(veh)
        end
        return out
    end,
    cancel = function() return lib.callback.await('shift_berging:cancel', false) end,
    accept = function(data)
        local res = lib.callback.await('shift_berging:accept', false, type(data) == 'table' and data.id)
        if type(res) == 'table' and res.ok then setWaypoint(res.coords) end
        return res
    end,
    release = function() return lib.callback.await('shift_berging:release', false) end,
    finish = function() return lib.callback.await('shift_berging:finish', false) end,
    duty = function() return lib.callback.await('shift_berging:duty', false) end,
    waypoint = function() return setWaypoint(lib.callback.await('shift_berging:waypoint', false)) end,
}

--- Kalles av shift_telefon for hver NUI-handling i appen Berging.
exports('App', function(name, data)
    local fn = actions[name]
    if not fn then return false end
    return fn(data)
end)
