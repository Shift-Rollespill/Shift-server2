RadioItems = { active = {} }
local sequence = GetResourceKvpInt('radioItemSequence') or 0
local function isRadio(item)
    return item and lib.table.contains(Shared.RadioItem, item.name)
end
RadioItems.isRadio = isRadio
local function newId()
    sequence = sequence + 1
    SetResourceKvpInt('radioItemSequence', sequence)
    return ('SHIFT-%s-%s'):format(os.time(), sequence)
end
function RadioItems.ensure(inventory, item, seen)
    if not isRadio(item) or item.count ~= 1 then return nil end
    local metadata = table.clone(item.metadata or {})
    local location = tostring(inventory)..':'..item.slot
    local changed = false
    if type(metadata.radioId) ~= 'string' or metadata.radioId == 'PERSONAL' or (seen and seen[metadata.radioId] and seen[metadata.radioId] ~= location) then
        metadata.radioId = newId()
        changed = true
    end
    if not metadata.container then
        metadata.container = 'radio-'..metadata.radioId
        metadata.size = {1, 25}
        changed = true
    end
    if changed then exports.ox_inventory:SetMetadata(inventory, item.slot, metadata) end
    if seen then seen[metadata.radioId] = location end
    return metadata
end
function RadioItems.hasEarpiece(inventory, item)
    local pocket = exports.ox_inventory:GetContainerFromSlot(inventory, item.slot)
    for _, accessory in pairs(pocket and pocket.items or {}) do
        if accessory.name == 'radio_earpiece' and accessory.count > 0 then return true end
    end
    return false
end
lib.callback.register('shift_radio:server:accessories', function(source, slot)
    if type(slot) ~= 'number' or slot < 1 or slot % 1 ~= 0 then return false end
    local item = exports.ox_inventory:GetSlot(source, slot)
    if not RadioItems.ensure(source, item) then return false end
    return item.slot
end)
function RadioItems.find(source, id)
    for _, item in pairs(exports.ox_inventory:GetInventoryItems(source) or {}) do
        if isRadio(item) and item.count == 1 and item.metadata and item.metadata.radioId == id then return item end
    end
end
function RadioItems.select(source, slot)
    local item
    if type(slot) == 'table' then slot = slot.slot end
    if type(slot) == 'number' then item = exports.ox_inventory:GetSlot(source, slot) end
    if not item and not slot and RadioItems.active[source] then
        item = RadioItems.find(source, RadioItems.active[source])
        if not item then return nil end
    end
    if not item and not slot then
        for _, candidate in pairs(exports.ox_inventory:GetInventoryItems(source) or {}) do
            if isRadio(candidate) and candidate.count == 1 then item = candidate; break end
        end
    end
    local metadata = RadioItems.ensure(source, item)
    if not metadata then return nil end
    RadioItems.active[source] = metadata.radioId
    return item, metadata
end
function RadioItems.allowed(source, channel)
    if channel == 0 then return true end
    local restriction = Shared.RestrictedChannels[math.floor(channel)]
    if not restriction then return true end
    local player = exports.qbx_core:GetPlayer(source)
    local data = player and player.PlayerData
    if not data then return false end
    if restriction.type == 'job' then
        return data.job and data.job.onduty and lib.table.contains(restriction.name, data.job.name)
    end
    return data.gang and lib.table.contains(restriction.name, data.gang.name)
end
lib.callback.register('shift_radio:server:tuneItem', function(source, id, value)
    if type(id) ~= 'string' or RadioItems.active[source] ~= id then return false end
    local channel = RadioSpeakerRules.channel(value, Shared.MaxFrequency)
    local item = RadioItems.find(source, id)
    if not channel or not item or not RadioItems.allowed(source, channel) then return false end
    local metadata = table.clone(item.metadata)
    metadata.radioChannel = channel
    -- A channel is either transmit or receive-only on one radio, never both.
    metadata.radioRx = RadioItems.withoutRx(metadata.radioRx, channel)
    exports.ox_inventory:SetMetadata(source, item.slot, metadata)
    TriggerEvent('shift_radio:speakers:refresh')
    return true
end)

-- Receive-only channels live in metadata.radioRx as { {channel=, volume=}, ... }.
-- Anything malformed, duplicated or over the limit is dropped on read.
function RadioItems.rx(metadata)
    local out, seen = {}, {}
    local tx = RadioSpeakerRules.channel((metadata or {}).radioChannel or 0, Shared.MaxFrequency) or 0
    if tx > 0 then seen[tx] = true end
    for _, entry in ipairs(type(metadata) == 'table' and type(metadata.radioRx) == 'table' and metadata.radioRx or {}) do
        local channel = type(entry) == 'table' and RadioSpeakerRules.channel(entry.channel, Shared.MaxFrequency)
        if channel and channel > 0 and not seen[channel] and #out < Shared.MaxChannels - 1 then
            seen[channel] = true
            out[#out+1] = { channel = channel, volume = RadioSpeakerRules.volume(entry.volume) }
        end
    end
    return out
end
function RadioItems.withoutRx(list, channel)
    local out = {}
    for _, entry in ipairs(RadioItems.rx({ radioRx = list })) do
        if entry.channel ~= channel then out[#out+1] = entry end
    end
    return out
end
-- What the client and the radio screen need to know about one radio.
function RadioItems.state(metadata)
    return {
        tx = RadioSpeakerRules.channel(metadata.radioChannel or 0, Shared.MaxFrequency) or 0,
        volume = RadioSpeakerRules.volume(metadata.radioVolume),
        rx = RadioItems.rx(metadata),
    }
end
local function activeItem(source, id)
    if type(id) ~= 'string' or RadioItems.active[source] ~= id then return nil end
    return RadioItems.find(source, id)
end
local function save(source, item, metadata)
    exports.ox_inventory:SetMetadata(source, item.slot, metadata)
    TriggerEvent('shift_radio:speakers:refresh')
    return true, RadioItems.state(metadata)
end

-- Add a channel to the selected radio: the first one transmits, the rest listen.
lib.callback.register('shift_radio:server:addChannel', function(source, id, value)
    local item = activeItem(source, id)
    local channel = RadioSpeakerRules.channel(value, Shared.MaxFrequency)
    if not item or not channel or channel <= 0 then return false, 'invalid' end
    if RadioItems.battery(id) <= 0 then return false, 'battery' end
    if not RadioItems.allowed(source, channel) then return false, 'restricted' end
    local metadata = table.clone(item.metadata)
    local state = RadioItems.state(metadata)
    if state.tx == channel then return false, 'already' end
    for _, entry in ipairs(state.rx) do
        if entry.channel == channel then return false, 'already' end
    end
    if state.tx == 0 then
        metadata.radioChannel = channel
    elseif #state.rx + 1 >= Shared.MaxChannels then
        return false, 'full'
    else
        state.rx[#state.rx+1] = { channel = channel, volume = state.volume }
    end
    metadata.radioRx = state.rx
    return save(source, item, metadata)
end)

-- Remove a channel. Leaving the transmit channel promotes the first receive channel.
lib.callback.register('shift_radio:server:removeChannel', function(source, id, value)
    local item = activeItem(source, id)
    local channel = RadioSpeakerRules.channel(value, Shared.MaxFrequency)
    if not item or not channel then return false, 'invalid' end
    local metadata = table.clone(item.metadata)
    local state = RadioItems.state(metadata)
    if state.tx == channel then
        local promoted
        for index, entry in ipairs(state.rx) do
            if RadioItems.allowed(source, entry.channel) then
                promoted = table.remove(state.rx, index)
                break
            end
        end
        metadata.radioChannel = promoted and promoted.channel or 0
        if promoted then metadata.radioVolume = promoted.volume end
        metadata.radioRx = state.rx
    else
        metadata.radioRx = RadioItems.withoutRx(state.rx, channel)
    end
    return save(source, item, metadata)
end)

-- Make a receive channel the transmit channel; the old transmit channel becomes receive.
lib.callback.register('shift_radio:server:setTx', function(source, id, value)
    local item = activeItem(source, id)
    local channel = RadioSpeakerRules.channel(value, Shared.MaxFrequency)
    if not item or not channel or channel <= 0 then return false, 'invalid' end
    if not RadioItems.allowed(source, channel) then return false, 'restricted' end
    local metadata = table.clone(item.metadata)
    local state = RadioItems.state(metadata)
    if state.tx == channel then return true, state end
    local index
    for i, entry in ipairs(state.rx) do if entry.channel == channel then index = i end end
    if not index then return false, 'invalid' end
    local entry = state.rx[index]
    if state.tx > 0 then
        state.rx[index] = { channel = state.tx, volume = state.volume }
    else
        table.remove(state.rx, index)
    end
    metadata.radioChannel = channel
    metadata.radioVolume = entry.volume
    metadata.radioRx = state.rx
    return save(source, item, metadata)
end)

-- Volume for one receive channel. The transmit channel keeps using itemVolume.
RegisterNetEvent('shift_radio:server:channelVolume', function(id, value, volume)
    local src = source
    local item = activeItem(src, id)
    local channel = RadioSpeakerRules.channel(value, Shared.MaxFrequency)
    if not item or not channel then return end
    local metadata = table.clone(item.metadata)
    local rx = RadioItems.rx(metadata)
    for _, entry in ipairs(rx) do
        if entry.channel == channel then entry.volume = RadioSpeakerRules.volume(volume) end
    end
    metadata.radioRx = rx
    exports.ox_inventory:SetMetadata(src, item.slot, metadata)
    TriggerEvent('shift_radio:speakers:refresh')
end)
RegisterNetEvent('shift_radio:server:itemVolume', function(id, volume)
    local src = source
    if type(id) ~= 'string' or RadioItems.active[src] ~= id then return end
    local item = RadioItems.find(src, id)
    if not item then return end
    local metadata = table.clone(item.metadata)
    metadata.radioVolume = RadioSpeakerRules.volume(volume)
    exports.ox_inventory:SetMetadata(src, item.slot, metadata)
    TriggerEvent('shift_radio:speakers:refresh')
end)
AddEventHandler('playerDropped', function() RadioItems.active[source] = nil end)
lib.callback.register('shift_radio:server:restoreSlot', function(source)
    local selected
    for _, item in pairs(exports.ox_inventory:GetInventoryItems(source) or {}) do
        if isRadio(item) and item.count == 1 then
            local channel = RadioSpeakerRules.channel((item.metadata or {}).radioChannel or 0, Shared.MaxFrequency)
            if channel and channel > 0 and RadioItems.allowed(source, channel) and (not selected or item.slot < selected) then
                selected = item.slot
            end
        end
    end
    return selected
end)

-- Validate the selected physical radio before allowing voice membership.
function RadioItems.canUse(source, value)
    local channel = RadioSpeakerRules.channel(value, Shared.MaxFrequency)
    local id = RadioItems.active[source]
    local item = id and RadioItems.find(source, id)
    return channel ~= nil and channel > 0 and item ~= nil
        and RadioItems.battery(id) > 0 and RadioItems.allowed(source, channel)
        and RadioSpeakerRules.channel(item.metadata.radioChannel or 0, Shared.MaxFrequency) == channel
end
exports('canUseRadio', RadioItems.canUse)
