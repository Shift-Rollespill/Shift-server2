-- Run from the ox_inventory folder: lua tests/magazines.lua
-- Exercise the real shared/server modules with a deterministic clock and inventory adapter.
local callbacks, events, timers, players = {}, {}, {}, {}
local now, alive = 0, true
local function loadLua(path)
    local file = assert(io.open(path, 'r'))
    local source = file:read('*a') file:close()
    -- Cfx hash literals in the existing weapons catalogue are not needed by these tests.
    source = source:gsub('`([^`]+)`', '0')
    return assert(load(source, '@' .. path))()
end
lib = {
    load = function(name) return loadLua(name:gsub('%.', '/') .. '.lua') end,
    callback = { register = function(name, fn) callbacks[name] = fn end },
}
GetGameTimer = function() return now end
GetPlayerPed = function() return 1 end
GetEntityHealth = function() return alive and 200 or 0 end
Player = function() return { state = {} } end
TriggerClientEvent = function() end
RegisterNetEvent = function(name, fn) events[name] = fn end
AddEventHandler = function(name, fn) events[name] = fn end
SetTimeout = function(delay, fn) timers[#timers + 1] = { at = now + delay, fn = fn } end
server = {}
local catalogue = lib.load('data.weapons')
local M = dofile('modules/magazines/shared.lua')
package.loaded['modules.magazines.shared'] = M
local items = catalogue.Weapons
for name, item in pairs(catalogue.Ammo) do items[name] = item end
for name, def in pairs(M.magazines) do items[name] = { label = def.label, weight = def.weight, ammoname = def.ammo, magazine = true } end
for name, def in pairs(M.boxes) do items[name] = { label = def.label, weight = def.weight, stack = true } end
for name, item in pairs(items) do item.name = name end
package.loaded['modules.items.server'] = function(name) return items[name] end
local Inventory = setmetatable({}, { __call = function(_, id) return type(id) == 'table' and id or players[id] end })
function Inventory.SlotWeight(item, slot)
    local weight = (item.weight or 0) * slot.count
    if item.ammoname then weight = weight + (items[item.ammoname].weight or 0) * (slot.metadata.ammo or 0) end
    if slot.metadata.loadedMagazine then weight = weight + items[slot.metadata.loadedMagazine.name].weight end
    return weight
end
package.loaded['modules.inventory.server'] = Inventory
dofile('modules/magazines/server.lua')
local begin = callbacks['ox_inventory:magazineBegin']
local finish = callbacks['ox_inventory:magazineFinish']
local function advance(ms)
    local untilTime = now + ms
    while true do
        table.sort(timers, function(a, b) return a.at < b.at end)
        if not timers[1] or timers[1].at > untilTime then break end
        local timer = table.remove(timers, 1)
        now = timer.at timer.fn()
    end
    now = untilTime
end
local function slot(name, count, metadata, index)
    local entry = { name = name, count = count, metadata = M.metadata(name, metadata or {}), slot = index }
    entry.weight = Inventory.SlotWeight(items[name], entry)
    return entry
end
local function reset(entries, size, maxWeight)
    if players[1] then source = 1 events.playerDropped() end
    timers, now, alive = {}, 0, true
    local inv = { id = 1, items = {}, weight = 0, slots = size or 10, maxWeight = maxWeight or 100000 }
    function inv:syncSlotsWithClients() end
    function inv:syncSlotsWithPlayer() end
    for i, entry in pairs(entries) do
        inv.items[i] = slot(entry[1], entry[2], entry[3], i)
        inv.weight = inv.weight + inv.items[i].weight
    end
    players[1] = inv
    return inv
end
local function total(inv)
    local rounds = 0
    for _, item in pairs(inv.items) do
        if M.boxes[item.name] then rounds = rounds + item.count * 35
        elseif item.name:sub(1, 5) == 'ammo-' then rounds = rounds + item.count
        else rounds = rounds + (item.metadata.ammo or 0) end
    end
    return rounds
end
local tests = 0
local function check(name, fn) fn() tests = tests + 1 print('PASS ' .. name) end
local mag = 'magazine_combatpistol'

check('35-round box uses the freed slot in a full inventory', function()
    local inv = reset({ { 'box_ammo-9', 1 } }, 1)
    local s = assert(begin(1, 'box', 1))
    assert(not finish(1, s.id, true))
    advance(2000) assert(finish(1, s.id, true))
    assert(inv.items[1].name == 'ammo-9' and total(inv) == 35)
    assert(not finish(1, s.id, true) and total(inv) == 35)
end)
check('stacked boxes cannot erase a box when inventory is full', function()
    local inv = reset({ { 'box_ammo-9', 2 } }, 1)
    local s = assert(begin(1, 'box', 1)) advance(2000)
    assert(not finish(1, s.id, true)) assert(total(inv) == 70)
end)
check('box merges into existing loose rounds', function()
    local inv = reset({ { 'box_ammo-9', 2 }, { 'ammo-9', 5 } }, 2)
    local s = assert(begin(1, 'box', 1)) advance(2000) assert(finish(1, s.id, true))
    assert(inv.items[1].count == 1 and inv.items[2].count == 40 and total(inv) == 75)
end)
check('partial cancellation keeps exactly completed insertions', function()
    local inv = reset({ { 'ammo-9', 35 }, { mag, 1 } })
    local weight = inv.weight
    local s = assert(begin(1, 'fill', 1, 2))
    advance(449) assert(inv.items[2].metadata.ammo == 0)
    advance(901) assert(inv.items[2].metadata.ammo == 3)
    assert(finish(1, s.id, false)) advance(10000)
    assert(inv.items[1].count == 32 and inv.items[2].metadata.ammo == 3)
    assert(total(inv) == 35 and inv.weight == weight)
end)
check('capacity limits filling and leaves unused loose rounds', function()
    local inv = reset({ { 'ammo-9', 35 }, { mag, 1, { ammo = 10 } } })
    local s = assert(begin(1, 'fill', 1, 2)) assert(s.duration == 900)
    advance(900) assert(finish(1, s.id, true))
    assert(inv.items[1].count == 33 and inv.items[2].metadata.ammo == 12 and total(inv) == 45)
    assert(not begin(1, 'fill', 1, 2))
end)
check('using the last loose round safely removes its slot', function()
    local inv = reset({ { 'ammo-9', 1 }, { mag, 1 } })
    local s = assert(begin(1, 'fill', 1, 2)) advance(450) assert(finish(1, s.id, true))
    assert(not inv.items[1] and inv.items[2].metadata.ammo == 1)
end)
check('wrong caliber, special rounds and invalid amounts are rejected', function()
    reset({ { 'ammo-45', 35 }, { mag, 1 } }) assert(not begin(1, 'fill', 1, 2))
    reset({ { 'ammo-9', 35, { type = 'tracer' } }, { mag, 1 } }) assert(not begin(1, 'fill', 1, 2))
    reset({ { 'ammo-9', 35 }, { mag, 1 } })
    assert(not begin(1, 'fill', 1, 2, -1)) assert(not begin(1, 'fill', 1, 2, 0/0))
end)
check('parallel requests, changed slots and death cannot duplicate rounds', function()
    local inv = reset({ { 'ammo-9', 35 }, { mag, 1 } })
    assert(begin(1, 'fill', 1, 2)) assert(not begin(1, 'fill', 1, 2))
    inv.items[2] = slot(mag, 1, {}, 2) advance(450)
    assert(total(inv) == 35 and inv.items[2].metadata.ammo == 0)
    assert(begin(1, 'fill', 1, 2)) alive = false advance(450)
    assert(total(inv) == 35 and not inv.magazineAction)
end)
check('in-flight inventory operations prevent a magazine action from starting', function()
    reset({ { 'ammo-9', 35 }, { mag, 1 } })
    do
        local lock <close> = require('modules.locks')({ 'inventory-1:slot-2' })
        assert(lock and not begin(1, 'fill', 1, 2))
    end
    assert(begin(1, 'fill', 1, 2))
end)
check('reload selects fullest magazine, returns old rounds and preserves metadata', function()
    local inv = reset({ { 'WEAPON_COMBATPISTOL', 1, { ammo = 4, durability = 95, serial = 'KEEP' } },
        { mag, 1, { ammo = 6 } }, { mag, 1, { ammo = 12, label = 'Personlig magasin' } } })
    inv.weapon = 1
    local s = assert(begin(1, 'reload')) assert(s.slots[1] == 3)
    advance(2200) assert(finish(1, s.id, true))
    assert(inv.items[1].metadata.ammo == 12 and inv.items[3].metadata.ammo == 4)
    assert(inv.items[1].metadata.serial == 'KEEP' and total(inv) == 22)
    local s2 = assert(begin(1, 'reload')) advance(2200) assert(finish(1, s2.id, true))
    assert(inv.items[2].metadata.ammo == 12 and inv.items[2].metadata.label == 'Personlig magasin')
    assert(total(inv) == 22)
end)
check('first reload installs one magazine; later swaps retain the empty magazine', function()
    local inv = reset({ { 'WEAPON_COMBATPISTOL', 1, { ammo = 0, durability = 100 } },
        { mag, 1, { ammo = 12 } }, { mag, 1, { ammo = 6 } } })
    inv.weapon = 1
    local weight = inv.weight
    local s = assert(begin(1, 'reload')) advance(2200) assert(finish(1, s.id, true))
    assert(not inv.items[2] and total(inv) == 18 and inv.weight == weight)
    inv.items[1].metadata.ammo = 0 -- simulate all 12 shots
    inv.items[1].weight = Inventory.SlotWeight(items.WEAPON_COMBATPISTOL, inv.items[1])
    inv.weight = inv.items[1].weight + inv.items[3].weight
    s = assert(begin(1, 'reload')) advance(2200) assert(finish(1, s.id, true))
    assert(inv.items[3].metadata.ammo == 0 and total(inv) == 6)
end)
check('cancelled reload leaves both inventories unchanged', function()
    local inv = reset({ { 'WEAPON_COMBATPISTOL', 1, { ammo = 4, durability = 100 } }, { mag, 1, { ammo = 12 } } })
    inv.weapon = 1
    local s = assert(begin(1, 'reload')) advance(1000) assert(finish(1, s.id, false))
    assert(inv.items[1].metadata.ammo == 4 and inv.items[2].metadata.ammo == 12 and total(inv) == 16)
end)
check('disconnect and expired actions release their locks', function()
    local inv = reset({ { 'ammo-9', 35 }, { mag, 1 } })
    assert(begin(1, 'fill', 1, 2)) advance(900)
    source = 1 events.playerDropped() advance(10000)
    assert(inv.items[2].metadata.ammo == 2 and not inv.magazineAction and total(inv) == 35)
    reset({ { 'box_ammo-9', 1 } }) assert(begin(1, 'box', 1)) advance(7000)
    assert(not players[1].magazineAction and total(players[1]) == 35)
end)
check('all enabled detachable weapons and shop entries have valid items', function()
    shared = { police = { police = 0 } } vec3 = function(...) return { ... } end
    vector3 = vec3 vec4 = vec3 vector4 = vec3
    local shops = lib.load('data.shops')
    local found, count = {}, 0
    for _, item in ipairs(shops.PoliceArmoury.inventory) do
        if M.magazines[item.name] then assert(item.metadata.ammo == 0) found[item.name] = true end
        if item.name == 'ammo-9' then error('Police armoury still sells loose 9mm') end
    end
    for name, def in pairs(M.magazines) do assert(items[def.ammo]) count = count + 1 end
    assert(count == 21)
    -- Police armoury stocks only service-weapon magazines (MP5 + Combat Pistol) and their 9mm box.
    local police = { magazine_smg = true, magazine_combatpistol = true }
    for name in pairs(M.magazines) do assert(not found[name] == not police[name], name) end
    local boxes = {}
    for _, item in ipairs(shops.PoliceArmoury.inventory) do
        if M.boxes[item.name] then boxes[#boxes + 1] = item.name end
    end
    assert(#boxes == 1 and boxes[1] == 'box_ammo-9')
end)
-- Exercise the existing weapon callbacks as well, including the integration guards and persistence.
local file = assert(io.open('modules/inventory/server.lua', 'r'))
local inventorySource = file:read('*a') file:close()
local start = assert(inventorySource:find('local function updateWeapon', 1, true))
local last = assert(inventorySource:find('local function checkStashProperties', start, true))
local weaponCallbacks = inventorySource:sub(start, last - 1):gsub('`([^`]+)`', '0')
RegisterServerEvent = RegisterNetEvent
assert(load(weaponCallbacks, '@weapon-callbacks', 't', setmetatable({
    Inventory = Inventory, Items = function(name) return items[name] end,
}, { __index = _G })))()
local updateWeapon = callbacks['ox_inventory:updateWeapon']
items.WEAPON_COMBATPISTOL.weapon = true
check('real weapon callback rejects direct loose-ammo loading for managed weapons', function()
    local inv = reset({ { 'WEAPON_COMBATPISTOL', 1, { ammo = 3, durability = 100 } }, { 'ammo-9', 35 } })
    inv.weapon = 1
    assert(not updateWeapon(1, 'load', 12)) assert(total(inv) == 38)
end)
check('real shot callback persists ammo consumption and correct weight', function()
    local inv = reset({ { 'WEAPON_COMBATPISTOL', 1, { ammo = 12, durability = 100 } } })
    inv.weapon = 1
    local initialWeight = inv.weight
    assert(updateWeapon(1, 'ammo', 5))
    assert(inv.changed and inv.items[1].metadata.ammo == 5)
    assert(inv.weight == initialWeight - 7 * items['ammo-9'].weight)
    updateWeapon(1, 'ammo', 12) assert(inv.items[1].metadata.ammo == 5)
    assert(not updateWeapon(1, 'ammo', 0/0)) assert(not updateWeapon(1, 'ammo', '5'))
end)
function Inventory.AddItem(inv, name, count, metadata)
    local index
    for i = 1, inv.slots do if not inv.items[i] then index = i break end end
    if not index then return false end
    inv.items[index] = slot(name, count, metadata or {}, index)
    inv.weight = inv.weight + inv.items[index].weight
    return true
end
check('real unload callback conserves rounds and weight', function()
    local inv = reset({ { mag, 1, { ammo = 12 } } })
    local initialWeight = inv.weight
    assert(callbacks['ox_inventory:removeAmmoFromWeapon'](1, 1))
    assert(total(inv) == 12 and inv.items[1].metadata.ammo == 0 and inv.weight == initialWeight)
end)
check('removing ammo from a magazine weapon ejects the magazine with its rounds', function()
    local loaded = { name = mag, metadata = { serial = 'MAG1' } }
    local inv = reset({ { 'WEAPON_COMBATPISTOL', 1, { ammo = 7, durability = 100, loadedMagazine = loaded } } })
    local initialWeight = inv.weight
    assert(callbacks['ox_inventory:removeAmmoFromWeapon'](1, 1))
    local weapon, ejected = inv.items[1], inv.items[2]
    assert(weapon.metadata.ammo == 0 and not weapon.metadata.loadedMagazine)
    assert(ejected.name == mag and ejected.metadata.ammo == 7 and ejected.metadata.serial == 'MAG1')
    assert(total(inv) == 7 and inv.weight == initialWeight)
    -- An empty magazine still comes out; legacy surplus above capacity returns as loose rounds.
    inv = reset({ { 'WEAPON_COMBATPISTOL', 1, { ammo = 0, durability = 100, loadedMagazine = loaded } } })
    assert(callbacks['ox_inventory:removeAmmoFromWeapon'](1, 1) and inv.items[2].metadata.ammo == 0)
    inv = reset({ { 'WEAPON_COMBATPISTOL', 1, { ammo = 20, durability = 100 } } })
    assert(callbacks['ox_inventory:removeAmmoFromWeapon'](1, 1) and total(inv) == 20)
    assert(inv.items[2].metadata.ammo == 12 and inv.items[3].name == 'ammo-9' and inv.items[3].count == 8)
    -- No free slot: nothing changes.
    inv = reset({ { 'WEAPON_COMBATPISTOL', 1, { ammo = 7, durability = 100, loadedMagazine = loaded } } }, 1)
    assert(not callbacks['ox_inventory:removeAmmoFromWeapon'](1, 1) and inv.items[1].metadata.ammo == 7)
end)
print(('All %d magazine tests passed.'):format(tests))
