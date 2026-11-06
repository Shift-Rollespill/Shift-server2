local Config = require 'config'
local Stats = require 'shared.stats'

local running, aborted = false, false
local uiOpen = false

-- Hjelpere --------------------------------------------------------------------------

local function subtitle(text)
    BeginTextCommandPrint('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandPrint(1500, true)
end

local function groundZ(x, y, fallback)
    for _ = 1, 20 do
        local ok, z = GetGroundZFor_3dCoord(x, y, 1000.0, false)
        if ok then return z end
        Wait(100)
    end
    return fallback
end

local function teleport(p)
    local ped = cache.ped
    DoScreenFadeOut(300)
    Wait(350)
    RequestCollisionAtCoord(p.x, p.y, p.z)
    SetEntityCoordsNoOffset(ped, p.x, p.y, p.z, false, false, false)
    local z = groundZ(p.x, p.y, p.z)
    SetEntityCoordsNoOffset(ped, p.x, p.y, z, false, false, false)
    SetEntityHeading(ped, p.h)
    NetworkOverrideClockTime(13, 0, 0)
    DoScreenFadeIn(300)
end

-- Bildetider i ms i sampleMs. Kameraet holdes rett fram så alle runder ser det samme.
local function sample(ms, holdCamera)
    local frames = {}
    local start = GetGameTimer()
    while GetGameTimer() - start < ms and not aborted do
        if holdCamera then
            SetGameplayCamRelativeHeading(0.0)
            SetGameplayCamRelativePitch(0.0, 1.0)
        end
        frames[#frames + 1] = GetFrameTime() * 1000.0
        Wait(0)
    end
    return Stats.summarize(frames)
end

local function settle(label)
    local start = GetGameTimer()
    while GetGameTimer() - start < Config.settleMs and not aborted do
        subtitle(('perflab: %s – venter på strømming'):format(label))
        Wait(500)
    end
    ClearPrints()
end

-- Scenarioer --------------------------------------------------------------------------
-- Hver returnerer en liste med { navn, summary } (tom ved hopp over).

local Scenarios = {}

function Scenarios.steder()
    local out = {}
    for _, p in ipairs(Config.points) do
        if aborted then break end
        teleport(p)
        settle(p.name)
        out[#out + 1] = { navn = p.name, summary = sample(Config.sampleMs, true) }
    end
    return out
end

function Scenarios.kjoring()
    local d = Config.drive
    local model = joaat(d.model)
    if not pcall(lib.requestModel, model, 10000) then return {} end
    local ped = cache.ped
    teleport(d.from)
    FreezeEntityPosition(ped, false)
    -- Lokalt kjøretøy (ikke nettverk), slettes etterpå.
    local veh = CreateVehicle(model, d.from.x, d.from.y, d.from.z, d.from.h, false, false)
    SetModelAsNoLongerNeeded(model)
    SetVehicleOnGroundProperly(veh)
    SetPedIntoVehicle(ped, veh, -1)
    SetVehicleEngineOn(veh, true, true, false)
    settle('kjøring')
    TaskVehicleDriveToCoordLongrange(ped, veh, d.to.x, d.to.y, d.to.z, d.speed, 786603, 10.0)
    local summary = sample(d.sampleMs, false)
    ClearPedTasks(ped)
    TaskLeaveVehicle(ped, veh, 16)
    Wait(500)
    DeleteEntity(veh)
    FreezeEntityPosition(ped, true)
    return { { navn = 'Rute', summary = summary } }
end

-- UI-scenarioer måles på kontrollstedet, så de sammenlignes med samme sted uten UI.
function Scenarios.telefon()
    if GetResourceState('shift_telefon') ~= 'started' then return {} end
    ExecuteCommand('+shift_telefon')
    Wait(2500)
    local ok, open = pcall(function() return exports.shift_telefon:IsOpen() end)
    if not ok or not open then return {} end
    local summary = sample(Config.sampleMs, true)
    ExecuteCommand('+shift_telefon')
    Wait(1000)
    return { { navn = 'Telefon åpen', summary = summary } }
end

function Scenarios.inventar()
    if GetResourceState('ox_inventory') ~= 'started' then return {} end
    exports.ox_inventory:openInventory()
    Wait(2000)
    local summary = sample(Config.sampleMs, true)
    exports.ox_inventory:closeInventory()
    Wait(1000)
    return { { navn = 'Inventar åpent', summary = summary } }
end

-- Kjøring ---------------------------------------------------------------------------------

local function send(msg) SendNUIMessage(msg) end

local function measureControl()
    local c = Config.control
    teleport(c)
    settle(c.name)
    return sample(Config.sampleMs, true)
end

-- plan = { scenarios = { steder = true, ... }, a = 'alt', b = 'uten_hud', reps = 5 }
local function run(plan, status)
    running, aborted = true, false
    local okt = ('%d-%d'):format(GetCloudTimeAsInt(), math.random(1000, 9999))
    local ped = cache.ped
    local back, backH = GetEntityCoords(ped), GetEntityHeading(ped)
    local state = LocalPlayer.state
    local hadSync = state.syncWeather
    local w, h = GetActiveScreenResolution()
    local resolution = ('%dx%d'):format(w, h)

    -- Armer: live-oppsett veksles i samme økt (A/B/A/B, startarm byttes hver runde).
    -- Restart-oppsett kan ikke veksles: da måles bare det som er aktivt nå.
    local profiles = {}
    for _, p in ipairs(status.profiles) do profiles[p.id] = p end
    local arms
    local A, B = profiles[plan.a], profiles[plan.b]
    if A and B and A.mode == 'live' and B.mode == 'live' and plan.a ~= plan.b then
        arms = { plan.a, plan.b }
    else
        arms = { status.active }
    end

    state.playerWeather = 'EXTRASUNNY'
    state.syncWeather = false
    Wait(300)
    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)

    local steps, done = 0, 0
    local perPass = 1 + (plan.scenarios.steder and #Config.points or 0)
        + (plan.scenarios.kjoring and 1 or 0) + (plan.scenarios.telefon and 1 or 0) + (plan.scenarios.inventar and 1 or 0)
    steps = perPass * #arms * plan.reps
    local firstControl = {}
    local message

    for rep = 1, plan.reps do
        if aborted then break end
        local order = (#arms == 1 or rep % 2 == 1) and arms or { arms[2], arms[1] }
        for _, arm in ipairs(order) do
            if aborted then break end
            if #arms > 1 then
                local ok, err = lib.callback.await('shift_perflab:applyArm', false, arm)
                if not ok then message = 'Kunne ikke bytte oppsett: ' .. tostring(err); aborted = true; break end
            end
            send({ action = 'progress', data = { done = done, total = steps, arm = arm, rep = rep, reps = plan.reps, step = Config.control.name } })

            local control = measureControl()
            done = done + 1
            local valid = true
            if firstControl[arm] then
                valid = Stats.controlValid(control.median, firstControl[arm], Config.controlTolerance)
            else
                firstControl[arm] = control.median
            end
            local function submit(scenario, navn, s)
                TriggerServerEvent('shift_perflab:sample', {
                    okt = okt, profil = arm, runde = rep, scenario = scenario, navn = navn,
                    median = s.median, p99 = s.p99, frames = s.frames, kontroll = control.median,
                    gyldig = valid, oppl = resolution,
                })
            end
            submit('kontroll', Config.control.name, control)
            if not valid then
                message = ('Kontrollstedet avviker over %d %% (%.1f mot %.1f ms). PC-en er belastet: restart FiveM og prøv igjen.')
                    :format(Config.controlTolerance * 100, control.median, firstControl[arm])
                aborted = true
                break
            end

            for _, name in ipairs({ 'telefon', 'inventar', 'steder', 'kjoring' }) do
                if aborted then break end
                if plan.scenarios[name] then
                    if name == 'telefon' or name == 'inventar' then teleport(Config.control); settle(name) end
                    for _, r in ipairs(Scenarios[name]()) do
                        submit(name == 'steder' and 'sted' or name, r.navn, r.summary)
                        done = done + 1
                        send({ action = 'progress', data = { done = done, total = steps, arm = arm, rep = rep, reps = plan.reps, step = r.navn } })
                    end
                end
            end
        end
    end

    if #arms > 1 then lib.callback.await('shift_perflab:applyArm', false, 'alt') end
    DoScreenFadeOut(300)
    Wait(350)
    SetEntityCoordsNoOffset(ped, back.x, back.y, back.z, false, false, false)
    SetEntityHeading(ped, backH)
    FreezeEntityPosition(ped, false)
    SetEntityInvincible(ped, false)
    state.syncWeather = hadSync ~= false
    DoScreenFadeIn(300)
    running = false
    return message
end

-- UI --------------------------------------------------------------------------------------

local function setUi(open)
    uiOpen = open
    SetNuiFocus(open, open)
    send({ action = 'visible', data = open })
end

RegisterNetEvent('shift_perflab:open', function()
    if GetInvokingResource() or running then return end
    if not GlobalState.perflabEnabled then return end
    local status = lib.callback.await('shift_perflab:status', false)
    if not status then return end
    send({ action = 'status', data = { status = status, config = { reps = Config.reps, points = #Config.points } } })
    setUi(true)
end)

RegisterNUICallback('close', function(_, cb)
    setUi(false)
    cb(1)
end)

RegisterNUICallback('start', function(plan, cb)
    cb(1)
    if running or type(plan) ~= 'table' then return end
    plan.reps = math.max(1, math.min(tonumber(plan.reps) or Config.reps, 20))
    plan.scenarios = type(plan.scenarios) == 'table' and plan.scenarios or { steder = true }
    local status = lib.callback.await('shift_perflab:status', false)
    if not status then return end
    setUi(false)
    local message = run(plan, status)
    local report = lib.callback.await('shift_perflab:report', false, plan.a, plan.b)
    send({ action = 'report', data = { report = report, message = message } })
    setUi(true)
end)

RegisterNUICallback('report', function(data, cb)
    cb(lib.callback.await('shift_perflab:report', false, data.a, data.b) or false)
end)

RegisterNUICallback('saveReport', function(data, cb)
    cb(lib.callback.await('shift_perflab:saveReport', false, data.a, data.b) or false)
end)

RegisterNUICallback('setRestart', function(data, cb)
    cb(lib.callback.await('shift_perflab:setRestartProfile', false, data.id) and true or false)
end)

RegisterNUICallback('shimData', function(_, cb)
    cb(lib.callback.await('shift_perflab:shimData', false) or {})
end)

-- Backspace/ESC under måling avbryter.
CreateThread(function()
    while true do
        if running then
            if IsControlJustPressed(0, 177) or IsControlJustPressed(0, 200) then
                aborted = true
                subtitle('perflab: avbrutt')
            end
            Wait(0)
        else
            Wait(500)
        end
    end
end)
