local reverseCamera

local function getRgbColors()
    local colors = {
        hair = {},
        makeUp = {}
    }

    for i = 0, GetNumHairColors() - 1 do
        colors.hair[i+1] = {GetPedHairRgbColor(i)}
    end

    for i = 0, GetNumMakeupColors() - 1 do
        colors.makeUp[i+1] = {GetPedMakeupRgbColor(i)}
    end

    return colors
end

local playerAppearance

local function getAppearance()
    if not playerAppearance then
        playerAppearance = client.getPedAppearance(PlayerPedId())
    end

    return playerAppearance
end
client.getAppearance = getAppearance

local function addToBlacklist(item, drawable, drawableId, blacklistSettings)
    if drawable == drawableId and item.textures then
        for i = 1, #item.textures do
            blacklistSettings.textures[#blacklistSettings.textures + 1] = item.textures[i]
        end
    end
    if not item.textures or #item.textures == 0 then
        blacklistSettings.drawables[#blacklistSettings.drawables + 1] = drawable
    end
end

local function listContains(items, item)
    for i = 1, #items do
        if items[i] == item then
            return true
        end
    end
    return false
end

local function listContainsAny(items, containedItems)
    for i = 1, #items do
        if listContains(containedItems, items[i]) then
            return true
        end
    end
    return false
end

local function allowedForPlayer(item, allowedAces)
    return (item.jobs and listContains(item.jobs, client.job.name)) or (item.gangs and listContains(item.gangs, client.gang.name)) or (item.aces and listContainsAny(item.aces, allowedAces) or (item.citizenids and listContains(item.citizenids, client.citizenid)))
end

local function filterPedModelsForPlayer(pedConfigs)
    local playerPeds = {}
    local allowedAces = lib.callback.await("illenium-appearance:server:GetPlayerAces", false)

    for i = 1, #pedConfigs do
        local config = pedConfigs[i]
        if (not config.jobs and not config.gangs and not config.aces and not config.citizenids) or allowedForPlayer(config, allowedAces) then
            for j = 1, #config.peds do
                playerPeds[#playerPeds + 1] = config.peds[j]
            end
        end
    end
    return playerPeds
end

local function filterTattoosByGender(tattoos)
    local filtered = {}
    local gender = client.getPedDecorationType()
    for k, v in pairs(tattoos) do
        filtered[k] = {}
        for i = 1, #v do
            local tattoo = v[i]
            if tattoo["hash" .. gender:gsub("^%l", string.upper)] ~= "" then
                filtered[k][#filtered[k] + 1] = tattoo
            end
        end
    end
    return filtered
end

local function filterBlacklistSettings(items, drawableId)
    local blacklistSettings = {
        drawables = {},
        textures = {}
    }

    local allowedAces = lib.callback.await("illenium-appearance:server:GetPlayerAces", false)

    for i = 1, #items do
        local item = items[i]
        if not allowedForPlayer(item, allowedAces) and item.drawables then
            for j = 0, #item.drawables do
                addToBlacklist(item, item.drawables[j], drawableId, blacklistSettings)
            end
        end
    end

    return blacklistSettings
end

local function componentBlacklistMap(gender, componentId)
    local genderSettings = Config.Blacklist[gender].components
    if componentId == 1 then
        return genderSettings.masks
    elseif componentId == 3 then
        return genderSettings.upperBody
    elseif componentId == 4 then
        return genderSettings.lowerBody
    elseif componentId == 5 then
        return genderSettings.bags
    elseif componentId == 6 then
        return genderSettings.shoes
    elseif componentId == 7 then
        return genderSettings.scarfAndChains
    elseif componentId == 8 then
        return genderSettings.shirts
    elseif componentId == 9 then
        return genderSettings.bodyArmor
    elseif componentId == 10 then
        return genderSettings.decals
    elseif componentId == 11 then
        return genderSettings.jackets
    end

    return {}
end

local function propBlacklistMap(gender, propId)
    local genderSettings = Config.Blacklist[gender].props

    if propId == 0 then
        return genderSettings.hats
    elseif propId == 1 then
        return genderSettings.glasses
    elseif propId == 2 then
        return genderSettings.ear
    elseif propId == 6 then
        return genderSettings.watches
    elseif propId == 7 then
        return genderSettings.bracelets
    end

    return {}
end

local function getComponentSettings(ped, componentId)
    local drawableId = GetPedDrawableVariation(ped, componentId)
    local gender = client.getPedDecorationType()

    local blacklistSettings = {
        drawables = {},
        textures = {}
    }

    if client.isPedFreemodeModel(ped) then
        blacklistSettings = filterBlacklistSettings(componentBlacklistMap(gender, componentId), drawableId)
    end

    return {
        component_id = componentId,
        drawable = {
            min = 0,
            max = GetNumberOfPedDrawableVariations(ped, componentId) - 1
        },
        texture = {
            min = 0,
            max = GetNumberOfPedTextureVariations(ped, componentId, drawableId) - 1
        },
        blacklist = blacklistSettings
    }
end
client.getComponentSettings = getComponentSettings

local function getPropSettings(ped, propId)
    local drawableId = GetPedPropIndex(ped, propId)
    local gender = client.getPedDecorationType()

    local blacklistSettings = {
        drawables = {},
        textures = {}
    }

    if client.isPedFreemodeModel(ped) then
        blacklistSettings = filterBlacklistSettings(propBlacklistMap(gender, propId), drawableId)
    end

    local settings = {
        prop_id = propId,
        drawable = {
            min = -1,
            max = GetNumberOfPedPropDrawableVariations(ped, propId) - 1
        },
        texture = {
            min = -1,
            max = GetNumberOfPedPropTextureVariations(ped, propId, drawableId) - 1
        },
        blacklist = blacklistSettings
    }
    return settings
end
client.getPropSettings = getPropSettings

local function getHairSettings(ped)
    local colors = getRgbColors()
    local gender = client.getPedDecorationType()
    local blacklistSettings = {
        drawables = {},
        textures = {}
    }

    if client.isPedFreemodeModel(ped) then
        blacklistSettings = filterBlacklistSettings(Config.Blacklist[gender].hair, GetPedDrawableVariation(ped, 2))
    end

    local settings = {
        style = {
            min = 0,
            max = GetNumberOfPedDrawableVariations(ped, 2) - 1
        },
        color = {
            items = colors.hair
        },
        highlight = {
            items = colors.hair
        },
        texture = {
            min = 0,
            max = GetNumberOfPedTextureVariations(ped, 2, GetPedDrawableVariation(ped, 2)) - 1
        },
        blacklist = blacklistSettings
    }

    return settings
end
client.getHairSettings = getHairSettings

local function getAppearanceSettings()
    local ped = {
        model = {
            items = filterPedModelsForPlayer(Config.Peds.pedConfig)
        }
    }

    local tattoos = {
        items = filterTattoosByGender(Config.Tattoos),
        opacity = {
            min = 0.1,
            max = 1,
            factor = 0.1,
        }
    }

    local components = {}
    for i = 1, #constants.PED_COMPONENTS_IDS do
        components[i] = getComponentSettings(PlayerPedId(), constants.PED_COMPONENTS_IDS[i])
    end

    local props = {}
    for i = 1, #constants.PED_PROPS_IDS do
        props[i] = getPropSettings(PlayerPedId(), constants.PED_PROPS_IDS[i])
    end

    local headBlend = {
        shapeFirst = {
            min = 0,
            max = 45
        },
        shapeSecond = {
            min = 0,
            max = 45
        },
        shapeThird = {
            min = 0,
            max = 45
        },
        skinFirst = {
            min = 0,
            max = 45
        },
        skinSecond = {
            min = 0,
            max = 45
        },
        skinThird = {
            min = 0,
            max = 45
        },
        shapeMix = {
            min = 0,
            max = 1,
            factor = 0.1,
        },
        skinMix = {
            min = 0,
            max = 1,
            factor = 0.1,
        },
        thirdMix = {
            min = 0,
            max = 1,
            factor = 0.1,
        }
    }

    local size = #constants.FACE_FEATURES
    local faceFeatures = table.create(0, size)
    for i = 1, size do
        local feature = constants.FACE_FEATURES[i]
        faceFeatures[feature] = { min = -1, max = 1, factor = 0.1}
    end

    local colors = getRgbColors()

    local colorMap = {
        beard = colors.hair,
        eyebrows = colors.hair,
        chestHair = colors.hair,
        makeUp = colors.makeUp,
        blush = colors.makeUp,
        lipstick = colors.makeUp,
    }

    size = #constants.HEAD_OVERLAYS
    local headOverlays = table.create(0, size)

    for i = 1, size do
        local overlay = constants.HEAD_OVERLAYS[i]
        local settings = {
            style = {
                min = 0,
                max = GetPedHeadOverlayNum(i - 1) - 1
            },
            opacity = {
                min = 0,
                max = 1,
                factor = 0.1,
            }
        }

        if colorMap[overlay] then
            settings.color = {
                items = colorMap[overlay]
            }
        end

        headOverlays[overlay] = settings
    end

    local eyeColor = {
        min = 0,
        max = 30
    }

    return {
        ped = ped,
        components = components,
        props = props,
        headBlend = headBlend,
        faceFeatures = faceFeatures,
        headOverlays = headOverlays,
        hair = getHairSettings(PlayerPedId()),
        eyeColor = eyeColor,
        tattoos = tattoos
    }
end
client.getAppearanceSettings = getAppearanceSettings

local config
function client.getConfig() return config end

-- One camera belongs to one editor session. No delayed interpolation can
-- take ownership of the next session's camera after closing/reopening.
local currentCamera, cameraHandle
local playerCoords, playerHeading
local cameraPan, cameraFov = 0.0, 49.0
local cameraSide = 0.0
local editorGeneration = 0
local originalVisibility, originalAlpha, originalInvincible

local function livePed()
    local ped = PlayerPedId()
    if ped == 0 or not DoesEntityExist(ped) then return nil end
    return ped
end

local function updateCamera()
    local ped = livePed()
    if not config or not ped or not cameraHandle or not DoesCamExist(cameraHandle) then return false end
    local preset = constants.CAMERAS[currentCamera]
    if not preset then return false end
    local coords, point = table.unpack(preset)
    local origin = GetEntityCoords(ped)
    -- Keep the camera in front of the initial heading while the player rotates.
    local heading = math.rad(playerHeading or GetEntityHeading(ped))
    local function offset(x, y, z)
        return origin.x + x * math.cos(heading) - y * math.sin(heading),
            origin.y + x * math.sin(heading) + y * math.cos(heading), origin.z + z
    end
    local x,y,z = offset(coords.x + cameraSide, coords.y, coords.z + cameraPan)
    local tx,ty,tz = offset(point.x, point.y, point.z + cameraPan)
    SetCamCoord(cameraHandle,x,y,z)
    PointCamAtCoord(cameraHandle,tx,ty,tz)
    SetCamFov(cameraHandle,cameraFov)
    SetFocusEntity(ped)
    return true
end

local function setCamera(key)
    if key == 'legs' then key = 'bottom' end
    if not config or not livePed() then return false end
    if key == 'current' then key = currentCamera or 'default' end
    if not constants.CAMERAS[key] then return false end
    currentCamera = key
    cameraPan, cameraFov, cameraSide = 0.0, 49.0, 0.0
    if not cameraHandle or not DoesCamExist(cameraHandle) then
        -- Position is set before activation; never render a camera at the origin.
        cameraHandle = CreateCam('DEFAULT_SCRIPTED_CAMERA',false)
        if not cameraHandle or cameraHandle == 0 or not DoesCamExist(cameraHandle) then
            cameraHandle = nil
            return false
        end
    end
    if not updateCamera() then return false end
    SetCamActive(cameraHandle,true)
    return true
end
client.setCamera = setCamera

function client.adjustAppearanceCamera(input)
    if type(input) ~= 'table' or not config or not livePed() then return end
    local x,y = tonumber(input.x) or 0, tonumber(input.y) or 0
    if x ~= x or y ~= y then return end
    x,y = math.max(-100,math.min(100,x)), math.max(-200,math.min(200,y))
    if input.mode == 'zoom' then
        cameraFov = math.max(15.0,math.min(75.0,cameraFov+y*0.035))
    elseif input.mode == 'rotate' then
        local ped = livePed()
        SetEntityHeading(ped,GetEntityHeading(ped)-x*0.5)
    elseif input.mode == 'pan' then
        cameraPan = math.max(-0.8,math.min(0.8,cameraPan+y*0.004))
    end
    updateCamera()
end

function client.rotateCamera(direction)
    if not currentCamera or not config then return end
    cameraSide = (direction == 'left' and 1 or -1) * constants.OFFSETS[currentCamera].x
    updateCamera()
end

local function pedTurn(ped,angle)
    if config and DoesEntityExist(ped) then SetEntityHeading(ped,GetEntityHeading(ped)-angle) end
end
client.pedTurn = pedTurn

local function wearClothes(data, typeClothes)
    local dataClothes = constants.DATA_CLOTHES[typeClothes]
    local animationsOn = dataClothes.animations.on
    local components = dataClothes.components[client.getPedDecorationType()]
    local appliedComponents = data.components
    local props = dataClothes.props[client.getPedDecorationType()]
    local appliedProps = data.props

    RequestAnimDict(animationsOn.dict)
    while not HasAnimDictLoaded(animationsOn.dict) do
        Wait(0)
    end

    for i = 1, #components do
        local componentId = components[i][1]
        for j = 1, #appliedComponents do
            local applied = appliedComponents[j]
            if applied.component_id == componentId then
                SetPedComponentVariation(PlayerPedId(), componentId, applied.drawable, applied.texture, 2)
            end
        end
    end

    for i = 1, #props do
        local propId = props[i][1]
        for j = 1, #appliedProps do
            local applied = appliedProps[j]
            if applied.prop_id == propId then
                SetPedPropIndex(PlayerPedId(), propId, applied.drawable, applied.texture, true)
            end
        end
    end

    TaskPlayAnim(PlayerPedId(), animationsOn.dict, animationsOn.anim, 3.0, 3.0, animationsOn.duration, animationsOn.move, 0, false, false, false)
end
client.wearClothes = wearClothes

local function removeClothes(typeClothes)
    local dataClothes = constants.DATA_CLOTHES[typeClothes]
    local animationsOff = dataClothes.animations.off
    local components = dataClothes.components[client.getPedDecorationType()]
    local props = dataClothes.props[client.getPedDecorationType()]

    RequestAnimDict(animationsOff.dict)
    while not HasAnimDictLoaded(animationsOff.dict) do
        Wait(0)
    end

    for i = 1, #components do
        local component = components[i]
        SetPedComponentVariation(PlayerPedId(), component[1], component[2], 0, 2)
    end

    for i = 1, #props do
        ClearPedProp(PlayerPedId(), props[i][1])
    end

    TaskPlayAnim(PlayerPedId(), animationsOff.dict, animationsOff.anim, 3.0, 3.0, animationsOff.duration, animationsOff.move, 0, false, false, false)
end
client.removeClothes = removeClothes

function client.getHeading() return playerHeading end

local callback
function client.startPlayerCustomization(cb, conf)
    if config then return false end
    repeat Wait(0) until IsScreenFadedIn() and not IsPlayerTeleportActive() and not IsPlayerSwitchInProgress()

    playerAppearance = client.getPedAppearance(PlayerPedId())
    playerCoords = GetEntityCoords(PlayerPedId(), true)
    playerHeading = GetEntityHeading(PlayerPedId())

    BackupPlayerStats()

    callback = cb
    config = conf
    editorGeneration = editorGeneration + 1
    local generation = editorGeneration
    local ped = livePed()
    originalVisibility, originalAlpha = IsEntityVisible(ped), GetEntityAlpha(ped)
    originalInvincible = GetPlayerInvincible(PlayerId())
    ClearFocus()
    SetFocusEntity(ped)
    if not setCamera("default") then
        config, callback = nil, nil
        ClearFocus()
        error('Unable to create appearance camera')
    end
    CreateThread(function()
        while config and generation == editorGeneration do
            local current = livePed()
            if current then
                SetFocusEntity(current)
                SetPedLodMultiplier(current,2.0)
            end
            Wait(0)
        end
    end)
    SetNuiFocus(true, true)
    SetNuiFocusKeepInput(false)
    RenderScriptCams(true, false, 0, true, true)
    SetEntityInvincible(PlayerPedId(), Config.InvincibleDuringCustomization)
    TaskStandStill(PlayerPedId(), -1)

    if Config.HideRadar then DisplayRadar(false) end

    SendNuiMessage(json.encode({
        type = "appearance_display",
        payload = {
            asynchronous = Config.AsynchronousLoading
        }
    }))
end

function client.exitPlayerCustomization(appearance)
    if not config then return end
    editorGeneration = editorGeneration + 1
    RenderScriptCams(false, false, 0, true, true)
    if cameraHandle and DoesCamExist(cameraHandle) then DestroyCam(cameraHandle, false) end
    cameraHandle = nil
    ClearFocus()
    SetNuiFocus(false, false)

    if Config.HideRadar then DisplayRadar(true) end

    ClearPedTasksImmediately(PlayerPedId())
    SetEntityInvincible(PlayerPedId(), originalInvincible or false)

    SendNuiMessage(json.encode({
        type = "appearance_hide",
        payload = {}
    }))

    if not appearance then
        client.setPlayerAppearance(getAppearance())
    else
        client.setPedTattoos(PlayerPedId(), appearance.tattoos)
    end

    local ped = livePed()
    if ped then
        SetPedLodMultiplier(ped,1.0)
        SetEntityVisible(ped,originalVisibility ~= false,false)
        SetEntityAlpha(ped,originalAlpha or 255,false)
        SetEntityInvincible(ped,originalInvincible or false)
    end
    ClearFocus()
    RestorePlayerStats()

    if callback then
        callback(appearance)
    end

    callback = nil
    config = nil
    playerAppearance = nil
    playerCoords = nil
    cameraHandle = nil
    currentCamera = nil
    reverseCamera = nil

end

AddEventHandler("onResourceStop", function(resource)
    if resource == GetCurrentResourceName() then
        if config then
            editorGeneration = editorGeneration + 1
            RenderScriptCams(false,false,0,true,true)
            if cameraHandle and DoesCamExist(cameraHandle) then DestroyCam(cameraHandle,false) end
            ClearFocus()
            local ped = livePed()
            if ped then
                SetPedLodMultiplier(ped,1.0)
                SetEntityVisible(ped,originalVisibility ~= false,false)
                SetEntityAlpha(ped,originalAlpha or 255,false)
                SetEntityInvincible(ped,originalInvincible or false)
                ClearPedTasksImmediately(ped)
            end
            if Config.HideRadar then DisplayRadar(true) end
        end
        SetNuiFocus(false, false)
        SetNuiFocusKeepInput(false)
    end
end)

exports("startPlayerCustomization", client.startPlayerCustomization)
