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
    exports.ox_inventory:SetMetadata(source, item.slot, metadata)
    TriggerEvent('shift_radio:speakers:refresh')
    return true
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
