
local doorhacked = false
local PlayerProps = {}
local doorshacked = false
local vaulthacked = false
local currentcoords = nil
local newObj = nil
local reward = nil
local glass = nil
local rewardDisp = nil
local r68initiator = false

QBCore = exports['qb-core']:GetCoreObject()

Citizen.CreateThread(function()
    while QBCore == nil do
        Citizen.Wait(100)
    end

    while QBCore.Functions.GetPlayerData().job == nil do
        Citizen.Wait(100)
    end

    PlayerData = QBCore.Functions.GetPlayerData()

    -- Additional logic can go here if needed after PlayerData is initialized
end)

-- Lager skanner-propsene lokalt (ikke nettverk) og bare én gang per klient.
-- Før ble de laget som nettverks-objekter av ALLE spillere, to ganger hver.
local panelsCreated = false
local function SetupBankProps()
    AddRelationshipGroup('PLAYER')
    AddRelationshipGroup('guards')
    CreateModelHide(997.115, 2647.727, 39.890, 20.0, GetHashKey("kiiya_bank68_prop_sec_keypad"), 1)
    createdObjects = createdObjects or {}
    if panelsCreated then return end
    panelsCreated = true

    for index, panel in pairs(Config.Panels or {}) do
        if panel.PropPos then
            loadModel(panel.PropModel)
            local panelObject = CreateObject(GetHashKey(panel.PropModel), panel.PropPos, false, false, false)
            SetEntityHeading(panelObject, panel.Heading or 0.0)
            FreezeEntityPosition(panelObject, true)
            table.insert(createdObjects, panelObject)
        end
    end
end

RegisterNetEvent('QBCore:Client:OnPlayerLoaded')
AddEventHandler('QBCore:Client:OnPlayerLoaded', function()
    SetupBankProps()
end)

RegisterNetEvent("QBCore:Client:OnJobUpdate")
AddEventHandler("QBCore:Client:OnJobUpdate", function(job)
    PlayerData.job = job
end)

AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then
        return
    end
    -- Før låste hver spiller som logget inn alle bankdørene, også midt i et ran.
    -- Nå låses de bare hvis det ikke pågår et ran.
    QBCore.Functions.TriggerCallback('estrp-r68robbery:server:isActive', function(active)
        if not active then
            CloseVaultDoor()
        end
    end)
    SetupBankProps()
end)

-- Lukker hvelvdøra igjen. Scriptet roterer selve dør-objektet når den
-- åpnes, og dørsystemet setter den ikke tilbake når den låses.
local VAULT_MODEL = `kiiya_bank68_prop_vault_door`
local VAULT_COORDS = vector3(967.965, 2644.764, 39.881)
local VAULT_CLOSED_HEADING = 89.67 -- samme som dør 409 i estrp-DoorSystem
vaultClosing = false
function CloseVaultDoor()
    vaultClosing = true
    local obj = GetClosestObjectOfType(VAULT_COORDS.x, VAULT_COORDS.y, VAULT_COORDS.z, 5.0, VAULT_MODEL, false, false, false)
    if obj ~= 0 and DoesEntityExist(obj) then
        FreezeEntityPosition(obj, false)
        SetEntityHeading(obj, VAULT_CLOSED_HEADING)
        FreezeEntityPosition(obj, true)
    end
end

-- Serveren ber om at bankdørene låses (ved reset / oppstart)
RegisterNetEvent('estrp-r68robbery:client:lockdoors', function()
    VaultDoorOpen = false
    CloseVaultDoor()
end)

-- Vakt: så lenge hvelvet ikke er åpnet i et ran, holdes døra lukket.
-- Tar også tilfellene der døra ikke var lastet inn da den skulle lukkes
-- (spilleren var langt unna), eller noe annet har dreid den opp.
CreateThread(function()
    while true do
        Wait(1000)
        if not VaultDoorOpen then
            local ped = PlayerPedId()
            if #(GetEntityCoords(ped) - VAULT_COORDS) < 60.0 then
                local obj = GetClosestObjectOfType(VAULT_COORDS.x, VAULT_COORDS.y, VAULT_COORDS.z, 5.0, VAULT_MODEL, false, false, false)
                if obj ~= 0 and DoesEntityExist(obj) then
                    local diff = math.abs(((GetEntityHeading(obj) - VAULT_CLOSED_HEADING + 180.0) % 360.0) - 180.0)
                    if diff > 1.0 then
                        FreezeEntityPosition(obj, false)
                        SetEntityHeading(obj, VAULT_CLOSED_HEADING)
                        FreezeEntityPosition(obj, true)
                    end
                end
            end
        end
    end
end)

-- Creates Animation For Smashing Cases
function loadAnimDict(dict)
    while (not HasAnimDictLoaded(dict)) do
        RequestAnimDict(dict)
        Wait(3)
    end
end

guardsspawned = false -- global: deles med functions_open.lua

-- Spawning Guards
local playerGroup = `PLAYER`
local guardsGroup = `guards`

-- Function to spawn guards
RegisterNetEvent('estrp-r68robbery:client:SpawnGuards')
AddEventHandler('estrp-r68robbery:client:SpawnGuards', function(netIds)
    Wait(1000)
    local playerPed = PlayerPedId()
    SetPedRelationshipGroupHash(playerPed, playerGroup)

    for i = 1, #netIds do
        local guard = NetworkGetEntityFromNetworkId(netIds[i])

        SetPedDropsWeaponsWhenDead(guard, false)
        SetEntityHealth(guard, Config.PedParameters.Health)
        SetPedSuffersCriticalHits(guard, Config.PedParameters.Headshots)
        SetCanAttackFriendly(guard, false, true)
        SetPedCombatAttributes(guard, 46, true)
        SetPedCombatAttributes(guard, 0, false)
        SetPedCombatAbility(guard, Config.PedParameters.CombatAbility)
        SetPedAsCop(guard, true)
        SetPedAccuracy(guard, Config.PedParameters.Accuracy)
        SetPedCombatRange(guard, Config.PedParameters.CombatRange)
        SetPedCombatMovement(guard, Config.PedParameters.CombatMovement)
        SetPedFleeAttributes(guard, 0, 0)
        SetPedRelationshipGroupHash(guard, guardsGroup)

        SetRelationshipBetweenGroups(5, guardsGroup, playerGroup)
        SetRelationshipBetweenGroups(5, playerGroup, guardsGroup)
    end
end)

  RegisterNetEvent("estrp-r68robbery:Vault")
AddEventHandler("estrp-r68robbery:Vault", function()
    SpawnTrolleys()
    PacificHRCaseSetup()
    VitrineSetup()
end)


  local doorOpenedTime = 0 



GlassCutting = {
    ['globalObject'] = nil,
    ['globalItem'] = nil
}

RegisterNetEvent("estrp-r68robbery:client:placethermite")
AddEventHandler("estrp-r68robbery:client:placethermite", function()
    PlantingAnim(pos, rot)
end)

RegisterNetEvent('estrp-r68robbery:client:setVitrineState', function(stateType, state, k)
    Config.Targets[k][stateType] = state
end)

RegisterNetEvent('estrp-r68robbery:client:setPCState', function(stateType, state, k)
    Config.PCS[k][stateType] = state
end)

RegisterNetEvent('estrp-r68robbery:client:setPanelState', function(stateType, state, k)
    Config.Panels[k][stateType] = state
end)

RegisterNetEvent('estrp-r68robbery:client:setThermiteState', function(stateType, state, k)
    Config.ThermiteLocations[k][stateType] = state
end)

-- Ensure Planting is properly initialized globally if it's needed
Planting = {
    ['scenes'] = {},
    ['sceneitems'] = {}
}

RegisterNetEvent('estrp-r68robbery:client:particleFx')
AddEventHandler('estrp-r68robbery:client:particleFx', function(pos)
    local plantingConfig = Config.Pacificthermite.Planting
    loadPtfxAsset('scr_ornate_heist')
    UseParticleFxAssetNextCall('scr_ornate_heist')
    local ptfx = StartParticleFxLoopedAtCoord("scr_heist_ornate_thermal_burn", pos, 0.0, 0.0, 0.0, 1.0, false, false, false, false)
    if ptfx then
        print('Particle effect started successfully')
    else
        print('Failed to start particle effect')
    end
    Wait(9000)
    StopParticleFxLooped(ptfx, 0)
end)

-- Utility function to calculate the distance between two vectors
local function GetDistanceBetweenCoords(vec1, vec2)
    return #(vec1 - vec2)
end

-- Function to find the closest scene configuration to the player's position
local function GetClosestSceneConfig(playerPos, sceneConfigs, threshold)
    local closestConfig = nil
    local minDistance = math.huge

    for id, sceneConfig in pairs(sceneConfigs) do
        local scenePos = sceneConfig.scene.pos
        local distance = GetDistanceBetweenCoords(playerPos, scenePos)
        if distance < minDistance and distance <= threshold then
            minDistance = distance
            closestConfig = { id = id, config = sceneConfig }
        end
    end

    return closestConfig
end

function PlantingAnim(k)
    busy = true

    local plantingConfig = Config.Pacificthermite.Planting
    local animDict = 'anim@heists@ornate_bank@thermal_charge'

    loadAnimDict(animDict)
    loadModel(plantingConfig['items'][1])
    loadModel('hei_prop_heist_thermite')

    local ped = PlayerPedId()
    DisableControlAction(19, true)
    DisableControlAction(73, true)
    local pedCo = GetEntityCoords(ped)

    local thresholdDistance = 5.0

    local closestScene = GetClosestSceneConfig(pedCo, plantingConfig['scenecoords'], thresholdDistance)

    if closestScene then
        local pos = closestScene.config.scene.pos
        local rot = closestScene.config.scene.rot
        local ptfx = closestScene.config.scene.ptfx

        local bag = CreateObject(GetHashKey(plantingConfig['items'][1]), pedCo, 1, 1, 0)
        SetEntityCollision(bag, false, true)
        
        Planting['scenes'][1] = NetworkCreateSynchronisedScene(pos, rot, 2, false, false, 1065353216, 0, 1.3)
        NetworkAddPedToSynchronisedScene(ped, Planting['scenes'][1], animDict, plantingConfig['anims'][1][1], 1.5, -4.0, 1, 16, 1148846080, 0)
        NetworkAddEntityToSynchronisedScene(bag, Planting['scenes'][1], animDict, plantingConfig['anims'][1][2], 4.0, -8.0, 1)

        NetworkStartSynchronisedScene(Planting['scenes'][1])
        Wait(1500)
        
        local plantObject = CreateObject(GetHashKey('hei_prop_heist_thermite'), pedCo, 1, 1, 0)
        SetEntityCollision(plantObject, false, true)
        AttachEntityToEntity(plantObject, ped, GetPedBoneIndex(ped, 28422), 0, 0, 0, 0.0, 0.0, 200.0, true, true, false, true, 1, true)
        TriggerServerEvent("estrp-r68robbery:server:removethermite")
        
        Wait(4000)
        DeleteObject(bag)
        DetachEntity(plantObject, 1, 1)
        FreezeEntityPosition(plantObject, true)
        
        TriggerServerEvent('estrp-r68robbery:server:particleFx', ptfx)
        ClearPedTasks(ped)
        Wait(9000)
        DeleteObject(plantObject)

        local Celldoor1 = vector3(963.816, 2646.985, 40.046) 
        local Celldoor2 = vector3(965.017, 2653.786, 39.881) 
        local specificDistanceThreshold = 5.0 

        if GetDistanceBetweenCoords(pos, Celldoor1) <= specificDistanceThreshold then
            TriggerServerEvent('estrp-r68robbery:server:synced', 'firstmelted')
            Notifi({ title = Config.title, text = Text('doorlockmelted'), icon = 'fa-solid fa-toolbox', color = '#9eeb34' })
        elseif GetDistanceBetweenCoords(pos, Celldoor2) <= specificDistanceThreshold then
            TriggerServerEvent('estrp-r68robbery:server:synced', 'secondmelted')
            Notifi({ title = Config.title, text = Text('doorlockmelted'), icon = 'fa-solid fa-toolbox', color = '#9eeb34' })
        else   
        end
    else
    end

    busy = false
end




function Drill(bank, drillIndex)
    if not VaultDoorOpen then
        Notifi({ title = Config.title, text = Text('cantdo'), icon = 'fa-solid fa-vault', color = '#ff0000' })
        return
    end
    if busy or drilling or grabbing then
        Notifi({ title = Config.title, text = Text('busy'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
        return
    end

    drilling = true
    grabNow = true
    robber = true
    TriggerServerEvent('estrp-r68robbery:server:setVitrineState', 'isBusy', true, drillIndex)
    local ped = PlayerPedId()
    local pedCo, pedRotation = GetEntityCoords(ped), GetEntityRotation(ped)
    local animDict = 'anim_heist@hs3f@ig9_vault_drill@laser_drill@'
    loadAnimDict(animDict)
    local bagModel = 'hei_p_m_bag_var22_arm_s'
    loadModel(bagModel)
    local laserDrillModel = 'hei_prop_heist_drill'
    loadModel(laserDrillModel)

    RequestAmbientAudioBank("DLC_HEIST_FLEECA_SOUNDSET", 0)
    RequestAmbientAudioBank("DLC_MPHEIST\\HEIST_FLEECA_DRILL", 0)
    RequestAmbientAudioBank("DLC_MPHEIST\\HEIST_FLEECA_DRILL_2", 0)

    soundId = GetSoundId()

    cam = CreateCam("DEFAULT_ANIMATED_CAMERA", true)
    SetCamActive(cam, true)
    RenderScriptCams(true, 0, 3000, 1, 0)

    bag = CreateObject(GetHashKey(bagModel), pedCo, 1, 0, 0)
    laserDrill = CreateObject(GetHashKey(laserDrillModel), pedCo, 1, 0, 0)

    local vaultPos = Config.Targets[drillIndex].vaultpos
    local vaultRot = Config.Targets[drillIndex].vaultRot

    for i = 1, #Drillanims['anims'] do
        Drillanims['scenes'][i] = NetworkCreateSynchronisedScene(vaultPos, vaultRot, 2, true, false, 1065353216, 0, 1.3)
        NetworkAddPedToSynchronisedScene(ped, Drillanims['scenes'][i], animDict, Drillanims['anims'][i][1], 4.0, -4.0, 1033, 0, 1000.0, 0)
        NetworkAddEntityToSynchronisedScene(bag, Drillanims['scenes'][i], animDict, Drillanims['anims'][i][2], 1.0, -1.0, 1148846080)
        NetworkAddEntityToSynchronisedScene(laserDrill, Drillanims['scenes'][i], animDict, Drillanims['anims'][i][3], 1.0, -1.0, 1148846080)
    end

    NetworkStartSynchronisedScene(Drillanims['scenes'][1])
    PlayCamAnim(cam, 'intro_cam', animDict, vaultPos, vaultRot, 0, 2)
    Wait(GetAnimDuration(animDict, 'intro') * 1000)

    NetworkStartSynchronisedScene(Drillanims['scenes'][2])
    PlayCamAnim(cam, 'drill_straight_start_cam', animDict, vaultPos, vaultRot, 0, 2)
    Wait(GetAnimDuration(animDict, 'drill_straight_start') * 1000)

    NetworkStartSynchronisedScene(Drillanims['scenes'][3])
    PlayCamAnim(cam, 'drill_straight_idle_cam', animDict, vaultPos, vaultRot, 0, 2)
    PlaySoundFromEntity(soundId, "Drill", laserDrill, "DLC_HEIST_FLEECA_SOUNDSET", 1, 0)

    -- Skillcheck fra minibankranet i stedet for det gamle bore-minispillet.
    -- Bore-animasjonen over fortsetter mens man trykker.
    local function onDrillDone(status)
        if status then
            StopSound(soundId)
            NetworkStartSynchronisedScene(Drillanims['scenes'][5])
            PlayCamAnim(cam, 'drill_straight_end_cam', animDict, vaultPos, vaultRot, 0, 2)
            Wait(GetAnimDuration(animDict, 'drill_straight_end') * 1000)
            NetworkStartSynchronisedScene(Drillanims['scenes'][6])
            TriggerServerEvent('estrp-r68robbery:server:rewardItem')
            TriggerServerEvent('estrp-r68robbery:server:setVitrineState', 'isOpened', true, drillIndex)
            TriggerServerEvent('estrp-r68robbery:server:setVitrineState', 'isBusy', false, drillIndex)
            PlayCamAnim(cam, 'exit_cam', animDict, vaultPos, vaultRot, 0, 2)
            Wait(GetAnimDuration(animDict, 'exit') * 1000)
            RenderScriptCams(false, false, 0, 1, 0)
            DestroyCam(cam, false)
            ClearPedTasks(ped)
            DeleteObject(bag)
            DeleteObject(laserDrill)
            drilling = false
        else
            StopSound(soundId)
            NetworkStartSynchronisedScene(Drillanims['scenes'][4])
            PlayCamAnim(cam, 'drill_straight_fail_cam', animDict, vaultPos, vaultRot, 0, 2)
            Wait(GetAnimDuration(animDict, 'drill_straight_fail') * 1000 - 1500)
            RenderScriptCams(false, false, 0, 1, 0)
            DestroyCam(cam, false)
            ClearPedTasks(ped)
            DeleteObject(bag)
            DeleteObject(laserDrill)
            TriggerServerEvent('estrp-r68robbery:server:setVitrineState', 'isOpened', false, drillIndex)
            TriggerServerEvent('estrp-r68robbery:server:setVitrineState', 'isBusy', false, drillIndex)
            Notifi({ title = Config.title, text = Text('overheated'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })  
            drilling = false
            if Config.removedrill then
                TriggerServerEvent("estrp-r68robbery:server:removedrill")
            end
    end
    end
    onDrillDone(R68Ring.run(vaultPos))
end

function VitrineSetup()
    local glassConfig = Config['Safesetup']['Vitrine']
    local random = math.random(1, #glassConfig['rewards'])
    
    loadModel(glassConfig['rewards'][random]['object']['model'])
    loadModel('h4_prop_h4_glass_disp_01a')
    
    glass = CreateObject(GetHashKey('h4_prop_h4_glass_disp_01a'), glassConfig['displayPos'], 1, 1, 0)
    SetEntityHeading(glass, glassConfig['displayHeading'])
    
    if glassConfig['rewards'][random]['vitrineobject'] ~= nil then
        reward = CreateObject(GetHashKey(glassConfig['rewards'][random]['object']['model']), glassConfig['rewardPos'].xy, glassConfig['rewardPos'].z + 0.195, 1, 1, 0)
        SetEntityHeading(reward, glassConfig['rewards'][random]['object']['rot'])
        
        loadModel(glassConfig['rewards'][random]['vitrineobject']['model'])
        rewardDisp = CreateObject(GetHashKey(glassConfig['rewards'][random]['vitrineobject']['model']), glassConfig['rewardPos'], 1, 1, 0)
        SetEntityRotation(rewardDisp, glassConfig['rewards'][random]['vitrineobject']['rot'])
    else
        reward = CreateObject(GetHashKey(glassConfig['rewards'][random]['object']['model']), glassConfig['rewardPos'].xy, glassConfig['rewardPos'].z, 1, 1, 0)
        SetEntityHeading(reward, glassConfig['rewards'][random]['object']['rot'])
    end
    TriggerServerEvent('estrp-r68robbery:server:globalObject', glassConfig['rewards'][random]['object']['model'], random)
end

RegisterNetEvent('estrp-r68robbery:client:globalObject')
AddEventHandler('estrp-r68robbery:client:globalObject', function(object, index)
    print("Objects aadded")
    GlassCutting['globalObject'] = object
    GlassCutting['globalItem'] = Config['Safesetup']['Vitrine']['rewards'][index]['reward']
end)

function GlassCuttingScene()
     if busy or taken or drilling or grabbing then
        Notifi({ title = Config.title, text = Text('cantdo'), icon = 'fa-solid fa-vault', color = '#ff0000' })
        return
    end

    sceneObject = GetClosestObjectOfType(964.394, 2656.730, 38.585, 1.0, GetHashKey('h4_prop_h4_glass_disp_01a'), 0, 0, 0)
    if sceneObject == 0 or not GlassCutting['globalObject'] or not VaultDoorOpen then
        Notifi({ title = Config.title, text = Text('cantdo'), icon = 'fa-solid fa-vault', color = '#ff0000' })
        return
    end
    busy = true
    local ped = PlayerPedId()
    local pedCo, pedRotation = GetEntityCoords(ped), GetEntityRotation(ped)
    local animDict = 'anim@scripted@heist@ig16_glass_cut@male@'
    scenePos = GetEntityCoords(sceneObject)
    sceneRot = GetEntityRotation(sceneObject)
    globalObj = GetClosestObjectOfType(964.394, 2656.730, 38.585, 5.0, GetHashKey(GlassCutting['globalObject']), 0, 0, 0)
    loadAnimDict(animDict)
    RequestScriptAudioBank('DLC_HEI4/DLCHEI4_GENERIC_01', -1)

    cam = CreateCam("DEFAULT_ANIMATED_CAMERA", true)
    SetCamActive(cam, true)
    RenderScriptCams(true, 0, 3000, 1, 0)

    for k, v in pairs(VitrineAnims['items']) do
        loadModel(v)
        VitrineAnims['sceneitems'][k] = CreateObject(GetHashKey(v), pedCo, 1, 1, 0)
    end

    newObj = CreateObject(GetHashKey('h4_prop_h4_glass_disp_01b'), GetEntityCoords(sceneObject), 1, 1, 0)
    SetEntityHeading(newObj, GetEntityHeading(sceneObject))
     -- Ensure control over the entity
     while not NetworkHasControlOfEntity(newObj) do
         Citizen.Wait(1)
         NetworkRequestControlOfEntity(newObj)
     end

    for i = 1, #VitrineAnims['anims'] do
        VitrineAnims['scenes'][i] = NetworkCreateSynchronisedScene(scenePos, sceneRot, 2, true, false, 1065353216, 0, 1.3)
        NetworkAddPedToSynchronisedScene(ped, VitrineAnims['scenes'][i], animDict, VitrineAnims['anims'][i][1], 4.0, -4.0, 1033, 0, 1000.0, 0)
        NetworkAddEntityToSynchronisedScene(VitrineAnims['sceneitems'][1], VitrineAnims['scenes'][i], animDict, VitrineAnims['anims'][i][2], 1.0, -1.0, 1148846080)
        NetworkAddEntityToSynchronisedScene(VitrineAnims['sceneitems'][2], VitrineAnims['scenes'][i], animDict, VitrineAnims['anims'][i][3], 1.0, -1.0, 1148846080)
        if i ~= 5 then
            NetworkAddEntityToSynchronisedScene(sceneObject, VitrineAnims['scenes'][i], animDict, VitrineAnims['anims'][i][4], 1.0, -1.0, 1148846080)
        else
            NetworkAddEntityToSynchronisedScene(newObj, VitrineAnims['scenes'][i], animDict, VitrineAnims['anims'][i][4], 1.0, -1.0, 1148846080)
        end
    end

    local sound1 = GetSoundId()
    local sound2 = GetSoundId()
    TriggerServerEvent("estrp-r68robbery:server:synced", "r68Cutted")
    NetworkStartSynchronisedScene(VitrineAnims['scenes'][1])
    PlayCamAnim(cam, 'enter_cam', animDict, scenePos, sceneRot, 0, 2)
    Wait(GetAnimDuration(animDict, 'enter') * 1000)

    NetworkStartSynchronisedScene(VitrineAnims['scenes'][3])
    PlaySoundFromEntity(sound1, "StartCutting", VitrineAnims['sceneitems'][2], 'DLC_H4_anims_glass_cutter_Sounds', true, 80)
    loadPtfxAsset('scr_ih_fin')
    UseParticleFxAssetNextCall('scr_ih_fin')
    fire1 = StartParticleFxLoopedOnEntity('scr_ih_fin_glass_cutter_cut', VitrineAnims['sceneitems'][2], 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1065353216, 0.0, 0.0, 0.0, 1065353216, 1065353216, 1065353216, 0)
    PlayCamAnim(cam, 'cutting_loop_cam', animDict, scenePos, sceneRot, 0, 2)
    Wait(GetAnimDuration(animDict, 'cutting_loop') * 1000)
    StopSound(sound1)
    StopParticleFxLooped(fire1)

    NetworkStartSynchronisedScene(VitrineAnims['scenes'][4])
    PlaySoundFromEntity(sound2, "Overheated", VitrineAnims['sceneitems'][2], 'DLC_H4_anims_glass_cutter_Sounds', true, 80)
    UseParticleFxAssetNextCall('scr_ih_fin')
    fire2 = StartParticleFxLoopedOnEntity('scr_ih_fin_glass_cutter_overheat', VitrineAnims['sceneitems'][2], 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1065353216, 0.0, 0.0, 0.0)
    PlayCamAnim(cam, 'overheat_react_01_cam', animDict, scenePos, sceneRot, 0, 2)
    Wait(GetAnimDuration(animDict, 'overheat_react_01') * 1000)
    StopSound(sound2)
    StopParticleFxLooped(fire2)

    DeleteObject(sceneObject)
    NetworkStartSynchronisedScene(VitrineAnims['scenes'][5])
    Wait(2000)
    DeleteObject(globalObj)
    TriggerServerEvent('estrp-r68robbery:server:CutrewardItem', GlassCutting['globalItem'], nil, 'reward')
    PlayCamAnim(cam, 'success_cam', animDict, scenePos, sceneRot, 0, 2)
    Wait(GetAnimDuration(animDict, 'success') * 1000 - 2000)
    DeleteObject(VitrineAnims['sceneitems'][1])
    DeleteObject(VitrineAnims['sceneitems'][2])
    ClearPedTasks(ped)
    RenderScriptCams(false, false, 0, 1, 0)
    DestroyCam(cam, false)
    busy = false
    taken = true
    TriggerServerEvent("estrp-r68robbery:server:synced", "RemoveItems")
    if Config.removecutter then
    TriggerServerEvent("estrp-r68robbery:server:removecutter")
    end
end

PanelHack = {
    ['anims'] = {
        {'action_var_01', 'action_var_01_ch_prop_ch_usb_drive01x', 'action_var_01_prop_phone_ing'},
        {'hack_loop_var_01', 'hack_loop_var_01_ch_prop_ch_usb_drive01x', 'hack_loop_var_01_prop_phone_ing'},
        {'success_react_exit_var_01', 'success_react_exit_var_01_ch_prop_ch_usb_drive01x', 'success_react_exit_var_01_prop_phone_ing'},
        {'fail_react', 'fail_react_ch_prop_ch_usb_drive01x', 'fail_react_prop_phone_ing'},
        {'reattempt', 'reattempt_ch_prop_ch_usb_drive01x', 'reattempt_prop_phone_ing'},
    },
    ['scenes'] = {}
}

local usb = nil
local phone = nil

RegisterNetEvent('estrp-r68robbery:client:PanelAction')
AddEventHandler('estrp-r68robbery:client:PanelAction', function(k)
    pacificpanel = Config.Panels[k]['PropModel']
    local ped = PlayerPedId()
    local pedCo, pedRotation = GetEntityCoords(ped), GetEntityRotation(ped)
    local animDict = 'anim_heist@hs3f@ig1_hack_keypad@arcade@male@'
    local usbhash = 'ch_prop_ch_usb_drive01x'
    local phonehash = 'prop_phone_ing'
    loadAnimDict(animDict)
    loadModel(usbhash)
    loadModel(phonehash)

     usb = CreateObject(GetHashKey(usbhash), pedCo, 1, 1, 0)
     phone = CreateObject(GetHashKey(phonehash), pedCo, 1, 1, 0)
     local panel = GetClosestObjectOfType(pedCo, 6.0, GetHashKey(pacificpanel), false, false, false)

    for i = 1, #PanelHack['anims'] do
        PanelHack['scenes'][i] = NetworkCreateSynchronisedScene(GetEntityCoords(panel), GetEntityRotation(panel), 2, true, false, 1065353216, 0, 1.3)
        NetworkAddPedToSynchronisedScene(ped, PanelHack['scenes'][i], animDict, PanelHack['anims'][i][1], 4.0, -4.0, 1033, 0, 1000.0, 0)
        NetworkAddEntityToSynchronisedScene(usb, PanelHack['scenes'][i], animDict, PanelHack['anims'][i][2], 1.0, -1.0, 1148846080)
        NetworkAddEntityToSynchronisedScene(phone, PanelHack['scenes'][i], animDict, PanelHack['anims'][i][3], 1.0, -1.0, 1148846080)
    end

    NetworkStartSynchronisedScene(PanelHack['scenes'][1])
    Wait(4000)
    NetworkStartSynchronisedScene(PanelHack['scenes'][2])
    Wait(2000)
end)

RegisterNetEvent('estrp-r68robbery:client:OpenDoor')
AddEventHandler('estrp-r68robbery:client:OpenDoor', function(k, success)
    pacificpanel = Config.Panels[k]['PropModel']
    local ped = PlayerPedId()
    local pedCo, pedRotation = GetEntityCoords(ped), GetEntityRotation(ped)
    local animDict = 'anim_heist@hs3f@ig1_hack_keypad@arcade@male@'
    local usbModel = 'ch_prop_ch_usb_drive01x'
    local phoneModel = 'prop_phone_ing'
    loadAnimDict(animDict)
    loadModel(usbModel)
    loadModel(phoneModel)

    local panel = GetClosestObjectOfType(pedCo, 6.0, GetHashKey(pacificpanel), false, false, false)
    
    if not panel then
        print("No object nearby!")
        return
    end
if success then
    Notifi({ title = Config.title, text = Text('doorunlocked'), icon = 'fa-solid fa-door-open', color = '#32a852' })
    if k == 1 then
    TriggerServerEvent('estrp-r68robbery:server:synced', 'doortovault')
    end
    if k == 2 then
    TriggerServerEvent('estrp-r68robbery:server:synced', 'tomanagers')
    end
    if k == 3 then
    TriggerServerEvent('estrp-r68robbery:server:synced', 'togarage')
    end
    NetworkStartSynchronisedScene(PanelHack['scenes'][3])
    Wait(4000)
    DeleteObject(usb)
    DeleteObject(phone)
    ClearPedTasks(ped)
    else
    NetworkStartSynchronisedScene(PanelHack['scenes'][4])
    Wait(4000)
    DeleteObject(usb)
    DeleteObject(phone)
    ClearPedTasks(ped)
    end
end)


function R68VaultDrill()
    if busy or not r68heist or not panel3enabled or VaultDoorOpen then
        Notifi({ title = Config.title, text = Text('cantdo'), icon = 'fa-solid fa-vault', color = '#ff0000' })
        return
    end
    busy = true
    robber = true
    local ped = PlayerPedId()
    local pedCo = GetEntityCoords(ped)
    local animDict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@'
    local drillCo = vector3(968.425, 2645.401, 39.967)
    local drillRot = vector3(0.000, 0.000, -90.000)
   
    loadModel('prop_estlandia_drill_01')
    loadAnimDict(animDict)
    loadModel('hei_p_m_bag_var22_arm_s')
    RequestAmbientAudioBank("DLC_HEIST_FLEECA_SOUNDSET", 0)
    RequestAmbientAudioBank("DLC_MPHEIST\\HEIST_FLEECA_DRILL", 0)
    RequestAmbientAudioBank("DLC_MPHEIST\\HEIST_FLEECA_DRILL_2", 0)
    
    
    TaskPlayAnim(ped, animDict, "machinic_loop_mechandplayer", -8.0, -8.0, -1, 1, 0, 0, 0, 0)

    Wait(2000)
    ClearPedTasks(ped)
    
    drill = CreateObject(GetHashKey('prop_estlandia_drill_01'), drillCo, true, true, false)
    TriggerServerEvent("estrp-r68robbery:server:removethermal")
    SetEntityRotation(drill, drillRot)
    FreezeEntityPosition(drill, true)
    soundId = GetSoundId()
    PlaySoundFromEntity(soundId, "Drill", drill, "DLC_HEIST_FLEECA_SOUNDSET", 1, 0)
    loadPtfxAsset('scr_fbi5a')
     UseParticleFxAssetNextCall('scr_fbi5a')
    ptfx = StartNetworkedParticleFxLoopedOnEntity('scr_bio_grille_cutting', drill, -0.10, -0.55, 0.25, 0.0, 90.0, 0.0, 1.2, false, false, false)
    
    local drillActive = true
    Citizen.CreateThread(function()
        while drillActive and DoesEntityExist(drill) do
            for i = 1, 4 do
                if not drillActive or not DoesEntityExist(drill) then break end
                SetEntityCoords(drill, GetEntityCoords(drill) + vector3(0.0015, 0.0015, 0.0015))
                Citizen.Wait(100)
                if not drillActive or not DoesEntityExist(drill) then break end
                SetEntityCoords(drill, GetEntityCoords(drill) - vector3(0.0015, 0.0015, 0.0015))
                Citizen.Wait(100)
                if not drillActive or not DoesEntityExist(drill) then break end
                SetEntityCoords(drill, GetEntityCoords(drill) - vector3(-0.0015, 0.0015, 0.0015))
                Citizen.Wait(100)
                if not drillActive or not DoesEntityExist(drill) then break end
                SetEntityCoords(drill, GetEntityCoords(drill) + vector3(-0.0015, 0.0015, 0.0015))
            end
            Citizen.Wait(10000)
        end
    end)
    lib.progressBar({
        duration = Config.DrillVault,
        label = Text("drillingvault"),
        useWhileDead = false,
        canCancel = false,
        disable = {
            car = false,
            move = false,
            combat = false,
        },
    })
    drillActive = false
    if ptfx then
        StopParticleFxLooped(ptfx, 0)
    end
    if DoesEntityExist(drill) then
        DeleteObject(drill)
    end
    busy = false
    StopSound(soundId)
    ReleaseSoundId(soundId)
    TriggerServerEvent("estrp-r68robbery:server:synced", "openvault") 
    Notifi({ title = Config.title, text = Text("vaultopen"), icon = 'fa-solid fa-vault', color = '#07eb16' })
end

RegisterNetEvent('estrp-r68robbery:client:plantc4', function()
    R68BankC4Minigame()
end)

function openTimerInput()
    local mdialog = lib.inputDialog(Text("plantingc4"), 
        { {
        type = "slider",
        label = Text('c4timer'),
        default = 20,
        min = 20,
        max = 60,
        step = 5,
        required = true,
        allowCancel = false
    }
})
    if not mdialog then 
        Notifi({ title = Config.title, text = Text('inputfailed'), icon = 'fa-solid fa-explosion', color = '#9eeb34' })
        return 
    end
local kogus = tonumber(mdialog[1])
    if mdialog ~= nil then
        local timer = tonumber(kogus) * 1000 -- convert seconds to milliseconds
        local seconds = tonumber(kogus) -- convert seconds to milliseconds
        bombplant(timer)
        bombset = true
    else
        Notifi({ title = Config.title, text = Text('inputfailed'), icon = 'fa-solid fa-explosion', color = '#9eeb34' })
    end
  end
    
-- Animation
function bombplant(timer, kogus)
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            local targetCoords = vector3(967.950, 2645.507, 39.833)
            local dst = #(coords - targetCoords)

            if dst <= 5.0 then
                loadAnimDict("anim@heists@ornate_bank@thermal_charge")
                loadModel("hei_p_m_bag_var22_arm_s")

                SetEntityHeading(ped, 89.07)
                Citizen.Wait(100)

                local rotx, roty, rotz = table.unpack(GetEntityRotation(ped))
                local bagscene = NetworkCreateSynchronisedScene(targetCoords.x, targetCoords.y, targetCoords.z, rotx, roty, rotz + 1.1, 2, false, false, 1065353216, 0, 1.3)
                local bag = CreateObject(GetHashKey("hei_p_m_bag_var22_arm_s"), targetCoords.x, targetCoords.y, targetCoords.z, true, true, false)

                SetEntityCollision(bag, false, false)
                NetworkAddPedToSynchronisedScene(ped, bagscene, "anim@heists@ornate_bank@thermal_charge", "thermal_charge", 1.2, -4.0, 1, 16, 1148846080, 0)
                NetworkAddEntityToSynchronisedScene(bag, bagscene, "anim@heists@ornate_bank@thermal_charge", "bag_thermal_charge", 4.0, -8.0, 1)

                NetworkStartSynchronisedScene(bagscene)
                Citizen.Wait(1500)

                local x, y, z = table.unpack(GetEntityCoords(ped))
                local bomba = CreateObject(GetHashKey("ch_prop_ch_explosive_01a"), x, y, z + 160, true, true, true)

                SetEntityCollision(bomba, false, false)
                AttachEntityToEntity(bomba, ped, GetPedBoneIndex(ped, 28422), 0, 0, 0, 0, 0, 200.0, true, true, false, true, 1, true)
                Citizen.Wait(2000)
                DeleteObject(bag)

                DetachEntity(bomba, 1, 1)
                FreezeEntityPosition(bomba, true)
                local seconds = timer / 1000 -- convert milliseconds to seconds
                local durtimer = timer -- duration in milliseconds

                NetworkStopSynchronisedScene(bagscene)
                Notifi({ title = Config.title, text = Text('c4planted') .. seconds .. Text('seconds'), duration = durtimer , icon = 'fa-solid fa-explosion', color = '#9eeb34' })
                TriggerServerEvent("estrp-r68robbery:removec4")
                ClearPedTasks(ped)
                Citizen.Wait(timer)

                AddExplosion(targetCoords.x, targetCoords.y, targetCoords.z, 47, 140.0, true, false, 4.0)
                DeleteObject(bomba)
                r68initiator = true
                TriggerServerEvent("estrp-r68robbery:server:synced", "vaultblown")
        end
end

----- Functions:

local isSpawned = false

local spawnedTrolleys = {} -- Store spawned trolley entity handles

function SpawnTrolleys()
    -- Før: hvis samme spiller hacket PC-en i et nytt ran, låste klienten seg (evig løkke)
    if isSpawned then return end
    local AmountSpawned = 0
    local MaxAmount = math.random(Config.MinTrolleys, Config.MaxTrolleys)
    local bankData = Config.Safesetup

    if not bankData then return end -- Ensure the bank exists

    local spawnedLocations = {} -- Store trolley positions to avoid duplicates

    while AmountSpawned < MaxAmount do
        for trolleyKey, trolleyData in pairs(bankData.trollys) do
            if AmountSpawned < MaxAmount then
                local try = math.random(3)
                if try == 1 then
                    if not isSpawned then
                        local TrolleyChance = math.random(100)
                        if TrolleyChance <= 50 then
                            local loc = trolleyData[1] 
                            local heading = trolleyData[trolleyKey .. "heading"] or 0

                            local alreadySpawned = false
                            for _, spawnedLoc in pairs(spawnedLocations) do
                                if #(loc - spawnedLoc) < 1.0 then
                                    alreadySpawned = true
                                    break
                                end
                            end

                            if not alreadySpawned then
                                local TrolleyLoot = math.random(100)
                                local ObjHash = 269934519

                                if TrolleyLoot <= Config.GoldChance then 
                                    ObjHash = 2007413986 
                                end
                        loadModel(ObjHash)
                        Wait(200)
                                local TrolleyObj = CreateObject(ObjHash, loc.x, loc.y, loc.z, 1, 0, 0)
                                local NetID = NetworkGetNetworkIdFromEntity(TrolleyObj)
                                TriggerServerEvent('estrp-r68robbery:server:TrolleySync', "Trolleys", k, ObjHash, NetID)
                                SetEntityHeading(TrolleyObj, heading)
                                PlaceObjectOnGroundProperly(TrolleyObj)
                                table.insert(spawnedLocations, loc)
                                table.insert(spawnedTrolleys, TrolleyObj)
                                AmountSpawned = AmountSpawned + 1
                                if AmountSpawned == MaxAmount then break end
                            end
                        end
                    end
                end
            end
        end
    end
    isSpawned = true
end
function AddTrolleyTargets(tray, hash, trolleyid)
    CreateThread(function()
        local options = {
            {
                name = "Trolleys_",
                event = "estrp-r68robbery:grabbingevent",
                icon = "fas fa-hand",
                label = Text("grab"), 
                tray = tray,
                model = hash,
                trolleyid = trolleyid,
            }
        }


        local parameters = {
            options = options,
            distance = 1.0
        }

        exports.qtarget:AddTargetEntity(tray, parameters)
    end)
end


RegisterNetEvent('estrp-r68robbery:removeTrolleyZoneClient')
AddEventHandler('estrp-r68robbery:removeTrolleyZoneClient', function(trolleyNetId)
    local trolley = NetworkGetEntityFromNetworkId(trolleyNetId)
    if DoesEntityExist(trolley) then
        exports.qtarget:RemoveTargetEntity(trolley)
    else
    end
end)

RegisterNetEvent('estrp-r68robbery:grabbingevent')
AddEventHandler('estrp-r68robbery:grabbingevent', function()
    local ped = PlayerPedId()
    local pedCo = GetEntityCoords(ped)

    -- Define trolley models
    local trolleyModels = {
        [GetHashKey("ch_prop_gold_trolly_01a")] = "estrp-r68robbery:grabgold",
        [GetHashKey("hei_prop_hei_cash_trolly_01")] = "estrp-r68robbery:grab"
    }

    -- Find the closest trolley within 2.0 range
    for hash, event in pairs(trolleyModels) do
        local trolley = GetClosestObjectOfType(pedCo, 2.0, hash, false, false, false)
        if DoesEntityExist(trolley) then
            TriggerEvent(event)
            return
        end
    end
    print("No trolley found nearby")
end)

--Syncing Event
RegisterNetEvent('estrp-r68robbery:client:TrolleySync', function(type, trolleyid, arg1, arg2)
            if type ~= "Trolleys" then return end

    CreateThread(function()
        local maxAttempts = 50
        local attempts = 0
        local entity = NetworkGetEntityFromNetworkId(arg2)

        -- Wait until the entity exists and is fully streamed in
        -- (andre spillere får aldri kontroll over tralla, så vi venter bare på at den finnes)
        while not DoesEntityExist(entity) and attempts < maxAttempts do
            Wait(100)
            entity = NetworkGetEntityFromNetworkId(arg2)
            attempts = attempts + 1
        end

        if not DoesEntityExist(entity) then
            print(("Failed to find trolley entity for target (ID: %s, after %s attempts)"):format(tostring(arg2), attempts))
            return
        end

        -- Small delay to ensure collision & rendering are stable
        Wait(300)

        -- Finally add target once entity is confirmed to exist
        AddTrolleyTargets(entity, arg1, trolleyid)
    end)
end)


-- Create a global table to store trolleys
local Trolleys = {}

function EmoteCancel()
    ClearPedTasks(GetPlayerPed(-1))
    ClearPedTasksImmediately(PlayerPedId())
    DestroyAllProps()
end

function DestroyAllProps()
    for _,v in pairs(PlayerProps) do
      DeleteEntity(v)
    end
end

function LoadPropDict(model)
    while not HasModelLoaded(GetHashKey(model)) do
      RequestModel(GetHashKey(model))
      Wait(10)
    end
  end

-- ✅ Helper to safely load a model
function loadModel(model)
    if not HasModelLoaded(model) then
        RequestModel(model)
        local timeout = 0
        while not HasModelLoaded(model) and timeout < 5000 do
            Wait(10)
            timeout = timeout + 10
        end
    end

    if not HasModelLoaded(model) then
        print("^1 Failed to load model: " .. tostring(model))
        return false
    end
    return true
end

  function loadPtfxAsset(dict)
    while not HasNamedPtfxAssetLoaded(dict) do
        RequestNamedPtfxAsset(dict)
        Citizen.Wait(50)
	end
end

function loadAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        RequestAnimDict(dict)
        Citizen.Wait(50)
    end
end

-- Create a global table to store trolleys
local Trolleys = {}

RegisterNetEvent('estrp-r68robbery:grab')
AddEventHandler('estrp-r68robbery:grab', function(name)
    if busy or drilling or grabbing then
        Notifi({ title = Config.title, text = Text('busy'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
        return
    end

    grabbing = true
    disableinput = true

    local ped = PlayerPedId()
    local model = "hei_prop_heist_cash_pile"

    -- Get the closest trolley object
    Trolley = GetClosestObjectOfType(GetEntityCoords(ped), 2.0, `hei_prop_hei_cash_trolly_01`, false, false, false)
    if not DoesEntityExist(Trolley) then
        grabbing = false
        disableinput = false
        return
    end
    local trolleyNetId = NetworkGetNetworkIdFromEntity(Trolley)
    TriggerServerEvent('estrp-r68robbery:removeTrolleyZone', trolleyNetId)

    local CashAppear = function()
        local pedCoords = GetEntityCoords(ped)
        local grabmodel = GetHashKey(model)

        RequestModel(grabmodel)
        while not HasModelLoaded(grabmodel) do
            Citizen.Wait(100)
        end

        local grabobj = CreateObject(grabmodel, pedCoords, true)

        -- Configure the cash pile entity
        SetEntityInvincible(grabobj, true)
        SetEntityNoCollisionEntity(grabobj, ped)
        SetEntityVisible(grabobj, false, false)
        AttachEntityToEntity(grabobj, ped, GetPedBoneIndex(ped, 60309), 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, false, false, false, false, 0, true)

        local startedGrabbing = GetGameTimer()

        -- Create a thread to manage the cash appearance during the animation
        Citizen.CreateThread(function()
            while GetGameTimer() - startedGrabbing < 37000 do
                Citizen.Wait(1)
                DisableControlAction(0, 73, true)
                if HasAnimEventFired(ped, `CASH_APPEAR`) then
                    if not IsEntityVisible(grabobj) then
                        SetEntityVisible(grabobj, true, false)
                    end
                end
                if HasAnimEventFired(ped, `RELEASE_CASH_DESTROY`) then
                    if IsEntityVisible(grabobj) then
                        SetEntityVisible(grabobj, false, false)
                    end
                end
            end
            DeleteObject(grabobj)
        end)
    end

    local trollyobj = Trolley
    local emptyobj = `hei_prop_hei_cash_trolly_03`

    -- Check if the trolley is already being interacted with
    if IsEntityPlayingAnim(trollyobj, "anim@heists@ornate_bank@grab_cash", "cart_cash_dissapear", 3) then
        grabbing = false
        disableinput = false
        return
    end

    local baghash = `hei_p_m_bag_var22_arm_s`

    -- Request the necessary animation dictionary and models
    RequestAnimDict("anim@heists@ornate_bank@grab_cash")
    RequestModel(baghash)
    RequestModel(emptyobj)
    while not HasAnimDictLoaded("anim@heists@ornate_bank@grab_cash") or not HasModelLoaded(emptyobj) or not HasModelLoaded(baghash) do
        Citizen.Wait(100)
    end

    -- Ensure control over the trolley entity
    while not NetworkHasControlOfEntity(trollyobj) do
        Citizen.Wait(1)
        NetworkRequestControlOfEntity(trollyobj)
    end

    local bag = CreateObject(baghash, GetEntityCoords(PlayerPedId()), true, false, false)
    local scene1 = NetworkCreateSynchronisedScene(GetEntityCoords(trollyobj), GetEntityRotation(trollyobj), 2, false, false, 1065353216, 0, 1.3)

    -- Add entities to the synchronized scene
    NetworkAddPedToSynchronisedScene(ped, scene1, "anim@heists@ornate_bank@grab_cash", "intro", 1.5, -4.0, 1, 16, 1148846080, 0)
    NetworkAddEntityToSynchronisedScene(bag, scene1, "anim@heists@ornate_bank@grab_cash", "bag_intro", 4.0, -8.0, 1)
    
    NetworkStartSynchronisedScene(scene1)
    Citizen.Wait(1500)

    -- Trigger the cash appearance function
    CashAppear()

    -- Create and start the grabbing scene
    local scene2 = NetworkCreateSynchronisedScene(GetEntityCoords(trollyobj), GetEntityRotation(trollyobj), 2, false, false, 1065353216, 0, 1.3)
    NetworkAddPedToSynchronisedScene(ped, scene2, "anim@heists@ornate_bank@grab_cash", "grab", 1.5, -4.0, 1, 16, 1148846080, 0)
    NetworkAddEntityToSynchronisedScene(bag, scene2, "anim@heists@ornate_bank@grab_cash", "bag_grab", 4.0, -8.0, 1)
    NetworkAddEntityToSynchronisedScene(trollyobj, scene2, "anim@heists@ornate_bank@grab_cash", "cart_cash_dissapear", 4.0, -8.0, 1)
    NetworkStartSynchronisedScene(scene2)
    Citizen.Wait(37000)

    -- Create and start the exit scene
    local scene3 = NetworkCreateSynchronisedScene(GetEntityCoords(trollyobj), GetEntityRotation(trollyobj), 2, false, false, 1065353216, 0, 1.3)
    NetworkAddPedToSynchronisedScene(ped, scene3, "anim@heists@ornate_bank@grab_cash", "exit", 1.5, -4.0, 1, 16, 1148846080, 0)
    NetworkAddEntityToSynchronisedScene(bag, scene3, "anim@heists@ornate_bank@grab_cash", "bag_exit", 4.0, -8.0, 1)
    NetworkStartSynchronisedScene(scene3)

    -- Create a new trolley and replace the old one
    NewTrolley = CreateObject(emptyobj, GetEntityCoords(trollyobj) + vector3(0.0, 0.0, -0.985), true)
    SetEntityRotation(NewTrolley, GetEntityRotation(trollyobj))
    while not NetworkHasControlOfEntity(NewTrolley) do
        Citizen.Wait(1)
        NetworkRequestControlOfEntity(NewTrolley)
    end
    -- Insert the new trolley into the table
    table.insert(Trolleys, NewTrolley)

    DeleteObject(trollyobj)
    PlaceObjectOnGroundProperly(NewTrolley)
    Citizen.Wait(1800)
    DeleteObject(bag)
    --SetPedComponentVariation(ped, 5, 45, 0, 0)

    -- Clean up
    RemoveAnimDict("anim@heists@ornate_bank@grab_cash")
    SetModelAsNoLongerNeeded(emptyobj)
    SetModelAsNoLongerNeeded(baghash)
    disableinput = false

    -- Trigger the server event to reward the player with cash
    TriggerServerEvent("estrp-r68robbery:rewardCash")

    grabbing = false
end)

RegisterNetEvent('estrp-r68robbery:client:toggletaken', function()
    
 end)

RegisterNetEvent('estrp-r68robbery:client:synced')
AddEventHandler('estrp-r68robbery:client:synced', function(syncevent, index, index2)
    local ped = PlayerPedId()
    local pedCo = GetEntityCoords(ped)
    if syncevent == 'doortovault' then
    main = true
    r68heist = true
    r68initiator = true
    elseif syncevent == 'tomanagers' then
            r68initiator = true
            r68heist = true
    elseif syncevent == 'enablepanel3' then
            panel3enabled = true
            r68initiator = true
            r68heist = true
    elseif syncevent == 'togarage' then    
           r68initiator = true
           r68heist = true
    elseif syncevent == 'r68Cutted' then
            r68Cutted = true
    elseif syncevent == 'firstmelted' then
            initiatorpacific = true
            r68heist = true
    elseif syncevent == 'secondmelted' then
            initiatorpacific = true
            r68heist = true
    elseif syncevent == 'RemoveItems' then
        DeleteEntity(glass)
        DeleteEntity(reward)
        DeleteEntity(rewardDisp)  
    elseif syncevent == 'openvault' then
            local VaultModel = "kiiya_bank68_prop_vault_door"
            local VaultCoords = vector3(967.965, 2644.764, 39.881)-- rot: 306.4
            vaultClosing = false
            r68initiator = true
            VaultDoorOpen = true
        
                -- Handle bank vault door
                local VaultObj = GetClosestObjectOfType(VaultCoords, 5.0, GetHashKey(VaultModel), false, false, false)
                if VaultObj ~= 0 and DoesEntityExist(VaultObj) then
                    local openheading = 342.294  -- Use the bank's door heading
                    Citizen.CreateThread(function()
                        while DoesEntityExist(VaultObj) and not vaultClosing do
                            local closedheading = GetEntityHeading(VaultObj)
        
                            -- If the door is not at the desired heading, adjust it
                        if math.abs(closedheading - openheading) > 0.5 then
                            -- Smoothly adjust the heading
                            SetEntityHeading(VaultObj, closedheading - 0.5)
                        else
                            -- Freeze the door in the open state
                            FreezeEntityPosition(VaultObj, true)
                            break
                        end
                            Citizen.Wait(10) -- Smooth transition with a delay
                         end
                    end)
                end
    elseif syncevent == 'vaultblown' then
            local VaultModel = "kiiya_bank68_prop_vault_door"
            local VaultCoords = vector3(967.965, 2644.764, 39.881)
            local VaultObj = GetClosestObjectOfType(VaultCoords, 5.0, GetHashKey(VaultModel), false, false, false)
            vaultClosing = false
            r68initiator = true
            VaultDoorOpen = true
            SetEntityHeading(VaultObj, 342.294)
    elseif syncevent == 'finishheist' then
         for k, v in pairs(Config.Targets) do
        if v["isOpened"] then  -- Only update if it's true
            Config.Targets[k]["isOpened"] = false
        end
     end
     for k, v in pairs(Config.PCS) do
        if v["isHacked"] then  -- Only update if it's true
            Config.PCS[k]["isHacked"] = false
        end
     end
     for k, v in pairs(Config.Panels) do
        if v["isOpened"] then  -- Only update if it's true
            Config.Panels[k]["isOpened"] = false
        end
     end
     for k, v in pairs(Config.ThermiteLocations) do
        if v["isPlaced"] then  -- Only update if it's true
            Config.ThermiteLocations[k]["isPlaced"] = false
        end
     end
        main = false
        r68heist = false
        r68initiator = false
        panel3enabled = false
        r68Cutted = false
        VaultDoorOpen = false
        CloseVaultDoor()
        guardsspawned = false
        isSpawned = false
        taken = false
        GlassCutting['globalObject'] = nil
        GlassCutting['globalItem'] = nil
        if DoesEntityExist(reward) then
            DeleteObject(reward)
        end
        if DoesEntityExist(glass) then
            DeleteObject(glass)
        end
        if DoesEntityExist(rewardDisp) then
            DeleteObject(rewardDisp)
        end
        if DoesEntityExist(newObj) then
            DeleteObject(newObj)
        end
        if DoesEntityExist(spawnedVehicle) then
            DeleteEntity(spawnedVehicle)
        end
       if spawnedTrolleys then
            for _, trolley in ipairs(spawnedTrolleys) do
                if DoesEntityExist(trolley) then
                    while not NetworkHasControlOfEntity(trolley) do
                        Citizen.Wait(1)
                        NetworkRequestControlOfEntity(trolley)
                    end
                    DeleteEntity(trolley)
                end
            end
        else
        end
        -- Clear the table after removing the trolleys
        Trolleys = {}
        spawnedTrolleys = {}
            if DoesEntityExist(NewTrolley) then
                while not NetworkHasControlOfEntity(NewTrolley) do
                    Citizen.Wait(1)
                    NetworkRequestControlOfEntity(NewTrolley)
                end
                DeleteObject(NewTrolley)
            end
        TriggerServerEvent("estrp-r68robbery:removeguards")
    end
end)

-- Client-Side Script to Handle Reset
RegisterNetEvent("estrp-r68robbery:resetRobberyClient")
AddEventHandler("estrp-r68robbery:resetRobberyClient", function()
    -- Reset all necessary variables and entities on each client
    main = false
    r68heist = false
    r68initiator = false
    panel3enabled = false
    r68Cutted = false
    VaultDoorOpen = false
    TriggerServerEvent('estrp-r68robbery:server:synced', 'finishheist')
    for _, trolley in ipairs(Trolleys) do
        if DoesEntityExist(trolley) then
            while not NetworkHasControlOfEntity(trolley) do
                Citizen.Wait(1)
                NetworkRequestControlOfEntity(trolley)
            end
            DeleteObject(trolley)
            Citizen.Wait(100) -- Wait a bit between deletions to avoid any timing issues
        end
    end
    -- Clear the table after removing the trolleys
    Trolleys = {}
    if DoesEntityExist(reward) then
        DeleteObject(reward)
    end
    if DoesEntityExist(glass) then
        DeleteObject(glass)
    end
    if DoesEntityExist(rewardDisp) then
        DeleteObject(rewardDisp)
    end
    if DoesEntityExist(newObj) then
        DeleteObject(newObj)
    end
    if spawnedTrolleys then
            for _, trolley in ipairs(spawnedTrolleys) do
                if DoesEntityExist(trolley) then
                    while not NetworkHasControlOfEntity(trolley) do
                        Citizen.Wait(1)
                        NetworkRequestControlOfEntity(trolley)
                    end
                    DeleteEntity(trolley)
                end
            end
        else
        end
        -- Clear the table after removing the trolleys
        Trolleys = {}
            if DoesEntityExist(NewTrolley) then
                while not NetworkHasControlOfEntity(NewTrolley) do
                    Citizen.Wait(1)
                    NetworkRequestControlOfEntity(NewTrolley)
                end
                DeleteObject(NewTrolley)
            end
    TriggerServerEvent("estrp-r68robbery:removeguards")
end)

RegisterNetEvent('estrp-r68robbery:grabgold')
AddEventHandler('estrp-r68robbery:grabgold', function(name)
     -- Check if the player is already drilling or grabbing to avoid conflicts
     if busy or drilling or grabbing then
        Notifi({ title = Config.title, text = Text('busy'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
        return
    end

    -- Set the player to a grabbing state and disable input
    grabbing = true
    disableinput = true
    local ped = PlayerPedId()
    local model = "ch_prop_gold_bar_01a"

    Trolley = GetClosestObjectOfType(GetEntityCoords(ped), 2.0, 2007413986, false, false, false)
    if not DoesEntityExist(Trolley) then
        grabbing = false
        disableinput = false
        return
    end
    local trolleyNetId = NetworkGetNetworkIdFromEntity(Trolley)
    TriggerServerEvent('estrp-r68robbery:removeTrolleyZone', trolleyNetId)
    
    local CashAppear = function()
	    local pedCoords = GetEntityCoords(ped)
        local grabmodel = GetHashKey(model)

        RequestModel(grabmodel)
        while not HasModelLoaded(grabmodel) do
            Citizen.Wait(100)
        end
	    local grabobj = CreateObject(grabmodel, pedCoords, true)

	    --FreezeEntityPosition(grabobj, true)
	    SetEntityInvincible(grabobj, true)
	    SetEntityNoCollisionEntity(grabobj, ped)
	    SetEntityVisible(grabobj, false, false)
	    AttachEntityToEntity(grabobj, ped, GetPedBoneIndex(ped, 60309), 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, false, false, false, false, 0, true)
	    local startedGrabbing = GetGameTimer()

	    Citizen.CreateThread(function()
		    while GetGameTimer() - startedGrabbing < 37000 do
			    Citizen.Wait(1)
			    DisableControlAction(0, 73, true)
			    if HasAnimEventFired(ped, `CASH_APPEAR`) then
				    if not IsEntityVisible(grabobj) then
					    SetEntityVisible(grabobj, true, false)
				    end
			    end
			    if HasAnimEventFired(ped, `RELEASE_CASH_DESTROY`) then
				    if IsEntityVisible(grabobj) then
                        SetEntityVisible(grabobj, false, false)
				    end
			    end
		    end
		    DeleteObject(grabobj)
	    end)
    end
	local trollyobj = Trolley
    local emptyobj = `hei_prop_hei_cash_trolly_03`

	if IsEntityPlayingAnim(trollyobj, "anim@heists@ornate_bank@grab_cash", "cart_cash_dissapear", 3) then
		grabbing = false
		disableinput = false
		return
    end
    local baghash =`hei_p_m_bag_var22_arm_s`

    RequestAnimDict("anim@heists@ornate_bank@grab_cash")
    RequestModel(baghash)
    RequestModel(emptyobj)
    while not HasAnimDictLoaded("anim@heists@ornate_bank@grab_cash") or not HasModelLoaded(emptyobj) or not HasModelLoaded(baghash) do
        Citizen.Wait(100)
    end
	while not NetworkHasControlOfEntity(trollyobj) do
		Citizen.Wait(1)
		NetworkRequestControlOfEntity(trollyobj)
	end
	local bag = CreateObject(`hei_p_m_bag_var22_arm_s`, GetEntityCoords(PlayerPedId()), true, false, false)
    local scene1 = NetworkCreateSynchronisedScene(GetEntityCoords(trollyobj), GetEntityRotation(trollyobj), 2, false, false, 1065353216, 0, 1.3)

	NetworkAddPedToSynchronisedScene(ped, scene1, "anim@heists@ornate_bank@grab_cash", "intro", 1.5, -4.0, 1, 16, 1148846080, 0)
    NetworkAddEntityToSynchronisedScene(bag, scene1, "anim@heists@ornate_bank@grab_cash", "bag_intro", 4.0, -8.0, 1)
    
	NetworkStartSynchronisedScene(scene1)
	Citizen.Wait(1500)
	CashAppear()
	local scene2 = NetworkCreateSynchronisedScene(GetEntityCoords(trollyobj), GetEntityRotation(trollyobj), 2, false, false, 1065353216, 0, 1.3)

	NetworkAddPedToSynchronisedScene(ped, scene2, "anim@heists@ornate_bank@grab_cash", "grab", 1.5, -4.0, 1, 16, 1148846080, 0)
	NetworkAddEntityToSynchronisedScene(bag, scene2, "anim@heists@ornate_bank@grab_cash", "bag_grab", 4.0, -8.0, 1)
	NetworkAddEntityToSynchronisedScene(trollyobj, scene2, "anim@heists@ornate_bank@grab_cash", "cart_cash_dissapear", 4.0, -8.0, 1)
	NetworkStartSynchronisedScene(scene2)
	Citizen.Wait(37000)
	local scene3 = NetworkCreateSynchronisedScene(GetEntityCoords(trollyobj), GetEntityRotation(trollyobj), 2, false, false, 1065353216, 0, 1.3)

	NetworkAddPedToSynchronisedScene(ped, scene3, "anim@heists@ornate_bank@grab_cash", "exit", 1.5, -4.0, 1, 16, 1148846080, 0)
	NetworkAddEntityToSynchronisedScene(bag, scene3, "anim@heists@ornate_bank@grab_cash", "bag_exit", 4.0, -8.0, 1)
	NetworkStartSynchronisedScene(scene3)

    -- Create a new trolley and replace the old one
    NewTrolley = CreateObject(emptyobj, GetEntityCoords(trollyobj) + vector3(0.0, 0.0, -0.985), true)
    SetEntityRotation(NewTrolley, GetEntityRotation(trollyobj))
    while not NetworkHasControlOfEntity(NewTrolley) do
        Citizen.Wait(1)
        NetworkRequestControlOfEntity(NewTrolley)
    end
    -- Insert the new trolley into the table
    table.insert(Trolleys, NewTrolley)

	DeleteObject(trollyobj)
    PlaceObjectOnGroundProperly(NewTrolley)
	Citizen.Wait(1800)
	DeleteObject(bag)
    --SetPedComponentVariation(ped, 5, 45, 0, 0)
	RemoveAnimDict("anim@heists@ornate_bank@grab_cash")
	SetModelAsNoLongerNeeded(emptyobj)
    SetModelAsNoLongerNeeded(`hei_p_m_bag_var22_arm_s`)
    disableinput = false
    TriggerServerEvent("estrp-r68robbery:server:rewardItemtrolley")
    grabbing = false
    exports.qtarget:RemoveZone('trolly')
end)

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then
        return
    end
    if DoesEntityExist(spawnedVehicle) then
            DeleteEntity(spawnedVehicle)
        end
    main = false
    r68heist = false
    r68initiator = false
    panel3enabled = false
    r68Cutted = false
    VaultDoorOpen = false
    CloseVaultDoor()
    -- Clear the table after removing the trolleys
    Trolleys = {}
    if DoesEntityExist(reward) then
        DeleteObject(reward)
    end
    if DoesEntityExist(glass) then
        DeleteObject(glass)
    end
    if DoesEntityExist(rewardDisp) then
        DeleteObject(rewardDisp)
    end
    if DoesEntityExist(newObj) then
        DeleteObject(newObj)
    end
    if spawnedTrolleys then
            for _, trolley in ipairs(spawnedTrolleys) do
                if DoesEntityExist(trolley) then
                    while not NetworkHasControlOfEntity(trolley) do
                        Citizen.Wait(1)
                        NetworkRequestControlOfEntity(trolley)
                    end
                    DeleteEntity(trolley)
                end
            end
        else
        end
        -- Clear the table after removing the trolleys
        Trolleys = {}
            if DoesEntityExist(NewTrolley) then
                while not NetworkHasControlOfEntity(NewTrolley) do
                    Citizen.Wait(1)
                    NetworkRequestControlOfEntity(NewTrolley)
                end
                DeleteObject(NewTrolley)
            end
    for _, obj in ipairs(createdObjects) do
        if DoesEntityExist(obj) then
            DeleteObject(obj)
        end
    end
end)

--- Cleanup
AddEventHandler("estrp-r68robbery:cleanUp", function()
    Trolley1 = CreateObject(`hei_prop_hei_cash_trolly_01`, 261.7045, 213.5948, 100.6834, 1, 1, 0)
    Trolley2 = CreateObject(`hei_prop_hei_cash_trolly_01`, 262.5791, 216.3151, 100.6834, 1, 1, 0)
    Trolley3 = CreateObject(`hei_prop_hei_cash_trolly_01`, 266.2763, 215.3343, 100.6834, 1, 1, 0)
    Trolley4 = CreateObject(`hei_prop_hei_cash_trolly_01`, 265.2409, 212.0511, 100.6834, 1, 1, 0)
    Trolley5 = CreateObject(`hei_prop_hei_cash_trolly_01`, 254.9456, 215.9076, 100.6834, 1, 1, 0)
    Trolley6 = CreateObject(`hei_prop_hei_cash_trolly_01`, 255.7405, 218.8257, 100.6834, 1, 1, 0)
    local emptyobj = `hei_prop_hei_cash_trolly_03`
    for i = 1, 3, 1 do -- full trolley clean
        if DoesEntityExist(Trolley1) then
            DeleteObject(Trolley1)
        end
        if DoesEntityExist(Trolley2) then
            DeleteObject(Trolley2)
        end
        if DoesEntityExist(Trolley3) then
            DeleteObject(Trolley3)
        end
        if DoesEntityExist(Trolley4) then
            DeleteObject(Trolley4)
        end
        if DoesEntityExist(Trolley5) then
            DeleteObject(Trolley5)
        end
        if DoesEntityExist(Trolley6) then
            DeleteObject(Trolley6)
        end       
        if DoesEntityExist(emptyobj) then
            DeleteEntity(emptyobj)
        end
    end
end)
