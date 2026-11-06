--[[
    Ytelsesharness for tegne-/damptråden i client/cooking_meth.lua.

        lua tests/ytelse_meth.lua <fil> <scenario>

    Scenarioer (60 s, 60 fps, spilleren 1,5 m fra gryta):
      tom     - grytene står ute, men ingenting i gryta (ingen tekst)
      koker   - gryta koker, tekst over gryta og damp
      brett   - brettet kjøles, tekst over brettet
    Skriver native-kall per sekund og et spor (tekst + posisjon per bilde,
    damp-verdien) som skal være likt mellom gammel og ny fil.
--]]
local file, scenario = assert(arg[1]), arg[2] or 'koker'

local V3 = {}
local function vec3(x, y, z) return setmetatable({ x = x + 0.0, y = y + 0.0, z = (z or 0) + 0.0 }, V3) end
V3.__add = function(a, b) return vec3(a.x + b.x, a.y + b.y, a.z + b.z) end
V3.__sub = function(a, b) return vec3(a.x - b.x, a.y - b.y, a.z - b.z) end
V3.__mul = function(a, b) if type(a) == 'number' then a, b = b, a end return vec3(a.x * b, a.y * b, a.z * b) end
V3.__len = function(a) return math.sqrt(a.x * a.x + a.y * a.y + a.z * a.z) end
_G.vec3, _G.vector3 = vec3, vec3
_G.vec2 = function(x, y) return { x = x, y = y } end

local now, threads = 0, {}
local function spawn(fn, d) threads[#threads + 1] = { co = coroutine.create(fn), wake = now + (d or 0) } end
_G.CreateThread = function(fn) spawn(fn) end
_G.SetTimeout = function(ms, fn) spawn(fn, ms) end
_G.Wait = function(ms) coroutine.yield(ms or 0) end
local function step()
    local list = threads
    threads = {}
    for _, t in ipairs(list) do
        if t.wake <= now then
            local ok, ms = coroutine.resume(t.co)
            if not ok then error(debug.traceback(t.co, ms)) end
            if coroutine.status(t.co) ~= 'dead' then t.wake = now + math.max(ms or 0, 1) threads[#threads + 1] = t end
        else threads[#threads + 1] = t end
    end
end

local counts, total = {}, 0
local trace = {}
local ents, nextId = {}, 100
local PED = 1
ents[PED] = { pos = vec3(0, 0, 0) }
local N = {}
N.GetGameTimer = function() return now end
N.GetEntityCoords = function(e) return ents[e] and ents[e].pos or vec3(0, 0, 0) end
N.CreateObjectNoOffset = function(_, x, y, z) nextId = nextId + 1 ents[nextId] = { pos = vec3(x, y, z) } return nextId end
N.CreateObject = N.CreateObjectNoOffset
N.DoesEntityExist = function(e) return ents[e] ~= nil end
N.DeleteEntity = function(e) ents[e] = nil end
N.IsModelInCdimage = function() return true end
N.HasModelLoaded = function() return true end
N.GetModelDimensions = function() return vec3(-0.5, -0.3, 0.0), vec3(0.5, 0.3, 0.8) end
N.World3dToScreen2d = function(x, y, z) trace[#trace + 1] = ('%d draw %.3f %.3f %.3f'):format(now, x, y, z) return true, 0.5, 0.5 end
N.AddTextComponentSubstringPlayerName = function(t) trace[#trace + 1] = ('%d text %s'):format(now, t) end
N.GetPedDrawableVariation = function() return 0 end
N.DoesAnimDictExist = function() return true end
for k, fn in pairs(N) do _G[k] = function(...) total = total + 1 counts[k] = (counts[k] or 0) + 1 return fn(...) end end
setmetatable(_G, { __index = function(_, k)
    if type(k) == 'string' and k:match('^[A-Z]') then
        local f = function() total = total + 1 counts[k] = (counts[k] or 0) + 1 end
        rawset(_G, k, f) return f
    end
end })

local handlers = {}
_G.RegisterNetEvent = function(n, f) handlers[n] = f end
_G.AddEventHandler = function() end
_G.RegisterCommand = function() end
_G.exports = setmetatable({}, { __call = function() end, __index = function() return setmetatable({}, { __index = function() return function() return 0 end end }) end })
_G.LocalPlayer = { state = { isLoggedIn = true } }
_G.cache = { ped = PED }
local stationsInit = { { id = 1, coords = vec3(10, 10, 0), heading = 0.0, pots = true, kind = 'fixed' } }
_G.lib = {
    notify = function() end, requestModel = function() end, requestAnimDict = function() end, requestNamedPtfxAsset = function() end,
    callback = { await = function(n) if n == 'shift_drugs:server:methInit' then return { stations = stationsInit, locations = { tanks = {}, pickups = {} } } end end },
    progressActive = function() return false end, cancelProgress = function() end,
}
-- Config
_G.Config = {}
do
    local src = io.open('config/config_meth.lua'):read('a'):gsub('`([%w_]+)`', '1')
    load(src, '@config_meth')()
end
Config.Meth.kit = {}
Config.Meth.battery = Config.Meth.battery or { wrecks = {} }

local src = io.open(file):read('a'):gsub('`([%w_]+)`', '1')
load(src, '@' .. file)()

local function run(ms) local stop = now + ms while now < stop do step() now = now + 16 end end
ents[PED].pos = vec3(10, 11.5, 0)
run(3000) -- init + spawn
if scenario == 'koker' then
    handlers['shift_drugs:client:methStation'](1, { id = 1, coords = vec3(10, 10, 0), heading = 0.0, pots = true, hasPot = true, cooking = true, kind = 'fixed' })
    handlers['shift_drugs:client:methState'](1, { stage = 'raw', progress = 42, stirIn = 9 })
elseif scenario == 'brett' then
    handlers['shift_drugs:client:methStation'](1, { id = 1, coords = vec3(10, 10, 0), heading = 0.0, pots = true, tray = { left = 30, hits = 0 }, kind = 'fixed' })
end
total, counts, trace = 0, {}, {}
run(60000)
local top = {}
for k, v in pairs(counts) do top[#top + 1] = { k, v } end
table.sort(top, function(a, b) return a[2] > b[2] end)
local t = {}
for i = 1, math.min(6, #top) do t[#t + 1] = top[i][1] .. '=' .. top[i][2] end
print(('%s: natives=%d (%.0f/s)  %s'):format(scenario, total, total / 60, table.concat(t, ', ')))
local out = os.getenv('TRACE_OUT')
if out then local f = io.open(out, 'wb') for _, l in ipairs(trace) do f:write(l, '\n') end f:close() end
