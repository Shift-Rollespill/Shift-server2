-- Tester tidtakeren (shim/shim.lua) uten spillet: en virtuell klokke, en enkel
-- coroutine-planlegger og en «ressurs» med kjent kostnad. Kjør: lua tests/shim_test.lua
local failures = 0
local function check(name, cond, detail)
    if cond then print('OK    ' .. name) else failures = failures + 1; print('FEIL  ' .. name .. (detail and ('  (' .. detail .. ')') or '')) end
end

-- Virtuell klokke (ns) og bilder à 10 ms.
local clock, frame = 0, 0
local FRAME_NS = 10 * 1e6
local function busy(ms) clock = clock + math.floor(ms * 1e6) end
os.nanotime = function() return clock end

-- Planlegger: tråder er coroutines som yielder antall ms de vil vente.
local threads = {}
local function spawn(fn, ...)
    local args = table.pack(...)
    threads[#threads + 1] = { co = coroutine.create(function() fn(table.unpack(args, 1, args.n)) end), wake = clock }
end
local handlers = {}
local sent = {}

_G.IsDuplicityVersion = function() return false end
local shimOn = '1'
_G.GetConvar = function(k, d) if k == 'perflab_shim' then return shimOn end return d end
_G.GetCurrentResourceName = function() return 'testressurs' end
_G.GetFrameCount = function() return frame end
_G.TriggerServerEvent = function(name, res, data) sent[#sent + 1] = { name = name, res = res, data = data } end
_G.Citizen = {
    Wait = function(ms) coroutine.yield(ms or 0) end,
    CreateThread = function(fn) spawn(fn) end,
    SetTimeout = function(ms, fn) spawn(function() coroutine.yield(ms) fn() end) end,
}
_G.Wait, _G.CreateThread, _G.SetTimeout = Citizen.Wait, Citizen.CreateThread, Citizen.SetTimeout
_G.AddEventHandler = function(name, fn) handlers[name] = fn end
_G.RegisterNetEvent = function(name, fn) if fn then handlers[name] = fn end end

dofile('shim/shim.lua')
check('shim pakket inn Wait', Wait ~= nil and Citizen.Wait ~= nil)

-- «Ressursen»: én tråd som bruker 2 ms hvert bilde, én som er gratis, og en event som koster 1 ms.
CreateThread(function()
    while true do busy(2) Wait(0) end
end)
CreateThread(function()
    while true do Wait(500) end
end)
AddEventHandler('dyr', function() busy(1) end)

-- Kjør 1200 bilder (12 s), med eventen hvert 10. bilde.
local function step()
    for _, t in ipairs(threads) do
        if coroutine.status(t.co) ~= 'dead' and t.wake <= clock then
            local ok, ms = coroutine.resume(t.co)
            assert(ok, ms)
            t.wake = clock + math.floor((ms or 0) * 1e6)
        end
    end
end
for i = 1, 1200 do
    step()
    if i % 10 == 0 then
        -- Event kjøres i sin egen coroutine, som i FiveM.
        local co = coroutine.create(handlers['dyr']); coroutine.resume(co)
    end
    frame = frame + 1
    clock = clock + FRAME_NS
end

check('rapporter sendt hvert 5. sekund', #sent >= 2, ('%d rapporter'):format(#sent))
local last = sent[#sent] and sent[#sent].data or {}
-- Forventet per bilde: 2 ms (tråd) + 1 ms / 10 bilder (event) = 2,1 ms.
check('ms per bilde ca. 2,1', last.lastMs and math.abs(last.lastMs - 2.1) < 0.05, ('%.3f ms'):format(last.lastMs or -1))
check('tyngste nøkkel er tråden', last.top and last.top:find('tråd', 1, true) ~= nil, tostring(last.top))
check('ressursnavn med', sent[1] and sent[1].res == 'testressurs')

-- Feil i en innpakket funksjon skal fortsatt komme fram som feil.
AddEventHandler('feiler', function() error('bom') end)
local ok, err = pcall(handlers['feiler'])
check('feil sendes videre', not ok and tostring(err):find('bom', 1, true) ~= nil, tostring(err))

-- Av: med perflab_shim ~= '1' skal shim-en ikke røre noe.
shimOn = '0'
local before = AddEventHandler
dofile('shim/shim.lua')
check('av = ingen innpakking', AddEventHandler == before)

print(failures == 0 and 'ALLE TESTER OK' or (failures .. ' FEIL'))
os.exit(failures == 0 and 0 or 1)
