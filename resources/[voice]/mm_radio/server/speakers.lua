-- Physical radios are authoritative inventory items, not client-supplied speakers.
local range, viewRange = 8.0, 40.0
local lastProps, lastTick = {}, 0
local function coords(v) return {x=v.x,y=v.y,z=v.z} end
local function refresh()
    if GetResourceState('ox_inventory') ~= 'started' or GetResourceState('pma-voice') ~= 'started' then return end
    local players, radios, props, members, seen = {}, {}, {}, {}, {}
    for _, value in ipairs(GetPlayers()) do
        local id = tonumber(value)
        local ped = GetPlayerPed(id)
        if ped ~= 0 then
            local items = exports.ox_inventory:GetInventoryItems(id) or {}
            players[id] = {coords=coords(GetEntityCoords(ped)),bucket=GetPlayerRoutingBucket(id)}
            for _, item in pairs(items) do
                if RadioItems.isRadio(item) and item.count == 1 then
                    local metadata = RadioItems.ensure(id, item, seen)
                    local channel = RadioSpeakerRules.channel(metadata.radioChannel or 0, Shared.MaxFrequency)
                    if channel and channel > 0 and RadioItems.battery(metadata.radioId) > 0 then
                        radios[#radios+1] = {id=metadata.radioId,owner=id,coords=players[id].coords,
                            bucket=players[id].bucket,private=RadioItems.hasEarpiece(id, item),range=range,channel=channel,
                            volume=RadioSpeakerRules.volume(metadata.radioVolume)}
                    end
                end
            end
            -- Remove transmit membership as soon as the selected item leaves this inventory.
            local active = RadioItems.active[id]
            if active and not RadioItems.find(id, active) and (Player(id).state.radioChannel or 0) ~= 0 then
                exports['pma-voice']:setPlayerRadio(id, 0)
                TriggerClientEvent('mm_radio:client:activeItemLost', id, active)
            end
        end
    end
    for dropId, drop in pairs(exports.ox_inventory:GetDrops() or {}) do
        if drop.coords then
            local bucket = drop.routingBucket or tonumber(drop.instance) or 0
            for _, item in pairs(exports.ox_inventory:GetInventoryItems(dropId) or {}) do
                if RadioItems.isRadio(item) and item.count == 1 then
                    local metadata = RadioItems.ensure(dropId, item, seen)
                    local position = coords(drop.coords)
                    -- Give several radios in the same drop deterministic, separate positions.
                    position.x = position.x + ((item.slot-1) % 3) * .13
                    position.y = position.y + (math.floor((item.slot-1)/3) % 3) * .13
                    props[#props+1] = {id=metadata.radioId,coords=position,bucket=bucket}
                    local channel = RadioSpeakerRules.channel(metadata.radioChannel or 0, Shared.MaxFrequency)
                    if channel and channel > 0 and RadioItems.battery(metadata.radioId) > 0 and not RadioItems.hasEarpiece(dropId, item) then
                        radios[#radios+1] = {id=metadata.radioId,coords=position,bucket=bucket,
                            range=range,channel=channel,volume=RadioSpeakerRules.volume(metadata.radioVolume)}
                    end
                end
            end
        end
    end
    for _, radio in ipairs(radios) do
        members[radio.channel] = members[radio.channel] or exports['pma-voice']:getPlayersInRadioChannel(radio.channel)
    end
    exports['pma-voice']:setRadioSpeakerRoutes(RadioSpeakerRules.routes(radios, players, members))
    for id, player in pairs(players) do
        local nearby = {}
        for _, prop in ipairs(props) do
            if prop.bucket == player.bucket and RadioSpeakerRules.distance(player.coords, prop.coords) < viewRange then
                nearby[#nearby+1] = {id=prop.id,coords=prop.coords}
            end
        end
        table.sort(nearby, function(a,b) return a.id < b.id end)
        local signature = json.encode(nearby)
        if lastProps[id] ~= signature then
            lastProps[id] = signature
            TriggerClientEvent('mm_radio:client:groundRadios', id, nearby)
        end
    end
    lastTick = GetGameTimer()
end
local queued = false
AddEventHandler('pma-voice:radioMembershipChanged', function()
    SetTimeout(0, function() refresh() end)
end)
AddEventHandler('mm_radio:speakers:refresh', function()
    if queued then return end
    queued = true
    SetTimeout(100, function() queued=false; refresh() end)
end)
-- Poll inventory state after transactions have committed, including custom/death drops,
-- pickup, giving, stashing, earpiece changes, and resource restarts.
CreateThread(function()
    while true do
        Wait(500)
        if GetGameTimer()-lastTick >= 400 then refresh() end
    end
end)
AddEventHandler('playerDropped', function() lastProps[source] = nil end)
AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    if GetResourceState('pma-voice') == 'started' then exports['pma-voice']:setRadioSpeakerRoutes({}) end
    TriggerClientEvent('mm_radio:client:groundRadios', -1, {})
end)
