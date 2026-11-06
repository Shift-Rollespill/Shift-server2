-- shift_dialog: serverlogikk. Alt som gir eller tar items valideres her.

local RES = GetCurrentResourceName()
local JOB = Config.Job
local BOX = Config.BoxItem

local jobs = {}        -- [source] = aktiv jobb
local cooldowns = {}   -- ['<karakter>:<citizenid>'] = os.time() når man kan ta en ny jobb (felles for alle jobbtyper)
local lastCraft = {}

---------------------------------------------------------------------------
-- Hjelpere
---------------------------------------------------------------------------

local function character(id)
    return type(id) == 'string' and Config.Characters[id] or nil
end

-- Replikk fra karakterens fil (characters/<id>.lua), med reserve-tekst
local function line(ch, key, fallback, ...)
    local text = (ch and ch.lines and ch.lines[key]) or fallback
    if type(text) == 'table' then text = text[math.random(#text)] end
    if select('#', ...) > 0 then return text:format(...) end
    return text
end

local function citizenId(src)
    local player = exports.qbx_core:GetPlayer(src)
    return player and player.PlayerData.citizenid
end

local function playerCoords(src)
    return GetEntityCoords(GetPlayerPed(src))
end

local function charCoords(ch)
    return vec3(ch.coords.x, ch.coords.y, ch.coords.z)
end

local function near(src, ch)
    return #(playerCoords(src) - charCoords(ch)) <= 10.0
end

local function count(src, item)
    return exports.ox_inventory:Search(src, 'count', item) or 0
end

local function itemLabel(name)
    if Config.IngredientLabels[name] then return Config.IngredientLabels[name] end
    local data = exports.ox_inventory:Items(name)
    return data and data.label or name
end

local function hasJob(ch, typeId)
    for _, id in ipairs(ch.jobs or {}) do
        if id == typeId then return true end
    end
    return false
end

local function jobVehicle(job)
    if not job or not job.netId then return end
    local veh = NetworkGetEntityFromNetworkId(job.netId)
    if veh ~= 0 and DoesEntityExist(veh) then return veh end
end

local function deleteJobVehicle(src, job)
    local veh = jobVehicle(job)
    if veh then
        pcall(function() exports.shift_vehiclekeys:RemoveKeys(src, veh, true) end)
        DeleteEntity(veh)
    end
end

---------------------------------------------------------------------------
-- Eskene: ligger i bagasjerommet når man får bilen. Tingene skal sorteres oppi.
---------------------------------------------------------------------------

CreateThread(function()
    local whitelist, maxW = {}, 0
    for _, t in pairs(Config.JobTypes) do
        whitelist[#whitelist + 1] = t.jobItem
        local data = exports.ox_inventory:Items(t.jobItem)
        if data and data.weight and data.weight > maxW then maxW = data.weight end
    end
    exports.ox_inventory:setContainerProperties(BOX, {
        slots = JOB.perBox,
        maxWeight = JOB.boxMaxWeight or (math.max(maxW, 1) * JOB.perBox * 2),
        whitelist = whitelist,
    })
end)

local function invCount(inv, item)
    local ok, c = pcall(function() return exports.ox_inventory:GetItemCount(inv, item) end)
    return ok and c or 0
end

local function trunkId(job)
    if job.trunkId then return job.trunkId end
    local veh = jobVehicle(job)
    if not veh then return end
    local plate = (GetVehicleNumberPlateText(veh) or job.plate or ''):gsub('^%s+', ''):gsub('%s+$', '')
    local id = 'trunk' .. plate
    -- GetInventoryItems laster bagasjerommet hvis det ikke finnes ennå
    local ok, items = pcall(function() return exports.ox_inventory:GetInventoryItems(id) end)
    if ok and items then job.trunkId = id end
    return job.trunkId
end

-- Legger riktig antall esker i bagasjerommet (venter til bilen er klar).
-- Bagasjerommet tømmes først, så det ikke ligger tilfeldige ting der.
local function stockBoxes(src, job)
    local boxes = math.ceil(job.total / JOB.perBox)
    CreateThread(function()
        if not exports.ox_inventory:Items(BOX) then
            print(('[shift_dialog] Itemet %s finnes ikke i ox_inventory. Restart ox_inventory etter at items.lua er oppdatert.'):format(BOX))
            return
        end
        for _ = 1, 15 do
            Wait(1000)
            if jobs[src] ~= job then return end
            local id = trunkId(job)
            if id then
                pcall(function() exports.ox_inventory:ClearInventory(id) end)
                local ok, added, reason = pcall(function() return exports.ox_inventory:AddItem(id, BOX, boxes) end)
                if ok and added then
                    print(('[shift_dialog] La %d esker i %s.'):format(boxes, id))
                    return
                end
                print(('[shift_dialog] Kunne ikke legge esker i %s: %s'):format(id, tostring(reason or added)))
            else
                print('[shift_dialog] Venter på bagasjerommet til varebilen ...')
            end
        end
        print('[shift_dialog] Fant ikke bagasjerommet, gir eskene til spilleren i stedet.')
        exports.ox_inventory:AddItem(src, BOX, boxes)
    end)
end

-- Går gjennom eskene i en inventory: returnerer { {id = containerId, count = n}, ... }, totalt
local function boxesIn(inv, item)
    local list, total = {}, 0
    local ok, items = pcall(function() return exports.ox_inventory:GetInventoryItems(inv) end)
    if not ok or not items then return list, 0 end
    for _, slot in pairs(items) do
        local cid = slot.name == BOX and slot.metadata and slot.metadata.container
        if cid then
            pcall(function() exports.ox_inventory:GetContainerFromSlot(inv, slot.slot) end) -- laster esken
            local n = invCount(cid, item)
            list[#list + 1] = { id = cid, count = n }
            total = total + n
        end
    end
    return list, total
end

-- Fjerner jobb-items og esker fra spilleren og bilen (avbryt / levering / logg ut)
local function clearJobItems(src, job)
    local t = Config.JobTypes[job.type]
    if not t then return end
    for _, inv in ipairs({ src, trunkId(job) }) do
        if inv then
            for _, b in ipairs((boxesIn(inv, t.jobItem))) do
                if b.count > 0 then pcall(function() exports.ox_inventory:RemoveItem(b.id, t.jobItem, b.count) end) end
            end
            local loose = invCount(inv, t.jobItem)
            if loose > 0 then pcall(function() exports.ox_inventory:RemoveItem(inv, t.jobItem, loose) end) end
            local boxes = invCount(inv, BOX)
            if boxes > 0 then pcall(function() exports.ox_inventory:RemoveItem(inv, BOX, boxes) end) end
        end
    end
end

---------------------------------------------------------------------------
-- Rykte hos karakteren (lagres, så det overlever restart)
---------------------------------------------------------------------------

local function repKey(charId, cid) return ('rep:%s:%s'):format(charId, cid) end

local function getRepCount(charId, cid)
    return GetResourceKvpInt(repKey(charId, cid)) or 0
end

local function repLevel(count)
    local idx = 1
    for i, lvl in ipairs(Config.Reputation) do
        if count >= lvl.jobs then idx = i end
    end
    return idx, Config.Reputation[idx]
end

local function repInfo(charId, cid)
    local n = cid and getRepCount(charId, cid) or 0
    local idx, lvl = repLevel(n)
    local nextLvl = Config.Reputation[idx + 1]
    return { level = idx, name = lvl.name, count = n, next = nextLvl and nextLvl.jobs or nil, nextName = nextLvl and nextLvl.name or nil }
end

-- Felles ventetid: etter en jobb må man vente uansett hvilken jobb man tar neste gang
local function cooldownLeft(charId, cid)
    local t = cooldowns[('%s:%s'):format(charId, cid)]
    return t and math.max(0, t - os.time()) or 0
end

local function setCooldown(charId, cid, typeId, cancelled)
    local _, lvl = repLevel(getRepCount(charId, cid))
    local secs = cancelled and JOB.cancelCooldown or (lvl.cooldown * 60)
    cooldowns[('%s:%s'):format(charId, cid)] = os.time() + secs
end

---------------------------------------------------------------------------
-- Bearbeiding hos karakteren (lagres, så det overlever restart)
---------------------------------------------------------------------------

local function pendingKey(charId, cid) return ('pending:%s:%s'):format(charId, cid) end

local function getPending(charId, cid)
    local raw = GetResourceKvpString(pendingKey(charId, cid))
    if not raw then return {} end
    local ok, data = pcall(json.decode, raw)
    return ok and type(data) == 'table' and data or {}
end

local function setPending(charId, cid, list)
    if #list == 0 then
        DeleteResourceKvp(pendingKey(charId, cid))
    else
        SetResourceKvp(pendingKey(charId, cid), json.encode(list))
    end
end

local function pendingSummary(charId, cid)
    local now = os.time()
    local ready, waiting = {}, {}
    for _, p in ipairs(getPending(charId, cid)) do
        if p.readyAt <= now then
            ready[#ready + 1] = { label = itemLabel(p.item), count = p.count }
        else
            waiting[#waiting + 1] = { label = itemLabel(p.item), count = p.count, minutes = math.ceil((p.readyAt - now) / 60) }
        end
    end
    return { ready = ready, waiting = waiting }
end

---------------------------------------------------------------------------
-- Data til dialogen
---------------------------------------------------------------------------

local function recipesFor(src, ch)
    local list = {}
    for i, r in ipairs(ch.recipes or {}) do
        local ingredients, canAfford = {}, true
        for item, need in pairs(r.ingredients) do
            local have = count(src, item)
            if have < need then canAfford = false end
            ingredients[#ingredients + 1] = { label = itemLabel(item), need = need, have = have, money = item == 'money' }
        end
        table.sort(ingredients, function(a, b) return a.label < b.label end)
        list[i] = { label = r.label, phrase = r.phrase, pitch = r.pitch, ingredients = ingredients, canAfford = canAfford, jobs = r.jobs or {} }
    end
    return list
end

local function jobTypesFor(src, ch)
    local list = {}
    for _, id in ipairs(ch.jobs or {}) do
        local t = Config.JobTypes[id]
        if t then
            list[#list + 1] = {
                id = id,
                label = t.label,
                pitch = (ch.jobPitches and ch.jobPitches[id]) or '',
                rawLabel = t.rawLabel,
                toolLabel = t.toolLabel,
                hasTool = count(src, t.tool) > 0,
                outputLabel = itemLabel(t.output.item),
                minutes = t.processMinutes,
            }
        end
    end
    return list
end

local function publicJob(job)
    if not job then return nil end
    local t = Config.JobTypes[job.type]
    local areas = {}
    for i, a in ipairs(job.areas) do
        areas[i] = { coords = a.coords, radius = a.radius, done = a.done, needed = a.needed, spots = a.spots }
    end
    return {
        char = job.char,
        type = job.type,
        label = t.label,
        rawLabel = t.rawLabel,
        netId = job.netId,
        areas = areas,
        current = job.current,
        loaded = job.loaded,
        total = job.total,
        done = job.loaded >= job.total,
    }
end

lib.callback.register('shift_dialog:getStatus', function(src, charId)
    local ch = character(charId)
    if not ch then return false end
    local cid = citizenId(src)
    local left = {}
    if cid then
        for _, id in ipairs(ch.jobs or {}) do left[id] = cooldownLeft(charId, cid, id) end
    end

    -- En jobb hos en annen karakter vises ikke her
    local job = jobs[src]
    if job and job.char ~= charId then job = nil end

    return {
        job = publicJob(job),
        otherJob = jobs[src] ~= nil and job == nil,
        cooldowns = left,
        rep = repInfo(charId, cid),
        recipes = recipesFor(src, ch),
        jobTypes = jobTypesFor(src, ch),
        pending = cid and pendingSummary(charId, cid) or { ready = {}, waiting = {} },
    }
end)

---------------------------------------------------------------------------
-- Kjøp
---------------------------------------------------------------------------

lib.callback.register('shift_dialog:craft', function(src, charId, index)
    local ch = character(charId)
    if not ch then return false end
    local r = type(index) == 'number' and ch.recipes and ch.recipes[index]
    if not r then return false, line(ch, 'noCraft', 'Det lager jeg ikke.') end
    if not near(src, ch) then return false, line(ch, 'tooFar', 'Du er for langt unna.') end

    local now = os.time()
    if lastCraft[src] and now - lastCraft[src] < 3 then return false, line(ch, 'slowDown', 'Én ting om gangen.') end
    lastCraft[src] = now

    for item, need in pairs(r.ingredients) do
        if count(src, item) < need then
            return false, line(ch, 'cantAfford', 'Du har ikke det som trengs.'), recipesFor(src, ch)
        end
    end

    local amount = r.count or 1
    if not exports.ox_inventory:CanCarryItem(src, r.item, amount) then
        return false, line(ch, 'noRoom', 'Du har ikke plass til den.'), recipesFor(src, ch)
    end

    local removed = {}
    for item, need in pairs(r.ingredients) do
        if exports.ox_inventory:RemoveItem(src, item, need) then
            removed[item] = need
        else
            for back, n in pairs(removed) do exports.ox_inventory:AddItem(src, back, n) end
            return false, 'Noe gikk galt. Prøv igjen.', recipesFor(src, ch)
        end
    end

    if not exports.ox_inventory:AddItem(src, r.item, amount) then
        for back, n in pairs(removed) do exports.ox_inventory:AddItem(src, back, n) end
        return false, 'Noe gikk galt. Prøv igjen.', recipesFor(src, ch)
    end

    return true, { label = r.label, count = amount }, recipesFor(src, ch)
end)

---------------------------------------------------------------------------
-- Punkter merket på kartet (data/spots.json), lagres med /jobbpunkt
---------------------------------------------------------------------------

-- Punkter som nylig er brukt (alle spillere): [nøkkel] = os.time() når de kan brukes igjen
local usedProps = {}
local spots = {}

local function propKey(c)
    return ('%d:%d:%d'):format(math.floor(c.x + 0.5), math.floor(c.y + 0.5), math.floor(c.z + 0.5))
end

local function loadSpots()
    local raw = LoadResourceFile(RES, 'data/spots.json')
    local ok, data = pcall(json.decode, raw or '')
    spots = (ok and type(data) == 'table') and data or {}
    for id in pairs(Config.JobTypes) do spots[id] = spots[id] or {} end
end

local function saveSpots()
    SaveResourceFile(RES, 'data/spots.json', json.encode(spots, { indent = true }), -1)
    TriggerClientEvent('shift_dialog:spots', -1, spots)
end

loadSpots()

-- Deler punktene inn i områder: punkter som henger sammen (hvert punkt innen
-- JOB.areaLink meter fra et annet punkt i samme område) blir ett område.
-- Ulike steder i en by blir derfor egne områder så lenge det er avstand mellom dem.
local function clusters(list, link)
    local n = #list
    local parent = {}
    for i = 1, n do parent[i] = i end
    local function find(i)
        while parent[i] ~= i do
            parent[i] = parent[parent[i]]
            i = parent[i]
        end
        return i
    end
    for i = 1, n do
        for j = i + 1, n do
            if #(list[i].xy - list[j].xy) <= link then parent[find(i)] = find(j) end
        end
    end
    local groups, order = {}, {}
    for i = 1, n do
        local r = find(i)
        if not groups[r] then groups[r] = {} order[#order + 1] = r end
        local g = groups[r]
        g[#g + 1] = list[i]
    end
    local out = {}
    for _, r in ipairs(order) do out[#out + 1] = groups[r] end
    return out
end

-- Velger ett tilfeldig område med nok ledige punkter (små grupper slås sammen med nærmeste)
local function pickAreas(typeId)
    local list = {}
    local now = os.time()
    for _, sp in ipairs(spots[typeId] or {}) do
        local c = vec3(sp.x, sp.y, sp.z)
        if not (usedProps[propKey(c)] and usedProps[propKey(c)] > now) then list[#list + 1] = c end
    end

    -- Små grupper (færre enn minPerArea punkter) legges til nærmeste store område
    local big, small = {}, {}
    local link = (Config.JobTypes[typeId] and Config.JobTypes[typeId].areaLink) or JOB.areaLink
    for _, g in ipairs(clusters(list, link)) do
        if #g >= JOB.minPerArea then big[#big + 1] = g else small[#small + 1] = g end
    end
    for _, g in ipairs(small) do
        local best, bestD
        for _, b in ipairs(big) do
            for _, a in ipairs(g) do
                for _, c in ipairs(b) do
                    local d = #(a.xy - c.xy)
                    if not bestD or d < bestD then best, bestD = b, d end
                end
            end
        end
        if best then
            for _, a in ipairs(g) do best[#best + 1] = a end
        end
    end
    local candidates = big
    if #candidates == 0 then return {} end

    local g = candidates[math.random(#candidates)]
    for i = #g, 2, -1 do
        local j = math.random(i)
        g[i], g[j] = g[j], g[i]
    end

    local pick, sum = {}, vec3(0, 0, 0)
    for i = 1, math.min(JOB.perArea, #g) do
        pick[i] = g[i]
        sum = sum + g[i]
    end
    local center = sum / #pick
    local radius = 0.0
    for _, c in ipairs(pick) do radius = math.max(radius, #(c - center)) end
    return { { coords = center, radius = radius + 30.0, spots = pick, needed = #pick, done = 0 } }
end

---------------------------------------------------------------------------
-- Jobb
---------------------------------------------------------------------------

lib.callback.register('shift_dialog:startJob', function(src, charId, typeId, suggestedSpawn)
    local ch = character(charId)
    if not ch then return false end
    local t = type(typeId) == 'string' and Config.JobTypes[typeId]
    if not t or not hasJob(ch, typeId) then return false, 'Den jobben har jeg ikke.' end
    if jobs[src] then return false, line(ch, 'busy', 'Du er allerede i gang med en jobb.') end
    if not near(src, ch) then return false, line(ch, 'tooFar', 'Du er for langt unna.') end

    local cid = citizenId(src)
    if not cid then return false, 'Fant ikke karakteren din.' end

    -- Ingen ny jobb før forrige levering er ferdig laget og hentet
    local pend = pendingSummary(charId, cid)
    if #pend.waiting > 0 then
        local soonest = math.huge
        for _, w in ipairs(pend.waiting) do soonest = math.min(soonest, w.minutes) end
        return false, line(ch, 'stillWorking', 'Jeg holder fortsatt på med det forrige. %d min.', soonest)
    end
    if #pend.ready > 0 then return false, line(ch, 'collectFirst', 'Hent tingene dine først.') end

    local left = cooldownLeft(charId, cid, typeId)
    if left > 0 then return false, line(ch, 'cooldown', 'Kom tilbake om %d min.', math.ceil(left / 60)) end

    if count(src, t.tool) < 1 then return false, line(ch, 'needTool', 'Du trenger %s.', t.toolLabel) end

    local spawn = ch.vehicleSpawn
    if not spawn then
        if type(suggestedSpawn) ~= 'vector4' and type(suggestedSpawn) ~= 'table' then
            return false, 'Fant ingen plass til bilen.'
        end
        local s = vec4(suggestedSpawn.x + 0.0, suggestedSpawn.y + 0.0, suggestedSpawn.z + 0.0, (suggestedSpawn.w or 0.0) + 0.0)
        if #(vec3(s.x, s.y, s.z) - charCoords(ch)) > 120.0 then return false, 'Fant ingen plass til bilen.' end
        spawn = s
    end

    local areas = pickAreas(typeId)
    if #areas == 0 then return false, line(ch, 'noWork', 'Jeg har ikke noe til deg akkurat nå.') end

    local plate = ('%s%04d'):format((ch.platePrefix or 'JOBB'):sub(1, 4), math.random(0, 9999))
    local ok, netId, veh = pcall(qbx.spawnVehicle, {
        model = ch.vehicleModel or JOB.vehicle.model,
        spawnSource = spawn,
        props = { plate = plate, dirtLevel = JOB.vehicle.dirt },
    })
    if not ok or not netId then return false, 'Bilen kunne ikke hentes. Prøv igjen.' end

    veh = veh or NetworkGetEntityFromNetworkId(netId)
    pcall(function() exports.shift_vehiclekeys:GiveKeys(src, veh, true, ch.name .. ' sin varebil') end)

    local total = 0
    for _, a in ipairs(areas) do total = total + a.needed end
    jobs[src] = {
        char = charId,
        cid = cid,
        type = typeId,
        netId = netId,
        areas = areas,
        current = 1,
        loaded = 0,
        total = total,
        lastWork = 0,
        plate = plate,
        fails = 0,
    }

    stockBoxes(src, jobs[src])
    return true, publicJob(jobs[src])
end)

-- Spilleren har løst minispillet på et punkt
lib.callback.register('shift_dialog:work', function(src, propCoords)
    local job = jobs[src]
    if not job or job.loaded >= job.total then return false end
    if type(propCoords) ~= 'vector3' and type(propCoords) ~= 'table' then return false end

    local t = Config.JobTypes[job.type]
    local c = vec3(propCoords.x + 0.0, propCoords.y + 0.0, propCoords.z + 0.0)
    if #(playerCoords(src) - c) > 6.0 then return false end

    -- Punktene kan tas i hvilken som helst rekkefølge, i alle områdene
    local area
    for _, a in ipairs(job.areas) do
        if a.done < a.needed then
            for _, sp in ipairs(a.spots or {}) do
                if #(sp - c) <= 1.5 then area = a break end
            end
        end
        if area then break end
    end
    if not area then return false, 'Det er ikke et av stedene du fikk.' end
    if count(src, t.tool) < 1 then return false, ('Du har ikke %s.'):format(t.toolLabel) end

    local key = propKey(c)
    local now = os.time()
    if usedProps[key] and usedProps[key] > now then return false, 'Det her er allerede tømt. Finn et annet.' end

    -- Minispillet tar tid; godta ikke raskere enn det
    local timer = GetGameTimer()
    if timer - job.lastWork < 5000 then return false end
    job.lastWork = timer

    if not exports.ox_inventory:CanCarryItem(src, t.jobItem, 1) then
        return false, 'Du har ikke plass til mer. Legg det du har i en eske først.'
    end
    if not exports.ox_inventory:AddItem(src, t.jobItem, 1) then return false end

    usedProps[key] = now + JOB.propReuse
    local alert = t.alert and math.random() < (t.alert.chance or 0)
    area.done = area.done + 1
    job.loaded = job.loaded + 1
    -- current = første område som ikke er ferdig (brukes i samtalen)
    for i, a in ipairs(job.areas) do
        if a.done < a.needed then job.current = i break end
    end
    return true, publicJob(job), alert
end)

-- Et minispill gikk galt (brukes for bonusen for ren jobb)
RegisterNetEvent('shift_dialog:failed', function()
    local job = jobs[source]
    if job then job.fails = (job.fails or 0) + 1 end
end)

lib.callback.register('shift_dialog:deliver', function(src, charId)
    local job = jobs[src]
    local ch = character(charId)
    if not job or not ch or job.char ~= charId then return false, 'Du har ingen jobb for meg.' end
    if job.loaded < job.total then return false, line(ch, 'notDone', 'Det mangler %d.', job.total - job.loaded) end
    if not near(src, ch) then return false, line(ch, 'tooFar', 'Kom nærmere.') end

    local veh = jobVehicle(job)
    if not veh then return false, line(ch, 'vanMissing', 'Hvor er bilen?') end
    if #(GetEntityCoords(veh) - charCoords(ch)) > JOB.deliverRadius then
        return false, line(ch, 'driveCloser', 'Kjør bilen nærmere.')
    end

    local t = Config.JobTypes[job.type]
    local tid = trunkId(job)
    local boxes, boxed = {}, 0
    if tid then boxes, boxed = boxesIn(tid, t.jobItem) end
    local loose = (tid and invCount(tid, t.jobItem) or 0) + invCount(src, t.jobItem)
    local _, inMyBoxes = boxesIn(src, t.jobItem)

    if boxed < job.total then
        if loose > 0 or inMyBoxes > 0 then
            return false, line(ch, 'messy', 'Legg %s i eskene, og eskene i bagasjerommet.', t.rawLabel)
        end
        return false, line(ch, 'missing', 'Jeg teller %d av %d i eskene.', boxed, job.total)
    end

    local left = job.total
    for _, b in ipairs(boxes) do
        if left <= 0 then break end
        local take = math.min(b.count, left)
        if take > 0 then
            exports.ox_inventory:RemoveItem(b.id, t.jobItem, take)
            left = left - take
        end
    end
    clearJobItems(src, job)

    local base = 0
    for _ = 1, job.loaded do base = base + math.random(t.output.min, t.output.max) end

    local repBefore = getRepCount(charId, job.cid)
    local lvlBefore, lvl = repLevel(repBefore)
    local clean = (job.fails or 0) == 0
    local mult = 1 + math.min((lvl.bonus or 0) + (clean and Config.CleanBonus or 0), Config.MaxBonus or 1)
    local total = math.floor(base * mult + 0.5)

    local list = getPending(charId, job.cid)
    list[#list + 1] = { item = t.output.item, count = total, readyAt = os.time() + t.processMinutes * 60 }
    setPending(charId, job.cid, list)

    SetResourceKvpInt(repKey(charId, job.cid), repBefore + 1)
    local lvlAfter, newLvl = repLevel(repBefore + 1)

    deleteJobVehicle(src, job)
    -- Ventetiden starter først når alt er hentet (se collect)
    jobs[src] = nil

    return true, {
        minutes = t.processMinutes,
        label = itemLabel(t.output.item),
        rawLabel = t.rawLabel,
        count = total,
        clean = clean,
        repUp = lvlAfter > lvlBefore and newLvl.name or nil,
    }
end)

-- Hent det som er ferdig bearbeidet
lib.callback.register('shift_dialog:collect', function(src, charId)
    local ch = character(charId)
    if not ch then return false end
    if not near(src, ch) then return false, line(ch, 'tooFar', 'Kom nærmere.') end
    local cid = citizenId(src)
    if not cid then return false end

    local now = os.time()
    local keep, given = {}, {}
    local full = false

    for _, p in ipairs(getPending(charId, cid)) do
        if p.readyAt <= now and not full and exports.ox_inventory:CanCarryItem(src, p.item, p.count) then
            if exports.ox_inventory:AddItem(src, p.item, p.count) then
                given[#given + 1] = { label = itemLabel(p.item), count = p.count }
            else
                keep[#keep + 1] = p
            end
        else
            if p.readyAt <= now then full = true end
            keep[#keep + 1] = p
        end
    end

    setPending(charId, cid, keep)

    -- Alt hentet: nå starter ventetiden før neste jobb
    local cd = 0
    if #given > 0 and #keep == 0 then
        setCooldown(charId, cid, nil, false)
        cd = cooldownLeft(charId, cid)
    end
    return true, given, full, pendingSummary(charId, cid), cd
end)

lib.callback.register('shift_dialog:cancelJob', function(src)
    local job = jobs[src]
    if not job then return false end
    clearJobItems(src, job)
    deleteJobVehicle(src, job)
    setCooldown(job.char, job.cid, job.type, true)
    jobs[src] = nil
    return true
end)

---------------------------------------------------------------------------
-- Opprydding
---------------------------------------------------------------------------

AddEventHandler('playerDropped', function()
    local src = source
    lastCraft[src] = nil
    local job = jobs[src]
    if job then
        clearJobItems(src, job)
        deleteJobVehicle(src, job)
        jobs[src] = nil
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= RES then return end
    for src, job in pairs(jobs) do
        clearJobItems(src, job)
        deleteJobVehicle(src, job)
    end
end)

---------------------------------------------------------------------------
-- /jobbpunkt: merk skap/objekter på kartet som jobbpunkter (admin)
---------------------------------------------------------------------------

local function adminNotify(src, msg, kind)
    TriggerClientEvent('ox_lib:notify', src, { title = 'Jobbpunkt', description = msg, type = kind or 'inform' })
end

lib.addCommand('jobbpunkt', {
    help = 'Sikt på et skap og merk det som jobbpunkt (kobber / fyrverkeri / elektronikk), eller fjern / vis / skjul',
    params = { { name = 'valg', type = 'string', help = 'kobber, fyrverkeri, elektronikk, fjern, vis eller skjul' } },
    restricted = 'group.admin',
}, function(src, args)
    local v = (args.valg or ''):lower()
    local typeId = Config.JobAliases[v] or (Config.JobTypes[v] and v)
    if typeId then
        TriggerClientEvent('shift_dialog:spots', src, spots)
        TriggerClientEvent('shift_dialog:markSpot', src, typeId)
    elseif v == 'fjern' then
        local me = playerCoords(src)
        local bestId, bestI, bestD
        for id, list in pairs(spots) do
            for i, sp in ipairs(list) do
                local d = #(vec3(sp.x, sp.y, sp.z) - me)
                if d <= 3.0 and (not bestD or d < bestD) then bestId, bestI, bestD = id, i, d end
            end
        end
        if not bestId then return adminNotify(src, 'Ingen punkter innen 3 m.', 'error') end
        table.remove(spots[bestId], bestI)
        saveSpots()
        adminNotify(src, ('Fjernet punkt (%s). %d igjen.'):format(Config.JobTypes[bestId].label, #spots[bestId]), 'success')
    elseif v == 'vis' or v == 'skjul' then
        TriggerClientEvent('shift_dialog:spots', src, spots)
        TriggerClientEvent('shift_dialog:showSpots', src, v == 'vis')
    else
        adminNotify(src, 'Bruk: /jobbpunkt kobber | fyrverkeri | elektronikk | fjern | vis | skjul', 'error')
    end
end)

RegisterNetEvent('shift_dialog:saveSpot', function(typeId, coords)
    local src = source
    if not IsPlayerAceAllowed(src, 'command.jobbpunkt') then return end
    if not Config.JobTypes[typeId] then return end
    if type(coords) ~= 'vector3' and type(coords) ~= 'table' then return end
    local c = vec3(coords.x + 0.0, coords.y + 0.0, coords.z + 0.0)
    if #(c - playerCoords(src)) > 12.0 then return end

    for _, list in pairs(spots) do
        for _, sp in ipairs(list) do
            if #(vec3(sp.x, sp.y, sp.z) - c) < 1.0 then
                return adminNotify(src, 'Det er allerede et punkt der.', 'error')
            end
        end
    end

    local list = spots[typeId]
    list[#list + 1] = { x = math.floor(c.x * 100) / 100, y = math.floor(c.y * 100) / 100, z = math.floor(c.z * 100) / 100 }
    saveSpots()
    adminNotify(src, ('%s-punkt lagret (%d totalt).'):format(Config.JobTypes[typeId].label, #list), 'success')
end)
