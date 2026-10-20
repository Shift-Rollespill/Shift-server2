local playerState = LocalPlayer.state
local lastNearbySeatCheck = 0
local nearBySeatStatus = false

local IsPedCuffed = IsPedCuffed
local IsEntityAttachedToEntity = IsEntityAttachedToEntity

local function isPedDeadOrDown(ped)
    return DoesEntityExist(ped) and (IsPedDeadOrDying(ped, true) or IsPedFatallyInjured(ped))
end

local function isPedRestrainedOrDead(ped)
    return IsPedCuffed(ped) or isPedDeadOrDown(ped)
end

local function getVehicleTargetPlayer(vehicle)
    for seat = -1, GetVehicleMaxNumberOfPassengers(vehicle) - 1 do
        local ped = GetPedInVehicleSeat(vehicle, seat)
        if ped and ped ~= 0 and isPedRestrainedOrDead(ped) then
            local playerId = NetworkGetPlayerIndexFromPed(ped)
            if playerId and playerId ~= -1 then
                return GetPlayerServerId(playerId)
            end
        end
    end
end

function StopEscortPlayer(serverId, setIntoVeh, setIntoSeat)
    TriggerServerEvent('ND_Police:setPlayerEscort', serverId, false, setIntoVeh, setIntoSeat)
    LocalPlayer.state.blockHandsUp = false
    StopAnimTask(cache.ped, "amb@world_human_drinking@coffee@female@base", "base", 2.0)
end

local function escortPlayer(ped, id)
    lib.requestAnimDict("amb@world_human_drinking@coffee@female@base")
    TaskPlayAnim(cache.ped, "amb@world_human_drinking@coffee@female@base", "base", 8.0, 8.0, -1, 50, 0, false, false, false)
    LocalPlayer.state.blockHandsUp = true

    if not id then
        id = NetworkGetPlayerIndexFromPed(ped)
    end

    TriggerServerEvent('ND_Police:setPlayerEscort', GetPlayerServerId(id), not IsEntityAttachedToEntity(ped, cache.ped))
end

local function nearbySeatVehicleCheck(ped)
    local time = GetCloudTimeAsInt()
    if time-lastNearbySeatCheck < 1 then
        return nearBySeatStatus
    end

    lastNearbySeatCheck = time

    local coords = GetEntityCoords(ped)
    local veh = lib.getClosestVehicle(coords, 2.0)
    nearBySeatStatus = DoesEntityExist(veh) and AreAnyVehicleSeatsFree(veh) and GetVehicleDoorLockStatus(veh) ~= 2

    return nearBySeatStatus
end

exports.ox_target:addGlobalPlayer({
    {
        name = 'escort',
        icon = 'fas fa-hands-bound',
        label = 'Eskorter',
        distance = 1.5,
        canInteract = function(entity)
            return isPedRestrainedOrDead(entity) and not IsEntityAttachedToEntity(entity, cache.ped) and not playerState.invBusy
        end,
        onSelect = function(data)
            escortPlayer(data.entity)
        end
    },
    {
        name = 'release',
        icon = 'fas fa-hands-bound',
        label = 'Slipp',
        distance = 1.5,
        canInteract = function(entity)
            return isPedRestrainedOrDead(entity) and IsEntityAttachedToEntity(entity, cache.ped) and not playerState.invBusy
        end,
        onSelect = function(data)
            StopEscortPlayer(GetPlayerServerId(NetworkGetPlayerIndexFromPed(data.entity)))
        end
    },
    {
        name = "ND_Police:vehicleEscort",
        icon = "fa-solid fa-right-to-bracket",
        label = "Sett i kjøretøy",
        distance = 1.5,
        canInteract = function(entity)
            local ped = cache.ped
            return isPedRestrainedOrDead(entity) and IsEntityAttachedToEntity(entity, ped) and not playerState.invBusy and nearbySeatVehicleCheck(ped)
        end,
        onSelect = function(data)
            local coords = GetEntityCoords(cache.ped)
            local veh = lib.getClosestVehicle(coords, 2.0)
            if not DoesEntityExist(veh) or not AreAnyVehicleSeatsFree(veh) then return end

            local bones = {"seat_dside_r", "seat_pside_r"}
            local closestDist = nil
            local closestSeat = nil

            for i=1, #bones do
                local dist = #(coords - GetEntityBonePosition_2(veh, GetEntityBoneIndexByName(veh, bones[i])))
                if (not closestDist or not closestSeat or dist < closestDist) and IsVehicleSeatFree(veh, i) then
                    closestSeat = i
                    closestDist = dist
                end
            end

            if not closestSeat and IsVehicleSeatFree(veh, 0) then
                closestSeat = 0
            elseif not closestSeat then
                return
            end

            StopEscortPlayer(GetPlayerServerId(NetworkGetPlayerIndexFromPed(data.entity)), VehToNet(veh), closestSeat)
        end
    },
    {
        name = "ND_Police:putInVehicle",
        icon = "fa-solid fa-car-side",
        label = "Sett i kjÃ¸retÃ¸y",
        distance = 2.5,
        canInteract = function(entity)
            return isPedRestrainedOrDead(entity) and not playerState.invBusy and nearbySeatVehicleCheck(cache.ped)
        end,
        onSelect = function(data)
            local targetPlayer = GetPlayerServerId(NetworkGetPlayerIndexFromPed(data.entity))
            if targetPlayer then
                TriggerServerEvent('police:server:PutPlayerInVehicle', targetPlayer)
            end
        end
    },
})

exports.ox_target:addGlobalVehicle({
    {
        name = "ND_Police:takeOutVehicle",
        icon = "fa-solid fa-car-burst",
        label = "Ta ut av kjÃ¸retÃ¸y",
        distance = 2.5,
        canInteract = function(entity)
            return getVehicleTargetPlayer(entity) ~= nil and not playerState.invBusy
        end,
        onSelect = function(data)
            local targetPlayer = getVehicleTargetPlayer(data.entity)
            if targetPlayer then
                TriggerServerEvent('police:server:SetPlayerOutVehicle', targetPlayer)
            end
        end
    }
})

-- Radialmeny: slipper den du eskorterer, ellers eskorter nærmeste person i håndjern/nede.
exports('escortClosest', function()
    if cache.vehicle or playerState.invBusy then return end

    for _, player in ipairs(lib.getNearbyPlayers(GetEntityCoords(cache.ped), 3.0, false)) do
        if IsEntityAttachedToEntity(player.ped, cache.ped) then
            return StopEscortPlayer(GetPlayerServerId(player.id))
        end
    end

    local playerId, ped = lib.getClosestPlayer(GetEntityCoords(cache.ped), 1.5, false)
    if not playerId then
        return lib.notify({ type = 'error', description = 'Du er ikke i nærheten av noen' })
    end

    if not isPedRestrainedOrDead(ped) then
        return lib.notify({ type = 'error', description = 'Personen må være i håndjern eller nede' })
    end

    escortPlayer(ped, playerId)
end)

local isEscorted = playerState.isEscorted
local AttachEntityToEntity = AttachEntityToEntity
local IsPedWalking = IsPedWalking
local IsEntityPlayingAnim = IsEntityPlayingAnim
local IsPedRunning = IsPedRunning
local IsPedSprinting = IsPedSprinting
local TaskPlayAnim = TaskPlayAnim
local StopAnimTask = StopAnimTask

local function setEscorted(serverId)
    local dict = 'anim@move_m@prisoner_cuffed'
    local dict2 = 'anim@move_m@trash'

    while isEscorted do
        local player = GetPlayerFromServerId(serverId)
        local ped = player > 0 and GetPlayerPed(player)

        if not ped then break end

        if not IsEntityAttachedToEntity(cache.ped, ped) then
            AttachEntityToEntity(cache.ped, ped, 11816, 0.38, 0.4, 0.0, 0.0, 0.0, 0.0, false, false, true, true, 2, true)
        end

        if IsPedWalking(ped) then
            if not IsEntityPlayingAnim(cache.ped, dict, 'walk', 3) then
                lib.requestAnimDict(dict)
                TaskPlayAnim(cache.ped, dict, 'walk', 8.0, -8, -1, 1, 0.0, false, false, false)
            end
        elseif IsPedRunning(ped) or IsPedSprinting(ped) then
            if not IsEntityPlayingAnim(cache.ped, dict2, 'run', 3) then
                lib.requestAnimDict(dict2)
                TaskPlayAnim(cache.ped, dict2, 'run', 8.0, -8, -1, 1, 0.0, false, false, false)
            end
        else
            StopAnimTask(cache.ped, dict, 'walk', -8.0)
            StopAnimTask(cache.ped, dict2, 'run', -8.0)
        end

        Wait(0)
    end

    RemoveAnimDict(dict)
    RemoveAnimDict(dict2)
    playerState:set('isEscorted', false, true)
end

AddStateBagChangeHandler('isEscorted', ('player:%s'):format(cache.serverId), function(_, _, value)
    isEscorted = value

    if IsEntityAttached(cache.ped) then
        DetachEntity(cache.ped, true, false)
        StopAnimTask(cache.ped, 'anim@move_m@prisoner_cuffed', 'walk', -8.0)
        StopAnimTask(cache.ped, 'anim@move_m@trash', 'run', -8.0)
    end

    if value then setEscorted(value) end
end)

RegisterNetEvent('police:client:SetOutVehicle', function()
    if IsEntityAttached(cache.ped) then
        DetachEntity(cache.ped, true, false)
        LocalPlayer.state.blockHandsUp = false
    end

    local vehicle = GetVehiclePedIsIn(cache.ped, false)
    if vehicle == 0 then return end

    TaskLeaveVehicle(cache.ped, vehicle, 16)
    Wait(1000)

    if IsPedInAnyVehicle(cache.ped, false) then
        ClearPedTasksImmediately(cache.ped)
        local coords = GetOffsetFromEntityInWorldCoords(vehicle, 0.0, 2.0, 0.0)
        SetEntityCoords(cache.ped, coords.x, coords.y, coords.z)
    end
end)

RegisterNetEvent('police:client:PutInVehicle', function()
    local vehicle = lib.getClosestVehicle(GetEntityCoords(cache.ped), 2.0, false)
    if not vehicle then return end

    for seat = GetVehicleMaxNumberOfPassengers(vehicle), -1, -1 do
        if IsVehicleSeatFree(vehicle, seat) then
            if isPedDeadOrDown(cache.ped) then
                TaskWarpPedIntoVehicle(cache.ped, vehicle, seat)
            else
                TaskEnterVehicle(cache.ped, vehicle, 10000, seat, 1.0, 1, 0)
            end
            return
        end
    end
end)

if isEscorted then
    CreateThread(function()
        setEscorted(isEscorted)
    end)
end
