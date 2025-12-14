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
    local player = RobberyManager.GetPlayersInRobbery(storeId)[1]
    TriggerClientEvent("ps-dispatch:utility:notify", player)
end,


    -- Allow a custom minigame for the vault
    -- Return true if succeeds, false if fails
    --[[ CustomVaultMinigame = function(storeId)
        return true
    end ]]
}

if not IsDuplicityVersion() then
    RegisterNetEvent("ps-dispatch:utility:notify", function()
        exports['ps-dispatch']:VangelicoRobbery()
    end)
end