-- Verktøykommandoer (kun admin, se LocalPlayer.state.shiftAdmin):
--   /forkoord                         kopier vec4(x, y, z, heading) der du står
--   /forskjerm plasser                sikt på en katalogskjerm og trykk E
--   /forskjerm slett                  fjern nærmeste katalogskjerm (innen 3 m)
--   /forskjerm tekstur <txd> <txn> [bredde] [høyde]
--                                     test en skjermtekstur i 90 s (rutenett med tall)
--   /forhenger                        vis testbiler på nærmeste henger (tr2)
--   /forhenger <plass> <x> <y> <z> [pitch]   flytt én plass (offset fra hengeren)
--   /forhenger kopier                 kopier plassene til utklippstavlen (til config)

local function fmt(n) return ('%.2f'):format(n) end

local function erAdmin()
    if LocalPlayer.state.shiftAdmin then return true end
    lib.notify({ type = 'error', description = 'Kun for admin.' })
    return false
end

RegisterCommand('forkoord', function()
    if not erAdmin() then return end
    local c, h = GetEntityCoords(cache.ped), GetEntityHeading(cache.ped)
    if cache.vehicle then c, h = GetEntityCoords(cache.vehicle), GetEntityHeading(cache.vehicle) end
    local text = ('vec4(%s, %s, %s, %s)'):format(fmt(c.x), fmt(c.y), fmt(c.z), fmt(h))
    lib.setClipboard(text)
    lib.notify({ type = 'success', title = 'Koordinat kopiert', description = text })
end, false)

-- ---------------------------------------------------------------------------
-- Katalogskjermer
-- ---------------------------------------------------------------------------
local function rotationToDirection(rot)
    local z, x = math.rad(rot.z), math.rad(rot.x)
    local num = math.abs(math.cos(x))
    return vec3(-math.sin(z) * num, math.cos(z) * num, math.sin(x))
end

local function aimSurface()
    local camPos = GetGameplayCamCoord()
    local dir = rotationToDirection(GetGameplayCamRot(2))
    local dest = camPos + dir * 8.0
    local handle = StartExpensiveSynchronousShapeTestLosProbe(camPos.x, camPos.y, camPos.z, dest.x, dest.y, dest.z, 1 + 16, cache.ped, 0)
    local _, hit, pos, normal = GetShapeTestResult(handle)
    if hit == 1 then return pos, normal end
end

local function placeKiosk()
    lib.showTextUI('Sikt midt på skjermen · [E] lagre · [Backspace] avbryt', { position = 'top-center' })
    local pos, normal
    while true do
        pos, normal = aimSurface()
        if pos then
            DrawMarker(28, pos.x, pos.y, pos.z, 0, 0, 0, 0, 0, 0, 0.06, 0.06, 0.06, 61, 123, 255, 220, false, false, 2, false, nil, nil, false)
            local tip = pos + normal * 0.5
            DrawLine(pos.x, pos.y, pos.z, tip.x, tip.y, tip.z, 61, 214, 140, 255)
        end
        if IsControlJustPressed(0, 38) and pos then break end
        if IsControlJustPressed(0, 177) then lib.hideTextUI() return end
        Wait(0)
    end
    lib.hideTextUI()
    local here = Utils.DealerAt(pos)
    local dealers, props = {}, {}
    for key, cfg in pairs(Config.Dealerships) do dealers[#dealers + 1] = { value = key, label = cfg.label } end
    for model in pairs(Config.KioskProps) do props[#props + 1] = { value = model, label = model } end
    local input = lib.inputDialog('Ny katalogskjerm', {
        { type = 'select', label = 'Forhandler', options = dealers, default = here or dealers[1].value, required = true },
        { type = 'select', label = 'Prop (skjermtekstur)', options = props, default = here and Config.Dealerships[here].kiosks[1] or props[1].value, required = true },
    })
    if not input then return end
    local result = lib.callback.await('shift_bilforhandler:placeKiosk', false, input[1], input[2], pos, normal)
    lib.notify({ type = result and result.ok and 'success' or 'error', title = 'Katalogskjerm', description = result and result.ok and 'Lagret.' or (result and result.error or 'Feilet.') })
end

RegisterCommand('forskjerm', function(_, args)
    if not erAdmin() then return end
    local sub = args[1]
    if sub == 'plasser' then
        placeKiosk()
    elseif sub == 'slett' then
        local pos, best, bestD = GetEntityCoords(cache.ped), nil, 3.0
        for _, k in ipairs(KioskList()) do
            local d = #(pos - k.coords)
            if d < bestD then best, bestD = k, d end
        end
        if not best then return lib.notify({ type = 'error', description = 'Ingen katalogskjerm innen 3 m.' }) end
        if lib.alertDialog({ header = 'Slette katalogskjermen?', content = ('#%d · %s'):format(best.id, best.dealer), cancel = true }) == 'confirm' then
            lib.callback.await('shift_bilforhandler:removeKiosk', false, best.id)
        end
    elseif sub == 'tekstur' and args[2] and args[3] then
        KioskTestTexture(args[2], args[3], tonumber(args[4]), tonumber(args[5]), 90)
        lib.notify({ type = 'inform', title = 'Teksturtest', description = ('%s / %s vises som rutenett i 90 s. Ser du tall på skjermen, er det riktig tekstur.'):format(args[2], args[3]), duration = 9000 })
    else
        lib.notify({ type = 'inform', title = '/forskjerm', description = 'plasser · slett · tekstur <txd> <txn> [bredde] [høyde]', duration = 8000 })
    end
end, false)

-- ---------------------------------------------------------------------------
-- Hengerplassene (tr2)
-- ---------------------------------------------------------------------------
local testCars, testTrailer = {}, nil
local TEST_MODEL = joaat('sultan')

local function clearTest()
    for _, car in ipairs(testCars) do if DoesEntityExist(car) then DeleteEntity(car) end end
    testCars = {}
end

local function nearestTrailer()
    local pos, best, bestD = GetEntityCoords(cache.ped), nil, 20.0
    local hash = joaat(Config.Import.trailer)
    for _, veh in ipairs(GetGamePool('CVehicle')) do
        if GetEntityModel(veh) == hash then
            local d = #(GetEntityCoords(veh) - pos)
            if d < bestD then best, bestD = veh, d end
        end
    end
    return best
end

local function showTest()
    clearTest()
    if not testTrailer or not DoesEntityExist(testTrailer) then return end
    lib.requestModel(TEST_MODEL)
    local base = GetEntityCoords(testTrailer)
    for i in ipairs(Config.TrailerSlots) do
        local car = CreateVehicle(TEST_MODEL, base.x, base.y, base.z + 5.0, 0.0, false, false)
        SetEntityCollision(car, false, false)
        local offset, pitch = TrailerSlotOffset(testTrailer, TEST_MODEL, i)
        AttachEntityToEntity(car, testTrailer, 0, offset.x, offset.y, offset.z, pitch, 0.0, 0.0, false, false, false, false, 2, true)
        testCars[i] = car
    end
    SetModelAsNoLongerNeeded(TEST_MODEL)
end

RegisterCommand('forhenger', function(_, args)
    if not erAdmin() then return end
    if args[1] == 'kopier' then
        if not testTrailer or not DoesEntityExist(testTrailer) then return lib.notify({ type = 'error', description = 'Kjør /forhenger ved en henger først.' }) end
        local lines = { 'Config.TrailerSlots = {' }
        for i in ipairs(Config.TrailerSlots) do
            local offset, pitch = TrailerSlotOffset(testTrailer, TEST_MODEL, i)
            -- Offset er for testbilen (Sultan); andre biler justeres etter egen høyde.
            local cmin = GetModelDimensions(TEST_MODEL)
            lines[#lines + 1] = ('    { offset = vec3(%s, %s, %s), pitch = %s },'):format(fmt(offset.x), fmt(offset.y), fmt(offset.z + cmin.z), fmt(pitch))
        end
        lines[#lines + 1] = '}'
        lib.setClipboard(table.concat(lines, '\n'))
        return lib.notify({ type = 'success', description = 'Plassene er kopiert (offset til dekket, uten bilens høyde).' })
    end
    local slot = tonumber(args[1])
    if slot and Config.TrailerSlots[slot] then
        local x, y, z = tonumber(args[2]), tonumber(args[3]), tonumber(args[4])
        if not (x and y and z) then return lib.notify({ type = 'error', description = '/forhenger <plass> <x> <y> <z> [pitch]' }) end
        Config.TrailerSlots[slot].offset = vec3(x, y, z)
        Config.TrailerSlots[slot].pitch = tonumber(args[5]) or Config.TrailerSlots[slot].pitch
    else
        testTrailer = nearestTrailer()
        if not testTrailer then return lib.notify({ type = 'error', description = ('Ingen %s innen 20 m.'):format(Config.Import.trailer) }) end
    end
    showTest()
    lib.notify({ type = 'inform', title = 'Hengerplasser', description = 'Testbiler vist. /forhenger <plass> <x> <y> <z> [pitch] for å flytte, /forhenger kopier når du er fornøyd.', duration = 9000 })
end, false)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() then clearTest() end
end)
