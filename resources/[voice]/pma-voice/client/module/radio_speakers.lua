radioSpeakerTargets = {}
radioSpeakerAudio = {}
local applied, submixes, appliedMixes = {}, {}, {}
local function isMuted(id)
    return exports['pma-voice']:isPlayerMuted(id)
end
local function numericKeys(data)
    local normalized={}
    for id,value in pairs(data or {}) do normalized[tonumber(id)]=value end
    return normalized
end
local function restore(id)
    if not applied[id] then return end
    applied[id]=nil
    appliedMixes[id]=nil
    if isMuted(id) then MumbleSetVolumeOverrideByServerId(id,0.0); restoreDefaultSubmix(id)
    elseif radioData[id] and isRadioEnabled() then toggleVoice(id,true,'radio')
    elseif callData[id] then toggleVoice(id,true,'call')
    else MumbleSetVolumeOverrideByServerId(id,-1.0); restoreDefaultSubmix(id) end
end
local function submix(pan)
    local index=math.max(0,math.min(4,math.floor((pan+1)*2+.5)))
    if not submixes[index] then
        local effect=CreateAudioSubmix('GroundRadio'..index)
        SetAudioSubmixEffectRadioFx(effect,0)
        SetAudioSubmixEffectParamInt(effect,0,GetHashKey('default'),1)
        AddAudioSubmixOutput(effect,0)
        local p=index/4
        SetAudioSubmixOutputVolumes(effect,0,math.sqrt(1-p),math.sqrt(p),0.0,0.0,0.0,0.0)
        submixes[index]=effect
    end
    return submixes[index]
end
function refreshRadioSpeakerVoice(id)
    local emitter=radioSpeakerAudio[id]
    if not emitter or isMuted(id) or callData[id] or (radioData[id] and isRadioEnabled()) then restore(id); return end
    local here=GetEntityCoords(PlayerPedId())
    local dx,dy,dz=emitter.x-here.x,emitter.y-here.y,emitter.z-here.z
    local distance=math.sqrt(dx*dx+dy*dy+dz*dz)
    if distance >= emitter.range then restore(id); return end
    -- Mumble exposes one voice stream per talker. Prefer direct nearby speech when
    -- the transmitter is physically present, instead of filtering it a second time.
    local player=GetPlayerFromServerId(id)
    if player ~= -1 then
        local proximity = Player(id).state.proximity
        local directRange = proximity and tonumber(proximity.distance) or 1.5
        if #(GetEntityCoords(GetPlayerPed(player))-here) < directRange then restore(id); return end
    end
    local gain=emitter.private and emitter.volume or math.min(1.0, emitter.volume*1.5)*(1-distance/emitter.range)
    local yaw=math.rad(GetGameplayCamRot(2).z)
    local pan=emitter.private and 0 or (distance > .1 and (dx*math.cos(yaw)+dy*math.sin(yaw))/distance or 0)
    MumbleSetVolumeOverrideByServerId(id,gain)
    if GetConvarInt('voice_enableSubmix',1)==1 then
        local mix = submix(pan)
        if appliedMixes[id] ~= mix then
            MumbleSetSubmixForServerId(id,mix)
            appliedMixes[id] = mix
        end
    end
    applied[id]=true
end
RegisterNetEvent('pma-voice:radioSpeakerTargets',function(data)
    radioSpeakerTargets=numericKeys(data)
    MumbleClearVoiceTargetPlayers(voiceTarget)
    if radioPressed then addVoiceTargets(radioData,callData,radioSpeakerTargets) else addVoiceTargets(callData) end
end)
RegisterNetEvent('pma-voice:radioSpeakerAudio',function(data)
    radioSpeakerAudio=numericKeys(data)
    for id in pairs(applied) do if not radioSpeakerAudio[id] then restore(id) end end
    for id in pairs(radioSpeakerAudio) do refreshRadioSpeakerVoice(id) end
end)
CreateThread(function()
    while true do
        Wait(next(radioSpeakerAudio) and 100 or 400)
        for id in pairs(radioSpeakerAudio) do refreshRadioSpeakerVoice(id) end
    end
end)
AddEventHandler('onResourceStop',function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for id in pairs(applied) do MumbleSetVolumeOverrideByServerId(id,-1.0); MumbleSetSubmixForServerId(id,-1) end
end)
