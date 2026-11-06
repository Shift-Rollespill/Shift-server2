-- Metamfetamin - klient, laget som NoPixel-klippet: tomt klappbord -> «Sett ut grytene» (hele
-- utstyret kommer på og rundt bordet) -> «Crude Botanical Extract» i gryta -> røre med lang stokk
-- -> brett som kjøles og knuses. Røyken fra gryta uten gassmaske gir hoste og til slutt kollaps.
local cfg = Config.Meth
local A = cfg.anims
local stations = {}   -- [id] = visning fra serveren
local pots = {}       -- [id] = grytas tilstand (bare når du står nær)
local spawned = {}    -- [id] = { table, pot, tray, smoke, kit = { entity, ... } }
local locs = { tanks = {}, pickups = { acetone = {}, pills = {} } }
local locProps = {}
local busy = false
local SPAWN_RANGE = 70.0

local function notify(text, kind) lib.notify({ description = text, type = kind or 'error' }) end
local function itemCount(name) return exports.ox_inventory:Search('count', name) or 0 end

local function loadModel(model)
    if not IsModelInCdimage(model) then return false end
    lib.requestModel(model, 5000)
    return true
end

local function rotate(v, heading)
    local r = math.rad(heading)
    return vec3(v.x * math.cos(r) - v.y * math.sin(r), v.x * math.sin(r) + v.y * math.cos(r), v.z)
end

local function makeProp(model, coords, heading, collision)
    if not loadModel(model) then return nil end
    local e = CreateObjectNoOffset(model, coords.x, coords.y, coords.z, false, false, false)
    SetEntityHeading(e, heading or 0.0)
    FreezeEntityPosition(e, true)
    SetEntityCollision(e, collision ~= false, collision ~= false)
    SetModelAsNoLongerNeeded(model)
    return e
end

local function draw3d(coords, text, scale)
    local on, x, y = World3dToScreen2d(coords.x, coords.y, coords.z)
    if not on then return end
    SetTextScale(0.0, scale or 0.32)
    SetTextFont(4)
    SetTextCentre(true)
    SetTextOutline()
    SetTextColour(255, 255, 255, 230)
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(x, y)
end

local function myCid() local pd = exports.qbx_core:GetPlayerData() return pd and pd.citizenid end
local function isPolice()
    local pd = exports.qbx_core:GetPlayerData()
    local job = pd and pd.job
    return job and (job.type == 'leo' or job.name == 'police') and job.onduty
end

---------------------------------------------------------------------------------------------------
-- Oppsettet (regnes ut fra modellene; alt plasseres etter laveste punkt så ingenting synker ned)
---------------------------------------------------------------------------------------------------

local function bottomOffset(model)
    loadModel(model)
    local min = GetModelDimensions(model)
    return -min.z
end

local function heightOf(model)
    loadModel(model)
    local min, max = GetModelDimensions(model)
    return max.z - min.z
end

local function layoutOf(st)
    loadModel(cfg.tableModel)
    local tmin, tmax = GetModelDimensions(cfg.tableModel)
    local cx, cy = (tmin.x + tmax.x) / 2, (tmin.y + tmax.y) / 2
    local halfW, halfD = (tmax.x - tmin.x) / 2, (tmax.y - tmin.y) / 2
    local base = st.coords.z + bottomOffset(cfg.tableModel)
    local top = base + tmax.z
    local function world(localPos, z)
        local o = rotate(localPos, st.heading)
        return vec3(st.coords.x + o.x, st.coords.y + o.y, z)
    end
    local function onTable(xy, model) return world(vec3(cx + xy.x * halfW, cy + xy.y * halfD, 0.0), top + bottomOffset(model)) end

    local L = { base = base, top = top, kit = {} }
    L.pot = onTable(vec2(0.0, 0.0), cfg.potModel)
    L.tray = onTable(cfg.tray, cfg.trayModel)
    for i, k in ipairs(cfg.kit) do
        local pos
        if k.table then
            pos = onTable(k.table, k.model)
        elseif k.floor then
            pos = world(vec3(cx + halfW + k.floor.x, cy + k.floor.y, 0.0), st.coords.z + bottomOffset(k.model))
        elseif k.on and L.kit[k.on] then
            local under = L.kit[k.on]
            local underModel = cfg.kit[k.on].model
            pos = vec3(under.x, under.y, under.z - bottomOffset(underModel) + heightOf(underModel) + bottomOffset(k.model))
        end
        L.kit[i] = pos
    end
    return L
end

---------------------------------------------------------------------------------------------------
-- Animasjoner
---------------------------------------------------------------------------------------------------

local function animDict(def)
    if def.dict and DoesAnimDictExist(def.dict) then return def.dict, def.clip end
    return A.pourFallback.dict, A.pourFallback.clip
end

local function attachProp(def)
    if not def.prop or not loadModel(def.prop) then return nil end
    local prop = CreateObject(def.prop, 0.0, 0.0, 0.0, true, true, false)
    local pos, rot = def.pos or vec3(0, 0, 0), def.rot or vec3(0, 0, 0)
    AttachEntityToEntity(prop, cache.ped, GetPedBoneIndex(cache.ped, def.bone or 57005), pos.x, pos.y, pos.z, rot.x, rot.y, rot.z, true, true, false, true, 1, true)
    SetModelAsNoLongerNeeded(def.prop)
    return prop
end

--- Spiller en animasjon (med prop i hånda) mens en fremdriftslinje går. Returnerer om den ble fullført.
local function act(label, def, ms, propOverride)
    local dict, clip = animDict(def)
    lib.requestAnimDict(dict)
    local d = propOverride and setmetatable({ prop = propOverride }, { __index = def }) or def
    local prop = attachProp(d)
    TaskPlayAnim(cache.ped, dict, clip, 3.0, 3.0, -1, 49, 0, false, false, false)
    local done = lib.progressBar({ duration = ms or def.ms or 3000, label = label, canCancel = true, disable = { move = true, car = true, combat = true } })
    StopAnimTask(cache.ped, dict, clip, 2.0)
    if prop then DeleteEntity(prop) end
    return done
end

local function face(target)
    TaskTurnPedToFaceCoord(cache.ped, target.x, target.y, target.z, 600)
    Wait(600)
end

---------------------------------------------------------------------------------------------------
-- Bordene i verden
---------------------------------------------------------------------------------------------------

local placePots, unmountPots, makeExtract, addExtract, stir, toTray, dump, smash, pickupTable

local function stopSmoke(s) if s and s.smoke then StopParticleFxLooped(s.smoke, false) s.smoke = nil end end
local function removeTarget(e) if e and DoesEntityExist(e) then exports.ox_target:removeLocalEntity(e) end end

local function clearKit(s)
    stopSmoke(s)
    removeTarget(s.pot)
    if s.pot and DoesEntityExist(s.pot) then DeleteEntity(s.pot) end
    s.pot = nil
    for _, e in ipairs(s.kit) do if DoesEntityExist(e) then DeleteEntity(e) end end
    s.kit = {}
end

local function despawn(id)
    local s = spawned[id]
    if not s then return end
    clearKit(s)
    for _, key in ipairs({ 'table', 'tray' }) do
        removeTarget(s[key])
        if s[key] and DoesEntityExist(s[key]) then DeleteEntity(s[key]) end
    end
    spawned[id] = nil
end

local function spawnKit(id)
    local st, s = stations[id], spawned[id]
    local L = s.layout
    for i, k in ipairs(cfg.kit) do
        if L.kit[i] then
            local e = makeProp(k.model, L.kit[i], st.heading, false)
            if e then s.kit[#s.kit + 1] = e end
        end
    end
    s.pot = makeProp(cfg.potModel, L.pot, st.heading)
    if not s.pot then return end
    exports.ox_target:addLocalEntity(s.pot, {
        { name = 'meth_extract', icon = 'fa-solid fa-flask', label = 'Crude Botanical Extract', distance = 2.0,
          canInteract = function() local v = stations[id] return v and not v.hasPot and not v.tray and not busy and itemCount(cfg.extractItem) > 0 end,
          onSelect = function() addExtract(id) end },
        { name = 'meth_stir', icon = 'fa-solid fa-spoon', label = 'Rør i gryta', distance = 2.0,
          canInteract = function() local p = pots[id] return p and p.stage == 'raw' and not p.stirring and not busy end,
          onSelect = function() stir(id) end },
        { name = 'meth_totray', icon = 'fa-solid fa-hands', label = 'Hell over på brettet', distance = 2.0,
          canInteract = function() local p = pots[id] local v = stations[id] return p and p.stage == 'done' and v and not v.tray and not busy end,
          onSelect = function() toTray(id) end },
        { name = 'meth_dump', icon = 'fa-solid fa-trash', label = 'Tøm gryta', distance = 2.0,
          canInteract = function() local v = stations[id] return v and v.hasPot and not busy end,
          onSelect = function() dump(id) end },
    })
end

local function refreshDecor(id)
    local st, s = stations[id], spawned[id]
    if not st or not s then return end

    -- utstyret
    if st.pots and not s.pot then spawnKit(id)
    elseif not st.pots and s.pot then clearKit(s) end

    -- brettet
    if st.tray and not s.tray then
        s.tray = makeProp(cfg.trayModel, s.layout.tray, st.heading)
        if s.tray then
            exports.ox_target:addLocalEntity(s.tray, {
                { name = 'meth_smash', icon = 'fa-solid fa-hammer', label = 'Knus brettet', distance = 2.0,
                  canInteract = function() local v = stations[id] return v and v.tray and not busy and GetGameTimer() >= (v.tray.readyAtGame or 0) end,
                  onSelect = function() smash(id) end },
            })
        end
    elseif not st.tray and s.tray then
        removeTarget(s.tray)
        DeleteEntity(s.tray)
        s.tray = nil
    end

    -- damp fra gryta mens den koker
    if st.cooking and not s.smoke and s.pot then
        lib.requestNamedPtfxAsset(cfg.smoke.asset)
        UseParticleFxAssetNextCall(cfg.smoke.asset)
        s.smoke = StartParticleFxLoopedOnEntity(cfg.smoke.name, s.pot, 0.0, 0.0, 0.35, 0.0, 0.0, 0.0, cfg.smoke.scale, false, false, false)
        if cfg.smoke.color then SetParticleFxLoopedColour(s.smoke, cfg.smoke.color[1], cfg.smoke.color[2], cfg.smoke.color[3], false) end
    elseif not st.cooking then
        stopSmoke(s)
    end
end

local function spawn(id)
    local st = stations[id]
    if not st or spawned[id] then return end
    local s = { kit = {} }
    s.layout = layoutOf(st)
    s.table = makeProp(cfg.tableModel, vec3(st.coords.x, st.coords.y, s.layout.base), st.heading)
    if not s.table then return end
    spawned[id] = s

    exports.ox_target:addLocalEntity(s.table, {
        { name = 'meth_placepots', icon = 'fa-solid fa-kitchen-set', label = 'Sett ut grytene', distance = 2.0,
          canInteract = function() local v = stations[id] return v and not v.pots and not busy and itemCount(cfg.potsItem) > 0 end,
          onSelect = function() placePots(id) end },
        { name = 'meth_makeextract', icon = 'fa-solid fa-mortar-pestle', label = 'Lag Crude Botanical Extract', distance = 2.0,
          canInteract = function() local v = stations[id] return v and v.pots and not busy end,
          onSelect = function() makeExtract(id) end },
        { name = 'meth_unmount', icon = 'fa-solid fa-box-archive', label = 'Ta ned grytene', distance = 2.0,
          canInteract = function() local v = stations[id] return v and v.pots and not v.hasPot and not v.tray and not busy end,
          onSelect = function() unmountPots(id) end },
        { name = 'meth_pickup', icon = 'fa-solid fa-box', label = 'Pakk sammen bordet', distance = 2.0,
          canInteract = function() local v = stations[id] return v and v.kind == 'placed' and v.owner == myCid() and not v.pots and not busy end,
          onSelect = function() pickupTable(id) end },
        { name = 'meth_seize', icon = 'fa-solid fa-handcuffs', label = 'Beslaglegg labbordet', distance = 2.0,
          canInteract = function() local v = stations[id] return v and v.kind == 'placed' and isPolice() and not busy end,
          onSelect = function() pickupTable(id) end },
    })
    refreshDecor(id)
end

-- Serveren sender hvor mange sekunder brettet har igjen å kjøle; vi regner om til spilltid.
local function setStation(id, view)
    if view and view.tray then view.tray.readyAtGame = GetGameTimer() + (view.tray.left or 0) * 1000 end
    stations[id] = view
end

RegisterNetEvent('shift_drugs:client:methStation', function(id, view)
    if not view then
        stations[id], pots[id] = nil, nil
        despawn(id)
        return
    end
    local old = stations[id]
    setStation(id, view)
    if not view.hasPot then pots[id] = nil end
    if spawned[id] and old and (old.heading ~= view.heading or #(old.coords - view.coords) > 0.01) then despawn(id) end
    refreshDecor(id)
end)

RegisterNetEvent('shift_drugs:client:methState', function(id, pot) pots[id] = pot end)

---------------------------------------------------------------------------------------------------
-- Handlingene
---------------------------------------------------------------------------------------------------

local function guard(fn)
    return function(...)
        if busy then return end
        busy = true
        local ok, err = pcall(fn, ...)
        busy = false
        if not ok then print(('[shift_drugs] meth: %s'):format(err)) end
    end
end

placePots = guard(function(id)
    face(stations[id].coords)
    if not act('Setter ut grytene...', A.place, cfg.placePotsMs) then return end
    local ok, err = lib.callback.await('shift_drugs:server:methPlacePots', false, id)
    if ok then return notify('Grytene er satt ut.', 'inform') end
    notify(({ no_pots = 'Du har ikke kokeutstyr.', already = 'Grytene står allerede ute.', too_far = 'Du står for langt unna.' })[err] or 'Det gikk ikke.')
end)

unmountPots = guard(function(id)
    face(stations[id].coords)
    if not act('Tar ned grytene...', A.place, cfg.placePotsMs) then return end
    local ok, err = lib.callback.await('shift_drugs:server:methUnmountPots', false, id)
    if ok then return notify('Grytene er tatt ned.', 'inform') end
    notify(({ busy = 'Gryta eller brettet er i bruk.', inventory_full = 'Du har ikke plass.', too_far = 'Du står for langt unna.' })[err] or 'Det gikk ikke.')
end)

makeExtract = guard(function(id)
    for _, part in ipairs(cfg.extractRecipe) do
        local have = 0
        for _, item in ipairs(part.items) do have = math.max(have, itemCount(item)) end
        if have < part.count then return notify(('Du trenger %dx %s.'):format(part.count, part.label)) end
    end
    face(stations[id].coords)
    if not act('Lager Crude Botanical Extract...', A.mix, cfg.extractMs) then return end
    local ok, err, count, label = lib.callback.await('shift_drugs:server:methMakeExtract', false, id)
    if ok then return notify('Du laget Crude Botanical Extract.', 'success') end
    if err == 'missing' then return notify(('Du trenger %dx %s.'):format(count, label)) end
    notify(({ inventory_full = 'Du har ikke plass.', too_far = 'Du står for langt unna.' })[err] or 'Det gikk ikke.')
end)

addExtract = guard(function(id)
    local s = spawned[id]
    if not s or not s.pot then return end
    face(GetEntityCoords(s.pot))
    if not act('Heller i extracten...', A.pour, cfg.pourMs) then return end
    local ok, err = lib.callback.await('shift_drugs:server:methAddExtract', false, id)
    if not ok then notify(({ busy = 'Det er allerede noe i gryta.', tray = 'Knus brettet først.', no_extract = 'Du har ingen extract.', too_far = 'Du står for langt unna.' })[err] or 'Det gikk ikke.') end
end)

stir = guard(function(id)
    local s = spawned[id]
    if not s or not s.pot then return end
    face(GetEntityCoords(s.pot))
    local ok, err = lib.callback.await('shift_drugs:server:methStirStart', false, id)
    if not ok then return notify(err == 'busy' and 'Noen andre rører allerede.' or 'Det er ingenting å røre i.') end
    act('Rører i gryta...', A.stir, cfg.stirMaxSeconds * 1000)
    local _, stage = lib.callback.await('shift_drugs:server:methStirStop', false, id)
    if stage == 'done' then notify('Satsen er ferdig. Hell den over på brettet.', 'success') end
end)

toTray = guard(function(id)
    local s = spawned[id]
    if not s or not s.pot then return end
    face(GetEntityCoords(s.pot))
    SetEntityVisible(s.pot, false, false)
    local done = act('Heller over på brettet...', A.carry, A.carry.ms, cfg.potModel)
    if DoesEntityExist(s.pot) then SetEntityVisible(s.pot, true, false) end
    if not done then return end
    local ok, res = lib.callback.await('shift_drugs:server:methToTray', false, id)
    if ok then return notify(('Helt over på brettet. La det kjøle seg i %d sekunder.'):format(cfg.coolingSeconds), 'success') end
    notify(({ tray = 'Brettet er ikke tomt.', not_done = 'Satsen er ikke ferdig ennå.' })[res] or 'Det gikk ikke.')
end)

dump = guard(function(id)
    if lib.alertDialog({ header = 'Tøm gryta', content = 'Alt i gryta går tapt.', centered = true, cancel = true }) ~= 'confirm' then return end
    lib.callback.await('shift_drugs:server:methDump', false, id)
end)

smash = guard(function(id)
    local s = spawned[id]
    if not s or not s.tray then return end
    face(GetEntityCoords(s.tray))
    TaskStartScenarioInPlace(cache.ped, A.hammer.scenario, 0, true)
    local done = lib.progressBar({ duration = A.hammer.ms, label = 'Knuser brettet...', canCancel = true, disable = { move = true, car = true, combat = true } })
    ClearPedTasks(cache.ped)
    if not done then return end
    local ok, state, amount = lib.callback.await('shift_drugs:server:methSmash', false, id)
    if not ok then
        if state == 'hot' then notify('Brettet er fortsatt varmt.', 'inform')
        elseif state == 'inventory_full' then notify('Du har ikke plass.') end
        return
    end
    if state == 'done' then notify(('Du fikk %d gram metamfetamin.'):format(amount), 'success') end
end)

pickupTable = guard(function(id)
    face(stations[id].coords)
    if not act('Pakker sammen labbordet...', A.place, 5000) then return end
    local ok, res = lib.callback.await('shift_drugs:server:pickupMethTable', false, id)
    if ok then return notify(res and 'Labbordet er beslaglagt.' or 'Du pakket sammen labbordet.', 'success') end
    notify(({ pots = 'Ta ned grytene først.', inventory_full = 'Du har ikke plass til bordet.', not_owner = 'Det er ikke ditt bord.' })[res] or 'Det gikk ikke.')
end)

---------------------------------------------------------------------------------------------------
-- Tekst over gryta, giftig damp
---------------------------------------------------------------------------------------------------

local function potLine(pot)
    if pot.stage == 'done' then return 'Ferdig - hell over på brettet' end
    if pot.burning then return ('Brenner seg fast - rør!  %d %%'):format(pot.progress) end
    if pot.stirring then return ('Røres  %d %%'):format(pot.progress) end
    return ('Koker  %d %%  ·  rør innen %d s'):format(pot.progress, pot.stirIn or 0)
end

local function gasMaskOn()
    local drawable = GetPedDrawableVariation(cache.ped, 1)
    for _, mask in ipairs(cfg.fumes.masks) do if mask == drawable then return true end end
    return false
end

local fumes, fumesActive, lastCough = 0.0, false, 0
local F = cfg.fumes

local function collapse()
    if lib.progressActive() then lib.cancelProgress() end
    ShakeGameplayCam('DRUNK_SHAKE', 1.0)
    SetPedToRagdoll(cache.ped, F.collapseMs, F.collapseMs, 0, false, false, false)
    notify('Du klarer ikke å puste i dampen.', 'error')
    SetTimeout(F.collapseMs, function() StopGameplayCamShaking(false) end)
end

-- Ytelse: gryta og brettet er frosne props, så posisjonen er den fra
-- oppsettet (s.layout) - ingen GetEntityCoords per frame. Tråden går bare
-- hvert bilde når det faktisk står en tekst å tegne (før: også ved en tom
-- gryte innen 4 m). Gassmasken sjekkes to ganger i sekundet.
local maskOn, nextMaskCheck = false, 0

CreateThread(function()
    local last = GetGameTimer()
    while true do
        local sleep = 500
        local now = GetGameTimer()
        local dt = (now - last) / 1000
        last = now
        local pos = GetEntityCoords(cache.ped)
        local exposed = false
        for id, st in pairs(stations) do
            local s = spawned[id]
            if s and s.pot then
                local potPos = s.layout.pot
                local d = #(pos - potPos)
                if st.cooking and d <= F.range then exposed = true end
                if d <= cfg.textRange then
                    local p = pots[id]
                    if p then
                        sleep = 0
                        draw3d(potPos + vec3(0.0, 0.0, 0.6), potLine(p), 0.34)
                    end
                end
            end
            if s and s.tray and st.tray and #(pos - s.layout.tray) <= cfg.textRange then
                sleep = 0
                local left = (st.tray.readyAtGame or 0) - now
                local text = left > 0 and ('Kjøles  %d s'):format(math.ceil(left / 1000)) or ('Knus brettet  (%d/%d)'):format(st.tray.hits or 0, cfg.smashHits)
                draw3d(s.layout.tray + vec3(0.0, 0.0, 0.2), text, 0.3)
            end
        end

        if exposed and now >= nextMaskCheck then maskOn, nextMaskCheck = gasMaskOn(), now + 500 end

        -- Damp uten gassmaske: hoste, ristende skjerm og til slutt kollaps.
        if exposed and not maskOn then fumes = math.min(F.collapseAt, fumes + F.perSecond * dt)
        else fumes = math.max(0.0, fumes - F.recoverPerSecond * dt) end
        if fumes >= F.coughAt and not fumesActive then AnimpostfxPlay(F.effect, 0, true) fumesActive = true
        elseif fumes < F.coughAt / 2 and fumesActive then AnimpostfxStop(F.effect) fumesActive = false end
        if fumes >= F.collapseAt then
            fumes = F.afterCollapse
            collapse()
        elseif fumes >= F.coughAt and now - lastCough > 8000 then
            lastCough = now
            ShakeGameplayCam('SMALL_EXPLOSION_SHAKE', 0.08)
            if not busy then
                lib.requestAnimDict(A.cough.dict)
                TaskPlayAnim(cache.ped, A.cough.dict, A.cough.clip, 3.0, 3.0, 3000, 48, 0, false, false, false)
            end
        end
        Wait(sleep)
    end
end)

---------------------------------------------------------------------------------------------------
-- Innsamlingssteder (tanker og hentesteder)
---------------------------------------------------------------------------------------------------

local tapTank, takePickup

local function syncLocProp(kind, i, entry, model, label, onSelect, visible)
    local key = kind .. ':' .. i
    local e = locProps[key]
    if e and not visible then
        exports.ox_target:removeLocalEntity(e)
        DeleteEntity(e)
        locProps[key] = nil
        return
    end
    if e or not visible then return end
    local prop = makeProp(model, vec3(entry.x, entry.y, entry.z), entry.h)
    if not prop then return end
    locProps[key] = prop
    exports.ox_target:addLocalEntity(prop, { { name = key, icon = 'fa-solid fa-hand', label = label, distance = 2.0, onSelect = onSelect } })
end

local function refreshLocations(pos)
    for i, t in ipairs(locs.tanks) do
        syncLocProp('tank', i, t, cfg.tank.model, 'Tapp ammoniakk', function() tapTank(i) end, #(pos - vec3(t.x, t.y, t.z)) < SPAWN_RANGE)
    end
    for kind, list in pairs(locs.pickups) do
        local def = cfg.pickups[kind]
        for i, p in ipairs(list) do
            syncLocProp(kind, i, p, def.model, def.label, function() takePickup(kind, i) end, #(pos - vec3(p.x, p.y, p.z)) < SPAWN_RANGE and p.ready)
        end
    end
end

local function clearLocations()
    for key, e in pairs(locProps) do exports.ox_target:removeLocalEntity(e) DeleteEntity(e) locProps[key] = nil end
end

RegisterNetEvent('shift_drugs:client:methLocations', function(data)
    clearLocations()
    locs = data
    refreshLocations(GetEntityCoords(cache.ped))
end)

CreateThread(function()
    while not LocalPlayer.state.isLoggedIn do Wait(1000) end
    local init = lib.callback.await('shift_drugs:server:methInit', false)
    if init then
        for _, v in ipairs(init.stations) do setStation(v.id, v) end
        locs = init.locations
    end
    while true do
        local pos = GetEntityCoords(cache.ped)
        for id, st in pairs(stations) do
            local nearby = #(pos - st.coords) < SPAWN_RANGE
            if nearby and not spawned[id] then spawn(id) elseif not nearby and spawned[id] then despawn(id) end
        end
        refreshLocations(pos)
        Wait(1500)
    end
end)

---------------------------------------------------------------------------------------------------
-- Sette ned labbordet (item-bruk)
---------------------------------------------------------------------------------------------------

local placing = false

local function groundAt(x, y, z)
    local found, gz = GetGroundZFor_3dCoord(x, y, z + 1.0, false)
    return found and gz or z - 1.0
end

local function useMethTable()
    if placing or busy then return end
    if cache.vehicle then return notify('Du kan ikke sette ned bordet i et kjøretøy.') end
    placing = true
    lib.requestModel(cfg.tableModel)
    local ghost = CreateObject(cfg.tableModel, 0.0, 0.0, 0.0, false, false, false)
    SetEntityAlpha(ghost, 160, false)
    SetEntityCollision(ghost, false, false)
    FreezeEntityPosition(ghost, true)
    local heading = GetEntityHeading(cache.ped)
    local lift = bottomOffset(cfg.tableModel)
    lib.showTextUI('[E] Sett ned  ·  [←/→] Roter  ·  [Backspace] Avbryt')

    local result
    while placing do
        Wait(0)
        DisableControlAction(0, 38, true)
        local off = GetOffsetFromEntityInWorldCoords(cache.ped, 0.0, cfg.placeDistance, 0.0)
        local z = groundAt(off.x, off.y, off.z)
        SetEntityCoordsNoOffset(ghost, off.x, off.y, z + lift, false, false, false)
        if IsControlPressed(0, 174) then heading = heading + 1.5 end
        if IsControlPressed(0, 175) then heading = heading - 1.5 end
        SetEntityHeading(ghost, heading)
        if IsDisabledControlJustPressed(0, 38) then result = vec3(off.x, off.y, z) break end
        if IsControlJustPressed(0, 177) or cache.vehicle or IsEntityDead(cache.ped) then break end
    end

    lib.hideTextUI()
    DeleteEntity(ghost)
    SetModelAsNoLongerNeeded(cfg.tableModel)
    placing = false
    if not result then return end

    if not lib.progressBar({ duration = 5000, label = 'Setter opp labbordet', canCancel = true, disable = { move = true, car = true, combat = true }, anim = { dict = 'mp_common', clip = 'givetake1_a' } }) then return end
    local ok, err = lib.callback.await('shift_drugs:server:placeMethTable', false, { x = result.x, y = result.y, z = result.z }, heading)
    if ok then return notify('Labbordet står klart. Sett fram ingrediensene.', 'success') end
    notify(({
        too_far = 'Du står for langt unna.',
        in_vehicle = 'Du kan ikke sette ned bordet i et kjøretøy.',
        has_table = 'Du har allerede et labbord stående ute.',
        occupied = 'Det står allerede et bord her.',
        no_item = 'Du har ikke noe labbord.',
    })[err] or 'Klarte ikke å sette ned bordet.')
end
exports('useMethTable', useMethTable)

---------------------------------------------------------------------------------------------------
-- Innsamling
---------------------------------------------------------------------------------------------------

CreateThread(function()
    local models = {}
    for model in pairs(cfg.battery.wrecks) do models[#models + 1] = model end
    exports.ox_target:addModel(models, {
        { name = 'meth_wreck', icon = 'fa-solid fa-car-battery', label = 'Let etter bilbatteri', distance = 2.5,
          onSelect = function(d)
              TaskStartScenarioInPlace(cache.ped, 'PROP_HUMAN_BUM_BIN', 0, true)
              local done = lib.progressBar({ duration = cfg.battery.searchMs, label = 'Leter etter bilbatteri', canCancel = true, disable = { move = true, car = true, combat = true } })
              ClearPedTasks(cache.ped)
              if not done then return end
              local c = GetEntityCoords(d.entity)
              local ok, err = lib.callback.await('shift_drugs:server:methWreck', false, { x = c.x, y = c.y, z = c.z }, GetEntityModel(d.entity))
              if ok then return notify('Du fant et bilbatteri.', 'success') end
              notify(({ searched = 'Noen har allerede tatt batteriet her.', tired = 'Du har lett nok for nå. Ta en pause.', nothing = 'Batteriet var ødelagt.', inventory_full = 'Du har ikke plass.' })[err] or 'Fant ingenting.', 'inform')
          end },
    })
end)

--- Bruk på `used_car_battery`: åpne batteriet med et minispill.
local function openCarBattery()
    if itemCount(cfg.battery.item) < 1 then return end
    TaskStartScenarioInPlace(cache.ped, 'PROP_HUMAN_PARKING_METER', 0, true)
    local done = lib.progressBar({ duration = cfg.battery.openMs, label = 'Skrur opp batteriet', canCancel = true, disable = { move = true, car = true, combat = true } })
    if not done then ClearPedTasks(cache.ped) return end
    local passed = exports['tgg-minigames']:SkillBar({ segmentSpeed = 90, targetZoneSize = 10, hitsRequired = 3, minimalMode = false }) == true
    ClearPedTasks(cache.ped)
    local ok, item = lib.callback.await('shift_drugs:server:methOpenBattery', false, passed)
    if not ok then return end
    if not item then return notify('Du ødela battericellene.') end
    notify(item == 'lithium' and 'Du fikk ut en ren litiumplate.' or 'Litiumplaten var korrodert.', item == 'lithium' and 'success' or 'inform')
end
exports('openCarBattery', openCarBattery)

tapTank = function(i)
    TaskStartScenarioInPlace(cache.ped, 'PROP_HUMAN_PARKING_METER', 0, true)
    local done = lib.progressBar({ duration = cfg.tank.tapMs, label = 'Tapper ammoniakk', canCancel = true, disable = { move = true, car = true, combat = true } })
    ClearPedTasks(cache.ped)
    if not done then return end
    local ok, res, wait = lib.callback.await('shift_drugs:server:methTank', false, i)
    if ok then return notify(('Du tappet ammoniakk (%d igjen i tanken).'):format(res), 'success') end
    if res == 'empty' then return notify(('Tanken er tom. Fylles om ca. %d min.'):format(math.ceil((wait or 0) / 60)), 'inform') end
    notify(({ inventory_full = 'Du har ikke plass.', too_far = 'Du står for langt unna.' })[res] or 'Det gikk ikke.')
end

takePickup = function(kind, i)
    local def = cfg.pickups[kind]
    local done = lib.progressBar({ duration = def.takeMs, label = def.label, canCancel = true, disable = { move = true, car = true, combat = true }, anim = { dict = 'mp_common', clip = 'givetake1_a' } })
    if not done then return end
    local ok, res = lib.callback.await('shift_drugs:server:methPickup', false, kind, i)
    if ok then return notify(('Du tok %d.'):format(res), 'success') end
    notify(({ gone = 'Noen har allerede tatt det.', inventory_full = 'Du har ikke plass.', too_far = 'Du står for langt unna.' })[res] or 'Det gikk ikke.')
end

---------------------------------------------------------------------------------------------------
-- /methoppsett (admin): legg til eller fjern steder der du står
---------------------------------------------------------------------------------------------------

local function addHere(kind)
    local c = GetEntityCoords(cache.ped)
    local pos, h = c, GetEntityHeading(cache.ped)
    if kind == 'station' then
        local off = GetOffsetFromEntityInWorldCoords(cache.ped, 0.0, cfg.placeDistance, 0.0)
        pos = vec3(off.x, off.y, groundAt(off.x, off.y, off.z))
    else
        pos = vec3(c.x, c.y, groundAt(c.x, c.y, c.z))
    end
    local ok = lib.callback.await('shift_drugs:server:methLocationAdd', false, kind, { x = pos.x, y = pos.y, z = pos.z }, h)
    notify(ok and 'Lagret.' or 'Ingen tilgang.', ok and 'success' or 'error')
end

RegisterCommand('methoppsett', function()
    if not LocalPlayer.state.shiftAdmin then return end
    lib.registerContext({
        id = 'methoppsett',
        title = 'Meth-oppsett',
        options = {
            { title = 'Fast kokebenk foran meg', icon = 'flask', onSelect = function() addHere('station') end },
            { title = 'Ammoniakktank her', icon = 'gas-pump', onSelect = function() addHere('tank') end },
            { title = 'Aceton her', icon = 'bottle-droplet', onSelect = function() addHere('acetone') end },
            { title = 'Forkjølelsestabletter her', icon = 'pills', onSelect = function() addHere('pills') end },
            { title = 'Fjern nærmeste', icon = 'trash', onSelect = function()
                local ok, kind = lib.callback.await('shift_drugs:server:methLocationRemove', false)
                notify(ok and ('Fjernet (%s).'):format(kind) or 'Fant ingenting innen 3 meter.', ok and 'success' or 'error')
            end },
        },
    })
    lib.showContext('methoppsett')
end, false)

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    if fumesActive then AnimpostfxStop(cfg.fumes.effect) end
    for id in pairs(spawned) do despawn(id) end
    clearLocations()
end)
