-- shift_telefon - klient, fase 2: anrop, meldinger og kontakter. Alt her er hendelser og NUI-kall,
-- ingen lokker (bortsett fra demping, som bare gar mens noen i samtalen har dempet seg).

local incoming = nil   -- callId som ringer hos meg
local current = nil    -- callId jeg er med i
local muted = {}       -- [serverId] = true for de som har dempet seg i samtalen

---------------------------------------------------------------------------------------------------
-- Demp: de andre i samtalen hores ikke av meg mens de er dempet
---------------------------------------------------------------------------------------------------

local muteLoop = false
local function applyMutes()
    if muteLoop then return end
    muteLoop = true
    CreateThread(function()
        while next(muted) do
            -- pma-voice setter volum selv nar noen begynner a snakke, sa vi setter det pa nytt hvert sekund.
            for id in pairs(muted) do MumbleSetVolumeOverrideByServerId(id, 0.0) end
            Wait(1000)
        end
        muteLoop = false
    end)
end

local function clearMutes()
    for id in pairs(muted) do MumbleSetVolumeOverrideByServerId(id, -1.0) end
    muted = {}
end

RegisterNetEvent('shift_telefon:muteMember', function(member, isMuted)
    if type(member) ~= 'number' then return end
    if isMuted then
        muted[member] = true
        applyMutes()
    else
        muted[member] = nil
        -- Tilbake til samtalevolumet til pma-voice. -1 (ingen overstyring) ville gjort at personen bare
        -- hores pa naert hold, altsa stum i samtalen.
        local ok, vol = pcall(function() return exports['pma-voice']:getCallVolume() end)
        -- getCallVolume svarer i prosent (0-100).
        MumbleSetVolumeOverrideByServerId(member, ok and tonumber(vol) and tonumber(vol) / 100 or 0.6)
    end
end)

---------------------------------------------------------------------------------------------------
-- Anrop fra serveren
---------------------------------------------------------------------------------------------------

RegisterNetEvent('shift_telefon:incoming', function(data)
    if type(data) ~= 'table' then return end
    incoming = data.callId
    SendNUIMessage({ action = 'incomingCall', data = data })
end)

RegisterNetEvent('shift_telefon:callUpdate', function(data)
    if type(data) ~= 'table' then return end
    if incoming == data.callId then incoming = nil end
    current = data.callId
    SendNUIMessage({ action = 'callUpdate', data = data })
    Telefon.RefreshAnim()
end)

RegisterNetEvent('shift_telefon:callEnded', function(data)
    if type(data) ~= 'table' then return end
    if incoming == data.callId then incoming = nil end
    if current == data.callId then
        current = nil
        clearMutes()
    end
    SendNUIMessage({ action = 'callEnded', data = data })
    Telefon.RefreshAnim()
end)

local function answer()
    if not incoming then return false end
    -- Dod, i handjern eller med vat telefon kan du ikke svare (det ringer videre til det gir seg).
    local reason = Telefon.Blocked and Telefon.Blocked()
    if reason then
        lib.notify({ title = 'Telefon', description = reason, type = 'error' })
        return false
    end
    local id = incoming
    if not lib.callback.await('shift_telefon:answer', false, id) then return false end
    -- Svarer du mens telefonen er lagt bort, kommer den opp med samtalen.
    if not Telefon.IsOpen() then Telefon.Open() end
    return true
end

local function decline()
    if not incoming then return end
    Telefon.RingStop()
    lib.callback.await('shift_telefon:endCall', false, incoming)
end

--- Legger pa (eller avviser) uansett hva UI-en viser: telefonen er borte, vat eller du er dod.
function Telefon.EndCurrentCall()
    local id = current or incoming
    if not id then return end
    Telefon.RingStop()
    Telefon.Ringback(false)
    CreateThread(function() lib.callback.await('shift_telefon:endCall', false, id) end)
end

Telefon.IsRinging = function() return incoming ~= nil end
Telefon.InCall = function() return current ~= nil end

-- Enter svarer og Backspace legger pa, bare mens det ringer og du ikke skriver i et felt.
RegisterCommand('+telefon_svar', function()
    if incoming and not Telefon.IsTyping() then answer() end
end, false)
RegisterCommand('-telefon_svar', function() end, false)
RegisterKeyMapping('+telefon_svar', 'Telefon: svar pa anrop', 'keyboard', Config.AnswerKey)

RegisterCommand('+telefon_avvis', function()
    if incoming and not Telefon.IsTyping() then decline() end
end, false)
RegisterCommand('-telefon_avvis', function() end, false)
RegisterKeyMapping('+telefon_avvis', 'Telefon: legg pa nar det ringer', 'keyboard', Config.DeclineKey)

---------------------------------------------------------------------------------------------------
-- Meldinger fra serveren
---------------------------------------------------------------------------------------------------

RegisterNetEvent('shift_telefon:message', function(data)
    if type(data) == 'table' then SendNUIMessage({ action = 'message', data = data }) end
end)

RegisterNetEvent('shift_telefon:typing', function(data)
    if type(data) == 'table' then SendNUIMessage({ action = 'typing', data = data }) end
end)

---------------------------------------------------------------------------------------------------
-- NUI-kall
---------------------------------------------------------------------------------------------------

local function relay(name, callback, map)
    RegisterNUICallback(name, function(data, cb)
        data = type(data) == 'table' and data or {}
        cb(lib.callback.await(callback, false, map(data)))
    end)
end

-- anrop
RegisterNUICallback('startCall', function(data, cb)
    local res = lib.callback.await('shift_telefon:startCall', false, data and data.targets, data and data.hidden == true)
    if res and res.callId then
        current = res.callId
        Telefon.RefreshAnim()
        Telefon.Ringback(true)
    elseif res and res.error == 'ikke_naas' and (tonumber(res.ring) or 0) > 0 then
        Telefon.Ringback(true, tonumber(res.ring))
    end
    cb(res or { error = 'feil' })
end)
RegisterNUICallback('answerCall', function(_, cb) cb(answer()) end)
RegisterNUICallback('endCall', function(data, cb)
    Telefon.Ringback(false)
    Telefon.RingStop()
    local id = data and data.callId or current or incoming
    cb(id and lib.callback.await('shift_telefon:endCall', false, id) or true)
end)
RegisterNUICallback('callControl', function(data, cb)
    cb(lib.callback.await('shift_telefon:callControl', false, data.callId or current, data.key, data.value == true))
end)
RegisterNUICallback('callAdd', function(data, cb)
    cb(lib.callback.await('shift_telefon:callAdd', false, data.callId or current, data.target))
end)

-- kontakter
relay('getContacts', 'shift_telefon:getContacts', function() return nil end)
RegisterNUICallback('saveContact', function(data, cb) cb(lib.callback.await('shift_telefon:saveContact', false, data)) end)
RegisterNUICallback('deleteContact', function(data, cb) cb(lib.callback.await('shift_telefon:deleteContact', false, data.id)) end)
RegisterNUICallback('favContact', function(data, cb) cb(lib.callback.await('shift_telefon:favContact', false, data.id, data.fav == true)) end)
RegisterNUICallback('block', function(data, cb) cb(lib.callback.await('shift_telefon:block', false, data.number, data.on == true)) end)
RegisterNUICallback('nearby', function(_, cb) cb(lib.callback.await('shift_telefon:nearby', false) or {}) end)
RegisterNUICallback('shareContact', function(data, cb) cb(lib.callback.await('shift_telefon:shareContact', false, data.target)) end)
RegisterNUICallback('getCalls', function(_, cb) cb(lib.callback.await('shift_telefon:getCalls', false) or {}) end)
RegisterNUICallback('getVoicemail', function(_, cb) cb(lib.callback.await('shift_telefon:getVoicemail', false) or {}) end)
RegisterNUICallback('voicemailAction', function(data, cb) cb(lib.callback.await('shift_telefon:voicemailAction', false, data.id, data.action)) end)
RegisterNUICallback('saveVoicemail', function(data, cb) cb(lib.callback.await('shift_telefon:saveVoicemail', false, data)) end)

-- meldinger
RegisterNUICallback('getThreads', function(_, cb) cb(lib.callback.await('shift_telefon:getThreads', false) or {}) end)
RegisterNUICallback('getThread', function(data, cb) cb(lib.callback.await('shift_telefon:getThread', false, data.id)) end)
RegisterNUICallback('markRead', function(data, cb) cb(lib.callback.await('shift_telefon:markRead', false, data.id)) end)
RegisterNUICallback('sendMessage', function(data, cb)
    if data.kind == 'location' then
        local c = GetEntityCoords(cache.ped)
        data.street = GetStreetNameFromHashKey(GetStreetNameAtCoord(c.x, c.y, c.z))
    end
    cb(lib.callback.await('shift_telefon:sendMessage', false, data))
end)
RegisterNUICallback('addToThread', function(data, cb) cb(lib.callback.await('shift_telefon:addToThread', false, data.id, data.numbers)) end)
RegisterNUICallback('typing', function(data, cb)
    if type(data.id) == 'number' then TriggerServerEvent('shift_telefon:typing', data.id) end
    cb(1)
end)
RegisterNUICallback('setWaypoint', function(data, cb)
    if type(data.x) == 'number' and type(data.y) == 'number' then SetNewWaypoint(data.x + 0.0, data.y + 0.0) end
    cb(1)
end)

---------------------------------------------------------------------------------------------------
-- lb-phone-kompatible bedriftsmeldinger (wasabi_ambulance)
---------------------------------------------------------------------------------------------------

exports('SendCompanyMessage', function(job, message)
    if type(job) == 'string' and type(message) == 'string' then TriggerServerEvent('shift_telefon:companyMessage', job, message, false) end
end)

exports('SendCompanyCoords', function(job)
    if type(job) == 'string' then TriggerServerEvent('shift_telefon:companyMessage', job, nil, true) end
end)

AddEventHandler('onResourceStop', function(name)
    if name == GetCurrentResourceName() then clearMutes() end
end)
