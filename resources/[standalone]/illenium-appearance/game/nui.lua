local client = client

RegisterNUICallback("appearance_get_locales", function(_, cb)
    cb(Locales[GetConvar("illenium-appearance:locale", "en")].UI)
end)

RegisterNUICallback("appearance_get_settings", function(_, cb)
    cb({ appearanceSettings = client.getAppearanceSettings() })
end)

RegisterNUICallback("appearance_get_data", function(_, cb)
    Wait(250)
    local appearanceData = client.getAppearance()
    if appearanceData.tattoos then
        client.setPedTattoos(PlayerPedId(), appearanceData.tattoos)
    end
    cb({ config = client.getConfig(), appearanceData = appearanceData })
end)

RegisterNUICallback("appearance_set_camera", function(camera, cb)
    cb(1)
    client.setCamera(camera)
end)

RegisterNUICallback("appearance_turn_around", function(_, cb)
    cb(1)
    client.pedTurn(PlayerPedId(), 180.0)
end)

RegisterNUICallback("appearance_rotate_camera", function(direction, cb)
    cb(1)
    client.rotateCamera(direction)
end)

RegisterNUICallback("appearance_change_model", function(model, cb)
    local playerPed = client.setPlayerModel(model)

    SetEntityHeading(PlayerPedId(), client.getHeading())
    SetEntityInvincible(playerPed, true)
    TaskStandStill(playerPed, -1)
    client.setCamera("current")

    cb({
        appearanceSettings = client.getAppearanceSettings(),
        appearanceData = client.getPedAppearance(playerPed)
    })
end)

RegisterNUICallback("appearance_change_component", function(component, cb)
    client.setPedComponent(PlayerPedId(), component)
    cb(client.getComponentSettings(PlayerPedId(), component.component_id))
end)

RegisterNUICallback("appearance_change_prop", function(prop, cb)
    client.setPedProp(PlayerPedId(), prop)
    cb(client.getPropSettings(PlayerPedId(), prop.prop_id))
end)

RegisterNUICallback("appearance_change_head_blend", function(headBlend, cb)
    cb(1)
    client.setPedHeadBlend(PlayerPedId(), headBlend)
end)

RegisterNUICallback("appearance_change_face_feature", function(faceFeatures, cb)
    cb(1)
    client.setPedFaceFeatures(PlayerPedId(), faceFeatures)
end)

RegisterNUICallback("appearance_change_head_overlay", function(headOverlays, cb)
    cb(1)
    client.setPedHeadOverlays(PlayerPedId(), headOverlays)
end)

RegisterNUICallback("appearance_change_hair", function(hair, cb)
    client.setPedHair(PlayerPedId(), hair)
    cb(client.getHairSettings(PlayerPedId()))
end)

RegisterNUICallback("appearance_change_eye_color", function(eyeColor, cb)
    cb(1)
    client.setPedEyeColor(PlayerPedId(), eyeColor)
end)

RegisterNUICallback("appearance_apply_tattoo", function(data, cb)
    local config=client.getConfig()
    if not config or type(data)~='table' or type(data.updatedTattoos)~='table' then cb({ok=false,error='session'}) return end
    local free=config.enableExit==false or config.freeCustomization or not Config.ChargePerTattoo
    if not free then
        local success,paid,reason=pcall(lib.callback.await,"illenium-appearance:server:payForTattoo",false,data.tattoo)
        if not success then cb({ok=false,error='paymentUnavailable'}) return end
        if not paid then cb({ok=false,error=reason or 'funds'}) return end
    end
    client.addPedTattoo(PlayerPedId(),data.updatedTattoos)
    cb({ok=true})
end)

RegisterNUICallback("appearance_preview_tattoo", function(previewTattoo, cb)
    cb(1)
    client.setPreviewTattoo(PlayerPedId(), previewTattoo.data, previewTattoo.tattoo)
end)

RegisterNUICallback("appearance_delete_tattoo", function(data, cb)
    cb(1)
    client.removePedTattoo(PlayerPedId(), data)
end)

RegisterNUICallback("appearance_wear_clothes", function(dataWearClothes, cb)
    cb(1)
    client.wearClothes(dataWearClothes.data, dataWearClothes.key)
end)

RegisterNUICallback("appearance_remove_clothes", function(clothes, cb)
    cb(1)
    client.removeClothes(clothes)
end)

-- v5: the tattoo tab shows the body without clothes. Only the ped changes; the clothes in
-- the editor data stay as they are and are put back when the tab is left or on save.
local undressed = false
local function dress(appearance)
    if not undressed or type(appearance) ~= 'table' then return end
    undressed = false
    client.setPedComponents(PlayerPedId(), appearance.components)
    client.setPedProps(PlayerPedId(), appearance.props)
end

RegisterNUICallback("appearance_undress", function(data, cb)
    if not client.getConfig() or type(data) ~= 'table' then cb(0) return end
    if not data.undress then
        dress(data)
        cb(1)
        return
    end
    local ped = PlayerPedId()
    local gender = client.getPedDecorationType()
    for _, kind in ipairs({ "head", "body", "bottom" }) do
        for _, component in ipairs(constants.DATA_CLOTHES[kind].components[gender]) do
            SetPedComponentVariation(ped, component[1], component[2], 0, 0)
        end
    end
    SetPedComponentVariation(ped, 7, 0, 0, 0) -- scarf and chains
    SetPedComponentVariation(ped, 9, 0, 0, 0) -- body armour
    for _, propId in ipairs(constants.PED_PROPS_IDS) do ClearPedProp(ped, propId) end
    undressed = true
    cb(1)
end)

RegisterNUICallback("appearance_save", function(data, cb)
    if type(data) ~= 'table' then cb({ok=false,error='appearance'}) return end
    local appearance = data.appearance or data
    local config = client.getConfig()
    if not config then cb({ok=false,error='session'}) return end
    -- Shift: G «JOBBUNIFORMER». ENTER puts on the shown uniform (or «SIVILE KLÆR»); the
    -- character's own clothes are never saved here, only remembered on the server.
    if config.outfitsMenu == 'uniform' then
        -- Shift: the shown uniform is checked on the server (job, duty, grade) and then
        -- saved as the character's clothes by the menu's callback, like any outfit.
        local id = UniformPreview
        if type(id) ~= 'number' then cb({ok=false,error='appearance'}) return end
        local success, result = pcall(lib.callback.await, 'illenium-appearance:server:putOnUniform', false, config.uniformJob, id, client.getPedModel(PlayerPedId()))
        if not success or type(result) ~= 'table' or not result.ok then
            cb(success and type(result) == 'table' and result or {ok=false,error='save'})
            return
        end
        client.setPedComponents(PlayerPedId(), result.outfit.components)
        client.setPedProps(PlayerPedId(), result.outfit.props)
        UniformPreview = nil
        client.exitPlayerCustomization(client.getPedAppearance(PlayerPedId()))
        cb({ok=true})
        return
    end
    -- v5 job wardrobe: «Lagre» stores the job outfit only, never the character's clothes.
    if config.jobWardrobe then
        local clothes = { model = appearance.model, components = appearance.components, props = appearance.props }
        local success, result = pcall(lib.callback.await, 'illenium-appearance:server:saveJobOutfit', false, config.jobWardrobe, clothes, config.civilianClothes)
        if not success or type(result) ~= 'table' or not result.ok then
            cb(success and type(result) == 'table' and result or {ok=false,error='save'})
            return
        end
        dress(appearance)
        client.exitPlayerCustomization(appearance)
        cb({ok=true})
        return
    end
    if config.reactCheckout then
        local success,result=pcall(lib.callback.await,'illenium-appearance:server:checkoutReactShop',false,appearance,data.outfitName)
        if not success or type(result) ~= 'table' or not result.ok then
            cb(success and type(result) == 'table' and result or {ok=false,error='save'})
            return
        end
        config.reactCheckoutPersisted=true
    end
    dress(appearance)
    client.wearClothes(appearance, "head")
    client.wearClothes(appearance, "body")
    client.wearClothes(appearance, "bottom")
    client.exitPlayerCustomization(appearance)
    cb({ok=true})
end)

RegisterNUICallback("appearance_exit", function(_, cb)
    local config=client.getConfig()
    if not config or config.enableExit==false then cb({ok=false,error='exitDisabled'}) return end
    cb(1)
    undressed = false -- the original appearance is put back as a whole
    TriggerServerEvent('illenium-appearance:server:cancelReactShop')
    client.exitPlayerCustomization()
end)

RegisterNUICallback("rotate_left", function(_, cb)
    cb(1)
    client.pedTurn(PlayerPedId(), 10.0)
end)

RegisterNUICallback("rotate_right", function(_, cb)
    cb(1)
    client.pedTurn(PlayerPedId(), -10.0)
end)

RegisterNUICallback("get_theme_configuration", function(_, cb)
    cb(Config.Theme)
end)
