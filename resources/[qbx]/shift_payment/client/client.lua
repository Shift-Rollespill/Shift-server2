local QBCore = exports['qb-core']:GetCoreObject()
local cachedNearbyPlayers = {}
local currentJob = nil

-- Cache nearby players within 5m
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
        -- Live-oppdater spillere i NUI hvis POS er åpen
        if currentJob then
            SendNUIMessage({ action = 'updatePlayers', players = cachedNearbyPlayers })
        end
        Wait(5000)
    end
end)

local function buildBusinessData(job)
    local business = Config.Businesses[job]
    if not business then return nil end
    local items = {}
    for _, m in ipairs(business.menus) do
        local info = exports.ox_inventory:Items(m.item)
        items[#items + 1] = {
            item        = m.item,
            label       = (info and info.label) or m.item,
            price       = m.price,
            category    = m.category or 'Ukategorisert',
            description = m.description or '',
        }
    end
    return {
        action = 'open',
        job    = job,
        label  = business.label,
        items  = items,
    }
end

local function openPOS(job)
    local data = buildBusinessData(job)
    if not data then return end
    currentJob = job
    data.nearbyPlayers = cachedNearbyPlayers
    SetNuiFocus(true, true)
    SendNUIMessage(data)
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

-- Public menu (ox_lib context menus, kun lesing)
function showPublicMenu(job)
    local business = Config.Businesses[job]
    local categories = {}
    for _, m in ipairs(business.menus) do
        local cat = m.category or 'Ukategorisert'
        categories[cat] = categories[cat] or {}
        local info = exports.ox_inventory:Items(m.item)
        local label = (info and info.label) or m.item
        categories[cat][#categories[cat] + 1] = {
            title       = label,
            description = ('kr%s — %s'):format(m.price, m.description or ''),
            image       = 'nui://ox_inventory/web/images/' .. m.item .. '.png',
        }
    end
    local catOptions = {}
    for cat, catItems in pairs(categories) do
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

-- NUI: lukk kasse
RegisterNUICallback('closePOS', function(_, cb)
    cb({})
    SetNuiFocus(false, false)
    currentJob = nil
end)

-- NUI: send faktura til kunde (nytt: receipt item-basert flyt)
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

-- NUI: hent ordrer (for ordrestyring-fanen)
RegisterNUICallback('getOrders', function(data, cb)
    cb({})
    lib.callback('shift_payment:getOrders', false, function(orders)
        SendNUIMessage({ action = 'ordersData', orders = orders or {} })
    end, currentJob)
end)

-- NUI: marker ordre som klar
RegisterNUICallback('updateOrderStatus', function(data, cb)
    cb({})
    TriggerServerEvent('shift_betaling:server:updateOrderStatus', data.orderId, data.status)
end)

-- NUI: avbryt ordre
RegisterNUICallback('cancelOrder', function(data, cb)
    cb({})
    TriggerServerEvent('shift_betaling:server:cancelOrder', data.orderId)
end)

-- NUI: betal fra kvittering (kunden klikker "Betal na")
RegisterNUICallback('payReceipt', function(data, cb)
    cb({})
    SetNuiFocus(false, false)
    TriggerServerEvent('shift_betaling:server:payReceipt', data.orderId, data.method, data.employeeSource)
end)

-- NUI: lukk kvittering uten betaling
RegisterNUICallback('closeReceipt', function(_, cb)
    cb({})
    SetNuiFocus(false, false)
end)

-- Server sender kvittering til kunden (via item-bruk)
RegisterNetEvent('shift_payment:client:openReceipt', function(metadata)
    if not metadata then return end
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'openReceipt', receipt = metadata })
end)
