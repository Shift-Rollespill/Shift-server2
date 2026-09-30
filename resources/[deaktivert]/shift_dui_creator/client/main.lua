local placements = {}
local editor = nil
local picking = nil
local placingProp = nil
local previewPanel = nil
local resourceName = GetCurrentResourceName()
local permitted = false
local managedProps = {}

local function notify(message, kind)
    if GetResourceState('ox_lib') == 'started' then
        exports.ox_lib:notify({ description = message, type = kind or 'inform' })
        return
    end
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(message)
    EndTextCommandThefeedPostTicker(false, false)
end

local function hasPermission()
    return permitted
end

local function normalize(value)
    local length = math.sqrt(value.x * value.x + value.y * value.y + value.z * value.z)
    if length < 0.00001 then return vec3(0.0, 0.0, 1.0) end
    return vec3(value.x / length, value.y / length, value.z / length)
end

local function cross(left, right)
    return vec3(
        left.y * right.z - left.z * right.y,
        left.z * right.x - left.x * right.z,
        left.x * right.y - left.y * right.x
    )
end

local function rotationToDirection(rotation)
    local z = math.rad(rotation.z)
    local x = math.rad(rotation.x)
    local horizontal = math.abs(math.cos(x))
    return vec3(-math.sin(z) * horizontal, math.cos(z) * horizontal, math.sin(x))
end

local function cameraRaycast(distance, ignoredEntity)
    local origin = GetFinalRenderedCamCoord()
    local direction = rotationToDirection(GetFinalRenderedCamRot(2))
    local destination = origin + direction * distance
    local handle = StartShapeTestRay(origin.x, origin.y, origin.z, destination.x, destination.y, destination.z, -1, ignoredEntity or PlayerPedId(), 7)
    local _, hit, endCoords, surfaceNormal, entity = GetShapeTestResult(handle)
    return hit == 1, endCoords, normalize(surfaceNormal), entity
end

local function vecTable(value)
    return { x = value.x + 0.0, y = value.y + 0.0, z = value.z + 0.0 }
end

local function toVec(value, fallback)
    if type(value) ~= 'table' then return fallback end
    return vec3(value.x + 0.0, value.y + 0.0, value.z + 0.0)
end

local function panelUrl()
    return ('nui://%s/html/preview.html'):format(resourceName)
end

local function destroyPreview()
    if previewPanel then
        pcall(function() exports['cr-3dnui']:DestroyPanel(previewPanel) end)
        previewPanel = nil
    end
end

local function createPreview()
    destroyPreview()
    local ok, panelOrError = pcall(function()
        return exports['cr-3dnui']:CreatePanel({
            url = panelUrl(),
            resW = editor.resW,
            resH = editor.resH,
            pos = editor.pos,
            normal = editor.normal,
            up = editor.up,
            width = editor.width,
            height = editor.height,
            faceCamera = true,
            zOffset = 0.001,
            enabled = true
        })
    end)
    if not ok or not panelOrError then
        notify('3D-DUI-biblioteket er ikke klart. Restart cr-3dnui og prøv igjen.', 'error')
        return false
    end
    previewPanel = panelOrError
    return true
end

local function updatePreview()
    if not previewPanel then createPreview() return end
    exports['cr-3dnui']:SetPanelTransform(previewPanel, editor.pos, editor.normal)
    exports['cr-3dnui']:SetPanelSize(previewPanel, editor.width, editor.height)
end

local function sendEditorState()
    SendNUIMessage({
        action = 'editor',
        payload = {
            id = editor.id,
            width = editor.width,
            height = editor.height,
            step = editor.step,
            fine = editor.fine,
            model = editor.model,
            pos = vecTable(editor.pos),
            normal = vecTable(editor.normal)
        }
    })
end

local function stopEditor(saved)
    local spawnedEntity = (editor and editor.spawnedEntity) or (picking and picking.spawned and picking.entity)
    local spawnedId = (editor and editor.id) or (picking and picking.id)
    if not saved and spawnedEntity and DoesEntityExist(spawnedEntity) then
        DeleteEntity(spawnedEntity)
        if spawnedId then managedProps[spawnedId] = nil end
    end
    destroyPreview()
    SendNUIMessage({ action = 'close' })
    editor = nil
    picking = nil
    if saved then notify('DUI-plasseringen ble lagret.', 'success') end
end

local function stopPropPlacement(keepEntity)
    if not placingProp then return end
    if not keepEntity and DoesEntityExist(placingProp.entity) then DeleteEntity(placingProp.entity) end
    placingProp = nil
    SendNUIMessage({ action = 'close' })
end

local function saveEditor()
    if not editor then return end
    local payload = {
        id = editor.id,
        pos = vecTable(editor.pos),
        normal = vecTable(editor.normal),
        up = vecTable(editor.up),
        width = editor.width,
        height = editor.height,
        resW = editor.resW,
        resH = editor.resH,
        model = editor.model,
        entityType = editor.entityType,
        prop = editor.prop,
        -- Markerer at pos/normal er en ekte skjermflate, ikke bare
        -- prop-koordinater fra teksturerstatning.
        surface = true
    }
    placements[editor.id] = payload
    TriggerServerEvent('shift_dui_creator:save', payload)
    stopEditor(true)
end

local function beginEditor(id, hitCoords, surfaceNormal, entity)
    local camera = GetFinalRenderedCamCoord()
    if ((camera - hitCoords).x * surfaceNormal.x + (camera - hitCoords).y * surfaceNormal.y + (camera - hitCoords).z * surfaceNormal.z) < 0.0 then
        surfaceNormal = surfaceNormal * -1.0
    end

    local worldUp = vec3(0.0, 0.0, 1.0)
    if math.abs(surfaceNormal.z) > 0.96 then worldUp = vec3(0.0, 1.0, 0.0) end
    local right = normalize(cross(worldUp, surfaceNormal))
    local up = normalize(cross(surfaceNormal, right))
    -- Gjenbruk bare en tidligere flate. En teksturerstatnings-plassering har
    -- prop-koordinater som pos og en standard-normal, og ville plassert
    -- flaten feil.
    local existing = placements[id]
    if existing and existing.surface ~= true then existing = nil end

    local spawnedProp = picking and picking.spawned == true
    editor = {
        id = id,
        pos = existing and toVec(existing.pos, hitCoords) or (hitCoords + surfaceNormal * Config.SurfaceOffset),
        normal = existing and toVec(existing.normal, surfaceNormal) or surfaceNormal,
        up = existing and toVec(existing.up, up) or up,
        width = existing and existing.width or Config.DefaultWidth,
        height = existing and existing.height or Config.DefaultHeight,
        resW = existing and existing.resW or Config.DefaultResolution.width,
        resH = existing and existing.resH or Config.DefaultResolution.height,
        model = entity and entity ~= 0 and GetEntityModel(entity) or 0,
        entityType = entity and entity ~= 0 and GetEntityType(entity) or 0,
        fine = true,
        step = Config.FineStep,
        prop = spawnedProp and {
            model = GetEntityModel(entity),
            coords = vecTable(GetEntityCoords(entity)),
            heading = GetEntityHeading(entity)
        } or nil,
        spawnedEntity = spawnedProp and entity or nil
    }

    if spawnedProp then managedProps[id] = entity end

    createPreview()
    sendEditorState()
    picking = nil
end

local function startPicking(id, requiredEntity, spawned)
    if not hasPermission() then notify('Du mangler tilgang til DUI-creatoren.', 'error') return end
    if editor then stopEditor(false) end
    picking = { id = id, entity = requiredEntity, spawned = spawned == true }
    SendNUIMessage({ action = 'picking', payload = { id = id } })
end

function OpenCreator(id)
    startPicking(id or ('dui_%d'):format(GetGameTimer()))
end
exports('OpenCreator', OpenCreator)
exports('GetPlacement', function(id) return placements[id] end)
exports('GetPlacements', function() return placements end)

local function syncManagedProp(id, data)
    local current = managedProps[id]
    if current and DoesEntityExist(current) and data and data.prop and GetEntityModel(current) ~= tonumber(data.prop.model) then
        DeleteEntity(current)
        managedProps[id] = nil
        current = nil
    end
    if current and DoesEntityExist(current) and (not data or not data.prop) then
        DeleteEntity(current)
        managedProps[id] = nil
    end
    if not data or not data.prop or (current and DoesEntityExist(current)) then return end

    local prop = data.prop
    local hash = tonumber(prop.model)
    if not hash or not prop.coords then return end
    RequestModel(hash)
    local timeout = GetGameTimer() + 5000
    while not HasModelLoaded(hash) and GetGameTimer() < timeout do Wait(0) end
    if not HasModelLoaded(hash) then return end
    local entity = CreateObject(hash, prop.coords.x, prop.coords.y, prop.coords.z, false, false, false)
    SetEntityHeading(entity, prop.heading or 0.0)
    FreezeEntityPosition(entity, true)
    SetModelAsNoLongerNeeded(hash)
    managedProps[id] = entity
end

RegisterNetEvent('shift_dui_creator:sync', function(data, isAllowed)
    placements = data or {}
    permitted = isAllowed == true
    for id, placement in pairs(placements) do syncManagedProp(id, placement) end
end)
RegisterNetEvent('shift_dui_creator:permission', function(isAllowed) permitted = isAllowed == true end)
RegisterNetEvent('shift_dui_creator:placementUpdated', function(id, data)
    placements[id] = data or nil
    syncManagedProp(id, data)
end)

RegisterCommand(Config.Command, function(_, args)
    OpenCreator(args[1] or 'shift_bilkjop:politi')
end, false)

RegisterCommand(Config.ListCommand, function()
    local count = 0
    for id in pairs(placements) do print(('[shift_dui_creator] %s'):format(id)) count = count + 1 end
    notify(('Fant %d lagrede DUI-plasseringer. Se F8-konsollen.'):format(count))
end, false)

RegisterCommand(Config.DeleteCommand, function(_, args)
    if not hasPermission() or not args[1] then return end
    TriggerServerEvent('shift_dui_creator:delete', args[1])
end, false)

RegisterCommand(Config.PropCommand, function(_, args)
    if not hasPermission() then notify('Du mangler tilgang til DUI-creatoren.', 'error') return end

    local presetName = (args[1] or 'laptop'):lower()
    local preset = Config.PropPresets[presetName]
    if not preset then
        -- Godta også et modellnavn direkte, f.eks. /duiprop vw_prop_vw_trailer_monitor_01
        for _, candidate in pairs(Config.PropPresets) do
            if candidate.model:lower() == presetName then preset = candidate break end
        end
    end
    if not preset and IsModelInCdimage(joaat(presetName)) then
        preset = { label = presetName, model = presetName, mode = 'surface' }
    end
    if not preset then
        local names = {}
        for name in pairs(Config.PropPresets) do names[#names + 1] = name end
        table.sort(names)
        notify(('Ukjent prop: %s. Bruk en av: %s, eller et gyldig modellnavn.'):format(presetName, table.concat(names, ', ')), 'error')
        return
    end

    local dealerKey = args[2]
    local dealerJob
    local dealerLabel
    if not dealerKey and GetResourceState('shift_bilkjop') == 'started' then
        local ok, options = pcall(function() return exports['shift_bilkjop']:GetDuiDealerOptions() end)
        if ok and options and #options > 0 then
            local selectOptions = {}
            for _, option in ipairs(options) do
                selectOptions[#selectOptions + 1] = {
                    value = option.key,
                    label = ('%s (%s)'):format(option.label, option.job or 'offentlig')
                }
            end
            local input = lib.inputDialog('Velg bilutsalg for skjermen', {
                { type = 'select', label = 'Bilutsalg / jobb', options = selectOptions, required = true }
            })
            if not input then return end
            dealerKey = input[1]
        end
    end
    dealerKey = dealerKey or 'politi'
    if dealerKey:sub(1, 14) == 'shift_bilkjop:' then dealerKey = dealerKey:sub(15) end

    if GetResourceState('shift_bilkjop') == 'started' then
        local ok, options = pcall(function() return exports['shift_bilkjop']:GetDuiDealerOptions() end)
        if ok then
            for _, option in ipairs(options or {}) do
                if option.key == dealerKey then
                    dealerJob = option.job
                    dealerLabel = option.label
                    break
                end
            end
        end
    end

    local hash = joaat(preset.model)
    RequestModel(hash)
    local timeout = GetGameTimer() + 5000
    while not HasModelLoaded(hash) and GetGameTimer() < timeout do Wait(0) end
    if not HasModelLoaded(hash) then notify('Kunne ikke laste skjermpropen.', 'error') return end

    if placingProp then stopPropPlacement(false) end
    if editor then stopEditor(false) end

    local ped = PlayerPedId()
    local coords = GetOffsetFromEntityInWorldCoords(ped, 0.0, 1.5, 0.0)
    local entity = CreateObject(hash, coords.x, coords.y, coords.z, false, false, false)
    local heading = GetEntityHeading(ped) + 180.0
    SetEntityHeading(entity, heading)
    PlaceObjectOnGroundProperly(entity)
    FreezeEntityPosition(entity, true)
    SetEntityAlpha(entity, 190, false)
    SetEntityCollision(entity, false, false)
    SetModelAsNoLongerNeeded(hash)

    placingProp = {
        id = 'shift_bilkjop:' .. dealerKey,
        dealerKey = dealerKey,
        dealerJob = dealerJob,
        dealerLabel = dealerLabel,
        entity = entity,
        heading = heading,
        zOffset = 0.0,
        label = preset.label,
        mode = preset.mode or 'surface'
    }
    SendNUIMessage({ action = 'placingProp', payload = {
        id = placingProp.id,
        label = preset.label,
        dealer = dealerLabel or dealerKey,
        job = dealerJob
    } })
    notify(('Plasser %s og trykk E. Deretter velger du skjermflaten.'):format(preset.label))
end, false)

CreateThread(function()
    Wait(1000)
    TriggerServerEvent('shift_dui_creator:requestPlacements')
    TriggerServerEvent('shift_dui_creator:requestPermission')

    if Config.TargetEnabled and GetResourceState('ox_target') == 'started' then
        exports.ox_target:addGlobalObject({
            {
                name = 'shift_dui_creator_select',
                label = 'Lag DUI på prop',
                icon = 'fa-solid fa-display',
                distance = Config.TargetDistance,
                canInteract = function() return hasPermission() and not editor end,
                onSelect = function(data)
                    startPicking('dui_' .. tostring(GetGameTimer()), data.entity)
                    notify('Sikt på skjermflaten på propen og trykk E.')
                end
            }
        })
    end
end)

CreateThread(function()
    while true do
        if placingProp then
            Wait(0)
            DisableControlAction(0, 241, true)
            DisableControlAction(0, 242, true)
            local hit, coords = cameraRaycast(Config.MaxRayDistance)
            if hit then
                SetEntityCoordsNoOffset(placingProp.entity, coords.x, coords.y, coords.z, false, false, false)
                PlaceObjectOnGroundProperly(placingProp.entity)
                local grounded = GetEntityCoords(placingProp.entity)
                SetEntityCoordsNoOffset(placingProp.entity, grounded.x, grounded.y, grounded.z + placingProp.zOffset, false, false, false)
                SetEntityHeading(placingProp.entity, placingProp.heading)
            end

            if IsDisabledControlJustPressed(0, 241) then placingProp.heading = placingProp.heading + 5.0 end
            if IsDisabledControlJustPressed(0, 242) then placingProp.heading = placingProp.heading - 5.0 end
            if IsControlPressed(0, 21) and IsControlJustPressed(0, 10) then placingProp.zOffset = placingProp.zOffset + 0.02 end
            if IsControlPressed(0, 21) and IsControlJustPressed(0, 11) then placingProp.zOffset = placingProp.zOffset - 0.02 end

            if hit and IsControlJustPressed(0, 38) then
                local data = placingProp
                ResetEntityAlpha(data.entity)
                SetEntityCollision(data.entity, true, true)
                FreezeEntityPosition(data.entity, true)
                stopPropPlacement(true)
                if data.mode == 'replace_texture' then
                    local propCoords = GetEntityCoords(data.entity)
                    local payload = {
                        id = data.id,
                        dealerKey = data.dealerKey,
                        dealerJob = data.dealerJob,
                        dealerLabel = data.dealerLabel,
                        pos = vecTable(propCoords),
                        normal = { x = 0.0, y = 1.0, z = 0.0 },
                        up = { x = 0.0, y = 0.0, z = 1.0 },
                        width = Config.DefaultWidth,
                        height = Config.DefaultHeight,
                        resW = Config.DefaultResolution.width,
                        resH = Config.DefaultResolution.height,
                        model = GetEntityModel(data.entity),
                        entityType = GetEntityType(data.entity),
                        prop = {
                            model = GetEntityModel(data.entity),
                            coords = vecTable(propCoords),
                            heading = GetEntityHeading(data.entity)
                        },
                        cameraSide = (function()
                            local heading = math.rad(GetEntityHeading(data.entity))
                            local forward = vec3(-math.sin(heading), math.cos(heading), 0.0)
                            local toPlayer = GetEntityCoords(PlayerPedId()) - propCoords
                            return (forward.x * toPlayer.x + forward.y * toPlayer.y) >= 0.0 and 1 or -1
                        end)()
                    }
                    managedProps[data.id] = data.entity
                    placements[data.id] = payload
                    TriggerServerEvent('shift_dui_creator:save', payload)
                    notify('Skjermpropen ble lagret. DUI-en bruker teksturerstatning.', 'success')
                else
                    startPicking(data.id, data.entity, true)
                    notify('Sikt nå på selve skjermglasset og trykk E.')
                end
            elseif IsControlJustPressed(0, 177) or IsControlJustPressed(0, 200) then
                stopPropPlacement(false)
            end
        elseif picking then
            Wait(0)
            local hit, coords, normal, entity = cameraRaycast(Config.MaxRayDistance)
            local valid = hit and (not picking.entity or entity == picking.entity)
            if valid then
                DrawMarker(28, coords.x, coords.y, coords.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.018, 0.018, 0.018, 65, 190, 255, 220, false, false, 2, false, nil, nil, false)
            end
            if valid and IsControlJustPressed(0, 38) then
                beginEditor(picking.id, coords, normal, entity)
            elseif IsControlJustPressed(0, 177) or IsControlJustPressed(0, 200) then
                stopEditor(false)
            end
        elseif editor then
            Wait(0)
            DisableControlAction(0, 24, true)
            DisableControlAction(0, 25, true)
            DisableControlAction(0, 172, true)
            DisableControlAction(0, 173, true)
            DisableControlAction(0, 174, true)
            DisableControlAction(0, 175, true)
            DisableControlAction(0, 241, true)
            DisableControlAction(0, 242, true)

            local right = normalize(cross(editor.up, editor.normal))
            local changed = false
            if IsDisabledControlJustPressed(0, 174) then editor.pos = editor.pos - right * editor.step changed = true end
            if IsDisabledControlJustPressed(0, 175) then editor.pos = editor.pos + right * editor.step changed = true end
            if IsDisabledControlJustPressed(0, 172) then editor.pos = editor.pos + editor.up * editor.step changed = true end
            if IsDisabledControlJustPressed(0, 173) then editor.pos = editor.pos - editor.up * editor.step changed = true end
            local shift = IsControlPressed(0, 21)
            if not shift and IsControlJustPressed(0, 10) then editor.pos = editor.pos + editor.normal * editor.step changed = true end
            if not shift and IsControlJustPressed(0, 11) then editor.pos = editor.pos - editor.normal * editor.step changed = true end
            if IsDisabledControlJustPressed(0, 241) then editor.width = math.min(20.0, editor.width + editor.step * 4.0) changed = true end
            if IsDisabledControlJustPressed(0, 242) then editor.width = math.max(0.05, editor.width - editor.step * 4.0) changed = true end
            if shift and IsControlJustPressed(0, 10) then editor.height = math.min(20.0, editor.height + editor.step * 4.0) changed = true end
            if shift and IsControlJustPressed(0, 11) then editor.height = math.max(0.05, editor.height - editor.step * 4.0) changed = true end
            if IsControlJustPressed(0, 23) then
                editor.fine = not editor.fine
                editor.step = editor.fine and Config.FineStep or Config.CoarseStep
                changed = true
            end
            if IsControlJustPressed(0, 191) then saveEditor() end
            if editor and (IsControlJustPressed(0, 177) or IsControlJustPressed(0, 200)) then stopEditor(false) end

            if editor and changed then updatePreview() sendEditorState() end
        else
            Wait(250)
        end
    end
end)

AddEventHandler('onResourceStop', function(name)
    if name ~= resourceName then return end
    destroyPreview()
    if placingProp and DoesEntityExist(placingProp.entity) then DeleteEntity(placingProp.entity) end
    for _, entity in pairs(managedProps) do
        if DoesEntityExist(entity) then DeleteEntity(entity) end
    end
end)
