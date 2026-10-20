local isCuffed = false
local currentCuffType = "cuffs"
local currentCuffCondition = false
local npwd = GetResourceState("npwd") == "started"

local cuffSounds = {
    cuffs = {"cuff", "uncuff"},
    zipties = {"zip", "unzip"}
}
local cuffModels = {
    cuffs = `police_cuffs`,
    zipties = `police_zip_tie_positioned`
}
local cuffAnims = {
    back = {
        dict = "mp_arresting",
        name = "idle"
    },
    front = {
        dict = "anim@move_m@prisoner_cuffed",
        name = "idle"
    }
}
local cuffInfo = {
    cuffs = {
        back = {
            pos = vec3(0.0, 0.07, 0.03),
            rot = vec3(10.0, 115.0, -65.0)
        },
        front = {
            pos = vec3(-0.025, 0.0, 0.085),
            rot = vec3(10.0, 75.0, 0.0)
        }
    },
    zipties = {
        back = {
            pos = vec3(0.01, 0.06, 0.035),
            rot = vec3(-90.0, 110.0, -65.0)
        },
        front = {
            pos = vec3(-0.02, 0.0, 0.085),
            rot = vec3(100.0, 75.0, 0.0)
        }
    }
}

local handsUpStatus = false
local holdingHands = false
local handsAnimType = "hu"
local handsAnim = {
    hu = {
        dict = "missminuteman_1ig_2",
        name = "handsup_enter"
    },
    huk = {
        dict = "random@arrests@busted",
        name = "idle_c"
    },
    hukEnter = {
        dict = "random@arrests",
        name = "kneeling_arrest_idle"
    },
    hukEnter2 = {
        dict = "random@arrests@busted",
        name = "enter"
    }
}

local function handsUpGround(ped)
    if not handsUpStatus then return end
    lib.requestAnimDict("random@arrests")
    TaskPlayAnim(ped, "random@arrests", "kneeling_arrest_idle", 1.0, 1.0, -1, 2, 0, false, false, false)
    Wait(1000)

    if handsUpStatus then
        TaskPlayAnim(ped, "random@arrests@busted", "enter", 1.0, 1.0, -1, 2, 0, false, false, false)
        Wait(1000)
    end
    RemoveAnimDict("random@arrests")
end

local function toggleHandsUp(status, animType)
    local state = Player(cache.serverId).state
    if state.gettingCuffed or state.isCuffed or state.isCuffing then return end 

    if npwd then
        exports.npwd:setPhoneDisabled(status)
    end

    exports.ox_target:disableTargeting(status)
    state:set("handsUp", status, true)
    handsUpStatus = status
    local ped = cache.ped

    
    if status then
        local anim = handsAnim[animType]
        local huk = animType == "huk"
        local flag = huk and 1 or 50
        local blendIn = huk and 1.5 or 8.0
        handsAnimType = animType

        lib.requestAnimDict(anim.dict)
        if huk then handsUpGround(ped) end

        if not handsUpStatus then return end
        TaskPlayAnim(ped, anim.dict, anim.name, blendIn, 8.0, -1, flag, 0, false, false, false)

        DisablePlayerFiring(cache.playerId, true)
        lib.disableControls:Add(140, 141, 142, 25, 24, 257)
        LocalPlayer.state.invBusy = true
        
        CreateThread(function()
            -- Noclip, ragdoll and other scripts can clear the animation while
            -- handsUpStatus stays true, which leaves ox_target disabled with no
            -- visible hands-up. Put the hands down once no hands-up anim plays.
            local graceUntil = GetGameTimer() + 3000
            local nextCheck = 0

            while handsUpStatus do
                Wait(0)
                lib.disableControls()

                local now = GetGameTimer()
                if now > graceUntil and now > nextCheck then
                    nextCheck = now + 500
                    local playing = false
                    for _, a in pairs(handsAnim) do
                        if IsEntityPlayingAnim(cache.ped, a.dict, a.name, 3) then
                            playing = true
                            break
                        end
                    end

                    if not playing then
                        toggleHandsUp(false)
                    end
                end
            end
        end)

        return RemoveAnimDict(anim.dict)
    end

    for _, anim in pairs(handsAnim) do
        if IsEntityPlayingAnim(ped, anim.dict, anim.name, 3) then
            StopAnimTask(ped, anim.dict, anim.name, 4.0)
        end
    end
    DisablePlayerFiring(cache.playerId, false)
    lib.disableControls:Remove(140, 141, 142, 25, 24, 257)
    LocalPlayer.state.invBusy = false
end

local function playsound(entity, sound)
    while not RequestScriptAudioBank("audiodirectory/nd_police", false) do Wait(0) end
    
    local soundId = GetSoundId()

    PlaySoundFromEntity(soundId, sound, entity, "nd_police_soundset", true)
    ReleaseSoundId(soundId)
    ReleaseNamedScriptAudioBank("audiodirectory/nd_police")
end

local function playAnimation(ped, dict, name)
	TaskPlayAnim(ped, dict, name, 5.0, 5.0, -1, 49, 0, 0, 0, 0)
end 

local function disablePlayer(ped, animDict, animName)
    playAnimation(ped, animDict, animName)
    SetEnableHandcuffs(ped, true)
    SetCurrentPedWeapon(ped, `WEAPON_UNARMED`, true)
    DisablePlayerFiring(cache.playerId, true)
    Wait(1000)
end

local function enablePlayer(ped, entity)
    local sound = cuffSounds[currentCuffType]
    if sound and entity then
        playsound(entity or cache.ped, sound[2])
        DeleteEntity(entity)
    end

    SetEnableHandcuffs(ped, false)
    ClearPedTasks(ped)
    DisablePlayerFiring(cache.playerId, false)
    local state = Player(cache.serverId).state
    state:set("isCuffed", false, true)
    isCuffed = false
end

local function setCuffed(enabled, angle, cuffType)
    if not enabled or isCuffed then
        isCuffed = false
        currentCuffCondition = false
        local state = Player(cache.serverId).state
        state:set("isCuffed", false, true)
        state:set("cuffType", false, true)
        exports.ox_target:disableTargeting(false)
        return npwd and exports.npwd:setPhoneDisabled(false)
    end

    toggleHandsUp(false)

    local ped = cache.ped
    local model = cuffModels[cuffType]
    local anim = cuffAnims[angle]
    local position = cuffInfo[cuffType]?[angle]
    if not model or not anim or not position then return end
    
    currentCuffType = cuffType
    currentCuffCondition = Player(cache.serverId).state.cuffCondition or false
    local pos, rot = position.pos, position.rot
    local state = Player(cache.serverId).state
    state:set("isCuffed", true, true)
    state:set("cuffType", cuffType, true)
    exports.ox_target:disableTargeting(true)

    if npwd then
        exports.npwd:setPhoneDisabled(true)
    end

    local entity = CreateObject(model, 0, 0, 0, true, true, true)
    AttachEntityToEntity(entity, ped, GetPedBoneIndex(ped, 0x49D9), pos.x, pos.y, pos.z, rot.x, rot.y, rot.z, true, true, false, true, 1, true)
    ClearPedTasksImmediately(ped)
    lib.requestAnimDict(anim.dict)

    isCuffed = true
    local veh = nil
    local preventExitVeh = false
    local sound = cuffSounds[currentCuffType]

    if sound then
        CreateThread(function()
            while not DoesEntityExist(entity) do Wait(0) end
            Wait(500)
            playsound(entity, sound[2])
        end)
    end

    CreateThread(function()
        lib.disableControls:Add(140, 141, 142, 25, 59)
        disablePlayer(ped, anim.dict, anim.name)

        while isCuffed do
            Wait(0)
            lib.disableControls()
            local vehEntering = GetVehiclePedIsEntering(ped)
            
            if vehEntering ~= 0 then
                local seat = GetSeatPedIsTryingToEnter(ped)
                if GetVehicleDoorAngleRatio(vehEntering, seat+1) < 0.2 then
                    ClearPedTasks(ped)
                end
            end

            if veh and preventExitVeh then
                DisableControlAction(0, 23, true)
            end
        end
    end)

    CreateThread(function()
        while isCuffed do
            Wait(200)
            ped = cache.ped
            veh = cache.vehicle

            if veh then
                preventExitVeh = GetVehicleDoorAngleRatio(veh, cache.seat+1) < 0.2
            end

            if not IsEntityPlayingAnim(ped, anim.dict, anim.name, 3) then
                disablePlayer(ped, anim.dict, anim.name)
            end
            if IsPedUsingActionMode(ped) then
                SetPedUsingActionMode(ped, false, -1, "DEFAULT_ACTION")
            end
        end

        lib.disableControls:Remove(140, 141, 142, 25, 59)
        enablePlayer(ped, entity)

        lib.requestAnimDict("mp_arresting")
        local coords = GetEntityCoords(ped)
        local rot = GetEntityRotation(ped)
        if angle == "back" then
            TaskPlayAnimAdvanced(ped, "mp_arresting", "b_uncuff", coords.x, coords.y, coords.z, rot.x, rot.y, rot.z, 8.0, 8.0, 2500, 33, 0.6)
        else
            TaskPlayAnimAdvanced(ped, "mp_arresting", "b_uncuff", coords.x, coords.y, coords.z, rot.x, rot.y, rot.z, 1.0, 1.0, 1300, 33, 0.68)
        end
    end)

    if cuffType == "zipties" and currentCuffCondition and currentCuffCondition <= 25 then
        CreateThread(function()
            local breakDelay = math.max(15000, math.floor(15000 + (currentCuffCondition / 25) * 30000))
            Wait(breakDelay)

            if not isCuffed or currentCuffType ~= "zipties" then return end
            if (Player(cache.serverId).state.cuffCondition or 100) > 25 then return end

            lib.notify({
                type = "inform",
                description = "De slitte stripsene glipper, og du kommer deg løs"
            })
            TriggerServerEvent("ND_Police:breakWornZipties")
        end)
    end
end

local function getAngle(ped, targetPed, pedCoords, targetPedCoords)
    local targetForwardVector = GetEntityForwardVector(targetPed)
    local vectorToPed = pedCoords-targetPedCoords

    local normalizedPed = vectorToPed/#(vectorToPed)
    local normalizedTarget = targetForwardVector/#(targetForwardVector)

    local dotProduct = normalizedPed.x*normalizedTarget.x + normalizedPed.y*normalizedTarget.y + normalizedPed.z*normalizedTarget.z
    return dotProduct > 0 and "front" or "back"
end

local function normalCuffPlayer(ped, targetPed, targetPlayer, cuffType, slot, itemName)
    local dict = "mp_arresting"
    local coords = GetEntityCoords(ped)
    local targetState = Player(targetPlayer).state
    if targetState.gettingCuffed or targetState.isCuffing or targetState.isCuffed then return end

    local angle = getAngle(ped, targetPed, coords, GetEntityCoords(targetPed))
    TriggerServerEvent("ND_Police:syncNormalCuff", targetPlayer, angle, cuffType, slot, itemName)
    Wait(100)

    lib.requestAnimDict(dict)
    playAnimation(ped, dict, "a_uncuff")
    Wait(1000)
    ClearPedTasks(ped)
end

local function agressiveCuffPlayer(ped, targetPed, targetPlayer, cuffType, slot, itemName)
    local dict = "mp_arrest_paired"
    local coords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)
    local targetState = Player(targetPlayer).state
    if targetState.gettingCuffed or targetState.isCuffing or targetState.isCuffed then return end

    local playerState = Player(cache.serverId).state
    playerState:set("isCuffing", true, true)

    TriggerServerEvent("ND_Police:syncAgressiveCuff", targetPlayer, "back", cuffType, slot, heading, itemName)
    Wait(100)

    lib.requestAnimDict(dict)
    TaskPlayAnim(ped, dict, "cop_p2_back_left", 8.0, -8.0, 4000, 33, 0, false, false, false)

    while not targetState.gettingCuffed do
        targetState = Player(targetPlayer).state
        Wait(10)
    end

    AttachEntityToEntity(ped, targetPed, 11816, -0.1, -0.55, 0.0, 0.0, 0.0, -20.0, false, false, false, false, 20, false)

    while targetState.gettingCuffed do
        targetState = Player(targetPlayer).state
        Wait(100)
    end

    DetachEntity(ped)
    playerState:set("isCuffing", false, true)

    if IsEntityPlayingAnim(ped, dict, "cop_p2_back_left", 3) then
        StopAnimTask(ped, dict, "cop_p2_back_left", 2.0)
    end
end

local function getPlayerFromPed(ped)
    if not ped or not DoesEntityExist(ped) then return end

    local playerId = NetworkGetPlayerIndexFromPed(ped)
    if not playerId or playerId < 0 then return end

    local serverId = GetPlayerServerId(playerId)
    if not serverId or serverId <= 0 then return end

    return serverId, playerId
end

local function IsPedCuffed(ped)
    local targetPlayer = getPlayerFromPed(ped)
    if not targetPlayer then return false end

    local targetState = Player(targetPlayer).state
    return targetState.isCuffed
end

local function targetHasCuffType(ped, cuffType)
    local targetPlayer = getPlayerFromPed(ped)
    if not targetPlayer then return false end

    local targetState = Player(targetPlayer).state
    return targetState.isCuffed and targetState.cuffType == cuffType
end

local function canCuffPed(ped, cuffType)
    if cuffType == "cuffs" or cuffType == "zipties" then
        return true, false
    end

    local anim = handsAnim["hu"]
    if IsEntityPlayingAnim(ped, anim.dict, anim.name, 3) then
        return true, false
    end

    anim = handsAnim["huk"]
    if IsEntityPlayingAnim(ped, anim.dict, anim.name, 3) then
        return true, true
    end
end

local function uncuffPed(ped, cuffType)
    if not ped or not DoesEntityExist(ped) then return end

    lib.requestAnimDict("mp_arresting")
    playAnimation(cache.ped, "mp_arresting", "a_uncuff")
    Wait(1000)
    ClearPedTasks(cache.ped)

    local serverId = getPlayerFromPed(ped)
    if not serverId then return end

    TriggerServerEvent("ND_Police:uncuffPed", serverId, cuffType)
    StopEscortPlayer(serverId)
end

local function cuffPed(ped, cuffType, slot, itemName, targetPlayer)
    if not ped or not DoesEntityExist(ped) then return end

    local allow, agressive = canCuffPed(ped, cuffType)
    if not allow then return end

    local player = targetPlayer or getPlayerFromPed(ped)
    if not player then return end

    if agressive then
        agressiveCuffPlayer(cache.ped, ped, player, cuffType, slot, itemName)
    else
        normalCuffPlayer(cache.ped, ped, player, cuffType, slot, itemName)
    end
end

local function notifyNoNearbyPlayer()
    lib.notify({
        type = "error",
        description = "Du er ikke i nærheten av noen"
    })
end

local function getUsedItemSlot(slotData)
    if type(slotData) == "number" then
        return slotData
    end

    if type(slotData) == "table" then
        return slotData.slot
    end
end

local function isBehindTarget(targetPed)
    if not targetPed or not DoesEntityExist(targetPed) then return false end
    return getAngle(cache.ped, targetPed, GetEntityCoords(cache.ped), GetEntityCoords(targetPed)) == "back"
end

local function getClosestTarget(showNotify)
    local coords = GetEntityCoords(cache.ped)
    local targetPlayer, targetPed = lib.getClosestPlayer(coords, 1.5, false)

    if targetPlayer and targetPlayer >= 0 and targetPed and DoesEntityExist(targetPed) then
        return GetPlayerServerId(targetPlayer), targetPed
    end

    if showNotify then
        notifyNoNearbyPlayer()
    end
end

local function notifyCuffEscapeResult(escaped)
    if escaped then
        lib.achievementNotify({ text = "Du rev deg løs fra håndjernene!" })
    else
        lib.cancelNotify({ text = "Du klarte ikke å komme deg løs" })
    end
end

lib.callback.register("ND_Police:syncAgressiveCuff", function(angle, cuffType, heading)
    local ped = cache.ped
    local coords = GetEntityCoords(ped)
    local dict = "mp_arrest_paired"
    local duration = 3125

    SetEntityHeading(ped, heading)
    Wait(10)

    local state = Player(cache.serverId).state
    state:set("gettingCuffed", true, true)

    lib.requestAnimDict(dict)
	TaskPlayAnim(ped, dict, "crook_p2_back_left", 8.0, -8.0, duration, 33, 0, false, false, false)

    -- CuffEscape.start blocks for exactly `duration` ms, matching the anim
    -- above 1:1, so whichever finishes decides the outcome at the same
    -- instant — no separate timeout racing against it.
    local escaped = CuffEscape.start({ duration = duration })
    state:set("gettingCuffed", false, true)
    notifyCuffEscapeResult(escaped)

    if escaped then
        StopAnimTask(ped, dict, "crook_p2_back_left", 2.0)
    else
        setCuffed(true, angle, cuffType)
    end

    return escaped
end)

lib.callback.register("ND_Police:attemptCuffEscape", function(cuffType)
    if cuffType ~= "cuffs" then return false end

    local ped = cache.ped
    local duration = 3950

    local state = Player(cache.serverId).state
    state:set("gettingCuffed", true, true)

    -- Play the restrained pose immediately so the struggle is visible for the
    -- whole attempt, not just after it's already lost.
    lib.requestAnimDict("mp_arresting")
    playAnimation(ped, "mp_arresting", "idle")

    local escaped = CuffEscape.start({ duration = duration })
    state:set("gettingCuffed", false, true)
    notifyCuffEscapeResult(escaped)

    if escaped then
        ClearPedTasks(ped)
        RemoveAnimDict("mp_arresting")
    end

    return escaped
end)

RegisterNetEvent("ND_Police:syncNormalCuff", function(angle, cuffType)
    setCuffed(true, angle, cuffType)
end)

RegisterNetEvent("ND_Police:uncuffPed", function()
    setCuffed(false)
end)

AddEventHandler("onResourceStop", function(resource)
    if resource ~= cache.resource then return end
    enablePlayer(cache.ped)

    local pool = GetGamePool("CObject")
    for i=1, #pool do
        local obj = pool[i]
        local model = GetEntityModel(obj)
        for _, cuffModel in pairs(cuffModels) do
            if model == cuffModel and NetworkGetEntityOwner(obj) == cache.playerId then
                DeleteEntity(obj)
            end
        end
    end
end)

AddEventHandler("ND_Police:unziptie", function()
    if cache.vehicle then return end
    local _, targetPed = getClosestTarget(true)
    if not targetHasCuffType(targetPed, "zipties") then
        return lib.notify({
            type = "error",
            description = "Denne personen har ikke strips på seg"
        })
    end
    uncuffPed(targetPed, "zipties")
end)

exports("ziptie", function(data, slot)
    if cache.vehicle then return end
    local targetPlayer, targetPed = getClosestTarget(true)
    cuffPed(targetPed, "zipties", getUsedItemSlot(slot), nil, targetPlayer)
end)

exports("uncuff", function(data, slot)
    if cache.vehicle then return end
    local _, targetPed = getClosestTarget(true)
    if not targetHasCuffType(targetPed, "cuffs") then
        return lib.notify({
            type = "error",
            description = "Denne personen har ikke håndjern på seg"
        })
    end
    uncuffPed(targetPed, "cuffs")
end)

exports("cuff", function(data, slot)
    if cache.vehicle then return end
    local targetPlayer, targetPed = getClosestTarget(true)
    local itemName = data and data.name == "handcuffs" and "handcuffs" or "cuffs"
    cuffPed(targetPed, "cuffs", getUsedItemSlot(slot), itemName, targetPlayer)
end)

local function searchPlayer(targetPed, targetPlayer)
    if not targetPed or targetPed == 0 then return end

    targetPlayer = targetPlayer or GetPlayerServerId(NetworkGetPlayerIndexFromPed(targetPed))
    if not targetPlayer or targetPlayer <= 0 then return end

    lib.requestAnimDict("anim@gangops@facility@servers@bodysearch@")
    TaskPlayAnim(cache.ped, "anim@gangops@facility@servers@bodysearch@", "player_search", 8.0, -8.0, -1, 49, 0.0, false, false, false)
    ExecuteCommand("e ssearch")
    TriggerServerEvent("police:server:SearchAnim", targetPlayer)

    local success = lib.progressBar({
        duration = 10000,
        label = "Søker person...",
        position = "bottom",
        useWhileDead = false,
        canCancel = true,
        disable = {
            car = true,
            move = true,
            combat = true
        }
    })

    ClearPedTasks(cache.ped)
    ExecuteCommand("e c")
    if not success then
        return TriggerServerEvent("police:server:UnfreezeTarget", targetPlayer)
    end
    if not DoesEntityExist(targetPed) then
        return TriggerServerEvent("police:server:UnfreezeTarget", targetPlayer)
    end
    if #(GetEntityCoords(cache.ped) - GetEntityCoords(targetPed)) > 3.0 then
        TriggerServerEvent("police:server:UnfreezeTarget", targetPlayer)
        return lib.notify({
            type = "error",
            description = "Du er ikke nÃ¦r nok personen"
        })
    end

    exports.ox_inventory:openInventory("player", targetPlayer)
    TriggerServerEvent("police:server:SearchPlayer", targetPlayer)
end

RegisterNetEvent("police:client:SearchPlayer", function(targetServerId)
    local targetPlayer = targetServerId
    local targetPed

    if targetPlayer then
        local playerId = GetPlayerFromServerId(targetPlayer)
        targetPed = playerId ~= -1 and GetPlayerPed(playerId) or nil
    else
        local closestPlayer
        closestPlayer, targetPed = lib.getClosestPlayer(GetEntityCoords(cache.ped), 2.5, false)
        targetPlayer = closestPlayer and GetPlayerServerId(closestPlayer) or nil
    end

    if not targetPed or not targetPlayer then
        return lib.notify({
            type = "error",
            description = "Ingen spillere i nærheten"
        })
    end

    searchPlayer(targetPed, targetPlayer)
end)

-- Radialmeny: samme regler som ox_target-valget «Søk person».
exports("searchClosest", function()
    if cache.vehicle or handsUpStatus or LocalPlayer.state.invBusy then return end
    if not Bridge.hasGroup({"police"}) then return end

    local targetPlayer, targetPed = getClosestTarget(true)
    if not targetPlayer then return end

    if not isBehindTarget(targetPed) then
        return lib.notify({
            type = "error",
            description = "Du må stå bak personen for å søke"
        })
    end

    searchPlayer(targetPed, targetPlayer)
end)

local isFrozen = false

RegisterNetEvent("police:client:SearchAnim", function()
    ExecuteCommand("e t")
    TriggerEvent("police:client:FreezePlayer", true)
end)

RegisterNetEvent("police:client:FreezePlayer", function(toggle)
    FreezeEntityPosition(cache.ped, toggle)
    isFrozen = toggle

    if not toggle then return end

    CreateThread(function()
        while isFrozen do
            DisableAllControlActions(0)
            EnableControlAction(0, 1, true)
            EnableControlAction(0, 2, true)
            EnableControlAction(0, 200, true)
            EnableControlAction(0, 202, true)
            Wait(0)
        end
    end)
end)

lib.addKeybind({
    name = "handsup",
    description = "Hendene opp",
    defaultKey = "X",
    onPressed = function(self)
        if not handsUpStatus and cache.vehicle or not handsUpStatus and LocalPlayer.state.blockHandsUp or GetPedParachuteState(cache.ped) > 0 then return end

        holdingHands = true
        local time = GetCloudTimeAsInt()

        while holdingHands and GetCloudTimeAsInt()-time < 2 do Wait(0) end
        
        if GetCloudTimeAsInt()-time >= 2 then
            return holdingHands and toggleHandsUp(not handsUpStatus, "huk")
        end

        toggleHandsUp(not handsUpStatus, "hu")
    end,
    onReleased = function(self)
        holdingHands = false
    end
})

exports.ox_target:addGlobalPlayer({
    {
        name = "ND_Police:cuff",
        icon = "fas fa-handcuffs",
        label = "Sett på håndjern",
        distance = 2.5,
        items = {"cuffs", "handcuffs"},
        canInteract = function(entity)
            return false
        end,
        onSelect = function(data)
            local ped = data.entity
            local targetPlayer = GetPlayerServerId(NetworkGetPlayerIndexFromPed(ped))
            local itemName = exports.ox_inventory:Search("count", "cuffs") > 0 and "cuffs" or "handcuffs"
            cuffPed(ped, "cuffs", nil, itemName, targetPlayer)
        end
    },
    {
        name = "ND_Police:ziptie",
        icon = "fas fa-handcuffs",
        label = "Sett på strips",
        distance = 2.5,
        items = "zipties",
        canInteract = function(entity)
            return false
        end,
        onSelect = function(data)
            local ped = data.entity
            local targetPlayer = GetPlayerServerId(NetworkGetPlayerIndexFromPed(ped))
            cuffPed(ped, "zipties", nil, nil, targetPlayer)
        end
    },
    {
        name = "ND_Police:uncuff",
        icon = "fas fa-handcuffs",
        label = "Fjern håndjern",
        distance = 2.5,
        items = "handcuffkey",
        canInteract = function(entity)
            return IsPedCuffed(entity) and Player(GetPlayerServerId(NetworkGetPlayerIndexFromPed(entity))).state.cuffType == "cuffs"
        end,
        onSelect = function(data)
            uncuffPed(data.entity, "cuffs")
        end
    },
    {
        name = "ND_Police:cutcuffs",
        icon = "fas fa-scissors",
        label = "Klipp hÃ¥ndjern",
        distance = 2.5,
        items = "boltcutter",
        canInteract = function(entity)
            return IsPedCuffed(entity) and Player(GetPlayerServerId(NetworkGetPlayerIndexFromPed(entity))).state.cuffType == "cuffs"
        end,
        onSelect = function(data)
            uncuffPed(data.entity, "cuffs")
        end
    },
    {
        name = "ND_Police:unziptie",
        icon = "fas fa-handcuffs",
        label = "Klipp strips",
        distance = 2.5,
        items = "tools",
        canInteract = function(entity)
            return IsPedCuffed(entity) and Player(GetPlayerServerId(NetworkGetPlayerIndexFromPed(entity))).state.cuffType == "zipties"
        end,
        onSelect = function(data)
            uncuffPed(data.entity, "zipties")
        end
    },
    {
        name = "ND_Police:searchPlayer",
        icon = "fa-solid fa-magnifying-glass",
        label = "Søk person",
        distance = 2.5,
        canInteract = function(entity)
            if handsUpStatus or LocalPlayer.state.invBusy then return end
            if not Bridge.hasGroup({"police"}) then return end
            local netId = NetworkGetPlayerIndexFromPed(entity)
            if netId == -1 or GetPlayerServerId(netId) == cache.serverId then return false end
            return isBehindTarget(entity)
        end,
        onSelect = function(data)
            local targetPlayer = GetPlayerServerId(NetworkGetPlayerIndexFromPed(data.entity))
            TriggerEvent("police:client:SearchPlayer", targetPlayer)
        end
    }
})
