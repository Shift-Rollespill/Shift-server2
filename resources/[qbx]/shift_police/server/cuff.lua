local cuffItems = {"cuffs", "handcuffs", "zipties"}
local uncuffItems = {
    ["cuffs"] = {"handcuffkey", "boltcutter"},
    ["zipties"] = "tools"
}
local ziptieDefaults = {
    maxCondition = 100,
    useDecay = 25,
    cutDecay = 25,
    breakFreeThreshold = 25
}

local function notify(src, description)
    Bridge.notify(src, {
        type = "error",
        description = description
    })
end

local function notifyInfo(src, description)
    Bridge.notify(src, {
        type = "inform",
        description = description
    })
end

local function removeCuffItem(src, itemName, slot)
    if type(slot) == "number" and Ox_inventory:RemoveItem(src, itemName, 1, nil, slot) then
        return true
    end

    return Ox_inventory:RemoveItem(src, itemName, 1)
end

local function getInventoryItem(src, slot)
    if type(slot) ~= "number" then return end
    local inventory = Ox_inventory:GetInventory(src)
    return inventory and inventory.items and inventory.items[slot]
end

local function getZiptieCondition(item)
    if not item then return ziptieDefaults.maxCondition end

    local metadata = item.metadata or {}
    local condition = metadata.durability or metadata.condition
    if type(condition) ~= 'number' then
        condition = ziptieDefaults.maxCondition
    end

    return math.max(0, math.floor(condition))
end

local function applyDecay(condition, amount)
    return math.max(0, math.floor((condition or ziptieDefaults.maxCondition) - amount))
end

local function createZiptieMetadata(condition)
    return {
        durability = condition
    }
end

local function setTargetCuffState(target, cuffType, condition)
    local targetState = Player(target).state
    targetState:set("cuffType", cuffType or false, true)
    targetState:set("cuffCondition", condition or false, true)
end

local function cuffCheck(src, target, cuffType, itemName)
    itemName = itemName or cuffType
    local ped = GetPlayerPed(src)
    local targetPed = GetPlayerPed(target)
    if not target or target <= 0 or not DoesEntityExist(targetPed) then
        notify(src, "Ingen spiller i nærheten")
        return
    end

    if GetVehiclePedIsIn(ped) ~= 0 or GetVehiclePedIsIn(targetPed) ~= 0 then
        notify(src, "Du kan ikke bruke håndjern på noen i kjøretøy")
        return
    end

    if #(GetEntityCoords(ped)-GetEntityCoords(targetPed)) > 5.0 then
        notify(src, "Du er ikke nær nok personen")
        return
    end

    if not lib.table.contains(cuffItems, itemName) or Ox_inventory:GetItemCount(src, itemName) == 0 then
        notify(src, "Du mangler riktig item")
        return
    end

    local playerState = Player(src).state
    local targetState = Player(target).state
    local playerCanCuff = not playerState.handsUp and
        not playerState.gettingCuffed and
        not playerState.isCuffed and
        not playerState.isCuffing
    local targetCanBeCuffed = not targetState.gettingCuffed and
        not targetState.isCuffing and
        not targetState.isCuffed

    if not playerCanCuff or not targetCanBeCuffed then
        return
    end

    return targetState.handsUp or cuffType == "cuffs" or cuffType == "zipties"
end

local function uncuffCheck(src, target, cuffType)
    local ped = GetPlayerPed(src)
    local targetPed = GetPlayerPed(target)

    if not target or target <= 0 or not DoesEntityExist(targetPed) then return end

    local requiredItem = uncuffItems[cuffType]
    if GetVehiclePedIsIn(ped) ~= 0 or
        GetVehiclePedIsIn(targetPed) ~= 0 or
        #(GetEntityCoords(ped)-GetEntityCoords(targetPed)) > 5.0 or
        not requiredItem
        then return
    end

    if type(requiredItem) == "table" then
        local hasRequiredItem = false
        for i = 1, #requiredItem do
            if Ox_inventory:GetItemCount(src, requiredItem[i]) > 0 then
                hasRequiredItem = true
                break
            end
        end

        if not hasRequiredItem then return end
    elseif Ox_inventory:GetItemCount(src, requiredItem) == 0 then
        return
    end

    local playerState = Player(src).state
    local targetState = Player(target).state
    return not playerState.handsUp and
        not playerState.gettingCuffed and
        not playerState.isCuffed and
        not playerState.isCuffing and
        targetState.isCuffed
end

RegisterNetEvent("ND_Police:syncAgressiveCuff", function(target, angle, cuffType, slot, heading, itemName)
    local src = source
    target = tonumber(target)
    itemName = itemName or cuffType
    if not cuffCheck(src, target, cuffType, itemName) then return end

    if cuffType == "cuffs" then
        local escaped = lib.callback.await("ND_Police:attemptCuffEscape", target, cuffType)
        if escaped then
            notify(src, "Personen klarte å motstå håndjernene")
            return
        end
    end

    local escaped = lib.callback.await("ND_Police:syncAgressiveCuff", target, angle, cuffType, heading)
    if escaped then return end

    Player(target).state.handsUp = false

    local item = getInventoryItem(src, slot)
    local cuffCondition = nil
    if cuffType == "zipties" then
        local currentCondition = getZiptieCondition(item)
        if currentCondition <= 0 then
            notify(src, "Disse stripsene er utslitt")
            return
        end

        cuffCondition = applyDecay(currentCondition, ziptieDefaults.useDecay)
        notifyInfo(src, ("Strips tilstand: %s%%"):format(cuffCondition))
    end

    if not removeCuffItem(src, itemName, slot) then
        notify(src, "Kunne ikke bruke itemet")
        return
    end

    if cuffType == "zipties" then
        setTargetCuffState(target, cuffType, cuffCondition)
    else
        setTargetCuffState(target, cuffType, false)
    end

    TriggerClientEvent("ND_Police:syncNormalCuff", target, angle, cuffType)
end)

RegisterNetEvent("ND_Police:syncNormalCuff", function(target, angle, cuffType, slot, itemName)
    local src = source
    target = tonumber(target)
    itemName = itemName or cuffType
    if not cuffCheck(src, target, cuffType, itemName) then return end

    if cuffType == "cuffs" then
        local escaped = lib.callback.await("ND_Police:attemptCuffEscape", target, cuffType)
        if escaped then
            notify(src, "Personen klarte å motstå håndjernene")
            return
        end
    end

    local item = getInventoryItem(src, slot)
    local cuffCondition = nil
    if cuffType == "zipties" then
        local currentCondition = getZiptieCondition(item)
        if currentCondition <= 0 then
            notify(src, "Disse stripsene er utslitt")
            return
        end

        cuffCondition = applyDecay(currentCondition, ziptieDefaults.useDecay)
        notifyInfo(src, ("Strips tilstand: %s%%"):format(cuffCondition))
    end

    if not removeCuffItem(src, itemName, slot) then
        notify(src, "Kunne ikke bruke itemet")
        return
    end

    if cuffType == "zipties" then
        setTargetCuffState(target, cuffType, cuffCondition)
    else
        setTargetCuffState(target, cuffType, false)
    end

    TriggerClientEvent("ND_Police:syncNormalCuff", target, angle, cuffType)
end)

RegisterNetEvent("ND_Police:uncuffPed", function(target, cuffType)
    local src = source
    target = tonumber(target)
    if not uncuffCheck(src, target, cuffType) then return end

    local playerCuffType = Player(target).state.cuffType or "cuffs"
    if playerCuffType ~= cuffType then return end

    local returnedCondition = nil
    if cuffType == "zipties" then
        local currentCondition = Player(target).state.cuffCondition or ziptieDefaults.maxCondition
        returnedCondition = applyDecay(currentCondition, ziptieDefaults.cutDecay)
    end

    TriggerClientEvent("ND_Police:uncuffPed", target)
    setTargetCuffState(target, false, false)
    Wait(500)

    if cuffType == "zipties" then
        if returnedCondition > 0 then
            Ox_inventory:AddItem(src, cuffType, 1, createZiptieMetadata(returnedCondition))
            notifyInfo(src, ("Strips tilstand: %s%%"):format(returnedCondition))
        else
            notify(src, "Stripsen røk da den ble klippet")
        end
        return
    end

    Ox_inventory:AddItem(src, cuffType, 1)
end)

RegisterNetEvent("ND_Police:breakWornZipties", function()
    local src = source
    local state = Player(src).state
    if state.cuffType ~= "zipties" then return end

    local condition = state.cuffCondition or ziptieDefaults.maxCondition
    if condition > ziptieDefaults.breakFreeThreshold then return end

    TriggerClientEvent("ND_Police:uncuffPed", src)
    setTargetCuffState(src, false, false)
end)
