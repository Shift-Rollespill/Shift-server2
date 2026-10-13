-- Receive-only endpoints derived by shift_radio from server inventory and proximity.
local routes, previousTargets, previousAudio = {}, {}, {}
local function stable(value)
    local ids, rows = {}, {}
    for id in pairs(value) do ids[#ids+1] = id end
    table.sort(ids)
    for _, id in ipairs(ids) do
        local v=value[id]
        rows[#rows+1] = type(v)=='table' and ('%s:%s:%.2f:%.2f:%.2f:%.3f:%s'):format(id,v.radioId,v.x,v.y,v.z,v.volume,tostring(v.private)) or tostring(id)
    end
    return table.concat(rows,'|')
end
function refreshRadioSpeakerRoutes()
    local targets, audio = {}, {}
    for sender, listeners in pairs(routes) do
        local channel = voiceData[sender] and voiceData[sender].radio
        for listener, emitter in pairs(listeners) do
            if channel == emitter.channel and GetPlayerName(sender) and GetPlayerName(listener) then
                targets[sender] = targets[sender] or {}; targets[sender][listener] = true
                if radioData[channel] and radioData[channel][sender] == true then
                    audio[listener] = audio[listener] or {}; audio[listener][sender] = emitter
                end
            end
        end
    end
    for _, value in ipairs(GetPlayers()) do
        local id=tonumber(value)
        local out, incoming = targets[id] or {}, audio[id] or {}
        local outKey, inKey = stable(out), stable(incoming)
        if previousTargets[id] ~= outKey then previousTargets[id]=outKey; TriggerClientEvent('pma-voice:radioSpeakerTargets',id,out) end
        if previousAudio[id] ~= inKey then previousAudio[id]=inKey; TriggerClientEvent('pma-voice:radioSpeakerAudio',id,incoming) end
    end
end
exports('setRadioSpeakerRoutes',function(value)
    if GetInvokingResource() ~= 'shift_radio' then return false end
    routes = value or {}
    refreshRadioSpeakerRoutes()
    return true
end)
AddEventHandler('playerDropped',function()
    routes[source]=nil; previousTargets[source]=nil; previousAudio[source]=nil
    for _, listeners in pairs(routes) do listeners[source]=nil end
    refreshRadioSpeakerRoutes()
end)
AddEventHandler('onResourceStop',function(resource)
    if resource == 'shift_radio' then routes={}; refreshRadioSpeakerRoutes() end
end)
