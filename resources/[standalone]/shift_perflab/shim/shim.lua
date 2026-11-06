-- perflab-tidtaker. Legges som FØRSTE linje i en ressurs sin fxmanifest (bare dev):
--   client_script '@shift_perflab/shim/shim.lua' -- perflab-shim
-- (tools/fivem-optimizer/perflab_shim.py legger inn og fjerner linjen.)
--
-- Måler CPU-tid i Lua for hver tråd, event-handler og NUI-callback i ressursen den
-- ligger i, med os.nanotime(): fra tråden fortsetter til den kaller Wait/Await igjen.
-- Slås på med «setr perflab_shim 1» (i perflab.cfg). Er den av når ressursen starter,
-- gjør filen ingenting, og ressursen kjører helt uendret.
if not IsDuplicityVersion or IsDuplicityVersion() then return end
if GetConvar('perflab_shim', '0') ~= '1' then return end
if not os or not os.nanotime then return end

local RES = GetCurrentResourceName()
local now = os.nanotime
local acc = {}          -- nøkkel -> ns i nåværende vindu
local current = {}      -- coroutine -> { key, t0 }
setmetatable(current, { __mode = 'k' })

local function keyOf(fn, prefix)
    local info = debug.getinfo(fn, 'S')
    local src = (info and info.short_src or '?'):match('[^/\\]+$') or '?'
    return ('%s%s:%d'):format(prefix or '', src, info and info.linedefined or 0)
end

local function stop(c)
    if c and c.t0 then
        acc[c.key] = (acc[c.key] or 0) + (now() - c.t0)
        c.t0 = nil
    end
end

local function wrap(fn, key)
    if type(fn) ~= 'function' then return fn end
    return function(...)
        local co = coroutine.running()
        local outer = current[co]
        stop(outer) -- handler kalt synkront inne i en annen målt funksjon: ikke tell dobbelt
        local c = { key = key, t0 = now() }
        current[co] = c
        local result = table.pack(pcall(fn, ...))
        stop(current[co])
        current[co] = outer
        if outer then outer.t0 = now() end
        if not result[1] then error(result[2], 0) end
        return table.unpack(result, 2, result.n)
    end
end

-- Wait/Await: tiden mens tråden venter skal ikke telles.
local function wrapYield(orig)
    return function(...)
        local c = current[coroutine.running()]
        stop(c)
        local r = table.pack(orig(...))
        if c then c.t0 = now() end
        return table.unpack(r, 1, r.n)
    end
end

local origWait, origAwait = Citizen.Wait, Citizen.Await
Citizen.Wait = wrapYield(origWait); Wait = Citizen.Wait
if origAwait then Citizen.Await = wrapYield(origAwait) end

local origCreateThread, origCreateThreadNow, origSetTimeout = Citizen.CreateThread, Citizen.CreateThreadNow, Citizen.SetTimeout
Citizen.CreateThread = function(fn) return origCreateThread(wrap(fn, keyOf(fn, 'tråd '))) end
CreateThread = Citizen.CreateThread
if origCreateThreadNow then
    Citizen.CreateThreadNow = function(fn) return origCreateThreadNow(wrap(fn, keyOf(fn, 'tråd '))) end
    CreateThreadNow = Citizen.CreateThreadNow
end
Citizen.SetTimeout = function(ms, fn) return origSetTimeout(ms, wrap(fn, keyOf(fn, 'timeout '))) end
SetTimeout = Citizen.SetTimeout

local origAddEventHandler, origRegisterNetEvent = AddEventHandler, RegisterNetEvent
AddEventHandler = function(name, fn) return origAddEventHandler(name, wrap(fn, 'event ' .. tostring(name))) end
RegisterNetEvent = function(name, fn) return origRegisterNetEvent(name, fn and wrap(fn, 'event ' .. tostring(name))) end
if RegisterNUICallback then
    local orig = RegisterNUICallback
    RegisterNUICallback = function(name, fn) return orig(name, wrap(fn, 'nui ' .. tostring(name))) end
end
if AddStateBagChangeHandler then
    local orig = AddStateBagChangeHandler
    AddStateBagChangeHandler = function(key, bag, fn) return orig(key, bag, wrap(fn, 'statebag ' .. tostring(key))) end
end

-- Rapport hvert 5. sekund: ms per bilde for hele ressursen og tyngste nøkkel.
-- Vinduene huskes i 60 s; «i ro» = median vindu, «i bruk» = 95-persentil vindu.
local windows = {}
origCreateThread(function()
    local lastFrame, lastAt = GetFrameCount(), now()
    while true do
        origWait(5000)
        local frames = math.max(1, GetFrameCount() - lastFrame)
        local total, topKey, topNs = 0, nil, 0
        for k, ns in pairs(acc) do
            total = total + ns
            if ns > topNs then topKey, topNs = k, ns end
        end
        acc = {}
        lastFrame, lastAt = GetFrameCount(), now()
        windows[#windows + 1] = { ms = total / 1e6 / frames, top = topKey, topMs = topNs / 1e6 / frames }
        if #windows > 12 then table.remove(windows, 1) end
        local list = {}
        for i = 1, #windows do list[i] = windows[i].ms end
        table.sort(list)
        local function pct(p) return list[math.max(1, math.min(#list, math.floor(#list * p + 0.5)))] end
        local last = windows[#windows]
        TriggerServerEvent('shift_perflab:shim', RES, {
            idleMs = pct(0.5), activeMs = pct(0.95), lastMs = last.ms,
            top = last.top and ('%s (%.3f ms)'):format(last.top, last.topMs) or nil,
        })
    end
end)
