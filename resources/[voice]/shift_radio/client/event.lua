local restoreGeneration = 0
local function restoreSavedRadio()
    restoreGeneration = restoreGeneration + 1
    local generation = restoreGeneration
    CreateThread(function()
        for attempt = 1, 15 do
            Wait(1000)
            if generation ~= restoreGeneration or not LocalPlayer.state.isLoggedIn or Radio.usingRadio or Radio.onRadio then return end
            if Radio:Init() then
                local slot = lib.callback.await('shift_radio:server:restoreSlot', false)
                if slot then
                    local battery, id, channel, volume = lib.callback.await('shift_radio:server:getradiodata', false, slot)
                    if generation ~= restoreGeneration or Radio.usingRadio or Radio.onRadio then return end
                    if id and channel > 0 and battery > 0 then
                        Radio.activeRadioId = id
                        Radio.Volume = volume
                        exports['pma-voice']:setRadioVolume(volume)
                        JoinRadio(channel)
                    end
                    return
                end
            end
        end
    end)
end

AddEventHandler('onResourceStart', function(resource)
    if GetCurrentResourceName() == resource then
        if LocalPlayer.state.isLoggedIn then
            Radio:Init()
            Radio.playerLoaded = true
            restoreSavedRadio()
            TriggerServerEvent('shift_radio:server:createdefaultjammer')
        end
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if GetCurrentResourceName() == resource then
        Radio:toggleRadioAnimation(false)
        Radio:RemoveJammerZone()
        if Radio.onRadio then
            Radio:leaveradio()
        end
    end
end)

RegisterNetEvent('shift_radio:client:use', function(slot)
    if type(slot) == 'table' then slot = slot.slot end
    if type(slot) ~= 'number' or slot < 1 or slot % 1 ~= 0 then return end
    if Radio.PlayerDead or IsPedFatallyInjured(cache.ped) then return end
    if not Radio.userData[Radio.identifier] and not Radio:Init() then
        return lib.notify({description='Spillerdata lastes inn. Prøv radioen igjen om et øyeblikk.',type='error'})
    end
    local battery, radioId, savedChannel, savedVolume, savedRx = lib.callback.await('shift_radio:server:getradiodata', false, slot)
    if not radioId then return lib.notify({description='Radioen må ligge som én gjenstand i en egen plass i inventaret.',type='error'}) end
    if Radio.activeRadioId ~= radioId and Radio.onRadio then Radio:leaveradio() end
    Radio.activeRadioId = radioId
    Radio.rx = savedRx or {}
    Radio.Volume = savedVolume or Radio.Volume
    exports['pma-voice']:setRadioVolume(Radio.Volume)
    if savedChannel and savedChannel > 0 and savedChannel ~= Radio.RadioChannel and battery > 0 then JoinRadio(savedChannel) end
    Radio.usingRadio = true
    SetNuiFocus(true, true)
    Radio:toggleRadioAnimation(true)
    local userdata = Radio.userData[Radio.identifier]
    Radio:SendSvelteMessage("setRadioVisible", {
        radioId = radioId,
        onRadio = (savedChannel or 0) > 0,
        channel = savedChannel or 0,
        channels = Radio:channelList(savedChannel, Radio.Volume, savedRx),
        maxChannels = Shared.MaxChannels,
        identity = lib.callback.await('shift_radio:server:identity', false),
        selfId = cache.serverId,
        volume = Radio.Volume,
        favourite = Radio.favourite,
        recomended = Radio.recomended,
        userData = userdata,
        time = Radio:CalculateTimeToDisplay(),
        street = Radio:getCrossroads(),
        maxChannel = Shared.MaxFrequency,
        locale = Radio.locale,
        channelName = Shared.RadioNames,
        insideJammerZone = Radio.signalJammed,
        battery = battery,
        overlay = Shared.Overlay
    })
    UpdateTime()
    SetNuiFocusKeepInput(true)
    DisableControls()
end)

RegisterNetEvent('shift_radio:client:usejammer', function()
    if not Shared.Jammer.permission or not (lib.table.contains(Shared.Jammer.permission, Radio.PlayerJob) or lib.table.contains(Shared.Jammer.permission, Radio.PlayerGang)) then
        lib.notify({
            title = 'You dont have permission to use this item',
            type = 'error'
        })
        return
    end
    local plyCoords = GetEntityCoords(cache.ped)
    local forward = GetEntityForwardVector(cache.ped)
    local x, y, z = table.unpack(plyCoords + forward * 1.0)
    local id = math.random(1000, 9999)
    TriggerServerEvent('shift_radio:server:spawnobject', {
        coords = vec4(x, y, z - 1.0, GetEntityHeading(cache.ped)),
        id = id,
        range = Shared.Jammer.range.default,
        allowedChannels = {},
        canRemove = true,
        canDamage = true
    })
end)

RegisterNetEvent('shift_radio:client:syncobject', function(data)
    local entity = NetworkGetEntityFromNetworkId(data.object)
    SetEntityCanBeDamaged(entity, data.canDamage)
    Radio.jammer[#Radio.jammer+1] = {
        id = data.id,
        entity = entity,
        coords = data.coords,
        allowedChannels = data.allowedChannels,
        range = data.range,
        enable = data.enable,
        canRemove = data.canRemove,
        zone = lib.zones.sphere({
            coords = data.coords,
            radius = data.range,
            debug = Shared.Debug,
            jammerid = data.id,
            entity = entity,
            onEnter = OnEnterJammerZone,
            onExit = OnExitJammerZone
        }),
        zoneJammer = lib.zones.sphere({
            coords = data.coords,
            radius = 2.5,
            debug = Shared.Debug,
            jammerid = data.id,
            entity = entity,
            onEnter = OnEnterJammer,
            onExit = OnExitJammer
        })
    }
end)

RegisterNetEvent('shift_radio:client:changeJammerRange', function(id, range)
    for i=1, #Radio.jammer do
        local entity = Radio.jammer[i]
        if entity.id == id then
            entity.zone:remove()
            Wait(1000)
            entity.range = range
            entity.zone = lib.zones.sphere({
                coords = entity.coords,
                radius = range,
                debug = Shared.Debug,
                jammerid = id,
                entity = entity.entity,
                onEnter = OnEnterJammerZone,
                onExit = OnExitJammerZone
            })
            break
        end
    end
end)

RegisterNetEvent('shift_radio:client:removeallowedchannel', function(id, allowedChannels)
    for i=1, #Radio.jammer do
        local entity = Radio.jammer[i]
        if entity.id == id then
            entity.allowedChannels = allowedChannels
            Radio:UpdateJammerZone(id, allowedChannels)
            break
        end
    end
end)

RegisterNetEvent('shift_radio:client:addallowedchannel', function(id, allowedChannels)
    for i=1, #Radio.jammer do
        local entity = Radio.jammer[i]
        if entity.id == id then
            entity.allowedChannels = allowedChannels
            Radio:UpdateJammerZone(id, allowedChannels)
            break
        end
    end
end)

RegisterNetEvent('shift_radio:client:togglejammer', function(id, state)
    for i=1, #Radio.jammer do
        local entity = Radio.jammer[i]
        if entity.id == id then
            entity.enable = state
            if state then
                entity.zone = lib.zones.sphere({
                    coords = entity.coords,
                    radius = entity.range,
                    debug = Shared.Debug,
                    jammerid = id,
                    entity = entity.entity,
                    onEnter = OnEnterJammerZone,
                    onExit = OnExitJammerZone
                })

            else
                entity.zone:remove()
                Radio:UpdateJammerRemove(id)
            end
            break
        end
    end
end)

RegisterNetEvent('shift_radio:client:removejammer', function(id)
    for i=1, #Radio.jammer do
        local entity = Radio.jammer[i]
        if entity.id == id then
            entity.zone:remove()
            entity.zoneJammer:remove()
            Radio:UpdateJammerRemove(id)
            table.remove(Radio.jammer, i)
        end
    end
end)

RegisterNetEvent('shift_radio:client:remove', function()
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    Radio:toggleRadioAnimation(false)
    Radio:SendSvelteMessage("setRadioHide", nil)
    SetTimeout(100, function()
        Radio.usingRadio = false
    end)
end)

-- Who is on each of this radio's channels (server/roster.lua). Also drives the
-- on-screen channel lists, which show whether or not the radio itself is open.
RegisterNetEvent('shift_radio:client:roster', function(channels)
    if type(channels) ~= 'table' then return end
    Radio:SendSvelteMessage('roster', { channels = channels, selfId = cache.serverId, settings = {
        overlay = Shared.Overlay,
        maxRows = Shared.OverlayMaxRows,
        channelName = Shared.RadioNames,
        userData = Radio.identifier and Radio.userData[Radio.identifier] or {},
    } })
end)

RegisterNetEvent('shift_radio:client:nocharge', function()
    Radio:leaveradio()
end)

RegisterNetEvent("shift_radio:client:recharge", function()
    TriggerServerEvent('shift_radio:server:rechargeBattery')
end)

-- Our own push-to-talk shows at once; the server confirms it through the roster.
RegisterNetEvent("pma-voice:radioActive", function(talkingState)
    Radio:SendSvelteMessage("talking", {
        channel = Radio.RadioChannel,
        id = cache.serverId,
        talking = talkingState == true,
    })
end)

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    Radio.playerLoaded = true
    Radio:Init()
    restoreSavedRadio()
    TriggerServerEvent('shift_radio:server:createdefaultjammer')
    local jammer = lib.callback.await('shift_radio:server:getjammer', false)
    for i = 1, #jammer do
        jammer[i].entity = NetworkGetNetworkIdFromEntity(jammer[i].entity)
        TriggerEvent('shift_radio:client:syncobject', jammer[i])
    end
end)

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    restoreGeneration = restoreGeneration + 1
    Radio.hasRadio = false
    Radio:leaveradio()
    Radio.playerLoaded = false
end)

RegisterNetEvent('QBCore:Client:OnJobUpdate', function(job)
    local player = QBX.PlayerData
    player.job = job
    Radio:Init(player)
end)

RegisterNetEvent('QBCore:Player:SetPlayerData', function(val)
    if Radio.playerLoaded then
        Wait(1000)
        Radio:doRadioCheck(val.items)
        Radio.PlayerDead = val.metadata.isdead or val.metadata.inlaststand
    end
end)

RegisterNetEvent('QBCore:Client:OnGangUpdate', function(gang)
    local player = QBX.PlayerData
    player.gang = gang
    Radio:Init(player)
end)

RegisterNetEvent("QBCore:Client:SetDuty", function(newDuty)
    Radio.PlayerDuty = newDuty
end)

RegisterNetEvent("ND:updateCharacter", function(character)
    Radio.PlayerDead = character.metadata.dead
end)

AddEventHandler('ox_inventory:updateInventory', function()
    Radio:doRadioCheck()
end)

AddEventHandler('gameEventTriggered', function(event, data)
    if event == "CEventNetworkEntityDamage" then
        if not IsEntityAPed(data[1]) then return end
        if data[4] and NetworkGetPlayerIndexFromPed(data[1]) == cache.playerId and IsEntityDead(cache.ped) then
            if Radio.usingRadio then
                TriggerEvent('shift_radio:client:remove')
            end
            if Radio.playerLoaded and Radio.onRadio and Radio.hasRadio and Radio.RadioChannel ~= 0 then
                Radio:leaveradio()
            end
        end
    end
end)

AddStateBagChangeHandler('dead', ('player:%s'):format(cache.serverId), function(_, _, value)
    Radio.PlayerDead = value
end)
