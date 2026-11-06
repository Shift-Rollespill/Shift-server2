-- shift_telefon - anrop via pma-voice. En samtale er en kanal i pma-voice (Config.CallChannelOffset + id).
-- Det ringer i Config.RingSeconds. Gruppesamtaler, vent, demp og hoyttaler hores pa serveren.
if not Telefon then return end

local Calls = {}      -- [id] = samtale
local InCall = {}     -- [source] = id (med i eller ringer ut)
local Ringing = {}    -- [source] = id (det ringer hos denne)
local Listeners = {}  -- [source] = id (star ved en hoyttaler)
local nextId = 0
local dialed = {}     -- [source] = { tidspunkter } for grensen pa antall anrop per minutt
local emergencyDispatch   -- defineres lenger ned (trengs i finish)
local Voicemail = {}  -- [source] = { to, from, hidden, untilTs }: kan legge igjen beskjed etter et ubesvart anrop


local function voice(src, channel)
    if GetResourceState('pma-voice') ~= 'started' then return end
    exports['pma-voice']:setPlayerCall(src, channel)
end

local function count(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end

local function displayName(viewerNumber, number, hidden)
    if hidden then return 'Skjult nummer' end
    return Telefon.ContactName(viewerNumber, number) or number
end

local function online(src)
    local state = Player(src).state
    return state.telefonNaa ~= false
end

--- Hvem i samtalen en spiller ser (alle andre enn seg selv), som navn.
local function namesFor(call, src)
    local viewer = Telefon.NumberOf(src)
    local out = {}
    for member in pairs(call.members) do
        if member ~= src then
            local number = call.numbers[member]
            out[#out + 1] = displayName(viewer, number, call.hidden and member == call.caller)
        end
    end
    return out
end

local function sendUpdate(call)
    for member in pairs(call.members) do
        -- elapsed i tillegg til tidspunktet: klokka pa PC-en til spilleren er ikke serverens klokke.
        TriggerClientEvent('shift_telefon:callUpdate', member, {
            callId = call.id, status = call.started and 'active' or 'outgoing', started = call.started,
            elapsed = call.started and (os.time() - call.started) or nil, names = namesFor(call, member),
        })
    end
end

local function logCall(src, call, kind)
    local owner = call.numbers[src]
    if not owner then return end
    local others = {}
    for member in pairs(call.numbers) do
        if member ~= src then others[#others + 1] = call.numbers[member] end
    end
    if call.job and src == call.caller then others = { call.emergency and call.emergency.number or ('job:' .. call.job) } end
    local duration = (call.started and call.joinedAt[src]) and (os.time() - call.joinedAt[src]) or 0
    -- Skjult nummer lagres som skjult hos alle (getCalls viser det som skjult hos de som ble ringt).
    MySQL.insert('INSERT INTO telefon_calls (owner, other, kind, duration, hidden, is_group) VALUES (?, ?, ?, ?, ?, ?)',
        { owner, table.concat(others, ','):sub(1, 120), kind, duration, call.hidden and 1 or 0, #others > 1 and 1 or 0 })
end

local function stopSpeaker(call, owner)
    call.speaker[owner] = nil
    for listener, id in pairs(Listeners) do
        if id == call.id and call.listenerOwner[listener] == owner then
            Listeners[listener] = nil
            call.listenerOwner[listener] = nil
            voice(listener, 0)
        end
    end
end

--- Spilleren star ikke lenger ved noens hoyttaler (de svarer eller ringer selv). Uten dette ble de satt
--- til kanal 0, og dermed kastet ut av sin egen samtale, nar de gikk fra hoyttaleren.
local function dropListener(p)
    local id = Listeners[p]
    if not id then return end
    Listeners[p] = nil
    local lc = Calls[id]
    if lc then lc.listenerOwner[p] = nil end
end

--- Den som kommer inn i en samtale (svarer eller star ved hoyttaleren) skal ikke hore de som har dempet seg.
local function sendMutes(call, target)
    for member in pairs(call.muted) do
        if member ~= target then TriggerClientEvent('shift_telefon:muteMember', target, member, true) end
    end
end

local function finish(call, reason)
    if not Calls[call.id] then return end
    Calls[call.id] = nil
    for owner in pairs(call.speaker) do stopSpeaker(call, owner) end
    -- Ingen svar eller avvist i en vanlig 1:1-samtale: den som ringte kan legge igjen en talepostbeskjed.
    local vm = nil
    if (reason == 'ingen_svar' or reason == 'avvist') and not call.started and call.vmTarget then
        vm = { number = call.vmTarget }
        Voicemail[call.caller] = { to = call.vmTarget, from = call.numbers[call.caller], hidden = call.hidden, untilTs = os.time() + 180 }
    end
    -- Nodanrop som ingen svarte pa (eller alle avviste): etaten far posisjonen i dispatch.
    local callerReason = reason
    if call.emergency and not call.started and (reason == 'ingen_svar' or reason == 'avvist') then
        emergencyDispatch(call.caller, call.emergency, call.numbers[call.caller] or '', call.hidden)
        callerReason = 'nod_varslet'
    end
    for member in pairs(call.members) do
        voice(member, 0)
        InCall[member] = nil
        logCall(member, call, member == call.caller and 'ut' or 'inn')
        TriggerClientEvent('shift_telefon:callEnded', member, { callId = call.id, reason = member == call.caller and callerReason or reason, voicemail = member == call.caller and vm or nil })
    end
    for target, number in pairs(call.ringing) do
        Ringing[target] = nil
        TriggerClientEvent('shift_telefon:callEnded', target, { callId = call.id, reason = 'tapt' })
        call.numbers[target] = number
        logCall(target, call, 'tapt')
        local from = displayName(number, call.numbers[call.caller], call.hidden)
        Telefon.Notify(number, { app = 'telefon', title = 'Tapt anrop', body = call.job and ('Kunde ringte ' .. (call.jobLabel or call.job)) or from })
    end
end

--- Er det bare en igjen i en samtale som har startet, og ingen det ringer hos, er den over.
local function settle(call)
    if Calls[call.id] and call.started and count(call.members) < 2 and next(call.ringing) == nil then
        finish(call, 'lagt_pa')
        return true
    end
    return false
end

--- Ringer en spiller. Returnerer true hvis det faktisk ringer hos dem.
local function ring(call, target, number)
    if InCall[target] or Ringing[target] or not online(target) then return false end
    -- Blokkert er blokkert, ogsa med skjult nummer (serveren vet hvem som ringer).
    if Telefon.IsBlocked(number, call.numbers[call.caller]) then return false end
    call.ringing[target] = number
    Ringing[target] = call.id
    local name = displayName(number, call.numbers[call.caller], call.hidden)
    if call.job then name = ('%s · %s'):format(call.jobLabel or call.job, name) end
    TriggerClientEvent('shift_telefon:incoming', target, { callId = call.id, name = name })
    return true
end

--- Hvem et nummer (eller job:navn) skal ringe hos: liste med { source, number }.
local function resolve(target)
    local em = Config.EmergencyNumbers and Config.EmergencyNumbers[tostring(target)]
    local job = em and em.job or (type(target) == 'string' and target:match('^job:([%w_]+)$'))
    if job then
        local _, sources = exports.qbx_core:GetDutyCountJob(job)
        local out = {}
        for _, s in ipairs(sources or {}) do
            local n = Telefon.NumberOf(s)
            if n then out[#out + 1] = { source = s, number = n } end
        end
        return out, job
    end
    local number = Telefon.CleanNumber(target)
    if not number then return {}, nil end
    local src = Telefon.CarrierOf(number)
    return src and { { source = src, number = number } } or {}, nil, number
end

---------------------------------------------------------------------------------------------------
-- Callbacks
---------------------------------------------------------------------------------------------------

--- Nodnummeret i en liste med mal (bare nar det er det eneste), ellers nil.
local function emergencyOf(targets)
    if type(targets) ~= 'table' or #targets ~= 1 or not Config.EmergencyNumbers then return nil end
    local number = tostring(targets[1])
    local em = Config.EmergencyNumbers[number]
    return em and { number = number, job = em.job, label = em.label, dispatch = em.dispatch } or nil
end

--- Ingen svarte pa et nodanrop: etaten far et varsel i ps-dispatch med hvor den som ringte er.
emergencyDispatch = function(src, em, callerNumber, hidden)
    if GetResourceState('ps-dispatch') ~= 'started' then return end
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return end
    local c = GetEntityCoords(ped)
    local pretty = hidden and 'skjult nummer'
        or #callerNumber == 8 and ('%s %s %s'):format(callerNumber:sub(1, 3), callerNumber:sub(4, 5), callerNumber:sub(6)) or callerNumber
    TriggerEvent('ps-dispatch:server:notify', {
        message = em.label, codeName = 'nodsamtale', code = em.number, icon = 'fas fa-phone-volume', priority = 1,
        coords = vec3(c.x, c.y, c.z), information = ('Ubesvart nødsamtale fra %s'):format(pretty), informationLabel = 'Telefon',
        alert = { radius = 0, sprite = 817, color = 1, scale = 1.0, length = 3, sound = 'Lose_1st', sound2 = 'GTAO_FM_Events_Soundset', offset = false, flash = true },
        jobs = em.dispatch or { em.job },
    })
end

lib.callback.register('shift_telefon:startCall', function(src, targets, hidden)
    local active = Telefon.Require(src)
    -- Nodnumre virker ogsa fra laseskjermen (uten PIN), som pa en ekte telefon.
    local em = emergencyOf(targets)
    if not active or not (active.unlocked or em) or type(targets) ~= 'table' or #targets == 0 then return { error = 'feil' } end
    if InCall[src] or Ringing[src] then return { error = 'opptatt' } end
    local now, recent = os.time(), {}
    for _, t in ipairs(dialed[src] or {}) do if now - t < 60 then recent[#recent + 1] = t end end
    dialed[src] = recent
    if #recent >= (Config.CallsPerMinute or 6) then return { error = 'for_mange' } end
    recent[#recent + 1] = now
    dropListener(src)

    nextId = nextId + 1
    local call = {
        -- Skjult nummer gjelder ogsa 112/113: nodetaten ser "Skjult nummer", men far fortsatt posisjonen.
        id = nextId, caller = src, hidden = hidden == true, created = os.time(), emergency = em,
        members = { [src] = true }, ringing = {}, numbers = { [src] = active.number }, joinedAt = { [src] = os.time() },
        speaker = {}, listenerOwner = {}, muted = {}, held = {},
    }
    call.channel = Config.CallChannelOffset + call.id
    Calls[call.id] = call
    InCall[src] = call.id

    local rang, missed = 0, {}
    for i = 1, math.min(#targets, Config.MaxCallMembers) do
        local list, job, plainNumber = resolve(targets[i])
        if job then
            call.job = job
            local data = exports.qbx_core:GetJob(job)
            call.jobLabel = em and em.label or (data and data.label or job)
        end
        for _, t in ipairs(list) do
            if t.source ~= src and ring(call, t.source, t.number) then rang = rang + 1 end
        end
        if #list == 0 and plainNumber and plainNumber ~= active.number then missed[#missed + 1] = plainNumber end
    end
    -- Talepost gjelder vanlige anrop til en person (ikke bedrifter eller gruppesamtaler).
    if #targets == 1 and not call.job then
        local only = Telefon.CleanNumber(targets[1])
        if only and only ~= active.number then call.vmTarget = only end
    end

    -- Ingen a ringe til: logg som ubesvart hos mottakeren (hvis nummeret finnes) og avslutt.
    if rang == 0 then
        Calls[call.id] = nil
        InCall[src] = nil
        for _, number in ipairs(missed) do
            if MySQL.scalar.await('SELECT 1 FROM telefon_phones WHERE number = ?', { number }) and not Telefon.IsBlocked(number, active.number) then
                MySQL.insert('INSERT INTO telefon_calls (owner, other, kind, hidden) VALUES (?, ?, ?, ?)', { number, active.number, 'tapt', call.hidden and 1 or 0 })
                Telefon.Notify(number, { app = 'telefon', title = 'Tapt anrop', body = displayName(number, active.number, call.hidden) })
            end
        end
        MySQL.insert('INSERT INTO telefon_calls (owner, other, kind, hidden) VALUES (?, ?, ?, ?)', { active.number, em and em.number or (call.job and ('job:' .. call.job)) or table.concat(missed, ','), 'ut', call.hidden and 1 or 0 })
        -- Nodnummer uten noen pa vakt: etaten far posisjonen i dispatch, og den som ringer far vite det.
        if em then
            emergencyDispatch(src, em, active.number, call.hidden)
            return { error = 'nod_varslet' }
        end
        -- Ingen kan svare (ogsa nar det bare er du pa jobb i bedriften): opptattsignal, sa legges det pa.
        return { error = 'ikke_naas', ring = Config.UnreachableRingSeconds, beep = Config.UnreachableBeepSeconds }
    end

    SetTimeout(Config.RingSeconds * 1000, function()
        if Calls[call.id] and not call.started then finish(call, 'ingen_svar') end
    end)
    return { callId = call.id }
end)

lib.callback.register('shift_telefon:answer', function(src, callId)
    local call = Calls[callId]
    if not call or not call.ringing[src] or not Telefon.NumberOf(src) then return false end
    local number = call.ringing[src]
    call.ringing[src] = nil
    Ringing[src] = nil
    dropListener(src)
    call.members[src] = true
    call.numbers[src] = number
    call.joinedAt[src] = os.time()
    InCall[src] = call.id

    if not call.started then
        call.started = os.time()
        call.joinedAt[call.caller] = call.started
        voice(call.caller, call.channel)
    end
    voice(src, call.channel)
    sendMutes(call, src)

    -- Bedriftsanrop: forste ansatt som svarer tar det, de andre slutter a ringe.
    if call.job then
        for target in pairs(call.ringing) do
            Ringing[target] = nil
            TriggerClientEvent('shift_telefon:callEnded', target, { callId = call.id, reason = 'besvart' })
        end
        call.ringing = {}
    end
    sendUpdate(call)
    return true
end)

lib.callback.register('shift_telefon:endCall', function(src, callId)
    local call = Calls[callId]
    if not call then return true end

    if call.ringing[src] then
        -- Avviser: det slutter a ringe hos meg. Ringer det ikke hos noen andre, er det over.
        local number = call.ringing[src]
        call.ringing[src] = nil
        Ringing[src] = nil
        call.numbers[src] = number
        logCall(src, call, 'tapt')
        call.numbers[src] = nil
        if not call.started and next(call.ringing) == nil then finish(call, 'avvist') else settle(call) end
        return true
    end

    if not call.members[src] then return false end
    if src == call.caller and not call.started then
        finish(call, 'avbrutt')
        return true
    end

    -- Legger pa: ut av samtalen. Er det bare en igjen, er samtalen over.
    stopSpeaker(call, src)
    voice(src, 0)
    logCall(src, call, src == call.caller and 'ut' or 'inn')
    call.members[src] = nil
    InCall[src] = nil
    TriggerClientEvent('shift_telefon:callEnded', src, { callId = call.id, reason = 'lagt_pa' })
    if count(call.members) < 2 and next(call.ringing) == nil then
        finish(call, 'lagt_pa')
    else
        sendUpdate(call)
    end
    return true
end)

lib.callback.register('shift_telefon:callControl', function(src, callId, key, value)
    local call = Calls[callId]
    if not call or not call.members[src] then return false end
    value = value == true

    if key == 'hold' then
        call.held[src] = value or nil
        voice(src, value and 0 or call.channel)
    elseif key == 'mute' then
        call.muted[src] = value or nil
        for member in pairs(call.members) do
            if member ~= src then TriggerClientEvent('shift_telefon:muteMember', member, src, value) end
        end
        for listener in pairs(Listeners) do
            if Listeners[listener] == call.id then TriggerClientEvent('shift_telefon:muteMember', listener, src, value) end
        end
    elseif key == 'speaker' then
        if value then call.speaker[src] = true else stopSpeaker(call, src) end
    else
        return false
    end
    return true
end)

lib.callback.register('shift_telefon:callAdd', function(src, callId, target)
    local call = Calls[callId]
    if not call or not call.members[src] or count(call.members) + count(call.ringing) >= Config.MaxCallMembers then return false end
    local list = resolve(target)
    local rang = false
    for _, t in ipairs(list) do
        if ring(call, t.source, t.number) then
            rang = true
            -- Hver som legges til har sin egen ringetid (ikke den forste sin).
            local who, since = t.source, os.time()
            call.ringSince = call.ringSince or {}
            call.ringSince[who] = since
            SetTimeout(Config.RingSeconds * 1000, function()
                if not Calls[call.id] or not call.ringing[who] or call.ringSince[who] ~= since then return end
                local number = call.ringing[who]
                Ringing[who] = nil
                call.ringing[who] = nil
                TriggerClientEvent('shift_telefon:callEnded', who, { callId = call.id, reason = 'tapt' })
                call.numbers[who] = number
                logCall(who, call, 'tapt')
                call.numbers[who] = nil
                Telefon.Notify(number, { app = 'telefon', title = 'Tapt anrop', body = 'Gruppesamtale' })
                settle(call)
            end)
        end
    end
    return rang
end)

---------------------------------------------------------------------------------------------------
-- Hoyttaler: spillere naer telefonen legges inn i samtalen. Lokken kjorer bare nar noen har hoyttaler pa.
---------------------------------------------------------------------------------------------------

CreateThread(function()
    while true do
        local any = false
        for _, call in pairs(Calls) do
            for owner in pairs(call.speaker) do
                any = true
                local ped = GetPlayerPed(owner)
                local origin = ped ~= 0 and GetEntityCoords(ped)
                if origin then
                    -- nye i naerheten
                    for _, id in ipairs(GetPlayers()) do
                        local p = tonumber(id)
                        if p ~= owner and not InCall[p] and not Ringing[p] and not Listeners[p] then
                            local otherPed = GetPlayerPed(p)
                            if otherPed ~= 0 and #(GetEntityCoords(otherPed) - origin) <= Config.SpeakerRadius then
                                Listeners[p] = call.id
                                call.listenerOwner[p] = owner
                                voice(p, call.channel)
                                sendMutes(call, p)
                            end
                        end
                    end
                    -- de som har gatt bort
                    for listener, ownerOf in pairs(call.listenerOwner) do
                        if ownerOf == owner then
                            local lp = GetPlayerPed(listener)
                            if lp == 0 or #(GetEntityCoords(lp) - origin) > Config.SpeakerRadius + 1.0 then
                                Listeners[listener] = nil
                                call.listenerOwner[listener] = nil
                                voice(listener, 0)
                            end
                        end
                    end
                end
            end
        end
        Wait(any and 1000 or 3000)
    end
end)

AddEventHandler('playerDropped', function()
    local src = source
    local id = InCall[src] or Ringing[src]
    local call = id and Calls[id]
    if call then
        if call.ringing[src] then
            call.ringing[src] = nil
            if not call.started and next(call.ringing) == nil then finish(call, 'avvist') end
        elseif call.members[src] then
            call.members[src] = nil
            stopSpeaker(call, src)
            if src == call.caller and not call.started then finish(call, 'avbrutt')
            elseif count(call.members) < 2 and next(call.ringing) == nil then finish(call, 'lagt_pa')
            else sendUpdate(call) end
        end
    end
    InCall[src], Ringing[src] = nil, nil
    dialed[src] = nil
    Voicemail[src] = nil
    dropListener(src)
end)

---------------------------------------------------------------------------------------------------
-- Anropslogg og talepost
---------------------------------------------------------------------------------------------------

lib.callback.register('shift_telefon:getCalls', function(src)
    local active = Telefon.Require(src)
    if not active or not active.unlocked then return false end
    local rows = MySQL.query.await([[
        SELECT id, other, kind, duration, hidden, is_group, UNIX_TIMESTAMP(created_at) AS ts
        FROM telefon_calls WHERE owner = ? ORDER BY id DESC LIMIT 60
    ]], { active.number }) or {}
    for _, row in ipairs(rows) do
        local names, numbers = {}, {}
        for number in row.other:gmatch('[^,]+') do
            numbers[#numbers + 1] = number
            local job = number:match('^job:(.+)$')
            local jobData = job and exports.qbx_core:GetJob(job)
            local em = Config.EmergencyNumbers and Config.EmergencyNumbers[number]
            names[#names + 1] = em and em.label or jobData and jobData.label or Telefon.ContactName(active.number, number) or number
        end
        row.name = (row.hidden == 1 and row.kind ~= 'ut') and 'Skjult nummer' or table.concat(names, ', ')
        row.numbers = (row.hidden == 1 and row.kind ~= 'ut') and {} or numbers
        row.group = row.is_group == 1 or row.is_group == true
    end
    return rows
end)

lib.callback.register('shift_telefon:getVoicemail', function(src)
    local active = Telefon.Require(src)
    if not active or not active.unlocked then return false end
    local rows = MySQL.query.await('SELECT id, from_number, duration, audio, levels, hidden, is_new, UNIX_TIMESTAMP(created_at) AS ts FROM telefon_voicemail WHERE owner = ? ORDER BY id DESC LIMIT 30', { active.number }) or {}
    for _, row in ipairs(rows) do
        local hidden = row.hidden == 1 or row.hidden == true
        row.name = hidden and 'Skjult nummer' or Telefon.ContactName(active.number, row.from_number) or row.from_number
        if hidden then row.from_number = '' end
        local ok, levels = pcall(json.decode, row.levels or '')
        row.levels = ok and type(levels) == 'table' and levels or nil
    end
    return rows
end)

--- Lagrer en talepostbeskjed etter et ubesvart eller avvist anrop. Lydfila er lastet opp til Fivemanage
--- fra telefonen (samme engangsadresse som bilder). data = { url, duration, levels = { 0-1, ... } }
lib.callback.register('shift_telefon:saveVoicemail', function(src, data)
    local active = Telefon.Require(src)
    local vm = Voicemail[src]
    if not active or not vm or os.time() > vm.untilTs or type(data) ~= 'table' or not Telefon.IsPhotoUrl(data.url) then return false end
    Voicemail[src] = nil
    if Telefon.IsBlocked(vm.to, vm.from) then return true end   -- blokkert: later som den er sendt
    local duration = math.max(1, math.min(60, math.floor(tonumber(data.duration) or 0)))
    local levels = {}
    if type(data.levels) == 'table' then
        for i = 1, math.min(#data.levels, 40) do levels[i] = math.floor(math.max(0, math.min(1, tonumber(data.levels[i]) or 0)) * 100) / 100 end
    end
    MySQL.insert.await('INSERT INTO telefon_voicemail (owner, from_number, duration, audio, levels, hidden) VALUES (?, ?, ?, ?, ?, ?)',
        { vm.to, vm.from, duration, data.url, json.encode(levels), vm.hidden and 1 or 0 })
    local name = vm.hidden and 'Skjult nummer' or (Telefon.ContactName(vm.to, vm.from) or vm.from)
    Telefon.Notify(vm.to, { app = 'telefon', title = 'Talepost', body = ('Ny beskjed fra %s'):format(name) })
    return true
end)

lib.callback.register('shift_telefon:voicemailAction', function(src, id, action)
    local active = Telefon.Require(src)
    if not active or not active.unlocked or type(id) ~= 'number' then return false end
    if action == 'heard' then
        MySQL.update('UPDATE telefon_voicemail SET is_new = 0 WHERE id = ? AND owner = ?', { id, active.number })
    elseif action == 'delete' then
        MySQL.update('DELETE FROM telefon_voicemail WHERE id = ? AND owner = ?', { id, active.number })
    end
    return true
end)

exports('IsInCall', function(src) return InCall[src] ~= nil end)
