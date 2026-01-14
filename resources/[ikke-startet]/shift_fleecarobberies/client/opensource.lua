-----------------For support, scripts, and more----------------
--------------- https://discord.gg/wasabiscripts  -------------
---------------------------------------------------------------
if not wsb then return Error(_L('no_wsb', GetCurrentResourceName())) end

function InitStartDoorTarget(obj, robberyLoc)
    if OXTarget then
        local name = 'startRobbery' .. robberyLoc

        OXTarget:addLocalEntity(obj, {
            {
                name = name,
                label = 'Start fleeca bankran',
                icon = 'fas fa-gun',
                distance = 2.5,
                canInteract = function()
                    return GlobalState[State.ROBBERYSTATUS .. robberyLoc] == Status.NOTSTARTED
                end,
                onSelect = function()
                    TriggerServerEvent('wasabi_fleecarobberies:startRobbery', robberyLoc)
                end
            }
        })

        TargetEntities[robberyLoc][obj] = name
    elseif QBTarget then
        local label = 'Start fleeca bankran' .. robberyLoc

        QBTarget:AddTargetEntity(obj, {
            options = {
                {
                    label = label,
                    icon = 'fas fa-gun',
                    targeticon = 'fas fa-gun',
                    action = function()
                        TriggerServerEvent('wasabi_fleecarobberies:startRobbery', robberyLoc)
                    end,
                    canInteract = function()
                        return GlobalState[State.ROBBERYSTATUS .. robberyLoc] == Status.NOTSTARTED
                    end,
                },
            },
            distance = 2.5,
        })

        TargetEntities[robberyLoc][obj] = label
    end
end

function InitSellingTarget(npc)
    if OXTarget then
        OXTarget:addLocalEntity(npc, {
            {
                label = 'Sell Loot',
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

function InitLaserDeactivationTarget(lZoneKey, robberyLoc)
    local zone = LaserZones[robberyLoc][lZoneKey]
    if not zone then
        Error('Laser zone not found with key: ' .. lZoneKey)
        return
    end

    if OXTarget then
        TargetZones[robberyLoc][#TargetZones[robberyLoc] + 1] = OXTarget:addSphereZone({
            coords = zone.deactivate,
            radius = 0.3,
            debug = false,
            drawSprite = true,
            options = {
                {
                    label = 'Deactivate Lasers',
                    icon = 'fas fa-power-off',
                    distance = 2.5,
                    canInteract = function()
                        return not DoingAction and not zone.deactivated
                    end,
                    onSelect = function()
                        DoingAction = true

                        if DisableLasersMinigame() then
                            TriggerServerEvent('wasabi_fleecarobberies:server:deactivateLaserZone', lZoneKey, robberyLoc)
                        end

                        DoingAction = false
                    end
                }
            }
        })
    elseif QBTarget then
        local name = 'laser_deactivation_' .. lZoneKey .. robberyLoc
        TargetZones[robberyLoc][#TargetZones[robberyLoc] + 1] = name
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
                            TriggerServerEvent('wasabi_fleecarobberies:server:deactivateLaserZone', lZoneKey, robberyLoc)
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

function InitOpenCamerasTarget(robberyLoc)
    local openCam = Config.Robberies[robberyLoc].cameras.open

    if OXTarget then
        TargetZones[robberyLoc][#TargetZones[robberyLoc] + 1] = OXTarget:addSphereZone({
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
                        OpenCameras(robberyLoc)
                    end
                }
            }
        })
    elseif QBTarget then
        local name = 'open_cameras'
        TargetZones[robberyLoc][#TargetZones[robberyLoc] + 1] = name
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
                        OpenCameras(robberyLoc)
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

function InitLockedDoorTarget(obj, robberyLoc, i, label, icon)
    local door = Doors[robberyLoc][i]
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
                    return InRobbery[robberyLoc] and not DoingAction and not Doors[robberyLoc][i].opened
                end,
                onSelect = function()
                    OpenDoor(i, robberyLoc)
                end
            }
        })

        TargetEntities[robberyLoc][obj] = 'door'
    elseif QBTarget then
        QBTarget:AddTargetEntity(obj, {
            options = {
                {
                    label = label,
                    icon = icon,
                    targeticon = icon,
                    action = function()
                        OpenDoor(i, robberyLoc)
                    end,
                    canInteract = function()
                        return InRobbery[robberyLoc] and not DoingAction and not Doors[robberyLoc][i].opened
                    end,
                },
            },
            distance = 2.5,
        })

        TargetEntities[robberyLoc][obj] = label
    end
end

---@param type 'trollies' | 'stacks' | 'paintings' | 'displays' | 'lockers' | 'safes' | 'smashes'
function InitLootTarget(type, obj, i, label, robberyLoc)
    local loot = GetLootByTypeAndIndex(type, i, robberyLoc)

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
                    GrabLoot(type, i, robberyLoc)
                end
            }
        }

        if type == 'stacks' or type == 'lockers' or type == 'smashes' then
            TargetZones[robberyLoc][#TargetZones[robberyLoc] + 1] = OXTarget:addSphereZone({
                coords = loot.coords,
                radius = type == 'stacks' and 0.5 or 0.2,
                debug = false,
                drawSprite = true,
                options = options
            })
        elseif obj then
            OXTarget:addLocalEntity(obj, options)
            TargetEntities[robberyLoc][obj] = type
        end
    elseif QBTarget then
        local options = {
            {
                label = label,
                icon = 'fas fa-hand',
                targeticon = 'fas fa-hand',
                action = function()
                    GrabLoot(type, i, robberyLoc)
                end,
                canInteract = function()
                    return not DoingAction and not loot.taken
                end
            }
        }

        if type == 'stacks' or type == 'lockers' then
            local name = type .. tostring(i)
            TargetZones[robberyLoc][#TargetZones[robberyLoc] + 1] = name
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
            TargetEntities[robberyLoc][obj] = label
        end
    end
end

local enviMinigame = GetResourceState('envi-hack-minigames') == 'started'
local ultraMinigame = GetResourceState('utk_fingerprint') == 'started' and GetResourceState('utk_hackdependency') == 'started'
local ultraKeypadHack = GetResourceState('ultra-keypackhack') == 'started'
local tggMinigames = GetResourceState('tgg-minigames') == 'started'

local oxlib = GetResourceState('ox_lib') == 'started'

-- must return true or false
function DisableLasersMinigame()
    -- Check for envi-hack-minigames
    if not enviMinigame and not ultraKeypadHack and not tggMinigames then
        return MinigameNotFoundFallback({ 'envi-hack-minigames', 'ultra-keypackhack', 'tgg-minigames'})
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
            elseif tggMinigames then
    exports['tgg-minigames']:Keys({
        numberOfStages = 4,
        instantFail = true,
        useLetters = true,
        useNumbers = true,
        timePerStage = 30,
        numberOfKeys = 15,
        penaltySeconds = 4,
    }, function(success)
        res:resolve(success)
    end)
    end

    return Citizen.Await(res)
end

-- must return true or false
function USBHackMinigame()
    if not enviMinigame and not ultraKeypadHack and not tggMinigames then
        return MinigameNotFoundFallback({ 'envi-hack-minigames', 'ultra-keypackhack', 'tgg-minigames'})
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
            elseif tggMinigames then
    exports['tgg-minigames']:Keys({
        numberOfStages = 4,
        instantFail = true,
        useLetters = true,
        useNumbers = true,
        timePerStage = 30,
        numberOfKeys = 15,
        penaltySeconds = 4,
    }, function(success)
        res:resolve(success)
    end)
    end
    return Citizen.Await(res)
end

-- must return true or false
function LaptopHackMinigame()
    if not enviMinigame and not ultraKeypadHack and not tggMinigames then
        return MinigameNotFoundFallback({ 'envi-hack-minigames', 'ultra-keypackhack', 'tgg-minigames'})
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
                elseif tggMinigames then
    exports['tgg-minigames']:Keys({
        numberOfStages = 4,
        instantFail = true,
        useLetters = true,
        useNumbers = true,
        timePerStage = 30,
        numberOfKeys = 15,
        penaltySeconds = 4,
    }, function(success)
        res:resolve(success)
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
        ApplyDamageToPed(wsb.cache.ped, 20, true)
    else
        StopScreenEffect('DeathFailNeutralIn')
    end
end


 RegisterNetEvent('wasabi_fleecarobberies:notifyCops', function(coords, msg, desc)
     exports['ps-dispatch']:FleecaBankRobbery({
        coords = coords,
        message = msg or 'Bankran pågår',
        description = desc or '',
    })
end)
