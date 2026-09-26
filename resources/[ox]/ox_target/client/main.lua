if not lib.checkDependency('ox_lib', '3.30.0', true) then return end

lib.locale()

local utils = require 'client.utils'
local state = require 'client.state'
local api = require 'client.api'
local options = api.getTargetOptions()

require 'client.debug'
require 'client.defaults'
require 'client.compat.qtarget'

local SendNuiMessage = SendNuiMessage
local GetEntityCoords = GetEntityCoords
local GetEntityType = GetEntityType
local HasEntityClearLosToEntity = HasEntityClearLosToEntity
local GetEntityBoneIndexByName = GetEntityBoneIndexByName
local GetEntityBonePosition_2 = GetEntityBonePosition_2
local GetEntityModel = GetEntityModel
local IsDisabledControlJustPressed = IsDisabledControlJustPressed
local DisableControlAction = DisableControlAction
local DisablePlayerFiring = DisablePlayerFiring
local GetModelDimensions = GetModelDimensions
local GetOffsetFromEntityInWorldCoords = GetOffsetFromEntityInWorldCoords
local GetScreenCoordFromWorldCoord = GetScreenCoordFromWorldCoord
local currentTarget = {}
local currentMenu
local menuChanged
local menuHistory = {}
local nearbyZones

-- Toggle ox_target, instead of holding the hotkey
local toggleHotkey = GetConvarInt('ox_target:toggleHotkey', 0) == 1
local debug = GetConvarInt('ox_target:debug', 0) == 1
local vec0 = vec3(0, 0, 0)

-- Raycast-hit VEHICLES only (addGlobalVehicle, e.g. bones-restricted repair
-- options) - restored deliberately narrow, not the full pre-v2 raycast flow
-- (peds/objects/models/global still have no v2 UI at all). Written by
-- startTargeting()'s own outer loop below (only runs while holding target),
-- read by the always-on marker thread further down - guarded there by
-- state.isActive() so a stale value never lingers after releasing the key.
local raycastVehicleOption, raycastVehicleEntity, raycastVehicleCoords
local targetingRunning = false

-- Resolve one fixed point on the vehicle. The raycast determines which
-- interaction is available, but must never position its visible marker.
local function getVehiclePromptCoords(option, entity)
    if option.anchorCoords then
        local success, coords = pcall(option.anchorCoords, entity)
        if success and coords then return coords end
    end

    local boneNames = option.anchorBone
    if boneNames then
        if type(boneNames) == 'string' then boneNames = { boneNames } end

        for i = 1, #boneNames do
            local boneId = GetEntityBoneIndexByName(entity, boneNames[i])
            if boneId ~= -1 then return GetEntityBonePosition_2(entity, boneId) end
        end
    end

    local min, max = GetModelDimensions(GetEntityModel(entity))
    return GetOffsetFromEntityInWorldCoords(entity,
        (min.x + max.x) * 0.5, (min.y + max.y) * 0.5, (min.z + max.z) * 0.5)
end

-- v2 NUI: max distance (metres, player to zone/prop coords) at which a
-- target zone or registered prop shows its marker, independent of aim.
local MARKER_DISTANCE = 5.0

-- Distance-based markers skip the full raycast-oriented shouldHide (no
-- entity/bone/offset context to check there), but must still respect
-- group/item restrictions - otherwise a marker would show and fire options
-- the player isn't actually allowed to use.
---@param optionList OxTargetOption[]
---@return OxTargetOption?
local function firstAllowedOption(optionList)
    for i = 1, #optionList do
        local option = optionList[i]
        local blocked = (option.groups and not utils.hasPlayerGotGroup(option.groups))
            or (option.items and not utils.hasPlayerGotItems(option.items, option.anyItem))

        if not blocked then
            return option
        end
    end
end

---@class OxTargetMarker
---@field kind 'zone' | 'entity'
---@field id number
---@field coords vector3
---@field option OxTargetOption

-- Shared by both the always-on native sprite thread and the state.isActive()
-- -gated NUI "E" prompt thread below - one place deciding which zones/
-- registered props currently qualify, so the two never disagree about it.
---@param playerCoords vector3
---@return OxTargetMarker[]
local function scanNearbyMarkers(playerCoords)
    local results = {}
    local n = 0

    local scannedZones = lib.zones.getNearbyZones()

    for i = 1, #scannedZones do
        local zone = scannedZones[i]

        -- A flat distance-to-zone.coords check only works for small zones -
        -- zone.coords is the shape's center (or centroid for a poly zone),
        -- so a player standing inside a large box/poly zone can easily be
        -- much further than MARKER_DISTANCE from that center point and
        -- never qualify. zone:contains() is shape-aware (box/poly/sphere
        -- all implement it) and correctly answers "is the player actually
        -- in this zone" regardless of its size - checked first, with the
        -- flat distance kept as an OR fallback for right-at-the-edge cases.
        if zone.options and (zone:contains(playerCoords) or #(zone.coords - playerCoords) <= MARKER_DISTANCE) then
            local option = firstAllowedOption(zone.options)

            if option then
                n += 1
                results[n] = { kind = 'zone', id = zone.id, coords = zone.coords, option = option }
            end
        end
    end

    local nearbyEntities = api.getNearbyLocalEntities(playerCoords, MARKER_DISTANCE)

    for i = 1, #nearbyEntities do
        local entry = nearbyEntities[i]
        local option = firstAllowedOption(entry.options)

        if option then
            n += 1
            results[n] = { kind = 'entity', id = entry.entity, coords = GetEntityCoords(entry.entity), option = option }
        end
    end

    return results
end

-- Always-on NUI marker updates ("vises hele tiden" - shows all the time,
-- not gated by holding the target key at all). hasNearbyMarkers is read by
-- startTargeting()'s own thread below for NUI-focus gating.
local hasNearbyMarkers = false

CreateThread(function()
    while true do
        local playerCoords = GetEntityCoords(cache.ped)
        local nearby = scanNearbyMarkers(playerCoords)
        local nuiMarkers = {}
        local n = 0

        for i = 1, #nearby do
            local marker = nearby[i]
            local onScreen, sx, sy = GetScreenCoordFromWorldCoord(marker.coords.x, marker.coords.y, marker.coords.z)

            if onScreen then
                n += 1
                local prefix = marker.kind == 'zone' and 'zone' or 'entity'
                nuiMarkers[n] = {
                    id = ('%s:%s'):format(prefix, marker.id),
                    x = sx,
                    y = sy,
                    label = marker.option.label,
                    -- Opt-in per-option: no ring/marker ever shown, just the
                    -- "E <label>" prompt directly once in range and the
                    -- player is holding the target key - set via a plain
                    -- `promptOnly = true` field on the option table passed
                    -- to addBoxZone/addSphereZone/addPolyZone/addLocalEntity
                    -- (no separate export needed - it's just another option
                    -- field, same as `groups`/`items`/`distance`).
                    promptOnly = marker.option.promptOnly == true,
                }
            end
        end

        -- Raycast-hit vehicle (addGlobalVehicle, e.g. bones-restricted
        -- repair options) - only while actively holding the target key
        -- (state.isActive()), guarding against a stale raycastVehicle*
        -- value lingering after the key is released. No ring - shown
        -- exactly like a promptOnly marker, since there's nothing
        -- meaningful to "aim at" beyond the raycast itself.
        if state.isActive() and raycastVehicleOption and raycastVehicleCoords then
            local onScreen, sx, sy = GetScreenCoordFromWorldCoord(raycastVehicleCoords.x, raycastVehicleCoords.y,
                raycastVehicleCoords.z)

            if onScreen then
                n += 1
                nuiMarkers[n] = {
                    id = 'vehicle:' .. raycastVehicleEntity,
                    x = sx,
                    y = sy,
                    label = raycastVehicleOption.label,
                    promptOnly = true,
                }
            end
        end

        hasNearbyMarkers = n > 0

        SendNuiMessage(json.encode({ event = 'markers', markers = nuiMarkers }))

        Wait(0)
    end
end)

---@param option OxTargetOption
---@param distance number
---@param endCoords vector3
---@param entityHit? number
---@param entityType? number
---@param entityModel? number | false
local function shouldHide(option, distance, endCoords, entityHit, entityType, entityModel)
    if option.menuName ~= currentMenu then
        return true
    end

    if distance > (option.distance or 7) then
        return true
    end

    if option.groups and not utils.hasPlayerGotGroup(option.groups) then
        return true
    end

    if option.items and not utils.hasPlayerGotItems(option.items, option.anyItem) then
        return true
    end

    local bone = entityModel and option.bones or nil

    if bone then
        ---@cast entityHit number
        ---@cast entityType number
        ---@cast entityModel number

        local _type = type(bone)

        if _type == 'string' then
            local boneId = GetEntityBoneIndexByName(entityHit, bone)

            if boneId ~= -1 and #(endCoords - GetEntityBonePosition_2(entityHit, boneId)) <= 2 then
                bone = boneId
            else
                return true
            end
        elseif _type == 'table' then
            local closestBone, boneDistance

            for j = 1, #bone do
                local boneId = GetEntityBoneIndexByName(entityHit, bone[j])

                if boneId ~= -1 then
                    local dist = #(endCoords - GetEntityBonePosition_2(entityHit, boneId))

                    if dist <= (boneDistance or option.boneDistance or 1) then
                        closestBone = boneId
                        boneDistance = dist
                    end
                end
            end

            if closestBone then
                bone = closestBone
            else
                return true
            end
        end
    end

    local offset = entityModel and option.offset or nil

    if offset then
        ---@cast entityHit number
        ---@cast entityType number
        ---@cast entityModel number

        if not option.absoluteOffset then
            local min, max = GetModelDimensions(entityModel)
            offset = (max - min) * offset + min
        end

        offset = GetOffsetFromEntityInWorldCoords(entityHit, offset.x, offset.y, offset.z)

        if #(endCoords - offset) > (option.offsetSize or 1) then
            return true
        end
    end

    if option.canInteract then
        local success, resp = pcall(option.canInteract, entityHit, distance, endCoords, option.name, bone)
        return not success or not resp
    end
end

local function startTargeting()
    if state.isDisabled() or state.isActive() or IsNuiFocused() or IsPauseMenuActive() then return end

    targetingRunning = true
    state.setActive(true)

    local flag = 511
    local hit, entityHit, endCoords, distance, lastEntity, entityType, entityModel, hasTarget, zonesChanged
    local zones = {}

    CreateThread(function()
        local lastCoords

        while state.isActive() do
            lastCoords = endCoords == vec0 and lastCoords or endCoords or vec0

            if debug then
                DrawMarker(28, lastCoords.x, lastCoords.y, lastCoords.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.2, 0.2,
                    0.2,
                    ---@diagnostic disable-next-line: param-type-mismatch
                    255, 42, 24, 100, false, false, 0, true, false, false, false)
            end

            -- utils.drawZoneSprites (the original ox_target native zone
            -- marker, GTA's "emptydot_32" sprite) deliberately dropped here -
            -- it was rendering alongside the NUI marker ring for the same
            -- zones, showing as a second, grayish, oddly-scaled circle on
            -- top of the white NUI one. The NUI marker (always-on thread
            -- above) is now the only marker shown for zones/props.

            -- Marker scanning/sending itself now lives in the always-on
            -- thread above (runs regardless of state.isActive()) - this
            -- thread just reads its hasNearbyMarkers result to decide NUI
            -- focus. Peds/vehicles/objects/models/global options (the
            -- raycast/hasTarget flow) intentionally have no UI prompt any
            -- more - only distance-scanned zones/props are exposed this way.
            DisablePlayerFiring(cache.playerId, true)
            DisableControlAction(0, 25, true)
            DisableControlAction(0, 140, true)
            DisableControlAction(0, 141, true)
            DisableControlAction(0, 142, true)

            if state.isNuiFocused() then
                -- keyboard-only focus (no cursor) - block INPUT_CONTEXT ('E') so the
                -- game doesn't also fire its own default interaction while our own
                -- "E" prompt is up; camera look (controls 1/2) is deliberately left
                -- enabled since this design has no mouse/cursor involved at all
                DisableControlAction(0, 51, true)

                if not hasNearbyMarkers then
                    state.setNuiFocus(false, false)
                end
            elseif hasNearbyMarkers then
                state.setNuiFocus(true, false)
            end

            Wait(0)
        end
    end)

    while state.isActive() do
        if not state.isNuiFocused() and lib.progressActive() then
            state.setActive(false)
            break
        end

        local playerCoords = GetEntityCoords(cache.ped)
        hit, entityHit, endCoords = lib.raycast.fromCamera(flag, 4, 20)
        distance = #(playerCoords - endCoords)

        if entityHit ~= 0 and entityHit ~= lastEntity then
            local success, result = pcall(GetEntityType, entityHit)
            entityType = success and result or 0
        end

        if entityType == 0 then
            local _flag = flag == 511 and 26 or 511
            local _hit, _entityHit, _endCoords = lib.raycast.fromCamera(_flag, 4, 20)
            local _distance = #(playerCoords - _endCoords)

            if _distance < distance then
                flag, hit, entityHit, endCoords, distance = _flag, _hit, _entityHit, _endCoords, _distance

                if entityHit ~= 0 then
                    local success, result = pcall(GetEntityType, entityHit)
                    entityType = success and result or 0
                end
            end
        end

        nearbyZones, zonesChanged = utils.getNearbyZones(endCoords)

        local entityChanged = entityHit ~= lastEntity
        local newOptions = (zonesChanged or entityChanged or menuChanged) and true

        if entityHit > 0 and entityChanged then
            currentMenu = nil

            if flag ~= 511 then
                entityHit = HasEntityClearLosToEntity(entityHit, cache.ped, 7) and entityHit or 0
            end

            if lastEntity ~= entityHit and debug then
                if lastEntity then
                    SetEntityDrawOutline(lastEntity, false)
                end

                if entityType ~= 1 then
                    SetEntityDrawOutline(entityHit, true)
                end
            end

            if entityHit > 0 then
                local success, result = pcall(GetEntityModel, entityHit)
                entityModel = success and result
            end
        end

        if hasTarget and (zonesChanged or entityChanged and hasTarget > 1) then
            SendNuiMessage('{"event": "leftTarget"}')

            if entityChanged then options:wipe() end

            if debug and lastEntity > 0 then SetEntityDrawOutline(lastEntity, false) end

            hasTarget = false
        end

        if newOptions and entityModel and entityHit > 0 then
            options:set(entityHit, entityType, entityModel)
        end

        lastEntity = entityHit
        currentTarget.entity = entityHit
        currentTarget.coords = endCoords
        currentTarget.distance = distance
        local hidden = 0
        local totalOptions = 0

        for k, v in pairs(options) do
            local optionCount = #v
            local dist = k == '__global' and 0 or distance
            totalOptions += optionCount

            for i = 1, optionCount do
                local option = v[i]
                local hide = shouldHide(option, dist, endCoords, entityHit, entityType, entityModel)

                if option.hide ~= hide then
                    option.hide = hide
                    newOptions = true
                end

                if hide then hidden += 1 end
            end
        end

        -- Vehicles only. Priorities keep repair, pushing, and luggage access
        -- deterministic when more than one action is valid on the same car.
        raycastVehicleOption = nil
        local bestVehiclePriority = -1

        if entityType == 2 and entityHit > 0 then
            for k, v in pairs(options) do
                for i = 1, #v do
                    local option = v[i]

                    if not option.hide then
                        local priority = (option.exclusive and 100 or 0) + (option.targetPriority or 0)

                        if priority > bestVehiclePriority then
                            raycastVehicleOption = option
                            bestVehiclePriority = priority
                        end
                    end
                end
            end
        end

        if raycastVehicleOption then
            raycastVehicleEntity = entityHit
            raycastVehicleCoords = getVehiclePromptCoords(raycastVehicleOption, entityHit)
        else
            raycastVehicleEntity, raycastVehicleCoords = nil, nil
        end

        if zonesChanged then table.wipe(zones) end

        for i = 1, #nearbyZones do
            local zoneOptions = nearbyZones[i].options
            local optionCount = #zoneOptions
            totalOptions += optionCount
            zones[i] = zoneOptions

            for j = 1, optionCount do
                local option = zoneOptions[j]
                local hide = shouldHide(option, distance, endCoords, entityHit)

                if option.hide ~= hide then
                    option.hide = hide
                    newOptions = true
                end

                if hide then hidden += 1 end
            end
        end

        if newOptions then
            if hasTarget == 1 and (totalOptions - hidden) > 1 then
                hasTarget = true
            end

            if hasTarget and hidden == totalOptions then
                if hasTarget and hasTarget ~= 1 then
                    hasTarget = false
                    SendNuiMessage('{"event": "leftTarget"}')
                end
            elseif menuChanged or hasTarget ~= 1 and hidden ~= totalOptions then
                hasTarget = options.size

                if currentMenu and options.__global[1]?.name ~= 'builtin:goback' then
                    table.insert(options.__global, 1,
                        {
                            icon = 'fa-solid fa-circle-chevron-left',
                            label = locale('go_back'),
                            name = 'builtin:goback',
                            menuName = currentMenu,
                            openMenu = 'home'
                        })
                end

                SendNuiMessage(json.encode({
                    event = 'setTarget',
                    options = options,
                    zones = zones,
                }, { sort_keys = true }))
            end

            menuChanged = false
        end

        if toggleHotkey and IsPauseMenuActive() then
            state.setActive(false)
        end

        if not hasTarget or hasTarget == 1 then
            flag = flag == 511 and 26 or 511
        end

        Wait(hit and 50 or 100)
    end

    if lastEntity and debug then
        SetEntityDrawOutline(lastEntity, false)
    end

    state.setNuiFocus(false)
    SendNuiMessage('{"event": "visible", "state": false}')
    table.wipe(currentTarget)
    options:wipe()
    raycastVehicleOption, raycastVehicleEntity, raycastVehicleCoords = nil, nil, nil

    if nearbyZones then table.wipe(nearbyZones) end
    targetingRunning = false
end

do
    ---@type KeybindProps
    local keybind = {
        name = 'ox_target',
        defaultKey = GetConvar('ox_target:defaultHotkey', 'LMENU'),
        defaultMapper = 'keyboard',
        description = locale('toggle_targeting'),
    }

    if toggleHotkey then
        function keybind:onPressed()
            if state.isActive() then
                return state.setActive(false)
            end

            return startTargeting()
        end
    else
        keybind.onPressed = startTargeting

        function keybind:onReleased()
            state.setActive(false)
        end
    end

    lib.addKeybind(keybind)
end

---@generic T
---@param option T
---@param server? boolean
---@return T
local function getResponse(option, server)
    local response = table.clone(option)
    response.entity = currentTarget.entity
    response.zone = currentTarget.zone
    response.coords = currentTarget.coords
    response.distance = currentTarget.distance

    if server then
        response.entity = response.entity ~= 0 and NetworkGetEntityIsNetworked(response.entity) and
            NetworkGetNetworkIdFromEntity(response.entity) or 0
    end

    response.icon = nil
    response.groups = nil
    response.items = nil
    response.canInteract = nil
    response.onSelect = nil
    response.export = nil
    response.event = nil
    response.serverEvent = nil
    response.command = nil

    return response
end

RegisterNUICallback('select', function(data, cb)
    cb(1)

    local zone = data[3] and nearbyZones[data[3]]

    ---@type OxTargetOption?
    local option = zone and zone.options[data[2]] or options[data[1]][data[2]]

    if option then
        if option.openMenu then
            local menuDepth = #menuHistory

            if option.name == 'builtin:goback' then
                option.menuName = option.openMenu
                option.openMenu = menuHistory[menuDepth]

                if menuDepth > 0 then
                    menuHistory[menuDepth] = nil
                end
            else
                menuHistory[menuDepth + 1] = currentMenu
            end

            menuChanged = true
            currentMenu = option.openMenu ~= 'home' and option.openMenu or nil

            options:wipe()
        else
            state.setNuiFocus(false)
        end

        currentTarget.zone = zone?.id

        if option.onSelect then
            option.onSelect(option.qtarget and currentTarget.entity or getResponse(option))
        elseif option.export then
            exports[option.resource or zone.resource][option.export](nil, getResponse(option))
        elseif option.event then
            TriggerEvent(option.event, getResponse(option))
        elseif option.serverEvent then
            TriggerServerEvent(option.serverEvent, getResponse(option, true))
        elseif option.command then
            ExecuteCommand(option.command)
        end

        if option.menuName == 'home' then return end
    end

    if not option?.openMenu and IsNuiFocused() then
        state.setActive(false)
    end
end)

---Response for a distance-based marker selection (zone/registered prop) -
---mirrors getResponse above, but these options aren't reached via raycast
---so there's no currentTarget/entityHit context to pull from; not menu-
---aware (no openMenu support) since none of this system's use cases need it.
---@param option OxTargetOption
---@param coords vector3?
---@param entity number?
---@param server boolean?
local function getMarkerResponse(option, coords, entity, server)
    local response = table.clone(option)
    response.entity = entity or 0
    response.coords = coords

    if server then
        response.entity = response.entity ~= 0 and NetworkGetEntityIsNetworked(response.entity) and
            NetworkGetNetworkIdFromEntity(response.entity) or 0
    end

    response.icon = nil
    response.groups = nil
    response.items = nil
    response.canInteract = nil
    response.onSelect = nil
    response.export = nil
    response.event = nil
    response.serverEvent = nil
    response.command = nil

    return response
end

RegisterNUICallback('selectMarker', function(id, cb)
    cb(1)

    local kind, key = id:match('^(%a+):(%-?%d+)$')
    key = tonumber(key)

    if not kind or not key then return end

    local option, coords, entity, resource

    if kind == 'zone' then
        local zone = Zones and Zones[key]

        if zone and zone.options then
            option = firstAllowedOption(zone.options)
            coords = zone.coords
            resource = zone.resource
        end
    elseif kind == 'entity' then
        local entityOptions = api.getLocalEntityOptions(key)

        if entityOptions and DoesEntityExist(key) then
            option = firstAllowedOption(entityOptions)
            entity = key
            coords = GetEntityCoords(key)
        end
    elseif kind == 'vehicle' then
        -- Re-validated against the live raycast state rather than trusted
        -- blindly - by the time the NUI round-trips back, the player may
        -- have looked away.
        if raycastVehicleOption and raycastVehicleEntity == key then
            option = raycastVehicleOption
            entity = raycastVehicleEntity
            coords = raycastVehicleCoords
        end
    end

    if not option then return end

    -- Release the target NUI before an action opens another NUI, such as
    -- ox_inventory. The targeting loop must finish so it cannot later take
    -- focus away from the newly opened interface.
    if targetingRunning then
        state.setActive(false)
        while targetingRunning do Wait(0) end
    end

    if option.onSelect then
        option.onSelect(getMarkerResponse(option, coords, entity))
    elseif option.export then
        exports[option.resource or resource][option.export](nil, getMarkerResponse(option, coords, entity))
    elseif option.event then
        TriggerEvent(option.event, getMarkerResponse(option, coords, entity))
    elseif option.serverEvent then
        TriggerServerEvent(option.serverEvent, getMarkerResponse(option, coords, entity, true))
    elseif option.command then
        ExecuteCommand(option.command)
    end

end)
