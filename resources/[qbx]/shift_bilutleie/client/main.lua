-- Bilutleie er en app i FruitOS (shift_fruitos). Tabletten plasseres med
-- /fruitos plasser: prop «Infotablett (Pillbox)», maskinoppsett «Bilutleie».
-- Serveren sjekker at spilleren faktisk står ved en slik tablett.

local APP = 'bilutleie'
local resourceName = GetCurrentResourceName()
local lastData = nil

local function register()
    if GetResourceState('shift_fruitos') ~= 'started' then return end
    exports.shift_fruitos:RegisterApp({
        id = APP,
        label = 'Bilutleie',
        icon = 'car',
        color = { '#f2d40f', '#b89c00' },
        -- ?v=… : ny adresse hver gang ressursen starter, så FiveM ikke viser en
        -- gammel, mellomlagret utgave av appen.
        url = ('nui://%s/html/index.html?v=%d'):format(resourceName, GetGameTimer()),
        -- Samme format som skjermen på utleietabletten (2:1).
        width = 1200, height = 600
    })
end
AddEventHandler('shift_fruitos:ready', register)
CreateThread(function() Wait(1000) register() end)

-- Tilskuere (de som står ved tabletten) får samme liste som den som bruker den.
AddEventHandler('shift_fruitos:mirrorJoin', function()
    if lastData and GetResourceState('shift_fruitos') == 'started' then
        exports.shift_fruitos:SendAppMessage(APP, { action = 'data', payload = lastData }, true)
    end
end)

AddEventHandler('shift_fruitos:appClosed', function(appId)
    if appId == APP then lastData = nil end
end)

-- Dataene hentes allerede når man setter seg ved tabletten (shift_fruitos:opened),
-- mens kameraet glir inn og appen lastes, så katalogen er klar med en gang.
local prefetch = nil   -- { at, data, done }

local function refresh()
    local data
    local p = prefetch
    prefetch = nil
    if p and GetGameTimer() - p.at < 5000 then
        while not p.done and GetGameTimer() - p.at < 5000 do Wait(0) end
        data = p.data
    end
    if not data or data.ok == false then data = lib.callback.await('shift_bilutleie:getData', false) end
    lastData = data
    if data then exports.shift_fruitos:SendAppMessage(APP, { action = 'data', payload = data }, true) end
    return data
end

AddEventHandler('shift_fruitos:opened', function(_, profile)
    -- Bare tabletter som har appen: FruitOS sier hvilket oppsett maskinen har.
    if type(profile) ~= 'string' or not (Config.TabletProfiles or { bilutleie = true })[profile] then return end
    local p = { at = GetGameTimer(), done = false }
    prefetch = p
    lib.callback('shift_bilutleie:getData', false, function(data)
        p.data, p.done = data, true
    end)
end)

-- Ventebildet på tablettene (html/idle.html, vises av FruitOS når ingen
-- bruker tabletten): bilene og prisene fra config.lua.
-- Bildene kommer fra serveren (Vehicle Studio), hentet én gang og husket.
local catalogImages = nil
local function imagesFor()
    if catalogImages then return catalogImages end
    local ok, result = pcall(lib.callback.await, 'shift_bilutleie:images', false)
    result = ok and type(result) == 'table' and result or {}
    -- Tom liste (f.eks. Vehicle Studio ikke startet ennå) prøves igjen neste gang.
    if next(result) then catalogImages = result end
    return result
end

local function idleData()
    local list = {}
    local images = imagesFor()
    for _, v in ipairs(Config.Vehicles) do
        local image = v.image or images[v.model] or (Config.FallbackImageUrl and Config.FallbackImageUrl:format(v.model:lower())) or nil
        list[#list + 1] = { label = v.label or v.model, price = v.price, image = image }
    end
    return {
        brand = Config.Brand, brandSub = Config.BrandSub, priceFormat = Config.PriceFormat,
        perDay = Config.Text and Config.Text.perDay or '/døgn', vehicles = list
    }
end

RegisterNUICallback('idleInfo', function(_, cb) CreateThread(function() cb(idleData()) end) end)

-- FruitOS har laget ventebildet: send dataene direkte inn i det. Sendes noen
-- ganger, siden siden kanskje ikke er ferdig lastet ved første forsøk.
AddEventHandler('shift_fruitos:idleCreated', function(_, url)
    if type(url) ~= 'string' or not url:find(resourceName, 1, true) then return end
    CreateThread(function()
        local data = idleData()
        for _, delay in ipairs({ 300, 1000, 2500, 5000 }) do
            Wait(delay)
            pcall(function() exports.shift_fruitos:SendIdleMessage({ action = 'data', payload = data }) end)
        end
    end)
end)

RegisterNUICallback('getData', function(_, cb)
    cb(refresh() or { ok = false, message = 'Fikk ikke kontakt med utleien.' })
end)

RegisterNUICallback('rent', function(body, cb)
    if type(body) ~= 'table' then cb({ ok = false }) return end
    local result = lib.callback.await('shift_bilutleie:rent', false, body.model, tonumber(body.days), body.payment)
    cb(result or { ok = false, message = 'Noe gikk galt.' })
end)

RegisterNUICallback('retrieve', function(body, cb)
    local result = lib.callback.await('shift_bilutleie:retrieve', false, type(body) == 'table' and body.id)
    cb(result or { ok = false, message = 'Noe gikk galt.' })
end)

RegisterNUICallback('locate', function(body, cb)
    local coords = lib.callback.await('shift_bilutleie:locate', false, type(body) == 'table' and body.id)
    if coords then
        SetNewWaypoint(coords.x, coords.y)
        cb({ ok = true, message = 'Leiebilen er merket på kartet.' })
    else
        cb({ ok = false, message = 'Fant ikke bilen. Trykk «Hent bilen».' })
    end
end)

-- ---------------------------------------------------------------------------
-- Blips for utleiekontorene (Config.Blips)
-- ---------------------------------------------------------------------------
local blips = {}
CreateThread(function()
    for _, b in ipairs(Config.Blips or {}) do
        local blip = AddBlipForCoord(b.coords.x, b.coords.y, b.coords.z)
        SetBlipSprite(blip, b.sprite or 225)
        SetBlipColour(blip, b.color or 5)
        SetBlipScale(blip, b.scale or 0.8)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentSubstringPlayerName(b.label or 'Bilutleie')
        EndTextCommandSetBlipName(blip)
        blips[#blips + 1] = blip
    end
end)

-- ---------------------------------------------------------------------------
-- Bilen er satt ut: GPS til plassen og fullt drivstoff.
-- ---------------------------------------------------------------------------
RegisterNetEvent('shift_bilutleie:spawned', function(netId, coords)
    SetNewWaypoint(coords.x, coords.y)
    CreateThread(function()
        local deadline = GetGameTimer() + 10000
        while not NetworkDoesEntityExistWithNetworkId(netId) and GetGameTimer() < deadline do Wait(100) end
        local veh = NetworkDoesEntityExistWithNetworkId(netId) and NetToVeh(netId) or 0
        if veh ~= 0 and GetResourceState('cdn-fuel') == 'started' then
            pcall(function() exports['cdn-fuel']:SetFuel(veh, 100.0) end)
        end
    end)
end)

-- ---------------------------------------------------------------------------
-- Garasje (shift_garages): leiebilen kan parkeres i garasjen. Når den hentes
-- ut igjen, merkes den som leiebil på nytt.
-- ---------------------------------------------------------------------------
-- «LI 12345» (Config.PlatePrefix + mellomrom + tall), og gamle «LEIE1234».
local function isRentalPlate(plate)
    plate = tostring(plate or ''):gsub('^%s+', ''):gsub('%s+$', ''):upper()
    local prefix = (Config.PlatePrefix or 'LI'):upper()
    if plate:sub(1, #prefix + 1) == prefix .. ' ' and plate:sub(#prefix + 2):match('^%d+$') then return true end
    return plate:match('^LEIE%d+$') ~= nil
end
exports('IsRentalPlate', isRentalPlate)

RegisterNetEvent('jg-advancedgarages:client:TakeOutVehicle:config', function(vehicle)
    if not vehicle or vehicle == 0 or not DoesEntityExist(vehicle) then return end
    if not isRentalPlate(GetVehicleNumberPlateText(vehicle)) then return end
    TriggerServerEvent('shift_bilutleie:tag', VehToNet(vehicle))
end)

-- ---------------------------------------------------------------------------
-- «Lever leiebil» i radialmenyen når man står ved egen leiebil, hvor som helst.
-- ---------------------------------------------------------------------------
-- citizenid caches: canInteract under kjøres hver frame mens man sikter på en
-- bil, og et export-kall til qbx_core der hver gang koster unødvendig.
local citizenId = nil
local function myCitizenId()
    if not citizenId then
        local data = exports.qbx_core:GetPlayerData()
        citizenId = data and data.citizenid
    end
    return citizenId
end
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    citizenId = nil
    TriggerServerEvent('shift_bilutleie:requestActive')
end)
RegisterNetEvent('QBCore:Client:OnPlayerUnload', function() citizenId = nil end)
RegisterNetEvent('qbx_core:client:playerLoggedOut', function() citizenId = nil end)

local function kroner(n)
    local s = tostring(math.floor(tonumber(n) or 0))
    local out = s:reverse():gsub('(%d%d%d)', '%1 '):reverse():gsub('^ ', '')
    return (Config.PriceFormat or '%s kr'):format(out)
end

local function duration(seconds)
    seconds = math.max(0, math.floor(seconds))
    local d, h, m = seconds // 86400, seconds % 86400 // 3600, seconds % 3600 // 60
    if d > 0 then return ('%d d %d t'):format(d, h) end
    if h > 0 then return ('%d t %d min'):format(h, m) end
    return ('%d min'):format(m)
end

-- Egen seksjon i radialmenyen (ox_lib, shift_radialmenu) mens man har en
-- leiebil ute: «Escalera» med Lever bil / Finn bil / Leietid. Serveren sender
-- listen over leiebilene med shift_bilutleie:active, så det går ingen løkke
-- i bakgrunnen.
local RADIAL_ID = 'shift_bilutleie'
local RADIAL_MENU = 'shift_bilutleie_menu'
local RETURN_RANGE = 4.0
local myRentals = {}

local function notify(kind, text) lib.notify({ type = kind, description = text }) end

-- Nærmeste av egne leiebiler (til fots), ellers nil.
local function nearbyRental()
    if cache.vehicle then return nil end
    local veh = lib.getClosestVehicle(GetEntityCoords(cache.ped), RETURN_RANGE, false)
    if not veh then return nil end
    local state = Entity(veh).state.bilutleie
    if state and state.citizenid == myCitizenId() then return veh end
    return nil
end

local function returnVehicle()
    local vehicle = nearbyRental()
    if not vehicle then
        return notify('error', cache.vehicle and 'Gå ut av bilen for å levere den.' or 'Stå inntil leiebilen for å levere den.')
    end
    local ok = lib.alertDialog({
        header = 'Lever leiebilen?',
        content = 'Bilen hentes her, og depositumet settes inn på kontoen din (minus eventuelle skader).',
        centered = true,
        cancel = true,
        labels = { confirm = 'Lever', cancel = 'Avbryt' }
    })
    if ok ~= 'confirm' then return end
    local result = lib.callback.await('shift_bilutleie:return', false, VehToNet(vehicle))
    if result and result.message then notify(result.ok and 'success' or 'error', result.message) end
end

local function locateRental(rental)
    local coords = lib.callback.await('shift_bilutleie:locate', false, rental.id)
    if coords then
        SetNewWaypoint(coords.x, coords.y)
        notify('success', ('%s er merket på kartet.'):format(rental.label or 'Leiebilen'))
    else
        notify('error', 'Fant ikke bilen. Står den i garasjen, hent den der eller på utleietabletten.')
    end
end

local function showTime(rental)
    local info = lib.callback.await('shift_bilutleie:info', false, rental.id)
    if not info then return notify('error', 'Fant ikke leieavtalen.') end
    notify('inform', ('%s (%s): %s igjen av leietiden. Depositum: %s.'):format(
        info.label, info.plate, duration(info.expiresIn), kroner(info.deposit)))
end

local function buildRadial()
    if #myRentals == 0 then
        lib.removeRadialItem(RADIAL_ID)
        return
    end
    local items = {
        { id = 'shift_bilutleie_return', label = 'Lever bil', icon = 'key', onSelect = function() returnVehicle() end }
    }
    local many = #myRentals > 1
    for _, rental in ipairs(myRentals) do
        local suffix = many and (' ' .. rental.plate) or ''
        items[#items + 1] = { id = 'shift_bilutleie_locate_' .. rental.id, label = 'Finn bil' .. suffix, icon = 'location-dot', onSelect = function() locateRental(rental) end }
        items[#items + 1] = { id = 'shift_bilutleie_time_' .. rental.id, label = 'Leietid' .. suffix, icon = 'clock', onSelect = function() showTime(rental) end }
    end
    lib.registerRadial({ id = RADIAL_MENU, items = items })
    lib.addRadialItem({ id = RADIAL_ID, label = Config.Brand or 'Bilutleie', icon = 'car-side', menu = RADIAL_MENU })
end

-- shift_radialmenu tømmer hele menyen ved gjenoppliving og omstart; seksjonen
-- legges inn igjen etterpå.
local function rebuildSoon()
    SetTimeout(750, function() if #myRentals > 0 then buildRadial() end end)
end
RegisterNetEvent('radialmenu:client:deadradial', function(isDead) if not isDead then rebuildSoon() end end)
AddEventHandler('onClientResourceStart', function(res) if res == 'shift_radialmenu' then rebuildSoon() end end)

RegisterNetEvent('shift_bilutleie:active', function(list)
    myRentals = type(list) == 'table' and list or {}
    buildRadial()
end)

-- Ved (re)start av ressursen: spør om spilleren har en leiebil ute.
CreateThread(function()
    Wait(2000)
    TriggerServerEvent('shift_bilutleie:requestActive')
end)

-- ---------------------------------------------------------------------------
-- Velkomstboks første gang man setter seg bak rattet i leiebilen.
-- ---------------------------------------------------------------------------
local seen = {}
do
    local ok, list = pcall(json.decode, GetResourceKvpString('welcome_seen') or '[]')
    for _, id in ipairs(ok and type(list) == 'table' and list or {}) do seen[id] = true end
end

local function markSeen(id)
    seen[id] = true
    local list = {}
    for k in pairs(seen) do list[#list + 1] = k end
    table.sort(list)
    while #list > 30 do table.remove(list, 1) end
    SetResourceKvp('welcome_seen', json.encode(list))
end

local function showWelcome(veh)
    local w = Config.Welcome
    if not w or w.enabled == false then return end
    local state = Entity(veh).state.bilutleie
    if not state or state.citizenid ~= myCitizenId() or seen[state.id] then return end
    local info = lib.callback.await('shift_bilutleie:info', false, state.id)
    if not info then return end
    markSeen(state.id)
    SendNUIMessage({
        action = 'welcome',
        data = {
            brand = Config.Brand, brandSub = Config.BrandSub,
            title = w.title, intro = w.intro, points = w.points, footer = w.footer,
            seconds = w.seconds,
            hint = 'Vises bare første gang',
            vars = {
                label = info.label, plate = info.plate,
                deposit = kroner(info.deposit),
                time = duration(info.expiresIn)
            }
        }
    })
end

lib.onCache('seat', function(seat)
    if seat ~= -1 then return end
    -- cache.vehicle kan oppdateres rett etter seat.
    SetTimeout(250, function()
        local veh = cache.vehicle
        if veh and GetPedInVehicleSeat(veh, -1) == cache.ped then CreateThread(function() showWelcome(veh) end) end
    end)
end)

AddEventHandler('onResourceStop', function(res)
    if res == resourceName then
        for _, blip in ipairs(blips) do RemoveBlip(blip) end
    end
    if res == resourceName then
        pcall(function() lib.removeRadialItem(RADIAL_ID) end)
    end
end)

-- ---------------------------------------------------------------------------
-- /utleieplass vis: markører over parkeringsplassene i 30 sekunder.
-- ---------------------------------------------------------------------------
local showing = 0
RegisterNetEvent('shift_bilutleie:showSpots', function(list)
    showing = showing + 1
    local serial = showing
    local untilTime = GetGameTimer() + 30000
    CreateThread(function()
        while serial == showing and GetGameTimer() < untilTime do
            for i, spot in ipairs(list or {}) do
                -- Ring på bakken og et bil-ikon som peker samme vei som bilen skal stå.
                DrawMarker(1, spot.x, spot.y, spot.z - 0.9, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 2.6, 2.6, 0.3, 240, 220, 30, 90, false, false, 2, false, nil, nil, false)
                DrawMarker(36, spot.x, spot.y, spot.z + 0.4, 0.0, 0.0, 0.0, 0.0, 0.0, spot.h, 1.2, 1.2, 1.2, 240, 220, 30, 220, false, false, 2, false, nil, nil, false)
                qbx.drawText3d({ text = ('Plass %d'):format(i), coords = vec3(spot.x, spot.y, spot.z + 1.2) })
            end
            Wait(0)
        end
    end)
end)

TriggerEvent('chat:addSuggestion', '/utleieplass', 'Bilutleie: lagre parkeringsplass der du står (sitt i en bil for riktig retning)', {
    { name = 'valg', help = 'tom = lagre plass · vis = vis plassene · fjern = fjern nærmeste plass' }
})
