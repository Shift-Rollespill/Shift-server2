local QBCore = exports['qb-core']:GetCoreObject()
local cachedNearbyPlayers = {}
local currentJob = nil

-- Cache nearby players (5m radius, oppdateres hvert 5. sek)
CreateThread(function()
    while true do
        local myCoords = GetEntityCoords(cache.ped)
        cachedNearbyPlayers = {}
        for _, i in ipairs(GetActivePlayers()) do
            if i ~= PlayerId() then
                local ped = GetPlayerPed(i)
                if DoesEntityExist(ped) then
                    local dist = #(GetEntityCoords(ped) - myCoords)
                    if dist <= 5.0 then
                        cachedNearbyPlayers[#cachedNearbyPlayers + 1] = {
                            id   = GetPlayerServerId(i),
                            dist = dist,
                        }
                    end
                end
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
        data.nearbyPlayers = cachedNearbyPlayers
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

-- Public menu (ox_lib, kun lesing)
function showPublicMenu(job)
    local business = Config.Businesses[job]
    local cats = {}
    for _, m in ipairs(business.menus) do
        local cat = m.category or 'Ukategorisert'
        cats[cat] = cats[cat] or {}
        local info = exports.ox_inventory:Items(m.item)
        local label = (info and info.label) or m.item
        cats[cat][#cats[cat] + 1] = {
            title       = label,
            description = ('kr%s — %s'):format(m.price, m.description or ''),
            image       = 'nui://ox_inventory/web/images/' .. m.item .. '.png',
        }
    end
    local catOptions = {}
    for cat, catItems in pairs(cats) do
        catItems[#catItems + 1] = {
            title    = 'Tilbake',
            icon     = 'fas fa-arrow-left',
            onSelect = function() showPublicMenu(job) end,
        }
        catOptions[#catOptions + 1] = {
            title    = cat,
            icon     = 'fas fa-utensils',
            onSelect = function()
                lib.registerContext({ id = 'pub_' .. job .. cat, title = cat, options = catItems })
                lib.showContext('pub_' .. job .. cat)
            end,
        }
    end
    lib.registerContext({ id = 'pub_' .. job, title = 'Meny — ' .. business.label, options = catOptions })
    lib.showContext('pub_' .. job)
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
        items     = data.items,
        orderName = data.orderName,
        orderType = data.orderType,
        tableNum  = data.tableNum,
        total     = data.total,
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
        job      = currentJob,
        item     = data.item,
        label    = data.label,
        category = data.category,
        price    = data.price,
        status   = data.status,
    })
end)

-- Oppdater produkt
RegisterNUICallback('updateProduct', function(data, cb)
    cb({})
    TriggerServerEvent('shift_betaling:server:updateProduct', {
        id       = data.id,
        label    = data.label,
        category = data.category,
        price    = data.price,
        status   = data.status,
    })
end)

-- Slett produkt
RegisterNUICallback('deleteProduct', function(data, cb)
    cb({})
    TriggerServerEvent('shift_betaling:server:deleteProduct', { id = data.id })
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

-- Server sender kvittering til kunden via item-bruk
RegisterNetEvent('shift_payment:client:openReceipt', function(metadata)
    if not metadata then return end
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'openReceipt', receipt = metadata })
end)
