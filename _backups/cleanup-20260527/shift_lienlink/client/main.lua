local Config = ShiftLienLink
local activeDelivery
local routeBlip
local appRegistered = false
local showingShopPrompt = false
local shopPoints = {}

local function isAllowedJob(jobName)
    if jobName == Config.LienLinkJob then return true end

    for _, company in ipairs(Config.Companies) do
        if company.job == jobName then
            return true
        end
    end

    return false
end

local function getJobName()
    local playerData = exports.qbx_core:GetPlayerData()
    return playerData and playerData.job and playerData.job.name or nil
end

local function hideShopPrompt()
    if not showingShopPrompt then return end

    lib.hideTextUI()
    showingShopPrompt = false
end

local function companyShopId(companyJob)
    return ('%s%s'):format(Config.ShopIdPrefix or 'shift_lienlink_company_', companyJob)
end

local function companyShop(company)
    local coords = company.shop and company.shop.coords or company.coords
    local target = company.shop and company.shop.target or nil

    return {
        type = companyShopId(company.job),
        coords = coords,
        label = company.shop and company.shop.label or ('%s varemottak'):format(company.name),
        distance = target and target.distance or company.shop and company.shop.distance or Config.ShopInteractDistance or 2.0
    }
end

local function removeShopPoints()
    hideShopPrompt()

    for i = 1, #shopPoints do
        shopPoints[i]:remove()
    end

    for i = #shopPoints, 1, -1 do
        shopPoints[i] = nil
    end
end

local function createCompanyShopPoint(company)
    local shop = companyShop(company)

    shopPoints[#shopPoints + 1] = lib.points.new({
        coords = shop.coords,
        distance = 12.0,
        nearby = function(point)
            DrawMarker(2, point.coords.x, point.coords.y, point.coords.z + 0.12, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.28, 0.28, 0.18, 45, 160, 210, 160, false, true, 2, nil, nil, false)

            if point.currentDistance <= shop.distance then
                if not showingShopPrompt then
                    lib.showTextUI(('[E] %s'):format(shop.label), {
                        icon = 'box-open'
                    })
                    showingShopPrompt = true
                end

                if IsControlJustReleased(0, 38) then
                    local prepared = lib.callback.await('shift_lienlink:prepareShop', false, company.job)

                    if not prepared or not prepared.ok then
                        lib.notify({
                            title = 'LienLink',
                            description = prepared and prepared.message or 'Kunne ikke apne lageret.',
                            type = 'error'
                        })
                        return
                    end

                    exports.ox_inventory:openInventory('shop', {
                        type = shop.type,
                        id = 1
                    })
                end
            else
                hideShopPrompt()
            end
        end,
        onExit = hideShopPrompt
    })
end

local function createLienLinkShopPoints()
    for _, company in ipairs(Config.Companies) do
        createCompanyShopPoint(company)
    end
end

local function refreshShopPoints(jobName)
    removeShopPoints()

    if (jobName or getJobName()) == Config.LienLinkJob then
        createLienLinkShopPoints()
    end
end

local function removeTabletApp()
    if not appRegistered then return end

    pcall(function()
        exports['lb-tablet']:RemoveCustomApp(Config.App.identifier)
    end)

    appRegistered = false
end

local function addTabletApp()
    if appRegistered or not isAllowedJob(getJobName()) then return end

    local app = {
        identifier = Config.App.identifier,
        name = Config.App.name,
        description = Config.App.description,
        icon = Config.App.icon,
        ui = 'ui/index.html',
        defaultApp = true,
        developer = 'SHIFT',
        size = 128
    }

    local success, errorMessage = pcall(function()
        exports['lb-tablet']:AddCustomApp(app)
    end)

    if not success then
        print(('[shift_lienlink] Could not register lb-tablet app: %s'):format(errorMessage))
        return
    end

    appRegistered = true
end

local function removeRouteBlip()
    if routeBlip and DoesBlipExist(routeBlip) then
        RemoveBlip(routeBlip)
    end

    routeBlip = nil
end

local function setDeliveryRoute(order)
    activeDelivery = order

    if not order or not order.coords then return end

    removeRouteBlip()

    local coords = order.coords
    SetNewWaypoint(coords.x, coords.y)

    routeBlip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(routeBlip, 478)
    SetBlipColour(routeBlip, 5)
    SetBlipScale(routeBlip, 0.9)
    SetBlipRoute(routeBlip, true)
    SetBlipRouteColour(routeBlip, 5)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString(('LienLink: %s'):format(order.companyName or 'Levering'))
    EndTextCommandSetBlipName(routeBlip)

    lib.notify({
        title = 'LienLink',
        description = 'GPS er satt til leveringspunktet.',
        type = 'success'
    })
end

CreateThread(function()
    while GetResourceState('lb-tablet') ~= 'started' do
        Wait(500)
    end

    Wait(1000)
    addTabletApp()
end)

AddEventHandler('onResourceStart', function(resource)
    if resource == 'lb-tablet' then
        Wait(1000)
        addTabletApp()
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        removeRouteBlip()
        removeTabletApp()
        removeShopPoints()
    end
end)

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    Wait(1000)
    addTabletApp()
    refreshShopPoints()
end)

RegisterNetEvent('QBCore:Client:OnJobUpdate', function(job)
    refreshShopPoints(job and job.name)

    if isAllowedJob(job and job.name) then
        addTabletApp()
    else
        removeTabletApp()
    end
end)

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    removeShopPoints()
    removeTabletApp()
end)

RegisterNUICallback('getBootstrap', function(_, cb)
    cb(lib.callback.await('shift_lienlink:getBootstrap', false))
end)

RegisterNUICallback('getDashboard', function(_, cb)
    cb(lib.callback.await('shift_lienlink:getDashboard', false))
end)

RegisterNUICallback('listOrders', function(data, cb)
    cb(lib.callback.await('shift_lienlink:listOrders', false, data))
end)

RegisterNUICallback('createOrder', function(data, cb)
    cb(lib.callback.await('shift_lienlink:createOrder', false, data))
end)

RegisterNUICallback('acceptOrder', function(data, cb)
    cb(lib.callback.await('shift_lienlink:acceptOrder', false, data and data.id))
end)

RegisterNUICallback('completeOrder', function(data, cb)
    cb(lib.callback.await('shift_lienlink:completeOrder', false, data and data.id))
end)

RegisterNUICallback('sendInvoice', function(data, cb)
    cb(lib.callback.await('shift_lienlink:sendInvoice', false, data and data.id))
end)

RegisterNUICallback('updatePrice', function(data, cb)
    cb(lib.callback.await('shift_lienlink:updatePrice', false, data))
end)

RegisterNUICallback('listEmployees', function(_, cb)
    cb(lib.callback.await('shift_lienlink:listEmployees', false))
end)

RegisterNUICallback('updateEmployeePermission', function(data, cb)
    cb(lib.callback.await('shift_lienlink:updateEmployeePermission', false, data))
end)

RegisterNUICallback('setWaypoint', function(order, cb)
    setDeliveryRoute(order)
    cb({ ok = true })
end)

RegisterNetEvent('shift_lienlink:client:openBox', function(_, slotData)
    local itemName = slotData and slotData.name

    if not itemName or not Config.BoxItems[itemName] then return end

    local box = Config.BoxItems[itemName]
    local ok = lib.progressCircle({
        duration = Config.BoxOpenTime,
        label = ('Apner %s'):format(box.label),
        position = 'bottom',
        canCancel = true,
        disable = {
            car = true,
            combat = true
        },
        anim = {
            dict = 'anim@heists@box_carry@',
            clip = 'idle',
            flag = 49
        },
        prop = {
            model = `prop_cs_cardbox_01`,
            pos = vec3(0.05, 0.02, -0.02),
            rot = vec3(0.0, 0.0, 0.0),
            bone = 28422
        }
    })

    if ok then
        TriggerServerEvent('shift_lienlink:openBox', itemName, slotData.slot)
    end
end)

CreateThread(function()
    while true do
        if activeDelivery and activeDelivery.coords then
            local coords = GetEntityCoords(PlayerPedId())
            local target = vector3(activeDelivery.coords.x, activeDelivery.coords.y, activeDelivery.coords.z)

            if #(coords - target) <= Config.ArrivalDistance then
                local result = lib.callback.await('shift_lienlink:completeOrder', false, activeDelivery.id)

                if result and result.ok then
                    lib.notify({
                        title = 'LienLink',
                        description = 'Leveringen er bekreftet.',
                        type = 'success'
                    })
                    removeRouteBlip()
                    activeDelivery = nil
                end
            end

            Wait(2500)
        else
            Wait(1500)
        end
    end
end)

CreateThread(function()
    Wait(1500)
    refreshShopPoints()
end)
