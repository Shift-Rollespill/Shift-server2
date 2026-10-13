local outfitCache = {}
local uniformCache = {}

local function getMoneyForShop(shopType)
    local money = 0
    if shopType == "clothing" then
        money = Config.ClothingCost
    elseif shopType == "barber" then
        money = Config.BarberCost
    elseif shopType == "tattoo" then
        money = Config.TattooCost
    elseif shopType == "surgeon" then
        money = Config.SurgeonCost
    end

    return money
end

local function getOutfitsForPlayer(citizenid)
    outfitCache[citizenid] = {}
    local result = Database.PlayerOutfits.GetAllByCitizenID(citizenid)
    for i = 1, #result, 1 do
        outfitCache[citizenid][#outfitCache[citizenid] + 1] = {
            id = result[i].id,
            name = result[i].outfitname,
            model = result[i].model,
            components = json.decode(result[i].components),
            props = json.decode(result[i].props)
        }
    end
end

function RefreshAppearanceOutfitCache(citizenid)
    getOutfitsForPlayer(citizenid)
end

local function GenerateUniqueCode()
    local code, exists
    repeat
        code = GenerateNanoID(Config.OutfitCodeLength)
        exists = Database.PlayerOutfitCodes.GetByCode(code)
    until not exists
    return code
end

-- Callback(s)

lib.callback.register("illenium-appearance:server:generateOutfitCode", function(source, outfitID)
    local outfit = Database.PlayerOutfits.GetByID(outfitID)
    if not outfit or outfit.citizenid ~= Framework.GetPlayerID(source) then return end -- only your own outfits
    local existingOutfitCode = Database.PlayerOutfitCodes.GetByOutfitID(outfitID)
    if not existingOutfitCode then
        local code = GenerateUniqueCode()
        local id = Database.PlayerOutfitCodes.Add(outfitID, code)
        if not id then
            print("Something went wrong while generating outfit code")
            return
        end
        return code
    end
    return existingOutfitCode.code
end)

lib.callback.register("illenium-appearance:server:importOutfitCode", function(source, outfitName, outfitCode)
    local citizenID = Framework.GetPlayerID(source)
    if not citizenID or type(outfitCode) ~= "string" then return nil, "invalid" end
    local existingOutfitCode = Database.PlayerOutfitCodes.GetByCode(outfitCode)
    if not existingOutfitCode then
        return nil, "invalid"
    end

    local playerOutfit = Database.PlayerOutfits.GetByID(existingOutfitCode.outfitid)
    if not playerOutfit then
        return nil, "invalid"
    end

    if playerOutfit.citizenid == citizenID then return nil, "own" end -- Validation when someone tried to duplicate own outfit
    if Database.PlayerOutfits.CountByModel(citizenID, playerOutfit.model) >= Config.MaxOutfits then return nil, "full" end
    if outfitName == nil then -- v5 menu: keep the original name, numbered if it is taken
        local base = tostring(playerOutfit.outfitname):sub(1, 46)
        outfitName = base
        local n = 2
        while Database.PlayerOutfits.GetByOutfitModel(outfitName, citizenID, playerOutfit.model) and n < 100 do
            outfitName = base .. " " .. n
            n = n + 1
        end
    end
    if type(outfitName) ~= "string" or #outfitName < 1 or #outfitName > 50 then return nil, "name" end
    if Database.PlayerOutfits.GetByOutfit(outfitName, citizenID) then return nil, "duplicate" end -- Validation duplicate outfit name, if validate on local id, someone can "spam error" server-sided
    if outfitCache[citizenID] == nil then getOutfitsForPlayer(citizenID) end

    local id = Database.PlayerOutfits.Add(citizenID, outfitName, playerOutfit.model, playerOutfit.components, playerOutfit.props)

    if not id then
        print("Something went wrong while importing the outfit")
        return
    end

    outfitCache[citizenID][#outfitCache[citizenID] + 1] = {
        id = id,
        name = outfitName,
        model = playerOutfit.model,
        components = json.decode(playerOutfit.components),
        props = json.decode(playerOutfit.props)
    }

    return true
end)

lib.callback.register("illenium-appearance:server:getAppearance", function(source, model)
    local citizenID = Framework.GetPlayerID(source)
    return Framework.GetAppearance(citizenID, model)
end)

lib.callback.register("illenium-appearance:server:hasMoney", function(source, shopType)
    local money = getMoneyForShop(shopType)
    if Framework.HasMoney(source, "cash", money) then
        return true, money
    else
        return false, money
    end
end)

lib.callback.register("illenium-appearance:server:payForTattoo", function(source, tattoo)
    if type(tattoo)~='table' then return false,'tattoo' end
    local entry
    for _,item in ipairs((Config.Tattoos or {})[tattoo.zone] or {}) do
        if item.name==tattoo.name then entry=item break end
    end
    if not entry then return false,'tattoo' end
    local cost=entry.cost or Config.TattooCost
    if type(cost)~='number' or cost<0 or cost~=cost then return false,'tattoo' end
    if cost==0 then return true end
    local account
    if Framework.HasMoney(source,'cash',cost) then account='cash'
    elseif Framework.HasMoney(source,'bank',cost) then account='bank'
    else return false,'funds' end
    if not Framework.RemoveMoney(source,account,cost) then return false,'funds' end
    return true
end)

lib.callback.register("illenium-appearance:server:getOutfits", function(source)
    local citizenID = Framework.GetPlayerID(source)
    if outfitCache[citizenID] == nil then
        getOutfitsForPlayer(citizenID)
    end
    return outfitCache[citizenID]
end)

lib.callback.register("illenium-appearance:server:getManagementOutfits", function(source, mType, gender)
    local job = Framework.GetJob(source)
    if mType == "Gang" then
        job = Framework.GetGang(source)
    end

    local grade = tonumber(job.grade.level)
    local managementOutfits = {}
    local result = Database.ManagementOutfits.GetAllByJob(mType, job.name, gender)

    for i = 1, #result, 1 do
        if grade >= result[i].minrank then
            managementOutfits[#managementOutfits + 1] = {
                id = result[i].id,
                name = result[i].name,
                model = result[i].model,
                gender = result[i].gender,
                components = json.decode(result[i].components),
                props = json.decode(result[i].props)
            }
        end
    end
    return managementOutfits
end)

lib.callback.register("illenium-appearance:server:getUniform", function(source)
    return uniformCache[Framework.GetPlayerID(source)]
end)

RegisterServerEvent("illenium-appearance:server:saveAppearance", function(appearance)
    local src = source
    local citizenID = Framework.GetPlayerID(src)
    if appearance ~= nil then
        if ProtectCivilianClothes then appearance = ProtectCivilianClothes(src, appearance) end -- job clothes are never saved as normal clothes
        Framework.SaveAppearance(appearance, citizenID)
    end
end)

RegisterServerEvent("illenium-appearance:server:chargeCustomer", function(shopType)
    local src = source
    local money = getMoneyForShop(shopType)
    if Framework.RemoveMoney(src, "cash", money) then
        lib.notify(src, {
            title = _L("purchase.store.success.title"),
            description = string.format(_L("purchase.store.success.description"), money, shopType),
            type = "success",
            position = Config.NotifyOptions.position
        })
    else
        lib.notify(src, {
            title = _L("purchase.store.failure.title"),
            description = _L("purchase.store.failure.description"),
            type = "error",
            position = Config.NotifyOptions.position
        })
    end
end)

RegisterNetEvent("illenium-appearance:server:saveOutfit", function(name, model, components, props)
    local src = source
    local citizenID = Framework.GetPlayerID(src)
    if outfitCache[citizenID] == nil then
        getOutfitsForPlayer(citizenID)
    end
    if model and components and props then
        if Database.PlayerOutfits.CountByModel(citizenID, model) >= Config.MaxOutfits then return end
        local id = Database.PlayerOutfits.Add(citizenID, name, model, json.encode(components), json.encode(props))
        if not id then
            return
        end
        outfitCache[citizenID][#outfitCache[citizenID] + 1] = {
            id = id,
            name = name,
            model = model,
            components = components,
            props = props
        }
        lib.notify(src, {
            title = _L("outfits.save.success.title"),
            description = string.format(_L("outfits.save.success.description"), name),
            type = "success",
            position = Config.NotifyOptions.position
        })
    end
end)

RegisterNetEvent("illenium-appearance:server:updateOutfit", function(id, model, components, props)
    local src = source
    local citizenID = Framework.GetPlayerID(src)
    if outfitCache[citizenID] == nil then
        getOutfitsForPlayer(citizenID)
    end
    if model and components and props then
        if not Database.PlayerOutfits.Update(id, model, json.encode(components), json.encode(props)) then return end
        local outfitName = ""
        for i = 1, #outfitCache[citizenID], 1 do
            local outfit = outfitCache[citizenID][i]
            if outfit.id == id then
                outfit.model = model
                outfit.components = components
                outfit.props = props
                outfitName = outfit.name
                break
            end
        end
        lib.notify(src, {
            title = _L("outfits.update.success.title"),
            description = string.format(_L("outfits.update.success.description"), outfitName),
            type = "success",
            position = Config.NotifyOptions.position
        })
    end
end)

RegisterNetEvent("illenium-appearance:server:saveManagementOutfit", function(outfitData)
    local src = source
    local id = Database.ManagementOutfits.Add(outfitData)
    if not id then
        return
    end

    lib.notify(src, {
        title = _L("outfits.save.success.title"),
            description = string.format(_L("outfits.save.success.description"), outfitData.Name),
        type = "success",
        position = Config.NotifyOptions.position
    })
end)

RegisterNetEvent("illenium-appearance:server:deleteManagementOutfit", function(id)
    Database.ManagementOutfits.DeleteByID(id)
end)

RegisterNetEvent("illenium-appearance:server:syncUniform", function(uniform)
    local src = source
    uniformCache[Framework.GetPlayerID(src)] = uniform
end)

RegisterNetEvent("illenium-appearance:server:deleteOutfit", function(id)
    local src = source
    local citizenID = Framework.GetPlayerID(src)
    local outfit = Database.PlayerOutfits.GetByID(id)
    if not outfit or outfit.citizenid ~= citizenID then return end -- only your own outfits
    Database.PlayerOutfitCodes.DeleteByOutfitID(id)
    Database.PlayerOutfits.DeleteByID(id)

    for k, v in ipairs(outfitCache[citizenID] or {}) do
        if v.id == id then
            table.remove(outfitCache[citizenID], k)
            break
        end
    end
end)

-- v5 outfit menu: same storage as before, with a result the menu can show.
local function cleanName(name)
    if type(name) ~= "string" then return nil end
    name = name:match("^%s*(.-)%s*$")
    if #name < 1 or #name > 50 then return nil end -- player_outfits.outfitname is varchar(50)
    return name
end

lib.callback.register("illenium-appearance:server:saveOutfitV5", function(source, name, model, components, props)
    local citizenID = Framework.GetPlayerID(source)
    name = cleanName(name)
    if not citizenID then return { ok = false, error = "player" } end
    if not name then return { ok = false, error = "name" } end
    if type(model) ~= "string" or type(components) ~= "table" or type(props) ~= "table" then return { ok = false, error = "appearance" } end
    if Database.PlayerOutfits.CountByModel(citizenID, model) >= Config.MaxOutfits then return { ok = false, error = "full" } end
    if Database.PlayerOutfits.GetByOutfitModel(name, citizenID, model) then return { ok = false, error = "duplicate" } end
    local id = Database.PlayerOutfits.Add(citizenID, name, model, json.encode(components), json.encode(props))
    if not id then return { ok = false, error = "save" } end
    getOutfitsForPlayer(citizenID)
    return { ok = true, id = id }
end)

lib.callback.register("illenium-appearance:server:renameOutfit", function(source, id, name)
    local citizenID = Framework.GetPlayerID(source)
    local outfit = type(id) == "number" and Database.PlayerOutfits.GetByID(id)
    name = cleanName(name)
    if not outfit or outfit.citizenid ~= citizenID then return { ok = false, error = "owner" } end
    if not name then return { ok = false, error = "name" } end
    local taken = Database.PlayerOutfits.GetByOutfitModel(name, citizenID, outfit.model)
    if taken and taken.id ~= id then return { ok = false, error = "duplicate" } end
    if not Database.PlayerOutfits.Rename(id, citizenID, name) then return { ok = false, error = "save" } end
    getOutfitsForPlayer(citizenID)
    return { ok = true }
end)

lib.callback.register("illenium-appearance:server:deleteOutfitV5", function(source, id)
    local citizenID = Framework.GetPlayerID(source)
    local outfit = type(id) == "number" and Database.PlayerOutfits.GetByID(id)
    if not outfit or outfit.citizenid ~= citizenID then return { ok = false, error = "owner" } end
    Database.PlayerOutfitCodes.DeleteByOutfitID(id)
    Database.PlayerOutfits.DeleteByID(id)
    getOutfitsForPlayer(citizenID)
    return { ok = true }
end)

RegisterNetEvent("illenium-appearance:server:resetOutfitCache", function()
    local src = source
    local citizenID = Framework.GetPlayerID(src)
    if citizenID then
        outfitCache[citizenID] = nil
    end
end)

RegisterNetEvent("illenium-appearance:server:ChangeRoutingBucket", function()
    local src = source
    SetPlayerRoutingBucket(src, src)
end)

RegisterNetEvent("illenium-appearance:server:ResetRoutingBucket", function()
    local src = source
    SetPlayerRoutingBucket(src, 0)
end)

if Config.EnablePedMenu then
    lib.addCommand("pedmenu", {
        help = _L("commands.pedmenu.title"),
        params = {
            {
                name = "playerID",
                type = "number",
                help = "Target player's server id",
                optional = true
            },
        },
        restricted = Config.PedMenuGroup
    }, function(source, args)
        local target = source
        if args.playerID then
            local citizenID = Framework.GetPlayerID(args.playerID)
            if citizenID then
                target = args.playerID
            else
                lib.notify(source, {
                    title = _L("commands.pedmenu.failure.title"),
                    description = _L("commands.pedmenu.failure.description"),
                    type = "error",
                    position = Config.NotifyOptions.position
                })
                return
            end
        end
        GrantReactPedMenu(target)
        TriggerClientEvent("illenium-appearance:client:openClothingShopMenu", target, true)
    end)
end

if Config.EnableJobOutfitsCommand then
    lib.addCommand("joboutfits", { help = _L("commands.joboutfits.title"), }, function(source)
        TriggerClientEvent("illenium-apearance:client:outfitsCommand", source, true)
    end)

    lib.addCommand("gangoutfits", { help = _L("commands.gangoutfits.title"), }, function(source)
        TriggerClientEvent("illenium-apearance:client:outfitsCommand", source)
    end)
end

lib.addCommand("reloadskin", { help = _L("commands.reloadskin.title") }, function(source)
    TriggerClientEvent("illenium-appearance:client:reloadSkin", source)
end)

lib.addCommand("clearstuckprops", { help = _L("commands.clearstuckprops.title") }, function(source)
    TriggerClientEvent("illenium-appearance:client:ClearStuckProps", source)
end)

lib.versionCheck("iLLeniumStudios/illenium-appearance")
