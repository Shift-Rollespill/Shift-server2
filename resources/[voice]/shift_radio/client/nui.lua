-- The NUI page is not guaranteed to have run its script when the first message is
-- sent -- at join the frame is built behind the loading screen. SendNUIMessage has
-- no delivery guarantee, so anything sent too early is simply lost and the radio
-- stays hidden until the resource (and with it the page) is restarted. Hold the
-- messages until the page reports itself ready instead.
local uiReady, flushScheduled = false, false
local pending, lastVisible = {}, nil
local warnedDeps, warnedReady = false, false

local function flush()
    local queued = pending
    pending = {}
    for i = 1, #queued do
        SendNUIMessage(queued[i])
    end
end

function Radio:SendSvelteMessage(name, data)
    if not Shared.Ready then
        if not warnedDeps then
            warnedDeps = true
            warn('shift_radio: grensesnittet er av fordi avhengighetssjekken feilet ved oppstart.')
        end
        return
    end

    if name == 'setRadioVisible' then lastVisible = data end

    if uiReady then
        return SendNUIMessage({ action = name, data = data })
    end

    pending[#pending + 1] = { action = name, data = data }
    if #pending > 20 then table.remove(pending, 1) end

    if not flushScheduled then
        flushScheduled = true
        -- Never hold the radio shut: fall back to sending blind after 3 seconds.
        SetTimeout(3000, function()
            if uiReady then return end
            uiReady = true
            if not warnedReady then
                warnedReady = true
                warn('shift_radio: NUI-siden meldte seg aldri klar, sender meldingene likevel.')
            end
            flush()
        end)
    end
end

RegisterNUICallback('ready', function(_, cb)
    uiReady = true
    -- A page that loaded late, or reloaded, still needs the open radio's state.
    if Radio.usingRadio and lastVisible then
        SendNUIMessage({ action = 'setRadioVisible', data = lastVisible })
    end
    flush()
    cb('ok')
end)

RegisterNUICallback('join', function(data, cb)
    local rchannel = tonumber(data)
    JoinRadio(rchannel)
    cb("ok")
end)

local failReasons = {
    restricted = 'Du har ikke tilgang til kanal %s.',
    already = 'Radioen står allerede på kanal %s.',
    full = 'Radioen kan bare stå på %d kanaler samtidig.',
    battery = 'Tomt batteri.',
    invalid = 'Ugyldig kanal.',
}

local function saveSettings()
    SetResourceKvp('radioSettings2', json.encode(Radio.userData))
end

local function settings()
    return Radio.identifier and Radio.userData[Radio.identifier]
end

-- Runs one of the item channel callbacks in server/radio_items.lua and applies the
-- result. The server owns the item; the client only follows what it saved.
local function channelAction(name, value)
    if not settings() and not Radio:Init() then
        Radio:Notify('Spillerdata lastes inn. Prøv radioen igjen om et øyeblikk.')
        return false
    end
    if not Radio.activeRadioId then
        local _, id = lib.callback.await('shift_radio:server:getradiodata', false)
        Radio.activeRadioId = id
    end
    if not Radio.activeRadioId then return false end
    local ok, result = lib.callback.await('shift_radio:server:' .. name, false, Radio.activeRadioId, value)
    if not ok then
        local reason = failReasons[result] or failReasons.invalid
        Radio:Notify(reason:format(result == 'full' and Shared.MaxChannels or tostring(value)))
        return false
    end
    Radio:applyItemState(result)
    return true
end

RegisterNUICallback('addChannel', function(data, cb)
    local channel = tonumber(data)
    if not channel or channel < 1 or channel > Shared.MaxFrequency then
        Radio:Notify(failReasons.invalid)
        return cb(false)
    end
    if Radio.insideJammer and not IsJammerAllowed(Radio.insideJammerZone, channel) then
        Radio:Notify(locale('jammer_notify_description', channel), 10000)
        return cb(false)
    end
    cb(channelAction('addChannel', channel))
end)

RegisterNUICallback('removeChannel', function(data, cb)
    local channel = tonumber(data)
    if not channel then return cb(false) end
    cb(channelAction('removeChannel', channel))
end)

RegisterNUICallback('setTx', function(data, cb)
    local channel = tonumber(data)
    if not channel then return cb(false) end
    cb(channelAction('setTx', channel))
end)

RegisterNUICallback('channelVolume', function(data, cb)
    local channel = type(data) == 'table' and tonumber(data.channel)
    if not channel then return cb(false) end
    local volume = RadioSpeakerRules.volume(data.volume)
    if channel == Radio.RadioChannel then
        exports['pma-voice']:setRadioVolume(volume)
        Radio.Volume = volume
        if Radio.activeRadioId then TriggerServerEvent('shift_radio:server:itemVolume', Radio.activeRadioId, volume) end
    elseif Radio.activeRadioId then
        for _, entry in ipairs(Radio.rx or {}) do
            if entry.channel == channel then entry.volume = volume end
        end
        TriggerServerEvent('shift_radio:server:channelVolume', Radio.activeRadioId, channel, volume)
    end
    cb(true)
end)

-- "Kun de som snakker" per channel, remembered per character.
RegisterNUICallback('setFilter', function(data, cb)
    local own = settings()
    local channel = type(data) == 'table' and tonumber(data.channel)
    if own and channel then
        own.filters = own.filters or {}
        own.filters[('%.2f'):format(channel)] = data.only == true or nil
        saveSettings()
    end
    cb(true)
end)

RegisterNUICallback('overlaySettings', function(data, cb)
    local own = settings()
    if own and type(data) == 'table' then
        -- x/y are shares of the screen (0-1) measured from the chosen side; nil = default spot.
        local x, y = tonumber(data.x), tonumber(data.y)
        local placed = x and y and x == x and y == y
        own.overlay = {
            show = data.show ~= false,
            side = data.side == 'right' and 'right' or 'left',
            x = placed and math.max(0, math.min(1, x)) or nil,
            y = placed and math.max(0, math.min(1, y)) or nil,
        }
        saveSettings()
    end
    cb(true)
end)

-- The old single-channel "disconnect" leaves the transmit channel.
RegisterNUICallback('leave', function(_, cb)
    if Radio.RadioChannel ~= 0 then
        channelAction('removeChannel', Radio.RadioChannel)
    else
        Radio:update()
    end
    cb("ok")
end)

RegisterNUICallback('toggleMute', function(volume, cb)
    volume = tonumber(volume)
    Radio:Notify(locale(volume == 0 and 'toggle_defean' or 'toggle_undeafen'))
	exports["pma-voice"]:setRadioVolume(volume)
    Radio.Volume = volume
    cb('ok')
end)

RegisterNUICallback("volumeChange", function(data, cb)
    data = RadioSpeakerRules.volume(data)
	exports["pma-voice"]:setRadioVolume(data)
    Radio.Volume = data
    if Radio.activeRadioId then TriggerServerEvent('shift_radio:server:itemVolume', Radio.activeRadioId, data) end
    cb('ok')
end)

RegisterNUICallback("hideUI", function(_, cb)
    TriggerEvent('shift_radio:client:remove')
    cb('ok')
end)

RegisterNUICallback('addFav', function(data, cb)
    data = tonumber(data)
    if Radio.RadioChannel == data then
        Radio.favourite[#Radio.favourite+1] = data
        Radio.userData[Radio.identifier].favourite[#Radio.userData[Radio.identifier].favourite+1] = data
        SetResourceKvp('radioSettings2', json.encode(Radio.userData))
    end
    cb("ok")
end)

RegisterNUICallback('removeFav', function(data, cb)
    data = tonumber(data)
    if Radio.RadioChannel == data then
        for index, val in ipairs(Radio.favourite) do
            if val == data then
                table.remove(Radio.favourite, index)
            end
        end
        for index, val in ipairs(Radio.userData[Radio.identifier].favourite) do
            if val == data then
                table.remove(Radio.userData[Radio.identifier].favourite, index)
            end
        end
        SetResourceKvp('radioSettings2', json.encode(Radio.userData))
    end
    cb("ok")
end)

RegisterNUICallback('showPlayerList', function(data, cb)
    Radio.userData[Radio.identifier].playerlist.show = data
    SetResourceKvp('radioSettings2', json.encode(Radio.userData))
    cb("ok")
end)

RegisterNUICallback('updatePlayerListPosition', function(data, cb)
    Radio.userData[Radio.identifier].playerlist.coords = {
        x = data.x,
        y = data.y
    }
    SetResourceKvp('radioSettings2', json.encode(Radio.userData))
    cb("ok")
end)

RegisterNUICallback('updateRadioPosition', function(data, cb)
    Radio.userData[Radio.identifier].radio.coords = data
    SetResourceKvp('radioSettings2', json.encode(Radio.userData))
    cb("ok")
end)

RegisterNUICallback('allowMovement', function(data, cb)
    Radio.userData[Radio.identifier].allowMovement = data
    SetResourceKvp('radioSettings2', json.encode(Radio.userData))
    if data then
        SetNuiFocusKeepInput(true)
        DisableControls()
    else
        SetNuiFocusKeepInput(false)
    end
    cb("ok")
end)

RegisterNUICallback('enableClicks', function(data, cb)
    Radio.userData[Radio.identifier].enableClicks = data
    SetResourceKvp('radioSettings2', json.encode(Radio.userData))
    exports['pma-voice']:setVoiceProperty('micClicks', data)
    cb("ok")
end)

RegisterNUICallback('updateRadioSize', function(data, cb)
    Radio.userData[Radio.identifier].radioSizeMultiplier = data.radio
    Radio.userData[Radio.identifier].overlaySizeMultiplier = data.overlay
    SetResourceKvp('radioSettings2', json.encode(Radio.userData))
    cb("ok")
end)

RegisterNUICallback('saveData', function(data, cb)
    local player = QBX.PlayerData
    local identifier = player.citizenid or player.cid
    if not identifier then return Radio:Notify(locale('unsuccess_name', channel)) end
    Radio.userData[Radio.identifier].name = data.name
    Radio:update()
    SetResourceKvp('radioSettings2', json.encode(Radio.userData))
    cb("ok")
end)

RegisterNUICallback('getMutedList', function(_, cb)
    cb(exports['pma-voice']:getMutedPlayers())
end)

RegisterNUICallback('togglemutePlayer', function(data, cb)
    if data == cache.serverId then
        Radio:Notify(locale('failed_mute'))
        return cb(nil)
    end
    exports['pma-voice']:toggleMutePlayer(data)
    Wait(100)
    print(json.encode(exports['pma-voice']:getMutedPlayers()))
    cb(exports['pma-voice']:getMutedPlayers())
end)
