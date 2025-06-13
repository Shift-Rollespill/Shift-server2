local plankDown = {}
local holdingHook = false
local hookEntity = nil
local attachedVeh = nil
local winchInProgress = false
local addedHookTarget = {}

local function NetId(entity)
    return VehToNet(entity)
end

function setPlankState(vehicle, down)
    local rot = down and 10.0 or 0.0
    SetEntityRotation(vehicle, vector3(0.0, rot, 0.0), 2, true)
end

--- Target for å åpne planke-meny
CreateThread(function()
    Wait(1000)
    for model, data in pairs(Config.TowVehicles) do
        print('[tow] Legger til target for model:', model)

        exports.ox_target:addModel(model, {
            {
                name = 'tow_toggle_plank',
                label = 'Tau planke',
                icon = 'fa-truck-ramp-box',
                bones = {data.plankBone or 'bodyshell'},
                distance = 3.0,
                onSelect = function(data)
                    if not data or not data.entity then
                        lib.notify({
                            title = 'Feil',
                            description = 'Kunne ikke finne kjøretøyet',
                            type = 'error'
                        })
                        return
                    end
                    showPlankMenu(data.entity)
                end
            }
        })
    end
end)

function showPlankMenu(vehicle)
    local netId = VehToNet(vehicle)
    local isDown = plankDown[netId] or false

    local options = {}

    if isDown then
        options[#options+1] = {
            title = 'Løft planken',
            icon = 'fa-arrow-up',
            onSelect = function()
                plankDown[netId] = false
                setPlankState(vehicle, false)
                lib.notify({ title = 'Tauing', description = 'Planken ble løftet', type = 'inform' })
            end
        }
    else
        options[#options+1] = {
            title = 'Senke planken',
            icon = 'fa-arrow-down',
            onSelect = function()
                plankDown[netId] = true
                setPlankState(vehicle, true)
                lib.notify({ title = 'Tauing', description = 'Planken ble senket', type = 'inform' })
            end
        }
    end

    if #options == 0 then return end

    local menuId = 'tow_plank_menu_' .. netId

    lib.registerContext({
        id = menuId,
        title = 'Tauemodus',
        options = options
    })

    lib.showContext(menuId)
end

--- Target for krok
CreateThread(function()
    while true do
        Wait(1500)
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)

        for model in pairs(Config.TowVehicles) do
            for _, veh in pairs(GetGamePool('CVehicle')) do
                if GetEntityModel(veh) == model then
                    local netId = NetId(veh)
                    local ent = VehToNet(veh)

                    if plankDown[netId] and not holdingHook and not addedHookTarget[ent] and #(coords - GetEntityCoords(veh)) < 5.0 then
                        exports.ox_target:addLocalEntity(veh, {
                            {
                                name = 'tow_get_hook',
                                label = 'Hent krok',
                                icon = 'fa-link',
                                distance = 2.0,
                                onSelect = function()
                                    addedHookTarget[ent] = true
                                    spawnHookObject()
                                end
                            }
                        })
                    end
                end
            end
        end
    end
end)

function spawnHookObject()
    lib.progressBar({
        duration = 3000,
        label = 'Henter krok...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
    })

    local dict = 'pickup_object'
    local anim = 'pickup_low'
    lib.requestAnimDict(dict)

    TaskPlayAnim(PlayerPedId(), dict, anim, 8.0, -8.0, 1200, 49, 0, false, false, false)
    Wait(1100)

    holdingHook = true
    local model = Config.Hook.model
    lib.requestModel(model)

    hookEntity = CreateObject(model, 1.0, 1.0, 1.0, true, true, false)
    AttachEntityToEntity(hookEntity, PlayerPedId(), GetPedBoneIndex(PlayerPedId(), Config.Hook.bone),
        Config.Hook.pos.x, Config.Hook.pos.y, Config.Hook.pos.z,
        Config.Hook.rot.x, Config.Hook.rot.y, Config.Hook.rot.z,
        true, true, false, true, 1, true)
end

exports.ox_target:addGlobalVehicle({
    {
        label = 'Fest krok til bil',
        icon = 'fa-screwdriver-wrench',
        distance = 2.5,
        canInteract = function(entity)
            return holdingHook and not attachedVeh
        end,
        onSelect = function(data)
            local ped = PlayerPedId()

            lib.progressBar({
                duration = 3000,
                label = 'Fester krok...',
                useWhileDead = false,
                canCancel = true,
                disable = { move = true, car = true, combat = true },
                anim = {
                    dict = 'amb@prop_human_bum_bin@base',
                    clip = 'base'
                }
            })

            attachedVeh = data.entity
            lib.notify({ title = 'Krok festet', description = 'Du har festet kroken til bilen', type = 'success' })
        end
    }
})

function animateVehicleTow(towedVeh, targetVeh)
    local targetPos = GetOffsetFromEntityInWorldCoords(targetVeh, 0.0, -1.5, 0.3)
    local steps = 20
    local delay = 100
    local currentPos = GetEntityCoords(towedVeh)

    for i = 1, steps do
        local t = i / steps
        local newPos = vec3(
            currentPos.x + (targetPos.x - currentPos.x) * t,
            currentPos.y + (targetPos.y - currentPos.y) * t,
            currentPos.z + (targetPos.z - currentPos.z) * t
        )
        SetEntityCoords(towedVeh, newPos.x, newPos.y, newPos.z, false, false, false, true)
        Wait(delay)
    end
    FreezeEntityPosition(towedVeh, true)
end

CreateThread(function()
    while true do
        Wait(1500)
        if not attachedVeh or not holdingHook then goto continue end

        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)

        for model in pairs(Config.TowVehicles) do
            for _, towVeh in pairs(GetGamePool('CVehicle')) do
                if GetEntityModel(towVeh) == model and #(coords - GetEntityCoords(towVeh)) < 5.0 then
                    local netId = NetId(towVeh)
                    if plankDown[netId] and not winchInProgress then
                        exports.ox_target:addLocalEntity(towVeh, {
                            {
                                name = 'tow_start_winch',
                                label = 'Start vinsj',
                                icon = 'fa-wind',
                                distance = 2.0,
                                onSelect = function()
                                    startWinch(towVeh)
                                end
                            }
                        })
                    end
                end
            end
        end
        ::continue::
    end
end)

function startWinch(towVeh)
    winchInProgress = true
    local ped = PlayerPedId()

    lib.progressBar({
        duration = 5000,
        label = 'Vinsjer bilen...',
        useWhileDead = false,
        canCancel = false,
        disable = { move = true, car = true, combat = true },
        anim = {
            dict = 'amb@world_human_vehicle_mechanic@male@base',
            clip = 'base'
        }
    })

    animateVehicleTow(attachedVeh, towVeh)

    local netId = VehToNet(towVeh)
    plankDown[netId] = false
    setPlankState(towVeh, false)

    DeleteEntity(hookEntity)
    holdingHook = false
    hookEntity = nil
    attachedVeh = nil
    winchInProgress = false

    ClearPedTasks(ped)

    lib.notify({ title = 'Tauing', description = 'Bilen er tauet opp!', type = 'success' })
end
