-- Shift Lommelykt (basert på DaveDev's Immersive Flashlite)
-- Krever at spilleren bruker itemet 'lommelykt' for å ta den frem/legge den vekk.

local Config = {
    controls = {
        followControl = 25, -- Sikte (høyre museknapp) for å styre lyskjeglen
        coneIncrease = 241, -- Musehjul opp: bredere lyskjegle
        coneDecrease = 242, -- Musehjul ned: smalere lyskjegle
        invertPitch = false,
    },

    light = {
        maxDistance = 35.0,
        color = { r = 235, g = 235, b = 255 },
        brightness = 8.0,
        hardness = 0.5,
        radius = 12.0,
        falloff = 55.0,
        originForwardOffset = 0.25,
        originUpOffset = 0.02,
        yawLimit = 35.0,
        pitchLimit = 50.0,

        tuning = {
            steps = 10,
            stepFactor = 0.15,
            minRadius = 2.5,
            maxRadius = 25.0,
            minBrightness = 1.0,
            maxBrightness = 5.0,
            brightnessExp = 5.0,
            distanceExp = 0.30,
            minDistance = 10.0,
            maxDistance = 65.0,
        },
    },

    optimization = {
        followSmoothing = 16.0,
        remoteSmoothing = 28.0,
        shareIntervalMs = 80,
        maxShareDistance = 150.0,
        minYawDeltaDeg = 0.25,
        minPitchDeltaDeg = 0.25,
        staleTimeoutMs = 15000,
        reattachEveryFrame = true,
        reattachIntervalMs = 400,
    },

    anim = {
        hold = {
            dict = 'flashlightanim@walk@base',
            name = 'base',
            flags = 51,
            restartDelayMs = 1200,
        },
    },

    audio = {
        enabled = true,
        on = { name = 'CLICK_BACK', soundset = 'WEB_NAVIGATION_SOUNDS_PHONE' },
        off = { name = 'CLICK_BACK', soundset = 'WEB_NAVIGATION_SOUNDS_PHONE' },
    },

    corona = {
        enabled = true,
        remoteEnabled = true,
        maxRemote = -1,
    },
}

--#region Kjerne / hjelpefunksjoner

local function ensureModel(model)
    if lib and lib.requestModel then
        lib.requestModel(model, 10000)
        return
    end

    while not HasModelLoaded(model) do
        RequestModel(model)
        Wait(0)
    end
end

local function ensureAnim(dict)
    if lib and lib.requestAnimDict then
        lib.requestAnimDict(dict, 10000)
        return
    end

    while not HasAnimDictLoaded(dict) do
        RequestAnimDict(dict)
        Wait(0)
    end
end

local K = {
    DEG2RAD = 0.017453292519943295,
    FULL_CIRCLE = 360.0,
    HALF_CIRCLE = 180.0,
}

local U = {}

function U.clamp(x, lo, hi)
    if x < lo then return lo end
    if x > hi then return hi end
    return x
end

function U.deg2rad(d)
    return d * K.DEG2RAD
end

function U.normdeg(d)
    d = d % K.FULL_CIRCLE
    if d > K.HALF_CIRCLE then
        d = d - K.FULL_CIRCLE
    end
    return d
end

function U.angdiff(a, b)
    local d = (b - a + K.HALF_CIRCLE) % K.FULL_CIRCLE - K.HALF_CIRCLE
    return (d < -K.HALF_CIRCLE) and (d + K.FULL_CIRCLE) or d
end

function U.lerp(a, b, t)
    return a + (b - a) * t
end

function U.lerpAng(a, b, t)
    return a + U.angdiff(a, b) * t
end

local function rotX(v, a)
    local c, s = math.cos(a), math.sin(a)
    return vector3(v.x, v.y * c - v.z * s, v.y * s + v.z * c)
end

local function rotY(v, a)
    local c, s = math.cos(a), math.sin(a)
    return vector3(v.x * c + v.z * s, v.y, -v.x * s + v.z * c)
end

local function rotZ(v, a)
    local c, s = math.cos(a), math.sin(a)
    return vector3(v.x * c - v.y * s, v.x * s + v.y * c, v.z)
end

function U.rotateZYX(v, rx, ry, rz)
    local r = rotZ(v, rz)
    r = rotY(r, ry)
    r = rotX(r, rx)
    return r
end

K.SHADOW_ID_MIN = 1
K.SHADOW_ID_MAX = 16
K.SHADOW_ID_RANGE = K.SHADOW_ID_MAX - K.SHADOW_ID_MIN + 1

local lightCfg = Config.light or {}
local controlsCfg = Config.controls or {}
local optimizationCfg = Config.optimization or {}

K.FLASHLIGHT_MODEL = `prop_cs_police_torch`
K.HAND_BONE_ID = 0xDEAD
K.FOLLOW_CONTROL = controlsCfg.followControl or 25
K.CONE_INCREASE = controlsCfg.coneIncrease or 241
K.CONE_DECREASE = controlsCfg.coneDecrease or 242
K.YAW_LIMIT = lightCfg.yawLimit or 35.0
K.PITCH_LIMIT = lightCfg.pitchLimit or 50.0
K.INVERT_PITCH = controlsCfg.invertPitch == true

K.LIGHT_COLOR_R = (lightCfg.color and lightCfg.color.r) or 255
K.LIGHT_COLOR_G = (lightCfg.color and lightCfg.color.g) or 255
K.LIGHT_COLOR_B = (lightCfg.color and lightCfg.color.b) or 240
K.BASE_BRIGHTNESS = lightCfg.brightness or 12.0
K.HARDNESS = lightCfg.hardness or 0.35
K.BASE_RADIUS = lightCfg.radius or 12.0
K.FALLOFF = lightCfg.falloff or 12.0
K.ORIGIN_FORWARD_OFFSET = lightCfg.originForwardOffset or 0.18
K.ORIGIN_UP_OFFSET = lightCfg.originUpOffset or 0.02

local tuning = lightCfg.tuning or {}
K.STEP_FACTOR = tuning.stepFactor or 0.12
K.MIN_RADIUS = tuning.minRadius or 0.1
K.MAX_RADIUS = tuning.maxRadius or 1.6
K.BRIGHTNESS_EXP = tuning.brightnessExp or 2.0
K.MIN_BRIGHTNESS = tuning.minBrightness or 0.5
K.MAX_BRIGHTNESS = tuning.maxBrightness or 24.0
K.DISTANCE_EXP = tuning.distanceExp or 0.8
K.MIN_DISTANCE = tuning.minDistance or (lightCfg.maxDistance or 25.0) * 0.6
K.MAX_DISTANCE = tuning.maxDistance or (lightCfg.maxDistance or 25.0) * 2.0
K.BASE_MAX_DIST = lightCfg.maxDistance or 25.0
K.TUNING_STEPS = tuning.steps or 5
K.HALF_STEPS = math.floor(K.TUNING_STEPS / 2)

K.ATTACH_POS_X = 0.080
K.ATTACH_POS_Y = 0.020
K.ATTACH_POS_Z = -0.030
K.ATTACH_ROT_X = 12.0
K.ATTACH_ROT_Y = 0.0
K.ATTACH_ROT_Z = -18.0
K.YAW_SCALE = 1.0
K.PITCH_SCALE = 1.15
K.PIVOT_FORWARD = 0.0
K.PIVOT_UP = 0.0
K.PIVOT_AXIS = 'y'
K.PIVOT_LOCAL = (K.PIVOT_AXIS == 'x')
    and vector3(K.PIVOT_FORWARD, 0.0, K.PIVOT_UP)
    or vector3(0.0, K.PIVOT_FORWARD, K.PIVOT_UP)

K.SHARE_INTERVAL_MS = optimizationCfg.shareIntervalMs or 80
K.MIN_YAW_DELTA = optimizationCfg.minYawDeltaDeg or 0.25
K.MIN_PITCH_DELTA = optimizationCfg.minPitchDeltaDeg or 0.25
K.MAX_SHARE_DISTANCE = optimizationCfg.maxShareDistance or 150.0
K.REM_STALE_TIMEOUT = optimizationCfg.staleTimeoutMs or 15000
K.FOLLOW_SMOOTH = optimizationCfg.followSmoothing or 16.0
K.REMOTE_SMOOTH = optimizationCfg.remoteSmoothing or 28.0
K.ALWAYS_TRACK = false
K.FORCE_IDLE_SHARE = true
K.REATTACH_EVERY_FRAME = optimizationCfg.reattachEveryFrame ~= false
K.REATTACH_INTERVAL_MS = optimizationCfg.reattachIntervalMs or 400
K.ALT_ROTATION_MODE = false

local holdAnimCfg = (Config.anim and Config.anim.hold) or Config.anim or {}
K.HOLD_ANIM_DICT = holdAnimCfg.dict or 'flashlightanim@walk@base'
K.HOLD_ANIM_NAME = holdAnimCfg.name or 'base'
K.HOLD_ANIM_FLAGS = holdAnimCfg.flags or 51
K.HOLD_ANIM_RESTART_DELAY_MS = holdAnimCfg.restartDelayMs or 1200
K.HOLD_ANIM_LIGHT_RESUME_DELAY_MS = 100
K.TAKE_OUT = { dict = 'amb@world_human_smoking@male@male_a@enter', anim = 'enter', flags = 51 }
K.PUT_AWAY = { dict = 'amb@world_human_stand_mobile@male@text@exit', anim = 'exit', flags = 51 }

local shadowUsage = {}

local function acquireShadowId(preferred)
    local candidate = preferred and math.floor(preferred) or nil
    if candidate and candidate >= K.SHADOW_ID_MIN and candidate <= K.SHADOW_ID_MAX then
        if not shadowUsage[candidate] then
            shadowUsage[candidate] = 1
            return candidate
        end
    end

    for id = K.SHADOW_ID_MIN, K.SHADOW_ID_MAX do
        if not shadowUsage[id] then
            shadowUsage[id] = 1
            return id
        end
    end

    candidate = candidate or K.SHADOW_ID_MIN
    if candidate < K.SHADOW_ID_MIN or candidate > K.SHADOW_ID_MAX then
        candidate = ((candidate - K.SHADOW_ID_MIN) % K.SHADOW_ID_RANGE) + K.SHADOW_ID_MIN
    end
    shadowUsage[candidate] = (shadowUsage[candidate] or 0) + 1
    return candidate
end

local function releaseShadowId(id)
    if not id then return end
    local candidate = math.floor(id)
    if candidate < K.SHADOW_ID_MIN or candidate > K.SHADOW_ID_MAX then return end
    local uses = shadowUsage[candidate]
    if not uses then return end
    uses = uses - 1
    if uses <= 0 then
        shadowUsage[candidate] = nil
    else
        shadowUsage[candidate] = uses
    end
end

local localPlayerHandle = PlayerId and PlayerId() or 0
local localServerId = GetPlayerServerId and GetPlayerServerId(localPlayerHandle) or 0
local LOCAL_SHADOW_ID = acquireShadowId((((tonumber(localServerId) or 0) % K.SHADOW_ID_RANGE) + K.SHADOW_ID_MIN))

--#endregion

--#region Tilstand

local function resetState(state)
    state.active = false
    state.busy = false
    state.aim = false
    state.prop = nil
    state.propExists = false
    state.corona = nil
    state.coronaExists = false
    state.relYaw = 0.0
    state.relPitch = -5.0
    state._apYaw = nil
    state._apPitch = nil
    state.lastOrigin = nil
    state.lastDir = nil
    state.lastShare = 0
    state.tuneIndex = 0
    state.prev = state.prev or {}
    state.prev.canUseWeapons = nil
    state._lastNet = nil
    state.animPlaying = false
    state.holdAnimLostAt = 0
    state.holdAnimLightReadyAt = 0
    state.lightOn = false
    state.lastUsePayload = nil
    state.lastAnimCheck = 0
    state.lastControlCheck = 0
    state.cachedPed = nil
    state.cachedPedTime = 0
    state.cachedBoneIndex = nil
    state.sessionToken = nil
    state.pendingDeactivate = false
    return state
end

local function createState()
    return resetState({})
end

--#endregion

--#region Kontroller

local DISABLES = {
    { 0, 24 },
    { 0, 25 },
    { 0, K.FOLLOW_CONTROL },
    { 0, 44 },
    { 0, 140 },
    { 0, 141 },
    { 0, 142 },
    { 0, 37 },
    { 0, 45 },
    { 0, 289 },
}

local function setControlsDisabled(on)
    if not on then return end
    for i = 1, #DISABLES do
        DisableControlAction(DISABLES[i][1], DISABLES[i][2], true)
    end
end

--#endregion

--#region Lyd

local audioCfg = Config.audio or {}
local AUDIO_ENABLED = audioCfg.enabled ~= false
local AUDIO_RELEASE_MS = 1000

local function resolveAudioCue(value, defaultName, defaultSoundset)
    if type(value) == 'table' then
        return {
            name = value.name or defaultName,
            soundset = value.soundset or audioCfg.soundset or defaultSoundset,
        }
    end

    if type(value) == 'string' and value ~= '' then
        return {
            name = value,
            soundset = audioCfg.soundset or defaultSoundset,
        }
    end

    return {
        name = defaultName,
        soundset = audioCfg.soundset or defaultSoundset,
    }
end

local AUDIO_ON = resolveAudioCue(audioCfg.on, 'Click', 'DLC_HEIST_HACKING_SNAKE_SOUNDS')
local AUDIO_OFF = resolveAudioCue(audioCfg.off, 'CLICK_BACK', 'WEB_NAVIGATION_SOUNDS_PHONE')

local function playNativeToggleAudio(isOn, entity)
    if not AUDIO_ENABLED then return end
    local cue = isOn and AUDIO_ON or AUDIO_OFF
    local soundName = cue and cue.name
    local soundset = cue and cue.soundset
    if type(soundName) ~= 'string' or soundName == '' then return end
    if type(soundset) ~= 'string' or soundset == '' then return end

    local soundId = GetSoundId()
    if not soundId or soundId < 0 then return end

    if entity and entity ~= 0 and DoesEntityExist(entity) then
        PlaySoundFromEntity(soundId, soundName, entity, soundset, false, 0)
    else
        PlaySoundFrontend(soundId, soundName, soundset, true)
    end

    if SetTimeout then
        SetTimeout(AUDIO_RELEASE_MS, function()
            ReleaseSoundId(soundId)
        end)
    else
        ReleaseSoundId(soundId)
    end
end

--#endregion

--#region Objekter (prop)

local function attachToBone(ped, obj, boneId, ox, oy, oz, rx, ry, rz)
    local bone = GetPedBoneIndex(ped, boneId)
    AttachEntityToEntity(obj, ped, bone, ox, oy, oz, rx, ry, rz, true, true, false, true, 2, true)
end

local function attachToBoneCached(ped, obj, boneIndex, ox, oy, oz, rx, ry, rz)
    AttachEntityToEntity(obj, ped, boneIndex, ox, oy, oz, rx, ry, rz, true, true, false, true, 2, true)
end

local function configureProp(prop, ped)
    SetEntityCollision(prop, false, false)
    SetEntityNoCollisionEntity(prop, ped, true)
    SetEntityDynamic(prop, false)
    SetEntityHasGravity(prop, false)
    FreezeEntityPosition(prop, true)
    SetEntityInvincible(prop, true)
    SetEntityCanBeDamaged(prop, false)
    SetEntityProofs(prop, true, true, true, true, true, true, true, true)
    SetEntityAsMissionEntity(prop, true, true)
    SetEntityLodDist(prop, 5000)
end

local function spawnLocalPropFor(ped)
    ensureModel(K.FLASHLIGHT_MODEL)
    local prop = CreateObject(K.FLASHLIGHT_MODEL, 0.0, 0.0, 0.0, false, false, false)
    configureProp(prop, ped)
    attachToBone(ped, prop, K.HAND_BONE_ID, K.ATTACH_POS_X, K.ATTACH_POS_Y, K.ATTACH_POS_Z, K.ATTACH_ROT_X, K.ATTACH_ROT_Y, K.ATTACH_ROT_Z)
    return prop
end

local function spawnOwnerProp(ped, state)
    ensureModel(K.FLASHLIGHT_MODEL)
    local prop = CreateObject(K.FLASHLIGHT_MODEL, 0.0, 0.0, 0.0, false, false, false)
    configureProp(prop, ped)

    local timeout = 0
    while not DoesEntityExist(prop) and timeout < 100 do
        Wait(10)
        timeout = timeout + 1
    end

    if DoesEntityExist(prop) then
        attachToBone(ped, prop, K.HAND_BONE_ID, K.ATTACH_POS_X, K.ATTACH_POS_Y, K.ATTACH_POS_Z, K.ATTACH_ROT_X, K.ATTACH_ROT_Y, K.ATTACH_ROT_Z)
        if state then state.propExists = true end
        return prop
    end

    if DoesEntityExist(prop) then DeleteObject(prop) end
    if state then state.propExists = false end
    return nil
end

local function deleteOwnerProp(state, releaseSession)
    if state.prop and state.prop ~= 0 then
        DeleteObject(state.prop)
    end
    state.prop = nil
    state.propExists = false

    if state.corona and state.corona ~= 0 then
        DeleteObject(state.corona)
    end
    state.corona = nil
    state.coronaExists = false

    if releaseSession then
        releaseSession()
    end
end

--#endregion

--#region Lysstråle

local function drawBeam(state, origin, dir, factorOverride, shadowId)
    local tuneIndex = state and state.tuneIndex or 0
    local factor = type(factorOverride) == 'number' and factorOverride or (1.0 + (tuneIndex * K.STEP_FACTOR))

    local tunedRadius = K.BASE_RADIUS * factor
    local radius = math.min(K.MAX_RADIUS, math.max(K.MIN_RADIUS, tunedRadius))

    local tunedBrightness = K.BASE_BRIGHTNESS / math.max(0.1, factor ^ K.BRIGHTNESS_EXP)
    local brightness = math.min(K.MAX_BRIGHTNESS, math.max(K.MIN_BRIGHTNESS, tunedBrightness))

    local tunedMaxDist = K.BASE_MAX_DIST / math.max(0.1, factor ^ K.DISTANCE_EXP)
    local distance = math.min(K.MAX_DISTANCE, math.max(K.MIN_DISTANCE, tunedMaxDist))

    local id = shadowId or LOCAL_SHADOW_ID
    DrawSpotLightWithShadow(origin.x, origin.y, origin.z, dir.x, dir.y, dir.z, K.LIGHT_COLOR_R, K.LIGHT_COLOR_G, K.LIGHT_COLOR_B, distance, brightness, K.HARDNESS, radius, K.FALLOFF, id)
end

local function computeTargetRelAngles(ped)
    local cam = GetFinalRenderedCamRot(2)
    local pedHeading = GetEntityHeading(ped)
    local yawRel = U.normdeg(cam.z - pedHeading)
    local pitch = U.normdeg(cam.x)
    return U.clamp(yawRel, -K.YAW_LIMIT, K.YAW_LIMIT),
        U.clamp(pitch, -K.PITCH_LIMIT, K.PITCH_LIMIT)
end

local function computeAttachPose(relYaw, relPitch)
    local rx = K.ATTACH_ROT_X + relYaw * K.YAW_SCALE
    local rz = K.ATTACH_ROT_Z + relPitch * K.PITCH_SCALE
    local rotPivot = U.rotateZYX(K.PIVOT_LOCAL, U.deg2rad(rx), U.deg2rad(K.ATTACH_ROT_Y), U.deg2rad(rz))
    local attachPos = vector3(K.ATTACH_POS_X, K.ATTACH_POS_Y, K.ATTACH_POS_Z)
    return attachPos + (K.PIVOT_LOCAL - rotPivot), rx, rz
end

local function attachPropForAim(ped, prop, boneIndex, relYaw, relPitch, allowAltMode)
    if not prop or prop == 0 then return nil, nil end

    local posComp, rx, rz = computeAttachPose(relYaw, relPitch)
    if allowAltMode and K.ALT_ROTATION_MODE and DoesEntityExist(prop) then
        if not boneIndex then boneIndex = GetPedBoneIndex(ped, K.HAND_BONE_ID) end
        if boneIndex and boneIndex ~= -1 then
            local boneWorld = GetWorldPositionOfEntityBone(ped, boneIndex)
            if boneWorld then
                SetEntityCoordsNoOffset(prop, boneWorld.x + posComp.x, boneWorld.y + posComp.y, boneWorld.z + posComp.z, false, false, false)
                SetEntityRotation(prop, rx, K.ATTACH_ROT_Y, rz, 2, true)
            end
        end
    else
        attachToBoneCached(ped, prop, boneIndex, posComp.x, posComp.y, posComp.z, rx, K.ATTACH_ROT_Y, rz)
    end

    return rx, rz
end

local function getPropBeamTransform(prop)
    if not prop or prop == 0 or not DoesEntityExist(prop) then return nil, nil end

    local fx, fy, fz, ux, uy, uz, px, py, pz = table.unpack({ GetEntityMatrix(prop) })
    if not (fx and fy and fz and ux and uy and uz and px and py and pz) then return nil, nil end

    local forward = vector3(fx, fy, fz)
    local origin = vector3(
        px + fx * K.ORIGIN_FORWARD_OFFSET + ux * K.ORIGIN_UP_OFFSET,
        py + fy * K.ORIGIN_FORWARD_OFFSET + uy * K.ORIGIN_UP_OFFSET,
        pz + fz * K.ORIGIN_FORWARD_OFFSET + uz * K.ORIGIN_UP_OFFSET
    )
    return origin, forward
end

local function getFallbackBeamTransform(ped, boneIndex, relYaw, relPitch)
    if not ped or not boneIndex then return nil, nil end

    local pedHeading = GetEntityHeading(ped)
    local worldYaw = U.normdeg(pedHeading + relYaw)
    local handPos = GetWorldPositionOfEntityBone(ped, boneIndex)
    local pitch = U.deg2rad(relPitch)
    local heading = U.deg2rad(worldYaw)
    local cosPitch = math.cos(pitch)
    local sinPitch = math.sin(pitch)
    local sinHeading = math.sin(heading)
    local cosHeading = math.cos(heading)
    local forward = vector3(cosPitch * -sinHeading, cosPitch * cosHeading, sinPitch)
    local origin = vector3(handPos.x + forward.x * 0.25, handPos.y + forward.y * 0.25, handPos.z + forward.z * 0.25 + 0.02)
    return origin, forward
end

--#endregion

--#region Animasjoner

local function playAnim(animDef, ped)
    ensureAnim(animDef.dict)
    TaskPlayAnim(ped, animDef.dict, animDef.anim, 2.0, -2.0, -1, animDef.flags, 0.0, false, false, false)
end

local function playTransitionAnim(animDef, ped)
    playAnim(animDef, ped)
end

local function stopTransitionAnim(animDef, ped, blendOut)
    StopAnimTask(ped, animDef.dict, animDef.anim, blendOut or 0.25)
end

local function playHoldAnim(state, ped)
    ensureAnim(K.HOLD_ANIM_DICT)
    TaskPlayAnim(ped, K.HOLD_ANIM_DICT, K.HOLD_ANIM_NAME, 2.0, -2.0, -1, K.HOLD_ANIM_FLAGS, 0.0, false, false, false)
    state.animPlaying = true
    state.holdAnimLostAt = 0
    state.holdAnimLightReadyAt = 0
end

local function startHoldAnim(state, ped)
    playHoldAnim(state, ped)
end

local function stopHoldAnim(state, ped)
    if state.animPlaying then
        StopAnimTask(ped, K.HOLD_ANIM_DICT, K.HOLD_ANIM_NAME, 1.0)
    end
    state.animPlaying = false
    state.holdAnimLostAt = 0
    state.holdAnimLightReadyAt = 0
end

--#endregion

--#region Halo/corona-lys

local coronaCfg = Config.corona or {}

K.CORONA_ENABLED = coronaCfg.enabled ~= false
K.CORONA_MODEL = `flashlight_corona_prop`
K.CORONA_POS = { x = 0.0, y = 0.175, z = 0.010 }
K.CORONA_ROT = { x = -90.0, y = 0.0, z = 0.0 }
K.CORONA_REMOTE_ENABLED = coronaCfg.remoteEnabled ~= false
K.CORONA_REMOTE_MAX = coronaCfg.maxRemote or -1
K.CORONA_FLAG_ADJUSTMENTS = {
    { flag = 322, offset = { x = 0.088, y = 0.0, z = 0.010 } },
}

local behaviorCfg = {
    coronaUseTipOffsets = true,
    coronaTipForward = 0.0,
    coronaTipInvert = false,
    coronaFinalDX = 0.0,
    coronaFinalDY = -0.39,
    coronaFinalDZ = 0.0,
}

local function computeCoronaOffsets(_ped)
    local useTip = behaviorCfg.coronaUseTipOffsets
    local fwdExtra = useTip and ((behaviorCfg.coronaTipForward or 0.055) * (behaviorCfg.coronaTipInvert and -1 or 1)) or 0.38
    local upExtra = useTip and (behaviorCfg.coronaTipUp or 0.0) or 0.05
    local posX = (K.CORONA_POS.x or 0.0) + fwdExtra
    local posY = K.CORONA_POS.y or 0.0
    local posZ = (K.CORONA_POS.z or 0.0) + upExtra

    local fdX = behaviorCfg.coronaFinalDX or 0.0
    local fdY = behaviorCfg.coronaFinalDY or 0.0
    local fdZ = behaviorCfg.coronaFinalDZ or 0.0

    return (posX - fdX), (posY + fdY - 0.06), (posZ + fdZ - 0.017)
end

local function applyCoronaFlagAdjustments(ped, ox, oy, oz)
    if not ped or ped == 0 then return ox, oy, oz end
    if type(K.CORONA_FLAG_ADJUSTMENTS) ~= 'table' then return ox, oy, oz end

    for i = 1, #K.CORONA_FLAG_ADJUSTMENTS do
        local adj = K.CORONA_FLAG_ADJUSTMENTS[i]
        if type(adj) == 'table' then
            local flagId = adj.flag or adj.id
            if flagId then
                local flagCheck = adj.p2
                if flagCheck == nil then flagCheck = true end
                if GetPedConfigFlag(ped, flagId, flagCheck) then
                    local offsets = adj.offset or adj
                    if type(offsets) == 'table' then
                        ox = ox + (offsets.x or 0.0)
                        oy = oy + (offsets.y or 0.0)
                        oz = oz + (offsets.z or 0.0)
                    end
                end
            end
        end
    end

    return ox, oy, oz
end

local function spawnCoronaFor(prop, ped, opts)
    if not K.CORONA_ENABLED or not prop or not ped or ped == 0 then return nil end

    opts = opts or {}
    local networked = opts.networked == true

    ensureModel(K.CORONA_MODEL)
    local ppos = GetEntityCoords(ped)

    local c = CreateObject(K.CORONA_MODEL, ppos.x, ppos.y, ppos.z - 2.0, networked, networked, false)
    if not c or c == 0 then
        c = (CreateObjectNoOffset and CreateObjectNoOffset(K.CORONA_MODEL, ppos.x, ppos.y, ppos.z - 2.0, networked, networked, false)) or c
    end
    if not c or c == 0 then return nil end

    SetEntityCollision(c, false, false)
    SetEntityInvincible(c, true)
    SetEntityProofs(c, true, true, true, true, true, true, true, true)
    SetEntityAsMissionEntity(c, true, true)
    SetEntityCanBeDamaged(c, false)
    FreezeEntityPosition(c, true)
    SetEntityLodDist(c, 5000)

    local ox, oy, oz = computeCoronaOffsets(ped)
    ox, oy, oz = applyCoronaFlagAdjustments(ped, ox, oy, oz)
    AttachEntityToEntity(c, prop, 0x188E, ox, oy, oz, K.CORONA_ROT.x + 95.0, K.CORONA_ROT.y, K.CORONA_ROT.z, false, false, false, false, 2, true)
    return c
end

--#endregion

--#region Andre spilleres lommelykter (nettverk)

local function createRemoteManager()
    local remotes = {}
    local thread = { running = false }
    local manager = {}

    local function releaseRemoteShadow(remote)
        if remote and remote.shadowId then
            releaseShadowId(remote.shadowId)
            remote.shadowId = nil
        end
    end

    local function clearRemoteEntities(remote)
        if not remote then return end
        if remote.prop and remote.prop ~= 0 then DeleteObject(remote.prop) end
        if remote.corona and remote.corona ~= 0 then DeleteObject(remote.corona) end
        remote.prop = nil
        remote.corona = nil
        remote.coronaExists = false
        releaseRemoteShadow(remote)
    end

    local function ensureRemoteShadowId(sid)
        local remote = remotes[sid]
        if not remote then return LOCAL_SHADOW_ID end
        if remote.shadowId then return remote.shadowId end

        local sidNum = tonumber(sid) or 0
        local preferred = (sidNum % K.SHADOW_ID_RANGE) + K.SHADOW_ID_MIN
        remote.shadowId = acquireShadowId(preferred)
        return remote.shadowId
    end

    function manager:remove(sid)
        local remote = remotes[sid]
        if not remote then return end
        clearRemoteEntities(remote)
        remotes[sid] = nil
    end

    function manager:clearAll()
        for sid, _ in pairs(remotes) do
            self:remove(sid)
        end
        thread.running = false
    end

    function manager:reset()
        self:clearAll()
        remotes = {}
    end

    local function hasActiveRemotes()
        for _, data in pairs(remotes) do
            if data and data.active then return true end
        end
        return false
    end

    local function countCoronas()
        local count = 0
        for _, data in pairs(remotes) do
            if data.corona and data.corona ~= 0 then count = count + 1 end
        end
        return count
    end

    function manager:ensureLoop()
        if thread.running then return end
        thread.running = true

        CreateThread(function()
            local frameTime, myPed, myPos, k, distanceSq
            local maxDistSq = K.MAX_SHARE_DISTANCE * K.MAX_SHARE_DISTANCE
            local distanceCheckInterval = 200
            local lastDistanceCheck = 0

            while hasActiveRemotes() do
                frameTime = GetFrameTime()
                k = 1.0 - math.exp(-K.REMOTE_SMOOTH * frameTime)

                local now = GetGameTimer()
                if now - lastDistanceCheck >= distanceCheckInterval then
                    lastDistanceCheck = now
                    myPed = PlayerPedId()
                    myPos = GetEntityCoords(myPed)
                end

                local anyNear = false
                local seenThisFrame = {}

                for _, pid in ipairs(GetActivePlayers()) do
                    local sid = GetPlayerServerId(pid)
                    local remote = remotes[sid]
                    if remote and remote.active then
                        seenThisFrame[sid] = true
                        local ped = GetPlayerPed(pid)
                        if ped and ped ~= 0 then
                            remote.lastSeen = now
                            local pedPos = GetEntityCoords(ped)
                            if myPos and pedPos then
                                distanceSq = (myPos.x - pedPos.x) ^ 2 + (myPos.y - pedPos.y) ^ 2 + (myPos.z - pedPos.z) ^ 2

                                if distanceSq <= maxDistSq then
                                    anyNear = true

                                    if not remote.prop or remote.prop == 0 then
                                        remote.prop = spawnLocalPropFor(ped)
                                        remote.apYaw, remote.apPitch = nil, nil
                                        remote.bone = GetPedBoneIndex(ped, K.HAND_BONE_ID)
                                        if K.CORONA_REMOTE_ENABLED and remote.lightOn and (K.CORONA_REMOTE_MAX < 0 or countCoronas() < K.CORONA_REMOTE_MAX) then
                                            remote.corona = spawnCoronaFor(remote.prop, ped)
                                            remote.coronaExists = remote.corona and remote.corona ~= 0 or false
                                            if remote.corona and remote.coronaExists then SetEntityVisible(remote.corona, true, 0) end
                                        end
                                    elseif not remote.corona and K.CORONA_REMOTE_ENABLED and remote.prop and remote.prop ~= 0 and remote.lightOn then
                                        if K.CORONA_REMOTE_MAX < 0 or countCoronas() < K.CORONA_REMOTE_MAX then
                                            remote.corona = spawnCoronaFor(remote.prop, ped)
                                            remote.coronaExists = remote.corona and remote.corona ~= 0 or false
                                            if remote.corona and remote.coronaExists then SetEntityVisible(remote.corona, true, 0) end
                                        end
                                    end

                                    remote.ry = (remote.ry and U.lerpAng(remote.ry, remote.ry_t, k)) or remote.ry_t
                                    remote.p = (remote.p and U.lerp(remote.p, remote.p_t, k)) or remote.p_t

                                    local yawRel = remote.ry or 0.0
                                    local rx = K.ATTACH_ROT_X + yawRel * K.YAW_SCALE
                                    local rz = K.ATTACH_ROT_Z + (remote.p or 0.0) * K.PITCH_SCALE
                                    if (not remote.apYaw) or math.abs(rx - remote.apYaw) > 0.05 or math.abs(rz - remote.apPitch) > 0.05 then
                                        remote.apYaw, remote.apPitch = attachPropForAim(ped, remote.prop, remote.bone or GetPedBoneIndex(ped, K.HAND_BONE_ID), yawRel, remote.p or 0.0, false)
                                    end

                                    if remote.lightOn then
                                        local shadowId = ensureRemoteShadowId(sid)
                                        local origin, forward = getPropBeamTransform(remote.prop)
                                        if not (origin and forward) then
                                            origin, forward = getFallbackBeamTransform(ped, remote.bone or GetPedBoneIndex(ped, K.HAND_BONE_ID), remote.ry or 0.0, remote.p or 0.0)
                                        end

                                        if origin and forward then
                                            local factorOverride = 1.0 + ((remote.tuneIndex or 0) * K.STEP_FACTOR)
                                            drawBeam(nil, origin, forward, factorOverride, shadowId)
                                        end
                                    else
                                        releaseRemoteShadow(remote)
                                    end

                                    if remote.corona and remote.corona ~= 0 then
                                        SetEntityVisible(remote.corona, remote.lightOn == true, 0)
                                    end
                                else
                                    clearRemoteEntities(remote)
                                end
                            end
                        elseif remote.lastSeen and now - remote.lastSeen > K.REM_STALE_TIMEOUT then
                            self:remove(sid)
                        end
                    end
                end

                for sid, data in pairs(remotes) do
                    if data and data.active and not seenThisFrame[sid] and data.lastSeen and now - data.lastSeen > K.REM_STALE_TIMEOUT then
                        self:remove(sid)
                    end
                end

                if anyNear then
                    Wait(0)
                else
                    Wait(250)
                end
            end

            self:clearAll()
        end)
    end

    function manager:onOrientation(src, relYaw, pitch)
        if src == GetPlayerServerId(PlayerId()) then return end
        local sid = src
        remotes[sid] = remotes[sid] or {}
        remotes[sid].active = true
        if remotes[sid].lightOn == nil then remotes[sid].lightOn = false end
        remotes[sid].ry_t = U.clamp(U.normdeg(relYaw), -K.YAW_LIMIT, K.YAW_LIMIT)
        remotes[sid].p_t = U.clamp(pitch, -K.PITCH_LIMIT, K.PITCH_LIMIT)
        remotes[sid].lastSeen = GetGameTimer()
        self:ensureLoop()
    end

    function manager:onUnmounted(src)
        self:remove(src)
    end

    function manager:onBeamState(src, isOn)
        if src == GetPlayerServerId(PlayerId()) then return end
        local sid = src
        remotes[sid] = remotes[sid] or {}
        remotes[sid].lightOn = isOn == true
        remotes[sid].lastSeen = GetGameTimer()

        if not remotes[sid].lightOn then
            releaseRemoteShadow(remotes[sid])
        end
        if remotes[sid].corona and DoesEntityExist(remotes[sid].corona) then
            SetEntityVisible(remotes[sid].corona, remotes[sid].lightOn, 0)
        end
        if remotes[sid].active then self:ensureLoop() end
    end

    function manager:onTuning(src, tuneIndex)
        if src == GetPlayerServerId(PlayerId()) then return end
        local sid = src
        remotes[sid] = remotes[sid] or {}
        remotes[sid].tuneIndex = tuneIndex
        remotes[sid].lastSeen = GetGameTimer()
    end

    return manager
end

--#endregion

--#region Hovedlogikk

local STATE = createState()
local Remote = createRemoteManager()

local function releaseAuthorizedSession()
    local token = STATE.sessionToken
    STATE.sessionToken = nil
    if token then
        TriggerServerEvent('shift_lommelykt:server:Unmounted', token)
    end
end

local function getCachedPed()
    local now = GetGameTimer()
    if not STATE.cachedPed or now - STATE.cachedPedTime > 100 then
        STATE.cachedPed = PlayerPedId()
        STATE.cachedPedTime = now
        STATE.cachedBoneIndex = GetPedBoneIndex(STATE.cachedPed, K.HAND_BONE_ID)
    end
    return STATE.cachedPed, STATE.cachedBoneIndex
end

local function runOwnerLoop()
    CreateThread(function()
        local frameTime, now, ped, boneIndex
        local lastForcedReattach = 0
        local animCheckInterval = 100
        local controlCheckInterval = 16

        while STATE.active do
            frameTime = GetFrameTime()
            now = GetGameTimer()
            ped, boneIndex = getCachedPed()

            if ped and now - STATE.lastAnimCheck >= animCheckInterval then
                STATE.lastAnimCheck = now
                if IsEntityPlayingAnim(ped, K.HOLD_ANIM_DICT, K.HOLD_ANIM_NAME, 3) then
                    if STATE.holdAnimLostAt ~= 0 then
                        STATE.holdAnimLightReadyAt = now + K.HOLD_ANIM_LIGHT_RESUME_DELAY_MS
                    end
                    STATE.animPlaying = true
                    STATE.holdAnimLostAt = 0
                else
                    STATE.animPlaying = false
                    STATE.holdAnimLightReadyAt = 0
                    if STATE.holdAnimLostAt == 0 then
                        STATE.holdAnimLostAt = now
                    elseif now - STATE.holdAnimLostAt >= K.HOLD_ANIM_RESTART_DELAY_MS then
                        playHoldAnim(STATE, ped)
                        STATE.holdAnimLostAt = now
                    end
                end
            end

            setControlsDisabled(true)

            if now - STATE.lastControlCheck >= controlCheckInterval then
                STATE.lastControlCheck = now
                local rmb = IsDisabledControlPressed(0, K.FOLLOW_CONTROL) or IsControlPressed(0, K.FOLLOW_CONTROL)
                local rmb2 = IsDisabledControlPressed(0, 25) or IsControlPressed(0, 25)
                STATE.aim = rmb or rmb2

                if STATE.aim or K.ALWAYS_TRACK then
                    if IsDisabledControlJustPressed(0, K.CONE_INCREASE) or IsControlJustPressed(0, K.CONE_INCREASE) then
                        STATE.tuneIndex = math.min(K.HALF_STEPS, STATE.tuneIndex + 1)
                        TriggerServerEvent('shift_lommelykt:server:Tuning', STATE.sessionToken, STATE.tuneIndex)
                    elseif IsDisabledControlJustPressed(0, K.CONE_DECREASE) or IsControlJustPressed(0, K.CONE_DECREASE) then
                        STATE.tuneIndex = math.max(-K.HALF_STEPS, STATE.tuneIndex - 1)
                        TriggerServerEvent('shift_lommelykt:server:Tuning', STATE.sessionToken, STATE.tuneIndex)
                    end

                    local tYawRel, tPitch = computeTargetRelAngles(ped)
                    local smoothing = (STATE.aim and K.FOLLOW_SMOOTH or K.FOLLOW_SMOOTH * 0.35) * frameTime
                    STATE.relYaw = U.lerp(STATE.relYaw, tYawRel, smoothing)
                    STATE.relPitch = U.lerp(STATE.relPitch, K.INVERT_PITCH and -tPitch or tPitch, smoothing)

                    if now - STATE.lastShare >= K.SHARE_INTERVAL_MS then
                        STATE.lastShare = now
                        local dy = (STATE._lastNet and math.abs(U.angdiff(STATE._lastNet.ry, STATE.relYaw))) or math.huge
                        local dp = (STATE._lastNet and math.abs(STATE.relPitch - STATE._lastNet.p)) or math.huge
                        if dy > K.MIN_YAW_DELTA or dp > K.MIN_PITCH_DELTA or (K.FORCE_IDLE_SHARE and not STATE.aim) then
                            TriggerServerEvent('shift_lommelykt:server:Orientation', STATE.sessionToken, STATE.relYaw, STATE.relPitch)
                            STATE._lastNet = { ry = STATE.relYaw, p = STATE.relPitch }
                        end
                    end
                end
            end

            local holdAnimInterrupted = STATE.holdAnimLostAt ~= 0
            local holdLightSuppressed = holdAnimInterrupted or (STATE.holdAnimLightReadyAt ~= 0 and now < STATE.holdAnimLightReadyAt)
            if STATE.holdAnimLightReadyAt ~= 0 and now >= STATE.holdAnimLightReadyAt then
                STATE.holdAnimLightReadyAt = 0
            end

            if STATE.corona and STATE.corona ~= 0 and DoesEntityExist(STATE.corona) then
                SetEntityVisible(STATE.corona, STATE.lightOn and not holdLightSuppressed, 0)
            end

            if not holdAnimInterrupted then
                local rx = K.ATTACH_ROT_X + STATE.relYaw * K.YAW_SCALE
                local rz = K.ATTACH_ROT_Z + STATE.relPitch * K.PITCH_SCALE
                local needReattach = false
                if K.REATTACH_EVERY_FRAME then
                    needReattach = true
                elseif (not STATE._apYaw) or math.abs(rx - STATE._apYaw) > 0.05 or math.abs(rz - STATE._apPitch) > 0.05 then
                    needReattach = true
                elseif now - lastForcedReattach > K.REATTACH_INTERVAL_MS then
                    needReattach = true
                end

                if needReattach then
                    STATE._apYaw, STATE._apPitch = attachPropForAim(ped, STATE.prop, boneIndex, STATE.relYaw, STATE.relPitch, true)
                    lastForcedReattach = now
                end
            end

            local origin, forward
            if STATE.prop and STATE.propExists then
                origin, forward = getPropBeamTransform(STATE.prop)
            end

            if not (origin and forward) and ped and boneIndex and not holdAnimInterrupted then
                origin, forward = getFallbackBeamTransform(ped, boneIndex, STATE.relYaw, STATE.relPitch)
            end

            if origin and forward then
                if STATE.lightOn and not holdLightSuppressed then
                    drawBeam(STATE, origin, forward)
                end

                STATE.lastOrigin, STATE.lastDir = origin, forward
            end

            Wait(0)
        end
    end)
end

RegisterNetEvent('shift_lommelykt:client:Orientation', function(src, relYaw, pitch)
    Remote:onOrientation(src, relYaw, pitch)
end)

RegisterNetEvent('shift_lommelykt:client:Unmounted', function(src)
    Remote:onUnmounted(src)
end)

RegisterNetEvent('shift_lommelykt:client:BeamState', function(src, isOn)
    Remote:onBeamState(src, isOn)
end)

RegisterNetEvent('shift_lommelykt:client:Tuning', function(src, tIndex)
    Remote:onTuning(src, tIndex)
end)

local deactivateFlashlight

local function setLightState(on, opts)
    opts = opts or {}
    local desired = on and true or false
    local previous = STATE.lightOn == true
    if not opts.force and previous == desired then
        return
    end

    STATE.lightOn = desired

    if STATE.corona and STATE.corona ~= 0 then
        SetEntityVisible(STATE.corona, desired, 0)
    end

    if LocalPlayer and LocalPlayer.state then
        LocalPlayer.state:set('shift_lommelykt_light_on', desired, true)
    end

    if previous ~= desired and not opts.skipAudio then
        playNativeToggleAudio(desired, STATE.prop or PlayerPedId())
    end

    if not opts.skipNet then
        TriggerServerEvent('shift_lommelykt:server:BeamState', STATE.sessionToken, desired)
    end
end

local function activateFlashlight()
    if STATE.active or STATE.busy then return end
    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped, false) then return end

    STATE.busy = true

    if LocalPlayer and LocalPlayer.state then
        STATE.prev.canUseWeapons = LocalPlayer.state.canUseWeapons
        LocalPlayer.state.canUseWeapons = false
    end

    playTransitionAnim(K.TAKE_OUT, ped)
    Wait(1400)

    STATE.prop = spawnOwnerProp(ped, STATE)
    Wait(500)
    stopTransitionAnim(K.TAKE_OUT, ped, 0.25)
    startHoldAnim(STATE, ped)

    Wait(250)

    if STATE.prop then
        STATE.corona = spawnCoronaFor(STATE.prop, ped)
        STATE.coronaExists = STATE.corona and DoesEntityExist(STATE.corona) or false
    end

    -- Lommelykten slås automatisk på idet den tas frem (bruk item igjen for å slå av og legge vekk)
    setLightState(true, { force = true })

    local cam = GetFinalRenderedCamRot(2)
    local pedHeading = GetEntityHeading(ped)
    STATE.relYaw = U.clamp(U.normdeg(cam.z - pedHeading), -K.YAW_LIMIT, K.YAW_LIMIT)
    STATE.relPitch = U.clamp(U.normdeg(cam.x), -K.PITCH_LIMIT, K.PITCH_LIMIT)

    STATE.active = true
    STATE.busy = false
    if LocalPlayer and LocalPlayer.state then
        LocalPlayer.state:set('shift_lommelykt_active', true, true)
    end

    if STATE.pendingDeactivate then
        STATE.pendingDeactivate = false
        deactivateFlashlight()
        return
    end

    TriggerServerEvent('shift_lommelykt:server:SessionState', STATE.sessionToken, true)
    TriggerServerEvent('shift_lommelykt:server:Orientation', STATE.sessionToken, STATE.relYaw, STATE.relPitch)
    STATE._lastNet = { ry = STATE.relYaw, p = STATE.relPitch }
    TriggerServerEvent('shift_lommelykt:server:Tuning', STATE.sessionToken, STATE.tuneIndex or 0)

    runOwnerLoop()
end

deactivateFlashlight = function()
    if not STATE.active or STATE.busy then return end
    STATE.busy = true
    STATE.active = false

    if LocalPlayer and LocalPlayer.state then
        LocalPlayer.state:set('shift_lommelykt_active', false, true)
    end

    setLightState(false)
    local ped = PlayerPedId()
    stopHoldAnim(STATE, ped)

    playTransitionAnim(K.PUT_AWAY, ped)
    Wait(1200)
    deleteOwnerProp(STATE, releaseAuthorizedSession)
    stopTransitionAnim(K.PUT_AWAY, ped, 0.5)

    STATE.relYaw = 0.0
    STATE.relPitch = -5.0
    STATE.tuneIndex = 0
    STATE._apYaw = nil
    STATE._apPitch = nil
    STATE.busy = false
    STATE.aim = false
    STATE.lastOrigin = nil
    STATE.lastDir = nil
    STATE._lastNet = nil
    STATE.pendingDeactivate = false

    if LocalPlayer and LocalPlayer.state then
        LocalPlayer.state.canUseWeapons = STATE.prev.canUseWeapons
    end
end

local function hardCleanup(_reason)
    local ped = PlayerPedId()

    setLightState(false, { force = true })

    ClearPedSecondaryTask(ped)
    ClearPedTasksImmediately(ped)
    StopAnimTask(ped, K.HOLD_ANIM_DICT, K.HOLD_ANIM_NAME, 0.25)
    StopAnimTask(ped, K.TAKE_OUT.dict, K.TAKE_OUT.anim, 0.25)
    StopAnimTask(ped, K.PUT_AWAY.dict, K.PUT_AWAY.anim, 0.25)

    deleteOwnerProp(STATE)
    Remote:clearAll()

    if LocalPlayer and LocalPlayer.state then
        if STATE.prev and STATE.prev.canUseWeapons ~= nil then
            LocalPlayer.state.canUseWeapons = STATE.prev.canUseWeapons
        else
            LocalPlayer.state.canUseWeapons = true
        end
        LocalPlayer.state:set('shift_lommelykt_active', false, true)
    end

    if GetSelectedPedWeapon(ped) ~= `WEAPON_UNARMED` then
        SetCurrentPedWeapon(ped, `WEAPON_UNARMED`, true)
    end

    STATE.lastOrigin, STATE.lastDir = nil, nil
    STATE.active = false
    STATE.busy = false
    STATE.aim = false
    STATE.animPlaying = false
    STATE.holdAnimLostAt = 0
    STATE.holdAnimLightReadyAt = 0
    STATE._apYaw = nil
    STATE._apPitch = nil
    STATE._lastNet = nil
    STATE.lastUsePayload = nil
    STATE.pendingDeactivate = false

    pcall(releaseAuthorizedSession)
end

-- Serveren avgjør (via itembruk) om lommelykten skal tas frem eller legges vekk
RegisterNetEvent('shift_lommelykt:client:AuthorizedUse', function(payload)
    STATE.lastUsePayload = payload or {}
    local token = type(payload) == 'table' and payload.sessionToken or nil
    local desiredActive = type(payload) == 'table' and payload.desiredActive or nil
    if type(token) ~= 'string' or token == '' or type(desiredActive) ~= 'boolean' then return end

    if desiredActive then
        if STATE.active then
            STATE.sessionToken = token
            deactivateFlashlight()
            return
        end

        STATE.sessionToken = token
        activateFlashlight()
        if not STATE.active then
            releaseAuthorizedSession()
        end
        return
    end

    if STATE.sessionToken ~= token then return end
    if STATE.busy then
        STATE.pendingDeactivate = true
        return
    end

    if STATE.active then
        deactivateFlashlight()
    else
        releaseAuthorizedSession()
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    hardCleanup('resource_stop')
end)

AddEventHandler('onResourceStart', function(res)
    if res ~= GetCurrentResourceName() then return end
    resetState(STATE)
    Remote:reset()
end)

CreateThread(function()
    local lastCheck = 0
    local checkInterval = 300
    local weaponCheckInterval = 600
    local lastWeaponCheck = 0

    while true do
        if STATE.active then
            local now = GetGameTimer()
            local ped = getCachedPed()

            if ped and now - lastCheck >= checkInterval then
                lastCheck = now
                if IsPedInAnyVehicle(ped, false) or IsPedRagdoll(ped) or IsEntityDead(ped) then
                    deactivateFlashlight()
                end
            end

            if ped and now - lastWeaponCheck >= weaponCheckInterval then
                lastWeaponCheck = now
                if GetSelectedPedWeapon(ped) ~= `WEAPON_UNARMED` then
                    SetCurrentPedWeapon(ped, `WEAPON_UNARMED`, true)
                end
            end

            Wait(100)
        else
            Wait(1000)
        end
    end
end)

--#endregion
