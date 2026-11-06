local insideJammer = false

function IsJammerAllowed(id, channel)
    for i=1, #Radio.jammer do
        local entity = Radio.jammer[i]
        if entity.id == id then
            return lib.table.contains(entity.allowedChannels, channel)
        end
    end
end

function Radio:Notify(msg, duration)
    self:SendSvelteMessage("notify", {msg = msg, duration = duration or 5000})
end

function Radio:connectSound()
    if self.userData[self.identifier]?.enableClicks == false then return end
    PlaySoundFrontend(-1, 'Retune_High', 'MP_RADIO_SFX', true)
end

function Radio:closeEvent()
    if self.userData[self.identifier]?.enableClicks == false then return end
    PlaySoundFrontend(-1, 'Off_High', 'MP_RADIO_SFX', true)
end

function Radio:SplitStr(inputstr, sep)
    if sep == nil then
        sep = "%s"
    end
    local t = {}
    for str in string.gmatch(inputstr, "([^" .. sep .. "]+)") do
        t[#t+1] = str
    end
    return t
end

function Radio:getCrossroads()
    local player = cache.ped
    local pos = GetEntityCoords(player)
    local street1, street2 = GetStreetNameAtCoord(pos.x, pos.y, pos.z)
    if street2 == 0 then
        return GetStreetNameFromHashKey(street1)
    else
        return GetStreetNameFromHashKey(street2)
    end
end

function Radio:SetDefaultData(cid)
    self.userData[cid] = {
        favourite = {},
        name = nil,
        overlaySizeMultiplier = 50,
        radioSizeMultiplier = 50,
        allowMovement = true,
        enableClicks = true,
        playerlist = {
            show = false,
            coords = {
                x = 15.0,
                y = 40.0
            }
        },
        radio = {
            coords = {
                x = 10,
                y = 15,
            },
        }
    }
    SetResourceKvp('radioSettings2', json.encode(self.userData))
end

function Radio:Init(data)
    local player = data or QBX.PlayerData
    local identifier = player and (player.citizenid or player.cid)
    if not identifier or not player.job or not player.gang or not player.charinfo then return false end
    self.identifier = identifier
    if not self.userData[identifier] and player.cid and self.userData[player.cid] then
        self.userData[identifier] = table.clone(self.userData[player.cid])
    end
    self.PlayerJob = player.job.name
    self.PlayerDuty = player.job.onduty
    self.PlayerGang = player.gang.name
    if not self.userData[self.identifier] then self:SetDefaultData(self.identifier) end
    self.userData[self.identifier].name = self.userData[self.identifier].name or player.charinfo.firstname .. " " .. player.charinfo.lastname
    local rec = {}
    for k, v in pairs(Shared.RestrictedChannels) do
        if v.type == 'job' and lib.table.contains(v.name, self.PlayerJob) then
            rec[#rec+1] = k
        elseif v.type == 'gang' and lib.table.contains(v.name, self.PlayerGang) then
            rec[#rec+1] = k
        end
    end
    self.favourite = rec
    for _, val in ipairs(self.userData[self.identifier].favourite) do
        if not lib.table.contains(self.favourite, val) then
            self.favourite[#self.favourite+1] = val
        end
    end

    if self.userData[self.identifier].enableClicks == nil then
        self.userData[self.identifier].enableClicks = true
        SetResourceKvp('radioSettings2', json.encode(self.userData))
    end
    exports['pma-voice']:setVoiceProperty('micClicks', self.userData[self.identifier].enableClicks)

    self:doRadioCheck()
    return true
end

-- Puts push-to-talk on this channel. The item must already be tuned to it on the server.
function Radio:transmit(channel)
    self.RadioChannel = channel
    if not self.onRadio then
        self.onRadio = true
        exports["pma-voice"]:setVoiceProperty("radioEnabled", true)
    end
    exports["pma-voice"]:setRadioChannel(channel)
    self:connectSound()
end

function Radio:connecttoradio(channel)
    if not self.userData[self.identifier] and not self:Init() then
        return self:Notify('Spillerdata lastes inn. Prøv radioen igjen om et øyeblikk.')
    end
    if not self.activeRadioId then
        local _, id = lib.callback.await('shift_radio:server:getradiodata', false)
        self.activeRadioId = id
    end
    if not self.activeRadioId or not lib.callback.await('shift_radio:server:tuneItem', false, self.activeRadioId, channel) then
        return self:Notify('Kunne ikke stille inn denne radioen på kanalen.')
    end
    self:transmit(channel)
    if not lib.table.contains(Radio.recomended, channel) then
        Radio.recomended[#Radio.recomended+1] = channel
    end
    if self.insideJammer then
        Radio.signalJammed = false
        Radio:SendSvelteMessage("insideJammer", false)
    end
end

function Radio:doRadioCheck(_)
    self.batteryData = {}
    self.hasRadio = false
    local hasActiveRadio = not self.activeRadioId
    local playerItems = exports.ox_inventory:Search('slots', Shared.RadioItem) or {}
    for _, v in pairs(playerItems) do
        if lib.table.contains(Shared.RadioItem, v.name) then
            self.hasRadio = true
            if v.metadata and v.metadata.radioId == self.activeRadioId then hasActiveRadio = true end
            if v.metadata?.radioId or v.info?.radioId then
                self.batteryData[#self.batteryData+1] = v['metadata'].radioId
            end
        end
    end
    if (not self.hasRadio or not hasActiveRadio) and self.onRadio then
        Radio:leaveradio()
    end
    if not hasActiveRadio and self.usingRadio then TriggerEvent('shift_radio:client:remove') end
end

-- Applies the radio item's channels as the server saved them (see RadioItems.state).
function Radio:applyItemState(state)
    if type(state) ~= 'table' then return end
    self.rx = state.rx or {}
    if state.volume and state.volume ~= self.Volume then
        self.Volume = state.volume
        exports['pma-voice']:setRadioVolume(self.Volume)
    end
    local tx = tonumber(state.tx) or 0
    if tx ~= self.RadioChannel then
        if tx > 0 then self:transmit(tx) else self:leaveradio() return end
    end
    self:update()
end

function Radio:leaveradio()
    self:closeEvent()
    self.RadioChannel = 0
    self.onRadio = false
    exports["pma-voice"]:setRadioChannel(0)
    exports["pma-voice"]:setVoiceProperty("radioEnabled", false)
    self:update()
end

-- The radio screen's list of this item's channels, transmit channel first.
function Radio:channelList(tx, volume, rx)
    local list = {}
    if (tx or 0) > 0 then list[1] = { channel = tx, tx = true, volume = volume } end
    for _, entry in ipairs(rx or {}) do
        list[#list+1] = { channel = entry.channel, tx = false, volume = entry.volume }
    end
    return list
end

function Radio:update()
    local battery, radioId, savedChannel, savedVolume, rx = lib.callback.await('shift_radio:server:getradiodata', false)
    self.rx = rx or {}
    self:SendSvelteMessage("updateRadio", {
        radioId = radioId,
        onRadio = (savedChannel or 0) > 0,
        channel = savedChannel or 0,
        channels = self:channelList(savedChannel, savedVolume or Radio.Volume, rx),
        maxChannels = Shared.MaxChannels,
        volume = Radio.Volume,
        favourite = Radio.favourite,
        recomended = Radio.recomended,
        userData = Radio.userData[self.identifier],
        time = self:CalculateTimeToDisplay(),
        street = self:getCrossroads(),
        locale = self.locale,
        channelName = Shared.RadioNames,
        insideJammerZone = self.signalJammed,
        battery = battery,
        overlay = Shared.Overlay
    })
end

function Radio:toggleRadioAnimation(pState)
    lib.requestAnimDict('cellphone@')
	if pState then
		TriggerEvent("attachItemRadio", "radio01")
		TaskPlayAnim(cache.ped, "cellphone@", "cellphone_text_read_base", 2.0, 3.0, -1, 49, 0, false, false, false)
		self.radioProp = CreateObject(`prop_cs_hand_radio`, 1.0, 1.0, 1.0, true, true, false)
		AttachEntityToEntity(self.radioProp, cache.ped, GetPedBoneIndex(cache.ped, 57005), 0.14, 0.01, -0.02, 110.0, 120.0, -15.0, true, false, false, false, 2, true)
	else
		StopAnimTask(cache.ped, "cellphone@", "cellphone_text_read_base", 1.0)
		ClearPedTasks(cache.ped)
		if self.radioProp ~= 0 then
			DeleteObject(self.radioProp)
			self.radioProp = 0
		end
	end
end

function Radio:CalculateTimeToDisplay()
	local hour = GetClockHours()
    local minute = GetClockMinutes()
    local second = GetClockSeconds()

    local obj = ""

	if minute <= 9 then
		minute = "0" .. minute
    end

    obj = hour..":"..minute

    return obj, (60 - second)
end

function Radio:RemoveJammerZone()
    for i=1, #self.jammer do
        self.jammer[i].zone:remove()
        self.jammer[i].zoneJammer:remove()
    end
end

function Radio:OpenJammerConfig(id)
    for i=1, #Radio.jammer do
        if Radio.jammer[i].id == id then
            local isDamaged = GetEntityHealth(Radio.jammer[i].entity) <= 0
            lib.registerContext({
                id = 'jammer_menu',
                title = 'Jammer Configuration',
                onExit = function ()
                    if insideJammer then lib.showTextUI('[E] Configure Jammer') end
                end,
                options = {
                    {
                        title = 'Toggle Jammer Switch',
                        description = 'Turn On/Off this jammer, Current State: '..(Radio.jammer[i].enable and 'Enabled' or 'Disabled'),
                        disabled = isDamaged,
                        icon = 'fa-toggle-on',
                        onSelect = function ()
                            TriggerServerEvent('shift_radio:server:togglejammer', Radio.jammer[i].id)
                            lib.showTextUI('[E] Configure Jammer')
                        end
                    },
                    {
                        title = 'Remove Jammer',
                        description = 'Remove this jammer',
                        icon = 'fa-trash',
                        disabled = not Radio.jammer[i].canRemove,
                        onSelect = function ()
                            TriggerServerEvent('shift_radio:server:removejammer', Radio.jammer[i].id, isDamaged)
                        end
                    },
                    {
                        title = 'Change Jammer Range',
                        description = 'Change the range of this jammer',
                        icon = 'fa-ruler',
                        disabled = isDamaged,
                        onSelect = function ()
                            local input = lib.inputDialog('Jammer Configuration', {
                                {
                                    type = 'slider',
                                    label = 'Change Jammer Range',
                                    description = 'Change the range of this jammer',
                                    icon = 'fa-ruler',
                                    min = Shared.Jammer.range.min,
                                    max = Shared.Jammer.range.max,
                                    step = Shared.Jammer.range.step,
                                    default = Radio.jammer[i].range,
                                },
                            })
                            if not input then return end
                            TriggerServerEvent('shift_radio:server:changeJammerRange', Radio.jammer[i].id, input[1])
                            lib.showTextUI('[E] Configure Jammer')
                        end
                    },
                    {
                        title = 'Allowed Channel',
                        description = 'Configure Allowed Channel for this jammer',
                        icon = 'fa-circle-check',
                        disabled = isDamaged,
                        onSelect = function ()
                            local allowedChannels = {
                                id = 'jammer_allowed_channel',
                                title = 'Allowed Channel',
                                menu = 'jammer_menu',
                                options = {}
                            }
                            for j=1, #Radio.jammer[i].allowedChannels do
                                allowedChannels.options[#allowedChannels.options+1] = {
                                    title = 'Channel '..Radio.jammer[i].allowedChannels[j],
                                    description = 'Remove this channel from allowed channel',
                                    icon = 'fa-trash',
                                    onSelect = function ()
                                        table.remove(Radio.jammer[i].allowedChannels, j)
                                        TriggerServerEvent('shift_radio:server:removeallowedchannel', Radio.jammer[i].id, Radio.jammer[i].allowedChannels)
                                        lib.showTextUI('[E] Configure Jammer')
                                    end
                                }
                            end
                            allowedChannels.options[#allowedChannels.options+1] = {
                                title = 'Add Channel',
                                description = 'Add more channel to allowed channel',
                                icon = 'fa-circle-plus',
                                onSelect = function ()
                                    local input = lib.inputDialog('Add Channel', {
                                        {type = 'number', label = 'Channel Frequency', description = 'Provide Channel Frequency', icon = 'fa-wifi', precision = 2},
                                    })
                                    if not input then return end
                                    table.insert(Radio.jammer[i].allowedChannels, input[1])
                                    TriggerServerEvent('shift_radio:server:addallowedchannel', Radio.jammer[i].id, Radio.jammer[i].allowedChannels)
                                    lib.showTextUI('[E] Configure Jammer')
                                end
                            }
                            lib.registerContext(allowedChannels)
                            lib.showContext('jammer_allowed_channel')
                        end
                    }
                }
            })
            lib.showContext('jammer_menu')
            break
        end
    end
end

function Radio:UpdateJammerZone(id, allowedChannels)
    if not self.insideJammer then return end
    local containChannel = lib.table.contains(allowedChannels, self.RadioChannel)
    self.insideJammerZone = id
    if not containChannel then
        self.signalJammed = true
        self:SendSvelteMessage("insideJammer", true)
        exports["pma-voice"]:setRadioChannel(0)
    else
        self.signalJammed = false
        self:SendSvelteMessage("insideJammer", false)
        exports["pma-voice"]:setRadioChannel(self.RadioChannel)
    end
end

function Radio:UpdateJammerRemove(id)
    if self.insideJammerZone == id then
        self.insideJammer = false
        if IsJammerAllowed(id, self.RadioChannel) then return end
        self.insideJammerZone = 0
        self.signalJammed = false
        self:SendSvelteMessage("insideJammer", false)
        exports["pma-voice"]:setRadioChannel(self.RadioChannel)
    end
end

function UpdateTime()
    CreateThread(function()
        while Radio.usingRadio do
            local currentTime, nextUpdate = Radio:CalculateTimeToDisplay()
            Radio:SendSvelteMessage("UpdateTime", currentTime)
            Wait(nextUpdate*1000)
        end
    end)
end

function DisableControls()
    CreateThread(function()
        while Radio.usingRadio do
            DisableControlAction(0, 1, true)
            DisableControlAction(0, 2, true)
            DisableControlAction(0, 106, true)
            DisableControlAction(0, 199, true)
            DisableControlAction(0, 200, true)
            DisablePlayerFiring(cache.playerId, true)
            Wait(0)
        end
    end)
end

function OnInsideJammerZone(data)
    CreateThread(function()
        while Radio.insideJammer do
            local isDamaged = GetEntityHealth(data.entity) <= 0
            if isDamaged then
                for i=1, #Radio.jammer do
                    local entity = Radio.jammer[i]
                    if entity.id == data.jammerid then
                        Radio:UpdateJammerRemove(data.jammerid)
                        entity.zone:remove()
                    end
                end
            end
            Wait(5000)
        end
    end)
end

function OnEnterJammerZone(self)
    if GetEntityHealth(self.entity) <= 0 then return end
    Radio.insideJammer = true
    Radio.insideJammerZone = self.jammerid
    OnInsideJammerZone(self)
    if IsJammerAllowed(self.jammerid, Radio.RadioChannel) then return end
    Radio.signalJammed = true
    Radio:SendSvelteMessage("insideJammer", true)
    exports["pma-voice"]:setRadioChannel(0)
end

function OnExitJammerZone(self)
    Radio.insideJammer = false
    Radio.insideJammerZone = 0
    if IsJammerAllowed(self.jammerid, Radio.RadioChannel) then return end
    Radio.signalJammed = false
    Radio:SendSvelteMessage("insideJammer", false)
    exports["pma-voice"]:setRadioChannel(Radio.RadioChannel)
end

function OnEnterJammer(self)
    if not Shared.Jammer.permission or not (lib.table.contains(Shared.Jammer.permission, Radio.PlayerJob) or lib.table.contains(Shared.Jammer.permission, Radio.PlayerGang)) then
        return
    end
    lib.showTextUI('[E] Configure Jammer')
    insideJammer = true
    CreateThread(function()
        while insideJammer do
            if IsControlJustPressed(0, 38) then
                Radio:OpenJammerConfig(self.jammerid)
                lib.hideTextUI()
            end
            Wait(5)
        end
    end)
end

function OnExitJammer()
    lib.hideTextUI()
    insideJammer = false
end

function JoinRadio(channel)
    if Radio.insideJammer and not IsJammerAllowed(Radio.insideJammerZone, channel) then
        return Radio:Notify(locale('jammer_notify_description', channel), 10000)
    end
    if not channel or channel > Shared.MaxFrequency or channel < 1 then
        return Radio:Notify(locale('invalid_notify_description', channel))
    end
    if channel == Radio.RadioChannel then
        return Radio:Notify(locale('already_notify_description', channel), 10000)
    end
    local connectChannel = math.floor(channel)
    if Shared.RestrictedChannels[connectChannel] then
        local type = Shared.RestrictedChannels[connectChannel].type
        local name = Shared.RestrictedChannels[connectChannel].name
        if type == 'job' and lib.table.contains(name, Radio.PlayerJob) and Radio.PlayerDuty then
            Radio:connecttoradio(channel)
            Radio:update()
        elseif type == 'gang' and lib.table.contains(name, Radio.PlayerGang) then
            Radio:connecttoradio(channel)
            Radio:update()
        else
            Radio:Notify(locale('restricted_notify_description', channel), 10000)
        end
    else
        Radio:connecttoradio(channel)
        Radio:update()
    end
end

exports('JoinRadio', JoinRadio)

local function LeaveRadio()
    Radio:leaveradio()
end

exports('LeaveRadio', LeaveRadio)

lib.addKeybind({
    name = '+channel',
    description = 'Press to switch to next radio channel',
    defaultKey = 'PERIOD',
    onPressed = function()
        if not Radio.onRadio then return end
        local currentChannel = Radio.RadioChannel
        JoinRadio(currentChannel + 1)
    end
})

lib.addKeybind({
    name = '-channel',
    description = 'Press to switch to previous radio channel',
    defaultKey = 'COMMA',
    onPressed = function()
        if not Radio.onRadio then return end
        local currentChannel = Radio.RadioChannel
        JoinRadio(currentChannel - 1)
    end
})

local VolumeStep = 5
local volumeSyncPending = false

-- Keybind taps must not write item metadata on every press: batch them like the NUI slider does.
local function commitVolume()
    volumeSyncPending = false
    if Radio.activeRadioId then
        TriggerServerEvent('shift_radio:server:itemVolume', Radio.activeRadioId, Radio.Volume)
    end
end

local function ChangeVolume(step)
    if not Radio.hasRadio then return end
    local volume = RadioSpeakerRules.volume((Radio.Volume or 0) + step)
    Radio.Volume = volume
    exports['pma-voice']:setRadioVolume(volume)
    Radio:SendSvelteMessage('updateRadio', { volume = volume })
    if not volumeSyncPending then
        volumeSyncPending = true
        SetTimeout(250, commitVolume)
    end
    lib.notify({
        id = 'shift_radio_volume',
        title = 'Radio',
        description = volume == 0 and 'Volum: av' or ('Volum: %d%%'):format(volume),
        icon = volume == 0 and 'volume-xmark' or (step > 0 and 'volume-high' or 'volume-low'),
        duration = 2000
    })
end

exports('ChangeRadioVolume', ChangeVolume)

lib.addKeybind({
    name = 'radio_volume_up',
    description = 'Øk radiovolumet',
    defaultKey = 'PAGEUP',
    onPressed = function()
        ChangeVolume(VolumeStep)
    end
})

lib.addKeybind({
    name = 'radio_volume_down',
    description = 'Senk radiovolumet',
    defaultKey = 'PAGEDOWN',
    onPressed = function()
        ChangeVolume(-VolumeStep)
    end
})

if Shared.Battery.state then
    CreateThread(function()
        while true do
            TriggerServerEvent('shift_radio:server:consumeBattery', Radio.batteryData)
            Wait(Shared.Battery.depletionTime * 60000)
        end
    end)
end
