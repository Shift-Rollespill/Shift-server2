---@type table
QBCore = exports['qb-core']:GetCoreObject()

local pedDealers = {}
local registeredTargets = {}
local activeDealer = nil
local nuiReady = false
local duiReady = false
local pendingNuiPayload = nil
local activeCamera = nil
local playerHiddenByDealer = false
local playerWasVisible = true
local cr3dPanel = nil
local cr3dReplace = nil
local replaceCandidateIndex = 1
local textureScanToken = 0
local replaceCursorX = 0.5
local replaceCursorY = 0.5
-- Rå kameradelta er svært liten. Denne verdien gir omtrent samme respons som
-- en vanlig NUI-markør uten at den hopper over små knapper.
local replaceCursorSensitivity = 0.085
local lastSharedCursorAt = 0
local mirroredDuiOwner = nil
local mirroredDuiDealer = nil
local mirroredDuiPayload = nil
local cr3dFallback = false
local blockPauseUntil = 0
local requestModel
local worldDuiOverride = nil
local calibrationState = {
    active = false,
    points = {}
}
local duiState = {
    object = nil,
    txd = nil,
    txn = "shift_bilkjop_screen",
    visible = false,
    prop = nil,
    propOwned = false,
    propFallback = false,
    textureReplaced = false,
    textureDict = nil,
    textureName = nil
}
local sendNui
local refreshDealerTarget
local stopTextureScan
local vehicleImageCache = {}

local function getDealerConfig(dealerKey)
    for _, dealer in ipairs(Config.Dealers or {}) do
        if dealer.key == dealerKey then return dealer end
    end
end

local function getDealerPlacement(dealer)
    if not dealer or not dealer.dui or not dealer.dui.id then return nil end
    if GetResourceState("shift_dui_creator") ~= "started" then return nil end
    local ok, placement = pcall(function()
        return exports["shift_dui_creator"]:GetPlacement(dealer.dui.id)
    end)
    return ok and placement or nil
end

exports("GetDuiDealerOptions", function()
    local options = {}
    for _, dealer in ipairs(Config.Dealers or {}) do
        options[#options + 1] = { key = dealer.key, label = dealer.name, job = dealer.group }
    end
    return options
end)

local function interfaceMode()
    local dealer = activeDealer and getDealerConfig(activeDealer.dealerKey)
    if dealer and dealer.interfaceMode then return dealer.interfaceMode end
    return Config.Interface and Config.Interface.mode or "nui"
end

local function useDui()
    local mode = interfaceMode()
    return mode == "dui" or mode == "world_dui" or mode == "prop_dui"
end

local function useScreenSprite()
    return interfaceMode() == "dui"
end

local function useWorldDui()
    return interfaceMode() == "world_dui"
end

local function usePropDui()
    return interfaceMode() == "prop_dui"
end

local function useCr3d()
    return interfaceMode() == "cr3d"
end

local function useReplaceTexture()
    return interfaceMode() == "replace_texture"
end

local function toVec3(point)
    return vec3(point.x + 0.0, point.y + 0.0, point.z + 0.0)
end

local function getSavedWorldDui()
    if worldDuiOverride then return worldDuiOverride end

    local saved = GetResourceKvpString("shift_bilkjop_world_screen")
    if not saved then return nil end

    local data = json.decode(saved)
    if not data or not data.corners or #data.corners ~= 4 then return nil end

    worldDuiOverride = {
        corners = {
            toVec3(data.corners[1]),
            toVec3(data.corners[2]),
            toVec3(data.corners[3]),
            toVec3(data.corners[4])
        }
    }

    return worldDuiOverride
end

local function getWorldDuiCorners()
    local screen = getSavedWorldDui() or (Config.Interface and Config.Interface.worldScreen)
    if not screen then return nil end

    if screen.corners then
        return {
            topLeft = screen.corners[1],
            topRight = screen.corners[2],
            bottomRight = screen.corners[3],
            bottomLeft = screen.corners[4]
        }
    end

    if not screen.center then return nil end

    local heading = math.rad(screen.heading or 0.0)
    local rightX = math.cos(heading)
    local rightY = math.sin(heading)
    local normalX = -rightY
    local normalY = rightX
    local center = screen.center
    local depthOffset = screen.depthOffset or 0.0
    local centerX = center.x + (normalX * depthOffset)
    local centerY = center.y + (normalY * depthOffset)
    local halfWidth = (screen.width or 0.76) / 2.0
    local halfHeight = (screen.height or 0.43) / 2.0

    return {
        topLeft = vec3(centerX - (rightX * halfWidth), centerY - (rightY * halfWidth), center.z + halfHeight),
        topRight = vec3(centerX + (rightX * halfWidth), centerY + (rightY * halfWidth), center.z + halfHeight),
        bottomRight = vec3(centerX + (rightX * halfWidth), centerY + (rightY * halfWidth), center.z - halfHeight),
        bottomLeft = vec3(centerX - (rightX * halfWidth), centerY - (rightY * halfWidth), center.z - halfHeight)
    }
end

local function drawWorldDui()
    local corners = getWorldDuiCorners()
    if not corners then return nil end

    local tl = corners.topLeft
    local tr = corners.topRight
    local br = corners.bottomRight
    local bl = corners.bottomLeft

    DrawSpritePoly(tl.x, tl.y, tl.z, br.x, br.y, br.z, tr.x, tr.y, tr.z, 255, 255, 255, 255, "shift_bilkjop_dui", duiState.txn, 0.0, 0.0, 0.0, 1.0, 1.0, 0.0, 1.0, 0.0, 0.0)
    DrawSpritePoly(tl.x, tl.y, tl.z, bl.x, bl.y, bl.z, br.x, br.y, br.z, 255, 255, 255, 255, "shift_bilkjop_dui", duiState.txn, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 1.0, 1.0, 0.0)

    local visibleTl, tlX, tlY = World3dToScreen2d(tl.x, tl.y, tl.z)
    local visibleTr, trX, trY = World3dToScreen2d(tr.x, tr.y, tr.z)
    local visibleBr, brX, brY = World3dToScreen2d(br.x, br.y, br.z)
    local visibleBl, blX, blY = World3dToScreen2d(bl.x, bl.y, bl.z)
    if not visibleTl or not visibleTr or not visibleBr or not visibleBl then return nil end

    return {
        left = math.min(tlX, trX, brX, blX),
        right = math.max(tlX, trX, brX, blX),
        top = math.min(tlY, trY, brY, blY),
        bottom = math.max(tlY, trY, brY, blY),
        topLeft = { x = tlX, y = tlY },
        topRight = { x = trX, y = trY },
        bottomRight = { x = brX, y = brY },
        bottomLeft = { x = blX, y = blY }
    }
end

local function mapCursorToWorldDui(bounds, cursorX, cursorY, screenW, screenH)
    if not bounds or not bounds.topLeft then return nil end

    local pointX = cursorX / screenW
    local pointY = cursorY / screenH
    local tl = bounds.topLeft
    local tr = bounds.topRight
    local br = bounds.bottomRight
    local bl = bounds.bottomLeft
    local u = 0.5
    local v = 0.5

    for _ = 1, 8 do
        local oneMinusU = 1.0 - u
        local oneMinusV = 1.0 - v
        local x = (tl.x * oneMinusU * oneMinusV) + (tr.x * u * oneMinusV) + (br.x * u * v) + (bl.x * oneMinusU * v)
        local y = (tl.y * oneMinusU * oneMinusV) + (tr.y * u * oneMinusV) + (br.y * u * v) + (bl.y * oneMinusU * v)
        local duX = ((tr.x - tl.x) * oneMinusV) + ((br.x - bl.x) * v)
        local duY = ((tr.y - tl.y) * oneMinusV) + ((br.y - bl.y) * v)
        local dvX = ((bl.x - tl.x) * oneMinusU) + ((br.x - tr.x) * u)
        local dvY = ((bl.y - tl.y) * oneMinusU) + ((br.y - tr.y) * u)
        local determinant = (duX * dvY) - (duY * dvX)

        if math.abs(determinant) < 0.000001 then return nil end

        local errorX = pointX - x
        local errorY = pointY - y
        u = u + ((errorX * dvY) - (errorY * dvX)) / determinant
        v = v + ((duX * errorY) - (duY * errorX)) / determinant
    end

    if u < 0.0 or u > 1.0 or v < 0.0 or v > 1.0 then return nil end
    return u, v
end

local function rotationToDirection(rotation)
    local z = math.rad(rotation.z)
    local x = math.rad(rotation.x)
    local horizontal = math.abs(math.cos(x))

    return vec3(-math.sin(z) * horizontal, math.cos(z) * horizontal, math.sin(x))
end

local function raycastFromCamera(distance, direction)
    local origin = GetFinalRenderedCamCoord()
    direction = direction or rotationToDirection(GetFinalRenderedCamRot(2))
    local destination = origin + (direction * distance)
    local handle = StartShapeTestRay(origin.x, origin.y, origin.z, destination.x, destination.y, destination.z, -1, PlayerPedId(), 0)
    local _, hit, endCoords = GetShapeTestResult(handle)

    return hit == 1, endCoords
end

local function normalize(vector)
    local length = math.sqrt((vector.x * vector.x) + (vector.y * vector.y) + (vector.z * vector.z))
    if length == 0.0 then return vector end

    return vec3(vector.x / length, vector.y / length, vector.z / length)
end

local function raycastFromCursor(distance)
    local cursorX, cursorY = GetNuiCursorPosition()
    local screenW, screenH = GetActiveScreenResolution()
    local rotation = GetFinalRenderedCamRot(2)
    local forward = rotationToDirection(rotation)
    local z = math.rad(rotation.z)
    local right = vec3(math.cos(z), math.sin(z), 0.0)
    local up = normalize(vec3(
        (right.y * forward.z) - (right.z * forward.y),
        (right.z * forward.x) - (right.x * forward.z),
        (right.x * forward.y) - (right.y * forward.x)
    ))
    local horizontal = ((cursorX / screenW) - 0.5) * 2.0
    local vertical = (0.5 - (cursorY / screenH)) * 2.0
    local fov = math.tan(math.rad(GetFinalRenderedCamFov()) / 2.0)
    local aspect = screenW / screenH
    local direction = normalize(forward + (right * horizontal * fov * aspect) + (up * vertical * fov))

    return raycastFromCamera(distance, direction)
end

local function drawCalibrationText(text)
    SetTextFont(0)
    SetTextScale(0.34, 0.34)
    SetTextColour(255, 255, 255, 255)
    SetTextCentre(true)
    SetTextOutline()
    BeginTextCommandDisplayText("STRING")
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(0.5, 0.05)
end

local function drawCalibrationPreview()
    local points = calibrationState.points

    for index = 1, #points do
        local point = points[index]
        DrawMarker(28, point.x, point.y, point.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.025, 0.025, 0.025, 47, 129, 247, 220, false, false, 2, false, nil, nil, false)

        if index > 1 then
            local previous = points[index - 1]
            DrawLine(previous.x, previous.y, previous.z, point.x, point.y, point.z, 47, 129, 247, 255)
        end
    end

    if #points == 4 then
        local first = points[1]
        local last = points[4]
        DrawLine(last.x, last.y, last.z, first.x, first.y, first.z, 47, 129, 247, 255)
    end
end

local function vectorLength(vector)
    return math.sqrt((vector.x * vector.x) + (vector.y * vector.y) + (vector.z * vector.z))
end

local function dot(left, right)
    return (left.x * right.x) + (left.y * right.y) + (left.z * right.z)
end

local function rectifyCalibrationPoints(points)
    local tl = points[1]
    local tr = points[2]
    local br = points[3]
    local bl = points[4]
    local center = (tl + tr + br + bl) * 0.25
    local right = normalize(((tr - tl) + (br - bl)) * 0.5)
    local downApprox = ((bl - tl) + (br - tr)) * 0.5
    local down = normalize(downApprox - (right * dot(downApprox, right)))
    local halfWidth = (vectorLength(tr - tl) + vectorLength(br - bl)) * 0.25
    local halfHeight = (vectorLength(bl - tl) + vectorLength(br - tr)) * 0.25

    return {
        center - (right * halfWidth) - (down * halfHeight),
        center + (right * halfWidth) - (down * halfHeight),
        center + (right * halfWidth) + (down * halfHeight),
        center - (right * halfWidth) + (down * halfHeight)
    }
end

local function saveWorldDuiCalibration()
    local points = calibrationState.points
    if #points ~= 4 then return end
    points = rectifyCalibrationPoints(points)

    local serialized = { corners = {} }
    for index = 1, 4 do
        serialized.corners[index] = {
            x = points[index].x,
            y = points[index].y,
            z = points[index].z
        }
    end

    SetResourceKvp("shift_bilkjop_world_screen", json.encode(serialized))
    TriggerServerEvent("shift_bilkjop:saveDuiCalibration", serialized)
    worldDuiOverride = {
        corners = {
            points[1],
            points[2],
            points[3],
            points[4]
        }
    }

    print(("[shift_bilkjop] DUI calibration saved: %s"):format(json.encode(serialized)))
end

local function applyWorldDuiCalibration(data)
    if not data or not data.corners or #data.corners ~= 4 then
        DeleteResourceKvp("shift_bilkjop_world_screen")
        worldDuiOverride = nil
        return
    end

    SetResourceKvp("shift_bilkjop_world_screen", json.encode(data))
    worldDuiOverride = {
        corners = {
            toVec3(data.corners[1]),
            toVec3(data.corners[2]),
            toVec3(data.corners[3]),
            toVec3(data.corners[4])
        }
    }
end

local function useCameraOnly()
    return interfaceMode() == "camera"
end

local function ensureDui()
    if duiState.object then return true end

    local width = (Config.Interface and Config.Interface.duiWidth) or 1920
    local height = (Config.Interface and Config.Interface.duiHeight) or 1080
    local resource = GetCurrentResourceName()
    local url = ("https://cfx-nui-%s/html/index.html?dui=1&resource=%s"):format(resource, resource)

    duiReady = false
    duiState.object = CreateDui(url, width, height)
    if not duiState.object then return false end

    duiState.txd = CreateRuntimeTxd("shift_bilkjop_dui")
    CreateRuntimeTextureFromDuiHandle(duiState.txd, duiState.txn, GetDuiHandle(duiState.object))
    return true
end

local function ensureCr3dPanel()
    if cr3dPanel then return true end
    if GetResourceState("cr-3dnui") ~= "started" then return false end

    local dealer = activeDealer and getDealerConfig(activeDealer.dealerKey)
    local panel = dealer and dealer.dui
    if not panel or not panel.pos or not panel.normal then return false end

    -- En plassering laget i spillet overstyrer bare geometrien. Resten av
    -- innstillingene (avstand, oppløsning osv.) kommer fortsatt fra config.
    if panel.id and GetResourceState("shift_dui_creator") == "started" then
        local okPlacement, saved = pcall(function()
            return exports["shift_dui_creator"]:GetPlacement(panel.id)
        end)
        if okPlacement and saved and saved.pos and saved.normal then
            panel = setmetatable({
                pos = vec3(saved.pos.x, saved.pos.y, saved.pos.z),
                normal = vec3(saved.normal.x, saved.normal.y, saved.normal.z),
                up = saved.up and vec3(saved.up.x, saved.up.y, saved.up.z) or panel.up,
                width = saved.width or panel.width,
                height = saved.height or panel.height,
                resW = saved.resW or panel.resW,
                resH = saved.resH or panel.resH
            }, { __index = panel })
        end
    end

    local resource = GetCurrentResourceName()
    local url = ("nui://%s/html/index.html?dui=1&resource=%s"):format(resource, resource)
    local ok, panelId = pcall(function()
        return exports["cr-3dnui"]:CreatePanel({
            url = url,
            resW = panel.resW or (Config.Interface and Config.Interface.duiWidth) or 1280,
            resH = panel.resH or (Config.Interface and Config.Interface.duiHeight) or 720,
            pos = panel.pos,
            normal = panel.normal,
            up = panel.up,
            width = panel.width or 0.8,
            height = panel.height or 0.45,
            alpha = panel.alpha or 255,
            enabled = true,
            zOffset = panel.zOffset or 0.001,
            faceCamera = panel.faceCamera ~= false,
            frontOnly = panel.frontOnly == true
        })
    end)

    if not ok or not panelId then return false end
    cr3dPanel = panelId
    duiReady = false
    return true
end

local function destroyCr3dPanel()
    if not cr3dPanel then return end
    pcall(function() exports["cr-3dnui"]:DestroyPanel(cr3dPanel) end)
    cr3dPanel = nil
    duiReady = false
end

local function destroyReplaceTexture()
    if not cr3dReplace then return end
    pcall(function() exports["cr-3dnui"]:DestroyReplaceTexture(cr3dReplace) end)
    cr3dReplace = nil
    duiReady = false
end

RegisterNetEvent("shift_dui_creator:placementUpdated", function(id)
    local dealerKey = id and id:match("^shift_bilkjop:(.+)$")
    if dealerKey and refreshDealerTarget then
        CreateThread(function() Wait(250) refreshDealerTarget(dealerKey) end)
    end

    if activeDealer and useCr3d() then
        local dealer = getDealerConfig(activeDealer.dealerKey)
        if dealer and dealer.dui and dealer.dui.id == id then
            local wasVisible = duiState.visible
            destroyCr3dPanel()
            if wasVisible then ensureCr3dPanel() end
        end
    end
end)

local function ensurePropDui(forceDealerKey)
    if not forceDealerKey and not usePropDui() and not useReplaceTexture() then return end
    local dealer = activeDealer and getDealerConfig(activeDealer.dealerKey) or (forceDealerKey and getDealerConfig(forceDealerKey))
    local preset = dealer and dealer.duiProp and Config.DuiProps and Config.DuiProps[dealer.duiProp]
    local propConfig = preset or (Config.Interface and Config.Interface.propDui)
    if not propConfig or propConfig.enabled == false then return end

    if not duiState.prop or not DoesEntityExist(duiState.prop) then
        local model = propConfig.model or "hei_prop_hei_monitor_overlay"
        local hash = requestModel(model)
        if hash then
            local coords = (dealer and dealer.duiPropCoords) or propConfig.coords or (dealer and dealer.coords) or vec4(-577.07800292969, -609.85900878906, 27.72, 184.81)
            if dealer and dealer.dui and dealer.dui.id and GetResourceState("shift_dui_creator") == "started" then
                local okPlacement, placement = pcall(function()
                    return exports["shift_dui_creator"]:GetPlacement(dealer.dui.id)
                end)
                if okPlacement and placement and placement.prop and placement.prop.coords then
                    local saved = placement.prop
                    coords = vec4(saved.coords.x, saved.coords.y, saved.coords.z, saved.heading or 0.0)
                    hash = requestModel(model)
                end
            end
            local existing = GetClosestObjectOfType(coords.x, coords.y, coords.z, 0.12, hash, false, false, false)
            if existing and existing ~= 0 then
                duiState.prop = existing
                duiState.propOwned = false
            else
                duiState.prop = CreateObject(hash, coords.x, coords.y, coords.z, false, false, false)
                SetEntityHeading(duiState.prop, coords.w or 0.0)
                FreezeEntityPosition(duiState.prop, true)
                duiState.propOwned = true
            end
            duiState.propFallback = false
        else
            duiState.propFallback = true
        end
    end

    if useReplaceTexture() or duiState.textureReplaced then return end

    local textureDict = propConfig.textureDict or propConfig.model
    local textureName = propConfig.textureName or propConfig.model
    if textureDict and textureName and duiState.txd then
        AddReplaceTexture(textureDict, textureName, "shift_bilkjop_dui", duiState.txn)
        duiState.textureReplaced = true
        duiState.textureDict = textureDict
        duiState.textureName = textureName
    end
end


local function getReplaceConfig()
    local dealer = activeDealer and getDealerConfig(activeDealer.dealerKey) or getDealerConfig("politi")
    return dealer and dealer.duiTexture, dealer
end

local function ensureReplaceTexture()
    if cr3dReplace then return true end
    if GetResourceState("cr-3dnui") ~= "started" then return false end

    local texture, dealer = getReplaceConfig()
    if not texture or not texture.origTxd or not texture.candidates or #texture.candidates == 0 then return false end

    local savedIndex = GetResourceKvpInt(("shift_bilkjop_texture_%s_%s"):format(dealer.key, texture.origTxd))
    if savedIndex >= 1 and savedIndex <= #texture.candidates then replaceCandidateIndex = savedIndex end
    local txn = texture.candidates[replaceCandidateIndex]
    local resource = GetCurrentResourceName()
    local url = ("nui://%s/html/index.html?dui=1&resource=%s"):format(resource, resource)
    local propPreset = dealer.duiProp and Config.DuiProps and Config.DuiProps[dealer.duiProp]

    local ok, replaceId = pcall(function()
        return exports["cr-3dnui"]:CreateReplaceTexture({
            url = url,
            resW = (dealer.dui and dealer.dui.resW) or (Config.Interface and Config.Interface.duiWidth) or 1280,
            resH = (dealer.dui and dealer.dui.resH) or (Config.Interface and Config.Interface.duiHeight) or 778,
            model = propPreset and joaat(propPreset.model) or nil,
            owner = resource,
            origTxd = texture.origTxd,
            origTxn = txn
        })
    end)
    if not ok or not replaceId then return false end

    cr3dReplace = replaceId
    duiReady = false
    print(("[shift_bilkjop] ReplaceTexture %d/%d: %s / %s"):format(replaceCandidateIndex, #texture.candidates, texture.origTxd, txn))
    return true
end

local function getPropDuiBounds()
    if not duiState.prop or not DoesEntityExist(duiState.prop) then return nil end

    local dealer = activeDealer and getDealerConfig(activeDealer.dealerKey)
    local preset = dealer and dealer.duiProp and Config.DuiProps and Config.DuiProps[dealer.duiProp]
    local propConfig = preset or (Config.Interface and Config.Interface.propDui) or {}
    local plane = propConfig.screenPlane
    if not plane or not plane.center then return nil end

    local center = plane.center
    local halfWidth = (plane.width or 1.0) * 0.5
    local halfHeight = (plane.height or 1.0) * 0.5
    local offsets = {
        vec3(center.x - halfWidth, center.y, center.z + halfHeight),
        vec3(center.x + halfWidth, center.y, center.z + halfHeight),
        vec3(center.x + halfWidth, center.y, center.z - halfHeight),
        vec3(center.x - halfWidth, center.y, center.z - halfHeight)
    }
    local projected = {}

    for index = 1, 4 do
        local offset = offsets[index]
        local point = GetOffsetFromEntityInWorldCoords(duiState.prop, offset.x, offset.y, offset.z)
        local visible, screenX, screenY = World3dToScreen2d(point.x, point.y, point.z)
        if not visible then return nil end
        projected[index] = { x = screenX, y = screenY }
    end

    return {
        left = math.min(projected[1].x, projected[2].x, projected[3].x, projected[4].x),
        right = math.max(projected[1].x, projected[2].x, projected[3].x, projected[4].x),
        top = math.min(projected[1].y, projected[2].y, projected[3].y, projected[4].y),
        bottom = math.max(projected[1].y, projected[2].y, projected[3].y, projected[4].y),
        topLeft = projected[1],
        topRight = projected[2],
        bottomRight = projected[3],
        bottomLeft = projected[4]
    }
end

local function clearPropDui()
    if duiState.textureReplaced and duiState.textureDict and duiState.textureName then
        RemoveReplaceTexture(duiState.textureDict, duiState.textureName)
    end

    if duiState.propOwned and duiState.prop and DoesEntityExist(duiState.prop) then
        DeleteEntity(duiState.prop)
    end

    duiState.prop = nil
    duiState.propOwned = false
    duiState.propFallback = false
    duiState.textureReplaced = false
    duiState.textureDict = nil
    duiState.textureName = nil
end

local function stopDealerCamera()
    if not activeCamera then return end

    RenderScriptCams(false, true, 500, true, true)
    DestroyCam(activeCamera, false)
    activeCamera = nil
    ClearFocus()
end

local function setDealerPlayerHidden(hidden)
    local ped = PlayerPedId()
    if hidden then
        if playerHiddenByDealer then return end
        playerWasVisible = IsEntityVisible(ped)
        SetEntityVisible(ped, false, false)
        playerHiddenByDealer = true
    elseif playerHiddenByDealer then
        if playerWasVisible then SetEntityVisible(ped, true, false) end
        playerHiddenByDealer = false
    end
end

local function closeDealerUi()
    if stopTextureScan then stopTextureScan(false) end
    SetNuiFocusKeepInput(false)
    SetNuiFocus(false, false)
    pcall(function() exports.ox_target:disableTargeting(false) end)
    SetPauseMenuActive(false)
    blockPauseUntil = GetGameTimer() + 750
    sendNui("close")
    activeDealer = nil
    pendingNuiPayload = nil
    duiState.visible = false
    destroyCr3dPanel()
    destroyReplaceTexture()
    clearPropDui()
    stopDealerCamera()
    setDealerPlayerHidden(false)
end

local function startDealerCamera()
    local cameraConfig = Config.Interface and Config.Interface.camera
    if not cameraConfig or not cameraConfig.target then return end

    stopDealerCamera()

    local target = cameraConfig.target
    local offset = cameraConfig.offset or vec3(0.0, -1.25, 0.72)
    local camCoords = cameraConfig.coords or vec3(target.x + offset.x, target.y + offset.y, target.z + offset.z)

    local dealer = activeDealer and getDealerConfig(activeDealer.dealerKey)
    local placement = getDealerPlacement(dealer)
    local laptopCamera = useReplaceTexture() and duiState.prop and DoesEntityExist(duiState.prop)
    if laptopCamera then
        -- Samme orientering som cr-3dnui_laptopdemo: skjermen på
        -- prop_laptop_lester vender mot entity LEFT (-right).
        local right, _, _, propPos = GetEntityMatrix(duiState.prop)
        local length = math.sqrt(right.x * right.x + right.y * right.y + right.z * right.z)
        if length < 0.0001 then length = 1.0 end
        local screenSide = cameraConfig.screenSide or 1.0
        local screenNormal = vec3(-right.x / length, -right.y / length, -right.z / length) * screenSide
        local distance = cameraConfig.replaceDistance or 0.36
        local height = cameraConfig.replaceHeight or 0.18
        target = vec3(propPos.x, propPos.y, propPos.z + (cameraConfig.replaceTargetHeight or 0.16))
        camCoords = propPos + (screenNormal * distance) + vec3(0.0, 0.0, height)
    elseif placement and placement.prop and placement.prop.coords then
        local prop = placement.prop
        local heading = math.rad(prop.heading or 0.0)
        local side = placement.cameraSide or 1
        local forward = vec3(-math.sin(heading), math.cos(heading), 0.0)
        target = vec3(prop.coords.x, prop.coords.y, prop.coords.z + 0.28)
        camCoords = target + (forward * (1.05 * side)) + vec3(0.0, 0.0, 0.12)
    end

    activeCamera = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    SetCamCoord(activeCamera, camCoords.x, camCoords.y, camCoords.z)

    if laptopCamera then
        PointCamAtEntity(activeCamera, duiState.prop, 0.0, 0.0, cameraConfig.replaceTargetHeight or 0.16, true)
    elseif placement and placement.prop then
        PointCamAtCoord(activeCamera, target.x, target.y, target.z)
    elseif cameraConfig.heading then
        SetCamRot(activeCamera, cameraConfig.pitch or 0.0, cameraConfig.roll or 0.0, cameraConfig.heading + 0.0, 2)
    else
        PointCamAtCoord(activeCamera, target.x, target.y, target.z + 0.22)
    end

    SetCamFov(activeCamera, laptopCamera and (cameraConfig.replaceFov or 38.0) or (cameraConfig.fov or 52.0))
    if laptopCamera then
        SetCamDofStrength(activeCamera, 0.0)
        SetCamUseShallowDofMode(activeCamera, false)
        SetCamMotionBlurStrength(activeCamera, 0.0)
    end
    SetFocusPosAndVel(target.x, target.y, target.z, 0.0, 0.0, 0.0)
    RenderScriptCams(true, true, cameraConfig.transition or 900, true, true)
end

local function getLaptopCursorScreenPosition(u, v)
    if not duiState.prop or not DoesEntityExist(duiState.prop) then return u, v end
    local cameraConfig = Config.Interface and Config.Interface.camera or {}
    if cameraConfig.screenFlipX then u = 1.0 - u end
    if cameraConfig.screenFlipY then v = 1.0 - v end

    local right, forward, up, pos = GetEntityMatrix(duiState.prop)
    local width = cameraConfig.screenWidth or 0.405
    local height = cameraConfig.screenHeight or 0.228
    local center = pos + (up * (cameraConfig.screenCenterZ or 0.165)) - (right * 0.002)
    local horizontal = forward
    local topLeft = center - (horizontal * (width * 0.5)) + (up * (height * 0.5))
    local topRight = center + (horizontal * (width * 0.5)) + (up * (height * 0.5))
    local bottomLeft = center - (horizontal * (width * 0.5)) - (up * (height * 0.5))
    local bottomRight = center + (horizontal * (width * 0.5)) - (up * (height * 0.5))
    local top = topLeft + ((topRight - topLeft) * u)
    local bottom = bottomLeft + ((bottomRight - bottomLeft) * u)
    local point = top + ((bottom - top) * v)
    local visible, screenX, screenY = World3dToScreen2d(point.x, point.y, point.z)
    if not visible then return u, v end
    return screenX, screenY
end

sendNui = function(action, payload)
    local message = {
        action = action,
        payload = payload
    }

    if useReplaceTexture() then
        ensurePropDui()
        if ensureReplaceTexture() then
            exports["cr-3dnui"]:SendReplaceMessage(cr3dReplace, message)
            if action == "open" and activeDealer then
                TriggerServerEvent("shift_bilkjop:shareDuiOpen", activeDealer.dealerKey, payload)
            elseif action == "close" and activeDealer then
                TriggerServerEvent("shift_bilkjop:shareDuiClose", activeDealer.dealerKey)
            end
        end
        return
    elseif useCr3d() and not cr3dFallback then
        if ensureCr3dPanel() then
            exports["cr-3dnui"]:SendMessage(cr3dPanel, message)
        else
            SendNUIMessage(message)
        end
        return
    elseif useDui() then
        if ensureDui() then
            ensurePropDui()
            SendDuiMessage(duiState.object, json.encode(message))
        end
        return
    end

    SendNUIMessage(message)
end

RegisterNetEvent("shift_bilkjop:mirrorDuiOpen", function(owner, dealerKey, payload)
    if owner == GetPlayerServerId(PlayerId()) or activeDealer then return end
    mirroredDuiOwner = owner
    mirroredDuiDealer = dealerKey
    mirroredDuiPayload = payload
    ensurePropDui(dealerKey)
    if not ensureReplaceTexture() then return end

    CreateThread(function()
        Wait(350)
        if mirroredDuiOwner ~= owner or not cr3dReplace then return end
        exports["cr-3dnui"]:SendReplaceMessage(cr3dReplace, { action = "open", payload = payload })
    end)
end)

RegisterNetEvent("shift_bilkjop:mirrorDuiInput", function(owner, kind, first, second)
    if owner == GetPlayerServerId(PlayerId()) or activeDealer or owner ~= mirroredDuiOwner then return end
    ensurePropDui(mirroredDuiDealer or "politi")
    if not ensureReplaceTexture() then return end

    if kind == "move" then
        exports["cr-3dnui"]:SendReplaceMouseMove(cr3dReplace, first, second)
    elseif kind == "down" then
        exports["cr-3dnui"]:SendReplaceMouseDown(cr3dReplace, 0)
    elseif kind == "up" then
        exports["cr-3dnui"]:SendReplaceMouseUp(cr3dReplace, 0)
    elseif kind == "wheel" then
        exports["cr-3dnui"]:SendReplaceMouseWheel(cr3dReplace, first)
    end
end)

RegisterNetEvent("shift_bilkjop:mirrorDuiClose", function(owner)
    if owner == GetPlayerServerId(PlayerId()) or owner ~= mirroredDuiOwner then return end
    if cr3dReplace then
        exports["cr-3dnui"]:SendReplaceMessage(cr3dReplace, { action = "close" })
    end
    mirroredDuiOwner = nil
    mirroredDuiDealer = nil
    mirroredDuiPayload = nil
end)

local function openNui(payload, keepCamera)
    pendingNuiPayload = payload
    if useReplaceTexture() then ensurePropDui() end
    if (useDui() or useCr3d() or useReplaceTexture() or useCameraOnly()) and not keepCamera then
        startDealerCamera()
    end

    if useCameraOnly() then
        SetNuiFocus(false, false)
        pendingNuiPayload = nil
        duiState.visible = false
        SendNUIMessage({ action = "close" })
        return
    end

    SetNuiFocus(true, true)

    if useReplaceTexture() then
        setDealerPlayerHidden(true)
        pcall(function() exports.ox_target:disableTargeting(true) end)
        replaceCursorX = 0.5
        replaceCursorY = 0.5
        SetNuiFocus(false, false)
        SetNuiFocusKeepInput(true)
        duiState.visible = true
        ensurePropDui()
        if not ensureReplaceTexture() then
            duiState.visible = false
            SetNuiFocusKeepInput(false)
            pcall(function() exports.ox_target:disableTargeting(false) end)
            setDealerPlayerHidden(false)
            stopDealerCamera()
            QBCore.Functions.Notify("Kunne ikke opprette skjermteksturen.", "error")
        elseif duiReady then
            sendNui("open", payload)
        end
        return
    elseif useCr3d() then
        SetNuiFocusKeepInput(true)
        duiState.visible = true
        cr3dFallback = false
        if not ensureCr3dPanel() then
            cr3dFallback = true
            duiState.visible = false
            SetNuiFocusKeepInput(false)
            SendNUIMessage({ action = "open", payload = payload })
        elseif duiReady then
            sendNui("open", payload)
        end
        return
    elseif useDui() then
        SetNuiFocusKeepInput(true)
        duiState.visible = true
        if ensureDui() then
            ensurePropDui()
            if duiReady then
                sendNui("open", payload)
            end
        end
        return
    end

    if nuiReady then
        sendNui("open", payload)
    end
end

requestModel = function(model)
    if not model or model == "" then return false end

    local hash = joaat(model)
    if not IsModelInCdimage(hash) then return false end

    RequestModel(hash)
    while not HasModelLoaded(hash) do
        Wait(0)
    end

    return hash
end

local function getGradeLevel(groupData)
    if not groupData or not groupData.grade then return 0 end

    if type(groupData.grade) == "table" then
        return groupData.grade.level or groupData.grade.grade or 0
    end

    return groupData.grade or 0
end

local function getPlayerRank(player, groupType)
    if groupType == "gang" then
        return getGradeLevel(player.gang)
    end

    return getGradeLevel(player.job)
end

local function getRoleName(player, groupType)
    local group = groupType == "gang" and player.gang or player.job
    if group and type(group.grade) == "table" then
        return group.grade.name or group.grade.label or group.label or (getGradeLevel(group) == 0 and "PHS student" or ("Grad " .. getGradeLevel(group)))
    end

    local grade = getGradeLevel(group)
    if grade == 0 then return "PHS student" end

    return group and (group.label or group.name) or "Ukjent rolle"
end

local function getCharacterName(player)
    local charinfo = player and player.charinfo
    if not charinfo then return "Ukjent karakter" end

    local firstName = charinfo.firstname or charinfo.firstName or ""
    local lastName = charinfo.lastname or charinfo.lastName or ""
    local fullName = (firstName .. " " .. lastName):gsub("^%s+", ""):gsub("%s+$", "")

    return fullName ~= "" and fullName or "Ukjent karakter"
end

local function hasGroupAccess(player, group, groupType)
    if group == false then return true end
    if not player then return false end

    if groupType == "gang" then
        return player.gang and player.gang.name == group
    end

    return player.job and player.job.name == group
end

local function getDealerName(dealerKey)
    for _, dealer in ipairs(Config.Dealers) do
        if dealer.key == dealerKey then
            return dealer.name
        end
    end

    return "Bilforhandler"
end

local function getVehicleImage(model)
    local configured = Config.VehicleImages and Config.VehicleImages[model]
    local imageConfig = Config.VehicleImageProvider or {}
    local fallback = imageConfig.fallback or "assets/police-vehicle.png"

    if configured == false then return fallback, "fallback" end
    if type(configured) == "string" and configured ~= "" then return configured, "manual" end
    if vehicleImageCache[model] ~= nil then
        return vehicleImageCache[model] or fallback, vehicleImageCache[model] and "uz_AutoShot" or "fallback"
    end

    local resource = imageConfig.resource or "uz_AutoShot"
    if imageConfig.enabled ~= false and GetResourceState(resource) == "started" then
        local ok, url = pcall(function()
            return exports[resource]:getVehiclePhotoURL(string.lower(model))
        end)

        if ok and type(url) == "string" and url ~= "" then
            vehicleImageCache[model] = url
            return url, "uz_AutoShot"
        end
    end

    return fallback, "fallback"
end

local function getBalance(player)
    if player and player.money then
        return player.money[Config.PaymentMethod] or 0
    end

    return 0
end

local function getAccessCategoryByRank(rank)
    for key, category in pairs(Config.AccessCategories or {}) do
        if category.rank == rank then
            return key, category
        end
    end

    return nil, nil
end

local function buildVehiclePayload(data, access, dealerLabel, vehicleAccess)
    local vehicles = {}
    local categoriesByPermission = {}
    local defaultImage = "assets/police-vehicle.png"

    for _, vehicle in ipairs(data.vehicles or {}) do
        local permissionKey = vehicle.perms
        local categoryConfig = permissionKey and Config.AccessCategories[permissionKey]
        local rank = categoryConfig and categoryConfig.rank or vehicle.rank or 999
        local hasAccess = permissionKey and access and access[permissionKey] == true
        hasAccess = hasAccess or (vehicleAccess and vehicleAccess[vehicle.vehicle] == true)

        if not hasAccess then
            goto continue
        end

        local category = categoriesByPermission[permissionKey or rank]

        if not category then
            category = {
                rank = rank,
                key = permissionKey or ("department_" .. rank),
                title = (categoryConfig and categoryConfig.label) or dealerLabel,
                count = 0,
                locked = false,
                mode = vehicle.mode or (categoryConfig and categoryConfig.mode) or "buy"
            }
            categoriesByPermission[permissionKey or rank] = category
        end

        category.count = category.count + 1

        local vehicleImage, imageSource = getVehicleImage(vehicle.vehicle)
        vehicles[#vehicles + 1] = {
            vehicle = vehicle.vehicle,
            label = vehicle.label,
            price = vehicle.price,
            rank = rank,
            perms = permissionKey,
            type = vehicle.type or "Tjenestekjoretoy",
            image = vehicle.image or vehicleImage or defaultImage,
            imageSource = vehicle.image and "vehicle" or imageSource,
            locked = false,
            mode = category.mode
        }

        ::continue::
    end

    local categories = {}
    for _, category in pairs(categoriesByPermission) do
        categories[#categories + 1] = category
    end

    table.sort(categories, function(a, b)
        return a.rank < b.rank
    end)

    table.sort(vehicles, function(a, b)
        if a.rank == b.rank then
            return a.label < b.label
        end

        return a.rank < b.rank
    end)

    return vehicles, categories
end

local function spawnDealers()
    for _, dealer in ipairs(Config.Dealers) do
        local spawnType = dealer.spawnType or "ped"
        local model = dealer.model
        local entity

        if spawnType ~= "none" then
            local hash = requestModel(model)

            if hash and spawnType == "ped" then
                entity = CreatePed(0, hash, dealer.coords.x, dealer.coords.y, dealer.coords.z, dealer.coords.w, false, true)
                SetEntityInvincible(entity, true)
                SetBlockingOfNonTemporaryEvents(entity, true)
                FreezeEntityPosition(entity, true)
            elseif hash and spawnType == "prop" then
                entity = GetClosestObjectOfType(dealer.coords.x, dealer.coords.y, dealer.coords.z, 1.5, hash, false, false, false)

                if not entity or entity == 0 or not DoesEntityExist(entity) then
                    entity = CreateObject(hash, dealer.coords.x, dealer.coords.y, dealer.coords.z, false, true, true)
                    SetEntityHeading(entity, dealer.coords.w)
                    FreezeEntityPosition(entity, true)
                end
            end

            if entity and DoesEntityExist(entity) then
                pedDealers[#pedDealers + 1] = {
                    entity = entity,
                    entityType = spawnType,
                    group = dealer.group,
                    groupType = dealer.groupType,
                    spawnCoords = dealer.spawnCoords,
                    key = dealer.key
                }
            end
        end
    end
end

local function addDealerZoneTarget(dealer)
    local zoneKey = dealer.key .. "_zone"
    local previous = registeredTargets[zoneKey]
    if previous and previous ~= true then pcall(function() exports.ox_target:removeZone(previous) end) end

    local coords = dealer.coords
    local placement = getDealerPlacement(dealer)
    if placement and placement.prop and placement.prop.coords then
        local prop = placement.prop
        coords = vec4(prop.coords.x, prop.coords.y, prop.coords.z + 0.25, prop.heading or 0.0)
    end

    registeredTargets[zoneKey] = exports.ox_target:addBoxZone({
        coords = vec3(coords.x, coords.y, coords.z),
        size = dealer.targetSize or vec3(1.3, 1.3, 1.0),
        rotation = coords.w or 0.0,
        debug = false,
        options = {
            {
                name = "shift_bilkjop_" .. zoneKey,
                label = "Åpne kjøretøyutsalg",
                icon = "fa-solid fa-car",
                event = "custom:openDealerMenu",
                args = { spawnCoords = dealer.spawnCoords, dealerKey = dealer.key }
            }
        }
    })
end

refreshDealerTarget = function(dealerKey)
    local dealer = getDealerConfig(dealerKey)
    if dealer and ((dealer.spawnType or "ped") == "none" or dealer.key == "politi") then
        addDealerZoneTarget(dealer)
    end
end

local function registerDealerTargets()
    for _, dealer in ipairs(pedDealers) do
        if not registeredTargets[dealer.key] then
            registeredTargets[dealer.key] = true

            exports.ox_target:addLocalEntity(dealer.entity, {
                {
                    name = "shift_bilkjop_" .. dealer.key,
                    label = "Åpne kjøretøyutsalg",
                    icon = "fa-solid fa-car",
                    event = "custom:openDealerMenu",
                    args = {
                        spawnCoords = dealer.spawnCoords,
                        dealerKey = dealer.key
                    }
                }
            })
        end
    end

    for _, dealer in ipairs(Config.Dealers) do
        if (dealer.spawnType or "ped") == "none" or dealer.key == "politi" then
            local zoneKey = dealer.key .. "_zone"
            if registeredTargets[zoneKey] then
                goto continue
            end
            addDealerZoneTarget(dealer)
        end

        ::continue::
    end
end

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    CreateThread(function()
        Wait(5000)
        registerDealerTargets()
    end)
end)

CreateThread(function()
    Wait(5000)
    local player = QBCore.Functions.GetPlayerData()
    if player and player.job then
        registerDealerTargets()
    end
end)

RegisterNetEvent("custom:openDealerMenu", function(data)
    local args = data.args or data
    openDealerMenu(args.spawnCoords, args.dealerKey)
end)

RegisterNetEvent("shift_bilkjop:notify", function(message, notifyType)
    QBCore.Functions.Notify(message, notifyType or "primary")
end)

function openDealerMenu(spawnCoords, dealerKey, keepCamera)
    local player = QBCore.Functions.GetPlayerData()
    local data = Config.Vehicles[dealerKey]

    if not data then
        QBCore.Functions.Notify("Ugyldig forhandler.", "error")
        return
    end

    QBCore.Functions.TriggerCallback("shift_bilkjop:getAccessContext", function(accessContext)
        accessContext = accessContext or { access = {}, isAdmin = false, records = {}, activeRentals = {}, rentalHistory = {} }
        local departmentAccess = accessContext.departments or {}

        if not hasGroupAccess(player, data.group, data.groupType) and not (data.groupType == "gang" and departmentAccess[data.group]) then
            QBCore.Functions.Notify("Du har ikke tilgang til denne forhandleren.", "error")
            return
        end

        local playerRank = getPlayerRank(player, data.groupType)
        local vehicles, categories = buildVehiclePayload(data, accessContext.access, getDealerName(dealerKey), accessContext.vehicleAccess)

        activeDealer = {
            dealerKey = dealerKey,
            spawnCoords = spawnCoords
        }

        local payload = {
            dealerName = getDealerName(dealerKey),
            group = data.group or "public",
            groupType = data.groupType or "public",
            grade = playerRank,
            roleName = getRoleName(player, data.groupType),
            characterName = getCharacterName(player),
            citizenid = player.citizenid or "",
            balance = getBalance(player),
            paymentMethod = Config.PaymentMethod,
            vehicles = vehicles,
            categories = categories,
            access = accessContext.access,
            vehicleAccess = accessContext.vehicleAccess or {},
            accessRecords = accessContext.records,
            isAdmin = accessContext.isAdmin,
            isFullAdmin = accessContext.isFullAdmin,
            adminDepartments = accessContext.adminDepartments or {},
            departmentGroups = accessContext.departmentGroups or {},
            adminVehicles = accessContext.adminVehicles or {},
            accessCategories = Config.AccessCategories,
            activeRentals = accessContext.activeRentals or {},
            rentalHistory = accessContext.rentalHistory or {}
        }

        openNui(payload, keepCamera)
    end)
end

RegisterNUICallback("ready", function(data, cb)
    if useCameraOnly() then
        cb({ ok = true })
        return
    end

    if data and data.dui == true then
        duiReady = true
    else
        nuiReady = true
    end

    if pendingNuiPayload and (((useDui() or useCr3d() or useReplaceTexture()) and duiReady) or (not useDui() and not useCr3d() and not useReplaceTexture() and nuiReady)) then
        sendNui("open", pendingNuiPayload)
    elseif data and data.dui == true and mirroredDuiPayload and cr3dReplace then
        exports["cr-3dnui"]:SendReplaceMessage(cr3dReplace, { action = "open", payload = mirroredDuiPayload })
    end

    cb({ ok = true })
end)

RegisterNUICallback("close", function(_, cb)
    closeDealerUi()
    cb({ ok = true })
end)

RegisterNUICallback("purchase", function(data, cb)
    if not activeDealer or not data or not data.vehicle then
        cb({ ok = false })
        return
    end

    TriggerServerEvent("custom:attemptPurchase", activeDealer.dealerKey, data.vehicle, activeDealer.spawnCoords)
    cb({ ok = true })
end)

RegisterNUICallback("duiKey", function(data, cb)
    if (useDui() or useCr3d()) and duiState.visible and data and data.key then
        sendNui("key", data)
    end

    cb({ ok = true })
end)

RegisterNetEvent("shift_bilkjop:purchaseResult", function(success, message)
    sendNui("toast", {
        success = success == true,
        message = message or (success and "Takk for kjøpet." or "Noe gikk galt.")
    })

    if success and activeDealer then
        local dealer = activeDealer
        CreateThread(function()
            Wait(250)
            openDealerMenu(dealer.spawnCoords, dealer.dealerKey, true)
        end)
    end
end)

RegisterNetEvent("shift_bilkjop:phoneNotify", function(message)
    if GetResourceState("lb-phone") ~= "started" then return end

    exports["lb-phone"]:SendNotification({
        app = "Wallet",
        title = "PFT",
        content = message
    })
end)

RegisterNUICallback("saveAccess", function(data, cb)
    TriggerServerEvent("shift_bilkjop:savePlayerAccess", data.target, data.categories)
    cb({ ok = true })
end)

RegisterNUICallback("saveDepartmentAdmins", function(data, cb)
    TriggerServerEvent("shift_bilkjop:saveDepartmentAdmins", data.target, data.departments)
    cb({ ok = true })
end)

RegisterNUICallback("saveDepartmentAccess", function(data, cb)
    TriggerServerEvent("shift_bilkjop:saveDepartmentAccess", data.target, data.departments)
    cb({ ok = true })
end)

RegisterNUICallback("saveVehicleAccess", function(data, cb)
    TriggerServerEvent("shift_bilkjop:saveVehicleAccess", data.target, data.vehicles)
    cb({ ok = true })
end)

RegisterNUICallback("searchPlayers", function(data, cb)
    QBCore.Functions.TriggerCallback("shift_bilkjop:searchPlayers", function(results)
        cb(results or {})
    end, data and data.query or "")
end)

RegisterNUICallback("endRental", function(data, cb)
    QBCore.Functions.TriggerCallback("shift_bilkjop:endRental", function(result)
        cb(result or { ok = false })
    end, data and data.id or 0)
end)

local function finishCalibration(save)
    if save then
        saveWorldDuiCalibration()
    end

    calibrationState.active = false
    calibrationState.points = {}

    if activeDealer then
        duiState.visible = true
        SetNuiFocus(true, true)
        SetNuiFocusKeepInput(true)
    else
        SetNuiFocusKeepInput(false)
        SetNuiFocus(false, false)
    end
end

RegisterCommand("duicalibrate", function()
    if not useWorldDui() then
        QBCore.Functions.Notify("Sett Interface.mode til world_dui før kalibrering.", "error")
        return
    end

    if calibrationState.active then
        finishCalibration(false)
        QBCore.Functions.Notify("DUI-kalibrering avbrutt.", "error")
        return
    end

    calibrationState.active = true
    calibrationState.points = {}
    duiState.visible = false
    SetNuiFocus(true, true)
    SetNuiFocusKeepInput(true)
    QBCore.Functions.Notify("DUI-kalibrering: klikk øvre venstre hjørne først.", "primary")
end, false)

RegisterCommand("duireset", function()
    DeleteResourceKvp("shift_bilkjop_world_screen")
    worldDuiOverride = nil
    TriggerServerEvent("shift_bilkjop:resetDuiCalibration")
end, false)

local function selectTextureCandidate(index)
    local texture, dealer = getReplaceConfig()
    if not texture or not dealer or not texture.candidates or #texture.candidates == 0 then
        QBCore.Functions.Notify("Dette utsalget bruker ikke teksturerstatning.", "error")
        return
    end

    if index < 1 then index = #texture.candidates end
    if index > #texture.candidates then index = 1 end
    replaceCandidateIndex = index
    SetResourceKvpInt(("shift_bilkjop_texture_%s_%s"):format(dealer.key, texture.origTxd), replaceCandidateIndex)
    if activeDealer and useReplaceTexture() then
        destroyReplaceTexture()
        ensureReplaceTexture()
    end

    QBCore.Functions.Notify(("Skjermtekstur %d/%d: %s / %s"):format(
        replaceCandidateIndex,
        #texture.candidates,
        texture.origTxd,
        texture.candidates[replaceCandidateIndex]
    ), "primary", 8000)
end

RegisterCommand("duitexnext", function()
    selectTextureCandidate(replaceCandidateIndex + 1)
end, false)

RegisterCommand("duitexset", function(_, args)
    local index = tonumber(args[1])
    if not index then
        QBCore.Functions.Notify("Bruk /duitexset [nummer].", "error")
        return
    end
    selectTextureCandidate(math.floor(index))
end, false)

stopTextureScan = function(saved)
    textureScanToken = textureScanToken + 1
    if saved then
        local texture, dealer = getReplaceConfig()
        if texture and dealer then
            SetResourceKvpInt(("shift_bilkjop_texture_%s_%s"):format(dealer.key, texture.origTxd), replaceCandidateIndex)
            QBCore.Functions.Notify(("Skjermtekstur %d ble lagret: %s"):format(
                replaceCandidateIndex,
                texture.candidates[replaceCandidateIndex]
            ), "success", 8000)
        end
    end
end

RegisterCommand("duitexsave", function()
    stopTextureScan(true)
end, false)

RegisterCommand("duitexscan", function()
    if not activeDealer or not useReplaceTexture() then
        QBCore.Functions.Notify("Åpne bilkjøpet på monitoren før du starter tekstursøk.", "error")
        return
    end

    textureScanToken = textureScanToken + 1
    local token = textureScanToken
    QBCore.Functions.Notify("Automatisk tekstursøk startet. Trykk E når UI-en vises på monitoren.", "primary", 10000)

    CreateThread(function()
        local texture = getReplaceConfig()
        if not texture then return end
        local index = replaceCandidateIndex

        while token == textureScanToken do
            if not activeDealer or not useReplaceTexture() then
                stopTextureScan(false)
                return
            end

            selectTextureCandidate(index)
            print(("[shift_bilkjop] DUI-tekstursøk tester kandidat %d/%d: %s / %s"):format(
                index,
                #texture.candidates,
                texture.origTxd,
                texture.candidates[index]
            ))

            local startedAt = GetGameTimer()
            local acceptConfirmAt = startedAt + 1200
            local deadline = startedAt + 4500
            while token == textureScanToken and GetGameTimer() < deadline do
                Wait(0)
                DisableControlAction(0, 38, true)
                if GetGameTimer() >= acceptConfirmAt and IsDisabledControlJustPressed(0, 38) then
                    stopTextureScan(true)
                    return
                end
            end
            index = index + 1
            if index > #texture.candidates then index = 1 end
        end
    end)
end, false)

RegisterNetEvent("shift_bilkjop:setDuiCalibration", function(data)
    applyWorldDuiCalibration(data)
end)

CreateThread(function()
    Wait(1000)
    QBCore.Functions.TriggerCallback("shift_bilkjop:getDuiCalibration", function(data)
        applyWorldDuiCalibration(data)
    end)
end)

CreateThread(function()
    local labels = {
        "Klikk øvre venstre hjørne",
        "Klikk øvre høyre hjørne",
        "Klikk nedre høyre hjørne",
        "Klikk nedre venstre hjørne"
    }

    while true do
        if calibrationState.active then
            Wait(0)
            DisableControlAction(0, 24, true)
            DisableControlAction(0, 200, true)
            DisableControlAction(0, 322, true)

            drawCalibrationPreview()

            local hit, hitCoords = raycastFromCursor(10.0)
            if hit then
                DrawLine(hitCoords.x - 0.018, hitCoords.y, hitCoords.z, hitCoords.x + 0.018, hitCoords.y, hitCoords.z, 53, 193, 125, 255)
                DrawLine(hitCoords.x, hitCoords.y - 0.018, hitCoords.z, hitCoords.x, hitCoords.y + 0.018, hitCoords.z, 53, 193, 125, 255)
                DrawLine(hitCoords.x, hitCoords.y, hitCoords.z - 0.018, hitCoords.x, hitCoords.y, hitCoords.z + 0.018, 53, 193, 125, 255)
            end

            local nextIndex = #calibrationState.points + 1
            drawCalibrationText(("%s | Backspace: avbryt"):format(labels[nextIndex] or "Lagrer..."))

            if hit and IsDisabledControlJustPressed(0, 24) then
                calibrationState.points[#calibrationState.points + 1] = hitCoords

                if #calibrationState.points == 4 then
                    finishCalibration(true)
                    QBCore.Functions.Notify("DUI-kalibrering lagret.", "success")
                end
            elseif IsDisabledControlJustPressed(0, 200) or IsDisabledControlJustPressed(0, 322) then
                finishCalibration(false)
                QBCore.Functions.Notify("DUI-kalibrering avbrutt.", "error")
            end
        else
            Wait(250)
        end
    end
end)

CreateThread(function()
    while true do
        if useCameraOnly() and activeCamera then
            Wait(0)

            DisableControlAction(0, 199, true)
            DisableControlAction(0, 200, true)
            DisableControlAction(0, 322, true)

            if IsDisabledControlJustPressed(0, 200) or IsDisabledControlJustPressed(0, 322) then
                closeDealerUi()
            end
        else
            Wait(250)
        end
    end
end)

CreateThread(function()
    local leftDown = false

    while true do
        if (useDui() and duiState.visible and duiState.object)
            or (useCr3d() and duiState.visible and cr3dPanel)
            or (useReplaceTexture() and duiState.visible and cr3dReplace) then
            Wait(0)

            DisableControlAction(0, 1, true)
            DisableControlAction(0, 2, true)
            DisableControlAction(0, 21, true)
            DisableControlAction(0, 22, true)
            DisableControlAction(0, 23, true)
            DisableControlAction(0, 24, true)
            DisableControlAction(0, 25, true)
            DisableControlAction(0, 30, true)
            DisableControlAction(0, 31, true)
            DisableControlAction(0, 32, true)
            DisableControlAction(0, 33, true)
            DisableControlAction(0, 34, true)
            DisableControlAction(0, 35, true)
            DisableControlAction(0, 36, true)
            DisableControlAction(0, 37, true)
            DisableControlAction(0, 44, true)
            DisableControlAction(0, 68, true)
            DisableControlAction(0, 69, true)
            DisableControlAction(0, 70, true)
            DisableControlAction(0, 75, true)
            DisableControlAction(0, 91, true)
            DisableControlAction(0, 92, true)
            DisableControlAction(0, 140, true)
            DisableControlAction(0, 141, true)
            DisableControlAction(0, 142, true)
            DisableControlAction(0, 143, true)
            DisableControlAction(0, 199, true)
            DisableControlAction(0, 200, true)
            DisableControlAction(0, 241, true)
            DisableControlAction(0, 242, true)
            DisableControlAction(0, 257, true)
            DisableControlAction(0, 263, true)
            DisableControlAction(0, 264, true)

            local screen = (Config.Interface and Config.Interface.screen) or {}
            local x = screen.x or 0.5
            local y = screen.y or 0.5
            local w = screen.width or 0.86
            local h = screen.height or 0.82
            local worldBounds

            if useScreenSprite() then
                DrawRect(x, y, w, h, 2, 8, 14, 210)
                DrawSprite("shift_bilkjop_dui", duiState.txn, x, y, w, h, 0.0, 255, 255, 255, 255)
            elseif useWorldDui() then
                worldBounds = drawWorldDui()
            elseif usePropDui() then
                worldBounds = getPropDuiBounds()
                if not worldBounds and duiState.propFallback then
                    DrawRect(x, y, w, h, 2, 8, 14, 210)
                    DrawSprite("shift_bilkjop_dui", duiState.txn, x, y, w, h, 0.0, 255, 255, 255, 255)
                end
            end

            local screenW, screenH = GetActiveScreenResolution()
            local cursorX, cursorY
            if useReplaceTexture() then
                local dx = GetDisabledControlNormal(0, 1)
                local dy = GetDisabledControlNormal(0, 2)
                replaceCursorX = math.max(0.0, math.min(1.0, replaceCursorX + (dx * replaceCursorSensitivity)))
                replaceCursorY = math.max(0.0, math.min(1.0, replaceCursorY + (dy * replaceCursorSensitivity)))
                cursorX = replaceCursorX * screenW
                cursorY = replaceCursorY * screenH
            else
                cursorX, cursorY = GetNuiCursorPosition()
            end
            local left = worldBounds and (worldBounds.left * screenW) or ((x - (w / 2.0)) * screenW)
            local top = worldBounds and (worldBounds.top * screenH) or ((y - (h / 2.0)) * screenH)
            local panelW = worldBounds and ((worldBounds.right - worldBounds.left) * screenW) or (w * screenW)
            local panelH = worldBounds and ((worldBounds.bottom - worldBounds.top) * screenH) or (h * screenH)

            local u, v
            if useReplaceTexture() then
                u = replaceCursorX
                v = replaceCursorY
            elseif worldBounds then
                u, v = mapCursorToWorldDui(worldBounds, cursorX, cursorY, screenW, screenH)
            elseif cursorX >= left and cursorX <= left + panelW and cursorY >= top and cursorY <= top + panelH then
                u = (cursorX - left) / panelW
                v = (cursorY - top) / panelH
            end

            if u and v then
                local duiX = math.floor(u * ((Config.Interface and Config.Interface.duiWidth) or 1920))
                local duiY = math.floor(v * ((Config.Interface and Config.Interface.duiHeight) or 1080))

                if useReplaceTexture() then
                    exports["cr-3dnui"]:SendReplaceMouseMove(cr3dReplace, u, v)
                    if GetGameTimer() - lastSharedCursorAt >= 75 then
                        lastSharedCursorAt = GetGameTimer()
                        TriggerServerEvent("shift_bilkjop:shareDuiInput", "move", u, v)
                    end
                elseif useCr3d() then
                    exports["cr-3dnui"]:SendMouseMove(cr3dPanel, u, v)
                else
                    SendDuiMouseMove(duiState.object, duiX, duiY)
                end

                if IsDisabledControlJustPressed(0, 24) then
                    leftDown = true
                    if useReplaceTexture() then exports["cr-3dnui"]:SendReplaceMouseDown(cr3dReplace, 0) TriggerServerEvent("shift_bilkjop:shareDuiInput", "down") elseif useCr3d() then exports["cr-3dnui"]:SendMouseDown(cr3dPanel, "left") else SendDuiMouseDown(duiState.object, "left") end
                elseif leftDown and IsDisabledControlJustReleased(0, 24) then
                    leftDown = false
                    if useReplaceTexture() then exports["cr-3dnui"]:SendReplaceMouseUp(cr3dReplace, 0) TriggerServerEvent("shift_bilkjop:shareDuiInput", "up") elseif useCr3d() then exports["cr-3dnui"]:SendMouseUp(cr3dPanel, "left") else SendDuiMouseUp(duiState.object, "left") end
                end

                if IsDisabledControlJustPressed(0, 241) then
                    if useReplaceTexture() then exports["cr-3dnui"]:SendReplaceMouseWheel(cr3dReplace, 120) TriggerServerEvent("shift_bilkjop:shareDuiInput", "wheel", 120) elseif useCr3d() then exports["cr-3dnui"]:SendMouseWheel(cr3dPanel, 120) else SendDuiMouseWheel(duiState.object, 120, 0) end
                elseif IsDisabledControlJustPressed(0, 242) then
                    if useReplaceTexture() then exports["cr-3dnui"]:SendReplaceMouseWheel(cr3dReplace, -120) TriggerServerEvent("shift_bilkjop:shareDuiInput", "wheel", -120) elseif useCr3d() then exports["cr-3dnui"]:SendMouseWheel(cr3dPanel, -120) else SendDuiMouseWheel(duiState.object, -120, 0) end
                end
            elseif leftDown and IsDisabledControlJustReleased(0, 24) then
                leftDown = false
                if useReplaceTexture() then exports["cr-3dnui"]:SendReplaceMouseUp(cr3dReplace, 0) elseif useCr3d() then exports["cr-3dnui"]:SendMouseUp(cr3dPanel, "left") else SendDuiMouseUp(duiState.object, "left") end
                if useReplaceTexture() then TriggerServerEvent("shift_bilkjop:shareDuiInput", "up") end
            end

            if IsDisabledControlJustPressed(0, 200) or IsDisabledControlJustPressed(0, 322) then
                closeDealerUi()
            end
        else
            Wait(250)
        end
    end
end)

CreateThread(function()
    Wait(2500)
    TriggerServerEvent("shift_bilkjop:requestDuiSessions")
end)

CreateThread(function()
    while true do
        if GetGameTimer() < blockPauseUntil then
            Wait(0)
            DisableControlAction(0, 199, true)
            DisableControlAction(0, 200, true)
            DisableControlAction(0, 322, true)
            SetPauseMenuActive(false)
        else
            Wait(100)
        end
    end
end)

AddEventHandler("onResourceStop", function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end

    if duiState.object then
        DestroyDui(duiState.object)
        duiState.object = nil
    end

    destroyCr3dPanel()
    destroyReplaceTexture()

    clearPropDui()

    SetNuiFocusKeepInput(false)
    SetNuiFocus(false, false)
    pcall(function() exports.ox_target:disableTargeting(false) end)
    stopDealerCamera()
    setDealerPlayerHidden(false)
end)

CreateThread(spawnDealers)
