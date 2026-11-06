local M = require 'modules.magazines.shared'
local Inventory = require 'modules.inventory.server'
local Items = require 'modules.items.server'
local GetLocks = require 'modules.locks'
local sessions, sequence = {}, 0

local function copy(value)
    if type(value) ~= 'table' then return value end
    local result = {}
    for key, entry in pairs(value) do result[key] = copy(entry) end
    return result
end

local function itemSlot(name, count, metadata, slot)
    local item = Items(name)
    return {
        name = name, count = count, metadata = M.metadata(name, copy(metadata or {})), slot = slot,
        label = item.label, description = item.description, stack = item.stack, close = item.close,
    }
end

-- Validate the complete result before publishing it. No yields or partial AddItem/RemoveItem pairs.
local function commit(inv, changes)
    local weight = inv.weight
    for slot, item in pairs(changes) do
        weight = weight - (inv.items[slot] and inv.items[slot].weight or 0)
        if item then
            item.weight = Inventory.SlotWeight(Items(item.name), item)
            weight = weight + item.weight
        end
    end
    if weight > inv.maxWeight and weight > inv.weight then return false end
    local updates = {}
    for slot, item in pairs(changes) do
        inv.items[slot] = item or nil
        updates[#updates + 1] = { item = item or { slot = slot }, inventory = inv.id }
    end
    inv.weight, inv.changed = weight, true
    inv:syncSlotsWithClients(updates, true)
    if server.syncInventory then server.syncInventory(inv) end
    return true
end

local function healthy(source)
    local ped = GetPlayerPed(source)
    local state = Player(source).state
    return ped ~= 0 and GetEntityHealth(ped) > 0 and not state.isDead and not state.isCuffed
end

local function stop(source, id)
    local session = sessions[source]
    if not session or (id and session.id ~= id) then return end
    sessions[source] = nil
    if session.inventory.magazineAction == session.id then session.inventory.magazineAction = nil end
end

local function valid(source, session)
    local inv = Inventory(source)
    if inv ~= session.inventory or not healthy(source) then return false end
    if inv.items[session.from] ~= session.fromItem then return false end
    if session.target and inv.items[session.target] ~= session.targetItem then return false end
    if session.kind == 'reload' and inv.weapon ~= session.target then return false end
    return true
end

local function fillRound(source, session)
    if sessions[source] ~= session then return end
    if not valid(source, session) then
        stop(source, session.id)
        TriggerClientEvent('ox_inventory:magazineStopped', source, session.id)
        return
    end
    local inv, def = session.inventory, session.def
    local ammo, mag = inv.items[session.from], inv.items[session.target]
    if session.inserted >= session.rounds then return end
    if ammo.count < 1 or mag.metadata.ammo >= def.capacity then return stop(source, session.id) end
    local updated = copy(mag)
    updated.metadata.ammo = updated.metadata.ammo + 1
    local remaining = ammo.count > 1 and copy(ammo) or false
    if remaining then remaining.count = remaining.count - 1 end
    if not commit(inv, { [session.from] = remaining, [session.target] = updated }) then
        stop(source, session.id)
        TriggerClientEvent('ox_inventory:magazineStopped', source, session.id)
        return
    end
    session.fromItem, session.targetItem = inv.items[session.from], inv.items[session.target]
    session.inserted = session.inserted + 1
    if session.inserted < session.rounds then
        SetTimeout(M.config.roundDuration, function() fillRound(source, session) end)
    end
end

lib.callback.register('ox_inventory:magazineBegin', function(source, kind, fromSlot, toSlot, requestedCount)
    local inv = Inventory(source)
    if not inv or sessions[source] or inv.usingItem or not healthy(source) then return false, 'Du kan ikke lade akkurat nå.' end
    local from, target, def, duration, rounds
    if kind == 'reload' then
        target = inv.weapon and inv.items[inv.weapon]
        def = target and M.weapons[target.name]
        if not def or (target.metadata.durability or 0) <= 0 then return false, 'Hold et brukbart våpen i hendene.' end
        if target.metadata.specialAmmo then return false, 'Ta ut spesialammunisjonen før du bytter til vanlige magasiner.' end
        -- Select on the server; an optional slot is used when explicitly using a magazine.
        for _, slot in pairs(inv.items) do
            if slot.name == def.name and (not fromSlot or slot.slot == fromSlot) and (slot.metadata.ammo or 0) > 0 then
                if not from or slot.metadata.ammo > from.metadata.ammo or
                    (slot.metadata.ammo == from.metadata.ammo and slot.slot < from.slot) then from = slot end
            end
        end
        if not from then return false, 'Du har ikke et passende magasin med patroner.' end
        if from.metadata.ammo > def.capacity or (target.metadata.ammo or 0) > def.capacity then
            return false, 'Ta ut overskytende ammunisjon før du bytter magasin.'
        end
        duration = M.config.reloadDuration
    elseif kind == 'fill' then
        from, target = inv.items[tonumber(fromSlot)], inv.items[tonumber(toSlot)]
        def = target and M.magazines[target.name]
        if not from or not def or from.name ~= def.ammo or from.metadata.type then
            return false, 'Patronene passer ikke til dette magasinet.'
        end
        rounds = math.min(from.count, def.capacity - (target.metadata.ammo or 0))
        if requestedCount ~= nil then
            if type(requestedCount) ~= 'number' or requestedCount ~= requestedCount or requestedCount < 1 then return false end
            rounds = math.min(rounds, math.floor(requestedCount))
        end
        if rounds <= 0 then return false, 'Magasinet er allerede fullt.' end
        duration = rounds * M.config.roundDuration
    elseif kind == 'box' then
        from = inv.items[tonumber(fromSlot)]
        def = from and M.boxes[from.name]
        if not def then return false end
        duration = M.config.boxDuration
    else
        return false
    end
    -- Do not start in the middle of an already-running inventory operation.
    local keys = { ('inventory-%s:slot-%s'):format(inv.id, from.slot) }
    if target then keys[#keys + 1] = ('inventory-%s:slot-%s'):format(inv.id, target.slot) end
    local locks <close> = GetLocks(keys)
    if not locks then return false, 'Gjenstanden er i bruk. Prøv igjen.' end
    sequence = sequence + 1
    local session = {
        id = sequence, inventory = inv, kind = kind, from = from.slot, fromItem = from,
        target = target and target.slot, targetItem = target, def = def,
        duration = duration, started = GetGameTimer(), rounds = rounds, inserted = 0,
    }
    sessions[source], inv.magazineAction = session, session.id
    if kind == 'fill' then SetTimeout(M.config.roundDuration, function() fillRound(source, session) end) end
    SetTimeout(duration + 5000, function() stop(source, session.id) end)
    return {
        id = session.id, duration = duration, slots = { from.slot, target and target.slot }, kind = kind,
        ammo = kind == 'reload' and from.metadata.ammo or nil,
    }
end)

lib.callback.register('ox_inventory:magazineFinish', function(source, id, completed)
    local session = sessions[source]
    if not session or session.id ~= id then return false end
    -- Cancellation retains only rounds already committed by the server's timer.
    if not completed then stop(source, id) return true end
    if GetGameTimer() - session.started < session.duration then return false end
    if not valid(source, session) then stop(source, id) return false end
    local inv, from, target, def = session.inventory, session.fromItem, session.targetItem, session.def
    local changes, result = {}, true
    if session.kind == 'fill' then
        -- A delayed server timer must finish the remaining ticks before acknowledgement.
        if session.inserted < session.rounds then return false, 'pending' end
    elseif session.kind == 'box' then
        local destination
        for _, slot in pairs(inv.items) do
            if slot.name == def.ammo and not next(slot.metadata) then destination = slot.slot break end
        end
        if not destination then
            for slot = 1, inv.slots do
                if not inv.items[slot] or (slot == from.slot and from.count == 1) then destination = slot break end
            end
        end
        if not destination then stop(source, id) return false, 'Du trenger en ledig plass til patronene.' end
        local existing = inv.items[destination]
        local count = existing and existing.name == def.ammo and existing.count or 0
        changes[from.slot] = from.count > 1 and copy(from) or false
        if changes[from.slot] then changes[from.slot].count = from.count - 1 end
        changes[destination] = itemSlot(def.ammo, count + M.config.boxCount, {}, destination)
    elseif session.kind == 'reload' then
        local weapon = copy(target)
        local old = weapon.metadata.loadedMagazine
        local oldAmmo = weapon.metadata.ammo or 0
        -- Legacy loaded rounds are preserved in a first magazine on the initial swap.
        if old or oldAmmo > 0 then
            local metadata = old and copy(old.metadata) or {}
            metadata.ammo = oldAmmo
            changes[from.slot] = itemSlot(def.name, 1, metadata, from.slot)
        else
            changes[from.slot] = false
        end
        weapon.metadata.loadedMagazine = { name = def.name, metadata = copy(from.metadata) }
        weapon.metadata.loadedMagazine.metadata.ammo = nil -- weapon.metadata.ammo is the only loaded-round counter
        weapon.metadata.ammo = from.metadata.ammo
        changes[target.slot] = weapon
        result = copy(weapon.metadata)
    end
    if next(changes) and not commit(inv, changes) then stop(source, id) return false, 'Du har ikke plass til dette.' end
    stop(source, id)
    return result
end)

-- Eject the loaded magazine with its remaining rounds. Returns nil for weapons that do not use
-- magazines (or carry special ammo) so the caller falls back to removing loose rounds.
function M.unload(inv, slot)
    local weapon = inv.items[slot]
    local def = weapon and M.weapons[weapon.name]
    if not def or weapon.metadata.specialAmmo then return end
    local ammo = weapon.metadata.ammo or 0
    if ammo < 1 and not weapon.metadata.loadedMagazine then return false end
    local loaded = math.min(ammo, def.capacity)
    local metadata = weapon.metadata.loadedMagazine and copy(weapon.metadata.loadedMagazine.metadata) or {}
    metadata.ammo = loaded
    local changes, free = {}, {}
    for i = 1, inv.slots do
        if not inv.items[i] then free[#free + 1] = i end
    end
    if not free[1] then return false end
    changes[free[1]] = itemSlot(def.name, 1, metadata, free[1])
    -- Legacy weapons may hold more than a standard magazine; the surplus comes back as loose rounds.
    if ammo > loaded then
        local destination
        for _, item in pairs(inv.items) do
            if item.name == def.ammo and not next(item.metadata) then destination = item.slot break end
        end
        destination = destination or free[2]
        if not destination then return false end
        local count = inv.items[destination] and inv.items[destination].count or 0
        changes[destination] = itemSlot(def.ammo, count + ammo - loaded, {}, destination)
    end
    local updated = copy(weapon)
    updated.metadata.loadedMagazine = nil
    updated.metadata.ammo = 0
    changes[slot] = updated
    return commit(inv, changes)
end

RegisterNetEvent('ox_inventory:magazineCancel', function(id) stop(source, id) end)
AddEventHandler('playerDropped', function() stop(source) end)

return M
