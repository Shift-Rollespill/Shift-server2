-- Atferdstester for shift_hacking sin server (varme, VPN, ladninger, mål, appens tilstand,
-- /breach-kommandoen). Kjøres fra ressursmappen:  lua tests/server_test.lua
local checks = 0
local function check(v, msg) checks = checks + 1; assert(v, msg) end
local function eq(a, b, msg) check(a == b, (msg or '') .. ': ' .. tostring(a) .. ' ~= ' .. tostring(b)) end

local V = {}
V.__sub = function(a, b) return setmetatable({ x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }, V) end
V.__len = function(a) return math.sqrt(a.x * a.x + a.y * a.y + a.z * a.z) end
function vec3(x, y, z) return setmetatable({ x = x, y = y, z = z }, V) end

local realTime = os.time
local now = 1800000000
os.time = function(t) if t then return realTime(t) end return now end
function joaat(s) local h = 0 for i = 1, #s do h = (h * 31 + s:byte(i)) & 0xFFFFFFFF end return h end
function GetCurrentResourceName() return 'shift_hacking' end
function GetInvokingResource() return 'test' end
function GetResourceState() return 'started' end
function GetPlayerPed(src) return 'ped' .. src end
function GetEntityCoords() return vec3(0, 0, 0) end
function CreateThread() end
function Wait() end

local handlers, callbacks, commands, dispatches, notifies = {}, {}, {}, {}, {}
function AddEventHandler(name, fn) handlers[name] = fn end
function TriggerEvent(name, data) if name == 'ps-dispatch:server:notify' then dispatches[#dispatches + 1] = data end end
function TriggerClientEvent(name, src, data) if name == 'ox_lib:notify' then notifies[#notifies + 1] = data end end
lib = { callback = { register = function(n, f) callbacks[n] = f end }, addCommand = function(n, _, f) commands[n] = f end }
local exportsDef = {}
local realExports = {}
-- exports('Navn', fn) i ressursen; exports.shift_fruitos:... for fruitos
exports = setmetatable({}, { __call = function(_, name, fn) exportsDef[name] = fn end, __index = function(_, k) return realExports[k] end })

-- ---- shift_fruitos i minnet
local machines = {
    [1] = { id = 1, coords = vec3(0, 0, 0), portable = true, meta = { label = 'Test', serial = 'X1', ports = {} } },
    [2] = { id = 2, coords = vec3(0, 0, 0), portable = false, meta = nil },
}
local copy
copy = function(t) local out = {} for k, v in pairs(t) do out[k] = type(v) == 'table' and copy(v) or v end return out end
local syncs = 0
realExports.shift_fruitos = {
    GetMachine = function(_, id) local m = machines[id] if not m then return nil end return { id = m.id, coords = m.coords, portable = m.meta ~= nil, meta = m.meta and copy(m.meta) or nil } end,
    SetMachineMeta = function(_, id, meta, sync) machines[id].meta = meta if sync then syncs = syncs + 1 end return true end,
    PlayerHasApp = function(_, src) if src == 5 then return true, 1 end return false end,
    FindPortable = function() return 1 end,
}

local f = io.open('config.lua'); local src = f:read('a'); f:close()
assert(load(src, '@config.lua'))()
dofile('server/main.lua')

local function setPort(i, name, md) machines[1].meta.ports[tostring(i)] = { name = name, metadata = md or {} } end

-- ================================================================ ladninger
eq(exportsDef.UseCharge(1), false, 'ingen USB i porten')
setPort(1, 'usb_breach', { charges = 2 })
local ok, left = exportsDef.UseCharge(1)
check(ok, 'ladning brukt')
eq(left, 1, 'en igjen')
eq(machines[1].meta.ports['1'].metadata.charges, 1, 'lagret i metadata')
eq(syncs, 1, 'portmenyen synkroniseres')
exportsDef.UseCharge(1)
ok = exportsDef.UseCharge(1)
eq(ok, false, 'tom USB gir ingen ladning')
eq(exportsDef.UseCharge(2), false, 'ikke bærbar laptop')
eq(exportsDef.UseCharge(99), false, 'ukjent maskin')

-- ================================================================ varme
eq(exportsDef.AddHeat(2, 10), nil, 'bare bærbare laptoper har varme')
local h = exportsDef.AddHeat(1, 20, 'Hack')
eq(h, 20, 'varme uten VPN')
h = exportsDef.AddHeat(1, -50)
eq(h, 20, 'negativ varme gir ingenting')
now = now + 3600
eq(math.floor(exportsDef.GetHeat(1)), 20 - Config.Heat.decayPerHour, 'varmen faller over tid')
h = exportsDef.AddHeat(1, 1000)
eq(h, Config.Heat.max, 'varmen har tak')
eq(#dispatches, 1, 'politiet varslet ved alertAt')
exportsDef.AddHeat(1, 10)
eq(#dispatches, 1, 'varsel-pause (cooldown)')
now = now + Config.Heat.alertCooldown + 1
exportsDef.AddHeat(1, 50)
eq(#dispatches, 2, 'nytt varsel etter pausen')
eq(dispatches[1].jobs[1], 'police', 'varsel til politiet')

-- VPN demper og slites
machines[1].meta.heat, machines[1].meta.alertAt = 0, nil
setPort(2, 'usb_vpn', { life = 100 })
h = exportsDef.AddHeat(1, 50)
eq(h, 50 * Config.Vpn.heatFactor, 'VPN demper varmen')
eq(machines[1].meta.ports['2'].metadata.life, 100 - Config.Vpn.wearPerHack, 'VPN slites')
machines[1].meta.ports['2'].metadata.life = 5
exportsDef.AddHeat(1, 10)
eq(machines[1].meta.ports['2'].metadata.life, 0, 'VPN utbrent')
machines[1].meta.heat = 0
h = exportsDef.AddHeat(1, 10)
eq(h, 10, 'utbrent VPN demper ikke')
check(#machines[1].meta.log <= Config.LogLength, 'loggen har tak')

-- ================================================================ mål
check(exportsDef.RegisterTarget('butikk1', { coords = vec3(1, 1, 1), security = 99 }), 'mål registrert')
eq(exportsDef.RegisterTarget(5, { coords = vec3(1, 1, 1) }), false, 'ugyldig id')
eq(exportsDef.RegisterTarget('x', {}), false, 'mangler koordinater')
local st = callbacks['shift_hacking:getState'](5)
eq(#st.targets, 1, 'målet er innen rekkevidde')
eq(st.targets[1].security, 5, 'sikkerhet begrenses til 5')
eq(callbacks['shift_hacking:getState'](6), nil, 'uten laptop-sesjon: ingen tilstand')
handlers['onResourceStop']('test')
eq(#callbacks['shift_hacking:getState'](5).targets, 0, 'mål fjernes når ressursen stopper')

-- ================================================================ /breach (admin) mot ikke-bærbar maskin
FindPortableReturn = nil
realExports.shift_fruitos.FindPortable = function() return 2 end
commands.breach(7, { action = 'varme', value = 50 })
eq(notifies[#notifies].type, 'error', 'ikke-bærbar maskin gir feilmelding i stedet for krasj')
realExports.shift_fruitos.FindPortable = function() return 1 end
commands.breach(7, { action = 'varme', value = 500 })
eq(machines[1].meta.heat, Config.Heat.max, 'admin-varme begrenses til maks')

print(('shift_hacking: %d sjekker ok'):format(checks))
