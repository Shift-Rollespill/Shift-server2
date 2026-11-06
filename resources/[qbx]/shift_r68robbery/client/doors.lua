--[[
    Bankdørene i Route 68 (samme dører som 402-411 i estrp-DoorSystem).
    Scriptet låser og åpner dem selv med GTA sitt eget dørsystem, så de
    ALLTID er låst når det ikke pågår et ran - også rett etter serverrestart.
    Serveren bestemmer hvilke dører som er åpne (server/main.lua, DoorState).

    NB: Sett KiiyaRoute68 = false i estrp-DoorSystem/shared/config.lua, så
    ikke to systemer styrer de samme dørene.
--]]

local DOORS = {
    [402] = { model = -1077196394, coords = vector3(1007.830, 2659.042, 40.461) },   -- garasjeport
    [403] = { model = -43618751,   coords = vector3(1001.19, 2644.355, 39.86685) },  -- garasje høyre
    [404] = { model = -43618751,   coords = vector3(1001.19, 2646.935, 39.86685) },  -- garasje venstre
    [405] = { model = -43618751,   coords = vector3(995.2109, 2647.614, 39.85857) }, -- inn til garasjen
    [406] = { model = 849926341,   coords = vector3(979.7412, 2652.174, 39.86833) }, -- mot hvelvet
    [407] = { model = 849926341,   coords = vector3(975.372, 2650.336, 39.868) },    -- sjefskontoret
    [408] = { model = 1249337532,  coords = vector3(971.5209, 2648.225, 39.88058) }, -- celledør 1
    [409] = { model = 862797247,   coords = vector3(967.9645, 2644.764, 39.88051) }, -- hvelvdøra
    [410] = { model = 1309269072,  coords = vector3(963.816, 2646.985, 40.046) },    -- celledør 2
    [411] = { model = 1249337532,  coords = vector3(965.017, 2653.786, 39.881) },    -- celledør 3
}
local BANK = vector3(985.0, 2650.0, 39.7)
local QBCore = exports['qb-core']:GetCoreObject()

local openDoors = {}  -- [id] = true for åpne dører
local registered = false

local function doorHash(id) return GetHashKey('shift_r68_door_' .. id) end

local function registerDoors()
    if registered then return end
    for id, d in pairs(DOORS) do
        local h = doorHash(id)
        if not IsDoorRegisteredWithSystem(h) then
            AddDoorToSystem(h, d.model, d.coords.x, d.coords.y, d.coords.z, false, false, false)
        end
    end
    registered = true
end

function R68ApplyDoors()
    registerDoors()
    for id in pairs(DOORS) do
        local h = doorHash(id)
        local want = openDoors[id] and 0 or 1 -- 0 = åpen, 1 = låst
        if DoorSystemGetDoorState(h) ~= want then
            DoorSystemSetDoorState(h, want, false, true)
        end
    end
end

RegisterNetEvent('estrp-r68robbery:client:doors', function(state)
    openDoors = {}
    for k, v in pairs(state or {}) do
        if v then openDoors[tonumber(k)] = true end
    end
    R68ApplyDoors()
end)

-- Hent dørstatus fra serveren når scriptet starter (også for spillere som logger inn midt i et ran)
CreateThread(function()
    registerDoors()
    R68ApplyDoors()
    QBCore.Functions.TriggerCallback('estrp-r68robbery:server:getDoors', function(state)
        openDoors = {}
        for k, v in pairs(state or {}) do
            if v then openDoors[tonumber(k)] = true end
        end
        R68ApplyDoors()
    end)
end)

-- Hold dørene i riktig tilstand mens man er i nærheten
CreateThread(function()
    while true do
        if #(GetEntityCoords(PlayerPedId()) - BANK) < 120.0 then
            R68ApplyDoors()
            Wait(1000)
        else
            Wait(3000)
        end
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for id in pairs(DOORS) do
        local h = doorHash(id)
        if IsDoorRegisteredWithSystem(h) then RemoveDoorFromSystem(h) end
    end
end)
