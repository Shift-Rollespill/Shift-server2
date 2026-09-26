local QBCore = exports['qb-core']:GetCoreObject()

local CurrentTest, CurrentVehicle, CurrentCheckPoint, DriveErrors = nil, nil, 0, 0
local LastCheckPoint, CurrentBlip, CurrentZoneType, IsAboveSpeedLimit, LastVehicleHealth = -1, nil, nil, false, nil
local CurrentTheoryClass, CurrentDriveClass = nil, nil
local CurrentTrailer = nil
local HasNuiFocus = false
local LowSpeedStartedAt, LowSpeedWarnedAt, LowSpeedPenaltyGiven = nil, nil, false
local CrashCount, ForcedFailReturn, ReturnedWithTestVehicle = 0, false, false

local function setDmvNuiFocus(hasFocus)
    HasNuiFocus = hasFocus
    SetNuiFocus(hasFocus, hasFocus)
    SetNuiFocusKeepInput(hasFocus)
end

local function getClass(class)
    class = tostring(class or 'b'):lower()
    return class, Config.LicenseClasses[class]
end

local function getClassOptions(mode)
    local licenses = lib.callback.await('drivingschool:test:checkLicenses', false) or {}
    local options = {}

    for _, class in ipairs(Config.LicenseOrder or {}) do
        local classConfig = Config.LicenseClasses[class]
        local hasTheory = classConfig.theory and licenses[classConfig.theory]
        local hasLicense = licenses[classConfig.license]
        local hasRequirement = not classConfig.requiresLicense or licenses[classConfig.requiresLicense]

        if mode == 'theory' and classConfig.requiresTheory ~= false and not hasTheory and hasRequirement then
            options[#options + 1] = {
                title = ('%s - %s kr'):format(classConfig.label, classConfig.theoryCost),
                description = classConfig.description,
                icon = 'book-open',
                onSelect = function()
                    TriggerEvent('drivingtest:startTheory', class)
                end
            }
        elseif mode == 'drive' and (hasTheory or classConfig.requiresTheory == false) and not hasLicense and classConfig.requiresDriveTest and hasRequirement then
            options[#options + 1] = {
                title = classConfig.driveCost > 0 and ('%s - %s kr'):format(classConfig.label, classConfig.driveCost) or classConfig.label,
                description = classConfig.description,
                icon = 'car',
                onSelect = function()
                    TriggerEvent('drivingtest:startDrive', class)
                end
            }
        end
    end

    if #options == 0 then
        options[#options + 1] = {
            title = mode == 'theory' and 'Ingen teoriprøver tilgjengelig' or 'Ingen oppkjøringer tilgjengelig',
            disabled = true
        }
    end

    return options
end

local function getTheoryCatalog()
    local licenses = lib.callback.await('drivingschool:test:checkLicenses', false) or {}
    local catalog = {}

    for _, class in ipairs(Config.LicenseOrder or {}) do
        local classConfig = Config.LicenseClasses[class]
        local hasTheory = classConfig.theory and licenses[classConfig.theory]
        local hasRequirement = not classConfig.requiresLicense or licenses[classConfig.requiresLicense]

        if classConfig.requiresTheory ~= false and not hasTheory and hasRequirement then
            local group = classConfig.group or class

            catalog[group] = catalog[group] or {
                id = group,
                title = classConfig.groupLabel or classConfig.label,
                image = group,
                classes = {}
            }

            catalog[group].classes[#catalog[group].classes + 1] = {
                class = class,
                label = classConfig.label,
                description = classConfig.description,
                cost = classConfig.theoryCost
            }
        end
    end

    local ordered = {}
    local seen = {}
    for _, class in ipairs(Config.LicenseOrder or {}) do
        local classConfig = Config.LicenseClasses[class]
        local group = classConfig.group or class
        if catalog[group] and not seen[group] then
            ordered[#ordered + 1] = catalog[group]
            seen[group] = true
        end
    end

    return ordered
end

local function StartTheoryTest(class)
    CurrentTest = 'theory'
    CurrentTheoryClass = class
    SendNUIMessage({ openQuestion = true })
    setDmvNuiFocus(true)
end

local function StopTheoryTest(success)
    local class = CurrentTheoryClass

    CurrentTest = nil
    CurrentTheoryClass = nil
    SendNUIMessage({ openQuestion = false })
    setDmvNuiFocus(false)

    if success and class then
        local ok = lib.callback.await('drivingschool:setTeoriPassed', false, class)
        if not ok then
            QBCore.Functions.Notify('Kunne ikke lagre teoriprøven.', 'error')
            return
        end

        local _, classConfig = getClass(class)
        if classConfig and classConfig.requiresDriveTest == false then
            QBCore.Functions.Notify('Teori bestått. Lisensen er utstedt.', 'success', 5000)
        else
            QBCore.Functions.Notify('Teori bestått. Velg oppkjøring når du er klar.', 'success', 5000)
        end
    else
        if class then
            TriggerServerEvent('drivingschool:cancelTheoryTest')
        end

        QBCore.Functions.Notify('Du strøk på teoriprøven.', 'error')
    end
end

CreateThread(function()
    local blip = AddBlipForCoord(Config.Zones.DMVSchool.Pos.x, Config.Zones.DMVSchool.Pos.y, Config.Zones.DMVSchool.Pos.z)
    SetBlipSprite(blip, 498)
    SetBlipDisplay(blip, 4)
    SetBlipScale(blip, 0.6)
    SetBlipColour(blip, 82)
    SetBlipAsShortRange(blip, true)

    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString('Statens vegvesen')
    EndTextCommandSetBlipName(blip)
end)

CreateThread(function()
    while true do
        if CurrentTest == 'theory' or HasNuiFocus then
            DisableControlAction(0, 1, true)
            DisableControlAction(0, 2, true)
            DisableControlAction(0, 30, true)
            DisableControlAction(0, 31, true)
            DisableControlAction(0, 32, true)
            DisableControlAction(0, 33, true)
            DisableControlAction(0, 34, true)
            DisableControlAction(0, 35, true)
            DisableControlAction(0, 106, true)
            DisableControlAction(0, 142, true)
            DisableControlAction(0, 22, true)
            DisableControlAction(0, 24, true)
            DisableControlAction(0, 25, true)
            DisableControlAction(0, 36, true)
            DisableControlAction(0, 37, true)
            DisableControlAction(0, 45, true)
            DisableControlAction(0, 44, true)
            DisableControlAction(0, 140, true)
            DisableControlAction(0, 141, true)
            DisableControlAction(0, 143, true)
            DisableControlAction(0, 257, true)
            DisableControlAction(0, 263, true)
            DisableControlAction(0, 264, true)
            DisablePlayerFiring(PlayerPedId(), true)
            Wait(1)
        else
            Wait(500)
        end
    end
end)

function SetCurrentZoneType(type)
    CurrentZoneType = type
    LowSpeedStartedAt, LowSpeedWarnedAt, LowSpeedPenaltyGiven = nil, nil, false
end

local function addDriveError(message)
    DriveErrors = DriveErrors + 1
    if message then
        QBCore.Functions.Notify(message, 'error')
    end
    QBCore.Functions.Notify(('Feil - %s / %s'):format(DriveErrors, Config.MaxErrors), 'error')
end

local function isPlayerInTestVehicle()
    if not CurrentVehicle or not DoesEntityExist(CurrentVehicle) then return false end
    return GetVehiclePedIsIn(PlayerPedId(), false) == CurrentVehicle
end

local function getFailReturnPoint()
    local point = Config.FailReturnPoint or vector3(Config.startingped.x, Config.startingped.y, Config.startingped.z)
    return point.x, point.y, point.z
end

local function startFailedReturn()
    if ForcedFailReturn then return end

    ForcedFailReturn = true
    LowSpeedStartedAt, LowSpeedWarnedAt, LowSpeedPenaltyGiven = nil, nil, false

    if DoesBlipExist(CurrentBlip) then
        RemoveBlip(CurrentBlip)
    end

    local x, y, z = getFailReturnPoint()
    CurrentBlip = AddBlipForCoord(x, y, z)
    SetBlipRoute(CurrentBlip, 1)
    QBCore.Functions.Notify('Du har for mange feil. Kjør raskeste vei tilbake til Statens vegvesen.', 'error', 7000)
end

RegisterNUICallback('close', function(_, cb)
    StopTheoryTest(true)
    cb()
end)

RegisterNUICallback('kick', function(_, cb)
    StopTheoryTest(false)
    cb()
end)

RegisterNUICallback('exit', function(_, cb)
    CurrentTest = nil
    CurrentTheoryClass = nil
    SendNUIMessage({ closeAll = true })
    setDmvNuiFocus(false)
    cb()
end)

RegisterNUICallback('startTheory', function(data, cb)
    SendNUIMessage({ closeAll = true })
    setDmvNuiFocus(false)
    TriggerEvent('drivingtest:startTheory', data and data.class)
    cb()
end)

local function StartDriveTest(class)
    local className, classConfig = getClass(class)
    local model = classConfig.vehicle or Config.VehicleByLicense[className] or Config.VehicleByLicense.b
    local spawn = classConfig.driveSpawn or Config.DriveSpawnDefault
    local coords = { x = spawn.x, y = spawn.y, z = spawn.z, h = spawn.w }
    local plate = Config.PlateText .. math.random(10000, 99999)

    QBCore.Functions.SpawnVehicle(model, function(vehicle)
        SetVehicleNumberPlateText(vehicle, plate)
        SetEntityHeading(vehicle, coords.h)

        if Config.FuelScript == 'cdn-fuel' then
            Entity(vehicle).state.fuel = 100
        else
            exports[Config.FuelScript]:SetFuel(vehicle, 100.0)
        end

        TaskWarpPedIntoVehicle(PlayerPedId(), vehicle, -1)
        TriggerEvent('vehiclekeys:client:SetOwner', QBCore.Functions.GetPlate(vehicle))
        SetVehicleEngineOn(vehicle, true, true)
        SetVehicleDirtLevel(vehicle, 0)
        SetVehicleUndriveable(vehicle, false)
        WashDecalsFromVehicle(vehicle, 1.0)

        if classConfig.trailer and classConfig.trailerSpawn then
            local trailerSpawn = classConfig.trailerSpawn
            QBCore.Functions.SpawnVehicle(classConfig.trailer, function(trailer)
                SetEntityHeading(trailer, trailerSpawn.w)
                SetVehicleDirtLevel(trailer, 0)
                SetVehicleUndriveable(trailer, false)
                CurrentTrailer = trailer
            end, { x = trailerSpawn.x, y = trailerSpawn.y, z = trailerSpawn.z, h = trailerSpawn.w }, true)
        end

        CurrentTest = 'drive'
        CurrentDriveClass = className
        CurrentCheckPoint, DriveErrors, IsAboveSpeedLimit = 0, 0, false
        LowSpeedStartedAt, LowSpeedWarnedAt, LowSpeedPenaltyGiven = nil, nil, false
        CrashCount, ForcedFailReturn, ReturnedWithTestVehicle = 0, false, false
        CurrentVehicle, LastVehicleHealth = vehicle, GetEntityHealth(vehicle)
        CurrentZoneType, LastCheckPoint = 'residence', -1
    end, coords, true)
end

CreateThread(function()
    while true do
        if CurrentTest == 'drive' then
            local playerPed = PlayerPedId()
            local coords = GetEntityCoords(playerPed)
            if ForcedFailReturn then
                local x, y, z = getFailReturnPoint()
                local distance = GetDistanceBetweenCoords(coords, x, y, z, true)

                if distance <= 100.0 then
                    DrawMarker(1, x, y, z, 0.0, 0.0, 0.0, 0, 0.0, 0.0, 1.5, 1.5, 1.5, 204, 102, 102, 100, false, true, 2, false, false, false, false)
                end

                if distance <= 4.0 then
                    ReturnedWithTestVehicle = isPlayerInTestVehicle()
                    StopDriveTest(false)
                end
            elseif DriveErrors > Config.MaxErrors then
                startFailedReturn()
            else
                local nextCheckPoint = CurrentCheckPoint + 1

                if not Config.CheckPoints[nextCheckPoint] then
                    if DoesBlipExist(CurrentBlip) then
                        RemoveBlip(CurrentBlip)
                    end

                    StopDriveTest(DriveErrors <= Config.MaxErrors)
                else
                    if CurrentCheckPoint ~= LastCheckPoint then
                        if DoesBlipExist(CurrentBlip) then
                            RemoveBlip(CurrentBlip)
                        end

                        CurrentBlip = AddBlipForCoord(Config.CheckPoints[nextCheckPoint].Pos.x, Config.CheckPoints[nextCheckPoint].Pos.y, Config.CheckPoints[nextCheckPoint].Pos.z)
                        SetBlipRoute(CurrentBlip, 1)
                        LastCheckPoint = CurrentCheckPoint
                    end

                    local distance = GetDistanceBetweenCoords(coords, Config.CheckPoints[nextCheckPoint].Pos.x, Config.CheckPoints[nextCheckPoint].Pos.y, Config.CheckPoints[nextCheckPoint].Pos.z, true)

                    if distance <= 100.0 then
                        DrawMarker(1, Config.CheckPoints[nextCheckPoint].Pos.x, Config.CheckPoints[nextCheckPoint].Pos.y, Config.CheckPoints[nextCheckPoint].Pos.z, 0.0, 0.0, 0.0, 0, 0.0, 0.0, 1.5, 1.5, 1.5, 102, 204, 102, 100, false, true, 2, false, false, false, false)
                    end

                    if distance <= 3.0 then
                        if nextCheckPoint == #Config.CheckPoints then
                            ReturnedWithTestVehicle = isPlayerInTestVehicle()
                        end
                        Config.CheckPoints[nextCheckPoint].Action(playerPed, CurrentVehicle, SetCurrentZoneType)
                        CurrentCheckPoint = CurrentCheckPoint + 1
                    end
                end
            end

            Wait(0)
        else
            Wait(500)
        end
    end
end)

CreateThread(function()
    while true do
        if CurrentTest == 'drive' then
            local playerPed = PlayerPedId()

            if IsPedInAnyVehicle(playerPed, false) then
                local vehicle = GetVehiclePedIsIn(playerPed, false)
                local speed = GetEntitySpeed(vehicle) * Config.SpeedMultiplier
                local tooMuchSpeed = false

                for zone, limit in pairs(Config.SpeedLimits) do
                    if CurrentZoneType == zone and speed > limit then
                        tooMuchSpeed = true

                        if not IsAboveSpeedLimit then
                            IsAboveSpeedLimit = true
                            addDriveError('Rolig på pedalen!')
                        end
                    end
                end

                if not tooMuchSpeed then
                    IsAboveSpeedLimit = false
                end

                local minimumLimit = Config.MinimumSpeedLimits and Config.MinimumSpeedLimits[CurrentZoneType]
                if minimumLimit and speed > 1.0 and speed < minimumLimit then
                    local now = GetGameTimer()
                    local postedLimit = (Config.PostedSpeedLimits and Config.PostedSpeedLimits[CurrentZoneType]) or Config.SpeedLimits[CurrentZoneType] or minimumLimit

                    if not LowSpeedStartedAt then
                        LowSpeedStartedAt = now
                    elseif not LowSpeedWarnedAt and now - LowSpeedStartedAt >= (Config.LowSpeedWarningDelay or 5000) then
                        LowSpeedWarnedAt = now
                        QBCore.Functions.Notify(('Fartsgrensen er %s, opp med farten!'):format(postedLimit), 'error', 4500)
                    elseif LowSpeedWarnedAt and not LowSpeedPenaltyGiven and now - LowSpeedWarnedAt >= (Config.LowSpeedPenaltyDelay or 10000) then
                        LowSpeedPenaltyGiven = true
                        addDriveError(('Du kjører for sakte. Fartsgrensen er %s.'):format(postedLimit))
                    end
                else
                    LowSpeedStartedAt, LowSpeedWarnedAt, LowSpeedPenaltyGiven = nil, nil, false
                end

                local health = GetEntityHealth(vehicle)
                if health < LastVehicleHealth then
                    CrashCount = CrashCount + 1
                    addDriveError('Ikke kræsj sa mye!')
                    LastVehicleHealth = health
                    Wait(1500)
                end
            end

            Wait(50)
        else
            Wait(500)
        end
    end
end)

function StopDriveTest(success)
    if CurrentTest ~= 'drive' then return end

    local class = CurrentDriveClass
    CurrentTest = 'drive_finishing'

    local penalties = {
        crashes = CrashCount,
        wrongVehicle = not ReturnedWithTestVehicle
    }

    if success and class then
        lib.callback.await('drivingschool:payDrivePenalties', false, penalties)
        local ok = lib.callback.await('drivingschool:completeDriveTest', false, class)
        if ok then
            lib.notify({ title = 'oppkjøring bestått!', type = 'success' })
        else
            lib.notify({ title = 'Kunne ikke lagre førerkortklassen.', type = 'error' })
        end
    else
        lib.callback.await('drivingschool:payDrivePenalties', false, penalties)
        if class then
            TriggerServerEvent('drivingschool:cancelDriveTest')
        end

        lib.notify({ title = 'Du strøk på oppkjøring.', type = 'error' })
    end

    if DoesBlipExist(CurrentBlip) then
        RemoveBlip(CurrentBlip)
    end

    if CurrentTrailer and DoesEntityExist(CurrentTrailer) then
        DeleteVehicle(CurrentTrailer)
    end

    if CurrentVehicle and DoesEntityExist(CurrentVehicle) then
        DeleteVehicle(CurrentVehicle)
    end

    SetEntityCoords(PlayerPedId(), Config.startingped.x, Config.startingped.y, Config.startingped.z)
    SetEntityHeading(PlayerPedId(), Config.startingped.w)

    CurrentTest, CurrentDriveClass, CurrentVehicle, CurrentTrailer = nil, nil, nil, nil
    LowSpeedStartedAt, LowSpeedWarnedAt, LowSpeedPenaltyGiven = nil, nil, false
    CrashCount, ForcedFailReturn, ReturnedWithTestVehicle = 0, false, false
end

RegisterNetEvent('drivingtest:startTheory', function(class)
    local className, classConfig = getClass(class)
    if not classConfig then return end

    local choice = lib.alertDialog({
        header = 'Bekreft teoriprøve',
        content = ('%s koster %s kr. Du far Teori etter bestått prøve, men ikke førerkort før oppkjøring er bestått.'):format(classConfig.label, classConfig.theoryCost),
        centered = true,
        cancel = true
    })

    if choice ~= 'confirm' then return end

    local paid = lib.callback.await('drivingschool:payTheoryTest', false, className)
    if paid then
        StartTheoryTest(className)
    end
end)

RegisterNetEvent('drivingtest:startDrive', function(class)
    local className, classConfig = getClass(class)
    if not classConfig then return end

    local content = classConfig.driveCost > 0
        and ('%s koster %s kr. Lisensen gis kun dersom du fullfører oppkjøringen.'):format(classConfig.label, classConfig.driveCost)
        or ('Starter oppkjøring for %s. Lisensen gis kun dersom du fullfører oppkjøringen.'):format(classConfig.label)

    local choice = lib.alertDialog({
        header = 'Bekreft oppkjøring',
        content = content,
        centered = true,
        cancel = true
    })

    if choice ~= 'confirm' then return end

    local paid = lib.callback.await('drivingschool:payDriveTest', false, className)
    if paid then
        QBCore.Functions.Notify('Starter oppkjøring for ' .. classConfig.label, 'success')
        StartDriveTest(className)
    end
end)

RegisterNetEvent('drivingtest:openTheoryMenu', function()
    if Config.UseOxLibTheoryMenu then
        lib.registerContext({
            id = 'dmv_theory_menu',
            title = 'Teori',
            menu = 'driving_school_menu',
            options = getClassOptions('theory')
        })

        lib.showContext('dmv_theory_menu')
        return
    end

    SendNUIMessage({
        openTheoryCatalog = true,
        catalog = getTheoryCatalog()
    })
    setDmvNuiFocus(true)
end)

RegisterNetEvent('drivingtest:openDriveMenu', function()
    lib.registerContext({
        id = 'dmv_drive_menu',
        title = 'oppkjøring',
        menu = 'driving_school_menu',
        options = getClassOptions('drive')
    })

    lib.showContext('dmv_drive_menu')
end)

RegisterNetEvent('gg-drivingschool:client:confirmLicenseReplace', function(data)
    local choice = lib.alertDialog({
        header = 'Erstatt førerkort?',
        content = ('Du har na tilgang til nye klasser:\n**%s**\n\nVil du betale 700 kr for a oppdatere førerkortet ditt?'):format(data.type),
        centered = true,
        cancel = true
    })

    if choice == 'confirm' then
        local ok = lib.callback.await('gg-drivingschool:server:ReplaceLicense', false, data)
        if ok then
            lib.notify({ title = 'Førerkort oppdatert', type = 'success' })
        else
            lib.notify({ title = 'Du har ikke rad til a kjope nytt førerkort.', type = 'error' })
        end
    else
        lib.notify({ title = 'Avbrutt', type = 'info' })
    end
end)

CreateThread(function()
    local startmodel = `cs_carbuyer`
    RequestModel(startmodel)
    while not HasModelLoaded(startmodel) do Wait(10) end

    local ped = CreatePed(0, startmodel, Config.startingped.x, Config.startingped.y, Config.startingped.z - 1.0, Config.startingped.w, false, false)
    SetEntityAsMissionEntity(ped, true, true)
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetPedDiesWhenInjured(ped, false)
    SetPedCanRagdoll(ped, false)
    SetPedCanRagdollFromPlayerImpact(ped, false)
    SetPedCanBeTargetted(ped, false)
    SetPedFleeAttributes(ped, 0, false)
    SetPedCombatAttributes(ped, 17, true)
    SetEntityProofs(ped, true, true, true, true, true, true, true, true)
    SetEntityHeading(ped, Config.startingped.w)
    Wait(250)
    TaskStartScenarioInPlace(ped, 'WORLD_HUMAN_CLIPBOARD', 0, true)
    Wait(500)
    FreezeEntityPosition(ped, true)

    exports.ox_target:addLocalEntity(ped, {
        {
            name = 'dmv_menu',
            label = 'Åpne meny',
            icon = 'fas fa-clipboard',
            onSelect = function()
                lib.showContext('driving_school_menu')
            end
        },
        {
            name = 'get_license',
            label = 'Hent førerkort',
            icon = 'fas fa-id-card',
            canInteract = function()
                local licenses = lib.callback.await('drivingschool:test:checkLicenses', false) or {}
                for _, classConfig in pairs(Config.LicenseClasses) do
                    if licenses[classConfig.license] then
                        return true
                    end
                end

                return false
            end,
            onSelect = function()
                lib.callback.await('gg-drivingschool:server:GetLicense', false)
            end
        }
    })

    exports.ox_target:addSphereZone({
        coords = vec3(-1093.62, -1277.77, 5.91),
        radius = 1.5,
        options = {
            {
                name = 'dmv_menu',
                label = 'Teori',
                icon = 'fas fa-id-card',
                canInteract = function()
                    return not IsPedInAnyVehicle(PlayerPedId(), false)
                end,
                onSelect = function()
                    TriggerEvent('drivingtest:openTheoryMenu')
                end
            }
        }
    })

    lib.registerContext({
        id = 'driving_school_menu',
        title = 'Trafikkskole',
        options = {
            {
                title = 'Åpne teoriprøven',
                icon = 'book-open',
                onSelect = function()
                    TriggerEvent('drivingtest:openTheoryMenu')
                end
            },
            {
                title = 'Ta oppkjøring',
                icon = 'car',
                onSelect = function()
                    TriggerEvent('drivingtest:openDriveMenu')
                end
            }
        }
    })
end)

RegisterCommand('sjekkLisenser', function()
    lib.callback('drivingschool:test:checkLicenses', false, function(licenses)
        local message = 'Dine lisenser:\n'

        for key, value in pairs(licenses or {}) do
            message = message .. ('%s: %s\n'):format(key, value and 'ja' or 'nei')
        end

        lib.notify({ title = 'Lisensstatus', description = message, duration = 7000 })
    end)
end, false)
