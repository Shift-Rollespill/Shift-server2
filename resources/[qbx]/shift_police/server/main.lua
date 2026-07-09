Ox_inventory = exports.ox_inventory
local glm = require 'glm'
local canSearchTarget

RegisterServerEvent('ND_Police:deploySpikestrip', function(data)
    if type(data) ~= 'table' or type(data.segment) ~= 'table' or not data.segment[1] or not data.segment[2] then return end
    data.size = math.floor(tonumber(data.size) or 0)
    if data.size < 1 or data.size > 4 then return end

    local count = Ox_inventory:Search(source, 'count', 'spikestrip')

    if count < data.size then return end

    Ox_inventory:RemoveItem(source, 'spikestrip', data.size)

    local dir = glm.direction(data.segment[1], data.segment[2])

    for i = data.size, 1, -1 do
        local coords = glm.segment.getPoint(data.segment[1], data.segment[2], (i * 2 - 1) / (data.size * 2))
        local object = CreateObject(`p_ld_stinger_s`, coords.x, coords.y, coords.z, true, true, true)

        while not DoesEntityExist(object) do
            Wait(0)
        end

        SetEntityRotation(object, math.deg(-math.sin(dir.z)), 0.0, math.deg(math.atan(dir.y, dir.x)) + 90, 2, false)
        Entity(object).state:set('inScope', true, true)
        Wait(800)
    end
end)

RegisterServerEvent('ND_Police:retrieveSpikestrip', function(netId)
    local ped = GetPlayerPed(source)

    if GetVehiclePedIsIn(ped, false) ~= 0 then return end

    local pedPos = GetEntityCoords(ped)
    local spike = NetworkGetEntityFromNetworkId(netId)
    local spikePos = GetEntityCoords(spike)

    if #(pedPos - spikePos) > 5 then return end

    if not Ox_inventory:CanCarryItem(source, 'spikestrip', 1) then return end

    DeleteEntity(spike)

    Ox_inventory:AddItem(source, 'spikestrip', 1)
end)

RegisterServerEvent('ND_Police:setPlayerEscort', function(target, state, setIntoVeh, setIntoSeat)
    local src = source
    target = tonumber(target)
    if not target then return end

    local playerCoords = GetEntityCoords(GetPlayerPed(src))
    local targetPed = GetPlayerPed(target)
    local targetCoords = GetEntityCoords(targetPed)
    if not playerCoords or not targetCoords or #(playerCoords-targetCoords) > 5 then return end

    local targetPlayer = exports.qbx_core:GetPlayer(target)
    local targetState = Player(target)?.state

    if not targetPlayer or not targetState then return end

    local metadata = targetPlayer.PlayerData.metadata
    if not (targetState.isCuffed or metadata.ishandcuffed or metadata.isdead or metadata.inlaststand) then return end

    targetState:set('isEscorted', state and src, true)

    if not setIntoVeh or not setIntoSeat then return end
    Wait(500)

    local veh = NetworkGetEntityFromNetworkId(setIntoVeh)
    if not DoesEntityExist(veh) then return end

    SetPedIntoVehicle(targetPed, veh, setIntoSeat)
end)

local function canMoveTarget(src, target)
    if not target or target <= 0 then return false end
    if not canSearchTarget(src, target) then return false end

    local targetPlayer = exports.qbx_core:GetPlayer(target)
    if not targetPlayer then return false end

    local targetState = Player(target).state
    local metadata = targetPlayer.PlayerData.metadata
    return (targetState and targetState.isCuffed) or metadata.ishandcuffed or metadata.isdead or metadata.inlaststand
end

function canSearchTarget(src, target)
    if not target or target <= 0 then return false end

    local srcPed = GetPlayerPed(src)
    local targetPed = GetPlayerPed(target)
    if not DoesEntityExist(srcPed) or not DoesEntityExist(targetPed) then return false end

    return #(GetEntityCoords(srcPed) - GetEntityCoords(targetPed)) <= 5.0
end

RegisterServerEvent('police:server:SearchAnim', function(targetId)
    local src = source
    targetId = tonumber(targetId)
    if not canSearchTarget(src, targetId) then return end

    TriggerClientEvent('police:client:SearchAnim', targetId)
end)

RegisterServerEvent('police:server:SearchPlayer', function(targetId)
    local src = source
    targetId = tonumber(targetId)
    if not canSearchTarget(src, targetId) then return end

    TriggerClientEvent('police:client:FreezePlayer', targetId, false)
    TriggerClientEvent('ox_lib:notify', src, {
        title = 'Søk utført',
        description = 'Du søkte gjennom spilleren.',
        type = 'success'
    })
end)

RegisterServerEvent('police:server:UnfreezeTarget', function(targetId)
    local src = source
    targetId = tonumber(targetId)
    if not canSearchTarget(src, targetId) then return end

    TriggerClientEvent('police:client:FreezePlayer', targetId, false)
end)

RegisterServerEvent('police:server:SetPlayerOutVehicle', function(targetId)
    local src = source
    targetId = tonumber(targetId)
    if not canMoveTarget(src, targetId) then return end

    TriggerClientEvent('police:client:SetOutVehicle', targetId)
end)

RegisterServerEvent('police:server:PutPlayerInVehicle', function(targetId)
    local src = source
    targetId = tonumber(targetId)
    if not canMoveTarget(src, targetId) then return end

    TriggerClientEvent('police:client:PutInVehicle', targetId)
end)
