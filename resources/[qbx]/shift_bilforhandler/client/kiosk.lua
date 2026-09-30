-- Katalogskjermene: DUI på skjermteksturen til propene i butikkene. Katalogen er
-- bare til å se på. «Se katalog» (ox_target) setter kameraet foran skjermen, og
-- man blar med piltastene / WASD / musehjulet.

local resourceName = GetCurrentResourceName()
local kiosks = {}          -- fra serveren
local screens = {}         -- [propModel] = { dui, txdName, prop, dealer }
local zones = {}
local browsing = nil

local function propFor(kiosk)
    if Config.KioskProps[kiosk.model] then return kiosk.model, Config.KioskProps[kiosk.model] end
    local cfg = Config.Dealerships[kiosk.dealer]
    local model = cfg and cfg.kiosks and cfg.kiosks[1]
    return model, model and Config.KioskProps[model]
end

local function duiUrl(prop, extra)
    local uv = prop.uv or { 0, 0, 1, 1 }
    return ('nui://%s/html/kiosk/index.html?w=%d&h=%d&uv=%s,%s,%s,%s%s'):format(resourceName, prop.width, prop.height, uv[1], uv[2], uv[3], uv[4], extra or '')
end

local function send(screen, message)
    if screen and screen.dui then SendDuiMessage(screen.dui, json.encode(message)) end
end

-- Ytelse fra GTA sin håndteringsdata (0–10), regnet ut én gang per modell.
local statsCache = {}
local function stats(model)
    if statsCache[model] then return statsCache[model] end
    local hash = joaat(model)
    if not IsModelInCdimage(hash) then return nil end
    local function clamp(v) return math.max(0.5, math.min(10.0, math.floor(v * 10 + 0.5) / 10)) end
    local s = {
        speed = clamp(GetVehicleModelEstimatedMaxSpeed(hash) * 3.6 / 25.0),   -- ~250 km/t = 10
        accel = clamp(GetVehicleModelAcceleration(hash) / 0.045),
        brake = clamp(GetVehicleModelMaxBraking(hash) / 0.13),
        grip = clamp(GetVehicleModelMaxTraction(hash) / 0.32),
    }
    statsCache[model] = s
    return s
end

local function loadCatalogue(screen)
    CreateThread(function()
        local data = lib.callback.await('shift_bilforhandler:kioskCatalogue', false, screen.dealer)
        if not data or not screens[screen.model] then return end
        for _, v in ipairs(data.vehicles) do v.stats = stats(v.model) end
        data.idleSeconds = Config.Kiosk.idleSeconds
        data.imageUrl = Config.ImageUrl
        screen.catalogue = data
        -- DUI-en trenger litt tid på å laste; meldingen er trygg å sende flere ganger.
        for _, wait in ipairs({ 600, 1500, 3000 }) do
            Wait(wait)
            send(screens[screen.model], { action = 'catalogue', payload = data })
        end
    end)
end

local function createScreen(model, prop, dealer, extra)
    local name = 'shift_bf_' .. model
    local dui = CreateDui(duiUrl(prop, extra), prop.width, prop.height)
    local txd = CreateRuntimeTxd(name)
    CreateRuntimeTextureFromDuiHandle(txd, 'dui', GetDuiHandle(dui))
    AddReplaceTexture(prop.txd, prop.txn, name, 'dui')
    local screen = { model = model, dui = dui, prop = prop, dealer = dealer }
    screens[model] = screen
    return screen
end

local function destroyScreen(model)
    local screen = screens[model]
    if not screen then return end
    RemoveReplaceTexture(screen.prop.txd, screen.prop.txn)
    DestroyDui(screen.dui)
    screens[model] = nil
end

-- Lager/fjerner DUI etter avstand til skjermene.
CreateThread(function()
    while true do
        local pos = GetEntityCoords(cache.ped)
        local wanted = {}
        for _, k in ipairs(kiosks) do
            local model, prop = propFor(k)
            if prop then
                local d = #(pos - k.coords)
                if d < Config.Kiosk.loadDistance or (screens[model] and d < Config.Kiosk.loadDistance + 10.0) then
                    wanted[model] = wanted[model] or { prop = prop, dealer = k.dealer }
                end
            end
        end
        for model, w in pairs(wanted) do
            if not screens[model] then loadCatalogue(createScreen(model, w.prop, w.dealer)) end
        end
        for model, screen in pairs(screens) do
            if not wanted[model] and not screen.test and browsing == nil then destroyScreen(model) end
        end
        Wait(1500)
    end
end)

-- ---------------------------------------------------------------------------
-- Bla i katalogen
-- ---------------------------------------------------------------------------
local CONTROLS = {
    prev = { 34, 174 }, next = { 35, 175 }, up = { 32, 172 }, down = { 33, 173 },
    exit = { 177, 194, 200, 202 },
}
local function pressed(list)
    for _, c in ipairs(list) do if IsDisabledControlJustPressed(0, c) then return true end end
    return false
end

local function stopBrowsing()
    if not browsing then return end
    local b = browsing
    browsing = nil
    send(screens[b.model], { action = 'browse', on = false })
    RenderScriptCams(false, true, 500, true, true)
    DestroyCam(b.cam, false)
    FreezeEntityPosition(cache.ped, false)
end

local function startBrowsing(kiosk)
    if browsing then return end
    local model = propFor(kiosk)
    local screen = screens[model]
    if not screen then return end
    local n = kiosk.normal
    local camPos = kiosk.coords + n * Config.Kiosk.cameraDistance
    local cam = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', camPos.x, camPos.y, camPos.z, 0.0, 0.0, 0.0, 50.0, false, 0)
    PointCamAtCoord(cam, kiosk.coords.x, kiosk.coords.y, kiosk.coords.z)
    SetCamActive(cam, true)
    RenderScriptCams(true, true, 650, true, true)
    FreezeEntityPosition(cache.ped, true)
    browsing = { model = model, cam = cam }
    send(screen, { action = 'browse', on = true })
    CreateThread(function()
        while browsing do
            DisableAllControlActions(0)
            EnableControlAction(0, 245, true) -- chat
            EnableControlAction(0, 249, true) -- push to talk
            HideHudAndRadarThisFrame()
            if pressed(CONTROLS.exit) then stopBrowsing() break end
            if pressed(CONTROLS.prev) or IsDisabledControlJustPressed(0, 241) then send(screen, { action = 'nav', dir = 'prev' }) end
            if pressed(CONTROLS.next) or IsDisabledControlJustPressed(0, 242) then send(screen, { action = 'nav', dir = 'next' }) end
            if pressed(CONTROLS.up) then send(screen, { action = 'nav', dir = 'up' }) end
            if pressed(CONTROLS.down) then send(screen, { action = 'nav', dir = 'down' }) end
            if #(GetEntityCoords(cache.ped) - kiosk.coords) > 4.0 then stopBrowsing() break end
            Wait(0)
        end
    end)
end

local function buildZones()
    for _, id in ipairs(zones) do exports.ox_target:removeZone(id) end
    zones = {}
    for _, k in ipairs(kiosks) do
        zones[#zones + 1] = exports.ox_target:addSphereZone({
            coords = k.coords,
            radius = 0.45,
            debug = Config.Debug,
            options = {
                {
                    name = 'shift_bilforhandler_kiosk',
                    icon = 'fa-solid fa-book-open',
                    label = 'Se katalog',
                    distance = Config.Kiosk.useDistance,
                    onSelect = function() startBrowsing(k) end,
                },
            },
        })
    end
end

RegisterNetEvent('shift_bilforhandler:kiosks', function(list)
    kiosks = list or {}
    buildZones()
end)

CreateThread(function()
    Wait(3000)
    kiosks = lib.callback.await('shift_bilforhandler:getKiosks', false) or {}
    buildZones()
end)

-- Lageret endrer seg: hent katalogen på nytt for skjermene som vises.
RegisterNetEvent('shift_bilforhandler:changed', function()
    for _, screen in pairs(screens) do if not screen.test then loadCatalogue(screen) end end
end)

-- ---------------------------------------------------------------------------
-- Admin: test en skjermtekstur (rutenett med tall, så man ser utsnittet)
-- ---------------------------------------------------------------------------
function KioskTestTexture(txd, txn, width, height, seconds)
    local key = 'test_' .. txd .. '_' .. txn
    if screens[key] then destroyScreen(key) end
    local screen = createScreen(key, { txd = txd, txn = txn, width = width or 1024, height = height or 1024, uv = { 0, 0, 1, 1 } }, nil, '&diag=1')
    screen.test = true
    SetTimeout((seconds or 90) * 1000, function() if screens[key] == screen then destroyScreen(key) end end)
end

function KioskList() return kiosks end

AddEventHandler('onResourceStop', function(res)
    if res ~= resourceName then return end
    stopBrowsing()
    for model in pairs(screens) do destroyScreen(model) end
    for _, id in ipairs(zones) do exports.ox_target:removeZone(id) end
end)
