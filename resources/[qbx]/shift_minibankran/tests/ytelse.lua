--[[
    Ytelsesharness for shift_minibankran (klient). Kjøres med Lua 5.4:

        lua tests/ytelse.lua <ressursmappe> [scenario]

    Laster klientfilene med stubber for FiveM-natives, kjører en virtuell
    klokke (60 fps) og teller native-kall. Scenarioer:
      idle      - står ved minibanken i 60 s (ox_target kjører canInteract hvert 150. ms)
      robber    - drill-ranet fra start til alle sedlene er sprutet (raneren selv)
      bystander - minibanken åpnes 80 m unna (en tilfeldig spiller i nærheten)
    Skriver en linje med tall + en spor-fil (trace) som sammenlignes mellom
    gammel og ny kode.
--]]

local dir = assert(arg[1], 'bruk: lua tests/ytelse.lua <ressursmappe> [scenario]')
local scenario = arg[2] or 'robber'

---------------------------------------------------------------------------
-- Vektorer
---------------------------------------------------------------------------
local V3, V2 = {}, {}
local function vec3(x, y, z) return setmetatable({ x = x + 0.0, y = y + 0.0, z = (z or 0) + 0.0 }, V3) end
local function vec2(x, y) return setmetatable({ x = x + 0.0, y = y + 0.0 }, V2) end
V3.__add = function(a, b) return vec3(a.x + b.x, a.y + b.y, a.z + b.z) end
V3.__sub = function(a, b) return vec3(a.x - b.x, a.y - b.y, a.z - b.z) end
V3.__mul = function(a, b)
    if type(a) == 'number' then return vec3(b.x * a, b.y * a, b.z * a) end
    return vec3(a.x * b, a.y * b, a.z * b)
end
V3.__div = function(a, b) return vec3(a.x / b, a.y / b, a.z / b) end
V3.__unm = function(a) return vec3(-a.x, -a.y, -a.z) end
V3.__len = function(a) return math.sqrt(a.x * a.x + a.y * a.y + a.z * a.z) end
V3.__index = function(t, k) if k == 'xy' then return vec2(t.x, t.y) end end
V2.__sub = function(a, b) return vec2(a.x - b.x, a.y - b.y) end
V2.__len = function(a) return math.sqrt(a.x * a.x + a.y * a.y) end
_G.vec3, _G.vec2, _G.vector3 = vec3, vec2, vec3
_G.norm = function(v) local l = #v return l > 0 and v / l or v end

---------------------------------------------------------------------------
-- Planlegger (virtuell tid)
---------------------------------------------------------------------------
local now = 0
local threads = {}
local stats = { natives = 0, byName = {}, setTimeout = 0, threads = 0, globalReads = 0, nui = 0 }
local function spawn(fn, delay)
    stats.threads = stats.threads + 1
    threads[#threads + 1] = { co = coroutine.create(fn), wake = now + (delay or 0) }
end
_G.CreateThread = function(fn) spawn(fn, 0) end
_G.SetTimeout = function(ms, fn) stats.setTimeout = stats.setTimeout + 1 spawn(fn, ms) end
_G.Wait = function(ms) coroutine.yield(ms or 0) end
_G.Citizen = { CreateThread = _G.CreateThread, Wait = _G.Wait, SetTimeout = _G.SetTimeout }

local function step()
    local list = threads
    threads = {}
    for _, t in ipairs(list) do
        if t.wake <= now then
            local ok, ms = coroutine.resume(t.co)
            if not ok then error(debug.traceback(t.co, ms)) end
            if coroutine.status(t.co) ~= 'dead' then
                t.wake = now + math.max(ms or 0, 1)
                threads[#threads + 1] = t
            end
        else
            threads[#threads + 1] = t
        end
    end
end

---------------------------------------------------------------------------
-- Verden
---------------------------------------------------------------------------
local function joaat(s)
    local h = 0
    for i = 1, #s do
        h = (h + s:byte(i)) & 0xFFFFFFFF
        h = (h + (h << 10)) & 0xFFFFFFFF
        h = h ~ (h >> 6)
    end
    h = (h + (h << 3)) & 0xFFFFFFFF
    h = h ~ (h >> 11)
    h = (h + (h << 15)) & 0xFFFFFFFF
    return h
end
_G.joaat, _G.GetHashKey = joaat, joaat

local ATM_MODEL = joaat('prop_atm_01')
local NOTE_MODEL = joaat('prop_cash_note_01')
local ents = {}       -- [id] = { model, pos, alive, born }
local nextId = 5000
local PED = 1
ents[PED] = { model = 0, pos = vec3(0, 0, 30), alive = true }
local ATM = 1000
ents[ATM] = { model = ATM_MODEL, pos = vec3(100, 200, 30), alive = true, heading = 0.0 }

local live, maxLive = 0, 0
local trace = {}      -- likhetsspor
local noteLife = {}   -- [obj] = sist skutt ut
local lifetimes = {}
local function T(...)
    local a = table.pack(...)
    for i = 1, a.n do local v = a[i] if type(v) == 'table' then a[i] = ('%.2f,%.2f,%.2f'):format(v.x or 0, v.y or 0, v.z or 0) else a[i] = tostring(v) end end
    trace[#trace + 1] = table.concat(a, ' ', 1, a.n)
end
local function r(n) return ('%.3f'):format(n) end

local function newEntity(model, x, y, z)
    nextId = nextId + 1
    ents[nextId] = { model = model, pos = vec3(x, y, z), alive = true }
    if model == NOTE_MODEL then live = live + 1 if live > maxLive then maxLive = live end end
    return nextId
end

local N = {} -- overstyrte natives
N.GetGameTimer = function() return now end
N.PlayerPedId = function() return PED end
N.GetEntityCoords = function(e) local x = ents[e] return x and x.pos or vec3(0, 0, 0) end
N.DoesEntityExist = function(e) return ents[e] ~= nil and ents[e].alive end
N.CreateObjectNoOffset = function(m, x, y, z) return newEntity(m, x, y, z) end
N.CreateObject = N.CreateObjectNoOffset
N.DeleteEntity = function(e)
    local x = ents[e]
    if x and x.alive then
        x.alive = false
        if x.model == NOTE_MODEL then
            live = live - 1
            if noteLife[e] then lifetimes[#lifetimes + 1] = now - noteLife[e] noteLife[e] = nil end
        end
    end
end
N.SetEntityCoordsNoOffset = function(e, x, y, z)
    local o = ents[e]
    if o then
        if o.model == NOTE_MODEL and noteLife[e] then lifetimes[#lifetimes + 1] = now - noteLife[e] noteLife[e] = nil end
        o.pos = vec3(x, y, z)
    end
end
N.SetEntityCoords = N.SetEntityCoordsNoOffset
N.SetEntityVelocity = function(e, x, y, z)
    if ents[e] and ents[e].model == NOTE_MODEL then
        noteLife[e] = now
        T('note', now, r(x), r(y), r(z))
    end
end
N.SetEntityRotation = function(e, x, y, z) if ents[e] and ents[e].model == NOTE_MODEL then T('rot', now, r(x), r(y), r(z)) end end
N.GetEntityModel = function(e) return ents[e] and ents[e].model or 0 end
N.GetEntityHeading = function(e) return ents[e] and ents[e].heading or 0.0 end
N.GetEntityRotation = function() return vec3(0, 0, 0) end
N.GetEntityForwardVector = function() return vec3(0, 1, 0) end
N.GetOffsetFromEntityInWorldCoords = function(e, x, y, z) local p = ents[e] and ents[e].pos or vec3(0, 0, 0) return vec3(p.x + x, p.y + y, p.z + z) end
N.GetModelDimensions = function(m)
    if m == ATM_MODEL then return vec3(-0.4, -0.3, 0.0), vec3(0.4, 0.3, 2.0) end
    return vec3(-0.05, -0.05, -0.02), vec3(0.05, 0.05, 0.02)
end
N.GetClosestObjectOfType = function(x, y, z, radius, model)
    if model ~= ATM_MODEL then return 0 end
    return #(ents[ATM].pos - vec3(x, y, z)) <= radius and ATM or 0
end
N.GetPedBoneCoords = function() return ents[PED].pos + vec3(0, 0.3, 1.2) end
N.GetGroundZFor_3dCoord = function() return true, 30.0 end
N.StartExpensiveSynchronousShapeTestLosProbe = function() return 1 end
N.GetShapeTestResult = function() return 2, 1, vec3(0, 0, 30.0) end
N.GetActiveScreenResolution = function() return 1920, 1080 end
N.GetAnimDuration = function() return 1.0 end
N.GetHeadingFromVector_2d = function(x, y) return math.deg(math.atan(y, x)) end
N.IsModelInCdimage = function() return true end
N.IsModelValid = function() return true end
N.HasModelLoaded = function() return true end
N.HasAnimDictLoaded = function() return true end
N.DoesAnimDictExist = function() return true end
N.IsEntityPlayingAnim = function() return true end
N.IsPedHuman = function() return true end
N.GetSoundId = function() return 7 end
N.HasEntityClearLosToEntity = function() return true end
N.GetClockHours = function() return 12 end
N.IsSphereVisible = function() return os.getenv('LOOK_AWAY') == nil end
N.NetworkGetEntityIsNetworked = function() return false end
local polys = 0
N.DrawPoly = function(...)
    polys = polys + 1
    if polys <= 200 then local a = { ... } for i = 1, #a do a[i] = r(a[i]) end T('poly', table.concat(a, ' ')) end
end
N.GetPlayerFromServerId = function(src) return src end
N.GetPlayerPed = function(p) if p == 7 then ents[7777] = ents[7777] or { model = 0, pos = ents[ATM].pos + vec3(0, 1, 0), alive = true } return 7777 end return 0 end
N.GetPedBoneIndex = function() return 1 end
N.AttachEntityToEntity = function(a, b) T('attach', ents[a] and ents[a].model or 0, b) end
N.PlaySoundFromEntity = function(id, name, e, set, net) T('sound', name, tostring(net)) end
N.StopSound = function() T('stopsound') end
N.GetGamePool = function()
    local list = {}
    for i = 1, 25 do
        local id = 9000 + i
        if not ents[id] then
            local a = i * 0.7
            ents[id] = { model = 0, pos = ents[ATM].pos + vec3(math.cos(a) * (3 + i % 13), math.sin(a) * (3 + i % 13), 0), alive = true }
        end
        list[i] = id
    end
    return list
end
N.GetEntityForwardVector = function(e) if e and e > 9000 then return vec3(math.cos(e), math.sin(e), 0) end return vec3(0, 1, 0) end

-- Tastetrykk: E hvert 6. bilde (100 ms) mens det drilles.
local tapping = false
local frame = 0
N.IsControlJustPressed = function(_, c) return c == 38 and tapping and frame % 6 == 0 end
N.IsDisabledControlJustPressed = function() return false end

local function count(name)
    stats.natives = stats.natives + 1
    stats.byName[name] = (stats.byName[name] or 0) + 1
end
for name, fn in pairs(N) do
    _G[name] = function(...) count(name) return fn(...) end
end
_G.SendNUIMessage = function(m) stats.nui = stats.nui + 1 count('SendNUIMessage') if m.action == 'ring' and m.sweep then T('ring', r(m.sweep), m.done or '') end end
_G.SendDuiMessage = function() count('SendDuiMessage') end
setmetatable(_G, {
    __index = function(_, k)
        if type(k) == 'string' and k:match('^[A-Z]') then
            local fn = function() count(k) return nil end
            if k:match('^Is') or k:match('^Has') then fn = function() count(k) return false end end
            rawset(_G, k, fn)
            return fn
        end
    end,
})

---------------------------------------------------------------------------
-- FiveM / ox_lib-miljø
---------------------------------------------------------------------------
local handlers = {}
_G.RegisterNetEvent = function(name, fn) if fn then handlers[name] = fn end end
_G.AddEventHandler = function(name, fn) handlers[name] = handlers[name] or fn if name == 'onClientResourceStart' then handlers.__start = fn end end
_G.TriggerEvent = function(name, ...) local a = table.pack(...) spawn(function() handlers[name](table.unpack(a, 1, a.n)) end) end
local serverEvents = {}
_G.TriggerServerEvent = function(name, ...) T('server', name, now) serverEvents[#serverEvents + 1] = name end
_G.RegisterCommand = function() end
_G.AddStateBagChangeHandler = function(key, bag, fn) handlers['sb:' .. key] = fn end
local globalStore = { shiftMinibankLocked = {} }
_G.GlobalState = setmetatable({}, { __index = function(_, k) stats.globalReads = stats.globalReads + 1 return globalStore[k] end })
_G.LocalPlayer = { state = {} }
_G.json = { encode = function() return '{}' end }
_G.cache = { ped = PED, resource = 'shift_minibankran', vehicle = false, serverId = 1 }
_G.locale = function(k) return k end
_G.msgpack = { pack = function(x) return x end, unpack = function(x) return x end }

local zones, zoneId = {}, 0
local exportsOwn = {}
local resExports = {
    ox_target = {
        addSphereZone = function(_, z) zoneId = zoneId + 1 zones[zoneId] = z T('zone+', zoneId, r(z.coords.x), r(z.coords.y), r(z.coords.z), z.options[1].name) return zoneId end,
        removeZone = function(_, id) zones[id] = nil T('zone-', id) end,
        addLocalEntity = function() end,
        removeLocalEntity = function() end,
    },
    ox_inventory = { Search = function() return 1 end },
    qbx_core = { GetPlayerData = function() return {} end },
}
_G.exports = setmetatable({}, {
    __call = function(_, name, fn) exportsOwn[name] = fn end,
    __index = function(_, res) return resExports[res] or setmetatable({}, { __index = function() return function() end end }) end,
})

local responses = {}
_G.lib = {
    notify = function() end,
    print = { info = function() end, warn = function() end },
    requestModel = function(m) if HasModelLoaded(m) then return m end RequestModel(m) return m end,
    requestAnimDict = function(d) if HasAnimDictLoaded(d) then return d end RequestAnimDict(d) return d end,
    callback = { await = function(name, _, ...) T('cb', name, now, ...) local f = responses[name] return f and f(...) end },
    progressBar = function() return true end,
}

---------------------------------------------------------------------------
-- Last ressursen
---------------------------------------------------------------------------
local function load(rel)
    local f = assert(io.open(dir .. '/' .. rel, 'rb'))
    local src = f:read('a')
    f:close()
    src = src:gsub('`([%w_]+)`', function(n) return tostring(joaat(n)) end)
    assert(load and _G.load)(src, '@' .. rel)()
end
for _, rel in ipairs({ 'shared/config.lua', 'shared/util.lua', 'client/state.lua', 'client/keyhint.lua',
    'client/dispatch.lua', 'client/witness.lua', 'client/minigame.lua', 'client/visual.lua',
    'client/props.lua', 'client/main.lua' }) do
    load(rel)
    if rel == 'shared/config.lua' and os.getenv('FORCE_HOLE') then Config.visual.hole = true end
end

math.randomseed(42)
local function run(ms, each)
    local stop = now + ms
    while now < stop do
        frame = frame + 1
        if each then each() end
        step()
        now = now + 16
    end
end

local atmPos = ents[ATM].pos
local key = AtmKey(atmPos)
handlers.__start('shift_minibankran')

-- Oppstart (sone-tråden finner minibanken) - ikke en del av målingen.
local function place(dist, side) ents[PED].pos = atmPos + vec3(side or 0, 0.3 + dist, 0) end

local function reset()
    stats.natives, stats.byName, stats.setTimeout, stats.globalReads, stats.nui = 0, {}, 0, 0, 0
end

local function oxTargetPoll()
    -- ox_target v2: canInteract hvert 150. ms for soner innen 5 m, og
    -- shift_banking spør isDrillSpot på samme takt.
    if now % 150 < 16 then
        local p = ents[PED].pos
        for _, z in pairs(zones) do
            if #(z.coords - p) <= 5.0 then
                for _, o in ipairs(z.options) do if o.canInteract then o.canInteract(nil, 1.0, p) end end
            end
        end
        if exportsOwn.isDrillSpot then exportsOwn.isDrillSpot(p) end
    end
end

local measured
if scenario == 'idle' then
    -- Står ved drillepunktet (siden), der canInteract går helt gjennom.
    place(0.4, -0.6)
    run(3000)
    reset()
    run(60000, oxTargetPoll)
    measured = 60000
elseif scenario == 'robber' or scenario == 'bystander' then
    responses['shift_minibankran:begin'] = function() return { ok = true, stages = 3, done = 0, witness = true } end
    responses['shift_minibankran:stage'] = function(_, done)
        if done >= 3 then
            -- serveren åpner og kringkaster
            SetTimeout(50, function()
                handlers['shift_minibankran:client:opened'](key, atmPos, { seed = 12345, side = 1, piles = (function()
                    local p = {} for i = 1, 25 do p[i] = { amount = 400, taken = false } end return p end)() })
            end)
        end
        return true
    end
    if scenario == 'robber' then
        place(0.7)
        run(3000)
        reset()
        -- Start drillingen via ox_target-valget.
        local z = zones[next(zones)]
        z.options[1].onSelect()
        tapping = true
        run(200000, function()
            oxTargetPoll()
            if Shared.open[key] then tapping = false end
        end)
        measured = 200000
    else
        place(80)
        run(3000)
        reset()
        handlers['shift_minibankran:client:opened'](key, atmPos, { seed = 12345, side = 1, piles = (function()
            local p = {} for i = 1, 25 do p[i] = { amount = 400, taken = false } end return p end)() })
        run(200000)
        measured = 200000
    end
end

local function fire(...) local a = table.pack(...) spawn(function() handlers['shift_minibankran:client:drill'](table.unpack(a, 1, a.n)) end) end
if scenario == 'remote' then
    place(5)
    run(3000)
    reset()
    local before = nextId
    fire(7, atmPos, true)
    run(20000)
    local made = nextId - before
    fire(7, atmPos, false)
    run(2000)
    print(('remote av/på: laget=%d drill-i-live=%s'):format(made, tostring(ents[before + 1] and ents[before + 1].alive)))
    -- Stopp-meldingen kommer aldri: ryddes etter 180 s.
    fire(7, atmPos, true)
    local id = nextId
    run(185000)
    print(('remote uten stopp: drill-i-live-etter-185s=%s'):format(tostring(ents[id].alive)))
    -- Egen melding ignoreres.
    local b2 = nextId
    fire(1, atmPos, true)
    run(1000)
    print(('egen melding: laget=%d'):format(nextId - b2))
    -- For langt unna.
    place(90)
    local b3 = nextId
    fire(7, atmPos, true)
    run(1000)
    print(('90 m unna: laget=%d'):format(nextId - b3))
    measured = 210000
end

-- Resultat
local top = {}
for k, v in pairs(stats.byName) do top[#top + 1] = { k, v } end
table.sort(top, function(a, b) return a[2] > b[2] end)
local creates = (stats.byName.CreateObjectNoOffset or 0) + (stats.byName.CreateObject or 0)
local lt = { min = math.huge, max = 0, sum = 0 }
for _, v in ipairs(lifetimes) do lt.min = math.min(lt.min, v) lt.max = math.max(lt.max, v) lt.sum = lt.sum + v end
print(('%s: natives=%d (%.1f/s) CreateObject=%d DeleteEntity=%d SetTimeout=%d GlobalState-les=%d NUI=%d tråder=%d maks-sedler-samtidig=%d sedler-i-live-ved-slutt=%d levetid-ms min/snitt/maks=%s/%s/%s'):format(
    scenario, stats.natives, stats.natives / (measured / 1000), creates, stats.byName.DeleteEntity or 0,
    stats.setTimeout, stats.globalReads, stats.nui, stats.threads, maxLive, live,
    #lifetimes > 0 and lt.min or '-', #lifetimes > 0 and math.floor(lt.sum / #lifetimes) or '-', #lifetimes > 0 and lt.max or '-'))
local line = {}
for i = 1, math.min(12, #top) do line[#line + 1] = top[i][1] .. '=' .. top[i][2] end
print('  topp: ' .. table.concat(line, ', '))

local out = os.getenv('TRACE_OUT')
if out then
    local f = assert(io.open(out, 'wb'))
    for _, l in ipairs(trace) do f:write(l, '\n') end
    f:close()
end
