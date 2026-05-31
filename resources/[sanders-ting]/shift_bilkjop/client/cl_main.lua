---@type table
QBCore = exports['qb-core']:GetCoreObject()

local pedDealers = {}
local registeredTargets = {}
local activeDealer = nil
local nuiReady = false
local duiReady = false
local pendingNuiPayload = nil
local activeCamera = nil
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
    textureReplaced = false
}

local function interfaceMode()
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
        bottom = math.max(tlY, trY, brY, blY)
    }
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

local function saveWorldDuiCalibration()
    local points = calibrationState.points
    if #points ~= 4 then return end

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
    local url = ("https://cfx-nui-%s/html/index.html?dui=1"):format(resource)

    duiState.object = CreateDui(url, width, height)
    if not duiState.object then return false end

    duiState.txd = CreateRuntimeTxd("shift_bilkjop_dui")
    CreateRuntimeTextureFromDuiHandle(duiState.txd, duiState.txn, GetDuiHandle(duiState.object))
    return true
end

local function ensurePropDui()
    if not usePropDui() then return end
    local propConfig = Config.Interface and Config.Interface.propDui
    if not propConfig or propConfig.enabled == false then return end

    if not duiState.prop or not DoesEntityExist(duiState.prop) then
        local model = propConfig.model or "hei_prop_hei_monitor_overlay"
        local hash = requestModel(model)
        if hash then
            local coords = propConfig.coords or vec4(-577.07800292969, -609.85900878906, 27.72, 184.81)
            duiState.prop = CreateObject(hash, coords.x, coords.y, coords.z, false, false, false)
            SetEntityHeading(duiState.prop, coords.w or 0.0)
            FreezeEntityPosition(duiState.prop, true)
        end
    end

    if duiState.textureReplaced then return end

    local textureDict = propConfig.textureDict or propConfig.model
    local textureName = propConfig.textureName or propConfig.model
    if textureDict and textureName and duiState.txd then
        AddReplaceTexture(textureDict, textureName, "shift_bilkjop_dui", duiState.txn)
        duiState.textureReplaced = true
    end
end

local function stopDealerCamera()
    if not activeCamera then return end

    RenderScriptCams(false, true, 500, true, true)
    DestroyCam(activeCamera, false)
    activeCamera = nil
    ClearFocus()
end

local function startDealerCamera()
    local cameraConfig = Config.Interface and Config.Interface.camera
    if not cameraConfig or not cameraConfig.target then return end

    stopDealerCamera()

    local target = cameraConfig.target
    local offset = cameraConfig.offset or vec3(0.0, -1.25, 0.72)
    local camCoords = cameraConfig.coords or vec3(target.x + offset.x, target.y + offset.y, target.z + offset.z)

    activeCamera = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    SetCamCoord(activeCamera, camCoords.x, camCoords.y, camCoords.z)

    if cameraConfig.heading then
        SetCamRot(activeCamera, cameraConfig.pitch or 0.0, cameraConfig.roll or 0.0, cameraConfig.heading + 0.0, 2)
    else
        PointCamAtCoord(activeCamera, target.x, target.y, target.z + 0.22)
    end

    SetCamFov(activeCamera, cameraConfig.fov or 52.0)
    SetFocusPosAndVel(target.x, target.y, target.z, 0.0, 0.0, 0.0)
    RenderScriptCams(true, true, cameraConfig.transition or 900, true, true)
end

local function sendNui(action, payload)
    local message = {
        action = action,
        payload = payload
    }

    if useDui() then
        if ensureDui() then
            ensurePropDui()
            SendDuiMessage(duiState.object, json.encode(message))
        end
        return
    end

    SendNUIMessage(message)
end

local function openNui(payload)
    pendingNuiPayload = payload
    startDealerCamera()

    if useCameraOnly() then
        SetNuiFocus(false, false)
        pendingNuiPayload = nil
        duiState.visible = false
        SendNUIMessage({ action = "close" })
        return
    end

    SetNuiFocus(true, true)

    if useDui() then
        SetNuiFocusKeepInput(true)
        duiState.visible = true
        if ensureDui() then
            ensurePropDui()
            sendNui("open", payload)
            CreateThread(function()
                for _ = 1, 15 do
                    Wait(250)
                    if not duiState.visible or not pendingNuiPayload then
                        return
                    end

                    sendNui("open", pendingNuiPayload)
                end
            end)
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

local function buildVehiclePayload(data, access, dealerLabel)
    local vehicles = {}
    local categoriesByRank = {}
    local defaultImage = "assets/police-vehicle.png"
    local usesAccessCategories = data.group == "police" and data.groupType == "job"

    for _, vehicle in ipairs(data.vehicles or {}) do
        local rank = vehicle.rank or 0
        local accessKey, categoryConfig = getAccessCategoryByRank(rank)
        local hasAccess = usesAccessCategories and accessKey and access and access[accessKey] or not usesAccessCategories

        if not hasAccess then
            goto continue
        end

        local category = categoriesByRank[rank]

        if not category then
            category = {
                rank = rank,
                key = accessKey or ("department_" .. rank),
                title = usesAccessCategories and categoryConfig.label or dealerLabel,
                subtitle = usesAccessCategories and (rank == 0 and "Kun for grad 0" or "Tilgang gitt av politimester") or "Avdelingskjøretøy",
                count = 0,
                locked = false,
                mode = usesAccessCategories and (categoryConfig.mode or (rank == 0 and "rent" or "buy")) or "rent"
            }
            categoriesByRank[rank] = category
        end

        category.count = category.count + 1

        vehicles[#vehicles + 1] = {
            vehicle = vehicle.vehicle,
            label = vehicle.label,
            price = vehicle.price,
            rank = rank,
            type = vehicle.type or "Tjenestekjoretoy",
            image = vehicle.image or (Config.VehicleImages and Config.VehicleImages[vehicle.vehicle]) or defaultImage,
            locked = false,
            mode = category.mode
        }

        ::continue::
    end

    local categories = {}
    for _, category in pairs(categoriesByRank) do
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

            registeredTargets[zoneKey] = true

            exports.ox_target:addBoxZone({
                coords = vec3(dealer.coords.x, dealer.coords.y, dealer.coords.z),
                size = vec3(1.3, 1.3, 1.0),
                rotation = dealer.coords.w or 0.0,
                debug = false,
                options = {
                    {
                        name = "shift_bilkjop_" .. zoneKey,
                        label = "Åpne kjøretøyutsalg",
                        icon = "fa-solid fa-car",
                        event = "custom:openDealerMenu",
                        args = {
                            spawnCoords = dealer.spawnCoords,
                            dealerKey = dealer.key
                        }
                    }
                }
            })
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

function openDealerMenu(spawnCoords, dealerKey)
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
        local vehicles, categories = buildVehiclePayload(data, accessContext.access, getDealerName(dealerKey))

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
            accessRecords = accessContext.records,
            isAdmin = accessContext.isAdmin,
            isFullAdmin = accessContext.isFullAdmin,
            adminDepartments = accessContext.adminDepartments or {},
            departmentGroups = accessContext.departmentGroups or {},
            accessCategories = Config.AccessCategories,
            activeRentals = accessContext.activeRentals or {},
            rentalHistory = accessContext.rentalHistory or {}
        }

        openNui(payload)
    end)
end

RegisterNUICallback("ready", function(data, cb)
    if useCameraOnly() then
        cb({ ok = true })
        return
    end

    if useDui() and data and data.dui == true then
        duiReady = true
    elseif not useDui() then
        nuiReady = true
    end

    if pendingNuiPayload and ((useDui() and duiReady) or (not useDui() and nuiReady)) then
        sendNui("open", pendingNuiPayload)
    end

    cb({ ok = true })
end)

RegisterNUICallback("close", function(_, cb)
    SetNuiFocusKeepInput(false)
    SetNuiFocus(false, false)
    activeDealer = nil
    pendingNuiPayload = nil
    duiState.visible = false
    stopDealerCamera()
    cb({ ok = true })
end)

RegisterNUICallback("purchase", function(data, cb)
    if not activeDealer or not data or not data.vehicle then
        cb({ ok = false })
        return
    end

    TriggerServerEvent("custom:attemptPurchase", activeDealer.dealerKey, data.vehicle, activeDealer.spawnCoords)
    SetNuiFocusKeepInput(false)
    SetNuiFocus(false, false)
    sendNui("close")
    activeDealer = nil
    pendingNuiPayload = nil
    duiState.visible = false
    stopDealerCamera()

    cb({ ok = true })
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
                DrawMarker(28, hitCoords.x, hitCoords.y, hitCoords.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.018, 0.018, 0.018, 53, 193, 125, 255, false, false, 2, false, nil, nil, false)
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
                activeDealer = nil
                pendingNuiPayload = nil
                stopDealerCamera()
            end
        else
            Wait(250)
        end
    end
end)

CreateThread(function()
    local leftDown = false

    while true do
        if useDui() and duiState.visible and duiState.object then
            Wait(0)

            DisableControlAction(0, 1, true)
            DisableControlAction(0, 2, true)
            DisableControlAction(0, 24, true)
            DisableControlAction(0, 25, true)
            DisableControlAction(0, 37, true)
            DisableControlAction(0, 68, true)
            DisableControlAction(0, 69, true)
            DisableControlAction(0, 70, true)
            DisableControlAction(0, 91, true)
            DisableControlAction(0, 92, true)
            DisableControlAction(0, 142, true)
            DisableControlAction(0, 199, true)
            DisableControlAction(0, 200, true)
            DisableControlAction(0, 241, true)
            DisableControlAction(0, 242, true)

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
            end

            local cursorX, cursorY = GetNuiCursorPosition()
            local screenW, screenH = GetActiveScreenResolution()
            local left = worldBounds and (worldBounds.left * screenW) or ((x - (w / 2.0)) * screenW)
            local top = worldBounds and (worldBounds.top * screenH) or ((y - (h / 2.0)) * screenH)
            local panelW = worldBounds and ((worldBounds.right - worldBounds.left) * screenW) or (w * screenW)
            local panelH = worldBounds and ((worldBounds.bottom - worldBounds.top) * screenH) or (h * screenH)

            if cursorX >= left and cursorX <= left + panelW and cursorY >= top and cursorY <= top + panelH then
                local duiX = math.floor(((cursorX - left) / panelW) * ((Config.Interface and Config.Interface.duiWidth) or 1920))
                local duiY = math.floor(((cursorY - top) / panelH) * ((Config.Interface and Config.Interface.duiHeight) or 1080))

                SendDuiMouseMove(duiState.object, duiX, duiY)

                if IsDisabledControlJustPressed(0, 24) then
                    leftDown = true
                    SendDuiMouseDown(duiState.object, "left")
                elseif leftDown and IsDisabledControlJustReleased(0, 24) then
                    leftDown = false
                    SendDuiMouseUp(duiState.object, "left")
                end

                if IsDisabledControlJustPressed(0, 241) then
                    SendDuiMouseWheel(duiState.object, 120, 0)
                elseif IsDisabledControlJustPressed(0, 242) then
                    SendDuiMouseWheel(duiState.object, -120, 0)
                end
            elseif leftDown and IsDisabledControlJustReleased(0, 24) then
                leftDown = false
                SendDuiMouseUp(duiState.object, "left")
            end

            if IsDisabledControlJustPressed(0, 200) or IsDisabledControlJustPressed(0, 322) then
                SetNuiFocusKeepInput(false)
                SetNuiFocus(false, false)
                activeDealer = nil
                pendingNuiPayload = nil
                duiState.visible = false
                stopDealerCamera()
                sendNui("close")
            end
        else
            Wait(250)
        end
    end
end)

AddEventHandler("onResourceStop", function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end

    if duiState.object then
        DestroyDui(duiState.object)
        duiState.object = nil
    end

    if duiState.prop and DoesEntityExist(duiState.prop) then
        DeleteEntity(duiState.prop)
        duiState.prop = nil
    end

    SetNuiFocusKeepInput(false)
    SetNuiFocus(false, false)
    stopDealerCamera()
end)

RegisterNetEvent("custom:spawnPurchasedVehicle", function(model, plate, coords)
    local hash = requestModel(model)
    if not hash then return end

    local veh = CreateVehicle(hash, coords.x, coords.y, coords.z, coords.w, true, false)

    SetVehicleNumberPlateText(veh, plate)
    SetEntityAsMissionEntity(veh, true, true)
    SetVehicleHasBeenOwnedByPlayer(veh, true)
    SetVehRadioStation(veh, 'OFF')
    SetVehicleFuelLevel(veh, 100.0)

    TaskWarpPedIntoVehicle(PlayerPedId(), veh, -1)
    TriggerEvent("vehiclekeys:client:SetOwner", plate)
end)

CreateThread(spawnDealers)
