local config = require 'xt_fpp.config'

local IsPedOnAnyBike =              IsPedOnAnyBike
local IsPedInAnyBoat =              IsPedInAnyBoat
local IsPedInAnyHeli =              IsPedInAnyHeli
local IsPedInAnySub =               IsPedInAnySub
local IsPedInAnyPlane =             IsPedInAnyPlane
local IsPedInAnyVehicle =           IsPedInAnyVehicle
local GetFollowPedCamViewMode =     GetFollowPedCamViewMode
local SetFollowPedCamViewMode =     SetFollowPedCamViewMode
local SetCamViewModeForContext =    SetCamViewModeForContext
local SetFollowVehicleCamViewMode = SetFollowVehicleCamViewMode
local GetCamViewModeForContext =    GetCamViewModeForContext
local GetFollowVehicleCamViewMode = GetFollowVehicleCamViewMode
local IsPlayerFreeAiming =          IsPlayerFreeAiming
local IsControlPressed =            IsControlPressed
local IsControlJustReleased =       IsControlJustReleased
local IsControlJustPressed =        IsControlJustPressed
local DisableControlAction =        DisableControlAction
local SetPlayerCanDoDriveBy =       SetPlayerCanDoDriveBy

local FPPWeapon, FPPVehicleWeapon = false, false

-- ===== camera helpers =====
local function setCamByVehicleType(cam)
    local ped = cache.ped
    local bike = IsPedOnAnyBike(ped)
    local boat = IsPedInAnyBoat(ped)
    local heli = IsPedInAnyHeli(ped)
    local subm = IsPedInAnySub(ped)
    local plane = IsPedInAnyPlane(ped)

    if boat then
        SetCamViewModeForContext(3, cam)
    elseif heli then
        SetCamViewModeForContext(6, cam)
    elseif plane then
        SetCamViewModeForContext(4, cam)
    elseif subm then
        SetCamViewModeForContext(5, cam)
    elseif bike then
        SetCamViewModeForContext(2, cam)
    else
        SetFollowVehicleCamViewMode(cam)
    end
end

local function getCamByVehicleType()
    local ped = cache.ped
    local bike = IsPedOnAnyBike(ped)
    local boat = IsPedInAnyBoat(ped)
    local heli = IsPedInAnyHeli(ped)
    local subm = IsPedInAnySub(ped)
    local plane = IsPedInAnyPlane(ped)
    local cam

    if boat then
        cam = GetCamViewModeForContext(3)
    elseif heli then
        cam = GetCamViewModeForContext(6)
    elseif plane then
        cam = GetCamViewModeForContext(4)
    elseif subm then
        cam = GetCamViewModeForContext(5)
    elseif bike then
        cam = GetCamViewModeForContext(2)
    else
        cam = GetFollowVehicleCamViewMode()
    end

    return cam
end

local function isPlayerAiming()
    if not cache.weapon then return false end

    return IsPlayerFreeAiming(cache.playerId) or IsControlPressed(0, 25)
end

local function getPlayerCam()
    return (not cache.vehicle) and GetFollowPedCamViewMode() or getCamByVehicleType()
end

local function isWeaponFPP(weapon)
    if not weapon then return false, false end -- unarmed (cache.weapon is false) should never force FPP

    local weaponIsFPP = false
    local weaponIsVehicleFPP = false

    if config.forceAllWeaponsVehicleAimingFPP then
        weaponIsVehicleFPP = true
    else
        for x = 1, #config.forceVehicleAimingWeapons do
            if weapon == config.forceVehicleAimingWeapons[x] then
                weaponIsVehicleFPP = true
                break
            end
        end
    end

    if config.forceAllWeaponsFPP then
        weaponIsFPP = true
    else
        for x = 1, #config.forceAimingWeapons do
            if weapon == config.forceAimingWeapons[x] then
                weaponIsFPP = true
                break
            end
        end
    end

    return weaponIsFPP, weaponIsVehicleFPP
end

-- ===== last camera tracking =====
local lastCam

local function setLastCam(cam)
    local fullReset = (cam == 'reset')
    local playerCam = getPlayerCam()
    if playerCam == lastCam and not fullReset then return end

    lastCam = fullReset and nil or ((not cache.vehicle) and GetFollowPedCamViewMode() or getCamByVehicleType())
    return lastCam
end

local function resetPlayerCam(fullReset)
    if not lastCam then return end

    if cache.vehicle then
        setCamByVehicleType(lastCam)
    else
        SetFollowPedCamViewMode(lastCam)
    end

    -- Var `while playerCam ~= lastCam do Wait(1) end` uten å lese kameraet på
    -- nytt: ble kameraet aldri likt, spant tråden hver frame for alltid.
    local deadline = GetGameTimer() + 1000
    while getPlayerCam() ~= lastCam and GetGameTimer() < deadline do
        Wait(0)
    end

    if fullReset then
        setLastCam('reset')
    end
end

-- ===== weapon aiming FPP =====
local function weaponLoop()
    Wait(500)
    local sleep = 1
    CreateThread(function()
        while cache.weapon do
            if not cache.vehicle then
                sleep = 1

                if IsControlJustPressed(0, 25) then
                    setLastCam()
                elseif IsControlJustReleased(0, 25) then
                    resetPlayerCam(false)
                end

                if isPlayerAiming() then
                    if not cache.vehicle and FPPWeapon then
                        SetFollowPedCamViewMode(4)
                    end

                    DisableControlAction(0, 0, true)
                end
            else
                sleep = 1000 -- Allow the vehicle loop to control fpp until exiting the vehicle
            end

            Wait(sleep)
        end
    end)
end

lib.onCache('weapon', function(value)
    FPPWeapon, FPPVehicleWeapon = isWeaponFPP(value)

    if not config.forceAimingFPP then return end
    if not FPPWeapon then return end

    if not cache.weapon and value then
        weaponLoop()
    else
        FPPWeapon, FPPVehicleWeapon = false, false
    end
end)

-- ===== vehicle FPP =====
local function vehicleLoop()
    Wait(500)
    CreateThread(function()
        setLastCam() -- save last cam before entering vehicle. if aiming is enabled and driver/passenger fpp is disabled, this will be overridden quickly

        local wasAiming = false

        while IsPedInAnyVehicle(cache.ped, false) do
            local isDriver = (cache.seat == -1)
            local forceDriver = (isDriver and config.forceDrivingFPP)
            local forcePassenger = (not isDriver and config.forceAllPassengersFPP)
            -- also treat firing (control 24) as aiming: tap-firing a drive-by shot doesn't hold the aim key (control 25), so FPPVehicleWeapon would otherwise never force FPP for it
            local isAiming = FPPVehicleWeapon and (isPlayerAiming() or IsControlPressed(0, 24))

            if config.forceVehicleAimingFPP and FPPVehicleWeapon then
                if isAiming and not wasAiming then
                    setLastCam()
                elseif not isAiming and wasAiming then
                    resetPlayerCam(false)
                end
            end

            if isAiming or forceDriver or forcePassenger then
                setCamByVehicleType(4)
            end

            wasAiming = isAiming
            -- Ytelse: uten våpen som tvinger FPP og uten tvunget fører/passasjer-FPP
            -- er det ingenting å gjøre per frame.
            Wait((FPPVehicleWeapon or forceDriver or forcePassenger) and 0 or 250)
        end
    end)
end

-- prevent player from shooting while entering vehicle until they have stopped aiming
-- workaround for fixing an "exploit" to fpp
local function aimingWhileEntering()
    local canShoot = false
    CreateThread(function()
        while true do
            canShoot = not isPlayerAiming()

            SetPlayerCanDoDriveBy(cache.playerId, canShoot)
            if canShoot then break end

            Wait(10)
        end
    end)
end

SetPlayerCanDoDriveBy(cache.playerId, true)

lib.onCache('seat', function(newSeat)
    if not newSeat then
        resetPlayerCam(true) -- reset cam on exit
        return
    end

    local isDriver = (newSeat == -1)

    if config.forceVehicleAimingFPP or (isDriver and config.forceDrivingFPP) or (not isDriver and config.forceAllPassengersFPP) then
        local isAiming = config.forceVehicleAimingFPP and FPPVehicleWeapon or false
        if isAiming then -- prevent exploit
            aimingWhileEntering()
        end

        vehicleLoop()
    end
end)
