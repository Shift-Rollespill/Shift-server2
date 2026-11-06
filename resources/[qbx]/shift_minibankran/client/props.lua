--[[
    Panelet som løsner, og sedlene som sprøytes ut.

    Slik det ser ut i klippet:
      1. Frontpanelet løsner og legger seg flatt på fortauet ca. 1 m foran
         minibanken.
      2. Sedlene skytes rett opp i en søyle i ca. 5 sekunder og drysser ned.
      3. De blir liggende løst og spredt rundt panelet, og plukkes opp med
         "[E] PICKUP".

    Alle props er LOKALE (ikke nettverksobjekter). Serveren sender en seed og
    hvilken side av minibanken raneren sto på, og hver klient regner ut samme
    retninger fra det.
--]]

Props = {}

--- Park-Miller LCG. math.randomseed er global og ville forstyrret annen kode.
--- @param seed number
--- @return fun(): number
local function rng(seed)
    local s = seed % 2147483647
    if s <= 0 then s = s + 2147483646 end
    return function()
        s = (s * 16807) % 2147483647
        return s / 2147483647
    end
end

--- Laster en modell uten å kaste feil. lib.requestModel KASTER en feil på
--- en ugyldig modell, og det drepte hele Props.open tidligere - da skjedde
--- ingenting når minibanken åpnet seg.
--- @param model number
--- @return boolean
local function loadModel(model)
    if not model or not IsModelInCdimage(model) then
        lib.print.warn(('modellen %s finnes ikke i spillet'):format(tostring(model)))
        return false
    end
    local ok, res = pcall(lib.requestModel, model, 10000)
    return ok and res ~= nil
end

--- @param model number
--- @param coords vector3
--- @param heading? number
--- @param freeze? boolean
--- @return number? object
local function spawnLocal(model, coords, heading, freeze)
    if not loadModel(model) then return end

    local obj = CreateObjectNoOffset(model, coords.x, coords.y, coords.z, false, false, false)
    if obj == 0 then return end

    if heading then SetEntityHeading(obj, heading) end
    SetEntityAsMissionEntity(obj, true, true)
    SetEntityNoCollisionEntity(obj, cache.ped, false)

    if freeze then
        FreezeEntityPosition(obj, true)
    else
        SetEntityDynamic(obj, true)
        ActivatePhysics(obj)
    end

    SetModelAsNoLongerNeeded(model)
    return obj
end

--- @param x number
--- @param y number
--- @param z number
--- @param fallback number
--- @return number
local function groundAt(x, y, z, fallback)
    -- Stråle rett ned som bare treffer selve bakken/bygg (flagg 1), ikke
    -- minibanken, benker, biler eller andre bunker. GetGroundZFor_3dCoord
    -- kunne lande på slike ting, og da svevde bunken.
    RequestCollisionAtCoord(x, y, z)
    local h = StartExpensiveSynchronousShapeTestLosProbe(x, y, z + 0.3, x, y, z - 4.0, 1, 0, 7)
    local _, hit, endPos = GetShapeTestResult(h)
    if hit == 1 and endPos then
        if not fallback or math.abs(endPos.z - fallback) < 0.6 then return endPos.z end
        return fallback
    end
    local found, gz = GetGroundZFor_3dCoord(x, y, z + 0.3, false)
    if found and gz ~= 0.0 and (not fallback or math.abs(gz - fallback) < 0.6) then return gz end
    return fallback
end

--- Punkter på minibanken regnet ut fra modellens faktiske mål.
--- @param atm number
--- @param side number 1 eller -1: hvilken side av propen fronten er
local function atmGeometry(atm, side)
    local model = GetEntityModel(atm)
    local min, max = GetModelDimensions(model)
    local height = max.z - min.z
    local width = max.x - min.x
    local faceY = side > 0 and max.y or min.y
    local base = GetEntityCoords(atm)

    -- Selve fronten (der hullet blir), som andel av modellens mål.
    local f = Config.atmFace[model] or Config.atmFace.default
    local cx = (min.x + max.x) / 2 + (f.x or 0.0)
    local halfW = width * f.w / 2
    local zLo, zHi = min.z + height * f.zMin, min.z + height * f.zMax

    local function at(lx, lz, out)
        return GetOffsetFromEntityInWorldCoords(atm, lx, faceY + side * (out or 0.0), lz)
    end

    local dispenser = at(cx, zLo + (zHi - zLo) * 0.15, 0.10)
    local ground = groundAt(dispenser.x, dispenser.y, dispenser.z, base.z + min.z)
    local outward = GetEntityForwardVector(atm) * side
    local rightV = norm(vec3(outward.y, -outward.x, 0.0))

    local panelEnd = GetOffsetFromEntityInWorldCoords(atm, cx,
        faceY + side * Config.props.panelLandDistance, 0.0)

    return {
        dispenser = dispenser,
        ground = ground,
        outward = outward,
        right = rightV,
        heading = GetEntityHeading(atm) + (side > 0 and 0.0 or 180.0),
        -- Fronten i verden: nede-venstre, nede-høyre, oppe-høyre, oppe-venstre.
        face = {
            at(cx - halfW, zLo, 0.012), at(cx + halfW, zLo, 0.012),
            at(cx + halfW, zHi, 0.012), at(cx - halfW, zHi, 0.012),
        },
        faceBottom = at(cx, zLo, 0.03),
        faceWidth = halfW * 2,
        faceHeight = zHi - zLo,
        panelStart = at(cx, zLo + (zHi - zLo) / 2, 0.12),
        panelEnd = vec3(panelEnd.x, panelEnd.y, groundAt(panelEnd.x, panelEnd.y, dispenser.z, ground)),
    }
end

Props.geometry = atmGeometry

--- @param entry table
--- @param index number
local function clearPile(entry, index)
    local pile = entry.piles[index]
    if not pile then return end

    if pile.zone then
        exports.ox_target:removeZone(pile.zone)
        pile.zone = nil
    end

    for i = 1, #pile.notes do
        local obj = pile.notes[i]
        if DoesEntityExist(obj) then DeleteEntity(obj) end
    end

    if pile.heap and DoesEntityExist(pile.heap) then
        DeleteEntity(pile.heap)
        pile.heap = nil
    end

    pile.notes = {}
    pile.taken = true
end

--- Midtpunktet av der sedlene i en haug faktisk landet.
--- @param pile table
--- @return vector3
local function pileCenter(pile)
    local sum, n = vec3(0.0, 0.0, 0.0), 0
    for i = 1, #pile.notes do
        local obj = pile.notes[i]
        if DoesEntityExist(obj) then
            sum = sum + GetEntityCoords(obj)
            n = n + 1
        end
    end
    if n == 0 then return pile.coords end
    return sum / n
end

--- Registrerer "[E] PICKUP" på en sedelhaug.
--- @param key string
--- @param entry table
--- @param index number
local function addPileTarget(key, entry, index)
    local pile = entry.piles[index]
    if pile.heap and DoesEntityExist(pile.heap) then
        pile.coords = GetEntityCoords(pile.heap)
    else
        pile.coords = pileCenter(pile)
    end

    if Config.props.pile and not pile.heap then
        pile.heap = spawnLocal(Config.props.pile, pile.coords + vec3(0.0, 0.0, 0.02),
            pile.rand() * 360.0, true)
    end

    pile.zone = exports.ox_target:addSphereZone({
        coords = pile.coords,
        radius = 0.8,
        debug = Config.debug,
        options = { {
            name = ('shift_minibankran:pickup:%s:%d'):format(key, index),
            icon = 'fa-solid fa-money-bill-wave',
            label = locale('pickup'),
            distance = 1.6,
            onSelect = function()
                TriggerEvent('shift_minibankran:client:collect', key, index)
            end,
        } },
    })
end

--- Panelet løsner fra fronten, vipper forover og legger seg flatt på bakken.
--- Animeres manuelt i stedet for med fysikk: med ren fysikk havnet det på
--- høykant eller inne i veggen, i klippet ligger det alltid flatt.
--- @param entry table
--- @param geo table
local function dropPanel(entry, geo)
    local obj = spawnLocal(Config.props.panel, geo.panelStart, geo.heading, true)
    if not obj then return end
    entry.panel = obj

    CreateThread(function()
        local duration = 550
        local start = GetGameTimer()
        local from, to = geo.panelStart, geo.panelEnd + vec3(0.0, 0.0, 0.25)

        while DoesEntityExist(obj) do
            local t = math.min((GetGameTimer() - start) / duration, 1.0)
            -- Litt akselerasjon, som noe som faller.
            local e = t * t
            local pos = from + (to - from) * e
            SetEntityCoordsNoOffset(obj, pos.x, pos.y, pos.z, false, false, false)
            SetEntityRotation(obj, -90.0 * e, 0.0, geo.heading, 2, true)
            if t >= 1.0 then break end
            Wait(0)
        end

        if not DoesEntityExist(obj) then return end

        -- La det falle de siste centimeterne med fysikk så det legger seg
        -- riktig på fortauet, og frys det så ingen kan dytte det bort.
        FreezeEntityPosition(obj, false)
        SetEntityDynamic(obj, true)
        ActivatePhysics(obj)
        Wait(1500)
        if DoesEntityExist(obj) then FreezeEntityPosition(obj, true) end
    end)
end

--- Sedler i en søyle ut av minibanken, haug for haug.
--- @param key string
--- @param entry table
--- @param geo table
local function dispense(key, entry, geo, instant)
    local cfg = Config.notes
    local ptfx = cfg.ptfx
    local disp = geo.dispenser

    -- Retning og landingsplass for hver haug (deterministisk fra seeden, så
    -- alle ser det samme): innenfor +-70 grader av fronten.
    -- Bunkene fordeles jevnt i en vifte foran minibanken (rekkefølgen
    -- stokkes, og avstanden varieres), så de aldri havner på samme sted.
    -- (Tilfeldighetsgeneratorene per haug ga nesten like tall, derfor
    -- klumpet de seg før.)
    local dirs = {}
    local n = #entry.piles
    local order = {}
    for i = 1, n do order[i] = i end
    local shuffle = rng(entry.seed or 1)
    for _ = 1, 5 do shuffle() end
    for i = n, 2, -1 do
        local j = math.floor(shuffle() * i) + 1
        order[i], order[j] = order[j], order[i]
    end
    for index = 1, n do
        local pile = entry.piles[index]
        local slot = order[index]
        local jitter = (shuffle() - 0.5) * (cfg.fanDegrees / n) * 0.6
        local angle = math.rad(-cfg.fanDegrees / 2 + cfg.fanDegrees * (slot - 0.5) / n + jitter)
        local ox, oy = geo.outward.x, geo.outward.y
        local dx = ox * math.cos(angle) - oy * math.sin(angle)
        local dy = ox * math.sin(angle) + oy * math.cos(angle)
        dirs[index] = { x = dx, y = dy }
        local dist = cfg.spreadMin + shuffle() * (cfg.spread - cfg.spreadMin)
        local px, py = disp.x + dx * dist, disp.y + dy * dist
        pile.coords = vec3(px, py, groundAt(px, py, disp.z, geo.ground))
    end

    --- Pengebunken som ligger igjen på bakken (Config.props.stack).
    local function placeStack(index, launched)
        local pile = entry.piles[index]
        if pile.taken or not Config.props.stack then return end
        -- Rett på bakken (ingen slipp - de ble hengende i lufta).
        -- Underkanten av modellen legges nøyaktig på bakkehøyden, flatt og
        -- frosset, så den aldri kan sveve eller bli dyttet opp på noe.
        local model = Config.props.stack
        if loadModel(model) then
            local mn = GetModelDimensions(model)
            local c = pile.coords
            local obj = spawnLocal(model, vec3(c.x, c.y, c.z - mn.z + 0.005), nil, true)
            if obj then
                SetEntityCoordsNoOffset(obj, c.x, c.y, c.z - mn.z + 0.005, false, false, false)
                SetEntityRotation(obj, 0.0, 0.0, pile.rand() * 360.0, 2, true)
                FreezeEntityPosition(obj, true)
                SetEntityCollision(obj, false, false)
                pile.heap = obj
            end
        end
        if launched and Shared.open[key] == entry then
            addPileTarget(key, entry, index)
        end
    end

    CreateThread(function()
        if instant then
            -- Kom til etterpå (innlogging/streaming): bunkene ligger der allerede.
            for index = 1, #entry.piles do
                if not entry.piles[index].taken then
                    placeStack(index, false)
                    addPileTarget(key, entry, index)
                end
            end
            return
        end

        local ptfxReady = false
        if ptfx then
            RequestNamedPtfxAsset(ptfx.asset)
            local timeout = GetGameTimer() + 3000
            while not HasNamedPtfxAssetLoaded(ptfx.asset) and GetGameTimer() < timeout do Wait(0) end
            ptfxReady = HasNamedPtfxAssetLoaded(ptfx.asset)
        end

        -- Sedlene spruter ut i en lang søyle (sprayMs), som i klippet.
        -- Bunkene kastes ut spredt utover sprutet.
        local startT = GetGameTimer()
        local lastPtfx = 0
        local nPiles = #entry.piles
        local stackAt = {}
        -- Bunkene kommer én og én, på litt tilfeldige tidspunkter gjennom sprutet.
        for i = 1, nPiles do
            local slot = cfg.sprayMs / nPiles
            stackAt[i] = math.floor(slot * (i - 1) + slot * (0.25 + entry.piles[i].rand() * 0.6))
        end

        -- Ytelse: sprutet varer i 2,5 min med 3 sedler per 70 ms. Før ble hver
        -- seddel laget med CreateObject og slettet med en egen SetTimeout
        -- (~6 400 objekter per ran), hos ALLE som hadde minibanken streamet inn,
        -- uansett avstand. Nå lastes modellen én gang, sedlene gjenbrukes når
        -- levetiden er ute (cfg.reuseNotes), og de sprutes bare for spillere
        -- innenfor cfg.viewDistance. Målt i tests/ytelse.lua.
        local noteModel = Config.props.note
        local noteReady = noteModel and loadModel(noteModel)
        local reuse = cfg.reuseNotes ~= false
        local viewDist = cfg.viewDistance or 50.0
        local life = cfg.noteLifeMs or 950
        local reuseAge = life - cfg.intervalMs / 2
        local live, first, last = {}, 1, 0 -- FIFO: { obj, born }

        local function dropNote(n, now)
            local wait = n.born + life - now
            if wait <= 0 then
                if DoesEntityExist(n.obj) then DeleteEntity(n.obj) end
            else
                SetTimeout(wait, function()
                    if DoesEntityExist(n.obj) then DeleteEntity(n.obj) end
                end)
            end
        end

        --- Sedler som fortsatt er i lufta når sprutet slutter, forsvinner til vanlig tid.
        local function flushNotes()
            local now = GetGameTimer()
            for i = first, last do dropNote(live[i], now) live[i] = nil end
            first, last = 1, 0
            if noteReady then SetModelAsNoLongerNeeded(noteModel) end
        end

        --- En seddel klar til å skytes ut fra sluket: en gammel som har levd ut, ellers en ny.
        local function nextNote(now)
            if first <= last and now - live[first].born >= reuseAge then
                local n = live[first]
                live[first] = nil
                first = first + 1
                if DoesEntityExist(n.obj) then
                    SetEntityCoordsNoOffset(n.obj, disp.x, disp.y, disp.z, false, false, false)
                    -- En ny seddel spinner ikke; nullstill spinnet fra forrige tur.
                    if SetEntityAngularVelocity then SetEntityAngularVelocity(n.obj, 0.0, 0.0, 0.0) end
                    ActivatePhysics(n.obj)
                    return n.obj
                end
            end
            local obj = CreateObjectNoOffset(noteModel, disp.x, disp.y, disp.z, false, false, false)
            if obj == 0 then return end
            SetEntityAsMissionEntity(obj, true, true)
            SetEntityNoCollisionEntity(obj, cache.ped, false)
            SetEntityDynamic(obj, true)
            ActivatePhysics(obj)
            return obj
        end

        while GetGameTimer() - startT < cfg.sprayMs do
            if Shared.open[key] ~= entry then flushNotes() return end
            local now = GetGameTimer()
            local t = now - startT

            if ptfxReady and now - lastPtfx >= ptfx.everyMs then
                lastPtfx = now
                UseParticleFxAsset(ptfx.asset)
                StartParticleFxNonLoopedAtCoord(ptfx.name, disp.x, disp.y, disp.z,
                    -90.0, 0.0, 0.0, ptfx.scale, false, false, false)
            end

            for i = 1, nPiles do
                if stackAt[i] and t >= stackAt[i] then
                    stackAt[i] = nil
                    placeStack(i, true)
                end
            end

            -- Flere sedler om gangen i en tett søyle, i tilfeldig retning
            -- innenfor vifta. Fortsetter selv om bunker er plukket opp.
            local inView = noteReady and #(GetEntityCoords(cache.ped) - disp) <= viewDist
            for _ = 1, inView and cfg.notesPerTick or 0 do
                local obj
                if reuse then obj = nextNote(now) else obj = spawnLocal(noteModel, disp) end
                if obj then
                    local a = math.rad((math.random() - 0.5) * cfg.fanDegrees)
                    local ox, oy = geo.outward.x, geo.outward.y
                    local dx = ox * math.cos(a) - oy * math.sin(a)
                    local dy = ox * math.sin(a) + oy * math.cos(a)
                    local spread = cfg.forwardForce * (0.5 + math.random() * 1.0)
                    SetEntityRotation(obj, math.random() * 360.0, math.random() * 360.0, math.random() * 360.0, 2, true)
                    SetEntityVelocity(obj,
                        dx * spread + (math.random() - 0.5) * 0.6,
                        dy * spread + (math.random() - 0.5) * 0.6,
                        cfg.upForce * (0.75 + math.random() * 0.5))
                    if reuse then
                        last = last + 1
                        live[last] = { obj = obj, born = now }
                    else
                        SetTimeout(life, function()
                            if DoesEntityExist(obj) then DeleteEntity(obj) end
                        end)
                    end
                end
            end

            -- Sedler som har levd ut uten å bli gjenbrukt (spilleren gikk ut
            -- av rekkevidde), forsvinner til vanlig tid.
            while first <= last and now - live[first].born >= life do
                dropNote(live[first], now)
                live[first] = nil
                first = first + 1
            end

            Wait(cfg.intervalMs)
        end
        flushNotes()

        -- La alt lande, frys det der det ligger, og sett opp PICKUP på bunkene.
        Wait(cfg.settleSeconds * 1000)
        if Shared.open[key] ~= entry then return end

        for index = 1, nPiles do
            local pile = entry.piles[index]
            if not pile.taken and not pile.zone then
                if not (pile.heap and DoesEntityExist(pile.heap)) then placeStack(index, false) end
                addPileTarget(key, entry, index)
            end
        end
    end)
end

--- Åpner minibanken visuelt: panelet løsner og sedlene faller ut.
--- @param key string
--- @param coords vector3
--- @param data { seed: number, side?: number, piles: { amount: number, taken: boolean }[] }
--- @param instant? boolean hopp over animasjonen (for de som kommer til etterpå)
function Props.open(key, coords, data, instant)
    if Shared.open[key] then return end

    local atm = FindAtm(key, coords)
    if not atm then
        -- Ikke streamet inn hos oss ennå. Etterslep-tråden nederst tar den.
        Shared.open[key] = { pending = true, coords = coords, data = data, piles = {} }
        return
    end

    local side = data.side == -1 and -1 or 1
    local geo = atmGeometry(atm, side)
    local entry = { atm = atm, coords = coords, seed = data.seed, piles = {} }

    for i = 1, #data.piles do
        entry.piles[i] = {
            amount = data.piles[i].amount,
            taken = data.piles[i].taken == true,
            coords = vec3(geo.dispenser.x, geo.dispenser.y, geo.ground + 0.05),
            notes = {},
            rand = rng(data.seed + i * 7919),
        }
    end

    Shared.open[key] = entry

    if Config.props.panel == 'draw' or Config.visual.hole then
        Visual.add(entry, geo, instant)
    end

    if not Config.props.panel then
        -- Ingen panel (av i config).
    elseif Config.props.panel == 'draw' then
        -- tegnes av client/visual.lua
    elseif instant then
        local p = geo.panelEnd
        entry.panel = spawnLocal(Config.props.panel, p + vec3(0.0, 0.0, 0.25), geo.heading, false)
        if entry.panel then
            SetEntityRotation(entry.panel, -90.0, 0.0, geo.heading, 2, true)
            SetTimeout(1500, function()
                if DoesEntityExist(entry.panel) then FreezeEntityPosition(entry.panel, true) end
            end)
        end
    else
        dropPanel(entry, geo)
    end

    if Config.props.inner then
        local innerPos = GetOffsetFromEntityInWorldCoords(atm, 0.0, side * 0.08, 0.0)
        entry.inner = spawnLocal(Config.props.inner, innerPos, geo.heading, true)
    end

    if Config.props.openModel then
        entry.replaced = spawnLocal(Config.props.openModel, GetEntityCoords(atm), GetEntityHeading(atm), true)
        if entry.replaced then
            local rot = GetEntityRotation(atm, 2)
            SetEntityRotation(entry.replaced, rot.x, rot.y, rot.z, 2, true)
            SetEntityVisible(atm, false, false)
            entry.hidden = atm
        end
    end

    dispense(key, entry, geo, instant)

    SetTimeout(Config.notes.cleanupSeconds * 1000, function()
        if Shared.open[key] ~= entry then return end
        for i = 1, #entry.piles do
            if not entry.piles[i].taken then clearPile(entry, i) end
        end
    end)
end

--- Fjerner én haug (noen plukket den opp).
--- @param key string
--- @param index number
function Props.collected(key, index)
    local entry = Shared.open[key]
    if not entry then return end

    if entry.pending then
        if entry.data and entry.data.piles[index] then entry.data.piles[index].taken = true end
        return
    end

    clearPile(entry, index)
end

--- Lukker minibanken igjen og rydder alt.
--- @param key string
function Props.close(key)
    local entry = Shared.open[key]
    if not entry then return end

    for i = 1, #entry.piles do clearPile(entry, i) end

    Visual.remove(entry)
    if entry.panel and DoesEntityExist(entry.panel) then DeleteEntity(entry.panel) end
    if entry.inner and DoesEntityExist(entry.inner) then DeleteEntity(entry.inner) end
    if entry.replaced and DoesEntityExist(entry.replaced) then DeleteEntity(entry.replaced) end
    if entry.hidden and DoesEntityExist(entry.hidden) then SetEntityVisible(entry.hidden, true, false) end

    Shared.open[key] = nil
end

function Props.closeAll()
    for key in pairs(Shared.open) do Props.close(key) end
end

-- Minibanker som ikke var streamet inn da de ble åpnet, tas igjen her.
CreateThread(function()
    while true do
        Wait(2000)

        for key, entry in pairs(Shared.open) do
            if entry.pending and #(GetEntityCoords(cache.ped) - entry.coords) < 60.0 then
                local data, coords = entry.data, entry.coords
                Shared.open[key] = nil
                Props.open(key, coords, data, true)
            end
        end
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource == cache.resource then Props.closeAll() end
end)

-- ===========================================================================
--[[
    Brekke-"animasjonen", bygd i kode.

    GTA har ingen animasjon der man står og bryter opp en minibank med
    brekkjern, så den settes sammen her:

      - brekkjernet er IKKE festet i hånda, men kilt inn i høyre kant av
        minibankens front (sett fra spilleren), med håndtaket ut mot ham
      - koden vipper brekkjernet rundt kilepunktet som en spak: en rolig
        arbeidsbevegelse hele tiden, og et rykk for hvert E-trykk og et stort
        rykk når et trinn blir ferdig
      - begge hendene trekkes til håndtaket med IK (SetIkTarget), så armene
        følger brekkjernet
      - kroppen står i en stødig grunnstilling (Config.pry.stance)

    Alle mål ligger i Config.pry og kan justeres live med /mbpry.
--]]

Pry = {}

local up = vec3(0.0, 0.0, 1.0)
local state

local function normalize(v)
    local l = #v
    if l < 1e-6 then return v end
    return v / l
end

local function cross(a, b)
    return vec3(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x)
end

local function dot(a, b) return a.x * b.x + a.y * b.y + a.z * b.z end

--- Roter v rundt den loddrette aksen.
local function rotZ(v, deg)
    local r = math.rad(deg)
    local c, s = math.cos(r), math.sin(r)
    return vec3(v.x * c - v.y * s, v.x * s + v.y * c, v.z)
end

local function groundZ(p)
    local found, z = GetGroundZFor_3dCoord(p.x, p.y, p.z + 1.0, false)
    return found and z or p.z
end

--- Kilepunktet, ståplassen og retningene for en minibank.
--- @param atm number
--- @param side number
function Pry.layout(atm, side)
    local cfg = Config.pry
    local geo = Props.geometry(atm, side)
    local f = geo.face
    local out = geo.outward

    -- Spilleren ser mot fronten (-out). Hans høyre:
    local pRight = normalize(vec3(-out.y, out.x, 0.0))

    -- Høyre kant av fronten, sett fra spilleren.
    local bottom, top
    if dot(f[2] - f[1], pRight) > 0 then
        bottom, top = f[2], f[3]
    else
        bottom, top = f[1], f[4]
    end

    local wedge = bottom + (top - bottom) * cfg.wedgeHeight
        + out * cfg.wedgeOut - pRight * cfg.wedgeInset

    local stand = wedge + out * cfg.standOut - pRight * cfg.standLeft
    stand = vec3(stand.x, stand.y, groundZ(stand))

    -- Rett mot minibanken (ikke vridd mot kanten), så han står rett.
    local heading
    if cfg.faceStraight then
        heading = (GetHeadingFromVector_2d(-out.x, -out.y) + cfg.headingOffset) % 360.0
    else
        local to = wedge - stand
        heading = (GetHeadingFromVector_2d(to.x, to.y) + cfg.headingOffset) % 360.0
    end

    return {
        wedge = wedge,
        out = out,
        pRight = pRight,
        stand = stand,
        heading = heading,
        -- Høyre kant av fronten (bunn/topp), sett fra spilleren.
        edgeBottom = bottom + out * cfg.wedgeOut - pRight * cfg.wedgeInset,
        edgeTop = top + out * cfg.wedgeOut - pRight * cfg.wedgeInset,
    }
end

--- Plasserer brekkjernet med spissen i kilepunktet og håndtaket langs dir.
local function placeCrowbar(obj, info, wedge, dir)
    -- Spissen (modellens lengste akse, positiv ende) skal inn i kanten.
    local a = info.flip and dir or -dir
    local b = normalize(up - a * dot(up, a))
    if #b < 0.5 then b = normalize(cross(a, vec3(1.0, 0.0, 0.0))) end

    local right, forward, upv
    if info.axis == 'y' then
        forward, upv = a, b
        right = cross(forward, upv)
    elseif info.axis == 'x' then
        right, forward = a, b
        upv = cross(right, forward)
    else
        upv, forward = a, b
        right = cross(forward, upv)
    end

    local pos = wedge + dir * info.tipDist
    if Config.pry.swapFR then forward, right = right, forward end
    if Config.pry.negRight then right = -right end
    SetEntityMatrix(obj,
        forward.x, forward.y, forward.z,
        right.x, right.y, right.z,
        upv.x, upv.y, upv.z,
        pos.x, pos.y, pos.z)
end

--- Lengste akse og lengde på brekkjern-modellen.
local function crowbarInfo(model)
    local mn, mx = GetModelDimensions(model)
    local dx, dy, dz = mx.x - mn.x, mx.y - mn.y, mx.z - mn.z
    local axis, lo, hi = 'x', mn.x, mx.x
    if dy >= dx and dy >= dz then axis, lo, hi = 'y', mn.y, mx.y
    elseif dz >= dx and dz >= dy then axis, lo, hi = 'z', mn.z, mx.z end
    -- Overstyr aksen fra Config.pry.axis ('x'/'y'/'z') ved behov.
    local force = Config.pry.axis
    if force == 'x' then axis, lo, hi = 'x', mn.x, mx.x
    elseif force == 'y' then axis, lo, hi = 'y', mn.y, mx.y
    elseif force == 'z' then axis, lo, hi = 'z', mn.z, mx.z end
    if Config.tuning then
        lib.print.info(('brekkjern-mål: x %.2f..%.2f  y %.2f..%.2f  z %.2f..%.2f  -> akse %s'):format(
            mn.x, mx.x, mn.y, mx.y, mn.z, mx.z, axis))
    end
    if Config.pry.flipCrowbar then lo, hi = -hi, -lo end
    return { axis = axis, length = hi - lo, tipDist = hi, flip = Config.pry.flipCrowbar }
end

--- Starter brekkingen. Spilleren må allerede stå på plass.
--- @param layout table fra Pry.layout
function Pry.start(layout)
    Pry.stop()

    local cfg = Config.pry
    local model = Config.anim.prop and Config.anim.prop.model or `w_me_crowbar`
    if not IsModelInCdimage(model) or not pcall(lib.requestModel, model, 5000) then return false end

    local obj = CreateObjectNoOffset(model, layout.wedge.x, layout.wedge.y, layout.wedge.z, false, false, false)
    SetEntityCollision(obj, false, false)
    FreezeEntityPosition(obj, true)
    SetModelAsNoLongerNeeded(model)

    state = {
        obj = obj,
        info = crowbarInfo(model),
        layout = layout,
        kick = 0.0,
        started = GetGameTimer(),
    }

    if cfg.stance and DoesAnimDictExist(cfg.stance.dict) and pcall(lib.requestAnimDict, cfg.stance.dict, 5000) then
        TaskPlayAnim(cache.ped, cfg.stance.dict, cfg.stance.clip, 4.0, -4.0, -1, cfg.stance.flag or 1, 0.0, false, false, false)
        state.stance = cfg.stance
    end

    CreateThread(function()
        local me = state
        local last = GetGameTimer()

        while state == me and DoesEntityExist(me.obj) do
            local now = GetGameTimer()
            local dt = (now - last) / 1000
            last = now
            local t = (now - me.started) / 1000
            local L = me.layout

            -- Rykket dør ut raskt.
            me.kick = me.kick * math.exp(-dt / cfg.kickDecay)

            if cfg.mode == 'hand' then
                local hand = GetPedBoneCoords(cache.ped, 57005, 0.0, 0.0, 0.0)

                -- Spissen sitter ALLTID inne i kanten, i samme høyde som
                -- hånda (innenfor kanten), og brekkjernet går derfra gjennom
                -- hånda. Da sitter det fast i sprekken og flyter aldri.
                local lo, hi = L.edgeBottom, L.edgeTop
                local hz = hand.z + (cfg.wedgeDz or 0.0)
                local f = (hz - lo.z) / math.max(hi.z - lo.z, 0.01)
                f = math.max(0.08, math.min(0.92, f))
                local wedge = lo + (hi - lo) * f

                -- Retningen går gjennom sprekken i kanten, men brekkjernet
                -- holdes nær enden (handGrip = andel fra spissen til hånda),
                -- så spissen stikker et stykke inn i minibanken.
                local toWedge = normalize(wedge - hand)
                -- Hånd-beinet sitter i håndleddet; selve grepet er et stykke
                -- foran (gripForward), ellers går brekkjernet inn i armen.
                local tip
                if cfg.insertDepth then
                    -- Spissen settes ALLTID et fast stykke inn i sprekken, og
                    -- brekkjernet går derfra ut mot hånda. Da stikker en del
                    -- av det alltid inn i minibanken.
                    tip = wedge + toWedge * cfg.insertDepth
                else
                    tip = hand + toWedge * (me.info.length * cfg.handGrip + (cfg.gripForward or 0.0))
                end
                placeCrowbar(me.obj, me.info, tip, -toWedge)

                if Config.tuning and now >= (me.nextDbg or 0) then
                    me.nextDbg = now + 1500
                    lib.print.info(('brekkjern: lengde %.2f, hånd->kant %.2f'):format(me.info.length, #(wedge - hand)))
                end

                -- Venstre hånd på brekkjernet, litt foran den høyre. Bare en
                -- kort justering fra animasjonen, så armen ser naturlig ut.
                if cfg.leftHandOnBar then
                    local lh = hand + toWedge * ((cfg.gripForward or 0.0) + cfg.leftHandOnBar)
                    SetIkTarget(cache.ped, 3, 0, 0, lh.x, lh.y, lh.z, 0, 0, 0)
                end

                -- Kroppen jobber: vrir seg fram og tilbake mot spaken.
                -- (Å flytte spilleren hver frame slo av animasjonen - derfor
                -- bare vridning her, og selve "dra"-bevegelsen kommer fra
                -- rykk-animasjonen under.)
                local work = math.sin(t * cfg.workSpeed)
                local twist = work * cfg.workTwist + me.kick * cfg.kickTwist
                SetEntityHeading(cache.ped, (L.heading + twist) % 360.0)

                -- Kraftig rykk med overkroppen med jevne mellomrom.
                local pull = cfg.pull
                if pull and now >= (me.nextPull or 0) then
                    me.nextPull = now + (pull.everyMs or 2200)
                    Pry.pull()
                end
            else
                -- Spakvinkel: rolig arbeid + rykk mot venstre (bryter panelet ut).
                local yaw = cfg.restYaw + math.sin(t * cfg.workSpeed) * cfg.workYaw + me.kick * cfg.kickYaw
                local pitch = cfg.restPitch + math.sin(t * cfg.workSpeed * 1.3 + 1.0) * cfg.workPitch - me.kick * cfg.kickPitch

                -- Retning fra kilepunktet ut mot håndtaket.
                local dir = normalize(L.out * math.cos(math.rad(pitch)) + up * math.sin(math.rad(pitch)))
                dir = rotZ(dir, -yaw)

                placeCrowbar(me.obj, me.info, L.wedge, dir)

                -- Hendene på håndtaket.
                local len = me.info.length
                local rh = L.wedge + dir * (len * cfg.rightHandAt)
                local lh = L.wedge + dir * (len * cfg.leftHandAt)
                SetIkTarget(cache.ped, 4, 0, 0, rh.x, rh.y, rh.z, 0, 0, 0)
                SetIkTarget(cache.ped, 3, 0, 0, lh.x, lh.y, lh.z, 0, 0, 0)
            end

            -- Hold grunnstillingen i gang.
            if me.stance and now >= (me.pullUntil or 0)
                and not IsEntityPlayingAnim(cache.ped, me.stance.dict, me.stance.clip, 3) then
                TaskPlayAnim(cache.ped, me.stance.dict, me.stance.clip, 4.0, -4.0, -1, me.stance.flag or 1, 0.0, false, false, false)
            end

            Wait(0)
        end
    end)

    return true
end

--- Et rykk i brekkjernet. size 0-1. Store rykk gir også et rykk med
--- overkroppen.
function Pry.kick(size)
    if not state then return end
    state.kick = math.min(state.kick + (size or 0.35), 1.2)
    if (size or 0) >= 0.9 then Pry.pull() end
end

--- Overkroppen river bakover, som når noe sitter fast og man drar.
function Pry.pull()
    if not state then return end
    local pull = Config.pry.pull
    if not pull or not DoesAnimDictExist(pull.dict) then return end
    if not pcall(lib.requestAnimDict, pull.dict, 2000) then return end
    TaskPlayAnim(cache.ped, pull.dict, pull.clip, 6.0, -4.0, pull.durationMs or 1200, pull.flag or 48, 0.0, false, false, false)
    state.pullUntil = GetGameTimer() + (pull.durationMs or 1200)
    state.nextPull = GetGameTimer() + (pull.everyMs or 2200)
    state.kick = math.max(state.kick, 0.8)
end

function Pry.stop()
    if not state then return end
    local s = state
    state = nil
    if DoesEntityExist(s.obj) then DeleteEntity(s.obj) end
    if s.stance then StopAnimTask(cache.ped, s.stance.dict, s.stance.clip, 2.0) end
end

function Pry.active() return state ~= nil end

AddEventHandler('onResourceStop', function(resource)
    if resource == cache.resource then Pry.stop() end
end)

-- ===========================================================================
--[[
    Slå opp minibanken med brekkjernet (Config.smash).

    Brekkjernet sitter i høyre hånd, og spilleren slår på frontpanelet med
    spillets egne nærkamp-animasjoner. Hvert E-trykk legger et slag i kø,
    hvert slag gir gnister der det treffer, og et ferdig trinn gir et ekstra
    kraftig slag med større gnistregn og et lite kamerarist.
--]]

Smash = {}

local sm

--- Første animasjon i lista som faktisk finnes i spillet.
--- @return table[] gyldige slag
local function validHits()
    local list = {}
    for _, a in ipairs(Config.smash.hits) do
        if DoesAnimDictExist(a.dict) and pcall(lib.requestAnimDict, a.dict, 3000) then
            local dur = GetAnimDuration(a.dict, a.clip)
            if dur and dur > 0.05 then
                list[#list + 1] = { dict = a.dict, clip = a.clip, flag = a.flag or 0,
                    durationMs = math.floor(dur * 1000 * (a.cut or 1.0)), impact = a.impact or 0.45 }
            end
        end
    end
    return list
end

--- Der spilleren står: midt foran fronten, en armlengde unna.
--- @param atm number
--- @param side number
--- @return vector3, number
function Smash.stand(atm, side)
    local cfg = Config.smash
    local geo = Props.geometry(atm, side)
    local f = geo.face
    local center = (f[1] + f[2] + f[3] + f[4]) / 4
    local p = center + geo.outward * cfg.standDistance + geo.right * (cfg.standSide or 0.0)
    local found, z = GetGroundZFor_3dCoord(p.x, p.y, p.z + 1.0, false)
    p = vec3(p.x, p.y, found and z or p.z)
    local heading = (GetHeadingFromVector_2d(-geo.outward.x, -geo.outward.y) + (cfg.headingOffset or 0.0)) % 360.0
    return p, heading
end

local function sparks(at, big)
    local cfg = Config.smash
    local fx = cfg.sparks
    if fx then
        RequestNamedPtfxAsset(fx.asset)
        local timeout = GetGameTimer() + 500
        while not HasNamedPtfxAssetLoaded(fx.asset) and GetGameTimer() < timeout do Wait(0) end
        if HasNamedPtfxAssetLoaded(fx.asset) then
            local n = big and (fx.bigBursts or 3) or 1
            for i = 1, n do
                UseParticleFxAsset(fx.asset)
                local j = vec3((math.random() - 0.5) * 0.12, 0.0, (math.random() - 0.5) * 0.12)
                StartParticleFxNonLoopedAtCoord(fx.name, at.x + j.x, at.y + j.y, at.z + j.z,
                    0.0, 0.0, math.random() * 360.0, (big and fx.bigScale or fx.scale) or 1.0, false, false, false)
            end
        end
    end
    if big and cfg.bigShake then ShakeGameplayCam('SMALL_EXPLOSION_SHAKE', cfg.bigShake) end
end

--- @param atm number
--- @param side number
--- @return boolean
function Smash.start(atm, side)
    Smash.stop()
    local hits = validHits()
    if #hits == 0 then
        lib.print.warn('fant ingen gyldige slag-animasjoner i Config.smash.hits')
        return false
    end

    local geo = Props.geometry(atm, side)
    local f = geo.face
    local center = (f[1] + f[2] + f[3] + f[4]) / 4
    local cfg = Config.smash

    sm = {
        hits = hits,
        idx = 0,
        queue = 0,
        busyUntil = 0,
        impact = center + geo.outward * 0.02 + geo.right * (cfg.impactSide or 0.0)
            + vec3(0.0, 0.0, cfg.impactUp or 0.0),
    }

    CreateThread(function()
        local me = sm
        while sm == me do
            local now = GetGameTimer()
            if me.queue > 0 and now >= me.busyUntil then
                me.queue = me.queue - 1
                me.idx = me.idx % #me.hits + 1
                local a = me.hits[me.idx]
                local big = me.bigNext
                me.bigNext = false
                TaskPlayAnim(cache.ped, a.dict, a.clip, 8.0, -8.0, a.durationMs, a.flag, 0.0, false, false, false)
                me.busyUntil = now + math.floor(a.durationMs * (cfg.chain or 0.85))
                SetTimeout(math.floor(a.durationMs * a.impact), function()
                    if sm == me then sparks(me.impact, big) end
                end)
            end
            Wait(0)
        end
    end)

    return true
end

--- Et E-trykk: legg et slag i kø (maks to på vent, så det ikke hoper seg opp).
function Smash.tap()
    if not sm then return end
    sm.queue = math.min(sm.queue + 1, Config.smash.maxQueue or 2)
end

--- Et trinn er ferdig: et ekstra kraftig slag.
function Smash.big()
    if not sm then return end
    sm.queue = math.min(sm.queue + 1, (Config.smash.maxQueue or 2) + 1)
    sm.bigNext = true
end

function Smash.stop()
    if not sm then return end
    sm = nil
end

function Smash.active() return sm ~= nil end

--- Prøv en slag-animasjon live: /mbsmash <dict> <clip> (Config.tuning).
if Config.tuning then
    RegisterCommand('mbsmash', function(_, args)
        if not LocalPlayer.state.shiftAdmin then return end
        if not args[1] or not args[2] then return end
        if not DoesAnimDictExist(args[1]) or not pcall(lib.requestAnimDict, args[1], 3000) then
            lib.print.warn('fant ikke dict ' .. args[1]) return
        end
        local dur = GetAnimDuration(args[1], args[2])
        lib.print.info(('%s %s varer %.2f s'):format(args[1], args[2], dur or 0))
        TaskPlayAnim(cache.ped, args[1], args[2], 8.0, -8.0, -1, tonumber(args[3]) or 0, 0.0, false, false, false)
    end, false)
end

-- ===========================================================================
--[[
    Drille opp minibanken (Config.drill).

    Rockstars egen Fleeca-drilleanimasjon med drillen (hei_prop_heist_drill)
    i hånda, festet med de samme offsetene som qb-bankrobbery bruker på
    bankboksene. Når spilleren står i drillestillingen, måles borspissen, og
    spilleren flyttes ÉN gang så spissen akkurat treffer fronten midt på
    minibanken - ikke en drill i løse lufta. Drillelyd fra Fleeca-ranet, og
    gnister fra spissen for hvert E-trykk.
--]]

Drill = {}

local dr

--- Den ytterste enden av drillen langs en retning (borspissen).
local function drillTip(obj, dir)
    local mn, mx = GetModelDimensions(GetEntityModel(obj))
    local best, bestD
    for _, x in ipairs({ mn.x, mx.x }) do
        for _, y in ipairs({ mn.y, mx.y }) do
            for _, z in ipairs({ mn.z, mx.z }) do
                local w = GetOffsetFromEntityInWorldCoords(obj, x, y, z)
                local d = w.x * dir.x + w.y * dir.y + w.z * dir.z
                if not bestD or d > bestD then best, bestD = w, d end
            end
        end
    end
    -- Bare midten av den enden (ikke et hjørne av boksen):
    local c = GetEntityCoords(obj)
    local along = (best - c)
    local proj = dir * (along.x * dir.x + along.y * dir.y + along.z * dir.z)
    return c + proj
end

--- Laster drillelyden fra Fleeca-ranet (samme banker som qb-bankrobbery).
--- Bankene MÅ være lastet før lyden spilles, ellers blir det stille.
local function loadAudio()
    local banks = { 'DLC_HEIST_FLEECA_SOUNDSET', 'DLC_MPHEIST\\HEIST_FLEECA_DRILL', 'DLC_MPHEIST\\HEIST_FLEECA_DRILL_2' }
    for _, bank in ipairs(banks) do
        local untilT = GetGameTimer() + 2000
        while not RequestAmbientAudioBank(bank, false) and GetGameTimer() < untilT do Wait(0) end
        RequestScriptAudioBank(bank, false)
    end
end

--- Der spilleren først stiller seg (finjusteres etter at drillen er oppe).
function Drill.stand(atm, side)
    local cfg = Config.drill
    local geo = Props.geometry(atm, side)
    local f = geo.face
    local center = (f[1] + f[2] + f[3] + f[4]) / 4
    local p = center + geo.outward * cfg.standDistance + geo.right * (cfg.standSide or 0.0)
    local found, z = GetGroundZFor_3dCoord(p.x, p.y, p.z + 1.0, false)
    p = vec3(p.x, p.y, found and z or p.z)
    local heading = (GetHeadingFromVector_2d(-geo.outward.x, -geo.outward.y) + (cfg.headingOffset or 0.0)) % 360.0
    return p, heading
end

--- Tar opp drillen, går inn i drillestillingen og flytter spilleren så
--- borspissen treffer fronten. Blokkerer ca. 1-2 sekunder.
--- @return boolean
function Drill.start(atm, side)
    Drill.stop()
    local cfg = Config.drill
    local a = cfg.anim
    if not DoesAnimDictExist(a.dict) or not pcall(lib.requestAnimDict, a.dict, 5000) then return false end
    if not IsModelInCdimage(cfg.model) or not pcall(lib.requestModel, cfg.model, 5000) then return false end

    local ped = cache.ped
    local pos = GetEntityCoords(ped)
    local obj = CreateObject(cfg.model, pos.x, pos.y, pos.z + 0.2, false, false, false)
    SetEntityCollision(obj, false, false)
    local o = cfg.offset
    AttachEntityToEntity(obj, ped, GetPedBoneIndex(ped, cfg.bone), o.pos.x, o.pos.y, o.pos.z,
        o.rot.x, o.rot.y, o.rot.z, true, true, false, true, 1, true)
    SetModelAsNoLongerNeeded(cfg.model)

    local geo = Props.geometry(atm, side)
    local f = geo.face
    local center = (f[1] + f[2] + f[3] + f[4]) / 4
    local target = center + geo.right * (cfg.targetSide or 0.0) + vec3(0.0, 0.0, cfg.targetUp or 0.0)

    dr = { obj = obj, geo = geo, target = target, sparkAt = target, stage = 'start', key = Shared.prying }

    -- Rett inn i drillestillingen (ingen oppstartsanimasjon - den tok tid).
    local into = -geo.outward
    local heading = (GetHeadingFromVector_2d(into.x, into.y) + (cfg.headingOffset or 0.0)) % 360.0

    -- Har vi målt før i denne økta, står spilleren riktig med en gang:
    -- samme avstand fra fronten og sideforskyvning som sist.
    if Drill.cached then
        local p = target + geo.outward * Drill.cached.out + geo.right * Drill.cached.side
        local found, gz = GetGroundZFor_3dCoord(p.x, p.y, p.z + 1.0, false)
        SetEntityCoordsNoOffset(ped, p.x, p.y, found and gz or GetEntityCoords(ped).z, false, false, false)
        SetEntityHeading(ped, heading)
        TaskPlayAnim(ped, a.dict, a.idle, 1000.0, -8.0, -1, a.flag or 1, 0.0, false, false, false)
    else
        SetEntityHeading(ped, heading)
        TaskPlayAnim(ped, a.dict, a.idle, 1000.0, -8.0, -1, a.flag or 1, 0.0, false, false, false)
        Wait(80)

        -- Én måling: spissen = høyre hånd + rekkevidde rett fram.
        local hand = GetPedBoneCoords(ped, cfg.bone, 0.0, 0.0, 0.0)
        local tip = hand + vec3(into.x, into.y, 0.0) * cfg.reach
        local gap = tip - target
        local outDist = gap.x * geo.outward.x + gap.y * geo.outward.y
        local sideDist = gap.x * geo.right.x + gap.y * geo.right.y
        local move = into * (outDist + (cfg.bite or 0.02)) - geo.right * sideDist
        local p = GetEntityCoords(ped) + vec3(move.x, move.y, 0.0)
        SetEntityCoordsNoOffset(ped, p.x, p.y, p.z, false, false, false)
        SetEntityHeading(ped, heading)

        -- Husk hvor spilleren står i forhold til treffpunktet.
        local rel = p - target
        Drill.cached = {
            out = rel.x * geo.outward.x + rel.y * geo.outward.y,
            side = rel.x * geo.right.x + rel.y * geo.right.y,
        }
        if not IsEntityPlayingAnim(ped, a.dict, a.idle, 3) then
            TaskPlayAnim(ped, a.dict, a.idle, 1000.0, -8.0, -1, a.flag or 1, 0.0, false, false, false)
        end
    end
    dr.sparkAt = target
    dr.stage = 'idle'

    -- Lyd.
    if cfg.sound then
        loadAudio()
        dr.sound = GetSoundId()
        -- Drillen er et lokalt objekt, så lyden kan ikke sendes over nettet
        -- herfra; de andre spiller den selv (RemoteDrill under).
        PlaySoundFromEntity(dr.sound, 'Drill', obj, 'DLC_HEIST_FLEECA_SOUNDSET', false, 0)
    end

    -- De andre i nærheten skal se drillen i hånda og høre den.
    if dr.key then TriggerServerEvent('shift_minibankran:drillState', dr.key, true) end

    -- Hold animasjonen i gang.
    CreateThread(function()
        local me = dr
        while dr == me do
            local now = GetGameTimer()
            if now >= (me.busyUntil or 0) and not IsEntityPlayingAnim(ped, a.dict, a.idle, 3) then
                TaskPlayAnim(ped, a.dict, a.idle, 8.0, -8.0, -1, a.flag or 1, 0.0, false, false, false)
            end
            Wait(0)
        end
    end)

    return true
end

--- Et E-trykk: drillen jobber (lyd opp + gnister).
function Drill.tap()
    if not dr then return end
    dr.lastTap = GetGameTimer()
end

--- Et trinn ferdig: drillen rykker (en lås ryker) + mer gnister.
function Drill.big()
    if not dr then return end
    local a = Config.drill.anim
    if a.jerk then
        TaskPlayAnim(cache.ped, a.dict, a.jerk, 8.0, -8.0, a.jerkMs or 900, a.flag or 1, 0.0, false, false, false)
        dr.busyUntil = GetGameTimer() + (a.jerkMs or 900)
    end
    if Config.drill.bigShake and Config.drill.bigShake > 0 then
        ShakeGameplayCam('SMALL_EXPLOSION_SHAKE', Config.drill.bigShake)
    end
end

--- Avslutter: legger drillen bort.
--- @param animate? boolean spill avslutnings-animasjonen (blokkerer litt)
function Drill.stop(animate)
    if not dr then return end
    local me = dr
    dr = nil
    if me.key then TriggerServerEvent('shift_minibankran:drillState', me.key, false) end
    if me.sound then
        StopSound(me.sound)
        ReleaseSoundId(me.sound)
    end
    local a = Config.drill.anim
    if animate and a.finish then
        TaskPlayAnim(cache.ped, a.dict, a.finish, 4.0, -4.0, -1, 0, 0.0, false, false, false)
        Wait(math.floor((GetAnimDuration(a.dict, a.finish) or 0.8) * 1000 * 0.8))
    end
    if DoesEntityExist(me.obj) then DeleteEntity(me.obj) end
    ClearPedTasks(cache.ped)
end

function Drill.active() return dr ~= nil end

AddEventHandler('onResourceStop', function(resource)
    if resource ~= cache.resource or not dr then return end
    if dr.sound then StopSound(dr.sound) ReleaseSoundId(dr.sound) end
    if DoesEntityExist(dr.obj) then DeleteEntity(dr.obj) end
    dr = nil
end)

-- ===========================================================================
--[[
    Drillen hos de ANDRE spillerne (Trello #129: alle skal se det samme).

    Drillen og lyden er lokale objekter hos raneren, så før så andre bare en
    mann som sto med hendene framme. Animasjonen synkes av spillet selv, men
    propen og lyden må hver klient lage selv: serveren sier fra når en
    spiller begynner/slutter å drille, og alle innenfor Config.drill.syncDistance
    fester sin egen lokale drill i hånda hans og spiller drillelyden fra den.
--]]

local remote = {} -- [serverId] = { obj, sound, ped, coords, untilAt }

local function stopRemote(src)
    local r = remote[src]
    if not r then return end
    remote[src] = nil
    if r.sound then StopSound(r.sound) ReleaseSoundId(r.sound) end
    if r.obj and DoesEntityExist(r.obj) then DeleteEntity(r.obj) end
end

local watcher = false

--- Rydder opp hvis raneren forsvinner, går langt unna eller stopp-meldingen
--- aldri kommer. Går bare mens noen andre faktisk driller.
local function watchRemote()
    if watcher then return end
    watcher = true
    CreateThread(function()
        while next(remote) do
            Wait(1000)
            local now = GetGameTimer()
            local myPos = GetEntityCoords(cache.ped)
            for src, r in pairs(remote) do
                if now > r.untilAt or not DoesEntityExist(r.ped)
                    or #(myPos - r.coords) > (Config.drill.syncDistance or 60.0) + 20.0 then
                    stopRemote(src)
                end
            end
        end
        watcher = false
    end)
end

local function startRemote(src, coords)
    local cfg = Config.drill
    local player = GetPlayerFromServerId(src)
    if player == -1 then return end -- ikke i nærheten (ikke streamet inn)
    local ped = GetPlayerPed(player)
    if ped == 0 or not DoesEntityExist(ped) then return end
    if #(GetEntityCoords(cache.ped) - coords) > (cfg.syncDistance or 60.0) then return end
    if not IsModelInCdimage(cfg.model) or not pcall(lib.requestModel, cfg.model, 5000) then return end

    stopRemote(src)
    local pos = GetEntityCoords(ped)
    local obj = CreateObject(cfg.model, pos.x, pos.y, pos.z + 0.2, false, false, false)
    SetEntityCollision(obj, false, false)
    local o = cfg.offset
    AttachEntityToEntity(obj, ped, GetPedBoneIndex(ped, cfg.bone), o.pos.x, o.pos.y, o.pos.z,
        o.rot.x, o.rot.y, o.rot.z, true, true, false, true, 1, true)
    SetModelAsNoLongerNeeded(cfg.model)

    -- Et ran tar ca. 20-60 s; stopp-meldingen kommer normalt lenge før dette.
    local r = { obj = obj, ped = ped, coords = coords, untilAt = GetGameTimer() + 180000 }
    remote[src] = r
    if cfg.sound then
        loadAudio()
        if remote[src] ~= r then return end -- stoppet mens lyden lastet
        r.sound = GetSoundId()
        PlaySoundFromEntity(r.sound, 'Drill', obj, 'DLC_HEIST_FLEECA_SOUNDSET', false, 0)
    end
    watchRemote()
end

RegisterNetEvent('shift_minibankran:client:drill', function(src, coords, on)
    if src == cache.serverId then return end
    if on then
        startRemote(src, vec3(coords.x, coords.y, coords.z))
    else
        stopRemote(src)
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= cache.resource then return end
    for src in pairs(remote) do stopRemote(src) end
end)
