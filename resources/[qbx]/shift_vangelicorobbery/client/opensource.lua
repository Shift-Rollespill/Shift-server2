-----------------For support, scripts, and more----------------
--------------- https://discord.gg/wasabiscripts  -------------
---------------------------------------------------------------

function InitStartDoorTarget(obj)
    if OXTarget then
        OXTarget:addLocalEntity(obj, {
            {
                name = 'startRobbery', -- Do not change the name
                label = 'Start Ranet',
                icon = 'fas fa-gun',
                distance = 2.5,
                canInteract = function()
                    return GlobalState[State.ROBBERYSTATUS] == Status.NOTSTARTED
                end,
                onSelect = function()
                    TriggerServerEvent('wasabi_vangelicorobbery:startRobbery')
                end
            }
        })

        TargetEntities[obj] = 'startRobbery'
    elseif QBTarget then
        QBTarget:AddTargetEntity(obj, {
            options = {
                {
                    label = 'Start Robbery',
                    icon = 'fas fa-gun',
                    targeticon = 'fas fa-gun',
                    action = function()
                        TriggerServerEvent('wasabi_vangelicorobbery:startRobbery')
                    end,
                    canInteract = function()
                        return GlobalState[State.ROBBERYSTATUS] == Status.NOTSTARTED
                    end,
                },
            },
            distance = 2.5,
        })

        TargetEntities[obj] = 'Start Robbery'
    end
end

function InitSellingTarget(npc)
    if OXTarget then
        OXTarget:addLocalEntity(npc, {
            {
                label = 'Selg tyvegodset',
                icon = 'fas fa-dollar-sign',
                distance = 2.5,
                onSelect = function()
                    OpenSellingNPC()
                end
            }
        })
    elseif QBTarget then
        QBTarget:AddTargetEntity(npc, {
            options = {
                {
                    label = 'Sell Loot',
                    icon = 'fas fa-dollar-sign',
                    targeticon = 'fas fa-dollar-sign',
                    action = function()
                        OpenSellingNPC()
                    end,
                },
            },
            distance = 2.5,
        })
    end
end

function InitLaserDeactivationTarget(lZoneKey)
    local zone = LaserZones[lZoneKey]
    if not zone then
        Error('Laser zone not found with key: ' .. lZoneKey)
        return
    end

    if OXTarget then
        TargetZones[#TargetZones + 1] = OXTarget:addSphereZone({
            coords = zone.deactivate,
            radius = 0.8,
            debug = false,
            drawSprite = true,
            options = {
                {
                    label = 'Deaktiver laser',
                    icon = 'fas fa-power-off',
                    distance = 2.5,
                    canInteract = function()
                        return not DoingAction and not zone.deactivated
                    end,
                    onSelect = function()
                        DoingAction = true

                        if DisableLasersMinigame() then
                            TriggerServerEvent('wasabi_vangelicorobbery:server:deactivateLaserZone', lZoneKey)
                        end

                        DoingAction = false
                    end
                }
            }
        })
    elseif QBTarget then
        local name = 'laser_deactivation' .. lZoneKey
        TargetZones[#TargetZones + 1] = name
        QBTarget:AddCircleZone(name, zone.deactivate, 1.0, {
            name = name,
            debugPoly = false,
        }, {
            options = {
                {
                    label = 'Deactivate Lasers',
                    icon = 'fas fa-power-off',
                    targeticon = 'fas fa-power-off',
                    action = function()
                        DoingAction = true

                        if DisableLasersMinigame() then
                            TriggerServerEvent('wasabi_vangelicorobbery:server:deactivateLaserZone', lZoneKey)
                        end

                        DoingAction = false
                    end,
                    canInteract = function()
                        return not DoingAction and not zone.deactivated
                    end
                }
            },
            distance = 2.5,
        })
    end
end

function InitOpenCamerasTarget()
    local openCam = Config.Robbery.cameras.open

    if OXTarget then
        TargetZones[#TargetZones + 1] = OXTarget:addSphereZone({
            coords = openCam.coords,
            radius = 1.0,
            debug = false,
            drawSprite = true,
            options = {
                {
                    label = 'View Cameras',
                    icon = 'fas fa-video',
                    distance = 2.5,
                    canInteract = function()
                        return not DoingAction
                    end,
                    onSelect = function()
                        OpenCameras()
                    end
                }
            }
        })
    elseif QBTarget then
        local name = 'open_cameras'
        TargetZones[#TargetZones + 1] = name
        QBTarget:AddCircleZone(name, openCam.coords, 1.0, {
            name = name,
            debugPoly = false,
        }, {
            options = {
                {
                    label = 'View Cameras',
                    icon = 'fas fa-video',
                    targeticon = 'fas fa-video',
                    action = function()
                        OpenCameras()
                    end,
                    canInteract = function()
                        return not DoingAction
                    end
                }
            },
            distance = 2.5,
        })
    end
end

function InitLockedDoorTarget(obj, i, label, icon)
    local door = Doors[i]
    if not door then
        Error('Door not found with index: ' .. i)
        return
    end

    if OXTarget then
        OXTarget:addLocalEntity(obj, {
            {
                name = 'door', -- Do not change the name
                label = label,
                icon = icon,
                distance = 2.5,
                canInteract = function()
                    return InRobbery and not DoingAction and not Doors[i].opened
                end,
                onSelect = function()
                    OpenDoor(i)
                end
            }
        })

        TargetEntities[obj] = 'door'
    elseif QBTarget then
        QBTarget:AddTargetEntity(obj, {
            options = {
                {
                    label = label,
                    icon = icon,
                    targeticon = icon,
                    action = function()
                        OpenDoor(i)
                    end,
                    canInteract = function()
                        return InRobbery and not DoingAction and not Doors[i].opened
                    end,
                },
            },
            distance = 2.5,
        })

        TargetEntities[obj] = label
    end
end

---@param type 'trollies' | 'stacks' | 'paintings' | 'displays' | 'lockers' | 'safes' | 'smashes'
function InitLootTarget(type, obj, i, label)
    local loot = GetLootByTypeAndIndex(type, i)

    if OXTarget then
        local options = {
            {
                name = type, -- Do not change the name
                label = label,
                icon = 'fas fa-hand',
                distance = 2.5,
                canInteract = function()
                    return not DoingAction and not loot.taken
                end,
                onSelect = function()
                    GrabLoot(type, i)
                end
            }
        }

        if type == 'stacks' or type == 'lockers' or type == 'smashes' then
            TargetZones[#TargetZones + 1] = OXTarget:addSphereZone({
                coords = loot.coords,
                radius = type == 'stacks' and 0.5 or 0.4,
                debug = false,
                drawSprite = true,
                options = options
            })
        elseif obj then
            OXTarget:addLocalEntity(obj, options)
            TargetEntities[obj] = type
        end
    elseif QBTarget then
        local options = {
            {
                label = label,
                icon = 'fas fa-hand',
                targeticon = 'fas fa-hand',
                action = function()
                    GrabLoot(type, i)
                end,
                canInteract = function()
                    return not DoingAction and not loot.taken
                end
            }
        }

        if type == 'stacks' or type == 'lockers' or type == 'smashes' then
            local name = type .. tostring(i)
            TargetZones[#TargetZones + 1] = name
            QBTarget:AddCircleZone(name, loot.coords, type == 'stacks' and 0.5 or 0.2, {
                name = name,
                debugPoly = false,
            }, {
                options = options,
                distance = 2.5,
            })
        else
            QBTarget:AddTargetEntity(obj, {
                options = options,
                distance = 2.5,
            })
            TargetEntities[obj] = label
        end
    end
end

local enviMinigame = GetResourceState('envi-hack-minigames') == 'started'
local ultraMinigame = GetResourceState('utk_fingerprint') == 'started' and GetResourceState('utk_hackdependency') == 'started'
local ultraKeypadHack = GetResourceState('ultra-keypackhack') == 'started'
local oxlib = GetResourceState('ox_lib') == 'started'

-- must return true or false
function DisableLasersMinigame()
    -- Check for envi-hack-minigames
    if not enviMinigame and not ultraMinigame then
        return MinigameNotFoundFallback({ 'envi-hack-minigames', 'utk_fingerprint', 'utk_hackdependency' })
    end
    local res = promise.new()
    if enviMinigame then
        exports['envi-hack-minigames']:StartFirewallHack('medium', function(success)
            res:resolve(success)
        end)
    elseif ultraMinigame then
        TriggerEvent("utk_fingerprint:Start", 2, 4, 2, function(outcome, reason)
            res:resolve(outcome)
        end)
    end
    return Citizen.Await(res)
end

-- must return true or false
function USBHackMinigame()
    if not enviMinigame and not ultraKeypadHack then
        return MinigameNotFoundFallback({ 'envi-hack-minigames', 'ultra-keypackhack' })
    end
    local res = promise.new()
    if enviMinigame then
        exports['envi-hack-minigames']:StartNoderunnerHack('medium', function(success)
            res:resolve(success)
        end)
    elseif ultraKeypadHack then
        TriggerEvent('ultra-keypadhack', 6, 120, function(outcome, reason)
            res:resolve(outcome == 1)
        end)
    end
    return Citizen.Await(res)
end

-- must return true or false
function LaptopHackMinigame()
    if not enviMinigame and not ultraKeypadHack then
        return MinigameNotFoundFallback({ 'envi-hack-minigames', 'ultra-keypackhack' })
    end
    local res = promise.new()
    if enviMinigame then
        exports['envi-hack-minigames']:StartPasswordHack('medium', function(success)
            res:resolve(success)
        end)
    elseif ultraKeypadHack then
        TriggerEvent('ultra-keypadhack', 6, 120, function(outcome, reason)
            res:resolve(outcome == 1)
        end)
    end
    return Citizen.Await(res)
end

-- must return true or false
function DrillingMinigame()
    if GetResourceState('fivem-drilling') ~= 'started' or GetResourceState('meta_libs') ~= 'started' then
        return MinigameNotFoundFallback({ 'fivem-drilling', 'meta_libs' })
    end

    local res = promise.new()

    TriggerEvent("Drilling:Start", function(success)
        res:resolve(success)
    end)

    return Citizen.Await(res)
end

-- must return true or false
function CrackSafeMinigame()
    if not oxlib then
        return MinigameNotFoundFallback({ 'ox_lib' })
    end

    local difficulties = {
        'easy',
        'medium',
        -- 'hard',
    }

    return exports.ox_lib:skillCheck(difficulties, { 'w', 'a', 's', 'd' })
end

-- must return true or false
function SmashGlassMinigame()
    if not oxlib then
        return MinigameNotFoundFallback({ 'ox_lib' })
    end

    local difficulties = {
        'easy',
        'medium',
        -- 'hard',
    }

    return exports.ox_lib:skillCheck(difficulties, { 'w', 'a', 's', 'd' })
end

function OnPlayerLaserHit(playerBeingHit, hitPos)
    if playerBeingHit then
        StartScreenEffect('DeathFailNeutralIn', 0, false)
        ApplyDamageToPed(PlayerPedId(), 20, true)
    else
        StopScreenEffect('DeathFailNeutralIn')
    end
end

function NotifyCops()
    local coords = Config.Robberies.MXC.start.door.coords
    local streetName = GetStreetNameAtCoord(coords.x, coords.y, coords.z)

    local alert = {
        coords = coords,
        message = 'Juvelran på går',
        dispatchCode = '10-90',
        description = '',
        radius = 0,
        sprite = 434,
        color = 5,
        scale = 1.5,
        length = 3
    }

    exports['ps-dispatch']:CustomAlert(alert)
end


-- Lytt på server-event
RegisterNetEvent('wasabi_vangelicorobbery:client:NotifyCops', function(coords)
    NotifyCops(coords)
end)


-- RegisterNetEvent('wasabi_vangelicorobbery:notifyCops', function(coords, msg)
--     local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
--     SetBlipSprite(blip, 161)
--     SetBlipScale(blip, 1.0)
--     SetBlipColour(blip, 1)
--     SetBlipAsShortRange(blip, false)
--     BeginTextCommandSetBlipName("STRING")
--     AddTextComponentString('Suspicious activity')
--     EndTextCommandSetBlipName(blip)

--     TriggerEvent('wasabi_bridge:notify', msg.title, msg.desc, 'error')

--     Wait(20000)
--     RemoveBlip(blip)
-- end)
