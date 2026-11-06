-- Katalogskjermene: DUI på skjermteksturen til propene i butikkene. Katalogen er
-- bare til å se på. «Se katalog» (ox_target) setter kameraet foran skjermen, og
-- man blar med piltastene / WASD / musehjulet.

local resourceName = GetCurrentResourceName()
local kiosks = {}          -- fra serveren
local screens = {}         -- [propModel] = { dui, txdName, prop, dealer }
local zones = {}
local browsing = nil
local nearestStand -- defineres lenger ned (brukes også i DUI-tråden)

local function propFor(kiosk)
    if Config.KioskProps[kiosk.model] then return kiosk.model, Config.KioskProps[kiosk.model] end
    local cfg = Config.Dealerships[kiosk.dealer]
    local model = cfg and cfg.kiosks and cfg.kiosks[1]
    return model, model and Config.KioskProps[model]
end

-- Er man innenfor (område + extra) meter fra en butikk? Brukes for å la
-- løkkene sove lenger når man er langt unna.
local function nearDealer(pos, extra)
    for key, cfg in pairs(Config.Dealerships) do
        if cfg.area and #(pos - cfg.area.coords) <= cfg.area.radius + (extra or 0.0) then return key end
    end
    return nil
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
    -- overlay = true: katalogen vises som et panel på skjermen mens man blar, i
    -- stedet for på propens tekstur (teksturen deles med noe annet i MLO-en).
    local screen = { model = model, dui = dui, prop = prop, dealer = dealer, txdName = name }
    screens[model] = screen
    if prop.txd and not prop.overlay then
        -- Last teksturfila før byttet (en ny .ytd er ikke nødvendigvis lastet ennå),
        -- og legg byttet på igjen når den er lastet, som i shift_fruitos.
        RequestStreamedTextureDict(prop.txd, false)
        AddReplaceTexture(prop.txd, prop.txn, name, 'dui')
        CreateThread(function()
            local deadline = GetGameTimer() + 10000
            while screens[model] == screen and not HasStreamedTextureDictLoaded(prop.txd) and GetGameTimer() < deadline do Wait(100) end
            if screens[model] == screen then
                screen.txdLoaded = HasStreamedTextureDictLoaded(prop.txd)
                AddReplaceTexture(prop.txd, prop.txn, name, 'dui')
            end
        end)
    end
    return screen
end

local function destroyScreen(model)
    local screen = screens[model]
    if not screen then return end
    if screen.prop.txd and not screen.prop.overlay then RemoveReplaceTexture(screen.prop.txd, screen.prop.txn) end
    if screen.prop.txd and not screen.prop.overlay then SetStreamedTextureDictAsNoLongerNeeded(screen.prop.txd) end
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
        local standD
        if next(screens) then _, standD = nearestStand() end
        for model, screen in pairs(screens) do
            if not wanted[model] and not screen.test and browsing == nil and not (standD and standD < Config.Kiosk.loadDistance) then destroyScreen(model) end
        end
        -- Langt unna alle butikkene: sjekk sjeldnere.
        Wait((next(wanted) or next(screens)) and 1500 or (nearDealer(pos, 80.0) and 1500 or 4000))
    end
end)

-- ---------------------------------------------------------------------------
-- Bla i katalogen
-- ---------------------------------------------------------------------------
local CONTROLS = {
    prev = { 34, 174 }, next = { 35, 175 }, up = { 32, 172 }, down = { 33, 173 },
    exit = { 200, 322 }, -- ESC
}
local function pressed(list)
    for _, c in ipairs(list) do if IsDisabledControlJustPressed(0, c) then return true end end
    return false
end

-- Tastehjelpen nede i høyre hjørne: samme bar som i bilene (kopiert fra
-- shift_vehiclehints til html/hints, så den ressursen ikke er endret).
-- keys: 'mouse', 'lr' (venstre/høyre), 'ud' (opp/ned) blir ikoner; annen tekst vises som den er.
local HINTS = {
    { keys = { 'mouse' }, label = 'VELG' },
    { keys = { 'lr' }, label = 'BIL' },
    { keys = { 'ud' }, label = 'KATEGORI' },
    { keys = { 'ESC' }, label = 'TILBAKE' },
}
local function setHints(on)
    SendNUIMessage({ action = 'hints', show = on, hints = on and HINTS or nil })
end

local function stopBrowsing()
    if not browsing then return end
    local b = browsing
    browsing = nil
    setHints(false)
    pcall(function() exports.ox_target:disableTargeting(false) end)
    -- ESC skal ikke også åpne pausemenyen når man går ut.
    CreateThread(function()
        local untilTime = GetGameTimer() + 400
        while GetGameTimer() < untilTime do
            DisableControlAction(0, 199, true)
            DisableControlAction(0, 200, true)
            Wait(0)
        end
    end)
    SetNuiFocusKeepInput(false)
    SetNuiFocus(false, false)
    send(screens[b.model], { action = 'browse', on = false })
    RenderScriptCams(false, true, 500, true, true)
    DestroyCam(b.cam, false)
    FreezeEntityPosition(cache.ped, false)
end

-- ---------------------------------------------------------------------------
-- Skjermflaten på stativet (poly = true): katalogen tegnes rett på skjermen med
-- DrawSpritePoly, så teksturen (som deles med logoen på gulvet) ikke byttes.
-- Flaten regnes ut fra målene på modellen: skjermen er den skrå platen på
-- toppen, høyest bakerst (mot bilen) og lavest foran (mot kunden).
-- ---------------------------------------------------------------------------
local function findStand(kiosk)
    if kiosk._ent and DoesEntityExist(kiosk._ent) then return kiosk._ent end
    local ent = GetClosestObjectOfType(kiosk.coords.x, kiosk.coords.y, kiosk.coords.z, 1.5, joaat(kiosk.model), false, false, false)
    kiosk._ent = ent ~= 0 and ent or nil
    kiosk._quad = nil
    return kiosk._ent
end

local function lerp(a, b, t) return a + (b - a) * t end

-- Reserve når selve stativet ikke finnes i spillet: anslått plate over punktet
-- i config, vendt bort fra nærmeste utstillingsbil.
local function fallbackQuad(kiosk, P)
    local o = kiosk.coords
    local cfg = Config.Dealerships[kiosk.dealer]
    local car, carD
    for _, s in ipairs(cfg and cfg.showroom or {}) do
        local d = #(vec2(s.coords.x, s.coords.y) - vec2(o.x, o.y))
        if not carD or d < carD then car, carD = s.coords, d end
    end
    local fx, fy = 0.0, -1.0 -- retning mot kunden (bort fra bilen)
    if car then
        local dx, dy = o.x - car.x, o.y - car.y
        local l = math.sqrt(dx * dx + dy * dy)
        if l > 0.01 then fx, fy = dx / l, dy / l end
    end
    if P.flipFront then fx, fy = -fx, -fy end
    local W = P.fbWidth or 0.62          -- platens bredde (m)
    local L = P.fbLength or 0.46         -- platens lengde langs skråningen (m)
    local tilt = math.rad(P.fbTilt or 40) -- grader fra vannrett
    local c = vec3(o.x, o.y, o.z + (P.fbHeight or 0.15))
    local back = vec3(-fx, -fy, 0.0)      -- mot bilen
    local right = vec3(fy, -fx, 0.0)      -- høyre sett fra kunden (som ser mot bilen)
    local slopeUp = back * math.cos(tilt) + vec3(0.0, 0.0, math.sin(tilt)) -- opp langs platen
    local hw, hl = W / 2, L / 2
    local iu, iv = (P.inset and P.inset[1]) or 0.06, (P.inset and P.inset[2]) or 0.09
    hw, hl = hw * (1 - 2 * iu), hl * (1 - 2 * iv)
    local n = vec3(fx * math.sin(tilt), fy * math.sin(tilt), math.cos(tilt))
    local push = n * (P.push or 0.012)
    local q = {
        tl = c - right * hw + slopeUp * hl + push, tr = c + right * hw + slopeUp * hl + push,
        br = c + right * hw - slopeUp * hl + push, bl = c - right * hw - slopeUp * hl + push,
    }
    q.center, q.normal, q.fallback = c + push, n, true
    return q
end

local function standQuad(kiosk, prop)
    local P = prop.poly or {}
    if P.forceFallback then return fallbackQuad(kiosk, P) end
    local ent = findStand(kiosk)
    if not ent then return fallbackQuad(kiosk, P) end
    if kiosk._quad then return kiosk._quad end
    local min, max = GetModelDimensions(GetEntityModel(ent))
    -- Bredden er den lengste av x/y; dybden den andre.
    local wideX = (max.x - min.x) >= (max.y - min.y)
    local function at(w, d, z) -- lokale koordinater -> verden
        if wideX then return GetOffsetFromEntityInWorldCoords(ent, w, d, z) end
        return GetOffsetFromEntityInWorldCoords(ent, d, w, z)
    end
    local wMin, wMax = wideX and min.x or min.y, wideX and max.x or max.y
    local dMin, dMax = wideX and min.y or min.x, wideX and max.y or max.x
    -- Foran = siden bort fra nærmeste utstillingsbil.
    local origin = GetEntityCoords(ent)
    local cfg = Config.Dealerships[kiosk.dealer]
    local car, carD
    for _, s in ipairs(cfg and cfg.showroom or {}) do
        local d = #(vec2(s.coords.x, s.coords.y) - vec2(origin.x, origin.y))
        if not carD or d < carD then car, carD = s.coords, d end
    end
    local dirPlus = at(0.0, 1.0, 0.0) - at(0.0, 0.0, 0.0)
    local backD, frontD = dMax, dMin
    if car and (dirPlus.x * (car.x - origin.x) + dirPlus.y * (car.y - origin.y)) < 0 then backD, frontD = dMin, dMax end
    if P.flipFront then backD, frontD = frontD, backD end
    -- Hvor mye lavere forkanten er: platen er ca. bredde × aspect lang langs skråningen.
    local W, D = wMax - wMin, dMax - dMin
    local L = W * (P.aspect or 0.75)
    local drop = P.drop or (L > D and math.sqrt(L * L - D * D) or D * 0.6)
    local zTop = max.z + (P.zOffset or 0.0)
    local bl, br = at(wMin, frontD, zTop - drop), at(wMax, frontD, zTop - drop)
    local tl, tr = at(wMin, backD, zTop), at(wMax, backD, zTop)
    -- Venstre/høyre sett fra kunden (som står foran og ser mot baksiden).
    local f = tl - bl
    local right = vec3(f.y, -f.x, 0.0)
    if (tr - tl).x * right.x + (tr - tl).y * right.y < 0 then tl, tr, bl, br = tr, tl, br, bl end
    -- Rammen rundt den hvite flaten.
    local iu, iv = (P.inset and P.inset[1]) or 0.06, (P.inset and P.inset[2]) or 0.09
    local function inner(u, v) -- u: 0 venstre -> 1 høyre, v: 0 topp -> 1 bunn
        local top = lerp(tl, tr, u)
        local bot = lerp(bl, br, u)
        return lerp(top, bot, v)
    end
    local q = { tl = inner(iu, iv), tr = inner(1 - iu, iv), br = inner(1 - iu, 1 - iv), bl = inner(iu, 1 - iv) }
    -- Litt ut fra flaten mot kunden, så den ikke blinker mot skjermen under.
    local e1, e2 = q.tr - q.tl, q.bl - q.tl
    local n = vec3(e1.y * e2.z - e1.z * e2.y, e1.z * e2.x - e1.x * e2.z, e1.x * e2.y - e1.y * e2.x)
    local nl = #n
    n = nl > 0 and n / nl or vec3(0.0, 0.0, 1.0)
    if n.z < 0 then n = -n end
    local push = n * (P.push or 0.012)
    q.tl, q.tr, q.br, q.bl = q.tl + push, q.tr + push, q.br + push, q.bl + push
    q.center = (q.tl + q.tr + q.br + q.bl) / 4
    q.normal = n
    kiosk._quad = q
    return q
end

local function drawQuad(q, txd, P)
    -- UV per hjørne (u: venstre->høyre, v: topp->bunn). flipU/flipV i config hvis
    -- bildet kommer speilvendt eller opp-ned.
    local u0, u1 = 0.0, 1.0
    local v0, v1 = 0.0, 1.0
    if P and P.flipU then u0, u1 = 1.0, 0.0 end
    if P and P.flipV then v0, v1 = 1.0, 0.0 end
    DrawSpritePoly(q.tl.x, q.tl.y, q.tl.z, q.tr.x, q.tr.y, q.tr.z, q.br.x, q.br.y, q.br.z,
        255, 255, 255, 255, txd, 'dui', u0, v0, 1.0, u1, v0, 1.0, u1, v1, 1.0)
    DrawSpritePoly(q.tl.x, q.tl.y, q.tl.z, q.br.x, q.br.y, q.br.z, q.bl.x, q.bl.y, q.bl.z,
        255, 255, 255, 255, txd, 'dui', u0, v0, 1.0, u1, v1, 1.0, u0, v1, 1.0)
    -- Samme to trekanter i motsatt rekkefølge, i tilfelle baksiden ellers skjules.
    DrawSpritePoly(q.br.x, q.br.y, q.br.z, q.tr.x, q.tr.y, q.tr.z, q.tl.x, q.tl.y, q.tl.z,
        255, 255, 255, 255, txd, 'dui', u1, v1, 1.0, u1, v0, 1.0, u0, v0, 1.0)
    DrawSpritePoly(q.bl.x, q.bl.y, q.bl.z, q.br.x, q.br.y, q.br.z, q.tl.x, q.tl.y, q.tl.z,
        255, 255, 255, 255, txd, 'dui', u0, v1, 1.0, u1, v1, 1.0, u0, v0, 1.0)
end

-- Tegner katalogen på stativskjermene (poly = true) når man er i nærheten.
-- Brukes ingen prop med poly (i dag byttes teksturen i stedet), startes ikke tråden.
local anyPoly = false
for _, p in pairs(Config.KioskProps) do if p.poly then anyPoly = true end end
if anyPoly then CreateThread(function()
    while true do
        local sleep = 1000
        local pos = GetEntityCoords(cache.ped)
        for _, k in ipairs(kiosks) do
            if k.auto then
                local model, prop = propFor(k)
                local screen = model and screens[model]
                if prop and prop.poly and screen and #(pos - k.coords) < (Config.Kiosk.loadDistance or 30.0) then
                    local q = standQuad(k, prop)
                    if q then
                        sleep = 0
                        drawQuad(q, screen.txdName, prop.poly)
                    end
                end
            end
        end
        Wait(sleep)
    end
end) end

-- Faste stativer fra config (kiosk.auto): finn propen i MLO-en og bruk toppen av
-- den (skjermen). Finnes den ikke (ikke strømmet inn), brukes et anslag.
local function screenPoint(kiosk)
    if not kiosk.auto then return kiosk.coords end
    local _, prop = propFor(kiosk)
    if prop and prop.poly then
        local q = standQuad(kiosk, prop)
        if q then return q.center, q.normal end
    end
    if kiosk._center then return kiosk._center end
    local ent = GetClosestObjectOfType(kiosk.coords.x, kiosk.coords.y, kiosk.coords.z, 1.5, joaat(kiosk.model), false, false, false)
    if ent ~= 0 then
        local min, max = GetModelDimensions(GetEntityModel(ent))
        kiosk._center = GetOffsetFromEntityInWorldCoords(ent, (min.x + max.x) / 2, (min.y + max.y) / 2, max.z - 0.15)
        return kiosk._center
    end
    return kiosk.coords + vec3(0.0, 0.0, 0.45)
end

local function startBrowsing(kiosk)
    if browsing then return end
    local model = propFor(kiosk)
    local screen = screens[model]
    if not screen then
        -- Skjermen er ikke laget ennå (f.eks. stativet ble funnet i spillet og ikke
        -- via posisjonene i config): lag den nå.
        local _, prop = propFor(kiosk)
        if not prop then return end
        screen = createScreen(model, prop, kiosk.dealer)
        loadCatalogue(screen)
        Wait(1200)
    end
    local target, quadNormal = screenPoint(kiosk)
    local n = quadNormal or kiosk.normal
    if not quadNormal and (kiosk.auto or not n) then
        -- Kameraet rett foran skjermen og vinkelrett på den: retningen tas fra
        -- stativet selv (den av de fire sidene som vender mest mot kunden), og
        -- skjermens helning fra Config.Kiosk.screenTilt (grader fra vannrett).
        local pos = GetEntityCoords(cache.ped)
        local flat
        local ent = findStand(kiosk)
        if ent then
            local right, forward = GetEntityMatrix(ent)
            local best, bestDot
            for _, dir in ipairs({ forward, -forward, right, -right }) do
                local h = vec3(dir.x, dir.y, 0.0)
                local l = #h
                if l > 0.01 then
                    h = h / l
                    local d = h.x * (pos.x - target.x) + h.y * (pos.y - target.y)
                    if not bestDot or d > bestDot then best, bestDot = h, d end
                end
            end
            flat = best
        end
        if not flat then
            -- Reserve: bort fra nærmeste utstillingsbil (skjermen vender mot kunden).
            local cfg = Config.Dealerships[kiosk.dealer]
            local car, carD
            for _, sl in ipairs(cfg and cfg.showroom or {}) do
                local d = #(vec2(sl.coords.x, sl.coords.y) - vec2(target.x, target.y))
                if not carD or d < carD then car, carD = sl.coords, d end
            end
            local dx, dy = car and (target.x - car.x) or (pos.x - target.x), car and (target.y - car.y) or (pos.y - target.y)
            local l = math.sqrt(dx * dx + dy * dy)
            flat = l > 0.01 and vec3(dx / l, dy / l, 0.0) or vec3(0.0, 1.0, 0.0)
        end
        local tilt = math.rad(Config.Kiosk.screenTilt or 40.0)
        n = flat * math.sin(tilt) + vec3(0.0, 0.0, math.cos(tilt))
    end
    -- Kameraet står rett foran skjermen (Config.Kiosk.cameraDistance, fov 50).
    -- For musa regnes det ut hvor stor del av bildet skjermflaten (prop.screen)
    -- dekker, så pekeren på katalogen følger musa.
    local sc = screen.prop.screen
    local fov = 50.0
    local view -- synlig bredde/høyde (m) i skjermplanet
    if sc then
        local dist = Config.Kiosk.cameraDistance + (sc.depth or 0.0)
        local halfV = math.rad(fov) / 2
        local halfH = math.atan(math.tan(halfV) * GetAspectRatio(false))
        view = { w = 2 * dist * math.tan(halfH), h = 2 * dist * math.tan(halfV) }
        -- Midten av skjermen ligger litt «ned» (mot kunden) fra kameraets midtpunkt.
        view.dv = (sc.down or 0.0) / sc.height
    end
    n = n * Config.Kiosk.cameraDistance
    local camPos = target + n
    local cam = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', camPos.x, camPos.y, camPos.z, 0.0, 0.0, 0.0, fov, false, 0)
    PointCamAtCoord(cam, target.x, target.y, target.z)
    SetCamDofStrength(cam, 0.0)
    SetCamUseShallowDofMode(cam, false)
    SetCamNearDof(cam, 0.0)
    SetCamFarDof(cam, 1000.0)
    SetCamMotionBlurStrength(cam, 0.0)
    SetCamActive(cam, true)
    RenderScriptCams(true, true, 650, true, true)
    FreezeEntityPosition(cache.ped, true)
    browsing = { model = model, cam = cam }
    send(screen, { action = 'browse', on = true })
    setHints(true)
    -- Ingen ox_target-sirkler over katalogen mens man ser på den (som i FruitOS).
    pcall(function() exports.ox_target:disableTargeting(true) end)
    -- Musa som i FruitOS (shift_bilutleie): spillets markørposisjon
    -- (INPUT_CURSOR_X/Y) følger Windows-musa med spillerens egen hastighet, og
    -- hele spillskjermen tilsvarer katalogen. Faller tilbake til bevegelse
    -- (INPUT_LOOK) hvis markøren ikke rapporteres. Siden tegner pekeren selv.
    local prop = screen.prop
    local uv = prop.uv or { 0, 0, 1, 1 }
    local c = { u = 0.5, v = 0.5 }
    local aspect = ((uv[3] - uv[1]) * prop.width) / math.max(1, (uv[4] - uv[2]) * prop.height)
    local function mouseMove(u, v)
        -- u/v er andeler av spillskjermen; regnes om til andeler av skjermflaten.
        if view then
            u = math.max(0.0, math.min(1.0, 0.5 + (u - 0.5) * view.w / sc.width))
            v = math.max(0.0, math.min(1.0, 0.5 + (v - 0.5) * view.h / sc.height - view.dv))
        end
        local x = (uv[1] + u * (uv[3] - uv[1])) * (prop.width - 1)
        local y = (uv[2] + v * (uv[4] - uv[2])) * (prop.height - 1)
        SendDuiMouseMove(screen.dui, math.floor(x), math.floor(y))
    end
    -- Samme som FruitOS: NUI-fokus uten NUI-peker, så markørposisjonen rapporteres.
    SetNuiFocus(true, false)
    SetNuiFocusKeepInput(true)
    if screen.dui then mouseMove(0.5, 0.5) end
    CreateThread(function()
        while browsing do
            if screen.dui then
                local cx = GetDisabledControlNormal(0, 239)
                local cy = GetDisabledControlNormal(0, 240)
                local moved = false
                if c.lastX and (cx ~= c.lastX or cy ~= c.lastY) then c.absolute = true end
                c.lastX, c.lastY = cx, cy
                if c.absolute then
                    if cx ~= c.u or cy ~= c.v then
                        c.u = math.max(0.0, math.min(1.0, cx))
                        c.v = math.max(0.0, math.min(1.0, cy))
                        moved = true
                    end
                else
                    local dx = GetDisabledControlNormal(0, 1)
                    local dy = GetDisabledControlNormal(0, 2)
                    if dx ~= 0.0 or dy ~= 0.0 then
                        c.u = math.max(0.0, math.min(1.0, c.u + dx * 0.085))
                        c.v = math.max(0.0, math.min(1.0, c.v + dy * 0.085 * aspect))
                        moved = true
                    end
                end
                if moved then mouseMove(c.u, c.v) end
                if IsDisabledControlJustPressed(0, 24) then SendDuiMouseDown(screen.dui, 'left') end
                if IsDisabledControlJustReleased(0, 24) then SendDuiMouseUp(screen.dui, 'left') end
            end
            DisableAllControlActions(0)
            EnableControlAction(0, 245, true) -- chat
            EnableControlAction(0, 249, true) -- push to talk
            HideHudAndRadarThisFrame()
            -- Skjul egen figur (som i FruitOS), ellers kaster den skygge over skjermen.
            SetEntityLocallyInvisible(cache.ped)
            if screen.prop.overlay then
                -- Katalogen som panel midt på skjermen (samme side som på stativene).
                local w = 0.72
                local h = w * (screen.prop.height / screen.prop.width) * GetAspectRatio(false)
                DrawRect(0.5, 0.5, w + 0.012, h + 0.012 * GetAspectRatio(false), 10, 11, 13, 230)
                DrawSprite(screen.txdName, 'dui', 0.5, 0.5, w, h, 0.0, 255, 255, 255, 255)
            end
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
        local options = {
            {
                name = 'shift_bilforhandler_kiosk',
                icon = 'fa-solid fa-book-open',
                label = 'Se katalog',
                distance = k.auto and 3.0 or Config.Kiosk.useDistance,
                onSelect = function() CreateThread(function() startBrowsing(k) end) end,
            },
        }
        if k.auto then
            -- Faste stativer i MLO-en: «Se katalog» ligger på selve stativ-modellen
            -- (ox_target addModel lenger ned). Ingen sone her; posisjonene i config
            -- er ikke nøyaktige nok, og sonene ga sirkler på feil sted.
        else
            zones[#zones + 1] = exports.ox_target:addSphereZone({
                coords = k.coords, radius = 0.45, debug = Config.Debug, options = options,
            })
        end
    end
end

-- «[E] Se katalog» ved de faste stativene (de man ikke kan sikte på). Finner
-- stativet både ut fra posisjonene i config og ved å lete etter selve propen.
local NEAR = 2.2
function nearestStand()
    local pos = GetEntityCoords(cache.ped)
    local best, bestD
    for _, k in ipairs(kiosks) do
        if k.auto then
            local dx, dy, dz = pos.x - k.coords.x, pos.y - k.coords.y, pos.z - k.coords.z
            local d = math.sqrt(dx * dx + dy * dy)
            if math.abs(dz) < 3.0 and (not bestD or d < bestD) then best, bestD = k, d end
        end
    end
    -- Selve propen i nærheten (MLO-props er objekter i spillet selv om de ikke kan siktes på).
    for dealer, cfg in pairs(Config.Dealerships) do
        for _, model in ipairs(cfg.kiosks or {}) do
            local ent = GetClosestObjectOfType(pos.x, pos.y, pos.z, NEAR, joaat(model), false, false, false)
            if ent ~= 0 then
                local c = GetEntityCoords(ent)
                local d = #(vec2(pos.x, pos.y) - vec2(c.x, c.y))
                if not bestD or d < bestD then
                    best = { id = 'ent_' .. ent, dealer = dealer, model = model, coords = c, auto = true }
                    bestD = d
                end
            end
        end
    end
    return best, bestD
end

-- /forstativ: hva klienten finner (feilsøking).
RegisterCommand('forstativ', function()
    if not LocalPlayer.state.shiftAdmin then return lib.notify({ type = 'error', description = 'Kun for admin.' }) end
    local n = 0
    for _, k in ipairs(kiosks) do if k.auto then n = n + 1 end end
    local k, d = nearestStand()
    local screenCount = 0
    for _ in pairs(screens) do screenCount = screenCount + 1 end
    local text = ('Stativer i listen: %d · nærmeste: %s · skjermer lastet: %d'):format(n, k and ('%.1f m (%s)'):format(d, k.id) or 'ingen', screenCount)
    if k then
        local ent = findStand(k)
        if ent then
            local mn, mx = GetModelDimensions(GetEntityModel(ent))
            text = text .. ('\nModell: %.2f × %.2f × %.2f m (x/y/z), topp %.2f'):format(mx.x - mn.x, mx.y - mn.y, mx.z - mn.z, mx.z)
            local c = GetEntityCoords(ent)
            text = text .. ('\nStativet står på %.2f, %.2f, %.2f (retning %.0f°)'):format(c.x, c.y, c.z, GetEntityHeading(ent))
        else
            text = text .. '\nFant ikke selve stativet i spillet (bruker anslått plate).'
        end
    end
    local prop
    if k then local _m, _p = propFor(k) prop = _p end
    if prop and prop.txd then
        RequestStreamedTextureDict(prop.txd, false)
        text = text .. ('\nTeksturfil %s: %s · bilde %s: %s'):format(prop.txd,
            HasStreamedTextureDictLoaded(prop.txd) and 'lastet' or 'IKKE lastet',
            prop.txn, (HasStreamedTextureDictLoaded(prop.txd) and GetTextureResolution(prop.txd, prop.txn).x > 4) and 'finnes' or 'finnes ikke')
    end
    print('[shift_bilforhandler] ' .. text)
    lib.notify({ type = 'inform', title = 'Katalogstativ', description = text, duration = 10000 })
end, false)

-- De faste stativene (kioskSpots) leses rett fra config (shared), så de virker
-- selv om serveren ikke har sendt listen ennå. Plasserte skjermer kommer fra serveren.
local function withSpots(list)
    local out = {}
    for _, k in ipairs(list or {}) do if not k.auto then out[#out + 1] = k end end
    for dealer, cfg in pairs(Config.Dealerships) do
        for i, spot in ipairs(cfg.kioskSpots or {}) do
            out[#out + 1] = { id = ('cfg_%s_%d'):format(dealer, i), dealer = dealer, model = cfg.kiosks and cfg.kiosks[1] or '', coords = spot, auto = true }
        end
    end
    return out
end

kiosks = withSpots({})

-- «Se katalog» på de faste stativene: når stativet er funnet i spillet, legges en
-- sone med midtpunktet (og ox_target-sirkelen) på katalogskjermen. Sonen går fra
-- gulvet og opp, så den treffes også om siktet går gjennom stativet.
local standZones = {}   -- [kiosk-tabell] = sone-id
local function clearStandZones()
    for _, id in pairs(standZones) do pcall(function() exports.ox_target:removeZone(id) end) end
    standZones = {}
end

-- Finner stativene direkte i spillet (alle objekter av stativ-modellen innen
-- 80 m), uten å stole på posisjonene i config, som ikke stemmer for alle.
local standModels = {}
for dealer, cfg in pairs(Config.Dealerships) do
    for _, model in ipairs(cfg.kiosks or {}) do standModels[joaat(model)] = { model = model, dealer = dealer } end
end

-- Antall faste stativer i config (alle butikkene).
local standCount = 0
for _, cfg in pairs(Config.Dealerships) do standCount = standCount + #(cfg.kioskSpots or {}) end

local function dealerFor(pos, fallback)
    for key, cfg in pairs(Config.Dealerships) do
        if cfg.area and #(pos - cfg.area.coords) <= cfg.area.radius + 20.0 then return key end
    end
    return fallback
end

-- Retningen «ned» langs skjermflaten på et stativ: skjermen vender bort fra
-- nærmeste utstillingsbil og heller Config.Kiosk.screenTilt grader.
function standDown(ent, center, dealer)
    local cfg = Config.Dealerships[dealer]
    local car, carD
    for _, sl in ipairs(cfg and cfg.showroom or {}) do
        local d = #(vec2(sl.coords.x, sl.coords.y) - vec2(center.x, center.y))
        if not carD or d < carD then car, carD = sl.coords, d end
    end
    local away = car and vec3(center.x - car.x, center.y - car.y, 0.0) or vec3(0.0, 1.0, 0.0)
    local right, forward = GetEntityMatrix(ent)
    local flat, best
    for _, dir in ipairs({ forward, -forward, right, -right }) do
        local h = vec3(dir.x, dir.y, 0.0)
        local l = #h
        if l > 0.01 then
            h = h / l
            local d = h.x * away.x + h.y * away.y
            if not best or d > best then flat, best = h, d end
        end
    end
    if not flat then return vec3(0.0, 0.0, -1.0) end
    local tilt = math.rad(Config.Kiosk.screenTilt or 40.0)
    -- ned langs flaten, og ut fra flaten (normalen)
    return flat * math.cos(tilt) - vec3(0.0, 0.0, math.sin(tilt)), flat * math.sin(tilt) + vec3(0.0, 0.0, math.cos(tilt))
end

CreateThread(function()
    while true do
        local pos = GetEntityCoords(cache.ped)
        -- Stativene finnes bare i butikkene: langt unna sjekkes ingenting.
        if not nearDealer(pos, 60.0) and not next(standZones) then
            Wait(5000)
            goto continue
        end
        -- Fjern soner for stativer som ikke finnes lenger (strømmet ut).
        for key, id in pairs(standZones) do
            if type(key) == 'number' and not DoesEntityExist(key) then
                pcall(function() exports.ox_target:removeZone(id) end)
                standZones[key] = nil
            end
        end
        -- Er alle stativene allerede funnet, trengs ikke objektlista.
        local found = 0
        for _ in pairs(standZones) do found = found + 1 end
        for _, ent in ipairs(found < standCount and GetGamePool('CObject') or {}) do
            local info = standModels[GetEntityModel(ent)]
            if info and not standZones[ent] and #(GetEntityCoords(ent) - pos) < 80.0 then
                local c = GetEntityCoords(ent)
                local k = { id = 'ent_' .. ent, dealer = dealerFor(c, info.dealer), model = info.model, coords = c, auto = true, _ent = ent }
                -- Sirkelen flyttes litt «ned» langs den skrå skjermflaten (mot
                -- kunden), så den sitter midt på katalogen.
                local sp = screenPoint(k)
                local down, out = standDown(ent, sp, k.dealer)
                local center = sp + down * 0.06 + out * 0.04
                standZones[ent] = exports.ox_target:addBoxZone({
                    coords = center, size = vec3(1.1, 1.1, 2.4), rotation = 0.0,
                    debug = Config.Debug,
                    options = {
                        {
                            name = 'shift_bilforhandler_kiosk',
                            icon = 'fa-solid fa-book-open',
                            label = 'Se katalog',
                            distance = 3.0,
                            onSelect = function() CreateThread(function() startBrowsing(k) end) end,
                        },
                    },
                })
            end
        end
        Wait(3000)
        ::continue::
    end
end)

RegisterNetEvent('shift_bilforhandler:kiosks', function(list)
    clearStandZones()
    kiosks = withSpots(list)
    buildZones()
end)

CreateThread(function()
    Wait(3000)
    local list = lib.callback.await('shift_bilforhandler:getKiosks', false)
    clearStandZones()
    kiosks = withSpots(list)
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
    clearStandZones()
end)
