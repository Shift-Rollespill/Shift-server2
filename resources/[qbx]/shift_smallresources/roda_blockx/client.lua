local config = require 'roda_blockx.config'

local function rotationToDirection(rotation)
    local adjustedRotation = {
        x = (math.pi / 180) * rotation.x,
        y = (math.pi / 180) * rotation.y,
        z = (math.pi / 180) * rotation.z
    }

    return {
        x = -math.sin(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)),
        y = math.cos(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)),
        z = math.sin(adjustedRotation.x)
    }
end

local function rayCastGamePlayWeapon(weapon, distance, flag)
    local cameraRotation = GetGameplayCamRot()
    local weapCoord = GetEntityCoords(weapon)
    local cameraCoord = GetGameplayCamCoord()
    local direction = rotationToDirection(cameraRotation)
    local destination = vector3(
        cameraCoord.x + direction.x * distance,
        cameraCoord.y + direction.y * distance,
        cameraCoord.z + direction.z * distance
    )

    local _, hit, coords, _, entity = GetShapeTestResult(StartShapeTestRay(weapCoord.x, weapCoord.y, weapCoord.z, destination.x, destination.y, destination.z, flag or 1, -1, 1))
    return hit, coords, entity, destination
end

local function rayCastGamePlayCamera(distance, flag)
    local cameraRotation = GetGameplayCamRot()
    local cameraCoord = GetGameplayCamCoord()
    local direction = rotationToDirection(cameraRotation)
    local destination = vector3(
        cameraCoord.x + direction.x * distance,
        cameraCoord.y + direction.y * distance,
        cameraCoord.z + direction.z * distance
    )

    local _, hit, coords, _, entity = GetShapeTestResult(StartShapeTestRay(cameraCoord.x, cameraCoord.y, cameraCoord.z, destination.x, destination.y, destination.z, flag or 1, -1, 1))
    return hit, coords, entity, destination
end

local function draw3DText(x, y, z, text)
    local onScreen, sx, sy = World3dToScreen2d(x, y, z)
    if not onScreen then return end

    SetTextScale(0.3, 0.3)
    SetTextFont(0)
    SetTextColour(255, 255, 255, 255)
    SetTextDropshadow(0, 0, 0, 0, 255)
    SetTextDropShadow()
    SetTextOutline()
    SetTextEntry('STRING')
    SetTextCentre(1)
    AddTextComponentString(text)
    DrawText(sx, sy)
end

CreateThread(function()
    while true do
        local sleep = 500
        local pedId = PlayerId()
        local ped = PlayerPedId()
        local weapon = GetCurrentPedWeaponEntityIndex(ped)

        if weapon > 0 and IsPlayerFreeAiming(pedId) then
            local hitW, coordsW, entityW = rayCastGamePlayWeapon(weapon, 15.0, 1)
            local _, coordsC = rayCastGamePlayCamera(1000.0, 1)

            if hitW and entityW > 0 and math.abs(#coordsW - #coordsC) > 1 then
                sleep = 0
                if config.displaytext then
                    draw3DText(coordsW.x, coordsW.y, coordsW.z, config.text)
                end

                DisablePlayerFiring(ped, true)
                DisableControlAction(0, 106, true)
            end
        else
            Wait(1000)
        end

        Wait(sleep)
    end
end)
