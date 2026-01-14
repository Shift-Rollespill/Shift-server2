local Peds = {
    {
        model = 'a_m_m_socenlat_01',
        coords = vector3(266.01, 2598.28, 44.83),
        heading = 10.59,
        scenario = 'WORLD_HUMAN_LEANING'
    },
    {
        model = 'a_m_m_socenlat_01',
        coords = vector3(1738.72, 3029.34, 63.15),
        heading = 70.97,
        scenario = 'WORLD_HUMAN_AA_SMOKE'
    },
}

local Props = {
    {
        model = 'gr_prop_gr_bench_02a',
        coords = vector3(850.4, -2502.28, 39.67),
        heading = 263.11
    },
}

local spawnedProps = {}
local spawnedPeds = {}

-- Funksjon for å spawn props
local function SpawnProps()
    for _, propData in pairs(Props) do
        RequestModel(propData.model)
        while not HasModelLoaded(propData.model) do
            Wait(0)
        end

        local prop = CreateObject(
            propData.model,
            propData.coords.x,
            propData.coords.y,
            propData.coords.z,
            false,
            false,
            true
        )

        SetEntityHeading(prop, propData.heading)
        FreezeEntityPosition(prop, true)
        SetEntityInvincible(prop, true)

        SetModelAsNoLongerNeeded(propData.model)
        table.insert(spawnedProps, prop)
    end
end

-- Funksjon for å spawn peds
local function SpawnPeds()
    for _, pedData in pairs(Peds) do
        RequestModel(pedData.model)
        while not HasModelLoaded(pedData.model) do
            Wait(0)
        end

        local ped = CreatePed(
            0,
            pedData.model,
            pedData.coords.x,
            pedData.coords.y,
            pedData.coords.z,
            pedData.heading,
            false,
            true
        )

        SetEntityInvincible(ped, true)
        FreezeEntityPosition(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)

        if pedData.scenario then
            TaskStartScenarioInPlace(ped, pedData.scenario, 0, true)
        end

        SetModelAsNoLongerNeeded(pedData.model)
        table.insert(spawnedPeds, ped)
    end
end

-- Spawn alt når scriptet starter
CreateThread(function()
    SpawnProps()
    SpawnPeds()
end)