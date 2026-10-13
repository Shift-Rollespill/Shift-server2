-- Verktøy (krever ACE command.forhandler når Config.RequireAdmin = true):
--   /forkoord                         kopier vec4(x, y, z, heading) der du står / bilen står
--   /forskjerm erstatt                sikt på en prop: den skjules og forhandlerens katalogskjerm settes inn
--   /forskjerm slett                  fjern nærmeste katalogskjerm (innen 3 m); skjult prop kommer tilbake
--   /forskjerm tekstur <txd> <txn> [bredde] [høyde]
--                                     test en skjermtekstur i 90 s (rutenett med tall)
--   /forshowroom plasser              ny utstillingsplass der du (eller bilen du sitter i) står
--   /forshowroom slett                fjern nærmeste ekstra utstillingsplass (innen 4 m)
--   /forhenger                        kalibrer de seks plassene på hengeren (testhenger med biler
--                                     foran deg; flytt med tastene, [C] kopierer til config)
--   /forparkering                     stå parkert med hengeren slik den skal stå: feltet kopieres
--   /forparkering vis                 vis nærmeste parkeringsfelt i 30 s

local function allowed()
    if lib.callback.await('shift_bilforhandler:isAdmin', false) then return true end
    lib.notify({ type = 'error', description = 'Du mangler tilgang (command.forhandler).' })
    return false
end

local function fmt(n) return ('%.2f'):format(n) end

local function dealerOptions(pos)
    local here = pos and Utils.DealerAt(pos)
    local list = {}
    for key, cfg in pairs(Config.Dealerships) do list[#list + 1] = { value = key, label = cfg.label } end
    table.sort(list, function(a, b) return a.label < b.label end)
    return list, here or list[1].value
end

RegisterCommand('forkoord', function()
    if not allowed() then return end
    local c, h = GetEntityCoords(cache.ped), GetEntityHeading(cache.ped)
    if cache.vehicle then c, h = GetEntityCoords(cache.vehicle), GetEntityHeading(cache.vehicle) end
    local text = ('vec4(%s, %s, %s, %s)'):format(fmt(c.x), fmt(c.y), fmt(c.z), fmt(h))
    lib.setClipboard(text)
    lib.notify({ type = 'success', title = 'Koordinat kopiert', description = text })
end, false)

-- ---------------------------------------------------------------------------
-- Parkeringsfeltet for importhengeren
-- ---------------------------------------------------------------------------
local function nearestTrailer(radius)
    if cache.vehicle then
        local has, trailer = GetVehicleTrailerVehicle(cache.vehicle)
        if has and trailer ~= 0 then return trailer end
    end
    local hash, pos, best, bestD = joaat(Config.Import.trailer), GetEntityCoords(cache.ped), nil, radius
    for _, veh in ipairs(GetGamePool('CVehicle')) do
        if GetEntityModel(veh) == hash then
            local d = #(GetEntityCoords(veh) - pos)
            if d < bestD then best, bestD = veh, d end
        end
    end
    return best
end

local showingSpot = 0
local function showSpot(spot, seconds)
    lib.requestModel(joaat(Config.Import.trailer), 10000)
    showingSpot = showingSpot + 1
    local id, untilAt = showingSpot, GetGameTimer() + seconds * 1000
    CreateThread(function()
        while showingSpot == id and GetGameTimer() < untilAt do
            DrawParkingSpot(spot, false)
            Wait(0)
        end
    end)
end

RegisterCommand('forparkering', function(_, args)
    if not allowed() then return end
    if args[1] == 'vis' then
        local pos, best, bestD = GetEntityCoords(cache.ped), nil, math.huge
        for _, cfg in pairs(Config.Dealerships) do
            local spot = cfg.import and cfg.import.park
            if spot and #(pos - spot.xyz) < bestD then best, bestD = spot, #(pos - spot.xyz) end
        end
        if not best then return lib.notify({ type = 'error', description = 'Ingen parkeringsfelt i configen.' }) end
        showSpot(best, 30)
        return lib.notify({ type = 'inform', title = 'Parkering', description = ('Feltet vises i 30 s (%d m unna).'):format(math.floor(bestD)) })
    end
    -- Stå parkert slik hengeren skal stå: midten av fotavtrykket + retningen kopieres.
    local trailer = nearestTrailer(15.0)
    if not trailer then return lib.notify({ type = 'error', description = ('Ingen %s på lastebilen eller innen 15 m.'):format(Config.Import.trailer) }) end
    local tmin, tmax = GetModelDimensions(GetEntityModel(trailer))
    local c = GetOffsetFromEntityInWorldCoords(trailer, (tmin.x + tmax.x) / 2, (tmin.y + tmax.y) / 2, 0.0)
    local found, gz = GetGroundZFor_3dCoord(c.x, c.y, c.z + 1.0, false)
    local spot = vec4(c.x, c.y, found and gz or c.z + tmin.z, GetEntityHeading(trailer))
    local text = ('park = vec4(%s, %s, %s, %s),'):format(fmt(spot.x), fmt(spot.y), fmt(spot.z), fmt(spot.w))
    lib.setClipboard(text)
    showSpot(spot, 30)
    lib.notify({ type = 'success', title = 'Parkeringsfelt kopiert', description = text .. '\nLim inn under import i shared/dealerships.lua og restart ressursen.', duration = 10000 })
end, false)

-- ---------------------------------------------------------------------------
-- Katalogskjermer
-- ---------------------------------------------------------------------------
-- Som /fruitos erstatt. Originalen skjules for alle, og forhandlerens katalogskjerm
-- (PDM: shift_monitor_pdm_kat, Route 68: shift_monitor_li_kat) står på samme sted.
local function replaceKiosk()
    if GetResourceState('shift_fruitos') ~= 'started' then return lib.notify({ type = 'error', description = 'shift_fruitos må kjøre.' }) end
    -- Forhandleren der du står bestemmer hvilken prop som settes inn.
    local dealer = Utils.DealerAt(GetEntityCoords(cache.ped))
    if not dealer then
        local dealers, default = dealerOptions(nil)
        local input = lib.inputDialog('Hvilken forhandler?', { { type = 'select', label = 'Forhandler', options = dealers, default = default, required = true } })
        if not input then return end
        dealer = input[1]
    end
    local key = Config.Dealerships[dealer].kiosks and Config.Dealerships[dealer].kiosks[1]
    local prop = key and Config.KioskProps[key]
    if not prop then return lib.notify({ type = 'error', description = 'Forhandleren har ingen katalogprop som kan settes inn.' }) end
    local target = exports.shift_fruitos:AimProp('[E] Velg propen som skal bli katalogskjerm  ·  [Backspace] Avbryt')
    if not target then return end
    local base = exports.shift_fruitos:PropBaseCenter(target)
    local heading = (target.entity and DoesEntityExist(target.entity) and GetEntityHeading(target.entity)) or target.heading or GetEntityHeading(cache.ped) + 180.0

    -- Forhåndsvisning: scroll roterer, E lagrer.
    local model = joaat(prop.model)
    if not lib.requestModel(model, 10000) then return lib.notify({ type = 'error', description = ('Modellen %s finnes ikke (shift_props må kjøre, og du må koble til på nytt etter at den er lagt inn).'):format(prop.model) }) end
    local ghost = CreateObjectNoOffset(model, base.x, base.y, base.z, false, false, false)
    SetEntityAlpha(ghost, 190, false)
    SetEntityCollision(ghost, false, false)
    FreezeEntityPosition(ghost, true)
    lib.showTextUI('[Scroll] Roter  ·  [E] Lagre  ·  [Backspace] Avbryt', { position = 'top-center' })
    local ok = false
    while true do
        DisableControlAction(0, 14, true) DisableControlAction(0, 15, true) DisableControlAction(0, 24, true)
        if IsDisabledControlJustPressed(0, 15) then heading = (heading + 5.0) % 360.0 end
        if IsDisabledControlJustPressed(0, 14) then heading = (heading - 5.0) % 360.0 end
        KioskPlaceOnBase(ghost, model, base, heading)
        if IsControlJustPressed(0, 38) then ok = true break end
        if IsControlJustPressed(0, 177) then break end
        Wait(0)
    end
    lib.hideTextUI()
    if not ok then DeleteEntity(ghost) SetModelAsNoLongerNeeded(model) return end

    -- Skjermflaten er målt i modellen (vender mot −Y).
    local screen = GetOffsetFromEntityInWorldCoords(ghost, prop.screen.center.x, prop.screen.center.y, prop.screen.center.z)
    local normal = GetOffsetFromEntityInWorldCoords(ghost, 0.0, -1.0, 0.0) - GetEntityCoords(ghost)
    DeleteEntity(ghost)
    SetModelAsNoLongerNeeded(model)

    local result = lib.callback.await('shift_bilforhandler:replaceKiosk', false, dealer, key, {
        base = base, heading = heading, screen = screen, normal = normal,
        hide = { model = target.model, x = target.x, y = target.y, z = target.z },
    })
    lib.notify({ type = result and result.ok and 'success' or 'error', title = 'Katalogskjerm', description = result and result.ok and 'Propen er byttet ut med en katalogskjerm. /forskjerm slett angrer.' or (result and result.error or 'Feilet.') })
end

RegisterCommand('forskjerm', function(_, args)
    if not allowed() then return end
    local sub = args[1]
    if sub == 'erstatt' or sub == 'bytt' then
        CreateThread(replaceKiosk)
    elseif sub == 'slett' then
        local pos, best, bestD = GetEntityCoords(cache.ped), nil, 3.0
        for _, k in ipairs(KioskList()) do
            local d = #(pos - k.coords)
            if d < bestD then best, bestD = k, d end
        end
        if not best then return lib.notify({ type = 'error', description = 'Ingen katalogskjerm innen 3 m.' }) end
        if lib.alertDialog({ header = 'Slette katalogskjermen?', content = ('#%d · %s · %s%s'):format(best.id, best.dealer, best.model, best.hideId and '\n\nDen skjulte propen kommer tilbake.' or ''), cancel = true }) == 'confirm' then
            local r = lib.callback.await('shift_bilforhandler:removeKiosk', false, best.id)
            lib.notify({ type = r and r.ok and 'success' or 'error', description = r and r.ok and 'Slettet.' or (r and r.error or 'Feilet.') })
        end
    elseif sub == 'tekstur' and args[2] and args[3] then
        KioskTestTexture(args[2], args[3], tonumber(args[4]), tonumber(args[5]), 90)
        lib.notify({ type = 'inform', title = 'Teksturtest', description = ('%s / %s vises som rutenett i 90 s. Ser du tall på skjermen, er det riktig tekstur.'):format(args[2], args[3]), duration = 9000 })
    else
        lib.notify({ type = 'inform', title = '/forskjerm', description = 'erstatt · slett · tekstur <txd> <txn>', duration = 8000 })
    end
end, false)

-- ---------------------------------------------------------------------------
-- Utstillingsplasser
-- ---------------------------------------------------------------------------
RegisterCommand('forshowroom', function(_, args)
    if not allowed() then return end
    local sub = args[1]
    local c, h = GetEntityCoords(cache.ped), GetEntityHeading(cache.ped)
    if cache.vehicle then c, h = GetEntityCoords(cache.vehicle), GetEntityHeading(cache.vehicle) end
    if sub == 'plasser' then
        local dealers, default = dealerOptions(c)
        local input = lib.inputDialog('Ny utstillingsplass', {
            { type = 'select', label = 'Forhandler', options = dealers, default = default, required = true },
            { type = 'checkbox', label = 'Dreieskive (bilen snurrer)' },
        })
        if not input then return end
        -- Bilen settes på bakken der du står; sitter du i en bil, brukes den plassen.
        local z = c.z - (cache.vehicle and 0.0 or 1.0)
        local r = lib.callback.await('shift_bilforhandler:addSpot', false, input[1], vec4(c.x, c.y, z, h), input[2] == true)
        lib.notify({ type = r and r.ok and 'success' or 'error', title = 'Showroom', description = r and r.ok and 'Plassen er lagt til. Velg bil i appen under Showroom.' or (r and r.error or 'Feilet.') })
    elseif sub == 'slett' then
        local r = lib.callback.await('shift_bilforhandler:removeSpot', false, c)
        lib.notify({ type = r and r.ok and 'success' or 'error', title = 'Showroom', description = r and r.ok and 'Plassen er fjernet.' or (r and r.error or 'Feilet.') })
    else
        lib.notify({ type = 'inform', title = '/forshowroom', description = 'plasser · slett', duration = 6000 })
    end
end, false)

-- ---------------------------------------------------------------------------
-- Hengeren (tr2): kalibrering av de seks plassene (Config.TrailerSlots)
-- ---------------------------------------------------------------------------
-- En lokal testhenger settes foran deg med en testbil på hver plass. Endringene
-- gjelder med en gang hos deg (også ekte importer); [C] kopierer plassene, som limes
-- inn i shared/config.lua (så gjelder de for alle etter restart).
local editor = nil
local TEST_MODEL = joaat('sultan')
local BONES = { 'boot', 'bonnet', 'door_dside_f', 'door_pside_f', 'door_dside_r', 'door_pside_r',
    'misc_a', 'misc_b', 'misc_c', 'misc_d', 'misc_e', 'misc_f', 'misc_g', 'misc_h', 'extra_1', 'extra_2', 'extra_3' }
local KEYS = { [157] = 1, [158] = 2, [160] = 3, [164] = 4, [165] = 5, [159] = 6 }
local BLOCK = { 10, 11, 14, 15, 16, 17, 24, 25, 26, 29, 37, 44, 45, 140, 141, 142, 157, 158, 159, 160, 161, 162, 163, 164, 165, 172, 173, 174, 175, 199, 200 }

local function editorCleanup()
    if not editor then return end
    for _, car in pairs(editor.cars) do if DoesEntityExist(car) then DeleteEntity(car) end end
    if DoesEntityExist(editor.trailer) then DeleteEntity(editor.trailer) end
    editor = nil
    lib.hideTextUI()
end

local function shutInstantly(trailer)
    for door = 0, 7 do if GetIsDoorValid(trailer, door) then SetVehicleDoorShut(trailer, door, true) end end
end

local function placeCars()
    for i, slot in ipairs(Config.TrailerSlots) do
        local car = editor.cars[i]
        if car and DoesEntityExist(car) then
            AttachToSlot(car, editor.trailer, slot)
            SetEntityCollision(car, false, false)
            SetEntityAlpha(car, i == editor.sel and 255 or 130, false)
        end
    end
end

--- Plassen får faste tall (offset) første gang den flyttes.
local function editable(i)
    local slot = Config.TrailerSlots[i]
    if not slot.offset then slot.offset = TrailerSlotPoint(editor.trailer, slot) end
    return slot
end

local function slotLine(slot)
    local o = TrailerSlotPoint(editor.trailer, slot)
    return ('{ offset = vec3(%s, %s, %s), pitch = %s%s },'):format(('%.3f'):format(o.x), ('%.3f'):format(o.y), ('%.3f'):format(o.z), ('%.1f'):format(slot.pitch or 0.0), slot.bone and (", bone = '%s'"):format(slot.bone) or '')
end

local function copySlots()
    local lines = { 'Config.TrailerSlots = {' }
    for i, slot in ipairs(Config.TrailerSlots) do lines[#lines + 1] = '    ' .. slotLine(slot) .. ' -- ' .. i end
    lines[#lines + 1] = '}'
    lib.setClipboard(table.concat(lines, '\n'))
    lib.notify({ type = 'success', title = 'Hengerplasser', description = 'Kopiert. Lim inn over Config.TrailerSlots i shared/config.lua.', duration = 8000 })
end

--- Bytt bein for plassen: bilen blir stående der den står (rampen lukkes først).
local function cycleBone(i)
    local trailer = editor.trailer
    shutInstantly(trailer)
    editor.ramp = false
    local slot = editable(i)
    local found = { false }
    for _, name in ipairs(BONES) do
        if GetEntityBoneIndexByName(trailer, name) ~= -1 then found[#found + 1] = name end
    end
    local cur = 1
    for k, name in ipairs(found) do if name == (slot.bone or false) then cur = k end end
    local _, oldLocal = TrailerSlotBone(trailer, slot)
    slot.bone = found[cur % #found + 1] or nil
    local _, newLocal = TrailerSlotBone(trailer, slot)
    slot.offset = slot.offset + oldLocal - newLocal
    if #found == 1 then lib.notify({ type = 'error', description = 'Hengeren har ingen av de kjente beina (dører/misc).' }) end
end

local function drawLabel(pos, text, selected)
    SetDrawOrigin(pos.x, pos.y, pos.z, 0)
    SetTextFont(4)
    SetTextScale(0.0, selected and 0.6 or 0.42)
    SetTextColour(255, selected and 200 or 255, selected and 60 or 255, 255)
    SetTextOutline()
    SetTextCentre(true)
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(0.0, 0.0)
    ClearDrawOrigin()
end

local function startEditor()
    local tmodel = joaat(Config.Import.trailer)
    if not lib.requestModel(tmodel, 10000) or not lib.requestModel(TEST_MODEL, 10000) then return end
    local ped = cache.ped
    local h = GetEntityHeading(ped)
    local pos = GetOffsetFromEntityInWorldCoords(ped, 0.0, 12.0, 0.0)
    local trailer = CreateVehicle(tmodel, pos.x, pos.y, pos.z + 1.0, h + 90.0, false, false)
    SetVehicleOnGroundProperly(trailer)
    FreezeEntityPosition(trailer, true)
    SetEntityInvincible(trailer, true)
    editor = { trailer = trailer, cars = {}, sel = 1, ramp = false, text = nil }
    for i = 1, #Config.TrailerSlots do
        local car = CreateVehicle(TEST_MODEL, pos.x, pos.y, pos.z + 5.0 + i * 3.0, h, false, false)
        SetEntityInvincible(car, true)
        editor.cars[i] = car
    end
    SetModelAsNoLongerNeeded(tmodel)
    SetModelAsNoLongerNeeded(TEST_MODEL)
    placeCars()

    local repeatAt = {}
    local function held(control)
        if IsDisabledControlJustPressed(0, control) then repeatAt[control] = GetGameTimer() + 350 return true end
        if IsDisabledControlPressed(0, control) and GetGameTimer() >= (repeatAt[control] or math.huge) then repeatAt[control] = GetGameTimer() + 60 return true end
        return false
    end

    CreateThread(function()
        while editor and editor.trailer == trailer do
            for _, c in ipairs(BLOCK) do DisableControlAction(0, c, true) end
            local changed = false
            for control, i in pairs(KEYS) do
                if IsDisabledControlJustPressed(0, control) and Config.TrailerSlots[i] then editor.sel = i changed = true end
            end
            local fine = IsControlPressed(0, 21)
            local step, rot = fine and 0.01 or 0.05, fine and 0.25 or 1.0
            local d = vec3(0.0, 0.0, 0.0)
            if held(172) then d = d + vec3(0.0, step, 0.0) end
            if held(173) then d = d + vec3(0.0, -step, 0.0) end
            if held(175) then d = d + vec3(step, 0.0, 0.0) end
            if held(174) then d = d + vec3(-step, 0.0, 0.0) end
            if held(10) then d = d + vec3(0.0, 0.0, step) end
            if held(11) then d = d + vec3(0.0, 0.0, -step) end
            if #d > 0.0 then local slot = editable(editor.sel) slot.offset = slot.offset + d changed = true end
            if IsDisabledControlJustPressed(0, 15) then local slot = editable(editor.sel) slot.pitch = (slot.pitch or 0.0) + rot changed = true end
            if IsDisabledControlJustPressed(0, 14) then local slot = editable(editor.sel) slot.pitch = (slot.pitch or 0.0) - rot changed = true end
            if IsDisabledControlJustPressed(0, 29) then cycleBone(editor.sel) changed = true end
            if IsDisabledControlJustPressed(0, 45) then
                editor.ramp = not editor.ramp
                ApplyTrailerRamp(trailer, editor.ramp)
            end
            if IsDisabledControlJustPressed(0, 26) then copySlots() end
            if IsControlJustPressed(0, 177) then editorCleanup() break end
            if changed then placeCars() end

            for i, car in pairs(editor.cars) do
                if DoesEntityExist(car) then
                    local _, max = GetModelDimensions(TEST_MODEL)
                    drawLabel(GetOffsetFromEntityInWorldCoords(car, 0.0, 0.0, max.z + 0.4), tostring(i), i == editor.sel)
                end
            end
            local slot = Config.TrailerSlots[editor.sel]
            local o = TrailerSlotPoint(trailer, slot)
            local text = ('**Plass %d**  ·  bein: %s  ·  x %.2f  y %.2f  z %.2f  ·  vinkel %.1f°  \n[1–6] Plass · [Piler] Flytt · [PgUp/PgDn] Opp/ned · [Hjul] Vinkel · [Shift] Fint  \n[B] Bein (følg rampen) · [R] Rampe %s · [C] Kopier · [Backspace] Ferdig')
                :format(editor.sel, slot.bone or 'ingen (hengeren)', o.x, o.y, o.z, slot.pitch or 0.0, editor.ramp and 'opp' or 'ned')
            if text ~= editor.text then editor.text = text lib.showTextUI(text, { position = 'top-center' }) end
            Wait(0)
        end
    end)
end

RegisterCommand('forhenger', function()
    if not allowed() then return end
    if editor then return editorCleanup() end
    startEditor()
end, false)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() then editorCleanup() end
end)
