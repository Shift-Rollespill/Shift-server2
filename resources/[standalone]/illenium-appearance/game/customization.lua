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

local currentCamera, cameraHandle
local playerCoords, playerHeading
local editorGeneration = 0
local originalVisibility, originalAlpha, originalInvincible, originalFrozen
local orbit, orbitTarget, collisionProbe, collisionGoal
local focusRevision = 0
local presets = {
    default={z=-0.05,distance=2.6,pitch=0.04},
    head={z=0.62,distance=0.85,pitch=0.0},
    body={z=0.18,distance=1.55,pitch=0.0},
    bottom={z=-0.48,distance=1.5,pitch=0.0},
    feet={z=-0.88,distance=1.0,pitch=0.15},
    hands={z=-0.08,distance=1.4,pitch=0.0},
}
local function livePed()
    local ped=PlayerPedId()
    if ped~=0 and DoesEntityExist(ped) then return ped end
end
local function updateCamera(immediate)
    local ped=livePed()
    if not config or not ped or not cameraHandle or not DoesCamExist(cameraHandle) or not orbitTarget then return false end
    if immediate or not orbit then
        orbit={} for key,value in pairs(orbitTarget) do orbit[key]=value end
    else AppearanceCameraMath.step(orbit,orbitTarget,1-math.exp(-math.min(GetFrameTime(),0.1)*12)) end
    local origin=GetEntityCoords(ped)
    local x,y,z=AppearanceCameraMath.position(orbit,origin)
    local tx,ty,tz=origin.x+orbit.x,origin.y+orbit.y,origin.z+orbit.z
    local planned={x=x,y=y,z=z,tx=tx,ty=ty,tz=tz}
    -- World collision is tested asynchronously. Never move through an obstacle
    -- when the collision result cannot leave safe clearance around the body.
    if collisionProbe then
        local status,hit,point=GetShapeTestResult(collisionProbe)
        if status~=1 then
            collisionProbe=nil
            x,y,z=collisionGoal.x,collisionGoal.y,collisionGoal.z
            tx,ty,tz=collisionGoal.tx,collisionGoal.ty,collisionGoal.tz
            if hit==1 or hit==true then
                local dx,dy,dz=collisionGoal.x-tx,collisionGoal.y-ty,collisionGoal.z-tz
                local length=math.sqrt(dx*dx+dy*dy+dz*dz)
                local cx,cy,cz=point.x-dx/length*0.18,point.y-dy/length*0.18,point.z-dz/length*0.18
                if (cx-origin.x)^2+(cy-origin.y)^2>=0.62^2 then x,y,z=cx,cy,cz
                else local old=GetCamCoord(cameraHandle) x,y,z=old.x,old.y,old.z end
            end
        else return true end
    end
    if not collisionProbe then
        collisionGoal=planned
        collisionProbe=StartShapeTestLosProbe(planned.tx,planned.ty,planned.tz,planned.x,planned.y,planned.z,19,ped,7)
    end
    SetCamCoord(cameraHandle,x,y,z)
    PointCamAtCoord(cameraHandle,tx,ty,tz)
    SetCamFov(cameraHandle,42.0)
    return true
end
local function setCamera(key)
    if key=='legs' then key='bottom' end
    if key=='current' then key=currentCamera or 'default' end
    if not config or not livePed() or not presets[key] then return false end
    focusRevision=focusRevision+1
    currentCamera=key
    local preset=presets[key]
    orbitTarget={x=0,y=0,z=preset.z,distance=preset.distance,pitch=preset.pitch,yaw=math.rad(playerHeading or GetEntityHeading(livePed()))}
    local fresh=not cameraHandle or not DoesCamExist(cameraHandle)
    if fresh then
        cameraHandle=CreateCam('DEFAULT_SCRIPTED_CAMERA',false)
        if not cameraHandle or cameraHandle==0 or not DoesCamExist(cameraHandle) then cameraHandle=nil return false end
    end
    updateCamera(fresh)
    SetCamActive(cameraHandle,true)
    return true
end
client.setCamera=setCamera
function client.adjustAppearanceCamera(input)
    local ped=livePed()
    if type(input)~='table' or not config or not ped or not orbitTarget then return end
    local x,y=tonumber(input.x) or 0,tonumber(input.y) or 0
    if x~=x or y~=y then return end
    focusRevision=focusRevision+1
    local revision=focusRevision
    if input.mode=='focus' then
        if x<0 or x>1 or y<0 or y>1 then return end
        local generation=editorGeneration
        local world,normal=GetWorldCoordFromScreenCoord(x,y)
        local probe=StartShapeTestLosProbe(world.x,world.y,world.z,world.x+normal.x*12,world.y+normal.y*12,world.z+normal.z*12,511,0,7)
        local deadline=GetGameTimer()+250
        local status,hit,point,_,entity
        repeat Wait(0) status,hit,point,_,entity=GetShapeTestResult(probe) until status~=1 or GetGameTimer()>deadline
        if revision~=focusRevision or generation~=editorGeneration or not config or entity~=ped or not (hit==1 or hit==true) then return end
        local origin=GetEntityCoords(ped)
        orbitTarget.x=math.max(-0.45,math.min(0.45,point.x-origin.x))
        orbitTarget.y=math.max(-0.45,math.min(0.45,point.y-origin.y))
        orbitTarget.z=math.max(-1.0,math.min(0.85,point.z-origin.z))
        orbitTarget.distance=0.85
    else
        x,y=math.max(-100,math.min(100,x)),math.max(-200,math.min(200,y))
        if input.mode=='zoom' then orbitTarget.distance=math.max(0.7,math.min(4.0,orbitTarget.distance+y*0.003))
        elseif input.mode=='drag' then
            -- v5: sideways turns around the character, up/down moves along the body.
            orbitTarget.yaw=orbitTarget.yaw-x*0.007
            orbitTarget.z=math.max(-1.0,math.min(0.85,orbitTarget.z+y*0.004))
        elseif input.mode=='rotate' then
            orbitTarget.yaw=orbitTarget.yaw-x*0.007
            orbitTarget.pitch=math.max(-0.65,math.min(0.65,orbitTarget.pitch+y*0.005))
        elseif input.mode=='pan' then
            orbitTarget.x=math.max(-0.65,math.min(0.65,orbitTarget.x-x*0.003*math.cos(orbitTarget.yaw)))
            orbitTarget.y=math.max(-0.65,math.min(0.65,orbitTarget.y-x*0.003*math.sin(orbitTarget.yaw)))
            orbitTarget.z=math.max(-1.0,math.min(0.9,orbitTarget.z+y*0.003))
        end
    end
end
function client.rotateCamera(direction)
    if config and orbitTarget then orbitTarget.yaw=orbitTarget.yaw+(direction=='left' and 0.4 or -0.4) end
end
local function pedTurn(_,angle)
    if config and orbitTarget then orbitTarget.yaw=orbitTarget.yaw+math.rad(angle) end
end
client.pedTurn=pedTurn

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

-- Hide shift_hud while the editor is open, and only bring it back if it was
-- showing before (first-time character creation starts with the HUD closed).
local hudWasOpen = false
local function hideShiftHud()
    hudWasOpen = false
    if GetResourceState('shift_hud') ~= 'started' then return end
    local ok, state = pcall(function() return exports.shift_hud:getHudState() end)
    hudWasOpen = ok and type(state) == 'table' and state.isOpen == true
    pcall(function() exports.shift_hud:hudOff() end)
end

local function restoreShiftHud()
    if not hudWasOpen then return end
    hudWasOpen = false
    if GetResourceState('shift_hud') ~= 'started' then return end
    pcall(function() exports.shift_hud:hudOn() end)
end

local callback
function client.startPlayerCustomization(cb, conf)
    if config then return false end
    -- v5: clothing menus stay closed while job clothes are worn (client/wardrobes.lua).
    -- Shift: the job uniform menu (E «JOBBUNIFORMER») is where uniforms are changed and
    -- taken off, so it is never blocked for wearing one; it never saves the character's clothes.
    if conf and not conf.jobWardrobe and conf.outfitsMenu ~= "uniform" and (conf.components or conf.props or conf.outfitsMenu)
        and BlockedByJobClothes and BlockedByJobClothes() then
        return false
    end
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
    originalFrozen = IsEntityPositionFrozen(ped)
    FreezeEntityPosition(ped,true)
    orbit, orbitTarget, collisionProbe = nil, nil, nil
    ClearFocus()
    SetFocusEntity(ped)
    if not setCamera("default") then
        config, callback = nil, nil
        FreezeEntityPosition(ped,originalFrozen or false)
        ClearFocus()
        error('Unable to create appearance camera')
    end
    CreateThread(function()
        while config and generation == editorGeneration do
            local current = livePed()
            if current then
                SetFocusEntity(current)
                SetPedLodMultiplier(current,2.0)
                FreezeEntityPosition(current,true)
                updateCamera()
            end
            Wait(0)
        end
    end)
    SetNuiFocus(true, true)
    SetNuiFocusKeepInput(false)
    RenderScriptCams(true, true, 650, true, true)
    SetEntityInvincible(PlayerPedId(), Config.InvincibleDuringCustomization)
    TaskStandStill(PlayerPedId(), -1)

    if Config.HideRadar then DisplayRadar(false) end
    hideShiftHud()

    SendNuiMessage(json.encode({
        type = "appearance_display",
        payload = {
            asynchronous = Config.AsynchronousLoading
        }
    }))
end

function client.exitPlayerCustomization(appearance)
    if not config then return end
    if config.closing then return end
    config.closing = true
    -- Shift: keepCamera = true (brukt av shift_multikarakter for nye
    -- karakterer) gir kameraet videre til den som åpnet menyen i stedet for å
    -- gli tilbake til spillkameraet. Kameraet sendes som andre argument til
    -- callbacken, og den som tar imot det må selv fjerne det. Minimap/radar
    -- blir også stående av.
    local keepCamera = config.keepCamera == true
    SendNuiMessage(json.encode({type='appearance_closing'}))
    if keepCamera then
        Wait(300)
    else
        RenderScriptCams(false, true, 600, true, true)
        Wait(600)
    end
    editorGeneration = editorGeneration + 1
    local handoffCam
    if keepCamera and cameraHandle and DoesCamExist(cameraHandle) then
        handoffCam = cameraHandle
    elseif cameraHandle and DoesCamExist(cameraHandle) then
        DestroyCam(cameraHandle, false)
    end
    cameraHandle = nil
    ClearFocus()
    SetNuiFocus(false, false)

    if Config.HideRadar and not keepCamera then DisplayRadar(true) end
    restoreShiftHud()

    ClearPedTasksImmediately(PlayerPedId())
    SetEntityInvincible(PlayerPedId(), originalInvincible or false)

    SendNuiMessage(json.encode({
        type = "appearance_hide",
        payload = {}
    }))

    -- An error here must not leave the editor state behind: a non-nil config
    -- blocks every shop, wardrobe and open hint until the player relogs.
    local restored, err = pcall(function()
        if not appearance then
            client.setPlayerAppearance(getAppearance())
        else
            client.setPedTattoos(PlayerPedId(), appearance.tattoos)
        end
    end)
    if not restored then print(("^1[illenium-appearance] restore failed: %s^7"):format(err)) end

    local ped = livePed()
    if ped then
        SetPedLodMultiplier(ped,1.0)
        FreezeEntityPosition(ped,originalFrozen or false)
        SetEntityVisible(ped,originalVisibility ~= false,false)
        SetEntityAlpha(ped,originalAlpha or 255,false)
        SetEntityInvincible(ped,originalInvincible or false)
    end
    ClearFocus()
    RestorePlayerStats()

    -- Clear the session before the caller's callback, so an error in it (or a
    -- new session it opens) can never leave the old config in place.
    local cb = callback
    callback = nil
    config = nil
    playerAppearance = nil
    playerCoords = nil
    cameraHandle = nil
    currentCamera = nil
    reverseCamera = nil

    if cb then
        local ok, cbErr = pcall(cb, appearance, handoffCam)
        if not ok then print(("^1[illenium-appearance] exit callback failed: %s^7"):format(cbErr)) end
    end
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
        FreezeEntityPosition(ped,originalFrozen or false)
                SetEntityVisible(ped,originalVisibility ~= false,false)
                SetEntityAlpha(ped,originalAlpha or 255,false)
                SetEntityInvincible(ped,originalInvincible or false)
                ClearPedTasksImmediately(ped)
            end
            if Config.HideRadar then DisplayRadar(true) end
            restoreShiftHud()
        end
        SetNuiFocus(false, false)
        SetNuiFocusKeepInput(false)
    end
end)

exports("startPlayerCustomization", client.startPlayerCustomization)
