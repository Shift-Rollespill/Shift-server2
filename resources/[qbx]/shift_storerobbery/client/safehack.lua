-- Safehacket på PC-en: FruitOS-appen «Tresor Service» (html/safehack).
-- Appen viser bare og sender tester; all sjekking skjer på serveren (server/main.lua).

local shared = require 'config.shared'
local APP = 'store_safe'
local resourceName = GetCurrentResourceName()

local function register()
    if not shared.computers.useFruitOS then return end
    if GetResourceState('shift_fruitos') ~= 'started' then return end

    exports.shift_fruitos:RegisterApp({
        id = APP,
        label = 'Tresor Service',
        icon = ('nui://%s/html/safehack/icon.svg'):format(resourceName),
        color = { '#0b2a33', '#05121a' },
        -- ?v=… : ny adresse ved hver start, så FiveM ikke viser en gammel utgave
        url = ('nui://%s/html/safehack/index.html?v=%d'):format(resourceName, GetGameTimer()),
        -- Samme format som laptopskjermen (2:1)
        width = 1200, height = 600
    })
end
AddEventHandler('shift_fruitos:ready', register)
CreateThread(function() Wait(1000) register() end)

RegisterNUICallback('safeStart', function(_, cb)
    cb(lib.callback.await('shift_storerobbery:safeHackStart', false) or { error = 'inactive' })
end)

RegisterNUICallback('safeGuess', function(body, cb)
    cb(lib.callback.await('shift_storerobbery:safeHackGuess', false, body and body.code) or { error = 'inactive' })
end)

RegisterNUICallback('safeExpire', function(_, cb)
    cb(lib.callback.await('shift_storerobbery:safeHackExpire', false) or { error = 'inactive' })
end)

RegisterNUICallback('safePrint', function(_, cb)
    cb(lib.callback.await('shift_storerobbery:safeHackPrint', false) or { error = 'inactive' })
end)

-- Ventebildet på butikk-PC-en (html/safehack/idle.html) går i alarmmodus når
-- safekoden er knekt i denne butikken (GlobalState.storeBreached, satt av serveren).
local stores = (GetResourceState('cfx-gabz-247') == 'started' and require 'data.gabz')
    or (GetResourceState('cfx-fm-supermarkets') == 'started' and require 'data.fmshop')
    or require 'data.default'

local function breachedHere()
    local ped = GetEntityCoords(cache.ped)
    for id, on in pairs(GlobalState.storeBreached or {}) do
        local c = on and stores.computers[tonumber(id)]
        if c and #(ped - c) < 40.0 then return on == 'locked' and 'locked' or true end
    end
    return false
end

local idleProfile = nil -- oppsettet til ventebildet som vises nå (bare butikkran får meldinger)

-- Butikkfaktor for lysstyrken (kveld/natt håndteres av FruitOS for alle skjermer).
-- LTD-skjermene lyser mye sterkere i spillet (selvlysende flate), så de dempes alltid.
local LTD_STORES = { [5] = true, [11] = true, [12] = true, [13] = true, [14] = true }
local LTD_LIGHT = 0.6 -- kveld/natt dempes i tillegg av FruitOS (alle skjermer)

local function nearestStore()
    local ped = GetEntityCoords(cache.ped)
    local best, bestDist
    for id, c in pairs(stores.computers) do
        local d = #(ped - c)
        if d < 40.0 and (not bestDist or d < bestDist) then best, bestDist = tonumber(id), d end
    end
    return best
end

local function lightLevel()
    if LTD_STORES[nearestStore() or 0] then return LTD_LIGHT end
    return 1.0
end

RegisterNUICallback('safeStatus', function(_, cb)
    local status = lib.callback.await('shift_storerobbery:safeHackStatus', false) or {}
    status.breached = breachedHere()
    status.light = lightLevel()
    cb(status)
end)

-- Viser FruitOS et butikk-ventebilde nå? Spør FruitOS direkte, så det virker også
-- etter at dette scriptet er restartet (da ble idleCreated aldri sett).
local function storeIdleShown()
    if GetResourceState('shift_fruitos') ~= 'started' then return false end
    local ok, profile = pcall(function() return exports.shift_fruitos:GetIdleProfile() end)
    if ok then return profile == 'butikkran' end
    return idleProfile == 'butikkran' -- eldre FruitOS uten GetIdleProfile
end

local function pushIdle()
    if not storeIdleShown() then return end
    pcall(function()
        local b = breachedHere()
        exports.shift_fruitos:SendIdleMessage({ action = 'state', breached = b ~= false, mode = b == 'locked' and 'locked' or (b and 'alarm' or 'normal'), light = lightLevel() })
    end)
end

AddEventHandler('shift_fruitos:idleCreated', function(profile)
    idleProfile = profile
    if profile ~= 'butikkran' then return end
    -- Siden trenger litt tid på å laste før den tar imot meldinger. Ingen løkke:
    -- etterpå sendes tilstanden bare når den endres (state bag under).
    SetTimeout(600, pushIdle)
    SetTimeout(2000, pushIdle)
    SetTimeout(5000, pushIdle)
end)

AddStateBagChangeHandler('storeBreached', 'global', function()
    SetTimeout(100, pushIdle)
end)

-- Dempingen følger klokka i spillet. Sjekkes bare én gang i minuttet, og sendes
-- bare når den endres og et butikk-ventebilde vises.
CreateThread(function()
    local last
    while true do
        Wait(60000)
        if storeIdleShown() then
            local level = lightLevel()
            if level ~= last then last = level pushIdle() end
        end
    end
end)

-- Etter restart av dette scriptet: oppdater et ventebilde som allerede vises
CreateThread(function()
    Wait(1500)
    pushIdle()
end)
