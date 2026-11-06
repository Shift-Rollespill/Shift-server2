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
        locale = GetConvar('illenium-appearance:uiLocale', 'nb'),
        cash = balances.cash, bank = balances.bank,
        shopCost = config.shopCost or 0,
        pricing = config.shopPricing, rules = config.shopRules, baseline = config.shopBaseline,
        tattooCost = Config.TattooCost,
        chargePerTattoo = config.enableExit ~= false and not config.freeCustomization and Config.ChargePerTattoo,
        photoBase = GetConvar('illenium-appearance:photoBase', 'https://cfx-nui-uz_AutoShot/shots')
    })
end)

-- Shift: «FRISYRER» at the barber uses the outfit row with config.outfitsMenu = "hair".
-- These callbacks then read and write saved hairstyles instead of outfits.
local function hairSession()
    local config = client.getConfig()
    return config and config.outfitsMenu == "hair"
end
local function hairList()
    return lib.callback.await('illenium-appearance:server:getHairstyles', false) or {}
end
local function currentBeard(ped)
    local ok, overlays = pcall(client.getPedAppearance, ped)
    return ok and type(overlays) == 'table' and type(overlays.headOverlays) == 'table' and overlays.headOverlays.beard or nil
end

-- Shift: G «JOBBUNIFORMER» at a job wardrobe uses the row with config.outfitsMenu = "uniform".
-- id 0 is «SIVILE KLÆR» (only while a uniform is worn); other ids are Config.Outfits places.
local function uniformSession()
    local config = client.getConfig()
    return config and config.outfitsMenu == "uniform" and config or nil
end
local function playerJobData()
    if GetResourceState('qbx_core') ~= 'started' then return nil end
    return exports.qbx_core:GetPlayerData()
end
local uniformCache = nil -- { config, list }: built once when the menu opens
local function uniformList(config)
    if uniformCache and uniformCache.config == config then return uniformCache.list end
    local data = playerJobData()
    local grade = data and data.job and data.job.grade and data.job.grade.level or 0
    local model = client.getPedModel(PlayerPedId())
    local list = {}
    for _, uniform in ipairs(Uniforms.list(config.uniformJob, model, grade)) do
        list[#list + 1] = { id = uniform.id, group = uniform.group, name = uniform.name, model = model, components = uniform.components, props = uniform.props }
    end
    uniformCache = { config = config, list = list }
    return list
end
UniformPreview = nil -- last id shown, used by appearance_save (game/nui.lua)

RegisterNUICallback('appearance_get_outfits', function(_, cb)
    if hairSession() then cb(hairList()) return end
    local uniformConfig = uniformSession()
    if uniformConfig then UniformPreview = nil uniformCache = nil cb(uniformList(uniformConfig)) return end
    local config = client.getConfig()
    if not config or not (config.components or config.props) then cb({}) return end
    cb(lib.callback.await('illenium-appearance:server:getOutfits', false) or {})
end)

RegisterNUICallback('appearance_preview_outfit', function(id, cb)
    local uniformConfig = uniformSession()
    if uniformConfig then
        local ped = PlayerPedId()
        for _, item in ipairs(uniformList(uniformConfig)) do
            if item.id == id then
                local clothes = item
                if item.civilian then
                    local data = playerJobData()
                    clothes = data and data.metadata and data.metadata.civilianClothes
                end
                if type(clothes) == 'table' then
                    client.setPedComponents(ped, clothes.components)
                    client.setPedProps(ped, clothes.props)
                    UniformPreview = id
                    cb({appearanceData=client.getPedAppearance(ped),appearanceSettings=client.getAppearanceSettings()})
                    return
                end
            end
        end
        cb(false)
        return
    end
    if hairSession() then
        local ped = PlayerPedId()
        for _, style in ipairs(hairList()) do
            if style.id == id and style.model == client.getPedModel(ped) then
                local start = client.getAppearance() or {}
                client.setPedHair(ped, style.hair, start.tattoos)
                if type(style.beard) == 'table' then
                    SetPedHeadOverlay(ped, 1, style.beard.style, (style.beard.opacity or 1.0) + 0.0)
                    SetPedHeadOverlayColor(ped, 1, 1, style.beard.color or 0, style.beard.secondColor or 0)
                end
                cb({appearanceData=client.getPedAppearance(ped),appearanceSettings=client.getAppearanceSettings()})
                return
            end
        end
        cb(false)
        return
    end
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

-- v5 saved-outfit menu. Same storage and callbacks as before, with results the menu can show.
local function outfitList()
    return lib.callback.await('illenium-appearance:server:getOutfits', false) or {}
end
local function outfitSession()
    local config = client.getConfig()
    return config and config.outfitsMenu
end

RegisterNUICallback('appearance_outfits_save', function(data, cb)
    if not outfitSession() or uniformSession() or type(data) ~= 'table' then cb({ok=false,error='session'}) return end
    if hairSession() then
        local ped = PlayerPedId()
        local appearance = client.getPedAppearance(ped)
        local result = lib.callback.await('illenium-appearance:server:saveHairstyle', false, data.name, client.getPedModel(ped), appearance.hair, currentBeard(ped))
        if type(result) == 'table' and result.ok then result.outfits = hairList() end
        cb(result or {ok=false,error='save'})
        return
    end
    local ped = PlayerPedId()
    local result = lib.callback.await('illenium-appearance:server:saveOutfitV5', false, data.name, client.getPedModel(ped), client.getPedComponents(ped), client.getPedProps(ped))
    if type(result) == 'table' and result.ok then result.outfits = outfitList() end
    cb(result or {ok=false,error='save'})
end)

RegisterNUICallback('appearance_outfits_rename', function(data, cb)
    if not outfitSession() or uniformSession() or type(data) ~= 'table' then cb({ok=false,error='session'}) return end
    if hairSession() then
        local result = lib.callback.await('illenium-appearance:server:renameHairstyle', false, data.id, data.name)
        if type(result) == 'table' and result.ok then result.outfits = hairList() end
        cb(result or {ok=false,error='save'})
        return
    end
    local result = lib.callback.await('illenium-appearance:server:renameOutfit', false, data.id, data.name)
    if type(result) == 'table' and result.ok then result.outfits = outfitList() end
    cb(result or {ok=false,error='save'})
end)

RegisterNUICallback('appearance_outfits_delete', function(data, cb)
    if not outfitSession() or uniformSession() or type(data) ~= 'table' then cb({ok=false,error='session'}) return end
    if hairSession() then
        local result = lib.callback.await('illenium-appearance:server:deleteHairstyle', false, data.id)
        if type(result) == 'table' and result.ok then result.outfits = hairList() end
        cb(result or {ok=false,error='save'})
        return
    end
    local result = lib.callback.await('illenium-appearance:server:deleteOutfitV5', false, data.id)
    if type(result) == 'table' and result.ok then result.outfits = outfitList() end
    cb(result or {ok=false,error='save'})
end)

RegisterNUICallback('appearance_outfits_code', function(data, cb)
    if not outfitSession() or hairSession() or uniformSession() or type(data) ~= 'table' then cb({ok=false}) return end
    local code = lib.callback.await('illenium-appearance:server:generateOutfitCode', false, data.id)
    cb(code and {ok=true,code=code} or {ok=false})
end)

RegisterNUICallback('appearance_outfits_copy', function(data, cb)
    if outfitSession() and type(data) == 'table' and type(data.code) == 'string' and #data.code < 64 then lib.setClipboard(data.code) end
    cb(1)
end)

RegisterNUICallback('appearance_outfits_import', function(data, cb)
    if not outfitSession() or hairSession() or uniformSession() or type(data) ~= 'table' or type(data.code) ~= 'string' then cb({ok=false,error='invalid'}) return end
    local code = data.code:gsub('%s', ''):sub(1, 64)
    local ok, err = lib.callback.await('illenium-appearance:server:importOutfitCode', false, nil, code)
    if ok then cb({ok=true,outfits=outfitList()}) else cb({ok=false,error=err or 'invalid'}) end
end)

RegisterNUICallback('appearance_camera_input', function(data, cb)
    if client.getConfig() and type(data) == 'table' then client.adjustAppearanceCamera(data) end
    cb(1)
end)
