-- A shop checkout is acknowledged only after payment and persistence succeed.
local sessions, grants = {}, {}

function GrantReactPedMenu(target)
    grants[target] = os.time() + 120
end

local function costs()
    return {clothing=Config.ClothingCost,barber=Config.BarberCost,tattoo=Config.TattooCost,surgeon=Config.SurgeonCost}
end

local function refund(source, amount)
    if amount == 0 then return true end
    if Framework.QBCore() then
        local player=exports['qb-core']:GetCoreObject().Functions.GetPlayer(source)
        return player and player.Functions.AddMoney('cash',amount,'appearance-checkout-refund')
    elseif Framework.ESX() then
        local player=exports.es_extended:getSharedObject().GetPlayerFromId(source)
        if not player then return false end
        player.addAccountMoney('money',amount)
        return true
    elseif Framework.Ox() then
        return exports.ox_inventory:AddItem(source,'cash',amount)
    end
    return false
end

local function validAppearance(appearance)
    if type(appearance)~='table' or type(appearance.model)~='string' or #appearance.model>100 then return false end
    for field, idKey in pairs({components='component_id',props='prop_id'}) do
        local items=appearance[field]
        if type(items)~='table' or #items>12 then return false end
        for _, item in ipairs(items) do
            if type(item)~='table' then return false end
            for _, key in ipairs({idKey,'drawable','texture'}) do
                local value=item[key]
                if type(value)~='number' or value~=value or value%1~=0 or value < -1 or value > 100000 then return false end
            end
        end
    end
    return #json.encode(appearance)<262144
end

lib.callback.register('illenium-appearance:server:beginReactShop',function(source,shopType,isPedMenu)
    if not Framework.GetPlayerID(source) then return {ok=false,error='player'} end
    local cost=costs()[shopType]
    if type(cost)~='number' or cost<0 then return {ok=false,error='shop'} end
    if shopType=="tattoo" and Config.ChargePerTattoo then cost=0 end
    if isPedMenu then
        if not ((grants[source] or 0)>=os.time() or IsPlayerAceAllowed(source,'command.pedmenu')) then return {ok=false,error='permission'} end
        cost=0
        grants[source]=nil
    end
    if sessions[source] and sessions[source].busy then return {ok=false,error='busy'} end
    local rules,baseline,storeIndex
    if not isPedMenu and Config.Stores then
        local position=GetEntityCoords(GetPlayerPed(source))
        local nearest=25.0
        for index,store in ipairs(Config.Stores) do
            local distance=#(position-vector3(store.coords.x,store.coords.y,store.coords.z))
            if store.type==shopType and distance<nearest then nearest=distance storeIndex=index end
        end
        if not storeIndex then return {ok=false,error='shopDistance'} end
        local store=Config.Stores[storeIndex]
        if store.job and (Framework.GetJob(source) or {}).name~=store.job then return {ok=false,error='permission'} end
        if store.gang and (Framework.GetGang(source) or {}).name~=store.gang then return {ok=false,error='permission'} end
    end
    if not isPedMenu and shopType=='clothing' and AppearanceCommerce then
        local citizenID=Framework.GetPlayerID(source)
        baseline=Framework.GetAppearance(citizenID)
        if not baseline then
            -- No active playerskins row (e.g. the creation editor never finished):
            -- use the newest saved skin, otherwise open without per-item pricing.
            -- The first purchase writes the active row.
            local latest=MySQL.scalar.await('SELECT skin FROM playerskins WHERE citizenid = ? ORDER BY id DESC LIMIT 1',{citizenID})
            if latest then
                local decoded,value=pcall(json.decode,latest)
                baseline=decoded and type(value)=='table' and value or nil
            end
            if not baseline then print(('[illenium-appearance] %s has no playerskins row, opening shop without pricing'):format(citizenID)) end
        end
        rules=Config.StoreCatalogs[storeIndex] or {}
        cost=0
    end
    sessions[source]={cost=cost,baseline=baseline,rules=rules,expires=os.time()+7200}
    return {ok=true,cost=cost,pricing=baseline and Config.ClothingPrices or nil,rules=rules,baseline=baseline}

end)

lib.callback.register('illenium-appearance:server:checkoutReactShop',function(source,appearance,outfitName)
    local session=sessions[source]
    if not session or session.expires<os.time() then return {ok=false,error='session'} end
    if session.busy then return {ok=false,error='busy'} end
    if not validAppearance(appearance) then return {ok=false,error='appearance'} end
    if ProtectCivilianClothes then appearance=ProtectCivilianClothes(source,appearance) end -- job clothes are never saved as normal clothes
    local citizenID=Framework.GetPlayerID(source)
    if not citizenID then return {ok=false,error='player'} end
    if outfitName~=nil and outfitName~='' then
        if type(outfitName)~='string' then return {ok=false,error='outfit'} end
        outfitName=outfitName:match('^%s*(.-)%s*$')
        if #outfitName<1 or #outfitName>64 then return {ok=false,error='outfit'} end
    else outfitName=nil end
    if session.baseline then
        local total,err=AppearanceCommerce.total(session.baseline,appearance,session.rules)
        if not total then return {ok=false,error=err} end
        session.cost=total
    end
    session.busy=true
    local charged=false
    local success,result=pcall(function()
        if outfitName and Database.PlayerOutfits.GetByOutfit(outfitName,citizenID) then return {ok=false,error='duplicateOutfit'} end
        if session.cost>0 then
            if not Framework.RemoveMoney(source,'cash',session.cost) then return {ok=false,error='funds'} end
            charged=true
        end
        local queries={}
        if Framework.ESX() then
            queries[#queries+1]={query='UPDATE users SET skin = ? WHERE identifier = ?',values={json.encode(appearance),citizenID}}
        else
            queries[#queries+1]={query='UPDATE playerskins SET active = 0 WHERE citizenid = ?',values={citizenID}}
            queries[#queries+1]={query='DELETE FROM playerskins WHERE citizenid = ? AND model = ?',values={citizenID,appearance.model}}
            queries[#queries+1]={query='INSERT INTO playerskins (citizenid, model, skin, active) VALUES (?, ?, ?, 1)',values={citizenID,appearance.model,json.encode(appearance)}}
        end
        if outfitName then
            queries[#queries+1]={query='INSERT INTO player_outfits (citizenid, outfitname, model, components, props) VALUES (?, ?, ?, ?, ?)',values={citizenID,outfitName,appearance.model,json.encode(appearance.components),json.encode(appearance.props)}}
        end
        if not MySQL.transaction.await(queries) then error('Appearance transaction failed') end
        return {ok=true,cost=session.cost}
    end)
    if not success then
        print(('[illenium-appearance] Checkout failed for %s: %s'):format(source,tostring(result)))
        if charged then
            local refundOk,refunded=pcall(refund,source,session.cost)
            if not refundOk or not refunded then print(('[illenium-appearance] REFUND REQUIRED for %s: $%s'):format(citizenID,session.cost)) end
        end
        session.busy=false
        return {ok=false,error='save'}
    end
    session.busy=false
    if result.ok then
        sessions[source]=nil
        if outfitName and RefreshAppearanceOutfitCache then
            local refreshed,err=pcall(RefreshAppearanceOutfitCache,citizenID)
            if not refreshed then print('[illenium-appearance] Outfit cache refresh: '..tostring(err)) end
        end
    end
    return result
end)

RegisterNetEvent('illenium-appearance:server:cancelReactShop',function()
    if sessions[source] and not sessions[source].busy then sessions[source]=nil end
end)
AddEventHandler('playerDropped',function() sessions[source]=nil grants[source]=nil end)
