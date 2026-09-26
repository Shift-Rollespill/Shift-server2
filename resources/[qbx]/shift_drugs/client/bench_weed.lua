-- Pakkebenk for hasj. Kamera rett ned over bordet - spilleren fryses i ro og
-- styrer i stedet en musepeker som fysisk drar bud-propper over bordflaten
-- og inn i posen. Kontinuerlig: hver gang budCountPerBag bud er lagt i, gis
-- 1x weed_bag og nye bud/pose spawnes automatisk så lenge spilleren har nok
-- av begge - helt til lageret er tomt eller [Esc] trykkes.
local cfg = Config.WeedBench
local stationBusy = {}

local function notifyResult(ok, err)
    if ok then
        lib.notify({ description = ('Du pakket hasjen i %sx pose.'):format(cfg.outputCount), type = 'success' })
    elseif err == 'missing_bud' or err == 'missing_bag' then
        lib.notify({ description = 'Du mangler noe for å pakke.', type = 'error' })
    elseif err == 'inventory_full' then
        lib.notify({ description = 'Du har ikke plass til posen.', type = 'error' })
    elseif err == 'too_far' then
        lib.notify({ description = 'Du er ikke ved benken lenger.', type = 'error' })
    else
        lib.notify({ description = 'Klarte ikke å pakke.', type = 'error' })
    end
end

-- Myk kamera-overgang inn: oppretter et midlertidig kamera som matcher
-- spillerens faktiske gameplay-kamera akkurat nå, og interpolerer fra det til
-- bord-kameraet over camTransitionMs (samme SetCamActiveWithInterp-mønster
-- som allerede finnes proven i denne kodebasens utility_lib). Blokkerer til
-- overgangen er ferdig - bevisst, ikke en feil.
local function transitionCamIn(targetCam)
    local fromCam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    local gameplayCoord = GetGameplayCamCoord()
    local gameplayRot = GetGameplayCamRot(2)
    SetCamCoord(fromCam, gameplayCoord.x, gameplayCoord.y, gameplayCoord.z)
    SetCamRot(fromCam, gameplayRot.x, gameplayRot.y, gameplayRot.z, 2)
    SetCamFov(fromCam, GetGameplayCamFov())

    RenderScriptCams(true, false, 0, true, false)
    SetCamActiveWithInterp(targetCam, fromCam, cfg.camTransitionMs, 1, 1)
    Wait(cfg.camTransitionMs)
    DestroyCam(fromCam, false)
end

-- Myk kamera-overgang ut: samme prinsipp motsatt vei, tilbake til der
-- spillerens gameplay-kamera faktisk er akkurat nå.
local function transitionCamOut(currentCam)
    local toCam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    local gameplayCoord = GetGameplayCamCoord()
    local gameplayRot = GetGameplayCamRot(2)
    SetCamCoord(toCam, gameplayCoord.x, gameplayCoord.y, gameplayCoord.z)
    SetCamRot(toCam, gameplayRot.x, gameplayRot.y, gameplayRot.z, 2)
    SetCamFov(toCam, GetGameplayCamFov())

    SetCamActiveWithInterp(toCam, currentCam, cfg.camTransitionMs, 1, 1)
    Wait(cfg.camTransitionMs)
    RenderScriptCams(false, false, 0, true, false)
    DestroyCam(toCam, false)
end

-- Standard ray-casting punkt-i-polygon-test (verdensrommet, x/y). Brukes til
-- å avgjøre om et tilfeldig prøvet punkt faktisk ligger innenfor den
-- fritt tegnede bud-sonen (Config.WeedBench.budSpawnPolygon).
local function pointInPolygon(px, py, poly)
    local inside = false
    local n = #poly
    local j = n
    for i = 1, n do
        local xi, yi = poly[i].x, poly[i].y
        local xj, yj = poly[j].x, poly[j].y
        if ((yi > py) ~= (yj > py)) and (px < (xj - xi) * (py - yi) / (yj - yi) + xi) then
            inside = not inside
        end
        j = i
    end
    return inside
end

-- Avviser-basert tilfeldig punkt innenfor polygonen: prøver opptil 30 ganger
-- innenfor polygonens "bounding box", faller tilbake til sentroiden hvis alle
-- forsøk feiler (skjer i praksis kun for ekstremt smale/rare former).
local function randomPointInPolygon(poly)
    local minX, maxX, minY, maxY = poly[1].x, poly[1].x, poly[1].y, poly[1].y
    for _, p in ipairs(poly) do
        minX, maxX = math.min(minX, p.x), math.max(maxX, p.x)
        minY, maxY = math.min(minY, p.y), math.max(maxY, p.y)
    end

    for _ = 1, 30 do
        local x = minX + math.random() * (maxX - minX)
        local y = minY + math.random() * (maxY - minY)
        if pointInPolygon(x, y, poly) then return x, y end
    end

    local sx, sy = 0, 0
    for _, p in ipairs(poly) do sx, sy = sx + p.x, sy + p.y end
    return sx / #poly, sy / #poly
end

-- Med kamera rett ned (pitch -89) fra fast høyde over bordet er
-- skjerm->verden en ren lineær skalering basert på kamera-høyde og fov
-- (halvvinkel), IKKE full 3D-unprojeksjon - siden kameraet aldri roterer
-- mens minispillet pågår. Det lokale skjerm-offsettet roteres inn i
-- verdensrommet etter bordets heading (kameraets yaw er satt til den samme).
-- Denne projeksjonen er ikke testet i spillet - se invertDragX/Y i config
-- hvis budden beveger seg feil vei i forhold til musa.
local function screenToTablePoint(tableCenter, tableHeading, surfaceZ)
    local normX = GetControlNormal(0, 239) -- INPUT_CURSOR_X, 0..1
    local normY = GetControlNormal(0, 240) -- INPUT_CURSOR_Y, 0..1

    local halfFovRad = math.rad(cfg.camFov / 2)
    local visibleHalfHeight = cfg.camHeightAboveTable * math.tan(halfFovRad)
    local resX, resY = GetActiveScreenResolution()
    local visibleHalfWidth = visibleHalfHeight * (resX / resY)

    local localX = (normX - 0.5) * 2 * visibleHalfWidth
    local localY = (0.5 - normY) * 2 * visibleHalfHeight
    if cfg.invertDragX then localX = -localX end
    if cfg.invertDragY then localY = -localY end

    local rad = math.rad(tableHeading)
    local worldX = tableCenter.x + localX * math.cos(rad) - localY * math.sin(rad)
    local worldY = tableCenter.y + localX * math.sin(rad) + localY * math.cos(rad)

    -- Klipp innenfor bordflaten, så budden ikke kan dras ut i løse luften.
    local dx, dy = worldX - tableCenter.x, worldY - tableCenter.y
    local dist = math.sqrt(dx * dx + dy * dy)
    if dist > cfg.tableRadius then
        local scale = cfg.tableRadius / dist
        worldX = tableCenter.x + dx * scale
        worldY = tableCenter.y + dy * scale
    end

    return vector3(worldX, worldY, surfaceZ)
end

local function disableSessionControls()
    DisableControlAction(0, 1, true)  -- INPUT_LOOK_LR
    DisableControlAction(0, 2, true)  -- INPUT_LOOK_UD
    DisableControlAction(0, 24, true) -- INPUT_ATTACK (venstreklikk - brukes selv til dra/plukk)
    DisableControlAction(0, 25, true) -- INPUT_AIM
    DisableControlAction(0, 30, true) -- INPUT_MOVE_LR
    DisableControlAction(0, 31, true) -- INPUT_MOVE_UD
    DisableControlAction(0, 140, true)
    DisableControlAction(0, 141, true)
    DisableControlAction(0, 142, true)
    DisableControlAction(0, 257, true)
end

-- Bordmodellens FAKTISKE geometriske senter (GetModelDimensions - ikke
-- nødvendigvis origo/0,0,0 på en custom-redigert modell) pluss en gitt
-- lokal offset, rotert inn i verdensrommet etter bordets heading. Delt
-- mellom selve pakkebenken og /weedbenkeditor så begge alltid regner likt.
local function localOffsetToWorld(rawCenter, tableHeading, dMin, dMax, offset)
    local localX = (dMin.x + dMax.x) / 2 + offset.x
    local localY = (dMin.y + dMax.y) / 2 + offset.y
    local rad = math.rad(tableHeading)
    local cosR, sinR = math.cos(rad), math.sin(rad)
    return vector3(
        rawCenter.x + localX * cosR - localY * sinR,
        rawCenter.y + localX * sinR + localY * cosR,
        rawCenter.z
    )
end

local function runCameraSession(stationIndex, station, tableObj)
    stationBusy[stationIndex] = true

    local tableModel = GetEntityModel(tableObj)
    local rawCenter = GetEntityCoords(tableObj)
    local tableHeading = GetEntityHeading(tableObj)
    local dMin, dMax = GetModelDimensions(tableModel)

    local bagCenter = localOffsetToWorld(rawCenter, tableHeading, dMin, dMax, cfg.bagAreaOffset)
    local camCenter = localOffsetToWorld(rawCenter, tableHeading, dMin, dMax, cfg.camFocusOffset)
    local surfaceZ = rawCenter.z + cfg.tableSurfaceZOffset

    -- Bud-sonen er en polygon tegnet i /weedbenkeditor (lokale x/y-punkter),
    -- transformert til verdensrommet én gang her. Tom/ugyldig polygon (< 3
    -- punkter, f.eks. aldri tegnet ennå) faller tilbake til en liten firkant
    -- rundt bordets faktiske senter, så pakkebenken aldri havner i en
    -- tilstand uten noe gyldig sted å spawne bud.
    local budPolygon = {}
    if #cfg.budSpawnPolygon >= 3 then
        for _, localPoint in ipairs(cfg.budSpawnPolygon) do
            local worldPoint = localOffsetToWorld(rawCenter, tableHeading, dMin, dMax, localPoint)
            budPolygon[#budPolygon + 1] = { x = worldPoint.x, y = worldPoint.y }
        end
    else
        local fallbackCenter = localOffsetToWorld(rawCenter, tableHeading, dMin, dMax, { x = 0.0, y = 0.0 })
        local half = 0.2
        budPolygon = {
            { x = fallbackCenter.x - half, y = fallbackCenter.y - half },
            { x = fallbackCenter.x + half, y = fallbackCenter.y - half },
            { x = fallbackCenter.x + half, y = fallbackCenter.y + half },
            { x = fallbackCenter.x - half, y = fallbackCenter.y + half },
        }
    end

    local ped = cache.ped
    FreezeEntityPosition(ped, true)

    local cam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    SetCamCoord(cam, camCenter.x, camCenter.y, surfaceZ + cfg.camHeightAboveTable)
    SetCamRot(cam, -89.0, 0.0, tableHeading, 2)
    SetCamFov(cam, cfg.camFov)
    transitionCamIn(cam)

    local buds = {} -- [obj] = true
    local bagObj = nil
    local heldBud = nil
    local delivered = 0
    local running = true

    local function despawnBud(obj)
        buds[obj] = nil
        if DoesEntityExist(obj) then DeleteEntity(obj) end
    end

    local function spawnBud()
        local x, y = randomPointInPolygon(budPolygon)
        local obj = CreateObjectNoOffset(cfg.budPropModel, x, y, surfaceZ, false, false, false)
        FreezeEntityPosition(obj, true)
        SetEntityCollision(obj, false, false)
        buds[obj] = true
    end

    local function spawnBag()
        local pos = bagCenter
        bagObj = CreateObjectNoOffset(cfg.bagPropModel, pos.x, pos.y, surfaceZ, false, false, false)
        SetEntityHeading(bagObj, tableHeading)
        FreezeEntityPosition(bagObj, true)
        SetEntityCollision(bagObj, false, false)
    end

    local function refillBudsIfPossible()
        if (exports.ox_inventory:Search('count', cfg.budItem) or 0) < cfg.budCountPerBag then return false end
        if (exports.ox_inventory:Search('count', cfg.bagItem) or 0) < cfg.bagCountPerBag then return false end
        for _ = 1, cfg.budCountPerBag do spawnBud() end
        return true
    end

    -- Blokkerer kort mens "full pose"-modellen vises - en bevisst kort pause
    -- i minispill-løkken, ikke en feil.
    local function flashFilledBag()
        if not bagObj or not DoesEntityExist(bagObj) then return end
        local pos = GetEntityCoords(bagObj)

        DeleteEntity(bagObj)
        lib.requestModel(cfg.filledBagPropModel)
        local filled = CreateObjectNoOffset(cfg.filledBagPropModel, pos.x, pos.y, pos.z, false, false, false)
        SetEntityHeading(filled, tableHeading)
        FreezeEntityPosition(filled, true)
        SetModelAsNoLongerNeeded(cfg.filledBagPropModel)

        Wait(cfg.filledBagFlashMs)

        if DoesEntityExist(filled) then DeleteEntity(filled) end
        spawnBag()
    end

    local function endSession()
        running = false
        lib.hideTextUI()
        for obj in pairs(buds) do despawnBud(obj) end
        if heldBud and DoesEntityExist(heldBud) then DeleteEntity(heldBud) end
        if bagObj and DoesEntityExist(bagObj) then DeleteEntity(bagObj) end
        transitionCamOut(cam)
        DestroyCam(cam, false)
        FreezeEntityPosition(ped, false)
        -- BUG (funnet i kodegjennomgang): denne ble tidligere satt til false
        -- FØRST, før den ~1200ms blokkerende kamera-overgangen ut. Spilleren
        -- kunne da i teorien trykke "Pakk hasj" igjen midt i overgangen og
        -- starte en ny økt oppå den gamle som fortsatt ryddet opp. Flyttet
        -- til slutt av opprydningen.
        stationBusy[stationIndex] = false
    end

    lib.requestModel(cfg.budPropModel)
    lib.requestModel(cfg.bagPropModel)
    spawnBag()

    if not refillBudsIfPossible() then
        -- Skal normalt ikke skje (tryStartBench sjekker allerede før kameraet
        -- starter), men behold som sikkerhetsnett.
        endSession()
        return
    end

    SetModelAsNoLongerNeeded(cfg.budPropModel)
    SetModelAsNoLongerNeeded(cfg.bagPropModel)

    lib.showTextUI('Klikk og dra bud til posen   [Esc] Avslutt', { position = 'top-center', icon = 'fa-solid fa-hand-sparkles' })

    CreateThread(function()
        while running do
            SetMouseCursorActiveThisFrame()
            disableSessionControls()

            local cursorPoint = screenToTablePoint(camCenter, tableHeading, surfaceZ)

            if heldBud then
                SetEntityCoords(heldBud, cursorPoint.x, cursorPoint.y, cursorPoint.z)

                if IsDisabledControlJustReleased(0, 24) then -- slipp venstreklikk
                    local depositing = bagObj and DoesEntityExist(bagObj)
                        and #(GetEntityCoords(heldBud) - GetEntityCoords(bagObj)) <= cfg.depositRadius

                    if depositing then
                        DeleteEntity(heldBud)
                        heldBud = nil
                        delivered += 1

                        if delivered >= cfg.budCountPerBag then
                            flashFilledBag()
                            local ok, err = lib.callback.await('shift_drugs:server:packWeedBench', false)
                            notifyResult(ok, err)
                            delivered = 0

                            if not (ok and running and refillBudsIfPossible()) then
                                endSession()
                                return
                            end
                        end
                    else
                        FreezeEntityPosition(heldBud, true)
                        buds[heldBud] = true
                        heldBud = nil
                    end
                end
            elseif IsDisabledControlJustPressed(0, 24) then -- venstreklikk: plukk opp nærmeste bud
                local nearest, nearestDist = nil, cfg.pickupRadius
                for obj in pairs(buds) do
                    local d = #(GetEntityCoords(obj) - cursorPoint)
                    if d < nearestDist then
                        nearest, nearestDist = obj, d
                    end
                end
                if nearest then
                    buds[nearest] = nil
                    FreezeEntityPosition(nearest, false)
                    heldBud = nearest
                end
            end

            if IsControlJustPressed(0, 200) then -- Esc: avslutt når som helst
                endSession()
                return
            end

            Wait(0)
        end
    end)
end

local function tryStartBench(stationIndex, station, tableObj)
    if stationBusy[stationIndex] then
        lib.notify({ description = 'Denne benken er allerede i bruk.', type = 'error' })
        return
    end

    if (exports.ox_inventory:Search('count', cfg.budItem) or 0) < cfg.budCountPerBag then
        lib.notify({ description = 'Du mangler noe for å bruke benken.', type = 'warning' })
        return
    end

    if (exports.ox_inventory:Search('count', cfg.bagItem) or 0) < cfg.bagCountPerBag then
        lib.notify({ description = 'Du mangler noe for å bruke benken.', type = 'warning' })
        return
    end

    runCameraSession(stationIndex, station, tableObj)
end

-- Dekor (vekt, pottestabel) er bakt inn direkte i den custom-redigerte
-- bordmodellen (resources/[qbx]/shift_props/stream/bkr_prop_weed_table_01a.ydr,
-- overstyrer vanilla-modellen med samme navn) - ingen separate dekor-propper
-- spawnes av scriptet lenger.
CreateThread(function()
    local model = cfg.propModel
    lib.requestModel(model)

    for i, station in ipairs(cfg.stations) do
        local obj = CreateObject(model, station.x, station.y, station.z, false, false, false)
        SetEntityHeading(obj, station.w or 0.0)
        FreezeEntityPosition(obj, true)
        SetEntityAsMissionEntity(obj, true, true)

        exports.ox_target:addLocalEntity(obj, {
            {
                name = 'shift_drugs_weedbench_' .. i,
                label = 'Pakk hasj',
                icon = 'fa-solid fa-hand-sparkles',
                distance = 2.0,
                onSelect = function()
                    tryStartBench(i, station, obj)
                end,
            },
        })
    end

    SetModelAsNoLongerNeeded(model)
end)
