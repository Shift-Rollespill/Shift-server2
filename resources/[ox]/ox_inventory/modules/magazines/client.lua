local M = require 'modules.magazines.shared'
local active, busy = nil, false

function M.isActive() return active ~= nil end

local function notify(message)
    if message then lib.notify({ type = 'error', description = message }) end
end

function M.cancel()
    if not active then return end
    active.cancelled = true
    TriggerServerEvent('ox_inventory:magazineCancel', active.id)
    if lib.progressActive() then lib.cancelProgress() end
end

function M.run(kind, fromSlot, toSlot, count)
    if busy or lib.progressActive() or not PlayerData.loaded or PlayerData.dead or PlayerData.cuffed
        or client.player:get('invBusy') or IsPedCuffed(cache.ped) then return end
    busy = true
    local ok, err = pcall(function()
        local weapon = M.getWeapon()
        if kind == 'reload' then
            local def = weapon and M.weapons[weapon.name]
            if not def then return notify('Hold et våpen som bruker magasin i hendene.') end
            if GetMaxAmmoInClip(cache.ped, weapon.hash, true) < def.capacity then
                return notify('Våpenets kapasitet stemmer ikke med magasinet. Kontakt administrasjonen.')
            end
            client.closeInventory()
            -- Flush recent shots before the server snapshots the outgoing magazine.
            lib.callback.await('ox_inventory:updateWeapon', false, 'ammo', GetAmmoInPedWeapon(cache.ped, weapon.hash), weapon.slot)
        else
            if weapon then
                if weapon.ammo then
                    lib.callback.await('ox_inventory:updateWeapon', false, 'ammo', GetAmmoInPedWeapon(cache.ped, weapon.hash), weapon.slot)
                end
                TriggerEvent('ox_inventory:disarm', true)
            end
            lib.requestAnimDict('amb@prop_human_parking_meter@male@idle_a')
        end
        local session, message = lib.callback.await('ox_inventory:magazineBegin', false, kind, fromSlot, toSlot, count)
        if not session then return notify(message) end
        active = session
        client.player:set('invBusy', true)
        local label = kind == 'reload' and 'Lader' or kind == 'box' and 'Åpner ammunisjonsboks' or 'Laster inn patroner'
        SendNUIMessage({ action = 'magazineProgress', data = { active = true, slots = session.slots, duration = session.duration, label = label } })
        local prop
        if kind == 'fill' then
            prop = { model = 'w_pi_pistol_mag1', bone = 60309, pos = vec3(0.02, 0.01, 0.02), rot = vec3(0.0, 90.0, 0.0) }
        end
        local completed = lib.progressBar({
            duration = session.duration, label = label, canCancel = true,
            disable = { move = true, car = true, combat = true },
            anim = kind ~= 'reload' and { dict = 'amb@prop_human_parking_meter@male@idle_a', clip = 'idle_a', flag = 49 } or nil,
            prop = prop,
        })
        local result, reason
        if not session.cancelled then
            result, reason = lib.callback.await('ox_inventory:magazineFinish', false, session.id, completed == true)
            -- A busy server may complete its last insertion slightly after the local progress bar.
            local deadline = GetGameTimer() + 4000
            while reason == 'pending' and not session.cancelled and GetGameTimer() < deadline do
                Wait(100)
                result, reason = lib.callback.await('ox_inventory:magazineFinish', false, session.id, true)
            end
            if completed and not result then notify(reason ~= 'pending' and reason or 'Fyllingen ble avbrutt.') end
        end
        if kind == 'reload' and type(result) == 'table' and M.getWeapon() == weapon then
            weapon.metadata = result
            weapon.timer = 0
            SetPedAmmo(cache.ped, weapon.hash, result.ammo)
            SetAmmoInClip(cache.ped, weapon.hash, result.ammo)
            TriggerEvent('ox_inventory:currentWeapon', weapon)
        end
    end)
    if active then
        TriggerServerEvent('ox_inventory:magazineCancel', active.id)
        active = nil
        client.player:set('invBusy', false)
        SendNUIMessage({ action = 'magazineProgress', data = { active = false, slots = {} } })
    end
    busy = false
    if not ok then lib.print.error(err) notify('Ladingen ble avbrutt. Prøv igjen.') end
end

exports('openAmmoBox', function(_, item) M.run('box', item.slot) end)
exports('useMagazine', function(_, item) M.run('reload', item.slot) end)

RegisterNUICallback('fillMagazine', function(data, cb)
    cb(true)
    CreateThread(function() M.run('fill', data.fromSlot, data.toSlot, data.count) end)
end)
RegisterNUICallback('cancelMagazine', function(_, cb) M.cancel() cb(true) end)
RegisterNetEvent('ox_inventory:magazineStopped', function(id)
    if active and active.id == id then M.cancel() end
end)
AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then M.cancel() end
end)

return M
