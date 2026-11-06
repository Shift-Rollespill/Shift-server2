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

-- Raycast-hit entity (vehicles, peds, players, objects and models - e.g.
-- cdn-fuel's pump models). Written by startTargeting()'s own outer loop
-- below (only runs while holding target), read by the always-on marker
-- thread further down - guarded there by state.isActive() so a stale value
-- never lingers after releasing the key. Zones and addLocalEntity props are
-- not part of this - they're shown by the distance scan instead.
local raycastTargetOptions, raycastTargetEntity, raycastTargetType, raycastTargetCoords, raycastTargetDistance
local targetingRunning = false

-- Option namespaces read from the raycast result, in display order.
-- 'localEntity' is deliberately missing: those are already shown by the
-- distance scan, and would otherwise appear twice.
local RAYCAST_NAMESPACES = { 'entity', 'model', 'globalTarget', '__global' }

-- Every visible option gets its own key in the NUI (E, G, H, J, K) - keep
-- this in sync with PROMPT_KEYS in web/v2/main.js.
local MAX_PROMPT_OPTIONS = 5

-- Game controls on the prompt keys, blocked while the target NUI has focus
-- so pressing one to pick an option doesn't also trigger the game action.
local PROMPT_CONTROLS = {
    51,  -- E   INPUT_CONTEXT
    47,  -- G   INPUT_DETONATE
    58,  -- G   INPUT_THROW_GRENADE
    74,  -- H   INPUT_VEH_HEADLIGHT
    311, -- K   INPUT_REPLAY_SHOWHOTKEY
}

-- Resolve one fixed point on the entity. The raycast determines which
-- interaction is available, but must never position its visible marker.
local function getTargetPromptCoords(option, entity, entityType)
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

    -- Peds/players: chest height (SKEL_Spine3), not the model's center,
    -- which sits around the hips.
    if entityType == 1 then
        return GetPedBoneCoords(entity, 24818, 0.0, 0.0, 0.0)
    end

    local min, max = GetModelDimensions(GetEntityModel(entity))
    return GetOffsetFromEntityInWorldCoords(entity,
        (min.x + max.x) * 0.5, (min.y + max.y) * 0.5, (min.z + max.z) * 0.5)
end

-- Turns a list of visible options into what the prompt shows. An
-- `exclusive` option (repair, push, trunk...) wins alone - the highest
-- `targetPriority` among them - keeping those deterministic when several
-- actions are valid on the same vehicle. Otherwise every option is shown,
-- each with its own key, ordered by targetPriority (stable).
---@param list OxTargetOption[]
---@return OxTargetOption[]
local function collapseOptions(list)
    -- `promptGroup`: only one option per group is ever shown (the first
    -- visible one), e.g. the vehicle doors never appear together as E and G.
    local groupSeen, deduped
    for i = 1, #list do
        local group = list[i].promptGroup
        if group then
            groupSeen = groupSeen or {}
            if groupSeen[group] then
                deduped = deduped or table.move(list, 1, i - 1, 1, {})
                goto continue
            end
            groupSeen[group] = true
        end
        if deduped then deduped[#deduped + 1] = list[i] end
        ::continue::
    end
    list = deduped or list

    local exclusive, exclusivePriority

    for i = 1, #list do
        local option = list[i]

        if option.exclusive then
            local priority = option.targetPriority or 0

            if not exclusive or priority > exclusivePriority then
                exclusive, exclusivePriority = option, priority
            end
        end
    end

    if exclusive then
        -- `stackWithExclusive` options (e.g. 17mov_GarbageCollector's "kast
        -- søppel") are kept next to the exclusive winner instead of being
        -- dropped: higher targetPriority goes before it, lower after.
        local before, after = {}, {}

        for i = 1, #list do
            local option = list[i]

            if option ~= exclusive and option.stackWithExclusive then
                if (option.targetPriority or 0) > exclusivePriority then
                    before[#before + 1] = option
                else
                    after[#after + 1] = option
                end
            end
        end

        if not before[1] and not after[1] then return { exclusive } end

        local byPriority = function(a, b) return (a.targetPriority or 0) > (b.targetPriority or 0) end
        table.sort(before, byPriority)
        table.sort(after, byPriority)

        local result = {}
        for i = 1, #before do result[#result + 1] = before[i] end
        result[#result + 1] = exclusive
        for i = 1, #after do result[#result + 1] = after[i] end

        return result
    end

    local sorted = {}

    for i = 1, #list do
        sorted[i] = { option = list[i], index = i }
    end

    table.sort(sorted, function(a, b)
        local pa, pb = a.option.targetPriority or 0, b.option.targetPriority or 0
        if pa ~= pb then return pa > pb end
        return a.index < b.index
    end)

    local result = {}

    for i = 1, math.min(#sorted, MAX_PROMPT_OPTIONS) do
        result[i] = sorted[i].option
    end

    return result
end

-- v2 NUI: max distance (metres, player to zone/prop coords) at which a
-- target zone or registered prop shows its marker, independent of aim.
local MARKER_DISTANCE = 5.0

-- How often the distance scan re-evaluates which zones/props and options
-- qualify (canInteract is run here). Marker positions still update every
-- frame.
local MARKER_SCAN_INTERVAL = 150

-- World-space prompts are re-projected every rendered frame while something
-- is in range. At 30 Hz the screen position lagged behind the camera, so the
-- prompt visibly drifted/swam when turning. The idle delay still prevents
-- per-frame work when nothing is close enough to draw.
local MARKER_UPDATE_INTERVAL = 0
local MARKER_IDLE_INTERVAL = 250

-- Shift: "Skjær glass" (utility_jewelry) skal bare kunne brukes inne i hvelvrommet.
-- Hindrer at man kutter hvelvglasset gjennom veggen. Gjelder KUN dette ene valget.
local SHIFT_VAULT_ROOM = -943075689
-- Shift: "Knus glass" (utility_jewelry) vises alltid, men krever våpen i hånda for å utføres.
local function shiftNeedsWeapon(option)
    if option.label ~= 'Knus glass' then return false end
    if option.resource and option.resource ~= 'utility_jewelry' then return false end
    local weapon = GetSelectedPedWeapon(PlayerPedId())
    if GetWeapontypeGroup(weapon) ~= `GROUP_UNARMED` then return false end
    lib.notify({ description = 'Du må ta fram et våpen for å knuse glasset.', type = 'error' })
    return true
end

-- Shift: minispillene i utility_jewelry bruker museknappene. ox_inventory slår av
-- venstre museknapp når man har våpen framme uten å sikte, så da virker de ikke.
-- Legg våpenet bort automatisk før disse valgene kjøres.
local SHIFT_HOLSTER_LABELS = {
    ['Skjær glass'] = true,
    ['Start hvelv-minispill'] = true,
    ['Hack elektrisk boks'] = true,
}
local function shiftHolsterFor(option)
    if not SHIFT_HOLSTER_LABELS[option.label] then return end
    if option.resource and option.resource ~= 'utility_jewelry' then return end
    if GetSelectedPedWeapon(cache.ped) == `WEAPON_UNARMED` then return end

    TriggerEvent('ox_inventory:disarm', false)
    local timeout = GetGameTimer() + 2000
    while GetSelectedPedWeapon(cache.ped) ~= `WEAPON_UNARMED` and GetGameTimer() < timeout do
        Wait(50)
    end
    Wait(150)
end

local function shiftVaultGlassBlocked(option, entity)
    if option.label ~= 'Skjær glass' then return false end
    if option.resource and option.resource ~= 'utility_jewelry' then return false end
    if not entity or entity <= 0 or not DoesEntityExist(entity) then return false end
    -- Bare glass som står INNE i hvelvet berøres; montrene i butikken røres ikke.
    if GetRoomKeyFromEntity(entity) ~= SHIFT_VAULT_ROOM then return false end
    return GetRoomKeyFromEntity(PlayerPedId()) ~= SHIFT_VAULT_ROOM
end

---@param option OxTargetOption
---@return boolean
local function isOptionPermitted(option)
    return not ((option.groups and not utils.hasPlayerGotGroup(option.groups))
        or (option.items and not utils.hasPlayerGotItems(option.items, option.anyItem)))
end

-- Distance-based markers skip the raycast-oriented parts of shouldHide (no
-- bone/offset context to check there), but must still respect group/item
-- restrictions and canInteract - otherwise a marker would show and fire
-- options the player isn't actually allowed to use.
---@param optionList OxTargetOption[]
---@param entity number
---@param distance number
---@param coords vector3
---@return OxTargetOption[]
local function allowedOptions(optionList, entity, distance, coords)
    local list = {}

    for i = 1, #optionList do
        local option = optionList[i]
        local allowed = isOptionPermitted(option) and not option.openMenu and not shiftVaultGlassBlocked(option, entity)

        if allowed and option.canInteract then
            local success, resp = pcall(option.canInteract, entity, distance, coords, option.name)
            allowed = success and resp
        end

        if allowed then
            list[#list + 1] = option
        end
    end

    return collapseOptions(list)
end

---@class OxTargetMarker
---@field kind 'zone' | 'entity'
---@field id number
---@field coords vector3
---@field options OxTargetOption[]
---@field resource? string

-- Optional per zone: `markerDistance` (m). Marker visibility is based only
-- on player distance and never on camera direction. `markerAim` is ignored
-- deliberately so targets do not appear/disappear as the player looks around.
---@return boolean
local function zoneMarkerVisible(zone, playerCoords)
    if not zone.markerDistance then return true end
    return #(zone.coords - playerCoords) <= zone.markerDistance
end

local SHIFT_MERGE_LABELS = { ['Start hvelv-minispill'] = true }

local function getLabelsForMerge(options)
    local labels = {}
    for i = 1, #options do labels[i] = tostring(options[i].label or '') end
    return labels
end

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
        if zone.options and (zone:contains(playerCoords) or #(zone.coords - playerCoords) <= MARKER_DISTANCE)
            and zoneMarkerVisible(zone, playerCoords) then
            local zoneOptions = allowedOptions(zone.options, 0, #(zone.coords - playerCoords), zone.coords)

            if zoneOptions[1] then
                n += 1
                results[n] = {
                    kind = 'zone', id = zone.id, coords = zone.coords, options = zoneOptions, resource = zone.resource,
                }
            end
        end
    end

    local nearbyEntities = api.getNearbyLocalEntities(playerCoords, MARKER_DISTANCE)

    for i = 1, #nearbyEntities do
        local entry = nearbyEntities[i]
        local coords = GetEntityCoords(entry.entity)
        local entityOptions = allowedOptions(entry.options, entry.entity, entry.distance, coords)

        if entityOptions[1] then
            n += 1
            results[n] = { kind = 'entity', id = entry.entity, coords = coords, options = entityOptions }
        end
    end

    -- Shift: utility_jewelry legger samme valg på flere deler av samme ting
    -- (f.eks. øvre og nedre halvdel av hvelvdøra). Slå sammen markører fra den
    -- ressursen med like valg innen 2.5 m til én markør midt mellom dem.
    local merged = {}
    local m = 0
    for i = 1, n do
        local r = results[i]
        local res = r.resource or (r.options[1] and r.options[1].resource)
        local dup = false
        -- Kun hvelvdøra slås sammen. Montrene står tett med samme valg og skal ha hver sin markør.
        if res == 'utility_jewelry' and SHIFT_MERGE_LABELS[r.options[1] and r.options[1].label] then
            local key = table.concat(getLabelsForMerge(r.options), '|')
            for j = 1, m do
                local o = merged[j]
                if o.mergeKey == key and #(o.coords - r.coords) <= 2.5 then
                    o.midOffset = (r.coords - o.coords) / 2
                    o.mergedWith = r
                    dup = true
                    break
                end
            end
            r.mergeKey = key
        end
        if not dup then
            m += 1
            merged[m] = r
        end
    end

    return merged
end

---@param options OxTargetOption[]
---@return string[]
local function getLabels(options)
    local labels = {}

    for i = 1, #options do
        local label = options[i].label
        labels[i] = (type(label) == 'string' or type(label) == 'number') and label or ''
    end

    return labels
end

-- Optional fixed key per option (`promptKey = 'G'`). Options without one
-- get the remaining keys in the NUI's default order.
---@param options OxTargetOption[]
---@return (string|false)[]
local function getKeys(options)
    local keys = {}

    for i = 1, #options do
        local key = options[i].promptKey
        keys[i] = type(key) == 'string' and key or false
    end

    return keys
end

-- Options can hold functions (canInteract, onSelect, anchorCoords...), which
-- json.encode rejects ("type 'function' is not supported by JSON") and which
-- killed the targeting loop. Copy without them before sending to the NUI.
local function jsonSafe(value, seen)
    if type(value) ~= 'table' then
        local t = type(value)
        return (t == 'function' or t == 'userdata' or t == 'thread') and nil or value
    end

    seen = seen or {}
    if seen[value] then return nil end
    seen[value] = true

    local copy = {}

    for k, v in pairs(value) do
        local kt = type(k)

        if kt == 'string' or kt == 'number' then
            local safe = jsonSafe(v, seen)
            if safe ~= nil then copy[k] = safe end
        end
    end

    seen[value] = nil
    return copy
end

local warnedEncode = {}

-- json.encode that never throws: on failure (a function somewhere in the
-- payload) it encodes a function-free copy and warns once per call site.
local function safeEncode(payload, tag, opts)
    local ok, result = pcall(json.encode, payload, opts)
    if ok then return result end

    if not warnedEncode[tag] then
        warnedEncode[tag] = true
        lib.print.warn(('json.encode failed for %s (%s) - sending a sanitised copy'):format(tag, result))
    end

    return json.encode(jsonSafe(payload), opts)
end

-- Always-on NUI marker updates ("vises hele tiden" - shows all the time,
-- not gated by holding the target key at all). hasNearbyMarkers is read by
-- startTargeting()'s own thread below for NUI-focus gating.
local hasNearbyMarkers = false

-- Shift: er spilleren i en synkronisert scene (CTaskSynchronizedScene = 135)?
-- Da er spilleren opptatt med et minispill/en animasjon, og ox_target holder seg unna.
local function shiftInScene()
    return GetIsTaskActive(cache.ped, 135)
end

-- id -> exactly what the NUI was last sent for that marker (options in key
-- order, coords, entity), so a key press resolves to the option the player
-- actually saw next to that key.
---@type table<string, { kind: string, options: OxTargetOption[], coords: vector3, entity?: number, distance?: number, zone?: number, resource?: string }>
local sentMarkers = {}

-- World-locked rendering. The ring and the "[E] label" prompt used to be
-- positioned by the NUI from screen coords sent by this thread, which always
-- trails the game camera by a few frames - the prompt visibly slid sideways
-- while turning the camera. They are now drawn in-game every frame with
-- SetDrawOrigin (locked to the world point), using DUI textures so the HTML
-- look and font are kept. The NUI still does proximity/keys/selection; it
-- reports which marker is showing its prompt via the 'activeMarker' callback.
local WORLD_TXD = 'ox_target_v2'
local PROMPT_DUI_W, PROMPT_DUI_H = 1024, 512
-- prompt.html renders at 2x; it is drawn at PROMPT_DRAW_SCALE for sharpness.
local PROMPT_DRAW_SCALE = 0.5
-- Centre of the first key-cap in texture px ((6px pad + 15px half key) * 2).
local PROMPT_ANCHOR_X, PROMPT_ANCHOR_Y = 42, 42
local RING_DUI_SIZE = 64

local promptDui, ringDui, worldTexturesReady
local activePromptId, activePromptRows
local activePromptSeq = 0

local function ensureWorldTextures()
    if worldTexturesReady then return true end

    if not promptDui then
        local base = ('https://cfx-nui-%s/web/v2/'):format(cache.resource)
        -- Cache-buster: the DUI otherwise kept serving an old prompt.html/css.
        local v = '?v=' .. GetGameTimer()
        promptDui = CreateDui(base .. 'prompt.html' .. v, PROMPT_DUI_W, PROMPT_DUI_H)
        ringDui = CreateDui(base .. 'ring.html' .. v, RING_DUI_SIZE, RING_DUI_SIZE)
    end

    if not IsDuiAvailable(promptDui) or not IsDuiAvailable(ringDui) then return false end

    local txd = CreateRuntimeTxd(WORLD_TXD)
    CreateRuntimeTextureFromDuiHandle(txd, 'prompt', GetDuiHandle(promptDui))
    CreateRuntimeTextureFromDuiHandle(txd, 'ring', GetDuiHandle(ringDui))
    worldTexturesReady = true

    if activePromptRows then
        SendDuiMessage(promptDui, safeEncode({ rows = activePromptRows }, 'prompt'))
    end

    return true
end

AddEventHandler('onResourceStop', function(resource)
    if resource ~= cache.resource then return end
    if promptDui then DestroyDui(promptDui) end
    if ringDui then DestroyDui(ringDui) end
end)

---@param data { id?: string, rows?: { key: string, label: string }[] }
RegisterNUICallback('activeMarker', function(data, cb)
    cb(1)

    -- Ignore reports that arrive after a newer one (async round-trips).
    local seq = type(data) == 'table' and tonumber(data.seq)
    if seq then
        if seq <= activePromptSeq then return end
        activePromptSeq = seq
    end

    activePromptId = type(data) == 'table' and type(data.id) == 'string' and data.id or nil
    activePromptRows = activePromptId and type(data.rows) == 'table' and data.rows or nil

    if activePromptRows and worldTexturesReady then
        SendDuiMessage(promptDui, safeEncode({ rows = activePromptRows }, 'prompt'))
    end
end)

---@param id string
---@param coords vector3
---@param promptOnly boolean
-- Shift: vis bare markører man faktisk kan se. En sirkel bak en vegg (f.eks.
-- inne i en campingvogn) skjules. Sjekkes med en siktlinje fra kameraet,
-- maks hvert 250 ms per markør.
local losCache = {}
local function markerVisible(key, coords, ignore)
    local now = GetGameTimer()
    local c = losCache[key]
    if c and now - c.t < 250 then return c.v end

    local cam = GetFinalRenderedCamCoord()
    local dir = coords - cam
    local dist = #dir
    local visible = true
    if dist > 1.5 then
        local stop = cam + dir * ((dist - 0.4) / dist)
        local handle = StartExpensiveSynchronousShapeTestLosProbe(cam.x, cam.y, cam.z, stop.x, stop.y, stop.z, 1 | 16, ignore or cache.ped, 4)
        local _, hit = GetShapeTestResult(handle)
        visible = not (hit == true or hit == 1)
    end
    losCache[key] = { t = now, v = visible }
    return visible
end

local function drawWorldMarker(id, coords, promptOnly, screenW, screenH)
    local showPrompt = id == activePromptId and activePromptRows ~= nil and state.isActive()
    if promptOnly and not showPrompt then return end
    if not ensureWorldTextures() then return end

    SetDrawOrigin(coords.x, coords.y, coords.z, 0)

    if showPrompt then
        -- Sprite is drawn centred on the origin; shift it so the first
        -- key-cap's centre sits exactly on the world point.
        local k = PROMPT_DRAW_SCALE
        DrawSprite(WORLD_TXD, 'prompt',
            (PROMPT_DUI_W * 0.5 - PROMPT_ANCHOR_X) * k / screenW,
            (PROMPT_DUI_H * 0.5 - PROMPT_ANCHOR_Y) * k / screenH,
            PROMPT_DUI_W * k / screenW, PROMPT_DUI_H * k / screenH,
            0.0, 255, 255, 255, 255)
    else
        DrawSprite(WORLD_TXD, 'ring', 0.0, 0.0,
            RING_DUI_SIZE / screenW, RING_DUI_SIZE / screenH,
            0.0, 255, 255, 255, 255)
    end

    ClearDrawOrigin()
end

CreateThread(function()
    local nearby = {}
    local nextScan = 0
    local markersWereVisible = false

    while true do
        local playerCoords = GetEntityCoords(cache.ped)
        local now = GetGameTimer()

        if now >= nextScan then
            nearby = scanNearbyMarkers(playerCoords)
            nextScan = now + MARKER_SCAN_INTERVAL
        end

        local targetOptions, targetEntity = raycastTargetOptions, raycastTargetEntity
        local hasRaycastTarget = state.isActive() and targetOptions and targetEntity
            and DoesEntityExist(targetEntity)

        -- Most of the time there are no registered markers in range and the
        -- player is not targeting anything. Previously this branch still
        -- allocated/encoded/sent an empty marker list every rendered frame.
        -- disableTargeting (e.g. while using a FruitOS machine) hides the
        -- always-on markers too, not just the raycast targeting.
        -- Shift: mens spilleren er i en synkronisert scene (f.eks. glasskjæringen
        -- i juvelranet) skal ox_target ikke vise markører eller ta fokus/klikk.
        if state.isDisabled() or shiftInScene() or (not nearby[1] and not hasRaycastTarget) then
            hasNearbyMarkers = false
            sentMarkers = {}

            if markersWereVisible then
                SendNuiMessage('{"event":"markers","markers":[]}')
                markersWereVisible = false
            end

            Wait(MARKER_IDLE_INTERVAL)
        else

        local nuiMarkers = {}
        local markerData = {}
        local n = 0
        local screenW, screenH = GetActiveScreenResolution()

        -- Shift: hvis sikte-målets "E"-prompt vises, skal ingen sirkel tegnes
        -- oppå den (f.eks. hvelv-minispillet som har både markør og sikte-mål).
        local rcPromptActive, rcSx, rcSy = false, 0.0, 0.0
        local pendingDraws = {}
        if hasRaycastTarget and activePromptId == ('target:' .. targetEntity) then
            local rc = getTargetPromptCoords(targetOptions[1], targetEntity, raycastTargetType)
            local ok, x, y = GetScreenCoordFromWorldCoord(rc.x, rc.y, rc.z)
            if ok then rcPromptActive, rcSx, rcSy = true, x, y end
        end

        for i = 1, #nearby do
            local marker = nearby[i]
            local coords = marker.coords

            if marker.kind == 'entity' then
                -- Shift: samme punkt som sikte-prompten (bryst for personer), så
                -- markøren følger kroppen også når personen sitter/har animasjon.
                coords = DoesEntityExist(marker.id)
                    and getTargetPromptCoords(marker.options[1], marker.id, GetEntityType(marker.id)) or nil
            end

            -- Shift: sammenslått markør (se scanNearbyMarkers) tegnes midt mellom
            -- der de to markørene ellers ville stått
            if coords and marker.mergedWith then
                local other = marker.mergedWith
                local oc = other.coords
                if other.kind == 'entity' then
                    oc = DoesEntityExist(other.id)
                        and getTargetPromptCoords(other.options[1], other.id, GetEntityType(other.id)) or nil
                end
                coords = oc and (coords + oc) / 2 or (coords + marker.midOffset)
            end

            local onScreen, sx, sy

            if coords then
                onScreen, sx, sy = GetScreenCoordFromWorldCoord(coords.x, coords.y, coords.z)
                if onScreen and not markerVisible(('%s:%s'):format(marker.kind, marker.id), coords,
                    marker.kind == 'entity' and marker.id or nil) then
                    onScreen = false
                end
            end

            if onScreen then
                n += 1
                local id = ('%s:%s'):format(marker.kind, marker.id)

                nuiMarkers[n] = {
                    id = id,
                    x = sx,
                    y = sy,
                    labels = getLabels(marker.options),
                    keys = getKeys(marker.options),
                    -- Opt-in per-option: no ring/marker ever shown, just the
                    -- "E <label>" prompt directly once in range and the
                    -- player is holding the target key - set via a plain
                    -- `promptOnly = true` field on the option table passed
                    -- to addBoxZone/addSphereZone/addPolyZone/addLocalEntity
                    -- (no separate export needed - it's just another option
                    -- field, same as `groups`/`items`/`distance`).
                    promptOnly = marker.options[1].promptOnly == true,
                }

                -- Shift: tegnes etter løkka, så vi vet hvor en eventuell "E"-prompt står
                pendingDraws[#pendingDraws + 1] = { id = id, coords = coords, promptOnly = nuiMarkers[n].promptOnly, sx = sx, sy = sy,
                    entity = marker.kind == 'entity' and marker.id or nil }

                markerData[id] = {
                    kind = marker.kind,
                    options = marker.options,
                    coords = coords,
                    entity = marker.kind == 'entity' and marker.id or nil,
                    zone = marker.kind == 'zone' and marker.id or nil,
                    resource = marker.resource,
                }
            end
        end

        -- Shift: finn hvor "E"-prompten står (en markør eller sikte-målet), og
        -- ikke tegn sirkler fra andre markører rett oppå den.
        local promptSx, promptSy = nil, nil
        if rcPromptActive then
            promptSx, promptSy = rcSx, rcSy
        elseif activePromptId and state.isActive() then
            for i = 1, #pendingDraws do
                local p = pendingDraws[i]
                if p.id == activePromptId then promptSx, promptSy = p.sx, p.sy break end
            end
        end

        for i = 1, #pendingDraws do
            local p = pendingDraws[i]
            local hide = false
            if promptSx and p.id ~= activePromptId then
                hide = (rcPromptActive and p.entity and p.entity == targetEntity)
                    or math.sqrt(((p.sx - promptSx) * screenW) ^ 2 + ((p.sy - promptSy) * screenH) ^ 2) < 60.0
            end
            if not hide then
                drawWorldMarker(p.id, p.coords, p.promptOnly, screenW, screenH)
            end
        end

        -- Raycast-hit entity - only while actively holding the target key
        -- (state.isActive()), guarding against a stale raycastTarget* value
        -- lingering after the key is released. No ring - shown exactly like
        -- a promptOnly marker, since there's nothing meaningful to "aim at"
        -- beyond the raycast itself.
        if hasRaycastTarget then
            local coords = getTargetPromptCoords(targetOptions[1], targetEntity, raycastTargetType)
            local onScreen, sx, sy = GetScreenCoordFromWorldCoord(coords.x, coords.y, coords.z)

            if onScreen then
                n += 1
                local id = 'target:' .. targetEntity

                nuiMarkers[n] = {
                    id = id,
                    x = sx,
                    y = sy,
                    labels = getLabels(targetOptions),
                    keys = getKeys(targetOptions),
                    promptOnly = true,
                }

                drawWorldMarker(id, coords, true, screenW, screenH)

                markerData[id] = {
                    kind = 'target',
                    options = targetOptions,
                    coords = raycastTargetCoords or coords,
                    entity = targetEntity,
                    distance = raycastTargetDistance,
                }
            end
        end

        local wasVisible = markersWereVisible
        hasNearbyMarkers = n > 0
        sentMarkers = markerData
        markersWereVisible = hasNearbyMarkers

        if hasNearbyMarkers then
            SendNuiMessage(safeEncode({ event = 'markers', markers = nuiMarkers }, 'markers'))
        elseif wasVisible then
            SendNuiMessage('{"event":"markers","markers":[]}')
        end

        Wait(hasNearbyMarkers and MARKER_UPDATE_INTERVAL or MARKER_IDLE_INTERVAL)
        end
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

    if shiftVaultGlassBlocked(option, entityHit) then
        return true
    end

    -- The raycast entity can be deleted/unloaded between frames while its
    -- options are still cached. Calling an option's canInteract with that
    -- stale handle can make entity natives (notably GetEntityModel) fail in
    -- gta-streaming-five.dll.
    if entityHit and entityHit > 0 and not DoesEntityExist(entityHit) then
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

            -- Marker scanning/sending itself lives in the always-on thread
            -- above (runs regardless of state.isActive()), including the
            -- raycast-hit entity this loop's outer half detects - this
            -- thread just reads its hasNearbyMarkers result to decide NUI
            -- focus.
            local inScene = shiftInScene()
            if not inScene then
                DisablePlayerFiring(cache.playerId, true)
                DisableControlAction(0, 25, true)
                DisableControlAction(0, 140, true)
                DisableControlAction(0, 141, true)
                DisableControlAction(0, 142, true)
            end

            if inScene then
                -- Shift: slipp fokus så minispillet får alle tastetrykk og museklikk
                if state.isNuiFocused() then state.setNuiFocus(false, false) end
            elseif state.isNuiFocused() then
                -- keyboard-only focus (no cursor) - block the prompt keys (E, G,
                -- H, K) so the game doesn't also fire its own default action
                -- while our own prompt is up; camera look (controls 1/2) is
                -- deliberately left enabled since this design has no mouse/cursor
                for i = 1, #PROMPT_CONTROLS do
                    DisableControlAction(0, PROMPT_CONTROLS[i], true)
                end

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

        -- Every visible option on the raycast-hit entity (vehicle, ped,
        -- player, object/model), each shown with its own key. The hide
        -- flags were just set by the shouldHide pass above. entityHit > 0
        -- guards against stale model/entity options left in `options` after
        -- the raycast moves off an entity onto the world.
        local visible

        -- api.blockEntityTargets: another resource shows its own markers on
        -- this entity (e.g. shift_chop's parts) - its raycast prompt would
        -- otherwise take priority over them.
        if entityHit > 0 and entityType ~= 0 and not api.isEntityBlocked(entityHit) then
            for i = 1, #RAYCAST_NAMESPACES do
                local v = options[RAYCAST_NAMESPACES[i]]

                if v then
                    for j = 1, #v do
                        local option = v[j]

                        if not option.hide and not option.openMenu and option.name ~= 'builtin:goback' then
                            visible = visible or {}
                            visible[#visible + 1] = option
                        end
                    end
                end
            end
        end

        if visible then
            raycastTargetOptions = collapseOptions(visible)
            raycastTargetEntity, raycastTargetType = entityHit, entityType
            raycastTargetCoords, raycastTargetDistance = endCoords, distance
        else
            raycastTargetOptions, raycastTargetEntity, raycastTargetType = nil, nil, nil
            raycastTargetCoords, raycastTargetDistance = nil, nil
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

                SendNuiMessage(safeEncode({
                    event = 'setTarget',
                    options = jsonSafe(options),
                    zones = jsonSafe(zones),
                }, 'setTarget', { sort_keys = true }))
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
    raycastTargetOptions, raycastTargetEntity, raycastTargetType = nil, nil, nil
    raycastTargetCoords, raycastTargetDistance = nil, nil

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

        if shiftNeedsWeapon(option) then
            if IsNuiFocused() then state.setActive(false) end
            return
        end

        shiftHolsterFor(option)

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

---Response for a marker selection (zone/registered prop/raycast target) -
---mirrors getResponse above, built from what was sent to the NUI instead of
---currentTarget; not menu-aware (no openMenu support) since none of this
---system's use cases need it.
---@param option OxTargetOption
---@param marker table
---@param server boolean?
local function getMarkerResponse(option, marker, server)
    local response = table.clone(option)
    response.entity = marker.entity or 0
    response.coords = marker.coords
    response.distance = marker.distance
    response.zone = marker.zone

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

---@param data { id: string, index: number } | string
RegisterNUICallback('selectMarker', function(data, cb)
    cb(1)

    local id, index

    if type(data) == 'table' then
        id, index = data.id, tonumber(data.index)
    else
        id = data
    end

    if type(id) ~= 'string' then return end

    index = math.floor(index or 1)

    -- The option the player saw next to the pressed key, from the most
    -- recent frame sent to the NUI.
    local marker = sentMarkers[id]
    local option = marker and marker.options[index]

    if not option or not isOptionPermitted(option) then return end

    -- Re-validated against the live raycast state rather than trusted
    -- blindly - by the time the NUI round-trips back, the player may have
    -- looked away.
    if marker.kind == 'target' and raycastTargetEntity ~= marker.entity then return end

    if marker.entity and not DoesEntityExist(marker.entity) then return end

    -- Release the target NUI before an action opens another NUI, such as
    -- ox_inventory. The targeting loop must finish so it cannot later take
    -- focus away from the newly opened interface.
    if targetingRunning then
        state.setActive(false)
        while targetingRunning do Wait(0) end
    end

    if shiftNeedsWeapon(option) then return end

    shiftHolsterFor(option)

    if option.onSelect then
        -- qtarget/qb-target compat options (client/compat/qtarget.lua) get
        -- the bare entity handle, same as the select callback above.
        option.onSelect(option.qtarget and (marker.entity or 0) or getMarkerResponse(option, marker))
    elseif option.export then
        exports[option.resource or marker.resource][option.export](nil, getMarkerResponse(option, marker))
    elseif option.event then
        TriggerEvent(option.event, getMarkerResponse(option, marker))
    elseif option.serverEvent then
        TriggerServerEvent(option.serverEvent, getMarkerResponse(option, marker, true))
    elseif option.command then
        ExecuteCommand(option.command)
    end
end)
