local vehicleClasses = {
    [0] = true,
    [1] = true,
    [2] = true,
    [3] = true,
    [4] = true,
    [5] = true,
    [6] = true,
    [7] = true,
    [8] = true,
    [9] = true,
    [10] = true,
    [11] = true,
    [12] = true,
    [13] = false,
    [14] = false,
    [15] = false,
    [16] = false,
    [17] = true,
    [18] = true,
    [19] = true,
    [20] = true,
    [21] = false
}

local limiterSpeed = 0 -- km/h, 0 = disabled

local function StartSpeedLimiter()
    local vehicle = cache.vehicle
    local defaultMaxSpeed = GetVehicleModelMaxSpeed(GetEntityModel(vehicle))

    CreateThread(function()
        while limiterSpeed > 0 and cache.vehicle == vehicle and cache.seat == -1 do
            SetVehicleMaxSpeed(vehicle, limiterSpeed / 3.6)
            Wait(0)
        end

        if DoesEntityExist(vehicle) then
            SetVehicleMaxSpeed(vehicle, defaultMaxSpeed)
        end

        if limiterSpeed > 0 then
            limiterSpeed = 0
            exports.qbx_core:Notify(locale('error.speed_limiter_disabled'), 'error')
        end
    end)
end

RegisterCommand('fart', function(_, args)
    if cache.seat ~= -1 or not cache.vehicle then
        exports.qbx_core:Notify(locale('error.speed_limiter_not_driver'), 'error')
        return
    end

    local vehicleClass = GetVehicleClass(cache.vehicle)
    if not vehicleClasses[vehicleClass] then
        exports.qbx_core:Notify(locale('error.speed_limiter_unavailable'), 'error')
        return
    end

    local speed = tonumber(args[1])
    if not speed or speed < 0 then
        exports.qbx_core:Notify(locale('error.speed_limiter_invalid'), 'error')
        return
    end

    speed = math.floor(speed + 0.5)

    if speed == 0 then
        if limiterSpeed > 0 then
            limiterSpeed = 0
            exports.qbx_core:Notify(locale('error.speed_limiter_disabled'), 'error')
        end
        return
    end

    local wasActive = limiterSpeed > 0
    limiterSpeed = speed
    exports.qbx_core:Notify(locale('success.speed_limiter_set', speed), 'success')

    if not wasActive then
        StartSpeedLimiter()
    end
end, false)

TriggerEvent('chat:addSuggestion', '/fart', locale('actions.speed_limiter_usage'), {
    { name = 'km/t', help = locale('actions.speed_limiter_help') }
})
