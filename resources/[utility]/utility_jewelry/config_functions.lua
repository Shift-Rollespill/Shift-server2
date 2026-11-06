Config.Functions = {
    StartFramework = function()
        if GetResourceState("es_extended") ~= "missing" then
            ESX = exports["es_extended"]:getSharedObject()
        elseif GetResourceState("qb-core") ~= "missing" then
            QBCore = exports["qb-core"]:GetCoreObject()
        end
    end,

    --------------------------------- Server ---------------------------------

    RegisterUsableItem = function(item, func)
        -- func: (source, item) => void
        -- source<number> Its the player id that uses the item
        -- item<string>   The name of the item that is being used

        if GetResourceState("es_extended") ~= "missing" then
            ESX.RegisterUsableItem(item, func)
        elseif GetResourceState("qb-core") ~= "missing" then
            QBCore.Functions.CreateUseableItem(item, func)
        end
    end,

    HaveItem = function(source, item)
        -- https://utility-library.github.io/documentation/server/esx_integration/xplayer/HasItem/
        return HaveItem(source, item)
    end,

    AddItem = function(source, item, amount)
        -- https://utility-library.github.io/documentation/server/esx_integration/xplayer/AddItem/
        AddItem(source, item, amount)
    end,

    --[[ 
    CustomJobCheck = function(filter)
            
    end, 
    ]]

    --[[
    TargetAddModel = function(models, options)

    end,
    TargetAddLocalEntity = function(entity, options)

    end,
    TargetRemoveLocalEntity = function(entity)

    end,
    ]]

    -- robbery: {
    --     id: number,
    --     coords: vec3,
    --     radius: number
    --}
    CanStartRobbery = function(robbery, source)
        local cops = RobberyManager.GetCops()

        return #cops >= Config.Cops.required
    end,

    StartAlarm = function(storeId)
        -- Sender ps-dispatch-varsel fra den første raneren i butikken.
        -- Sjekker at det finnes en spiller, ellers krasjer TriggerClientEvent med nil.
        local players = RobberyManager.GetPlayersInRobbery(storeId)
        local player = players and players[1]
        if player then
            TriggerClientEvent("ps-dispatch:utility:notify", player)
        end
    end,


    -- Allow a custom minigame for the vault
    -- Return true if succeeds, false if fails
    --[[ CustomVaultMinigame = function(storeId)
        return true
    end ]]
}

if not IsDuplicityVersion() then
    -- Shift: kniver ligger i samme våpengruppe som balltre (GROUP_MELEE).
    -- Ran-koden er kryptert og sjekker bare gruppe, så for denne ressursen
    -- later vi som om kniver ikke hører til noen gruppe. Da får man ikke
    -- "Knus glass" med kniv i hånda. Påvirker bare utility_jewelry.
    local blocked = {}
    for _, hash in ipairs(Config.BlockedSmashWeapons or {}) do blocked[hash] = true end
    local nativeGetWeapontypeGroup = GetWeapontypeGroup
    GetWeapontypeGroup = function(weaponHash)
        if blocked[weaponHash] then return 0 end
        return nativeGetWeapontypeGroup(weaponHash)
    end

    -------------------------------------------------------------------------
    -- Shift: "Knus glass" på montre som mangler det (de høye skapene).
    -- Scriptet selv gir bare valget på noen montre, men alle kan skytes i
    -- stykker. Her slår spilleren glasset, og det knuses med et lydløst,
    -- usynlig skudd, nøyaktig som når man skyter det. Montre som allerede har
    -- scriptets egen "Knus glass" får ikke et ekstra valg.
    -------------------------------------------------------------------------
    -- Glasset i de høye montrene (bekreftet i spillet med dolu_tool)
    local SMASH_GLASS = {
        `mxc_jewelry_props_stand_06_glass_a`,
    }
    local smashModels = {}
    for _, h in ipairs(SMASH_GLASS) do smashModels[h] = true end

    local registered = {}
    local busy = false

    local function glassCenter(entity)
        local min, max = GetModelDimensions(GetEntityModel(entity))
        local mid = (min + max) / 2
        return GetOffsetFromEntityInWorldCoords(entity, mid.x, mid.y, mid.z), (max.z - min.z)
    end

    local function broken(entity)
        return not DoesEntityExist(entity) or GetEntityHealth(entity) <= 0 or HasObjectBeenBroken(entity)
    end

    local function smash(entity)
        if busy or broken(entity) then return end
        busy = true
        local ped = PlayerPedId()
        TaskTurnPedToFaceEntity(ped, entity, 600)
        Wait(600)

        RequestAnimDict('missheist_jewel')
        local t = GetGameTimer() + 2000
        while not HasAnimDictLoaded('missheist_jewel') and GetGameTimer() < t do Wait(10) end
        TaskPlayAnim(ped, 'missheist_jewel', 'smash_case', 8.0, -8.0, 1600, 0, 0.0, false, false, false)
        Wait(700)

        local center, height = glassCenter(entity)
        local from = center + vec3(0.0, 0.0, height / 2 + 0.6)
        for _ = 1, 10 do
            if broken(entity) then break end
            ShootSingleBulletBetweenCoords(from.x, from.y, from.z, center.x, center.y, center.z,
                100, true, `WEAPON_PISTOL`, ped, false, true, 1000.0)
            Wait(80)
        end

        Wait(800)
        ClearPedTasks(ped)
        RemoveAnimDict('missheist_jewel')
        busy = false
    end

    local smashOption = {
        {
            name = 'shift_smash_glass',
            label = Config.Interactions.riffleButt.label,   -- "Knus glass"
            icon = Config.Interactions.riffleButt.icon,
            distance = Config.Interactions.riffleButt.distance,
            shiftExtra = true,
            canInteract = function(entity)
                if busy or broken(entity) then return false end
                local weapon = GetSelectedPedWeapon(PlayerPedId())
                for _, h in ipairs(Config.BlockedSmashWeapons or {}) do
                    if weapon == h then return false end
                end
                return true
            end,
            onSelect = function(data)
                -- Bruk scriptets egen knusing på dette monteret (samme animasjon/effekt
                -- som de lave skapene). Bare hvis den ikke finnes, knuser vi selv.
                local center = glassCenter(data.entity)
                local ok, done = pcall(function()
                    return exports.ox_target:shiftTriggerOptionNear(center, 1.5,
                        Config.Interactions.riffleButt.label, GetCurrentResourceName())
                end)
                if ok and done then return end
                if not ok then print('[utility_jewelry] Shift: ' .. tostring(done)) end
                smash(data.entity)
            end,
        },
    }

    CreateThread(function()
        while GetResourceState('ox_target') ~= 'started' do Wait(1000) end
        while true do
            local pos = GetEntityCoords(PlayerPedId())
            -- Bare når man er i nærheten av en juvelbutikk (finnes det glass innen 40 m)
            for _, obj in ipairs(GetGamePool('CObject')) do
                if not registered[obj] and smashModels[GetEntityModel(obj)]
                    and #(GetEntityCoords(obj) - pos) < 40.0 then
                    registered[obj] = true
                    local ok, err = pcall(function() exports.ox_target:addLocalEntity(obj, smashOption) end)
                    if not ok then print('[utility_jewelry] Shift: kunne ikke legge til Knus glass: ' .. tostring(err)) end
                end
            end
            for obj in pairs(registered) do
                if not DoesEntityExist(obj) then registered[obj] = nil end
            end
            Wait(1500)
        end
    end)

    RegisterNetEvent("ps-dispatch:utility:notify", function()
        exports['ps-dispatch']:VangelicoRobbery()
    end)
end