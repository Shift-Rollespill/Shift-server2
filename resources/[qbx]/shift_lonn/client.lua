local function showPaycheckContextMenu()
    lib.callback('shift_lonn:getSkattOgBelop', false, function(data)
        local skatt = data.skatt
        local belop = data.belop

        lib.registerContext({
            id = 'paycheck_context_menu',
            title = 'Lønningskonto',
            options = {
                {
                    title = ('Skatteprosent: %.2f%%'):format(skatt),
                    icon = 'percent',
                    disabled = true
                },
                {
                    title = ('Ta ut lønn ($%s)'):format(belop),
                    description = ('Klikk for å ta ut hele beløpet'),
                    icon = 'money-bill-wave',
                    onSelect = function()
                        TriggerServerEvent('shift_lonn:withdraw')
                    end
                },
            }
        })

        lib.showContext('paycheck_context_menu')
    end)
end

local function setupTarget(location, options)
    if not location.enabled then return end

    if location.useProp and location.propModel then
        RequestModel(location.propModel)
        while not HasModelLoaded(location.propModel) do Wait(0) end

        local prop = CreateObject(location.propModel, location.coords.x, location.coords.y, location.coords.z - 1.0, false, false, false)
        SetEntityHeading(prop, location.heading)
        FreezeEntityPosition(prop, true)
    end

    if location.usePed and location.pedModel then
        RequestModel(location.pedModel)
        while not HasModelLoaded(location.pedModel) do Wait(0) end

        local ped = CreatePed(0, location.pedModel, location.coords.x, location.coords.y, location.coords.z - 1.0, location.heading, false, false)
        SetEntityInvincible(ped, true)
        FreezeEntityPosition(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)

        exports.ox_target:addLocalEntity(ped, options)
    else
        exports.ox_target:addBoxZone({
            coords = location.coords,
            size = vec3(1.5, 1.5, 2.0),
            rotation = 0,
            debug = false,
            options = options
        })
    end
end

setupTarget(Config.Lonningspunkt, {
    {
        icon = 'fa-solid fa-money-bill-wave',
        label = 'Åpne lønningskonto',
        onSelect = function()
            showPaycheckContextMenu()
        end
    }
})
