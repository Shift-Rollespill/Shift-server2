-- Run with stock Lua from ox_inventory; exercise the real client flow without GTA natives.
local calls, state, weapon, progress, cancel, fail, now = {}, {}, nil, false, false, false, 0
local shared = { weapons = { WEAPON_COMBATPISTOL = { capacity = 12 } } }
package.loaded['modules.magazines.shared'] = shared
PlayerData = { loaded = true }
cache = { ped = 1 }
local exported = {}
exports = setmetatable({}, { __call = function(_, name, fn) exported[name] = fn end })
RegisterNUICallback = function() end RegisterNetEvent = function() end AddEventHandler = function() end
IsPedCuffed = function() return false end
GetMaxAmmoInClip = function() return 12 end
GetAmmoInPedWeapon = function() return 3 end
GetGameTimer = function() return now end
Wait = function(ms) now = now + math.max(ms, 1) end
vec3 = function(...) return { ... } end
TriggerServerEvent = function(name) calls[#calls + 1] = name end
TriggerEvent = function(name) if name == 'ox_inventory:disarm' then weapon = nil end end
SendNUIMessage = function(data) calls[#calls + 1] = data end
SetPedAmmo = function(_, _, count) calls.pedAmmo = count end
SetAmmoInClip = function(_, _, count) calls.clipAmmo = count end
IsVehicleStopped = function() return true end
DisableControlAction = function() end
TaskReloadWeapon = function() end
MakePedReload = function()
    assert(shared.isActive() and state.invBusy and calls.pedAmmo == 12 and calls.clipAmmo == 0)
    calls.nativeReload = true
    if cancel then shared.cancel() end
end
IsPedReloading = function() return false end
client = { player = {
    get = function(_, key) return state[key] end,
    set = function(_, key, value) state[key] = value end,
} }
client.closeInventory = function() shared.cancel() end
lib = {
    progressActive = function() return progress end,
    cancelProgress = function() progress = false end,
    requestAnimDict = function() end,
    notify = function() end,
    print = { error = function(error) assert(fail, error) end },
    callback = { await = function(name, _, kind)
        calls[#calls + 1] = name
        if name == 'ox_inventory:magazineBegin' then return { id = 1, duration = 1000, slots = { 2, 3 }, kind = kind, ammo = kind == 'reload' and 12 or nil } end
        if name == 'ox_inventory:magazineFinish' then return { ammo = 12, durability = 90, loadedMagazine = { name = 'test' } } end
        return true
    end },
    progressBar = function(data)
        assert(shared.isActive() and state.invBusy)
        progress = true
        if fail then progress = false error('simulated failure') end
        if cancel then shared.cancel() end
        progress = false
        return not cancel
    end,
}
local M = dofile('modules/magazines/client.lua')
M.getWeapon = function() return weapon end
local function reset()
    calls, state, cancel, fail = {}, {}, false, false
    weapon = { name = 'WEAPON_COMBATPISTOL', hash = 42, slot = 1, ammo = 'ammo-9', metadata = { ammo = 3 }, timer = 0 }
end
reset()
local original = weapon
M.run('reload')
assert(weapon == original and weapon.metadata.ammo == 12)
assert(calls.nativeReload and calls.pedAmmo == 12 and calls.clipAmmo == 12 and not state.invBusy and not M.isActive())
print('PASS reload plays the native reload animation, updates both native ammo counters and releases busy state')
reset() cancel = true M.run('reload')
assert(weapon.metadata.ammo == 3 and calls.pedAmmo == 3 and calls.clipAmmo == 3 and not state.invBusy and not M.isActive())
print('PASS cancellation restores the real ammunition and releases busy state')
reset() fail = true M.run('fill', 2, 3)
assert(not state.invBusy and not M.isActive())
fail = false M.run('box', 2)
assert(not state.invBusy and not M.isActive())
print('PASS animation/progress failure releases the action and allows subsequent actions')
reset() exported.openAmmoBox(nil, { slot = 2 })
assert(not weapon and not state.invBusy and not M.isActive())
print('PASS box item export safely disarms and completes')
