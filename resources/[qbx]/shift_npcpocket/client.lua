---@type table<number, boolean>
local pickedPeds = {}

---@type table<number, number>
local pedCooldowns = {}

---@type table<number, number>
local pedAttempts = {}

---@type number | nil
local CurrentTargetPed = nil


--- Returnerer 'male' eller 'female' basert på spillerens ped-modell
---@return string
local function GetPlayerGender()
    local model = GetEntityModel(PlayerPedId())
    return model == `mp_f_freemode_01` and 'female' or 'male'
end

--- Returnerer gatenavn og sone
---@param coords vector3
---@return string
local function GetStreetAndZone(coords)
    local streetName, crossing = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
    local zoneName = GetLabelText(GetNameOfZone(coords.x, coords.y, coords.z))
    streetName = GetStreetNameFromHashKey(streetName)
    if crossing ~= 0 then
        crossing = GetStreetNameFromHashKey(crossing)
        return ("%s / %s (%s)"):format(streetName, crossing, zoneName)
    else
        return ("%s (%s)"):format(streetName, zoneName)
    end
end

exports.ox_target:addGlobalPed({
    label = 'Pickpocket',
    icon = 'fas fa-hand-sparkles',
    canInteract = function(entity)
        local model = GetEntityModel(entity)
        if Config.BlacklistedModels[model] then
            return false
        end
        return not IsPedDeadOrDying(entity, true)
    end,
    onSelect = function(data)
        local ped = data.entity
        local pedNetId = NetworkGetNetworkIdFromEntity(ped)
        local currentTime = GetGameTimer()
        local cooldown = pedCooldowns[pedNetId]

        if pickedPeds[pedNetId] or (cooldown and currentTime < cooldown) then
            lib.notify({ title = 'Feil', description = 'Denne personen virker mistenksom, prøv noen andre.', type = 'error' })
            return
        end

        local playerPed = PlayerPedId()
        local dist = #(GetEntityCoords(ped) - GetEntityCoords(playerPed))
        if dist > 1.5 then
            lib.notify({ title = 'Feil', description = 'Du står for langt unna. Kom nærmere!', type = 'error' })
            return
        end

        -- Frys NPC umiddelbart
        ClearPedTasksImmediately(ped)
        FreezeEntityPosition(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)

        -- Spiller animasjon
        local animDict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@'
        local animName = 'machinic_loop_mechandplayer'

        lib.requestAnimDict(animDict)
        TaskPlayAnim(playerPed, animDict, animName, 8.0, -8.0, -1, 49, 0, false, false, false)

        -- UI start
        local zoneWidth = math.random(10, 40)
        local zoneLeft = math.random(0, 100 - zoneWidth)
        SetNuiFocus(true, true)
        SendNUIMessage({ action = 'start', zoneWidth = zoneWidth, zoneLeft = zoneLeft })

        CurrentTargetPed = ped

        if not pedAttempts[pedNetId] then
            pedAttempts[pedNetId] = 0
        end
    end
})


RegisterNUICallback('success', function(_, cb)
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'stop' })

    local ped = CurrentTargetPed
    if ped then
        local pedNetId = NetworkGetNetworkIdFromEntity(ped)
    
        pedAttempts[pedNetId] = pedAttempts[pedNetId] + 1
    
        if pedAttempts[pedNetId] >= 3 then
            -- ferdig, gi premie
            TriggerServerEvent('my_pickpocket_qbox:giveItem')
            lib.notify({ title = 'Bra!', description = 'Du stjal et item!', type = 'success' })
    
            pickedPeds[pedNetId] = true
            pedCooldowns[pedNetId] = GetGameTimer() + Config.CooldownTime
    
            pedAttempts[pedNetId] = nil
            CurrentTargetPed = nil
    
            FreezeEntityPosition(ped, false)
            ClearPedTasks(PlayerPedId())
        else
            lib.notify({
                title = 'Fortsett!',
                description = ('Du må lykkes %d ganger til.'):format(3 - pedAttempts[pedNetId]),
                type = 'inform'
            })

            -- start på nytt automatisk
            local animDict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@'
            local animName = 'machinic_loop_mechandplayer'

            lib.requestAnimDict(animDict)
            TaskPlayAnim(PlayerPedId(), animDict, animName, 8.0, -8.0, -1, 49, 0, false, false, false)

            -- restart UI
            local zoneWidth = math.random(10, 40)
            local zoneLeft = math.random(0, 100 - zoneWidth)
            SetNuiFocus(true, true)
            SendNUIMessage({ action = 'start', zoneWidth = zoneWidth, zoneLeft = zoneLeft })
        end
    end

    cb('ok')
end)

RegisterNUICallback('fail', function(_, cb)
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'stop' })

    if CurrentTargetPed then
        local pedNetId = NetworkGetNetworkIdFromEntity(CurrentTargetPed)

        pickedPeds[pedNetId] = true
        pedCooldowns[pedNetId] = GetGameTimer() + Config.CooldownTime

        FreezeEntityPosition(CurrentTargetPed, false)

        -- 🚨 Kjør anger/dispatch fra server
        TriggerServerEvent('my_pickpocket_qbox:fail', pedNetId)
    end

    lib.notify({ title = 'Feil!', description = 'Du ble oppdaget!', type = 'error' })

    ClearPedTasks(PlayerPedId())
    CurrentTargetPed = nil
    cb('ok')
end)

RegisterNUICallback('cancel', function(_, cb)
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'stop' })

    lib.notify({ title = 'Avbrutt', description = 'Du avbrøt lommetyveriet.', type = 'error' })

    if CurrentTargetPed then
        FreezeEntityPosition(CurrentTargetPed, false)
    end    

    ClearPedTasks(PlayerPedId())
    CurrentTargetPed = nil
    cb('ok')
end)

RegisterNetEvent('my_pickpocket_qbox:npcAttack', function(netId)
    local ped = NetworkGetEntityFromNetworkId(netId)
    local player = PlayerPedId()

    if DoesEntityExist(ped) and DoesEntityExist(player) then
        ClearPedTasksImmediately(ped)

        -- Forhindre flee-atferd
        SetPedFleeAttributes(ped, 0, false)
        SetPedCombatAttributes(ped, 46, true) -- Always fight
        SetPedCombatAttributes(ped, 5, true)  -- Can fight unarmed
        SetPedCombatAttributes(ped, 0, true)  -- Use cover
        SetPedCombatAttributes(ped, 1, true)  -- Will use tactics
        SetPedCombatAttributes(ped, 2, false) -- No flee
        SetPedCombatAttributes(ped, 3, true)  -- Aggressive

        -- Gjør ped mer hissig
        SetPedAsEnemy(ped, true)
        SetPedCanRagdoll(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        SetPedDropsWeaponsWhenDead(ped, false)

        -- Øk ped sin kampstil aggressivt
        GiveWeaponToPed(ped, `WEAPON_UNARMED`, 0, false, true)
        SetCurrentPedWeapon(ped, `WEAPON_UNARMED`, true)
        SetPedRelationshipGroupHash(ped, `HATES_PLAYER`)
        TaskCombatPed(ped, player, 0, 16)
        TaskPlayAnim(ped, "melee@unarmed@streamed_variations", "plyr_takedown_front_slap", 8.0, -8.0, -1, 0, 0, false, false, false)


        lib.notify({ title = 'Alert', description = 'Personen ble sint og angriper deg!', type = 'error' })
    end
end)

RegisterNetEvent('my_pickpocket_qbox:client:npcDispatch', function()
    local ped = CurrentTargetPed
    local coords = GetEntityCoords(PlayerPedId())

    if ped and DoesEntityExist(ped) then
        -- Spill telefon-animasjon
        local animDict = 'cellphone@'
        local animName = 'cellphone_call_listen_base'

        lib.requestAnimDict(animDict)

        -- Gi peden en telefonprop
        local phoneModel = `prop_mobile_phone_02`
        local boneIndex = GetPedBoneIndex(ped, 28422) -- Right hand
        RequestModel(phoneModel)
        while not HasModelLoaded(phoneModel) do Wait(10) end

        local phone = CreateObject(phoneModel, coords.x, coords.y, coords.z, true, true, false)
        AttachEntityToEntity(phone, ped, boneIndex, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, true, true, false, true, 1, true)

        TaskPlayAnim(ped, animDict, animName, 8.0, -8.0, -1, 50, 0, false, false, false)

        -- Gå litt bort med animasjon aktiv
        TaskSmartFleePed(ped, PlayerPedId(), 20.0, -1, true, false)

        -- Fjern telefon etter 10 sekunder
        CreateThread(function()
            Wait(10000)
            if DoesEntityExist(phone) then
                DeleteEntity(phone)
            end
            ClearPedTasks(ped)
        end)
    end

    -- PS-Dispatch data
    local dispatchData = {
        message = Config.DispatchMessage,
        codeName = 'npcRobbery',
        code = '10-66',
        icon = 'fa-solid fa-user-secret',
        priority = 2,
        coords = coords,
        gender = GetPlayerGender(),
        street = GetStreetAndZone(coords),
        jobs = { 'leo' }
    }

    TriggerServerEvent('ps-dispatch:server:notify', dispatchData)
end)

