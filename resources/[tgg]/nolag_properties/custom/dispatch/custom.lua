


if Config.Dispatch ~= "ps-dispatch" then
    return
end

if IsDuplicityVersion() then
    -- Server side functions
    ---@param notifyData table { label: string, coords: vector3 }
    RegisterNetEvent('nolag_properties:server:property:breached', function(notifyData)
        TriggerEvent('ps-dispatch:server:notify', {
            message = locale('property_breached', notifyData.label),
            codeName = 'propertybreached',
            code = '10-90',
            icon = 'fas fa-house-lock',
            priority = 1,
            coords = notifyData.coords,
            alertTime = 120,
            alert = {
                radius = 0,
                sprite = 40,
                color = 1,
                scale = 1.0,
                length = 2,
                sound = 'Lose_1st',
                sound2 = 'GTAO_FM_Events_Soundset',
                offset = false,
                flash = true
            },
            jobs = { 'leo' }
        })
    end)
else
    -- Client side functions
    RegisterNetEvent('nolag_properties:client:property:breached', function(notifyData)
        exports['ps-dispatch']:CustomAlert({
            message = locale('property_breached', notifyData.label),
            dispatchCode = 'propertybreached',
            code = '10-90',
            icon = 'fas fa-house-lock',
            priority = 1,
            coords = notifyData.coords,
            alertTime = 120,
            sprite = 40,
            color = 1,
            scale = 1.0,
            length = 2,
            flash = true,
            jobs = { 'leo' }
        })
    end)
end
