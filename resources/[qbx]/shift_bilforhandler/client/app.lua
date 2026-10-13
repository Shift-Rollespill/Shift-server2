-- FruitOS-appen «Bilforhandler». Samme app for PDM og Route 68; merket (farger og
-- logo) følger jobben til den som bruker den. Alt som skjer sjekkes på serveren.
local resourceName = GetCurrentResourceName()
local appOpen = false

local BRANDS = {
    pdm = { label = 'PDM', color = { '#4d8bff', '#1f4fd8' }, icon = 'logo_pdm.png' },
    r68 = { label = 'Route 68', color = { '#d8452f', '#7a1d12' }, icon = 'logo_r68.png' },
}

local function myDealer()
    local job = QBX and QBX.PlayerData and QBX.PlayerData.job
    if not job then
        local data = exports.qbx_core:GetPlayerData()
        job = data and data.job
    end
    return job and Config.Dealerships[job.name] and job.name or nil
end

local function registerApp()
    if GetResourceState('shift_fruitos') ~= 'started' then return end
    local dealer = myDealer()
    local brand = BRANDS[dealer and Config.Dealerships[dealer].brand or 'pdm']
    exports.shift_fruitos:RegisterApp({
        id = Config.AppId,
        label = brand.label,
        icon = ('nui://%s/html/img/%s'):format(resourceName, brand.icon),
        color = brand.color,
        url = ('nui://%s/html/app/index.html'):format(resourceName),
        width = 1100, height = 630,
        designWidth = 1100, designHeight = 630,
    })
end
AddEventHandler('shift_fruitos:ready', registerApp)
RegisterNetEvent('QBCore:Client:OnJobUpdate', function() Wait(200) registerApp() end)
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function() Wait(1000) registerApp() end)
CreateThread(function() Wait(1500) registerApp() end)

AddEventHandler('shift_fruitos:appOpened', function(appId) if appId == Config.AppId then appOpen = true end end)
AddEventHandler('shift_fruitos:appClosed', function(appId) if appId == Config.AppId then appOpen = false end end)
AddEventHandler('shift_fruitos:closed', function() appOpen = false end)

--- Sender en melding til appen hvis den er åpen.
function AppMessage(message)
    if appOpen and GetResourceState('shift_fruitos') == 'started' then
        exports.shift_fruitos:SendAppMessage(Config.AppId, message)
    end
end

-- Noe har endret seg (salg, lager, import): appen henter ny tilstand.
RegisterNetEvent('shift_bilforhandler:changed', function() AppMessage({ action = 'refresh' }) end)

-- ---------------------------------------------------------------------------
-- NUI-kall fra appen -> serveren
-- ---------------------------------------------------------------------------
local function passthrough(name, callback, argsFn)
    RegisterNUICallback(name, function(data, cb)
        local args = argsFn and { argsFn(data or {}) } or {}
        cb(lib.callback.await('shift_bilforhandler:' .. callback, false, table.unpack(args)) or { ok = false })
    end)
end

passthrough('getState', 'getState')
passthrough('getOverview', 'getOverview', function(d) return d.range end)
passthrough('nearby', 'nearby')
passthrough('order', 'order', function(d) return d.cart end)
passthrough('cancelOrder', 'cancelOrder')
passthrough('sell', 'sell', function(d) return d.key, d.target end)
passthrough('testDrive', 'testDrive', function(d) return d.model, d.target end)
passthrough('scanTradeIn', 'scanTradeIn')
passthrough('offerTradeIn', 'offerTradeIn', function(d) return d.plate end)
passthrough('setShowroom', 'setShowroom', function(d) return d.slot, d.model, d.color end)

RegisterNUICallback('setWaypoint', function(data, cb)
    cb('ok')
    local dealer = myDealer()
    local cfg = dealer and Config.Dealerships[dealer]
    if not cfg then return end
    local pos = ImportTruckPos and ImportTruckPos()
    local target = data.to == 'trailer' and cfg.import.trailer or data.to == 'park' and cfg.import.park
        or data.to == 'truck' and pos or nil
    if target then
        SetNewWaypoint(target.x, target.y)
        lib.notify({ type = 'inform', title = cfg.short, description = 'GPS er satt.' })
    end
end)

-- Avstand til neste mål i importoppdraget (fra lastebilen, ellers fra spilleren).
RegisterNUICallback('distance', function(_, cb)
    local view = ImportView and ImportView()
    local dealer = myDealer()
    local cfg = dealer and Config.Dealerships[dealer]
    if not view or not cfg then return cb({}) end
    local truck = view.truck and NetworkDoesNetworkIdExist(view.truck) and NetToVeh(view.truck) or 0
    local pos = ImportTruckPos and ImportTruckPos()
    local from = truck ~= 0 and GetEntityCoords(truck) or pos and vec3(pos.x, pos.y, pos.z) or GetEntityCoords(cache.ped)
    local to
    if view.stage == 'truck' then
        from, to = GetEntityCoords(cache.ped), truck ~= 0 and GetEntityCoords(truck) or cfg.import.truckSpawn.xyz
    elseif view.stage == 'pickup' then
        to = cfg.import.trailer.xyz
    else
        to = cfg.import.park.xyz
    end
    cb({ meters = #(from - to) })
end)

-- Noen kom bort til maskinen: send tilstanden til tilskuerne.
AddEventHandler('shift_fruitos:mirrorJoin', function()
    if not appOpen then return end
    CreateThread(function()
        local state = lib.callback.await('shift_bilforhandler:getState', false)
        if state and state.ok then exports.shift_fruitos:SendAppMessage(Config.AppId, { action = 'state', payload = state }, true) end
    end)
end)

RegisterNUICallback('imageMissing', function(data, cb)
    cb('ok')
    if data and type(data.model) == 'string' then TriggerServerEvent('shift_bilforhandler:imageMissing', data.model) end
end)

-- ---------------------------------------------------------------------------
-- Bilder av tilleggsbiler (uz_AutoShot)
-- ---------------------------------------------------------------------------
local capturing = false
RegisterNetEvent('shift_bilforhandler:capturePhotos', function(models)
    if type(models) ~= 'table' or #models == 0 then return end
    local ok, started = pcall(function() return exports.uz_AutoShot:captureVehicleModels(models) end)
    if ok and started then
        capturing = true
        lib.notify({ type = 'inform', title = 'Bilforhandler', description = ('Fotograferer %d biler. Ikke rør noe til studioet lukkes.'):format(#models), duration = 8000 })
    else
        lib.notify({ type = 'error', title = 'Bilforhandler', description = 'Fotostudioet er opptatt eller kunne ikke starte.' })
    end
end)

AddEventHandler('uz_autoshot:client:vehicleBatchDone', function(cancelled, count)
    if not capturing then return end
    capturing = false
    lib.notify({ type = cancelled and 'error' or 'success', title = 'Bilforhandler', description = cancelled and 'Fotograferingen ble avbrutt.' or ('Ferdig: %d bilbilder lagret.'):format(count or 0) })
end)
