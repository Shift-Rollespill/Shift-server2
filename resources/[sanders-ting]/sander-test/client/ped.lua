local Peds = {
    {
        model = `a_m_m_socenlat_01`,
        coords = vector3(266.01, 2598.28, 44.83),
        heading = 10.59,
        scenario = 'world_human_leaning'
    },
        {
        model = `a_m_m_socenlat_01`,
        coords = vector3(1738.72, 3029.34, 63.15),
        heading = 70.97,
        scenario = 'WORLD_HUMAN_AA_SMOKE'
    },
}

CreateThread(function()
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
            pedData.coords.z - 1.0,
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
    end
end)
