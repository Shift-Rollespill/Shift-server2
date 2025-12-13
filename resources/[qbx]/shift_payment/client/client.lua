---@type QBX.Core
local QBCore = exports['qb-core']:GetCoreObject()
local tempOrders = {}
local cachedNearbyPlayers = {}

local orderedCategories = { "Drikke", "Varm mat", "Dessert", "Mekaniker", "Utstyr", "Ukategorisert" }

local cachedNearbyPlayers = {}

local function getItemImage(itemName, itemInfo)
    local name = type(itemName) == 'table' and itemName.name or itemName
    local imageName

    -- Prøv å hente bilde fra ox_inventory metadata
    if itemInfo and itemInfo.client and itemInfo.client.image then
        -- Hvis bildet allerede er en fullstendig sti, bruk det direkte
        if string.match(itemInfo.client.image, "^nui://") then
            imageName = itemInfo.client.image  -- Bruk den fulle banen fra metadata
        else
            imageName = 'nui://ox_inventory/web/images/' .. itemInfo.client.image  -- Bygg full sti hvis bildet er relativt
        end
    end

    -- Fallback til standard bildesystem hvis ikke funnet i metadata
    if not imageName then
        imageName = tostring(name) .. '.png'  -- Fallback-bildet
        imageName = 'nui://ox_inventory/web/images/' .. imageName  -- Bygg fallback-bildestien
    end

    -- Returner den fullstendige stien til bildet i NUI
    return imageName
end


-- Oppdaterer spillerliste i nærheten
CreateThread(function()
    while true do
        local playerPed = cache.ped
        local myCoords = GetEntityCoords(playerPed)
        cachedNearbyPlayers = {}

        for _, i in ipairs(GetActivePlayers()) do
            if i ~= PlayerId() then
                local ped = GetPlayerPed(i)
                if DoesEntityExist(ped) then
                    local dist = #(GetEntityCoords(ped) - myCoords)
                    if dist <= 5.0 then
                        local serverId = GetPlayerServerId(i)
                        table.insert(cachedNearbyPlayers, {
                            id = serverId,
                            dist = dist
                        })
                    end
                end
            end
        end

        Wait(5000)
    end
end)

-- Legger til målområder
CreateThread(function()
    for job, data in pairs(Config.Businesses) do
        -- Handle multiple interaction zones
        for _, coords in ipairs(data.position or {}) do
            exports.ox_target:addBoxZone({
                coords = coords,
                size = vec3(1, 1, 1),
                rotation = 0,
                debug = false,
                options = {{
                    label = 'Opprett Bestilling',
                    icon = 'fas fa-store',
                    groups = data.jobs,
                    onSelect = function()
                        TriggerEvent('shift_betaling:client:OpenMainMenu', job)
                    end
                }}
            })
        end

        for _, coords in ipairs(data.menuPosition or {}) do
            exports.ox_target:addBoxZone({
                coords = coords,
                size = vec3(1, 1, 1),
                rotation = 0,
                debug = false,
                options = {{
                    label = 'Se Meny',
                    icon = 'fas fa-book-open',
                    onSelect = function()
                        showPublicMenu(job)
                    end
                }}
            })
        end
    end
end)


function showPublicMenu(job)
    local business = Config.Businesses[job]
    local categories = {}

    -- Grupperer menyene etter kategori
    for _, m in ipairs(business.menus) do
        local category = m.category or "Ukategorisert"
        categories[category] = categories[category] or {}

        local itemInfo = exports.ox_inventory:Items(m.item)
        local label = itemInfo and itemInfo.label or m.item
        local imagePath = getItemImage(m.item, itemInfo)  -- Fetch image using updated function
        local description = ('kr%s - %s'):format(m.price, m.description or '')

        table.insert(categories[category], {
            title = label,
            description = description,
            image = imagePath
        })
    end

    -- Lag en hovedmeny med kategorier (Drikke, Varm mat, osv.)
    local categoryOptions = {}
    for cat, items in pairs(categories) do
        -- Kategorimenyer med tilbake-knapp
        table.insert(categoryOptions, {
            title = cat,
            icon = 'fas fa-cogs',  -- Velg passende ikon
            onSelect = function()
                -- Legg til tilbake-knapp i hver kategori
                table.insert(items, {
                    title = "Tilbake",
                    icon = "fas fa-arrow-left",  -- Tilbake ikon
                    onSelect = function()
                        showPublicMenu(job)  -- Gå tilbake til hovedmenyen
                    end
                })

                -- Registrer kategori menyen
                lib.registerContext({
                    id = 'public_menu_' .. job .. '_' .. cat,
                    title = cat .. ' - ' .. business.label,
                    options = items
                })
                lib.showContext('public_menu_' .. job .. '_' .. cat)
            end
        })
    end

    -- Registrer hovedmeny med kategorier og tilbake-knapp
    lib.registerContext({
        id = 'public_menu_' .. job,
        title = 'Meny - ' .. business.label,
        options = categoryOptions
    })

    lib.showContext('public_menu_' .. job)
end


RegisterNetEvent('shift_betaling:client:OpenMainMenu', function(job)
    lib.registerContext({
        id = 'business_main_' .. job,
        title = Config.Businesses[job].label,
        options = {
            {
                title = 'Opprett ny bestilling',
                icon = 'fas fa-plus',
                onSelect = function()
                    TriggerEvent('shift_betaling:client:NewOrder', job)
                end
            }
        }
    })
    lib.showContext('business_main_' .. job)
end)

RegisterNetEvent('shift_betaling:client:NewOrder', function(job)
    tempOrders[job] = { items = {} }

    local input = lib.inputDialog('Navngi Bestillingen', {
        {
            type = 'input',
            label = 'Hva skal bestillingen hete?',
            placeholder = 'F.eks. "Ønsker ekstra ekstra stor burger"',
            required = true
        }
    })

    -- Spilleren trykket ESC eller avbrøt
    if not input then
        lib.notify({ description = 'Bestilling avbrutt.', type = 'error' })
        return
    end

    -- Spilleren skrev ikke inn noe gyldig
    local title = input[1] and input[1]:gsub("%s+", "")
    if not title or #title == 0 then
        lib.notify({ description = 'Du må gi bestillingen et navn.', type = 'error' })
        return
    end

    tempOrders[job].description = input[1]
    openCart(job)
end)



function openItemSelector(job)
    local business = Config.Businesses[job]
    local order = tempOrders[job]

    -- Grupper varer etter kategori
    local categories = {}

    for _, m in ipairs(business.menus) do
        local category = m.category or "Ukategorisert"
        categories[category] = categories[category] or {}

        local itemInfo = exports.ox_inventory:Items(m.item)
        local label = itemInfo and itemInfo.label or m.item
        local imagePath = getItemImage(m.item, itemInfo)  -- Fetch image using updated function
        local description = ('kr%s - %s'):format(m.price, m.description or '')


        table.insert(categories[category], {
            title = label,
            description = description,
            image = imagePath,
            icon = 'fa-solid fa-plus',  -- Legg til ikon for valg
            onSelect = function()
                local input = lib.inputDialog('Velg antall', {
                    { type = 'number', label = 'Antall', placeholder = '1', min = 1, max = 100 }
                })
            
                if input and tonumber(input[1]) then
                    local amount = tonumber(input[1])
                    if amount < 1 then
                        lib.notify({ description = 'Ugyldig antall.', type = 'error' })
                        return
                    end
            
                    local copied = table.clone(m)
                    copied.amount = amount
                    copied.totalPrice = copied.price * amount
            
                    table.insert(order.items, copied)
            
                    lib.notify({
                        description = ('La til %sx %s for kr%s'):format(amount, copied.item, copied.totalPrice),
                        type = 'success'
                    })
            
                    openCart(job)
                else
                    lib.notify({ description = 'Du må skrive et gyldig tall.', type = 'error' })
                end
            end            
        })
    end

    -- Lag en hovedmeny med kategorier (Drikke, Varm mat, osv.)
    local categoryOptions = {}

    -- Tilbake-knapp for å gå tilbake til handlekurv
    table.insert(categoryOptions, {
        title = "Tilbake",
        icon = "fas fa-arrow-left",  -- Tilbake ikon
        onSelect = function()
            openCart(job)  -- Gå tilbake til handlekurven
        end
    })

    -- Kategorimenyer med tilbake-knapp inne i kategoriene
-- Kategorimenyer med tilbake-knapp og egendefinert vare
for cat, items in pairs(categories) do
    -- Legg til egendefinert vare i kategorien
    table.insert(items, {
        title = 'Opprett egendefinert vare',
        icon = 'fa-solid fa-pen',
        onSelect = function()
            local input = lib.inputDialog('Egendefinert vare', {
                { type = 'input', label = 'Varenavn', required = true },
                { type = 'number', label = 'Pris (kr)', min = 1, required = true },
                { type = 'number', label = 'Antall', min = 1, default = 1 }
            })

            if not input then return end

            table.insert(tempOrders[job].items, {
                item = input[1],
                price = tonumber(input[2]),
                amount = tonumber(input[3]) or 1,
                custom = true
            })

            openCart(job)
        end
    })

    -- Legg til tilbake-knapp i kategorien
    table.insert(items, {
        title = "Tilbake",
        icon = "fas fa-arrow-left",
        onSelect = function()
            openItemSelector(job)
        end
    })

    -- Legg kategorien inn i hovedmenyen
    table.insert(categoryOptions, {
        title = cat,
        icon = 'fas fa-cogs',
        onSelect = function()
            lib.registerContext({
                id = 'add_items_' .. job .. '_' .. cat,
                title = cat .. ' - ' .. Config.Businesses[job].label,
                options = items
            })
            lib.showContext('add_items_' .. job .. '_' .. cat)
        end
    })
end


    -- Registrer hovedmeny med kategorier og tilbake-knapp på toppen
    lib.registerContext({
        id = 'add_items_' .. job,
        title = 'Legg til varer - ' .. business.label,
        options = categoryOptions
    })

    lib.showContext('add_items_' .. job)
end


function openCart(job)
    local order = tempOrders[job]
    if not order then
        lib.notify({ description = 'Bestilling ikke funnet.', type = 'error' })
        return
    end

    local options = {}

    -- Gå gjennom handlekurv og vis antall og totalpris per vare
    for i, item in ipairs(order.items or {}) do
        local itemInfo = exports.ox_inventory:Items(item.item)
        local label = itemInfo and itemInfo.label or item.item
        local imagePath = getItemImage(item.item, itemInfo)

        local amount = item.amount or 1
        local total = item.price * amount
        local description = ('kr%s x %s = kr%s'):format(item.price, amount, total)        

        table.insert(options, {
            title = label,
            description = description,
            image = imagePath,
            icon = 'fa-solid fa-trash',
            onSelect = function()
                local method = lib.alertDialog({
                    header = 'Bekreft sletting',
                    content = 'Er du sikker på at du vil slette denne varen?',
                    cancel = true,
                    labels = {
                        confirm = 'Slett',
                        cancel = 'Avbryt'
                    }
                })

                if method then
                    table.remove(order.items, i)
                    openCart(job)
                    lib.notify({ description = 'Vare slettet.', type = 'success' })
                else
                    lib.notify({ description = 'Sletting avbrutt.', type = 'inform' })
                end
            end
        })
    end

    -- Legg til varer-knapp
    table.insert(options, {
        title = 'Legg til varer',
        icon = 'fa-solid fa-plus',
        onSelect = function()
            openItemSelector(job)
        end
    })

    -- Fakturer-knapp
    table.insert(options, {
        title = 'Fakturer kunde',
        icon = 'fa-solid fa-file-invoice',
        disabled = not order.items or #order.items == 0,
        onSelect = function()
            selectCustomerAndCharge(job, order)
        end
    })

    lib.registerContext({
        id = 'cart_' .. job,
        title = 'Handlekurv - ' .. (order.description or ''),
        options = options
    })

    lib.showContext('cart_' .. job)
end

function showPendingOrders(job)
    lib.callback('shift_betaling:server:getPendingOrders', false, function(data)
        if not data or #data == 0 then
            lib.notify({ description = 'Ingen uferdige bestillinger.', type = 'inform' })
            return
        end

        local options = {}
        for _, order in ipairs(data) do
            local items = json.decode(order.items or "[]")
            local itemsStr = ""
            for _, it in ipairs(items) do
                itemsStr = itemsStr .. string.format("%s - kr%s\n", it.item, it.price)
            end

            table.insert(options, {
                title = "Bestilling #" .. order.id,
                description = (order.description or "") .. "\n" .. itemsStr,
                onSelect = function()
                    selectCustomerAndCharge(job, {
                        id = order.id,
                        description = order.description,
                        items = items
                    })
                end
            })
        end

        lib.registerContext({
            id = 'pending_orders_' .. job,
            title = 'Uferdige bestillinger',
            options = options
        })
        lib.showContext('pending_orders_' .. job)
    end, job)
end

function selectCustomerAndCharge(job, orderData)
    local options = {}

    -- Hent spillere i nærheten
    if #cachedNearbyPlayers > 0 then
        for _, p in ipairs(cachedNearbyPlayers) do
            table.insert(options, {
                label = ('Spiller ID #%s'):format(p.id),
                value = p.id
            })
        end
    end

    -- Fakturer kunde dialog med prosentinput
    local selected = lib.inputDialog('Fakturer kunde', {{
        type = 'select',
        label = 'Velg en spiller i nærheten',
        options = options
    }, {
        type = 'input',
        label = 'Skriv inn prosent (f.eks. 10 for 10%)',
        placeholder = '0 for ingen prosent'
    }})

    if not selected or not selected[1] then
        lib.notify({ description = 'Ingen kunde valgt.', type = 'error' })
        return
    end

    -- Hent prosentverdien (eller sett til 0 hvis ingen input)
    local percentage = tonumber(selected[2]) or 0


local total = 0
for _, item in ipairs(orderData.items or {}) do
    local amount = tonumber(item.amount or 1)
    total += item.price * amount
end


    local adjustment = (percentage / 100) * total
    local adjustedTotal = total - adjustment  -- Rabatt (trekk prosent). Bruk + for avgift.

    -- Vis totalen etter prosentjustering
    lib.notify({
        description = ('Total etter %s%%: kr%s'):format(percentage, adjustedTotal),
        type = 'success'
    })

    -- Oppdater bestillingsdata med den justerte totalen og prosentverdien
    orderData.total = adjustedTotal
    orderData.percentage = percentage  -- Send prosentverdien til serveren

    -- Send oppdaterte bestillingsdata til serveren for å fakturere kunden
    TriggerServerEvent('shift_betaling:server:askCustomerPayment', selected[1], job, orderData)
    tempOrders[job] = nil
end

RegisterNetEvent('shift_betaling:client:choosePaymentMethod', function(employeeId, job, orderData)
    local method = lib.alertDialog({
        header = 'Betalingstype',
        content = 'Hvordan vil du betale for bestillingen?',
        centered = true,
        cancel = true,
        labels = {
            confirm = 'Kontant',
            cancel = 'Bank'
        }
    })

    if not method then
        lib.notify({ description = 'Betaling avbrutt.', type = 'error' })
        return
    end

    TriggerServerEvent('shift_betaling:server:chargeCustomer', employeeId, job, orderData, method == 'confirm' and 'cash' or 'bank')
end)

