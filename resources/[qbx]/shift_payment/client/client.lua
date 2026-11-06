local cachedNearbyPlayers = {}
local currentJob = nil

local function getFallbackPlayerName(serverId)
    for _, playerId in ipairs(GetActivePlayers()) do
        if GetPlayerServerId(playerId) == serverId then
            return GetPlayerName(playerId) or ('Spiller #' .. serverId)
        end
    end
    return 'Spiller #' .. serverId
end

local function getCharacterPlayers(serverIds)
    local ok, players = pcall(function()
        return lib.callback.await('shift_payment:getCharacterNames', false, serverIds)
    end)

    if ok and type(players) == 'table' then
        return players
    end

    local fallback = {}
    for _, serverId in ipairs(serverIds) do
        fallback[#fallback + 1] = {
            id = serverId,
            name = getFallbackPlayerName(serverId),
        }
    end
    return fallback
end

local function getInvoiceRecipients()
    local serverIds = { GetPlayerServerId(PlayerId()) }

    for _, playerId in ipairs(GetActivePlayers()) do
        if playerId ~= PlayerId() then
            serverIds[#serverIds + 1] = GetPlayerServerId(playerId)
        end
    end

    local players = getCharacterPlayers(serverIds)
    local selfId = serverIds[1]
    for _, player in ipairs(players) do
        player.self = player.id == selfId
    end

    return players
end

-- Cache alle spillere på serveren (oppdateres hvert 5. sek)
CreateThread(function()
    while true do
        local recipients = getInvoiceRecipients()
        cachedNearbyPlayers = {}
        for _, player in ipairs(recipients) do
            if not player.self then
                cachedNearbyPlayers[#cachedNearbyPlayers + 1] = player
            end
        end

        if currentJob then
            SendNUIMessage({ action = 'updatePlayers', players = cachedNearbyPlayers })
        end
        Wait(5000)
    end
end)

-- Apne POS: henter produkter og innstillinger fra server
local function openPOS(job)
    currentJob = job
    lib.callback('shift_payment:getBusinessData', false, function(data)
        if not data then currentJob = nil return end
        data.nearbyPlayers = getInvoiceRecipients()
        SetNuiFocus(true, true)
        SendNUIMessage(data)
    end, job)
end

-- ox_target zones
CreateThread(function()
    for job, data in pairs(Config.Businesses) do
        for _, coords in ipairs(data.position or {}) do
            exports.ox_target:addBoxZone({
                coords   = coords,
                size     = vec3(1.2, 1.2, 1.2),
                rotation = 0,
                debug    = false,
                options  = {{
                    label    = 'Apne kasse',
                    icon     = 'fas fa-cash-register',
                    groups   = data.jobs,
                    onSelect = function() openPOS(job) end,
                }},
            })
        end
        for _, coords in ipairs(data.menuPosition or {}) do
            exports.ox_target:addBoxZone({
                coords   = coords,
                size     = vec3(1.2, 1.2, 1.2),
                rotation = 0,
                debug    = false,
                options  = {{
                    label    = 'Se meny',
                    icon     = 'fas fa-book-open',
                    onSelect = function() showPublicMenu(job) end,
                }},
            })
        end
    end
end)

-- Public menu (NUI overlay) — uses live DB products matching POS
function showPublicMenu(job)
    local business = Config.Businesses[job]
    if not business then return end

    lib.callback('shift_payment:getProducts', false, function(products)
        local cats = {}
        local catOrder = {}
        for _, p in ipairs(products or {}) do
            if p.status ~= 'unavailable' then
                local cat = p.category or 'Ukategorisert'
                if not cats[cat] then
                    cats[cat] = {}
                    catOrder[#catOrder + 1] = cat
                end
                cats[cat][#cats[cat] + 1] = {
                    label       = p.label or p.item,
                    price       = p.price,
                    item        = p.item,
                    ingredients = p.ingredients,
                }
            end
        end
        local pages = {}
        for _, cat in ipairs(catOrder) do
            pages[#pages + 1] = { category = cat, items = cats[cat] }
        end
        SetNuiFocus(true, true)
        SendNUIMessage({
            action   = 'openPublicMenu',
            business = business.label,
            pages    = pages,
        })
    end, job)
end

-- ==================== NUI CALLBACKS ====================

RegisterNUICallback('closePOS', function(_, cb)
    cb({})
    SetNuiFocus(false, false)
    currentJob = nil
end)

-- Send faktura til kunde (ansatt)
RegisterNUICallback('chargeCustomer', function(data, cb)
    cb({})
    SetNuiFocus(false, false)
    local job = currentJob
    currentJob = nil
    TriggerServerEvent('shift_betaling:server:sendInvoice', data.recipientId, job, {
        items      = data.items,
        orderName  = data.orderName,
        orderType  = data.orderType,
        tableNum   = data.tableNum,
        total      = data.total,
        discount   = data.discount or 0,
        method     = data.method or 'cash',
        couponCode = data.couponCode or '',
    })
end)

-- Hent ordrer (ordrestyring-fane)
RegisterNUICallback('getOrders', function(data, cb)
    cb({})
    lib.callback('shift_payment:getOrders', false, function(orders)
        SendNUIMessage({ action = 'ordersData', orders = orders or {} })
    end, currentJob)
end)

-- Marker ordre som klar
RegisterNUICallback('updateOrderStatus', function(data, cb)
    cb({})
    TriggerServerEvent('shift_betaling:server:updateOrderStatus', data.orderId, data.status)
end)

-- Avbryt ordre
RegisterNUICallback('cancelOrder', function(data, cb)
    cb({})
    TriggerServerEvent('shift_betaling:server:cancelOrder', data.orderId)
end)

RegisterNUICallback('getCancelledOrders', function(data, cb)
    cb({})
    lib.callback('shift_payment:getCancelledOrders', false, function(orders)
        SendNUIMessage({ action = 'cancelledOrdersData', orders = orders or {} })
    end, currentJob)
end)

-- Betal fra kvittering (kunde)
RegisterNUICallback('payReceipt', function(data, cb)
    cb({})
    SetNuiFocus(false, false)
    TriggerServerEvent('shift_betaling:server:payReceipt', data.orderId, data.method, data.employeeSource)
end)

-- Lukk kvittering
RegisterNUICallback('closeReceipt', function(_, cb)
    cb({})
    SetNuiFocus(false, false)
end)

-- Lukk offentlig meny
RegisterNUICallback('closePublicMenu', function(_, cb)
    cb({})
    SetNuiFocus(false, false)
end)

-- lb-phone notifikasjon sendt fra server
RegisterNetEvent('shift_payment:phoneNotify', function(data)
    exports[GetResourceState('shift_telefon') == 'started' and 'shift_telefon' or 'lb-phone']:SendNotification(data)
end)

-- Hent produkter (produktfane)
RegisterNUICallback('getProducts', function(data, cb)
    cb({})
    lib.callback('shift_payment:getProducts', false, function(products)
        SendNUIMessage({ action = 'productsData', products = products or {} })
    end, currentJob)
end)

-- Legg til produkt
RegisterNUICallback('addProduct', function(data, cb)
    cb({})
    TriggerServerEvent('shift_betaling:server:addProduct', {
        job         = currentJob,
        item        = data.item,
        label       = data.label,
        category    = data.category,
        price       = data.price,
        status      = data.status,
        ingredients = data.ingredients,
    })
end)

-- Oppdater produkt
RegisterNUICallback('updateProduct', function(data, cb)
    cb({})
    TriggerServerEvent('shift_betaling:server:updateProduct', {
        id          = data.id,
        label       = data.label,
        category    = data.category,
        price       = data.price,
        status      = data.status,
        ingredients = data.ingredients,
    })
end)

-- Slett produkt
RegisterNUICallback('deleteProduct', function(data, cb)
    cb({})
    TriggerServerEvent('shift_betaling:server:deleteProduct', { id = data.id })
end)

-- Kuponger
RegisterNUICallback('addCoupon', function(data, cb)
    cb({})
    TriggerServerEvent('shift_betaling:server:addCoupon', {
        job      = currentJob,
        code     = data.code,
        type     = data.type,
        value    = data.value,
        maxUses  = data.maxUses,
        expires  = data.expires,
    })
end)

RegisterNUICallback('deleteCoupon', function(data, cb)
    cb({})
    TriggerServerEvent('shift_betaling:server:deleteCoupon', { job = currentJob, code = data.code })
end)

-- Lagre innstillinger
RegisterNUICallback('saveSettings', function(data, cb)
    cb({})
    TriggerServerEvent('shift_betaling:server:saveSettings', {
        job          = currentJob,
        shop_name    = data.shop_name,
        shop_phone   = data.shop_phone,
        shop_address = data.shop_address,
        shop_logo    = data.shop_logo,
    })
end)

-- ox_inventory kaller denne eksporten direkte når spilleren bruker order_receipt
-- data inneholder itemdefinisjonen; metadata hentes fra selve inventory-sloten
exports('openReceiptNUI', function(data)
    -- Hindre at kvitteringen konsumeres ved åpning (den slettes kun ved betaling)
    if type(data.export) == 'function' then
        data.export(false)
    end

    local slot = data and data.slot
    if not slot then return end

    -- Kjør i coroutine så MySQL.query.await fungerer
    CreateThread(function()
        -- Søk opp order_receipt i inventory og hent metadata fra riktig slot
        local items = exports.ox_inventory:Search('slots', 'order_receipt')
        local metadata = nil

        if items then
            for _, item in pairs(items) do
                if item.slot == slot then
                    metadata = item.metadata
                    break
                end
            end
        end

        if not metadata or not next(metadata) then return end

        -- Sync live order status (cancelled / paid) from server
        if metadata.orderId then
            local status = lib.callback.await('shift_payment:getOrderStatus', false, metadata.orderId)
            if status then
                metadata.cancelled = status.status == 'cancelled'
                metadata.isPaid    = status.payment_status == 'paid'
            end
        end

        SetNuiFocus(true, true)
        SendNUIMessage({ action = 'openReceipt', receipt = metadata })
    end)
end)
