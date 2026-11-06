local resourceName = GetCurrentResourceName()

-- Ytelse (mange maskiner på serveren):
--   * Ingen tråd kjører hver frame uten at man bruker en maskin.
--   * ox_target får valget først når man står ved maskinen (ingen canInteract
--     som ox_target må kalle over ressursgrensen flere ganger i sekundet).
--   * Props settes ut én per frame, nærmeste først, så (re)start ikke gir topp.
--   * Skrivebordet (DUI) finnes bare mens maskinen er i bruk: hos den som
--     bruker den, og hos spillere som står helt ved siden av (speiling innen
--     Config.MirrorDistance, i lavere oppløsning). Eieren sender input og
--     vinduer bare når noen faktisk ser på.

local machines = {}        -- [id] = maskin fra serveren { id, prop, profile, coords, heading }
local spawned = {}         -- [id] = entitet
local spawnInfo = {}       -- [id] = { min, max, option } (mål og ox_target-valget)
local entityMachine = {}   -- [entitet] = id
local targeted = {}        -- [id] = true når ox_target-valget er lagt til
local isAdmin = false
local apps = {}            -- [id] = registrert app-definisjon

-- Én skjerm-DUI om gangen, bare for egen økt.
local screen = {
    dui = nil,
    ready = false,
    queue = {},
    serial = 0,
    resW = 2048,
    resH = 1024,
    txd = nil,             -- runtime-ordboken DUI-en ligger i
    tex = nil,
    replaced = {},         -- { txd, txn } som er byttet med AddReplaceTexture
    requested = {}         -- streamede teksturordbøker som ble lastet for skjermen
}
local session = nil        -- { machineId, machine, entity, active, camera, boot, cursor, aspect }
local mirror = nil         -- speilet økt (tilskuer): { machineId, entity, active }
local viewerCount = 0      -- tilskuere til egen økt (fra serveren)
local placing = nil

-- ---------------------------------------------------------------------------
-- App-register (andre ressurser registrerer apper her)
-- ---------------------------------------------------------------------------
local function RegisterApp(def)
    if type(def) ~= 'table' or type(def.id) ~= 'string' or type(def.url) ~= 'string' then return false end
    local invoking = GetInvokingResource() or resourceName
    apps[def.id] = {
        id = def.id,
        label = def.label or def.id,
        icon = def.icon or 'app',
        color = def.color or { '#6aa8ff', '#2f5fd0' },
        url = def.url,
        width = def.width or 880,
        height = def.height or 452,
        -- Størrelsen appen er laget for; den skaleres i takt med vinduet.
        designWidth = def.designWidth or def.width or 880,
        designHeight = def.designHeight or def.height or 452,
        jobs = def.jobs,
        -- Farger til innloggingen (for de som ikke jobber der), så den ser ut
        -- som appen: { background, surface, field, line, accent, accentText, text, muted }
        login = type(def.login) == 'table' and def.login or nil,
        resource = invoking
    }
    return true
end

exports('RegisterApp', RegisterApp)
exports('UnregisterApp', function(id) apps[id] = nil end)

AddEventHandler('onClientResourceStop', function(res)
    for id, app in pairs(apps) do
        if app.resource == res then apps[id] = nil end
    end
end)

-- ---------------------------------------------------------------------------
-- Hjelpere
-- ---------------------------------------------------------------------------
local function loadModel(model, timeout)
    if HasModelLoaded(model) then return true end
    RequestModel(model)
    local deadline = GetGameTimer() + (timeout or 5000)
    while not HasModelLoaded(model) do
        if GetGameTimer() > deadline then return false end
        Wait(0)
    end
    return true
end

-- Kvadrert avstand fra et punkt til en maskin (uten å lage vektorer).
local function distSq(machine, px, py, pz)
    local c = machine.coords
    local dx, dy, dz = c.x - px, c.y - py, c.z - pz
    return dx * dx + dy * dy + dz * dz
end

-- Avstand fra spilleren til nærmeste kant av propen (ikke midtpunktet), så
-- «1,2 m» betyr 1,2 m fra selve PC-en.
local function distanceToProp(id)
    local entity, info = spawned[id], spawnInfo[id]
    if not entity or not info or not DoesEntityExist(entity) then return math.huge end
    local pos = GetEntityCoords(cache.ped)
    local rel = GetOffsetFromEntityGivenWorldCoords(entity, pos.x, pos.y, pos.z)
    local min, max = info.min, info.max
    local dx = math.max(min.x - rel.x, 0.0, rel.x - max.x)
    local dy = math.max(min.y - rel.y, 0.0, rel.y - max.y)
    local dz = math.max(min.z - rel.z, 0.0, rel.z - max.z)
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

-- ---------------------------------------------------------------------------
-- Skjerm (DUI på skjermteksturen)
-- ---------------------------------------------------------------------------
local function sendScreen(message)
    if not screen.dui then return end
    if not screen.ready then
        screen.queue[#screen.queue + 1] = message
        return
    end
    SendDuiMessage(screen.dui, json.encode(message))
end

-- Skjermene skal se like ut hele døgnet. Spillet justerer eksponeringen etter hvor
-- lyst det er ute: i mørke (natt, regn, tåke) blir skjermene lysere og gløder.
-- Vi demper dem like mye som det blir mørkere, jevnt (uten hopp), etter klokka og været.
local DARK_LIGHT = 0.6 -- lysstyrke når det er helt mørkt ute (1.0 = full sol)

-- Hvor lyst været er (1 = sol). Ukjent vær = 0.85.
local WEATHER_LIGHT = {}
for name, v in pairs({
    EXTRASUNNY = 1.0, CLEAR = 1.0, NEUTRAL = 0.9, CLOUDS = 0.85, SMOG = 0.8,
    CLEARING = 0.75, OVERCAST = 0.7, FOGGY = 0.65, RAIN = 0.6, THUNDER = 0.5,
    SNOW = 0.8, SNOWLIGHT = 0.8, BLIZZARD = 0.65, XMAS = 0.8, HALLOWEEN = 0.45,
}) do WEATHER_LIGHT[joaat(name) & 0xFFFFFFFF] = v end

local function weatherLight()
    local prev, nxt, pct = GetWeatherTypeTransition()
    local a = WEATHER_LIGHT[(prev or 0) & 0xFFFFFFFF] or 0.85
    local b = WEATHER_LIGHT[(nxt or 0) & 0xFFFFFFFF] or 0.85
    pct = math.min(math.max(tonumber(pct) or 0.0, 0.0), 1.0)
    return a + (b - a) * pct
end

local function smooth(x) x = math.min(math.max(x, 0.0), 1.0) return x * x * (3 - 2 * x) end

-- 0 = natt, 1 = dag. Gradvis morgen (05–08) og kveld (18–21).
local function daylight()
    local t = GetClockHours() + GetClockMinutes() / 60
    if t < 12 then return smooth((t - 5) / 3) end
    return 1 - smooth((t - 18) / 3)
end

local function nightLight()
    local sky = daylight() * weatherLight()
    local level = DARK_LIGHT + (1 - DARK_LIGHT) * sky
    return math.floor(level * 100 + 0.5) / 100
end

-- Mus på skjermen: u/v er 0–1 over hele skjermflaten.
local function screenMouseMove(u, v)
    if not screen.dui then return end
    -- u/v gjelder den synlige skjermflaten; den kan være et utsnitt av teksturen.
    local uv = screen.uv
    u = uv[1] + math.max(0.0, math.min(1.0, u or 0.0)) * (uv[3] - uv[1])
    v = uv[2] + math.max(0.0, math.min(1.0, v or 0.0)) * (uv[4] - uv[2])
    SendDuiMouseMove(screen.dui, math.floor(u * (screen.duiW - 1)), math.floor(v * (screen.duiH - 1)))
end

local function destroyScreen()
    local hadReplaced = #screen.replaced > 0
    for _, entry in ipairs(screen.replaced) do RemoveReplaceTexture(entry.txd, entry.txn) end
    for txd in pairs(screen.requested) do SetStreamedTextureDictAsNoLongerNeeded(txd) end
    if screen.dui then DestroyDui(screen.dui) end
    screen.serial = screen.serial + 1
    screen.dui, screen.ready, screen.queue, screen.replaced, screen.requested = nil, false, {}, {}, {}
    screen.waitIdle = false
    -- Ventebildet legges på igjen i samme frame, så propens originalbilde
    -- ikke blinker fram mellom økten og ventebildet.
    if hadReplaced and ReapplyIdle then ReapplyIdle() end
end

-- resW = 'auto': like mange piksler som skjermflaten tar opp i bildet når
-- kameraet er framme (samme regnestykke som startCamera). DUI-teksturen har
-- ingen mipmaps, så en for stor tekstur som krympes gir hakkete kanter, og en
-- for liten blir uskarp; 1:1 er skarpest.
local function autoResW(prop)
    local s = prop.screen
    if not s then return 1920 end
    local screenW = GetActiveScreenResolution()
    local aspect = GetAspectRatio(false)
    local margin = (prop.camera and prop.camera.margin) or 1.04
    -- Andel av bildets bredde flaten fyller: begrenset av bredden eller høyden.
    local fraction = math.min(1.0, (s.width / s.height) / aspect) / margin
    return math.max(960, math.min(2560, math.floor(screenW * fraction + 0.5)))
end

local function createScreen(prop, scale)
    destroyScreen()
    local serial = screen.serial
    -- Med prop.screen følger oppløsningen skjermflatens format, så skrivebordet
    -- (som tilpasser høyden selv) aldri strekkes. scale < 1 for tilskuere.
    local baseW = prop.resW == 'auto' and autoResW(prop) or prop.resW or 1920
    local resW = math.floor(baseW * (scale or 1.0))
    local resH = (prop.resH and math.floor(prop.resH * (scale or 1.0)))
        or (prop.screen and math.floor(resW * prop.screen.height / prop.screen.width + 0.5))
        or 960
    local txdName = ('shift_fruitos_rt_%d'):format(serial)
    local texName = ('shift_fruitos_rttex_%d'):format(serial)
    -- prop.uv = { u0, v0, u1, v1 }: delen av teksturen skjermflaten bruker.
    -- resW/resH er den synlige flaten; DUI-en dekker hele teksturen.
    local uv = prop.uv or { 0.0, 0.0, 1.0, 1.0 }
    local duiW = math.floor(resW / (uv[3] - uv[1]) + 0.5)
    local duiH = math.floor(resH / (uv[4] - uv[2]) + 0.5)
    local url = ('nui://%s/html/os.html?resource=%s'):format(resourceName, resourceName)
    if prop.uv then url = url .. ('&uv=%s,%s,%s,%s'):format(uv[1], uv[2], uv[3], uv[4]) end
    local inset = prop.inset
    if inset then url = url .. ('&inset=%s,%s,%s,%s'):format(inset[1] or 0, inset[2] or 0, inset[3] or 0, inset[4] or 0) end
    -- prop.display = { gain, offset }: skjermen lyses opp av lyset i rommet
    -- (ikke ren selvlysende flate). Fargene justeres ned så de ser riktige ut.
    local display = prop.display
    if display then
        local off = display.offset or 0
        if type(off) == 'table' then off = table.concat({ off[1] or 0, off[2] or 0, off[3] or 0 }, ',') end
        url = url .. ('&gain=%s&offset=%s'):format(display.gain or 1.0, off)
    end
    local dui = CreateDui(url, duiW, duiH)
    if not dui then return false end
    CreateRuntimeTextureFromDuiHandle(CreateRuntimeTxd(txdName), texName, GetDuiHandle(dui))
    screen.dui, screen.ready, screen.queue = dui, false, {}
    screen.resW, screen.resH, screen.txd, screen.tex = resW, resH, txdName, texName
    screen.duiW, screen.duiH, screen.uv = duiW, duiH, uv
    return true
end

-- Legger skrivebordet på skjermteksturen (txd = ordboken som skal byttes).
local function showScreenOn(txd, txn)
    if not screen.dui then return end
    -- Ventebildet kan ligge på samme tekstur (samme «_on»-kopi). Det får stå til
    -- skrivebordet er klart (osReady), så skjermen ikke blinker til propens
    -- originalbilde mens skrivebordet starter. Se showDesktopOverIdle.
    RequestStreamedTextureDict(txd, false)
    screen.requested[txd] = true
    screen.replaced[#screen.replaced + 1] = { txd = txd, txn = txn }
    if IdleIsApplied and IdleIsApplied() then
        if not screen.waitIdle then
            screen.waitIdle = true
            local serial = screen.serial
            -- Reserve: kommer ikke osReady, byttes det likevel etter 3 s
            SetTimeout(3000, function()
                if screen.serial == serial and screen.waitIdle and ShowDesktopOverIdle then ShowDesktopOverIdle() end
            end)
        end
        return
    end
    AddReplaceTexture(txd, txn, screen.txd, screen.tex)

    -- Nye streamede YTD-er er ikke nødvendigvis ferdig lastet når modellen
    -- dukker opp. Påfør byttet på nytt straks ordboken faktisk er tilgjengelig.
    local serial, runtimeTxd, runtimeTex = screen.serial, screen.txd, screen.tex
    CreateThread(function()
        local deadline = GetGameTimer() + 3000
        while screen.serial == serial and not HasStreamedTextureDictLoaded(txd) and GetGameTimer() < deadline do Wait(0) end
        if screen.serial == serial and screen.dui and not screen.waitIdle and HasStreamedTextureDictLoaded(txd) then
            AddReplaceTexture(txd, txn, runtimeTxd, runtimeTex)
        end
    end)
end

-- Enkelte omdøpte GTA-modeller beholder den opprinnelige teksturordboken i
-- shaderen. Legg DUI-en på både den registrerte YTD-en og eventuelle aliaser.
local function showPropScreen(prop, active)
    local seen = {}
    local function replace(txd)
        if type(txd) ~= 'string' or txd == '' or seen[txd] then return end
        seen[txd] = true
        showScreenOn(txd, prop.txn)
    end
    replace(active and (prop.activeTxd or prop.activeModel) or prop.txd)
    for _, txd in ipairs(prop.txdAliases or {}) do replace(txd) end
end

-- Skrivebordet er klart: ta av ventebildet og legg skrivebordet på i samme frame.
function ShowDesktopOverIdle()
    if not screen.waitIdle then return end
    screen.waitIdle = false
    if ClearIdleReplace then ClearIdleReplace() end
    if not screen.dui then return end
    for _, entry in ipairs(screen.replaced) do
        AddReplaceTexture(entry.txd, entry.txn, screen.txd, screen.tex)
    end
end

RegisterNUICallback('osReady', function(_, cb)
    screen.ready = true
    -- Litt tid til at skrivebordet faktisk er tegnet før byttet
    SetTimeout(150, ShowDesktopOverIdle)
    local queued = screen.queue
    screen.queue = {}
    for _, message in ipairs(queued) do sendScreen(message) end
    sendScreen({ type = 'light', level = nightLight() })
    cb('ok')
end)

-- Maskinen som brukes byttes til propens «_on»-kopi (prop.activeModel), som
-- har egen teksturordbok. Da vises skrivebordet bare på den ene skjermen,
-- ikke på alle andre av samme modell.
local warnedActive = {}
local function spawnActiveCopy(entity, prop)
    if not prop.activeModel then return nil end
    local model = joaat(prop.activeModel)
    if not IsModelInCdimage(model) then
        if not warnedActive[model] then
            warnedActive[model] = true
            print(('[shift_fruitos] %s finnes ikke (shift_props/stream/fruitos). Skrivebordet vises da på alle %s.'):format(prop.activeModel, prop.model))
        end
        return nil
    end
    if not loadModel(model, 3000) or not DoesEntityExist(entity) then return nil end
    local c = GetEntityCoords(entity)
    local r = GetEntityRotation(entity, 2)
    local copy = CreateObjectNoOffset(model, c.x, c.y, c.z, false, false, false)
    SetEntityRotation(copy, r.x, r.y, r.z, 2, false)
    SetEntityCoordsNoOffset(copy, c.x, c.y, c.z, false, false, false)
    FreezeEntityPosition(copy, true)
    SetEntityCollision(copy, false, false)
    SetModelAsNoLongerNeeded(model)
    SetEntityVisible(entity, false, false)
    return copy
end

local function removeActiveCopy(current)
    if current.active and DoesEntityExist(current.active) then DeleteEntity(current.active) end
    -- Står ventebildets kopi på samme maskin, skal originalen forbli skjult
    -- (ellers vises begge oppå hverandre og skjermen blinker).
    if current.active and current.entity and DoesEntityExist(current.entity)
        and not (IdleHidesEntity and IdleHidesEntity(current.entity)) then
        SetEntityVisible(current.entity, true, false)
    end
    current.active = nil
end

-- Slutter å speile (tilskuer). Egen økt har egen skjerm og røres ikke.
local function stopMirror()
    if not mirror then return end
    local current = mirror
    mirror = nil
    if not session then destroyScreen() end
    removeActiveCopy(current)
end

-- Eieren sender input til tilskuerne bare når noen ser på. Musa sendes maks
-- 10 ganger i sekundet; før klikk sendes siste posisjon, så klikket treffer.
local lastShare, pendingMove = 0, nil
local function shareInput(kind, a, b)
    if viewerCount <= 0 then pendingMove = nil return end
    local now = GetGameTimer()
    if kind == 'move' then
        if now - lastShare < 100 then pendingMove = { a, b } return end
        lastShare, pendingMove = now, nil
        TriggerServerEvent('shift_fruitos:input', 'move', a, b)
        return
    end
    if pendingMove then
        TriggerServerEvent('shift_fruitos:input', 'move', pendingMove[1], pendingMove[2])
        lastShare, pendingMove = now, nil
    end
    TriggerServerEvent('shift_fruitos:input', kind, a, b)
end

-- ---------------------------------------------------------------------------
-- Tilgang på klienten (bare for hvilke ikoner som vises; appene sikrer selv
-- sine handlinger på serveren)
-- ---------------------------------------------------------------------------
local function playerJob()
    local data = exports.qbx_core:GetPlayerData() or {}
    local job = data.job or {}
    local grade = type(job.grade) == 'table' and (job.grade.level or 0) or (job.grade or 0)
    return job.name, grade, data
end

-- Alle ser alle appene på maskinen. De som ikke jobber der (AppAllowed)
-- får appen uten adresse og med locked = true: FruitOS viser da en innlogging
-- i stedet, og appen lastes aldri. Serveren sjekker det samme (PlayerHasApp).
local function buildBoot(machine)
    local profile = Config.Machines[machine.profile] or {}
    local jobName, grade = playerJob()
    local list = {}
    for _, entry in ipairs(ProfileAppList(profile)) do
        local id = entry.id
        local params = entry.params or {}
        local app = apps[id]
        if app then
            local allowed = AppAllowed(profile, entry, jobName, grade) and JobMatches(app.jobs, jobName, grade)
            local url
            if allowed then
                local query = {}
                for key, value in pairs(params) do query[#query + 1] = ('%s=%s'):format(key, tostring(value)) end
                url = app.url .. (app.url:find('?', 1, true) and '&' or '?') .. 'fruitos=1' .. (#query > 0 and ('&' .. table.concat(query, '&')) or '')
            end
            list[#list + 1] = {
                id = app.id, label = app.label, icon = app.icon, color = app.color, url = url, locked = not allowed or nil,
                login = not allowed and app.login or nil,
                width = app.width, height = app.height, designWidth = app.designWidth, designHeight = app.designHeight,
                params = allowed and params or {}
            }
        end
    end
    local _, _, data = playerJob()
    local info = data.charinfo or {}
    -- autostart = { id, fullscreen }: åpnes ved oppstart hvis maskinen har appen.
    -- Maskinoppsettets autostart går foran propens, så samme tablett kan åpne
    -- bilutleie ett sted og bilkjøp et annet.
    local prop = Config.Props[machine.prop] or {}
    local autostart
    local candidates = { profile.autostart, prop.autostart }
    for i = 1, 2 do
        local wanted = candidates[i]
        if autostart then break end
        if type(wanted) == 'table' then
            for _, app in ipairs(list) do
                if app.id == wanted.id then autostart = wanted break end
            end
        end
    end
    return {
        machine = { id = machine.id, label = machine.label or profile.label or 'FruitOS' },
        autostart = autostart,
        -- kiosk: appen fyller hele skjermen uten menylinje, dokk og vindusramme
        -- (autostart = { id, kiosk = true }). Egen verdi, så tilskuerne også får den.
        kiosk = autostart and autostart.kiosk and autostart.id or nil,
        apps = list,
        -- Mappene er de ansattes dokumenter.
        folders = JobMatches(profile.job, jobName, grade) and profile.folders or {},
        theme = GetResourceKvpString('shift_fruitos_theme') or Config.DefaultTheme,
        wallpaper = GetResourceKvpString('shift_fruitos_wallpaper') or Config.DefaultWallpaper,
        wallpapers = Config.Wallpapers,
        user = ((info.firstname or '') .. ' ' .. (info.lastname or '')):gsub('^%s+', ''):gsub('%s+$', '')
    }
end

-- ---------------------------------------------------------------------------
-- Kamera
-- ---------------------------------------------------------------------------
local function axisVector(entity, axis)
    local right, forward = GetEntityMatrix(entity)
    if axis == 'auto' then
        -- Siden spilleren står på (man bruker maskinen forfra): velg den av
        -- propens fire sider som peker mest mot spilleren.
        local toPlayer = GetEntityCoords(cache.ped) - GetEntityCoords(entity)
        local best, bestDot = forward, -math.huge
        for _, dir in ipairs({ forward, -forward, right, -right }) do
            local d = dir.x * toPlayer.x + dir.y * toPlayer.y
            if d > bestDot then best, bestDot = dir, d end
        end
        return best
    end
    if axis == 'left' then return -right end
    if axis == 'right' then return right end
    if axis == 'back' then return -forward end
    return forward
end

local CAMERA_EASE = 700

local function startCamera(entity, propConfig)
    local cfg = propConfig.camera or {}
    local normal = axisVector(entity, cfg.axis or 'forward')
    local len = #normal
    if len > 0.0001 then normal = normal / len end
    local fov = cfg.fov or 40.0
    local s = propConfig.screen
    local camPos, target
    if s then
        -- screen.tilt: hvor mange grader skjermen heller bakover fra loddrett
        -- (f.eks. en pult/infotablett). Kameraet står da vinkelrett på flaten
        -- og ser ned på den.
        if s.tilt then
            local t = math.rad(s.tilt)
            normal = normal * math.cos(t) + vec3(0.0, 0.0, math.sin(t))
        end
        -- Avstanden regnes ut så hele skjermflaten fyller bildet, uansett
        -- skjermstørrelse og spillerens bildeformat (fov er loddrett i GTA).
        local c = s.center or vec3(0.0, 0.0, 0.0)
        target = GetOffsetFromEntityInWorldCoords(entity, c.x, c.y, c.z)
        local halfV = math.rad(fov) / 2
        local halfH = math.atan(math.tan(halfV) * GetAspectRatio(false))
        local dist = math.max((s.height / 2) / math.tan(halfV), (s.width / 2) / math.tan(halfH))
        camPos = target + normal * dist * (cfg.margin or 1.04)
    else
        camPos = GetEntityCoords(entity) + normal * (cfg.distance or 0.5) + vec3(0.0, 0.0, cfg.height or 0.2)
    end
    local cam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    SetCamCoord(cam, camPos.x, camPos.y, camPos.z)
    if target then
        PointCamAtCoord(cam, target.x, target.y, target.z)
    else
        PointCamAtEntity(cam, entity, 0.0, 0.0, cfg.targetHeight or 0.15, true)
    end
    SetCamFov(cam, fov)
    -- Ingen dybdeskarphet eller bevegelsesuskarphet: skjermen står helt inntil
    -- kameraet og skal være skarp.
    SetCamDofStrength(cam, 0.0)
    SetCamUseShallowDofMode(cam, false)
    SetCamNearDof(cam, 0.0)
    SetCamFarDof(cam, 1000.0)
    SetCamDofFnumberOfLens(cam, 64.0)
    SetCamMotionBlurStrength(cam, 0.0)
    RenderScriptCams(true, true, CAMERA_EASE, true, true)
    return cam
end

local function stopCamera(cam)
    if not cam then return end
    RenderScriptCams(false, true, 500, true, true)
    DestroyCam(cam, false)
end

-- ---------------------------------------------------------------------------
-- Egen økt
-- ---------------------------------------------------------------------------
-- Skrive-emoten (/e type3 i scully_emotemenu) mens man bruker maskinen.
local TYPING_EMOTE = 'type3'

local function startTyping(entity)
    local ped = cache.ped
    local from, to = GetEntityCoords(ped), GetEntityCoords(entity)
    SetEntityHeading(ped, GetHeadingFromVector_2d(to.x - from.x, to.y - from.y))
    if GetResourceState('scully_emotemenu') == 'started' then
        pcall(function() exports.scully_emotemenu:playEmoteByCommand(TYPING_EMOTE) end)
    else
        lib.requestAnimDict('mp_prison_break')
        TaskPlayAnim(ped, 'mp_prison_break', 'hack_loop', 8.0, -8.0, -1, 49, 0.0, false, false, false)
    end
end

local function stopTyping()
    if GetResourceState('scully_emotemenu') == 'started' then
        pcall(function() exports.scully_emotemenu:cancelEmote() end)
    else
        StopAnimTask(cache.ped, 'mp_prison_break', 'hack_loop', 2.0)
    end
end

-- Tastebaren nede i høyre hjørne (html/hints, samme stil som shift_vehiclehints).
local HINTS = {
    { keys = { 'mouse' }, label = 'Velg' },
    { keys = { 'wheel' }, label = 'Bla' },
    { keys = { 'ESC' }, label = 'Lukk' },
}
local function setHints(show)
    SendNUIMessage({ action = 'hints', show = show, hints = HINTS })
end

local function closeSession()
    if not session then return end
    local current = session
    session = nil
    viewerCount = 0
    SetNuiFocusKeepInput(false)
    SetNuiFocus(false, false)
    LocalPlayer.state:set('invBusy', false, true)
    SendNUIMessage({ action = 'capture', enabled = false })
    setHints(false)
    -- Skrivebordet forsvinner med en gang; kameraet glir tilbake til den
    -- vanlige skjermen.
    destroyScreen()
    removeActiveCopy(current)
    stopCamera(current.camera)
    stopTyping()
    pcall(function() exports.ox_target:disableTargeting(false) end)
    TriggerServerEvent('shift_fruitos:close')
    TriggerEvent('shift_fruitos:closed', current.machineId)
end

-- Tråden lever bare mens økten varer: mus, klikk og at man ikke går fra maskinen.
local function runSession(current)
    CreateThread(function()
        local c = current.cursor
        local mc = current.machine.coords
        local maxDist = (Config.UseDistance + 3.0) ^ 2
        local frame = 0
        while session == current do
            DisableAllControlActions(0)
            DisableAllControlActions(1)
            DisableAllControlActions(2)
            -- Tale skal virke ved maskinen: 249 = INPUT_PUSH_TO_TALK (nærtale, og
            -- pma-voice sin radio trykker den samme kontrollen).
            EnableControlAction(0, 249, true)
            EnableControlAction(1, 249, true)
            EnableControlAction(2, 249, true)
            SetEntityLocallyInvisible(cache.ped)

            if screen.dui then
                -- Spillets markørposisjon (INPUT_CURSOR_X/Y) følger Windows-musa med
                -- spillerens egen hastighet. Hele spillskjermen tilsvarer skjermflaten,
                -- siden kameraet rammer inn skjermen. Faller tilbake til bevegelse
                -- (INPUT_LOOK) hvis markøren ikke rapporteres.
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
                        c.u = math.max(0.0, math.min(1.0, c.u + dx * Config.CursorSensitivity))
                        c.v = math.max(0.0, math.min(1.0, c.v + dy * Config.CursorSensitivity * current.aspect))
                        moved = true
                    end
                end
                if moved then
                    screenMouseMove(c.u, c.v)
                    shareInput('move', c.u, c.v)
                elseif pendingMove and GetGameTimer() - lastShare >= 100 then
                    shareInput('move', pendingMove[1], pendingMove[2])
                end
                if IsDisabledControlJustPressed(0, 24) then
                    SendDuiMouseDown(screen.dui, 'left')
                    shareInput('down')
                elseif IsDisabledControlJustReleased(0, 24) then
                    SendDuiMouseUp(screen.dui, 'left')
                    shareInput('up')
                end
                if IsDisabledControlJustPressed(0, 241) then
                    SendDuiMouseWheel(screen.dui, 120, 0)
                    shareInput('wheel', 120)
                elseif IsDisabledControlJustPressed(0, 242) then
                    SendDuiMouseWheel(screen.dui, -120, 0)
                    shareInput('wheel', -120)
                end
            end

            -- Flyttet bort (ragdoll, teleport o.l.): sjekkes et par ganger i sekundet.
            frame = frame + 1
            if frame >= 30 then
                frame = 0
                local pos = GetEntityCoords(cache.ped)
                if distSq(current.machine, pos.x, pos.y, pos.z) > maxDist then closeSession() end
            end
            Wait(0)
        end
    end)
end

local function openMachine(machineId)
    if session or placing then return end
    local machine = machines[machineId]
    local entity = spawned[machineId]
    local propConfig = machine and Config.Props[machine.prop]
    if not propConfig or not entity or not DoesEntityExist(entity) then return end

    -- Passordlåst bærbar laptop: passordet spørres om før økten starter.
    local password
    if machine.locked then
        local input = lib.inputDialog(machine.label or 'Laptop', {
            { type = 'input', label = 'Passord', password = true, required = true, icon = 'lock' }
        })
        if not input then return end
        password = input[1]
    end
    local result = lib.callback.await('shift_fruitos:open', false, machineId, password)
    if not result or not result.ok then
        lib.notify({ type = 'error', description = result and result.message or 'Kunne ikke starte maskinen.' })
        return
    end
    if session or not DoesEntityExist(entity) then
        TriggerServerEvent('shift_fruitos:close')
        return
    end
    stopMirror()
    if not createScreen(propConfig) then
        TriggerServerEvent('shift_fruitos:close')
        lib.notify({ type = 'error', description = 'Skjermen kunne ikke startes.' })
        return
    end

    local active = spawnActiveCopy(entity, propConfig)
    local boot = buildBoot(machine)
    local current = {
        machineId = machineId,
        machine = machine,
        profile = machine.profile,
        entity = entity,
        active = active,
        camera = startCamera(entity, propConfig),
        boot = boot,
        cursor = { u = 0.5, v = 0.5 },
        -- Skjermen er bredere enn høy; samme musebevegelse skal flytte pekeren
        -- like langt vannrett og loddrett.
        aspect = screen.resW / screen.resH
    }
    session = current
    viewerCount = 0
    sendScreen({ type = 'boot', data = boot })
    -- Tilskuere som kommer bort til maskinen får samme skrivebord.
    TriggerServerEvent('shift_fruitos:shareBoot', boot)

    if active then
        showPropScreen(propConfig, true)
    else
        -- Props uten egen «_on»-kopi deler teksturen med alle kopier av
        -- modellen. Skrivebordet legges på først når kameraet er framme, så
        -- andre skjermer i rommet ikke blinker med under overgangen.
        local serial = screen.serial
        SetTimeout(CAMERA_EASE - 50, function()
            if session == current and screen.serial == serial then showPropScreen(propConfig, false) end
        end)
    end

    -- Andre spillere ser at man skriver; figuren skjules bare i eget kamera.
    startTyping(entity)
    pcall(function() exports.ox_target:disableTargeting(true) end)
    -- Tastaturet går til den usynlige NUI-siden, men UTEN NUI-peker: FiveM
    -- tegner sin egen peker som ikke kan skjules med CSS. Musa leses i stedet
    -- fra spillet (runSession) og styrer pekeren som tegnes på skjermen.
    SetNuiFocus(true, false)
    SetNuiFocusKeepInput(true)
    -- ox_inventory m.fl. skal ikke reagere på tastene man skriver.
    LocalPlayer.state:set('invBusy', true, true)
    SendNUIMessage({ action = 'capture', enabled = true })
    -- Profiler med `hints = false` (f.eks. bilutleie-kiosken, som har egen
    -- tastebar inne på skjermen) får ikke baren nede i hjørnet.
    if (Config.Machines[machine.profile] or {}).hints ~= false then setHints(true) end
    screenMouseMove(0.5, 0.5)
    runSession(current)
    TriggerEvent('shift_fruitos:opened', machineId, machine.profile)
end

-- Fra ox_target (valget har machineId).
AddEventHandler('shift_fruitos:use', function(data)
    local id = type(data) == 'table' and tonumber(data.machineId)
    if not id or not targeted[id] then return end
    CreateThread(function() openMachine(id) end)
end)

exports('GetActiveSession', function()
    if session then return { machineId = session.machineId, profile = session.profile, owner = true } end
    if mirror then return { machineId = mirror.machineId, owner = false } end
    return nil
end)

-- viewersOnly = true: bare til tilskuerne (f.eks. når en app sender tilstanden
-- sin på nytt fordi noen kom bort til maskinen).
exports('SendAppMessage', function(appId, message, viewersOnly)
    if not session then return false end
    if not viewersOnly then sendScreen({ type = 'app', app = appId, data = message }) end
    if viewerCount > 0 then TriggerServerEvent('shift_fruitos:appMessage', appId, message) end
    return true
end)

-- ---------------------------------------------------------------------------
-- Input fra keys.html (usynlig NUI over hele skjermen)
-- ---------------------------------------------------------------------------
RegisterNUICallback('input', function(data, cb)
    cb('ok')
    if not session or not screen.dui or type(data) ~= 'table' then return end
    if data.kind == 'key' and type(data.key) == 'string' then
        local key = { key = data.key, shift = data.shift == true, ctrl = data.ctrl == true }
        sendScreen({ type = 'key', data = key })
        shareInput('key', key)
    end
end)

-- Vinduene hos eieren (sendes av skrivebordet bare mens noen ser på).
RegisterNUICallback('snapshot', function(data, cb)
    cb('ok')
    if session and viewerCount > 0 and type(data) == 'table' then
        TriggerServerEvent('shift_fruitos:snapshot', data)
    end
end)

-- ---------------------------------------------------------------------------
-- Speiling
-- ---------------------------------------------------------------------------
-- Eier: så mange ser på nå. Fra 0 skrus vindu-deling på i skrivebordet, og
-- apper får beskjed (shift_fruitos:mirrorJoin) så de kan sende tilstanden sin.
RegisterNetEvent('shift_fruitos:viewers', function(count)
    if not session then return end
    local before = viewerCount
    viewerCount = tonumber(count) or 0
    if (before > 0) ~= (viewerCount > 0) then sendScreen({ type = 'mirrorWatch', on = viewerCount > 0 }) end
    if viewerCount > before then TriggerEvent('shift_fruitos:mirrorJoin', session.machineId) end
end)

-- Tilskuer: står ved en maskin som er i bruk.
RegisterNetEvent('shift_fruitos:mirrorOpen', function(machineId, boot, snapshot)
    if session or placing or type(boot) ~= 'table' then return end
    if mirror then
        if mirror.machineId == machineId then return end
        stopMirror()
    end
    local machine = machines[machineId]
    local prop = machine and Config.Props[machine.prop]
    local entity = spawned[machineId]
    if not prop or not entity or not DoesEntityExist(entity) then return end
    local current = { machineId = machineId, entity = entity }
    mirror = current
    CreateThread(function()
        if mirror ~= current or session then return end
        if not createScreen(prop, Config.MirrorScale) then mirror = nil return end
        current.active = spawnActiveCopy(entity, prop)
        -- Stoppet mens modellen lastet (gått bort, eller satt seg ved en maskin selv).
        if mirror ~= current then removeActiveCopy(current) return end
        boot.mirror = true
        sendScreen({ type = 'boot', data = boot, quiet = true })
        if type(snapshot) == 'table' then sendScreen({ type = 'snapshot', data = snapshot }) end
        showPropScreen(prop, current.active ~= nil)
    end)
end)

RegisterNetEvent('shift_fruitos:mirrorInput', function(machineId, kind, a, b)
    if session or not mirror or mirror.machineId ~= machineId or not screen.dui then return end
    if kind == 'move' then
        screenMouseMove(a, b)
    elseif kind == 'down' then
        SendDuiMouseDown(screen.dui, 'left')
    elseif kind == 'up' then
        SendDuiMouseUp(screen.dui, 'left')
    elseif kind == 'wheel' then
        SendDuiMouseWheel(screen.dui, tonumber(a) or 0, 0)
    elseif kind == 'key' and type(a) == 'table' then
        sendScreen({ type = 'key', data = a })
    end
end)

RegisterNetEvent('shift_fruitos:mirrorSnapshot', function(machineId, snapshot)
    if session or not mirror or mirror.machineId ~= machineId or type(snapshot) ~= 'table' then return end
    sendScreen({ type = 'snapshot', data = snapshot })
end)

RegisterNetEvent('shift_fruitos:mirrorApp', function(machineId, appId, message)
    if session or not mirror or mirror.machineId ~= machineId then return end
    sendScreen({ type = 'app', app = appId, data = message })
end)

RegisterNetEvent('shift_fruitos:mirrorClose', function(machineId)
    if mirror and mirror.machineId == machineId then stopMirror() end
end)

-- Fra skrivebordet (DUI)
RegisterNUICallback('close', function(_, cb)
    cb('ok')
    closeSession()
end)

RegisterNUICallback('setPrefs', function(data, cb)
    cb('ok')
    if not session or type(data) ~= 'table' then return end
    if data.theme == 'light' or data.theme == 'dark' then SetResourceKvp('shift_fruitos_theme', data.theme) end
    for _, name in ipairs(Config.Wallpapers) do
        if data.wallpaper == name then SetResourceKvp('shift_fruitos_wallpaper', name) end
    end
end)

RegisterNUICallback('appOpened', function(data, cb)
    cb('ok')
    if not session or type(data) ~= 'table' then return end
    TriggerEvent('shift_fruitos:appOpened', data.app, data.params or {}, session.machineId, session.profile)
end)

RegisterNUICallback('appClosed', function(data, cb)
    cb('ok')
    if not session or type(data) ~= 'table' then return end
    TriggerEvent('shift_fruitos:appClosed', data.app, session.machineId)
end)

-- Spill (iframes fra denne ressursen)
RegisterNUICallback('getScores', function(data, cb)
    cb(lib.callback.await('shift_fruitos:getScores', false, data and data.game) or {})
end)

RegisterNUICallback('submitScore', function(data, cb)
    if not session then cb({}) return end
    cb(lib.callback.await('shift_fruitos:submitScore', false, data and data.game, data and data.score) or {})
end)

-- ---------------------------------------------------------------------------
-- Props i verden
-- ---------------------------------------------------------------------------
local function removeTarget(id)
    local t = targeted[id]
    if not t then return end
    targeted[id] = nil
    if type(t) == 'number' then
        pcall(function() exports.ox_target:removeZone(t) end)
        return
    end
    local entity = spawned[id]
    if entity then pcall(function() exports.ox_target:removeLocalEntity(entity) end) end
end

local function addTarget(id)
    local entity, info = spawned[id], spawnInfo[id]
    if targeted[id] or not entity or not info then return end
    local machine = machines[id]
    local prop = machine and Config.Props[machine.prop]
    local s = prop and prop.screen
    if s and s.center then
        -- Skjermer: en liten kule midt på skjermflaten, så sirkelen til
        -- ox_target står midt på skjermen (på selve propen havner den nede
        -- ved foten, der modellens origo er).
        -- prop.targetDrop: flytter sirkelen ned (meter) i forhold til skjermmidten.
        local c = GetOffsetFromEntityInWorldCoords(entity, s.center.x, s.center.y, s.center.z - (prop.targetDrop or 0.0))
        -- prop.targetForward: flytter sirkelen ut fra skjermen, mot spilleren
        -- (valget legges til når man står foran maskinen).
        -- prop.targetRight: til høyre sett forfra (fra spilleren).
        if prop.targetForward or prop.targetRight then
            -- Fronten bestemmes én gang per maskin (siden spilleren står på
            -- første gang) og huskes i propens egne akser, så sirkelen står
            -- fast uansett hvor man går rundt pulten etterpå.
            if not machine.targetSide then
                local right, forward = GetEntityMatrix(entity)
                local best = axisVector(entity, (prop.camera and prop.camera.axis) or 'forward')
                local sides = { forward = forward, back = -forward, right = right, left = -right }
                for name, v in pairs(sides) do
                    if #(v - best) < 0.01 then machine.targetSide = name end
                end
                machine.targetSide = machine.targetSide or 'forward'
            end
            local n = axisVector(entity, machine.targetSide)
            local len = #n
            if len > 0.0001 then
                n = n / len
                c = c + n * (prop.targetForward or 0.0) + vec3(-n.y, n.x, 0.0) * (prop.targetRight or 0.0)
            end
        end
        local ok, zone = pcall(function()
            return exports.ox_target:addSphereZone({
                coords = c,
                radius = math.max(s.width or 0.4, s.height or 0.3) * 0.6,
                debug = false,
                options = info.option,
            })
        end)
        if ok and zone then targeted[id] = zone return end
    end
    targeted[id] = pcall(function() exports.ox_target:addLocalEntity(entity, info.option) end) or nil
end

-- ox_target mister valgene når den startes på nytt; de legges til igjen.
AddEventHandler('onClientResourceStart', function(res)
    if res == 'ox_target' then targeted = {} end
end)

-- USB-er i portene på bærbare laptoper: små props festet på siden av laptopen.
-- Lokale objekter hos hver spiller (ut fra machine.usb i synken).
local usbProps = {}   -- [maskin-id] = { objekt, … }

local function clearUsb(id)
    for _, obj in ipairs(usbProps[id] or {}) do
        if DoesEntityExist(obj) then DeleteEntity(obj) end
    end
    usbProps[id] = nil
end

local function attachUsb(id)
    clearUsb(id)
    local machine, entity = machines[id], spawned[id]
    if not machine or not machine.usb or #machine.usb == 0 or not entity or not DoesEntityExist(entity) then return end
    local min, max = GetModelDimensions(GetEntityModel(entity))
    -- Offsetene i config er fra midten av bunnen (samme som lagrede koordinater).
    local base = vec3((min.x + max.x) / 2, (min.y + max.y) / 2, min.z)
    local list = {}
    for _, usb in ipairs(machine.usb) do
        local def = Config.Portable.usb[usb.name]
        local spot = Config.Portable.portOffsets[usb.port]
        local model = def and joaat(def.model)
        if spot and model and IsModelInCdimage(model) and loadModel(model, 5000) then
            local obj = CreateObjectNoOffset(model, GetEntityCoords(entity), false, false, false)
            SetEntityCollision(obj, false, false)
            local p, r = base + spot.pos, spot.rot
            AttachEntityToEntity(obj, entity, 0, p.x, p.y, p.z, r.x, r.y, r.z, false, false, false, false, 2, true)
            SetModelAsNoLongerNeeded(model)
            list[#list + 1] = obj
        end
    end
    usbProps[id] = list
end

local function despawn(id)
    if mirror and mirror.machineId == id then stopMirror() end
    clearUsb(id)
    removeTarget(id)
    local entity = spawned[id]
    if entity then
        entityMachine[entity] = nil
        if DoesEntityExist(entity) then DeleteEntity(entity) end
    end
    spawned[id], spawnInfo[id] = nil, nil
end

-- Egne props finnes bare når .ytyp-filen er registrert (shift_props). Skriv
-- én tydelig melding i stedet for script-feil.
local missingWarned = {}
local startedAt = GetGameTimer()
local function modelExists(prop)
    if IsModelInCdimage(joaat(prop.model)) then return true end
    -- Rett etter start kan modellene ennå være på vei inn; spawn-løkka prøver
    -- igjen, så vi advarer bare hvis den fortsatt mangler.
    if not missingWarned[prop.model] and GetGameTimer() - startedAt > 15000 then
        missingWarned[prop.model] = true
        print(('[shift_fruitos] Modellen %s finnes ikke i spillet. Egne props ligger i shift_props (stream/fruitos): sjekk at den kjører, og koble til på nytt.'):format(prop.model))
    end
    return false
end

-- Lagrede koordinater = midten av bunnen på propen (bounding box), uansett hvor
-- modellens nullpunkt ligger. Da står propen på flaten man sikter på, og ved
-- erstatting havner den der originalen stod. prop.offset (valgfri) finjusterer
-- i propens egne akser.
local function applyPropOffset(entity, prop, coords, min, max)
    if not min then min, max = GetModelDimensions(GetEntityModel(entity)) end
    local o = prop.offset or vec3(0.0, 0.0, 0.0)
    SetEntityCoordsNoOffset(entity, coords.x, coords.y, coords.z, false, false, false)
    local p = GetOffsetFromEntityInWorldCoords(entity,
        -(min.x + max.x) / 2 + o.x, -(min.y + max.y) / 2 + o.y, -min.z + o.z)
    SetEntityCoordsNoOffset(entity, p.x, p.y, p.z, false, false, false)
end

-- Midten av bunnen på en prop i verden (entitet, eller MLO-prop fra listen).
local function propBaseCenter(target)
    local model = math.tointeger(target.model) or target.model
    if not IsModelInCdimage(model) then return vec3(target.x, target.y, target.z) end
    local min, max = GetModelDimensions(model)
    local cx, cy, bz = (min.x + max.x) / 2, (min.y + max.y) / 2, min.z
    if target.entity and DoesEntityExist(target.entity) then
        return GetOffsetFromEntityInWorldCoords(target.entity, cx, cy, bz)
    end
    local h = math.rad(target.heading or 0.0)
    return vec3(target.x + cx * math.cos(h) - cy * math.sin(h), target.y + cx * math.sin(h) + cy * math.cos(h), target.z + bz)
end

local function spawnMachine(machine)
    local prop = Config.Props[machine.prop]
    if not prop or not modelExists(prop) then return end
    local model = joaat(prop.model)
    if not loadModel(model, 10000) then return end
    -- Maskinen kan ha blitt fjernet eller satt ut mens modellen lastet.
    if machines[machine.id] ~= machine or spawned[machine.id] then return end
    local c = machine.coords
    local min, max = GetModelDimensions(model)
    -- NoOffset: CreateObject flytter propen ut fra modellens størrelse, så den
    -- ville ikke stått på nøyaktig de lagrede koordinatene.
    local entity = CreateObjectNoOffset(model, c.x, c.y, c.z, false, false, false)
    SetEntityHeading(entity, machine.heading or 0.0)
    applyPropOffset(entity, prop, c, min, max)
    FreezeEntityPosition(entity, true)
    SetModelAsNoLongerNeeded(model)
    spawned[machine.id] = entity
    entityMachine[entity] = machine.id
    -- Valget legges til ox_target bare når man står ved maskinen (se
    -- updateTargets), så ox_target slipper å sjekke avstanden selv.
    local options = {
        {
            name = 'shift_fruitos_use',
            label = 'Bruk',
            icon = 'fa-solid fa-display',
            distance = Config.UseDistance + 1.5,
            event = 'shift_fruitos:use',
            machineId = machine.id
        }
    }
    if machine.portable then
        local more = {
            { name = 'shift_fruitos_usb', label = 'USB-porter', icon = 'fa-brands fa-usb', event = 'shift_fruitos:ports' },
            { name = 'shift_fruitos_settings', label = 'Navn og passord', icon = 'fa-solid fa-lock', event = 'shift_fruitos:settings' },
            { name = 'shift_fruitos_pickup', label = 'Plukk opp', icon = 'fa-solid fa-hand', event = 'shift_fruitos:pickup' }
        }
        for _, o in ipairs(more) do
            o.distance = Config.UseDistance + 1.5
            o.machineId = machine.id
            options[#options + 1] = o
        end
    end
    spawnInfo[machine.id] = { min = min, max = max, option = options }
    attachUsb(machine.id)
end

RegisterNetEvent('shift_fruitos:sync', function(list, admin)
    isAdmin = admin == true
    local incoming = {}
    for _, machine in ipairs(list or {}) do incoming[machine.id] = machine end
    for id, old in pairs(machines) do
        local new = incoming[id]
        local changed = not new or new.prop ~= old.prop or new.heading ~= old.heading
            or new.coords.x ~= old.coords.x or new.coords.y ~= old.coords.y or new.coords.z ~= old.coords.z
        if changed then
            if session and session.machineId == id then closeSession() end
            despawn(id)
        else
            -- Uendret maskin: behold samme tabell, så spawnMachine kjenner den igjen.
            incoming[id] = old
            old.profile = new.profile
            old.label, old.locked = new.label, new.locked
            -- USB-ene kan settes inn og tas ut uten at laptopen settes ut på nytt.
            if json.encode(old.usb or {}) ~= json.encode(new.usb or {}) then
                old.usb = new.usb
                if spawned[id] then attachUsb(id) end
            end
        end
    end
    machines = incoming
end)

-- ---------------------------------------------------------------------------
-- Fjernede props i verden (/fjernprop). CreateModelHideExcludingScriptObjects
-- skjuler kartets kopi, men ikke props som scripts har satt ut; de skjules
-- direkte, men bare i nærheten av spilleren.
-- ---------------------------------------------------------------------------
local HIDE_RADIUS = 0.3
local HIDE_SWEEP_RANGE = 80.0
local hides = {}   -- [id] = { id, model, x, y, z, radius }
local hideSerial = 0

local function hideNear(entry, px, py, pz)
    local dx, dy, dz = entry.x - px, entry.y - py, entry.z - pz
    return dx * dx + dy * dy + dz * dz <= HIDE_SWEEP_RANGE * HIDE_SWEEP_RANGE
end

-- Objekter som finnes som entiteter (også de andre scripts har satt ut, som
-- modell-skjulingen ikke tar) skjules direkte. Våre egne maskiner røres ikke.
local function setObjectHidden(entry, hidden)
    local obj = GetClosestObjectOfType(entry.x, entry.y, entry.z, entry.radius or HIDE_RADIUS, entry.model, false, false, false)
    if obj == 0 or entityMachine[obj] then return end
    if hidden and IsEntityVisible(obj) then
        SetEntityVisible(obj, false, false)
        SetEntityCollision(obj, false, false)
    elseif not hidden then
        SetEntityVisible(obj, true, false)
        SetEntityCollision(obj, true, true)
    end
end

local function removeHide(id)
    local entry = hides[id]
    if not entry then return end
    RemoveModelHide(entry.x, entry.y, entry.z, entry.radius or HIDE_RADIUS, entry.model, false)
    -- Objekter langt unna er ikke skjult direkte (se sweepHides).
    local pos = GetEntityCoords(cache.ped)
    if hideNear(entry, pos.x, pos.y, pos.z) then setObjectHidden(entry, false) end
    hides[id] = nil
end

-- Endringer legges på noen få om gangen, så mange fjernede props ikke gir en
-- topp i én frame. En ny sync avbryter en som pågår (den regner ut resten).
RegisterNetEvent('shift_fruitos:removedSync', function(list)
    hideSerial = hideSerial + 1
    local serial = hideSerial
    local incoming = {}
    for _, entry in ipairs(list or {}) do incoming[entry.id] = entry end
    CreateThread(function()
        local count = 0
        for id in pairs(hides) do
            if not incoming[id] then removeHide(id) end
        end
        local pos = GetEntityCoords(cache.ped)
        for id, entry in pairs(incoming) do
            if hideSerial ~= serial then return end
            if not hides[id] then
                CreateModelHideExcludingScriptObjects(entry.x, entry.y, entry.z, entry.radius or HIDE_RADIUS, entry.model, true)
                hides[id] = entry
                if hideNear(entry, pos.x, pos.y, pos.z) then setObjectHidden(entry, true) end
                count = count + 1
                if count % 8 == 0 then Wait(0) end
            end
        end
    end)
end)

-- ---------------------------------------------------------------------------
-- Ventebilde (maskinoppsett med idle = { url = 'nui://…' }): skjermen viser
-- en egen side når ingen bruker maskinen, i stedet for propens vanlige bilde.
-- Bare når man er i nærheten (IDLE_RANGE), og aldri samtidig med en økt eller
-- speiling (de bruker samme skjermtekstur). Teksturbyttet gjelder alle kopier
-- av modellen hos spilleren, men bare så lenge man står nær en slik maskin.
-- ---------------------------------------------------------------------------
local IDLE_RANGE = 35.0
local idle = nil   -- { key, dui, txd, txn, runtimeTxd, runtimeTex, applied }

-- Ventebildet legges på propens teksturordbok og aliasene (som skrivebordet,
-- se showPropScreen): omdøpte GTA-modeller bruker ofte den gamle ordboken i shaderen.
local function idleApply()
    local all = true
    if idle.wantsCopy and not (idle.copy and DoesEntityExist(idle.copy))
        and idle.entity and DoesEntityExist(idle.entity) then
        idle.copy = spawnActiveCopy(idle.entity, idle.prop)
    end
    -- Maskinen vises som «_on»-kopien mens ventebildet står på (se updateIdle).
    -- En økt som slutter, gjør originalen synlig igjen; skjul den på nytt.
    if idle.copy and DoesEntityExist(idle.copy) and idle.entity and DoesEntityExist(idle.entity) then
        SetEntityVisible(idle.entity, false, false)
    end
    for _, txd in ipairs(idle.txds) do
        if HasStreamedTextureDictLoaded(txd) then
            AddReplaceTexture(txd, idle.txn, idle.runtimeTxd, idle.runtimeTex)
        else
            RequestStreamedTextureDict(txd, false)
            all = false
        end
    end
    -- Ferdig først når alle ordbøkene var lastet; ellers prøves det igjen neste runde.
    idle.applied, idle.appliedAt = all, GetGameTimer()
    return all
end

local function stopIdle()
    if not idle then return end
    if idle.applied then
        for _, txd in ipairs(idle.txds) do RemoveReplaceTexture(txd, idle.txn) end
    end
    if idle.dui then DestroyDui(idle.dui) end
    if idle.copy and DoesEntityExist(idle.copy) then DeleteEntity(idle.copy) end
    if idle.copy and not session and idle.entity and DoesEntityExist(idle.entity) then
        SetEntityVisible(idle.entity, true, false)
    end
    idle = nil
end

local function idleTarget(px, py, pz)
    local best, bestDist
    for id, machine in pairs(machines) do
        local profile = Config.Machines[machine.profile]
        local prop = Config.Props[machine.prop]
        if spawned[id] and profile and profile.idle and profile.idle.url and prop then
            local d = distSq(machine, px, py, pz)
            if d <= IDLE_RANGE * IDLE_RANGE and (not bestDist or d < bestDist) then best, bestDist = machine, d end
        end
    end
    return best
end

function IdleIsApplied()
    return idle ~= nil and idle.applied == true
end

-- Kalles når skrivebordet er klart til å ta over skjermen (ShowDesktopOverIdle).
function ClearIdleReplace()
    if not idle then return end
    if idle.applied then
        for _, txd in ipairs(idle.txds) do RemoveReplaceTexture(txd, idle.txn) end
        idle.applied = false
    end
    -- Økten/speilingen har sin egen «_on»-kopi. To like kopier oppå hverandre blinker,
    -- så ventebildets kopi tas bort (originalen holdes skjult av øktens kopi).
    if idle.copy then
        if DoesEntityExist(idle.copy) then DeleteEntity(idle.copy) end
        idle.copy = nil
    end
end

-- Kalles av destroyScreen når en økt/speiling slipper skjermen. closeSession og
-- stopMirror nullstiller session/mirror før destroyScreen, så ventebildet kommer
-- tilbake med en gang man går fra maskinen. Mens en økt starter (destroyScreen
-- kalles også da) skal det ikke legges på, ellers blinker det mot skrivebordet.
function ReapplyIdle()
    if not idle or session or mirror or screen.dui or not idle.dui then return end
    idleApply()
end

-- Brukes av removeActiveCopy: originalen skal forbli skjult under ventebildets kopi.
function IdleHidesEntity(entity)
    return idle ~= nil and idle.copy ~= nil and idle.entity == entity and DoesEntityExist(idle.copy)
end

local function updateIdle(px, py, pz)
    -- screen.dui finnes fra skrivebordet begynner å starte (før session er satt),
    -- så ventebildet holder seg unna hele oppstarten og ikke blinker mot det.
    if session or mirror or screen.dui then
        -- Skjermen eies av økten/speilingen nå. Ventebildet (DUI-en) beholdes,
        -- men legges på igjen når den er ferdig (den fjerner teksturbyttet).
        -- (showScreenOn tar ventebildet av, ReapplyIdle legger det på igjen.)
        return
    end
    local machine = idleTarget(px, py, pz)
    if not machine then stopIdle() return end
    local prop = Config.Props[machine.prop]
    local profile = Config.Machines[machine.profile]
    local key = machine.prop .. '|' .. profile.idle.url
    local entity = spawned[machine.id]
    local copyOk = not (idle and idle.wantsCopy) or idle.entity == entity
    if idle and idle.key == key and idle.machineId == machine.id and copyOk then
        -- Legges på når det trengs, og uansett med noen sekunders mellomrom:
        -- andre ting (økter, teksturordboken som lastes på nytt) kan ha fjernet byttet.
        -- Legges bare på når det mangler. Å legge det på igjen hele tiden fikk
        -- skjermen til å blinke mellom ventebildet og propens originalbilde.
        if not idle.applied or (idle.wantsCopy and not (idle.copy and DoesEntityExist(idle.copy))) then idleApply() end
        return
    end
    stopIdle()

    -- Samme mål som skrivebordet (uv/inset/fargejustering), fast oppløsning.
    local resW = profile.idle.width or 1280
    local resH = (prop.screen and math.floor(resW * prop.screen.height / prop.screen.width + 0.5)) or prop.resH or 720
    local uv = prop.uv or { 0.0, 0.0, 1.0, 1.0 }
    local duiW = math.floor(resW / (uv[3] - uv[1]) + 0.5)
    local duiH = math.floor(resH / (uv[4] - uv[2]) + 0.5)
    local url = profile.idle.url .. (profile.idle.url:find('?', 1, true) and '&' or '?') ..
        ('uv=%s,%s,%s,%s'):format(uv[1], uv[2], uv[3], uv[4]) .. ('&night=%s'):format(nightLight())
    local inset = prop.inset
    if inset then url = url .. ('&inset=%s,%s,%s,%s'):format(inset[1] or 0, inset[2] or 0, inset[3] or 0, inset[4] or 0) end
    local display = prop.display
    if display then
        local off = display.offset or 0
        if type(off) == 'table' then off = table.concat({ off[1] or 0, off[2] or 0, off[3] or 0 }, ',') end
        url = url .. ('&gain=%s&offset=%s'):format(display.gain or 1.0, off)
    end
    local dui = CreateDui(url, duiW, duiH)
    if not dui then return end
    local stamp = GetGameTimer()
    local runtimeTxd = 'shift_fruitos_idletxd_' .. stamp
    local runtimeTex = 'shift_fruitos_idletex_' .. stamp
    CreateRuntimeTextureFromDuiHandle(CreateRuntimeTxd(runtimeTxd), runtimeTex, GetDuiHandle(dui))
    local txd = prop.txd
    -- Props med «_on»-kopi (activeModel): maskinen vises som kopien, og ventebildet
    -- legges bare på kopiens egen ordbok. Da får bare denne ene skjermen ventebildet,
    -- ikke andre skjermer av samme modell (samme løsning som skrivebordet bruker).
    local copy
    if prop.activeModel and entity and DoesEntityExist(entity) then copy = spawnActiveCopy(entity, prop) end
    local txds, seen = {}, {}
    local function add(name)
        if type(name) ~= 'string' or name == '' or seen[name] then return end
        seen[name] = true
        txds[#txds + 1] = name
        RequestStreamedTextureDict(name, false)
    end
    if copy then
        add(prop.activeTxd or prop.activeModel)
    else
        add(txd)
        for _, alias in ipairs(prop.txdAliases or {}) do
            if alias ~= prop.activeModel and alias ~= prop.activeTxd then add(alias) end
        end
    end
    idle = { key = key, dui = dui, txd = txd, txds = txds, txn = prop.txn, runtimeTxd = runtimeTxd, runtimeTex = runtimeTex,
        applied = false, copy = copy, entity = entity, machineId = machine.id, prop = prop, wantsCopy = copy ~= nil,
        profile = machine.profile }
    -- Ressursen som eier ventebildet kan sende data til det (SendIdleMessage).
    TriggerEvent('shift_fruitos:idleCreated', machine.profile, profile.idle.url)
end

-- Oppsettet (maskinprofilen) til ventebildet som vises nå, eller nil.
exports('GetIdleProfile', function()
    return idle and idle.dui and idle.profile or nil
end)

-- Send en melding (tabell) til ventebildet som vises nå. Kommer som
-- window «message»-hendelse i siden.
exports('SendIdleMessage', function(message)
    if not idle or not idle.dui or type(message) ~= 'table' then return false end
    SendDuiMessage(idle.dui, json.encode(message))
    return true
end)

-- Dempingen sendes bare når den endres (eller til en ny skjerm). Sjekkes hvert 5. s;
-- siden glir over til ny verdi, så det ikke blir synlige hopp.
CreateThread(function()
    local sentScreen, sentIdle = {}, {}
    local function changed(sent, dui, level)
        return sent[1] ~= dui or not sent[2] or math.abs(sent[2] - level) >= 0.02
    end
    while true do
        Wait(5000)
        if (screen.dui and screen.ready) or (idle and idle.dui) then
            local level = nightLight()
            if screen.dui and screen.ready and changed(sentScreen, screen.dui, level) then
                sendScreen({ type = 'light', level = level })
                sentScreen = { screen.dui, level }
            end
            if idle and idle.dui and changed(sentIdle, idle.dui, level) then
                SendDuiMessage(idle.dui, json.encode({ type = 'light', level = level }))
                sentIdle = { idle.dui, level }
            end
        end
    end
end)

-- ---------------------------------------------------------------------------
-- Verdensløkka: setter ut/fjerner props, legger til ox_target-valget når man
-- står ved en maskin og skjuler props andre scripts setter ut. Kjører ofte
-- bare når en maskin er like i nærheten.
-- ---------------------------------------------------------------------------
local TARGET_NEAR = 4.0   -- meter (til propens nullpunkt) før kantavstanden sjekkes

local function updateSpawns(px, py, pz)
    local inSq = Config.SpawnDistance * Config.SpawnDistance
    local outSq = (Config.SpawnDistance + 15.0) ^ 2
    local toSpawn = {}
    for id, machine in pairs(machines) do
        local d = distSq(machine, px, py, pz)
        if spawned[id] then
            if d > outSq and not (session and session.machineId == id) then despawn(id) end
        elseif d <= inSq then
            toSpawn[#toSpawn + 1] = { machine = machine, d = d }
        end
    end
    if #toSpawn == 0 then return end
    -- Nærmeste først, én per frame.
    table.sort(toSpawn, function(a, b) return a.d < b.d end)
    for i = 1, #toSpawn do
        local machine = toSpawn[i].machine
        if machines[machine.id] == machine and not spawned[machine.id] then
            spawnMachine(machine)
            Wait(0)
        end
    end
end

local function updateTargets(px, py, pz)
    local near = false
    local useDistance = Config.UseDistance
    for id in pairs(spawned) do
        local machine = machines[id]
        if machine and distSq(machine, px, py, pz) <= TARGET_NEAR * TARGET_NEAR then
            near = true
            local d = distanceToProp(id)
            if d <= useDistance then
                addTarget(id)
            elseif d > useDistance + 0.15 then
                removeTarget(id)
            end
        elseif targeted[id] then
            removeTarget(id)
        end
    end
    return near
end

local function sweepHides(px, py, pz)
    -- Listen lages først: hides kan endres mens vi venter mellom omgangene.
    local list = {}
    for _, entry in pairs(hides) do
        if hideNear(entry, px, py, pz) then list[#list + 1] = entry end
    end
    for i = 1, #list do
        if hides[list[i].id] then setObjectHidden(list[i], true) end
        if i % 8 == 0 then Wait(0) end
    end
end

CreateThread(function()
    TriggerServerEvent('shift_fruitos:requestSync')
    local nextSpawn, nextSweep, nextIdle = 0, 0, 0
    while true do
        local now = GetGameTimer()
        local pos = GetEntityCoords(cache.ped)
        local px, py, pz = pos.x, pos.y, pos.z
        if now >= nextSpawn then
            nextSpawn = now + 1000
            updateSpawns(px, py, pz)
        end
        local near = false
        if not session and not placing then near = updateTargets(px, py, pz) end
        -- Ventebildet: én gang i sekundet holder (økter legger det på igjen
        -- med en gang selv, se ReapplyIdle).
        if now >= nextIdle then
            nextIdle = now + 1000
            updateIdle(px, py, pz)
        end
        if now >= nextSweep then
            nextSweep = now + 2500
            sweepHides(px, py, pz)
        end
        Wait(near and 150 or 500)
    end
end)

-- ---------------------------------------------------------------------------
-- Admin: sikting for kommandoene. Trådkors midt på skjermen, markør der
-- strålen treffer og en boks rundt objektet som velges.
-- ---------------------------------------------------------------------------
local function aimRay(distance, ignore)
    local camPos = GetGameplayCamCoord()
    local rot = GetGameplayCamRot(2)
    local x, z = math.rad(rot.x), math.rad(rot.z)
    local dir = vec3(-math.sin(z) * math.abs(math.cos(x)), math.cos(z) * math.abs(math.cos(x)), math.sin(x))
    local dest = camPos + dir * distance
    -- Synkron stråle: svaret kommer samme frame, så markørene ikke blinker.
    local handle = StartExpensiveSynchronousShapeTestLosProbe(camPos.x, camPos.y, camPos.z, dest.x, dest.y, dest.z, 1 + 16, ignore or cache.ped, 7)
    local _, hit, coords, _, entity = GetShapeTestResult(handle)
    return hit == 1, coords, entity
end

local function drawCrosshair(r, g, b)
    DrawRect(0.5, 0.5, 0.014, 0.0034, 0, 0, 0, 150)
    DrawRect(0.5, 0.5, 0.0019, 0.025, 0, 0, 0, 150)
    DrawRect(0.5, 0.5, 0.012, 0.0018, r, g, b, 235)
    DrawRect(0.5, 0.5, 0.0010, 0.021, r, g, b, 235)
end

-- Siktesonen: liten kule der strålen treffer og en gjennomsiktig kule med
-- radius Config.AimRadius rundt.
local function drawHitMarker(coords, r, g, b)
    local radius = Config.AimRadius or 0.5
    DrawMarker(28, coords.x, coords.y, coords.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.035, 0.035, 0.035, r, g, b, 230, false, false, 2, false, nil, nil, false)
    DrawMarker(28, coords.x, coords.y, coords.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, radius, radius, radius, r, g, b, 45, false, false, 2, false, nil, nil, false)
end

-- Nærmeste objekt pick() godtar innenfor siktesonen.
local function objectInZone(coords, pick)
    local radius = Config.AimRadius or 0.5
    local best, bestValue, bestDist = nil, nil, radius
    for _, obj in ipairs(GetGamePool('CObject')) do
        local dist = #(GetEntityCoords(obj) - coords)
        if dist <= bestDist then
            local value = pick(obj)
            if value then best, bestValue, bestDist = obj, value, dist end
        end
    end
    return best, bestValue
end

local BOX_EDGES = { { 1, 2 }, { 2, 3 }, { 3, 4 }, { 4, 1 }, { 5, 6 }, { 6, 7 }, { 7, 8 }, { 8, 5 }, { 1, 5 }, { 2, 6 }, { 3, 7 }, { 4, 8 } }

local function drawEntityBox(entity, r, g, b)
    local min, max = GetModelDimensions(GetEntityModel(entity))
    local corners = {}
    for i, v in ipairs({
        { min.x, min.y, min.z }, { max.x, min.y, min.z }, { max.x, max.y, min.z }, { min.x, max.y, min.z },
        { min.x, min.y, max.z }, { max.x, min.y, max.z }, { max.x, max.y, max.z }, { min.x, max.y, max.z }
    }) do
        corners[i] = GetOffsetFromEntityInWorldCoords(entity, v[1], v[2], v[3])
    end
    for _, e in ipairs(BOX_EDGES) do
        local p1, p2 = corners[e[1]], corners[e[2]]
        DrawLine(p1.x, p1.y, p1.z, p2.x, p2.y, p2.z, r, g, b, 255)
    end
end

local function disableCombat()
    DisableControlAction(0, 24, true)   -- angrep
    DisableControlAction(0, 25, true)   -- sikte med våpen
    DisableControlAction(0, 140, true)  -- slag
    DisableControlAction(0, 141, true)
    DisableControlAction(0, 142, true)
end

-- Venter til man sikter på et objekt som pick() godtar og trykker E.
-- Returnerer det pick() ga for objektet, eller nil hvis man avbrøt.
-- Må kalles i en tråd.
local function aimSelect(prompt, color, pick)
    if placing or session then return nil end
    placing = { aiming = true }
    lib.showTextUI(prompt)
    local result, marked
    local zoneTarget, zoneValue, zoneAt, zoneTime = nil, nil, nil, 0
    while placing and placing.aiming do
        Wait(0)
        disableCombat()
        local hit, coords, entity = aimRay(15.0)
        -- Treffer strålen et gyldig objekt direkte, brukes det. Ellers det
        -- nærmeste gyldige objektet innenfor siktesonen (søkes maks 10 ganger i sekundet).
        local value = hit and entity and entity ~= 0 and DoesEntityExist(entity) and GetEntityType(entity) == 3 and pick(entity) or nil
        local target = value and entity or nil
        if not target and hit then
            local now = GetGameTimer()
            if not zoneAt or now - zoneTime > 100 or #(coords - zoneAt) > 0.05 then
                zoneTarget, zoneValue = objectInZone(coords, pick)
                zoneAt, zoneTime = coords, now
            end
            if zoneTarget and DoesEntityExist(zoneTarget) then target, value = zoneTarget, zoneValue end
        end
        if marked and marked ~= target and DoesEntityExist(marked) then SetEntityDrawOutline(marked, false) end
        if target and target ~= marked then
            SetEntityDrawOutlineColor(color[1], color[2], color[3], 255)
            SetEntityDrawOutline(target, true)
        end
        marked = target
        if target then
            drawCrosshair(color[1], color[2], color[3])
            drawEntityBox(target, color[1], color[2], color[3])
        else
            drawCrosshair(255, 255, 255)
        end
        if hit then drawHitMarker(coords, target and color[1] or 255, target and color[2] or 255, target and color[3] or 255) end
        if target and IsControlJustPressed(0, 38) then result = value break end
        if IsControlJustPressed(0, 177) then break end
    end
    if marked and DoesEntityExist(marked) then SetEntityDrawOutline(marked, false) end
    lib.hideTextUI()
    placing = nil
    return result
end

local function machineIdForEntity(entity)
    return entityMachine[entity]
end

-- Modellhash som positivt heltall (GetEntityModel kan gi negative tall).
local function uhash(h)
    h = math.tointeger(h) or h
    if h < 0 then h = h + 4294967296 end
    return h
end

local function drawText3D(x, y, z, text)
    SetDrawOrigin(x, y, z, 0)
    SetTextScale(0.0, 0.32)
    SetTextFont(4)
    SetTextCentre(true)
    SetTextOutline()
    SetTextColour(255, 255, 255, 240)
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(0.0, 0.0)
    ClearDrawOrigin()
end

local function isHiddenAt(model, x, y, z)
    for _, entry in pairs(hides) do
        if uhash(entry.model) == model and math.abs(entry.x - x) < 0.1 and math.abs(entry.y - y) < 0.1 and math.abs(entry.z - z) < 0.1 then
            return true
        end
    end
    return false
end

local function samePlace(a, b)
    return a and b and uhash(a.model) == uhash(b.model)
        and math.abs(a.x - b.x) < 0.1 and math.abs(a.y - b.y) < 0.1 and math.abs(a.z - b.z) < 0.1
end

local dimsCache = {}
local function modelDims(model)
    local d = dimsCache[model]
    if d == nil then
        d = false
        if IsModelInCdimage(model) then
            local min, max = GetModelDimensions(model)
            d = { min = min, max = max }
        end
        dimsCache[model] = d
    end
    return d or nil
end

-- Props som står i veien for en maskin: objekter og MLO-props (near, fra
-- shift_fruitos:mloPropsNear) med nullpunkt inne i maskinens boks. Store ting
-- (bord, vegger, hyller) tas aldri med, og heller ikke skip (originalen som
-- erstattes) eller entiteter i ignore. base = midten av bunnen, som maskinene lagres.
local INWAY_MARGIN = 0.04
local INWAY_MAX_SIZE = 1.2

local function propsInWay(model, base, heading, near, skip, ignore)
    local dims = modelDims(model)
    if not dims then return {} end
    local min, max = dims.min, dims.max
    local hx = (max.x - min.x) / 2 + INWAY_MARGIN
    local hy = (max.y - min.y) / 2 + INWAY_MARGIN
    local top = (max.z - min.z) + INWAY_MARGIN
    local h = math.rad(heading)
    local c, s = math.cos(h), math.sin(h)
    local function inside(x, y, z)
        local dx, dy, dz = x - base.x, y - base.y, z - base.z
        if dz < -0.06 or dz > top then return false end
        return math.abs(dx * c + dy * s) <= hx and math.abs(-dx * s + dy * c) <= hy
    end
    local function small(m)
        local d = modelDims(m)
        if not d then return true end
        return d.max.x - d.min.x <= INWAY_MAX_SIZE and d.max.y - d.min.y <= INWAY_MAX_SIZE and d.max.z - d.min.z <= INWAY_MAX_SIZE
    end

    local out = {}
    local function add(entry)
        if samePlace(entry, skip) or isHiddenAt(entry.model, entry.x, entry.y, entry.z) or not small(entry.model) then return end
        for _, o in ipairs(out) do if samePlace(o, entry) then return end end
        out[#out + 1] = entry
    end
    for _, obj in ipairs(GetGamePool('CObject')) do
        if not entityMachine[obj] and not (ignore and ignore[obj]) and IsEntityVisible(obj) then
            local p = GetEntityCoords(obj)
            if math.abs(p.x - base.x) < 3.0 and math.abs(p.y - base.y) < 3.0 and inside(p.x, p.y, p.z) then
                add({ entity = obj, model = uhash(GetEntityModel(obj)), x = p.x, y = p.y, z = p.z })
            end
        end
    end
    for _, prop in ipairs(near or {}) do
        if inside(prop.x, prop.y, prop.z) then
            add({ model = uhash(prop.m), x = prop.x, y = prop.y, z = prop.z, name = prop.n })
        end
    end
    return out
end

-- Det som sendes til serveren for skjuling.
local function hideList(list)
    local out = {}
    for i, e in ipairs(list) do out[i] = { model = math.tointeger(e.model), x = e.x, y = e.y, z = e.z } end
    return out
end

-- En prop i verden slik /fruitos erstatt ser den: lever entiteten på stedet,
-- brukes dens heading; ellers MLO-indeksens.
local function worldProp(t)
    local model = math.tointeger(t.model) or t.model
    local entity = t.entity
    if not (entity and DoesEntityExist(entity)) then
        entity = GetClosestObjectOfType(t.x, t.y, t.z, 0.15, model, false, false, false)
        if entity == 0 or entityMachine[entity] then entity = nil end
    end
    return {
        model = t.model, x = t.x, y = t.y, z = t.z, name = t.name, entity = entity,
        heading = entity and GetEntityHeading(entity) or t.heading or 0.0
    }
end

-- Skjermflater i egen modell (Config.ReplaceOverlays): noen MLO-er har
-- skjermbildene til alle PC-ene i et rom samlet i én modell, uten kollisjon og
-- med nullpunkt midt i rommet. De kan ikke siktes på, så når en prop byttes ut,
-- tas en slik modell med hvis boksen dens dekker originalen. NB: hele rommets
-- skjermflater forsvinner da (de kan ikke skilles fra hverandre).
local OVERLAY_MARGIN = 0.35

local function isOverlayName(name)
    if not name then return false end
    for _, pattern in ipairs(Config.ReplaceOverlays or {}) do
        if name:find(pattern) then return true end
    end
    return false
end

local function overlaysFor(target, near)
    local out = {}
    if not target then return out end
    for _, p in ipairs(near or {}) do
        if isOverlayName(p.n) then
            local m = uhash(p.m)
            local d = modelDims(m)
            if d and not isHiddenAt(m, p.x, p.y, p.z) then
                local h = math.rad(p.h or 0.0)
                local c, s = math.cos(h), math.sin(h)
                local dx, dy, dz = target.x - p.x, target.y - p.y, target.z - p.z
                local lx, ly = dx * c + dy * s, -dx * s + dy * c
                if lx >= d.min.x - OVERLAY_MARGIN and lx <= d.max.x + OVERLAY_MARGIN
                    and ly >= d.min.y - OVERLAY_MARGIN and ly <= d.max.y + OVERLAY_MARGIN
                    and dz >= d.min.z - OVERLAY_MARGIN and dz <= d.max.z + OVERLAY_MARGIN then
                    out[#out + 1] = { model = m, x = p.x, y = p.y, z = p.z, name = p.n }
                end
            end
        end
    end
    return out
end

-- /fruitos erstattalle: alle andre props av samme modell i nærheten får samme
-- FruitOS-prop og samme rotasjon i forhold til originalen som den man valgte.
local function bulkReplacements(anchor, model, heading, removeInWay)
    local all = anchor.all
    local near = lib.callback.await('shift_fruitos:mloPropsNear', false, Config.ReplaceAllRange or 80.0) or {}
    local candidates = {}
    for _, p in ipairs(near) do
        if uhash(p.m) == all.model then candidates[#candidates + 1] = { model = all.model, x = p.x, y = p.y, z = p.z, heading = p.h, name = p.n } end
    end
    -- Props scripts har satt ut (ikke i MLO-indeksen).
    for _, obj in ipairs(GetGamePool('CObject')) do
        if not entityMachine[obj] and uhash(GetEntityModel(obj)) == all.model then
            local p = GetEntityCoords(obj)
            local entry = { model = all.model, x = p.x, y = p.y, z = p.z, entity = obj }
            local dup = false
            for _, c in ipairs(candidates) do if samePlace(c, entry) then dup = true break end end
            if not dup then candidates[#candidates + 1] = entry end
        end
    end

    local rotation = heading - all.refHeading
    local items = {}
    local overlayTaken = {}   -- én skjermflate-modell dekker flere props; skjules bare én gang
    for _, t in ipairs(candidates) do
        if not isHiddenAt(t.model, t.x, t.y, t.z) then
            local wp = worldProp(t)
            local base = propBaseCenter(wp)
            local taken = false
            -- Maskinene fra serveren har coords som vanlig tabell { x, y, z }.
            for _, m in pairs(machines) do
                local c = m.coords
                if #(vec3(c.x, c.y, c.z) - base) < 0.3 then taken = true break end
            end
            if not taken then
                local h = (wp.heading + rotation) % 360.0
                local hide = { model = math.tointeger(t.model), x = t.x, y = t.y, z = t.z }
                local extra = removeInWay and propsInWay(model, base, h, near, hide) or {}
                for _, o in ipairs(overlaysFor(t, near)) do
                    local key = ('%d:%.1f:%.1f:%.1f'):format(o.model, o.x, o.y, o.z)
                    if not overlayTaken[key] then
                        overlayTaken[key] = true
                        extra[#extra + 1] = o
                    end
                end
                items[#items + 1] = {
                    coords = { x = base.x, y = base.y, z = base.z },
                    heading = h,
                    hide = hide,
                    extra = #extra > 0 and hideList(extra) or nil
                }
            end
        end
    end
    return items
end

-- anchor (valgfri, /fruitos erstatt): { x, y, z, heading, hide } — propen står
-- fast der originalen stod; scroll roterer og Shift+scroll justerer høyden.
function StartPlacement(existing, anchor)
    if placing or session then return end
    local propOptions, profileOptions = {}, {}
    for key, prop in pairs(Config.Props) do
        propOptions[#propOptions + 1] = { value = key, label = prop.label or key }
    end
    for key, profile in pairs(Config.Machines) do profileOptions[#profileOptions + 1] = { value = key, label = profile.label or key } end
    table.sort(profileOptions, function(a, b) return a.label < b.label end)

    local input = lib.inputDialog(existing and 'Flytt FruitOS-maskin' or anchor and 'Bytt ut med FruitOS-maskin' or 'Ny FruitOS-maskin', {
        { type = 'select', label = 'Prop', options = propOptions, required = true, default = existing and existing.prop or 'pc_ex' },
        { type = 'select', label = 'Maskinoppsett (apper og mapper)', options = profileOptions, required = true, default = existing and existing.profile or nil }
    })
    if not input then return end
    local propKey, profileKey = input[1], input[2]
    local prop = Config.Props[propKey]
    if not modelExists(prop) then
        lib.notify({ type = 'error', description = ('Modellen %s finnes ikke i spillet.'):format(prop.model) })
        return
    end
    local model = joaat(prop.model)
    if not loadModel(model, 10000) then return end

    if existing then despawn(existing.id) end
    local ped = cache.ped
    local entity = CreateObjectNoOffset(model, GetEntityCoords(ped), false, false, false)
    SetEntityAlpha(entity, 180, false)
    SetEntityCollision(entity, false, false)
    FreezeEntityPosition(entity, true)
    local heading = anchor and anchor.heading or existing and existing.heading or (GetEntityHeading(ped) + 180.0)
    local zOffset = 0.0
    local placedAt   -- koordinatene som lagres (uten prop.offset)
    local min, max = GetModelDimensions(model)
    placing = { entity = entity }

    -- Props som står i veien for maskinen (tastatur, kopper, papir …) merkes
    -- rødt og skjules sammen med den. [G] slår det av og på.
    local near = lib.callback.await('shift_fruitos:mloPropsNear', false) or {}
    -- Skjermbildet til originalen kan ligge i en egen modell for hele rommet
    -- (Config.ReplaceOverlays); den skjules alltid sammen med originalen.
    local overlays = anchor and overlaysFor(anchor.hide, near) or {}
    if #overlays > 0 then
        local names = {}
        for i, o in ipairs(overlays) do names[i] = o.name end
        lib.notify({ type = 'inform', duration = 8000, description = ('Skjermbildet ligger i en egen modell for rommet (%s). Den fjernes også, så de andre skjermene i rommet blir uten bilde til de byttes ut.'):format(table.concat(names, ', ')) })
    end
    local removeInWay = true
    local inWay, inWayKey, inWayTime = {}, nil, 0
    local outlined = {}
    local shownText

    local function updateText()
        local text = (anchor and anchor.all and '[E] Bytt ut alle like i nærheten' or anchor and '[E] Bytt ut' or '[E] Lagre')
            .. '  ·  [Scroll] Roter' .. (anchor and '' or '  ·  [Shift+Scroll] Høyde')
            .. ('  ·  [G] Fjern props i veien: %s'):format(removeInWay and ('på (%d)'):format(#inWay) or 'av')
            .. '  ·  [Backspace] Avbryt'
        if text ~= shownText then
            shownText = text
            lib.showTextUI(text)
        end
    end

    local function setOutlines(list)
        local want = {}
        for _, e in ipairs(list) do if e.entity then want[e.entity] = true end end
        for obj in pairs(outlined) do
            if not want[obj] then
                if DoesEntityExist(obj) then SetEntityDrawOutline(obj, false) end
                outlined[obj] = nil
            end
        end
        for obj in pairs(want) do
            if not outlined[obj] and DoesEntityExist(obj) then
                SetEntityDrawOutlineColor(255, 70, 60, 255)
                SetEntityDrawOutline(obj, true)
                outlined[obj] = true
            end
        end
    end

    updateText()
    CreateThread(function()
        local action
        while placing do
            Wait(0)
            DisableControlAction(0, 14, true)
            DisableControlAction(0, 15, true)
            disableCombat()
            local hit, coords = aimRay(8.0, entity)
            if anchor then hit, coords = true, vec3(anchor.x, anchor.y, anchor.z) end
            drawCrosshair(hit and 80 or 255, hit and 200 or 255, 255)
            if hit then
                SetEntityHeading(entity, heading)
                applyPropOffset(entity, prop, vec3(coords.x, coords.y, coords.z + zOffset), min, max)
                placedAt = vec3(coords.x, coords.y, coords.z + zOffset)
                DrawMarker(25, coords.x, coords.y, coords.z + 0.01, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, (Config.AimRadius or 0.5) * 2, (Config.AimRadius or 0.5) * 2, 0.5, 80, 200, 255, 170, false, false, 2, false, nil, nil, false)
                drawEntityBox(entity, 80, 200, 255)

                -- Regnes på nytt når propen flyttes/roteres (maks ~7 ganger i sekundet).
                local key = ('%.2f:%.2f:%.2f:%.1f'):format(placedAt.x, placedAt.y, placedAt.z, heading)
                local now = GetGameTimer()
                if key ~= inWayKey and now - inWayTime > 150 then
                    inWayKey, inWayTime = key, now
                    inWay = propsInWay(model, placedAt, heading, near, anchor and anchor.hide, { [entity] = true })
                end
            end
            if removeInWay then
                for i, e in ipairs(inWay) do
                    DrawMarker(28, e.x, e.y, e.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.05, 0.05, 0.05, 255, 70, 60, 220, false, false, 2, false, nil, nil, false)
                    if i <= 6 and e.name then drawText3D(e.x, e.y, e.z + 0.12, e.name) end
                end
                setOutlines(inWay)
            else
                setOutlines({})
            end
            updateText()

            -- Ved erstatting står propen på nøyaktig samme koordinater som originalen.
            local shift = IsControlPressed(0, 21) and not anchor
            if IsDisabledControlJustPressed(0, 14) then if shift then zOffset = zOffset - 0.01 else heading = heading - 5.0 end end
            if IsDisabledControlJustPressed(0, 15) then if shift then zOffset = zOffset + 0.01 else heading = heading + 5.0 end end
            if IsControlJustPressed(0, 47) then removeInWay = not removeInWay end
            if hit and IsControlJustPressed(0, 38) then
                action = 'save'
                break
            elseif IsControlJustPressed(0, 177) then
                if existing then spawnMachine(existing) end
                break
            end
        end
        setOutlines({})
        lib.hideTextUI()
        if DoesEntityExist(entity) then DeleteEntity(entity) end
        SetModelAsNoLongerNeeded(model)
        placing = nil
        if action ~= 'save' then return end

        if anchor and anchor.all then
            local items = bulkReplacements(anchor, model, heading, removeInWay)
            if #items == 0 then
                lib.notify({ type = 'error', description = 'Fant ingen props av denne typen som ikke allerede er byttet ut.' })
                return
            end
            local answer = lib.alertDialog({
                header = 'Bytte ut alle?',
                content = ('%d props av samme type innen %d m byttes ut med «%s» (%s), med samme rotasjon som den du valgte.%s')
                    :format(#items, math.floor(Config.ReplaceAllRange or 80.0), prop.label or propKey,
                        (Config.Machines[profileKey] or {}).label or profileKey,
                        removeInWay and ' Props som står i veien fjernes.' or ''),
                centered = true, cancel = true
            })
            if answer ~= 'confirm' then return end
            TriggerServerEvent('shift_fruitos:placeMany', { prop = propKey, profile = profileKey, items = items })
            return
        end

        local pos = anchor and vec3(anchor.x, anchor.y, anchor.z) or placedAt
        local extra = {}
        if removeInWay then for _, e in ipairs(inWay) do extra[#extra + 1] = e end end
        for _, o in ipairs(overlays) do extra[#extra + 1] = o end
        TriggerServerEvent('shift_fruitos:place', {
            id = existing and existing.id or nil,
            prop = propKey,
            profile = profileKey,
            coords = { x = pos.x, y = pos.y, z = pos.z },
            heading = heading,
            hide = anchor and anchor.hide or nil,
            extra = #extra > 0 and hideList(extra) or nil
        })
    end)
end

-- /fjernprop: objekter spillet lar oss treffe velges direkte. Faste MLO-props
-- (data/mlo_props.json) og props uten kollisjon velges når de er innenfor
-- siktesonen. Navnet vises over propen.
local function aimRemove(prompt)
    if placing or session then return nil end
    local near = lib.callback.await('shift_fruitos:mloPropsNear', false) or {}
    local nameOf = {}
    for _, p in ipairs(near) do nameOf[uhash(p.m)] = p.n end
    local radius = Config.AimRadius or 0.5
    local color = { 255, 70, 60 }

    local function notOwn(entity) return not entityMachine[entity] and entity or nil end

    placing = { aiming = true }
    lib.showTextUI(prompt or '[E] Fjern propen  ·  [Backspace] Avbryt')
    local result, marked, zoneAt, zoneTime, zoneTarget = nil, nil, nil, 0, nil
    while placing and placing.aiming do
        Wait(0)
        disableCombat()
        local hit, coords, entity = aimRay(15.0)
        local target
        if hit and entity and entity ~= 0 and DoesEntityExist(entity) and GetEntityType(entity) == 3 and notOwn(entity) then
            local p = GetEntityCoords(entity)
            target = { entity = entity, model = uhash(GetEntityModel(entity)), x = p.x, y = p.y, z = p.z }
        elseif hit then
            local now = GetGameTimer()
            if not zoneAt or now - zoneTime > 100 or #(coords - zoneAt) > 0.05 then
                zoneAt, zoneTime, zoneTarget = coords, now, nil
                local best = radius
                local obj = objectInZone(coords, notOwn)
                if obj then
                    local p = GetEntityCoords(obj)
                    best = #(p - coords)
                    zoneTarget = { entity = obj, model = uhash(GetEntityModel(obj)), x = p.x, y = p.y, z = p.z }
                end
                for _, prop in ipairs(near) do
                    local d = #(vec3(prop.x, prop.y, prop.z) - coords)
                    if d < best and not isHiddenAt(uhash(prop.m), prop.x, prop.y, prop.z) then
                        best = d
                        zoneTarget = { model = uhash(prop.m), x = prop.x, y = prop.y, z = prop.z, name = prop.n, heading = prop.h }
                    end
                end
            end
            if zoneTarget and (not zoneTarget.entity or DoesEntityExist(zoneTarget.entity)) then target = zoneTarget end
        end

        local targetEntity = target and target.entity
        if marked and marked ~= targetEntity and DoesEntityExist(marked) then SetEntityDrawOutline(marked, false) end
        if targetEntity and targetEntity ~= marked then
            SetEntityDrawOutlineColor(color[1], color[2], color[3], 255)
            SetEntityDrawOutline(targetEntity, true)
        end
        marked = targetEntity

        if target then
            drawCrosshair(color[1], color[2], color[3])
            if targetEntity then drawEntityBox(targetEntity, color[1], color[2], color[3]) end
            DrawMarker(28, target.x, target.y, target.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.08, 0.08, 0.08, color[1], color[2], color[3], 220, false, false, 2, false, nil, nil, false)
            drawText3D(target.x, target.y, target.z + 0.25, target.name or nameOf[target.model] or ('0x%08X'):format(target.model))
        else
            drawCrosshair(255, 255, 255)
        end
        if hit then drawHitMarker(coords, target and color[1] or 255, target and color[2] or 255, target and color[3] or 255) end
        if target and IsControlJustPressed(0, 38) then result = target break end
        if IsControlJustPressed(0, 177) then break end
    end
    if marked and DoesEntityExist(marked) then SetEntityDrawOutline(marked, false) end
    lib.hideTextUI()
    placing = nil
    return result
end

local function requireAdmin()
    if isAdmin then return true end
    lib.notify({ type = 'error', description = 'Du mangler tilgang til FruitOS-admin.' })
    return false
end

RegisterCommand('fruitos', function(_, args)
    if not requireAdmin() then return end
    local sub = args[1] or 'plasser'
    if sub == 'place' or sub == 'plasser' then
        StartPlacement(nil)
    elseif sub == 'erstatt' or sub == 'bytt' or sub == 'erstattalle' or sub == 'alle' then
        -- Bytt ut en prop som står i verden (også faste MLO-props) med en
        -- FruitOS-maskin på samme sted. Originalen skjules for alle.
        -- erstattalle: man stiller inn én (prop, oppsett, rotasjon), og alle
        -- andre av samme modell innen Config.ReplaceAllRange byttes ut likt
        -- (f.eks. alle PC-skjermene i en politistasjon).
        local all = sub == 'erstattalle' or sub == 'alle'
        CreateThread(function()
            local target = aimRemove(all and '[E] Velg én av propene (alle like i nærheten byttes ut)  ·  [Backspace] Avbryt'
                or '[E] Velg propen som skal byttes ut  ·  [Backspace] Avbryt')
            if not target then return end
            local wp = worldProp(target)
            -- Den nye propen settes med bunnen der originalens bunn var; originalen
            -- skjules ved sitt eget nullpunkt.
            local base = propBaseCenter(wp)
            StartPlacement(nil, {
                x = base.x, y = base.y, z = base.z, heading = wp.heading,
                hide = { model = math.tointeger(target.model), x = target.x, y = target.y, z = target.z },
                all = all and { model = uhash(target.model), refHeading = wp.heading } or nil
            })
        end)
    elseif sub == 'angre' then
        -- Angre en erstatting: maskinen slettes og originalpropen kommer tilbake.
        CreateThread(function()
            local id = aimSelect('[E] Angre erstattingen  ·  [Backspace] Avbryt', { 255, 200, 0 }, machineIdForEntity)
            if id then TriggerServerEvent('shift_fruitos:undoReplace', id) end
        end)
    elseif sub == 'flytt' or sub == 'slett' then
        CreateThread(function()
            local moving = sub == 'flytt'
            local id = aimSelect(moving and '[E] Flytt maskinen  ·  [Backspace] Avbryt' or '[E] Slett maskinen  ·  [Backspace] Avbryt',
                moving and { 255, 170, 0 } or { 255, 70, 60 }, machineIdForEntity)
            local machine = id and machines[id]
            if not machine then return end
            if moving then
                StartPlacement(machine)
            elseif lib.alertDialog({ header = 'Slette maskinen?', content = 'Maskinen fjernes for alle.', centered = true, cancel = true }) == 'confirm' then
                TriggerServerEvent('shift_fruitos:delete', machine.id)
            end
        end)
    else
        lib.notify({ type = 'inform', description = '/fruitos plasser · /fruitos erstatt · /fruitos erstattalle · /fruitos angre · /fruitos flytt · /fruitos slett' })
    end
end, false)

RegisterCommand('fjernprop', function(_, args)
    if not requireAdmin() then return end
    if args[1] == 'angre' then
        TriggerServerEvent('shift_fruitos:restoreProp')
        return
    end

    -- Faste pynt-props i MLO-er er ikke objekter spillet lar oss sikte på.
    -- Da kan modellnavnet skrives inn: alle kopier innenfor radiusen rundt
    -- punktet man sikter på skjules.
    if args[1] == 'modell' then
        local name = args[2]
        local radius = math.min(math.max(tonumber(args[3]) or 1.0, 0.1), 5.0)
        if not name or not IsModelInCdimage(joaat(name)) then
            lib.notify({ type = 'error', description = ('Fant ingen modell som heter «%s».'):format(tostring(name)) })
            return
        end
        CreateThread(function()
            if placing or session then return end
            placing = { aiming = true }
            lib.showTextUI(('[E] Fjern %s innen %.1f m  ·  [Backspace] Avbryt'):format(name, radius))
            local point
            while placing and placing.aiming do
                Wait(0)
                disableCombat()
                local hit, coords = aimRay(15.0)
                drawCrosshair(255, 70, 60)
                if hit then
                    DrawMarker(28, coords.x, coords.y, coords.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, radius, radius, radius, 255, 70, 60, 45, false, false, 2, false, nil, nil, false)
                    drawHitMarker(coords, 255, 70, 60)
                    if IsControlJustPressed(0, 38) then point = coords break end
                end
                if IsControlJustPressed(0, 177) then break end
            end
            lib.hideTextUI()
            placing = nil
            if not point then return end
            TriggerServerEvent('shift_fruitos:removeProp', { model = joaat(name), x = point.x, y = point.y, z = point.z, radius = radius })
        end)
        return
    end

    CreateThread(function()
        local target = aimRemove()
        if not target then return end
        TriggerServerEvent('shift_fruitos:removeProp', { model = math.tointeger(target.model), x = target.x, y = target.y, z = target.z })
    end)
end, false)

TriggerEvent('chat:addSuggestion', '/fruitos', 'FruitOS-maskiner (admin)', {
    { name = 'handling', help = 'plasser | erstatt (bytt ut en prop i verden) | erstattalle (bytt ut alle like props i nærheten) | angre (angre en erstatting) | flytt | slett. [G] under plassering: fjern props i veien' }
})
TriggerEvent('chat:addSuggestion', '/fjernprop', 'Fjern en prop i verden for alle (sikt og trykk E)', {
    { name = 'valg', help = 'tom = sikt på propen · angre = hent tilbake nærmeste innen 10 m · modell <navn> [radius] = props som ikke kan siktes på' }
})

-- ---------------------------------------------------------------------------
-- Livssyklus
-- ---------------------------------------------------------------------------
CreateThread(function()
    Wait(500)
    -- Apper i andre ressurser lytter på dette for å registrere seg på nytt
    -- når FruitOS (re)startes.
    TriggerEvent('shift_fruitos:ready')
end)

-- ---------------------------------------------------------------------------
-- Bærbar laptop (Config.Portable): bruk itemet → sett den ned der du sikter.
-- ---------------------------------------------------------------------------
local Portable = Config.Portable

local function playAnim(dict, clip, duration)
    lib.requestAnimDict(dict)
    TaskPlayAnim(cache.ped, dict, clip, 8.0, -8.0, duration or -1, 48, 0.0, false, false, false)
    RemoveAnimDict(dict)
end

local function placePortable(slot)
    if placing or session or cache.vehicle then return end
    local prop = Config.Props[Portable.prop]
    if not prop or not modelExists(prop) then return end
    local model = joaat(prop.model)
    if not loadModel(model, 10000) then return end
    local ped = cache.ped
    local entity = CreateObjectNoOffset(model, GetEntityCoords(ped), false, false, false)
    SetEntityAlpha(entity, 180, false)
    SetEntityCollision(entity, false, false)
    FreezeEntityPosition(entity, true)
    local min, max = GetModelDimensions(model)
    -- Skjermen vender mot propens venstre side (camera.axis = 'left'): +90°
    -- gjør at den vender mot spilleren.
    local heading = GetEntityHeading(ped) + 90.0
    placing = { entity = entity }
    lib.showTextUI('[E] Sett ned  ·  [Scroll] Roter  ·  [Backspace] Avbryt')

    CreateThread(function()
        local placedAt
        while placing and placing.entity == entity do
            Wait(0)
            DisableControlAction(0, 14, true)
            DisableControlAction(0, 15, true)
            disableCombat()
            local hit, coords = aimRay(Portable.placeDistance + 2.0, entity)
            local ok = hit and #(GetEntityCoords(cache.ped) - coords) <= Portable.placeDistance
            drawCrosshair(ok and 80 or 255, ok and 200 or 80, ok and 255 or 80)
            if hit then
                SetEntityHeading(entity, heading)
                applyPropOffset(entity, prop, coords, min, max)
                drawEntityBox(entity, ok and 80 or 255, ok and 200 or 80, ok and 255 or 80)
                placedAt = ok and coords or nil
            else
                placedAt = nil
            end
            if IsDisabledControlJustPressed(0, 14) then heading = heading - 7.5 end
            if IsDisabledControlJustPressed(0, 15) then heading = heading + 7.5 end
            if placedAt and IsControlJustPressed(0, 38) then break end
            if IsControlJustPressed(0, 177) then placedAt = nil break end
        end
        lib.hideTextUI()
        if DoesEntityExist(entity) then DeleteEntity(entity) end
        SetModelAsNoLongerNeeded(model)
        placing = nil
        if not placedAt then return end
        playAnim('pickup_object', 'putdown_low', 1200)
        Wait(600)
        local result = lib.callback.await('shift_fruitos:placePortable', false, slot,
            { x = placedAt.x, y = placedAt.y, z = placedAt.z }, heading)
        if not result or not result.ok then
            lib.notify({ type = 'error', description = result and result.message or 'Kunne ikke sette ned laptopen.' })
        end
    end)
end

-- ox_inventory: client = { export = 'shift_fruitos.useLaptop' }
exports('useLaptop', function(data, slot)
    local s = type(slot) == 'table' and slot.slot or type(data) == 'table' and data.slot
    if s then placePortable(s) end
end)

local function portableFromTarget(data)
    local id = type(data) == 'table' and tonumber(data.machineId)
    local machine = id and machines[id]
    if machine and machine.portable then return id, machine end
end

AddEventHandler('shift_fruitos:pickup', function(data)
    local id = portableFromTarget(data)
    if not id or session or placing then return end
    if not lib.progressBar({
        duration = Portable.pickupTime,
        label = 'Plukker opp laptopen',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = { dict = 'pickup_object', clip = 'pickup_low' }
    }) then return end
    local result = lib.callback.await('shift_fruitos:pickupPortable', false, id)
    if not result or not result.ok then
        lib.notify({ type = 'error', description = result and result.message or 'Kunne ikke plukke opp laptopen.' })
    end
end)

local function usbLabel(name, metadata)
    local def = Portable.usb[name]
    return (type(metadata) == 'table' and metadata.label) or (def and def.label) or name
end

local function chooseUsb(id, port)
    local names = {}
    for name in pairs(Portable.usb) do names[#names + 1] = name end
    local found = exports.ox_inventory:Search('slots', names) or {}
    local options = {}
    for name, slots in pairs(found) do
        for _, item in ipairs(slots) do
            local md = item.metadata or {}
            options[#options + 1] = {
                title = usbLabel(name, md),
                description = md.description,
                icon = 'fa-brands fa-usb',
                onSelect = function()
                    if not lib.progressBar({ duration = 900, label = 'Setter inn USB', disable = { move = true, combat = true },
                        anim = { dict = 'mp_common', clip = 'givetake1_a' } }) then return end
                    local result = lib.callback.await('shift_fruitos:plugUsb', false, id, port, item.slot)
                    if not result or not result.ok then
                        lib.notify({ type = 'error', description = result and result.message or 'Kunne ikke sette inn USB-en.' })
                    end
                end
            }
        end
    end
    if #options == 0 then
        lib.notify({ type = 'error', description = 'Du har ingen USB som passer i porten.' })
        return
    end
    lib.registerContext({ id = 'shift_fruitos_usb_pick', title = ('Port %d – velg USB'):format(port), menu = 'shift_fruitos_ports', options = options })
    lib.showContext('shift_fruitos_usb_pick')
end

AddEventHandler('shift_fruitos:ports', function(data)
    local id, machine = portableFromTarget(data)
    if not id then return end
    local byPort = {}
    for _, usb in ipairs(machine.usb or {}) do byPort[usb.port] = usb end
    local options = {}
    for port = 1, Portable.ports do
        local usb = byPort[port]
        if usb then
            options[#options + 1] = {
                title = ('Port %d: %s'):format(port, usbLabel(usb.name)),
                description = (usb.info and (usb.info .. ' · ') or '') .. 'Ta den ut',
                icon = 'fa-brands fa-usb',
                onSelect = function()
                    local result = lib.callback.await('shift_fruitos:unplugUsb', false, id, port)
                    if not result or not result.ok then
                        lib.notify({ type = 'error', description = result and result.message or 'Kunne ikke ta ut USB-en.' })
                    end
                end
            }
        else
            options[#options + 1] = {
                title = ('Port %d: ledig'):format(port),
                description = 'Sett inn en USB',
                icon = 'fa-regular fa-square',
                arrow = true,
                onSelect = function() chooseUsb(id, port) end
            }
        end
    end
    lib.registerContext({ id = 'shift_fruitos_ports', title = (machine.label or 'Laptop') .. ' – USB-porter', options = options })
    lib.showContext('shift_fruitos_ports')
end)

AddEventHandler('shift_fruitos:settings', function(data)
    local id, machine = portableFromTarget(data)
    if not id then return end
    local input = lib.inputDialog(machine.label or 'Laptop', {
        { type = 'input', label = 'Navn', default = machine.label, icon = 'laptop' },
        { type = 'input', label = machine.locked and 'Nytt passord (tomt = beholder det gamle)' or 'Passord (tomt = uten passord)', password = true, icon = 'lock' },
        machine.locked and { type = 'checkbox', label = 'Fjern passordet' } or nil
    })
    if not input then return end
    local result = lib.callback.await('shift_fruitos:setPortable', false, id, {
        label = input[1], password = input[2], clear = input[3] == true
    })
    if result and result.ok then
        lib.notify({ type = 'success', description = 'Laptopen er oppdatert.' })
    else
        lib.notify({ type = 'error', description = result and result.message or 'Kunne ikke endre laptopen.' })
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= resourceName then return end
    if session then
        SetNuiFocusKeepInput(false)
        SetNuiFocus(false, false)
        LocalPlayer.state:set('invBusy', false, true)
        stopCamera(session.camera)
        stopTyping()
        removeActiveCopy(session)
        pcall(function() exports.ox_target:disableTargeting(false) end)
    end
    if mirror then removeActiveCopy(mirror) end
    stopIdle()
    destroyScreen()
    for id in pairs(hides) do removeHide(id) end
    for id in pairs(spawned) do despawn(id) end
    if placing and placing.entity and DoesEntityExist(placing.entity) then DeleteEntity(placing.entity) end
end)
