local cardOpen = false
local cardProp
local closeTimer
local sharedViewer = false

local function nuiFocus(state)
    SetNuiFocusKeepInput(state)
    SetNuiFocus(state, false)
    cardOpen = state
end

local function spawnCardProp()
    local model = LoadModel(Config.CardProp)
    if not model then return end

    local ped = cache.ped
    local coords = GetEntityCoords(ped)

    cardProp = CreateObject(model, coords.x, coords.y, coords.z + 0.2, true, true, true)

    AttachEntityToEntity(cardProp, ped, GetPedBoneIndex(ped, 28422), 0.13, 0.02, -0.04, -90.0, -180.0, 300.0, true, true, false, true, 1, true)
    SetModelAsNoLongerNeeded(model)
end

local function removeCardProp()
    if cardProp and DoesEntityExist(cardProp) then
        DeleteEntity(cardProp)
    end
    cardProp = nil
end

local function closeCard()
    if not cardOpen then return end

    if closeTimer then
        closeTimer = nil
    end

    nuiFocus(false)
    SendNUIMessage({ action = 'close' })
    removeCardProp()
end

--- Kalt fra client/main.lua sin 'shift_accesscard:client:showCard' net-event.
---@param payload table fra server/cards.lua sin GetCardViewPayload
function ShowAccessCard(payload)
    if not payload then return end
    if sharedViewer then return end
    if cardOpen then closeCard() end

    if GetResourceState('shift_idcard') == 'started' then
        local message = {action = 'show', card = payload, closeKey = Config.CardView.closeKey, autoCloseMs = Config.CardView.autoCloseMs}
        if not exports['shift_idcard']:ShowAccessDocument(message) then
            lib.notify({description = 'Lukk kortet du allerede viser, og prøv igjen.', type = 'inform'})
            return
        end
        sharedViewer = true
        cardOpen = true
        spawnCardProp()
        return
    end
    nuiFocus(true)
    spawnCardProp()

    SendNUIMessage({ action = 'show', card = payload, closeKey = Config.CardView.closeKey })

    local myTimer = {}
    closeTimer = myTimer

    if Config.CardView.autoCloseMs and Config.CardView.autoCloseMs > 0 then
        SetTimeout(Config.CardView.autoCloseMs, function()
            if closeTimer == myTimer then
                closeCard()
            end
        end)
    end
end

--- Kalt fra client/menu.lua sin "Vis tjenestebevis"-handling. Samme overlay/lukkemekanikk som
--- ShowAccessCard, bare med en annen NUI-action og uten auto-close (spilleren styrer selv
--- nar de vil snu/lukke tjenestebeviset).
---@param payload table fra server/callbacks.lua sin shift_accesscard:getServiceCertificate
function ShowServiceCertificate(payload)
    if not payload then return end
    if sharedViewer then return end
    if cardOpen then closeCard() end

    if GetResourceState('shift_idcard') == 'started' then
        local message = {action = 'showCertificate', certificate = payload, closeKey = Config.CardView.closeKey}
        if not exports['shift_idcard']:ShowAccessDocument(message) then
            lib.notify({description = 'Lukk kortet du allerede viser, og prøv igjen.', type = 'inform'})
            return
        end
        sharedViewer = true
        cardOpen = true
        spawnCardProp()
        return
    end
    nuiFocus(true)
    spawnCardProp()

    closeTimer = nil
    SendNUIMessage({ action = 'showCertificate', certificate = payload, closeKey = Config.CardView.closeKey })
end

RegisterNUICallback('closeCard', function(_, cb)
    closeCard()
    cb(1)
end)

AddEventHandler('onClientResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    if cardOpen and not sharedViewer then nuiFocus(false) end
    removeCardProp()
end)

AddEventHandler('shift_idcard:client:externalClosed', function()
    if not sharedViewer then return end
    sharedViewer = false
    cardOpen = false
    removeCardProp()
end)
