-- shift_telefon - lyder fra GTA selv (som i npwd): ringetonen spilles fra karakteren (statebag, sa alle i
-- naerheten horer at telefonen din ringer), meldingslyden er "Text_Arrive_Tone" fra telefonlydene, og den
-- som ringer ut horer GTA sin ringelyd. Lydlos og Ikke forstyrr gir ingen lyd.

local RINGTONES = Config.Sounds.Ringtones
local NOTIFS = Config.Sounds.Notifications
local ALLOWED = {}
for _, v in pairs(RINGTONES) do ALLOWED[v] = true end

local settings = nil        -- { ringtone, notifSound, silent, dnd } fra telefonens innstillinger
local ringingCall = nil
local ringbackId = nil
local previewUntil = 0

--- Innstillingene til telefonen du har pa deg. Hentes forste gang de trengs, og oppdateres nar
--- telefonen apnes eller du endrer dem.
function Telefon.SoundSettings(s)
    if type(s) ~= 'table' then return end
    settings = settings or {}
    for _, k in ipairs({ 'ringtone', 'notifSound', 'silent', 'dnd' }) do
        if s[k] ~= nil then settings[k] = s[k] end
    end
end

local function current()
    if not settings then
        settings = lib.callback.await('shift_telefon:soundSettings', false) or {}
    end
    return settings
end

local function quiet(s)
    return s.silent == true or s.dnd == true
end

---------------------------------------------------------------------------------------------------
-- Ringetonen (horbar for alle i naerheten)
---------------------------------------------------------------------------------------------------

AddStateBagChangeHandler('telefonRinger', nil, function(bag, _, value)
    local id = tonumber(bag:match('^player:(%d+)$'))
    if not id then return end
    local player = GetPlayerFromServerId(id)
    if player == -1 then return end
    local ped = GetPlayerPed(player)
    if ped == 0 then return end
    if type(value) == 'string' and ALLOWED[value] then
        PlayPedRingtone(value, ped, true)
    else
        StopPedRingtone(ped)
    end
end)

local function ringStop()
    ringingCall = nil
    if LocalPlayer.state.telefonRinger then LocalPlayer.state:set('telefonRinger', false, true) end
end

local function ringStart(callId)
    local s = current()
    if quiet(s) then return end
    local tone = RINGTONES[s.ringtone or 'ifruit']
    if not tone then return end   -- "Stille vibrering"
    ringingCall = callId
    LocalPlayer.state:set('telefonRinger', tone, true)
    -- Sikkerhet: ringingen stopper uansett nar tiden er ute.
    SetTimeout((Config.RingSeconds + 2) * 1000, function()
        if ringingCall == callId then ringStop() end
    end)
end

---------------------------------------------------------------------------------------------------
-- Ringelyd for den som ringer, og legg-pa-lyden
---------------------------------------------------------------------------------------------------

function Telefon.Ringback(on, seconds)
    if ringbackId then
        StopSound(ringbackId)
        ReleaseSoundId(ringbackId)
        ringbackId = nil
    end
    if not on then return end
    local id = GetSoundId()
    ringbackId = id
    PlaySoundFrontend(id, 'Dial_and_Remote_Ring', 'Phone_SoundSet_Default', true)
    if seconds then
        SetTimeout(seconds * 1000, function() if ringbackId == id then Telefon.Ringback(false) end end)
    end
end

local function hangUp()
    PlaySoundFrontend(-1, 'Hang_Up', 'Phone_SoundSet_Default', true)
end

AddEventHandler('shift_telefon:incoming', function(data)
    if type(data) == 'table' and data.callId then ringStart(data.callId) end
end)

AddEventHandler('shift_telefon:callUpdate', function(data)
    if type(data) ~= 'table' then return end
    if ringingCall == data.callId then ringStop() end
    if data.status == 'active' then Telefon.Ringback(false) end
end)

AddEventHandler('shift_telefon:callEnded', function(data)
    if type(data) ~= 'table' then return end
    local wasRinging = ringingCall == data.callId
    if wasRinging then ringStop() end
    local hadRingback = ringbackId ~= nil
    Telefon.Ringback(false)
    -- Legg-pa-lyd nar en samtale du var i (eller ringte ut) er over, ikke for tapte anrop.
    if not wasRinging and (hadRingback or data.reason == 'lagt_pa' or data.reason == 'avvist') then hangUp() end
end)

Telefon.RingStop = ringStop

---------------------------------------------------------------------------------------------------
-- Meldingslyd
---------------------------------------------------------------------------------------------------

AddEventHandler('shift_telefon:notify', function()
    -- Uten dekning legges varselet i ko, og en vat telefon er av: ingen lyd da.
    if not Telefon.coverage or (Telefon.IsWet and Telefon.IsWet()) then return end
    local s = current()
    if quiet(s) then return end
    local set = NOTIFS[s.notifSound or 'standard']
    if set then PlaySoundFrontend(-1, 'Text_Arrive_Tone', set, true) end
end)

---------------------------------------------------------------------------------------------------
-- Forhandsvisning i Innstillinger
---------------------------------------------------------------------------------------------------

RegisterNUICallback('soundPreview', function(data, cb)
    cb(true)
    if type(data) ~= 'table' then return end
    if data.ringtone then
        local tone = RINGTONES[data.ringtone]
        if not tone or ringingCall then return end
        local until_ = GetGameTimer() + 3000
        previewUntil = until_
        PlayPedRingtone(tone, cache.ped, true)
        SetTimeout(3000, function()
            if previewUntil == until_ and not ringingCall then StopPedRingtone(cache.ped) end
        end)
    elseif data.notifSound then
        local set = NOTIFS[data.notifSound]
        if set then PlaySoundFrontend(-1, 'Text_Arrive_Tone', set, true) end
    end
end)

-- Etter en omstart av ressursen ringer ingenting.
ringStop()
