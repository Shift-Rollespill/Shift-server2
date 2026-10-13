-- Katalogskjermene: DUI på skjermteksturen til katalogpropene (egne props i
-- shift_props, én per forhandler). Propene settes ut lokalt der en annen prop er
-- skjult (skjulingen gjøres av FruitOS for alle spillere).
-- «Se katalog» (ox_target) zoomer inn til skjermen fyller bildet, og den brukes som
-- en tablet: musa peker (pekeren tegnes i DUI-en), venstreklikk trykker, hjulet
-- scroller. Piltastene / WASD virker også. Backspace / høyreklikk går ut.

local resourceName = GetCurrentResourceName()
local kiosks = {}          -- fra serveren
local screens = {}         -- [propKey] = { dui, prop, dealer }
local objects = {}         -- [kioskId] = entity (katalogpropen)
local browsing = nil

local function propFor(kiosk)
    return kiosk.model, Config.KioskProps[kiosk.model]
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
        if not data or screens[screen.key] ~= screen then return end
        for _, v in ipairs(data.vehicles) do v.stats = stats(v.model) end
        data.idleSeconds = Config.Kiosk.idleSeconds
        -- DUI-en trenger litt tid på å laste; meldingen er trygg å sende flere ganger.
        for _, wait in ipairs({ 600, 1500, 3000 }) do
            Wait(wait)
            if screens[screen.key] ~= screen then return end
            send(screen, { action = 'catalogue', payload = data })
        end
    end)
end

local function createScreen(key, prop, dealer, extra)
    local name = 'shift_bf_' .. key
    local dui = CreateDui(duiUrl(prop, extra), prop.width, prop.height)
    local txd = CreateRuntimeTxd(name)
    CreateRuntimeTextureFromDuiHandle(txd, 'dui', GetDuiHandle(dui))
    RequestStreamedTextureDict(prop.txd, false)
    AddReplaceTexture(prop.txd, prop.txn, name, 'dui')
    local screen = { key = key, dui = dui, prop = prop, dealer = dealer }
    screens[key] = screen
    -- Egne props: ordboken er ikke nødvendigvis lastet før propen strømmes inn.
    CreateThread(function()
        local deadline = GetGameTimer() + 5000
        while screens[key] == screen and not HasStreamedTextureDictLoaded(prop.txd) and GetGameTimer() < deadline do Wait(100) end
        if screens[key] == screen then AddReplaceTexture(prop.txd, prop.txn, name, 'dui') end
    end)
    return screen
end

local function destroyScreen(key)
    local screen = screens[key]
    if not screen then return end
    screens[key] = nil
    RemoveReplaceTexture(screen.prop.txd, screen.prop.txn)
    DestroyDui(screen.dui)
end

-- ---------------------------------------------------------------------------
-- Erstatningspropene (lokale objekter)
-- ---------------------------------------------------------------------------
--- Setter propen slik at midten av bunnen står på base (som FruitOS gjør).
local function placeOnBase(entity, model, base, heading)
    local min, max = GetModelDimensions(model)
    SetEntityHeading(entity, heading)
    SetEntityCoordsNoOffset(entity, base.x, base.y, base.z, false, false, false)
    local p = GetOffsetFromEntityInWorldCoords(entity, -(min.x + max.x) / 2, -(min.y + max.y) / 2, -min.z)
    SetEntityCoordsNoOffset(entity, p.x, p.y, p.z, false, false, false)
end
KioskPlaceOnBase = placeOnBase

local function spawnObject(k, prop)
    local model = joaat(prop.model)
    if not IsModelInCdimage(model) or not lib.requestModel(model, 10000) then return end
    if objects[k.id] then return end
    local entity = CreateObjectNoOffset(model, k.base.x, k.base.y, k.base.z, false, false, false)
    placeOnBase(entity, model, k.base, k.heading or 0.0)
    FreezeEntityPosition(entity, true)
    SetModelAsNoLongerNeeded(model)
    objects[k.id] = entity
    exports.ox_target:addLocalEntity(entity, {
        {
            name = 'shift_bilforhandler_kiosk',
            icon = 'fa-solid fa-tablet-screen-button',
            label = 'Se katalog',
            distance = Config.Kiosk.useDistance,
            onSelect = function() StartKioskBrowsing(k.id) end,
        },
    })
end

local function removeObject(id)
    local e = objects[id]
    if e and DoesEntityExist(e) then
        exports.ox_target:removeLocalEntity(e, 'shift_bilforhandler_kiosk')
        DeleteEntity(e)
    end
    objects[id] = nil
end

-- Lager/fjerner DUI og erstatningsprops etter avstand.
CreateThread(function()
    while true do
        local pos = GetEntityCoords(cache.ped)
        local wanted, keep = {}, {}
        for _, k in ipairs(kiosks) do
            local key, prop = propFor(k)
            if prop then
                local d = #(pos - k.coords)
                if k.base then
                    if d < Config.Kiosk.spawnDistance then keep[k.id] = true if not objects[k.id] then spawnObject(k, prop) end end
                end
                if d < Config.Kiosk.loadDistance or (screens[key] and d < Config.Kiosk.loadDistance + 10.0) then
                    wanted[key] = wanted[key] or { prop = prop, dealer = k.dealer }
                end
            end
        end
        for id in pairs(objects) do if not keep[id] then removeObject(id) end end
        for key, w in pairs(wanted) do
            if not screens[key] then loadCatalogue(createScreen(key, w.prop, w.dealer)) end
        end
        for key, screen in pairs(screens) do
            if not wanted[key] and not screen.test and not (browsing and browsing.key == key) then destroyScreen(key) end
        end
        Wait(1500)
    end
end)

-- ---------------------------------------------------------------------------
-- Bla i katalogen (som en tablet)
-- ---------------------------------------------------------------------------
local CONTROLS = {
    prev = { 34, 174 }, next = { 35, 175 }, up = { 32, 172 }, down = { 33, 173 },
    exit = { 177, 194, 200, 202 },
}
local function pressed(list)
    for _, c in ipairs(list) do if IsDisabledControlJustPressed(0, c) then return true end end
    return false
end

--- Midtpunktet og retningen skjermflaten vender (modellen vender mot −Y og heller bakover).
local function screenFrame(entity, s)
    local center = GetOffsetFromEntityInWorldCoords(entity, s.center.x, s.center.y, s.center.z)
    local n = GetOffsetFromEntityInWorldCoords(entity, 0.0, -1.0, 0.0) - GetEntityCoords(entity)
    local t = math.rad(s.tilt or 0.0)
    n = n * math.cos(t) + vec3(0.0, 0.0, math.sin(t))
    return center, n / #n
end

local function stopBrowsing()
    if not browsing then return end
    local b = browsing
    browsing = nil
    send(screens[b.key], { action = 'browse', on = false })
    RenderScriptCams(false, true, 500, true, true)
    DestroyCam(b.cam, false)
    FreezeEntityPosition(cache.ped, false)
    pcall(function() exports.ox_target:disableTargeting(false) end)
end

function StartKioskBrowsing(id)
    if browsing then return end
    local kiosk
    for _, k in ipairs(kiosks) do if k.id == id then kiosk = k break end end
    local entity = objects[id]
    if not kiosk or not entity or not DoesEntityExist(entity) then return end
    local key, prop = propFor(kiosk)
    local screen = screens[key]
    if not screen or not prop or not prop.screen then return end

    -- Kameraet står vinkelrett foran skjermen, så langt unna at hele flaten er i bildet.
    local s = prop.screen
    local center, normal = screenFrame(entity, s)
    local fov = Config.Kiosk.fov or 40.0
    local tanV = math.tan(math.rad(fov) / 2)
    local tanH = tanV * GetAspectRatio(false)
    local dist = math.max((s.height / 2) / tanV, (s.width / 2) / tanH) * (Config.Kiosk.margin or 1.1)
    local camPos = center + normal * dist
    local cam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    SetCamCoord(cam, camPos.x, camPos.y, camPos.z)
    PointCamAtCoord(cam, center.x, center.y, center.z)
    SetCamFov(cam, fov)
    SetCamDofStrength(cam, 0.0)
    SetCamUseShallowDofMode(cam, false)
    SetCamNearDof(cam, 0.0)
    SetCamFarDof(cam, 1000.0)
    SetCamMotionBlurStrength(cam, 0.0)
    SetCamActive(cam, true)
    RenderScriptCams(true, true, 650, true, true)
    FreezeEntityPosition(cache.ped, true)
    pcall(function() exports.ox_target:disableTargeting(true) end)
    browsing = { key = key, cam = cam }
    send(screen, { action = 'browse', on = true })

    -- Et punkt på spillskjermen (0–1) → punkt på skjermflaten (0–1). Kameraet ser rett
    -- på flaten, så det er en ren skalering rundt midten.
    local kx, ky = tanH * dist / s.width, tanV * dist / s.height
    local uv = prop.uv or { 0.0, 0.0, 1.0, 1.0 }
    local function moveTo(u, v)
        u = math.max(0.0, math.min(1.0, u))
        v = math.max(0.0, math.min(1.0, v))
        local x = (uv[1] + u * (uv[3] - uv[1])) * (prop.width - 1)
        local y = (uv[2] + v * (uv[4] - uv[2])) * (prop.height - 1)
        SendDuiMouseMove(screen.dui, math.floor(x), math.floor(y))
    end

    CreateThread(function()
        local c = { u = 0.5, v = 0.5 }
        local sens = Config.Kiosk.cursorSensitivity or 0.085
        local aspect = s.width / s.height
        moveTo(c.u, c.v)
        while browsing and browsing.cam == cam do
            DisableAllControlActions(0)
            EnableControlAction(0, 245, true) -- chat
            EnableControlAction(0, 249, true) -- push to talk
            HideHudAndRadarThisFrame()
            SetEntityLocallyInvisible(cache.ped)

            -- Spillets musepeker (INPUT_CURSOR_X/Y) følger Windows-musa; faller tilbake
            -- til bevegelse (INPUT_LOOK) hvis den ikke rapporteres (som i FruitOS).
            local cx, cy = GetDisabledControlNormal(0, 239), GetDisabledControlNormal(0, 240)
            if c.lastX and (cx ~= c.lastX or cy ~= c.lastY) then c.absolute = true end
            c.lastX, c.lastY = cx, cy
            local moved = false
            if c.absolute then
                local u, v = 0.5 + (cx * 2.0 - 1.0) * kx, 0.5 + (cy * 2.0 - 1.0) * ky
                if u ~= c.u or v ~= c.v then c.u, c.v, moved = u, v, true end
            else
                local dx, dy = GetDisabledControlNormal(0, 1), GetDisabledControlNormal(0, 2)
                if dx ~= 0.0 or dy ~= 0.0 then
                    c.u = math.max(0.0, math.min(1.0, c.u + dx * sens))
                    c.v = math.max(0.0, math.min(1.0, c.v + dy * sens * aspect))
                    moved = true
                end
            end
            if moved then moveTo(c.u, c.v) end
            if IsDisabledControlJustPressed(0, 24) then SendDuiMouseDown(screen.dui, 'left')
            elseif IsDisabledControlJustReleased(0, 24) then SendDuiMouseUp(screen.dui, 'left') end
            if IsDisabledControlJustPressed(0, 241) then SendDuiMouseWheel(screen.dui, 120, 0)
            elseif IsDisabledControlJustPressed(0, 242) then SendDuiMouseWheel(screen.dui, -120, 0) end

            if pressed(CONTROLS.exit) then stopBrowsing() break end
            if pressed(CONTROLS.prev) then send(screen, { action = 'nav', dir = 'prev' }) end
            if pressed(CONTROLS.next) then send(screen, { action = 'nav', dir = 'next' }) end
            if pressed(CONTROLS.up) then send(screen, { action = 'nav', dir = 'up' }) end
            if pressed(CONTROLS.down) then send(screen, { action = 'nav', dir = 'down' }) end
            if not DoesEntityExist(entity) or #(GetEntityCoords(cache.ped) - GetEntityCoords(entity)) > 4.0 then stopBrowsing() break end
            Wait(0)
        end
    end)
end

RegisterNetEvent('shift_bilforhandler:kiosks', function(list)
    kiosks = list or {}
    -- Fjern erstatningsprops for skjermer som er slettet.
    local ids = {}
    for _, k in ipairs(kiosks) do ids[k.id] = true end
    for id in pairs(objects) do if not ids[id] then removeObject(id) end end
end)

CreateThread(function()
    Wait(3000)
    kiosks = lib.callback.await('shift_bilforhandler:getKiosks', false) or {}
end)

-- Lageret endrer seg: hent katalogen på nytt for skjermene som vises.
RegisterNetEvent('shift_bilforhandler:changed', function()
    for _, screen in pairs(screens) do if not screen.test then loadCatalogue(screen) end end
end)

-- ---------------------------------------------------------------------------
-- Test en skjermtekstur (rutenett med tall, så man ser utsnittet)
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
    for key in pairs(screens) do destroyScreen(key) end
    for id in pairs(objects) do removeObject(id) end
end)
