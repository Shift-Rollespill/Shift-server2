local function moneyBalances()
    if GetResourceState('qbx_core') == 'started' then
        local player = exports.qbx_core:GetPlayerData()
        return player.money or {}
    elseif GetResourceState('qb-core') == 'started' then
        local player = exports['qb-core']:GetCoreObject().Functions.GetPlayerData()
        return player.money or {}
    elseif GetResourceState('es_extended') == 'started' then
        local player = exports.es_extended:getSharedObject().GetPlayerData()
        local balances = {}
        for _, account in pairs(player.accounts or {}) do
            if account.name == 'money' then balances.cash = account.money end
            if account.name == 'bank' then balances.bank = account.money end
        end
        return balances
    end
    return {}
end

RegisterNUICallback('appearance_get_context', function(_, cb)
    RequestStreamedTextureDict('char_creator_portraits',false)
    local deadline=GetGameTimer()+5000
    while not HasStreamedTextureDictLoaded('char_creator_portraits') and GetGameTimer()<deadline do Wait(0) end
    local ok, balances = pcall(moneyBalances)
    if not ok then balances = {} end
    local config = client.getConfig() or {}
    local photoIndex={}
    if GetResourceState('uz_AutoShot')=='started' then
        local loaded,value=pcall(function() return exports.uz_AutoShot:getHostedPhotoIndex() end)
        if loaded then photoIndex=value end
    end
    cb({
        photoIndex=photoIndex,
        locale = GetConvar('illenium-appearance:uiLocale', 'en'),
        cash = balances.cash, bank = balances.bank,
        shopCost = config.shopCost or 0,
        pricing = config.shopPricing, rules = config.shopRules, baseline = config.shopBaseline,
        tattooCost = Config.TattooCost,
        chargePerTattoo = config.enableExit ~= false and not config.freeCustomization and Config.ChargePerTattoo,
        photoBase = GetConvar('illenium-appearance:photoBase', 'https://cfx-nui-uz_AutoShot/shots')
    })
end)

RegisterNUICallback('appearance_get_outfits', function(_, cb)
    local config = client.getConfig()
    if not config or not (config.components or config.props) then cb({}) return end
    cb(lib.callback.await('illenium-appearance:server:getOutfits', false) or {})
end)

RegisterNUICallback('appearance_preview_outfit', function(id, cb)
    local config = client.getConfig()
    if not config or not (config.components or config.props) then cb(false) return end
    local outfits = lib.callback.await('illenium-appearance:server:getOutfits', false) or {}
    for _, outfit in ipairs(outfits) do
        if outfit.id == id and outfit.model == client.getPedModel(PlayerPedId()) then
            local componentKeys = {[1]='masks', [3]='upperBody', [4]='lowerBody', [5]='bags', [6]='shoes', [7]='scarfAndChains', [8]='shirts', [9]='bodyArmor', [10]='decals', [11]='jackets'}
            local propKeys = {[0]='hats', [1]='glasses', [2]='ear', [6]='watches', [7]='bracelets'}
            local function contains(list, item)
                for _, v in ipairs(list or {}) do if v == item then return true end end
                return false
            end
            if config.components then
                for _, item in ipairs(outfit.components or {}) do
                    local key = componentKeys[item.component_id]
                    if key and (not config.componentConfig or config.componentConfig[key] ~= false) and not (key == 'scarfAndChains' and config.hasTracker) then
                        local settings = client.getComponentSettings(PlayerPedId(), item.component_id)
                        if item.drawable >= settings.drawable.min and item.drawable <= settings.drawable.max and not contains(settings.blacklist.drawables, item.drawable) then
                            local old = {component_id=item.component_id, drawable=GetPedDrawableVariation(PlayerPedId(),item.component_id), texture=GetPedTextureVariation(PlayerPedId(),item.component_id)}
                            client.setPedComponent(PlayerPedId(), item)
                            settings = client.getComponentSettings(PlayerPedId(), item.component_id)
                            if item.texture > settings.texture.max or contains(settings.blacklist.textures,item.texture) then client.setPedComponent(PlayerPedId(),old) end
                        end
                    end
                end
            end
            if config.props then
                for _, item in ipairs(outfit.props or {}) do
                    local key = propKeys[item.prop_id]
                    if key and (not config.propConfig or config.propConfig[key] ~= false) then
                        local settings = client.getPropSettings(PlayerPedId(),item.prop_id)
                        if item.drawable >= settings.drawable.min and item.drawable <= settings.drawable.max and not contains(settings.blacklist.drawables,item.drawable) then
                            local old={prop_id=item.prop_id,drawable=GetPedPropIndex(PlayerPedId(),item.prop_id),texture=GetPedPropTextureIndex(PlayerPedId(),item.prop_id)}
                            client.setPedProp(PlayerPedId(),item)
                            settings=client.getPropSettings(PlayerPedId(),item.prop_id)
                            if item.drawable >= 0 and (item.texture > settings.texture.max or contains(settings.blacklist.textures,item.texture)) then client.setPedProp(PlayerPedId(),old) end
                        end
                    end
                end
            end
            cb({appearanceData=client.getPedAppearance(PlayerPedId()),appearanceSettings=client.getAppearanceSettings()})
            return
        end
    end
    cb(false)
end)

RegisterNUICallback('appearance_camera_input', function(data, cb)
    if client.getConfig() and type(data) == 'table' then client.adjustAppearanceCamera(data) end
    cb(1)
end)
