-- Import på klienten: blips (lastebilen følger posisjonen), kobling av hengeren,
-- bilene festet på plassene sine (Config.TrailerSlots) og parkeringsfeltet på
-- bakken ved butikken (grått, grønt når hengeren står riktig -> E).

local view, myDealerKey = nil, nil
local blips = {}
local truckPos = nil      -- siste posisjon fra serveren { x, y, z, h }
local TRAILER = joaat(Config.Import.trailer)

local function cfg() return myDealerKey and Config.Dealerships[myDealerKey] end
local function entity(net) return net and NetworkDoesNetworkIdExist(net) and NetToVeh(net) or 0 end
function ImportView() return view end
function ImportTruckPos() return truckPos end

-- ---------------------------------------------------------------------------
-- Plassene på hengeren
-- ---------------------------------------------------------------------------
--- Beinet en plass følger (indeks og posisjon i forhold til hengeren), eller roten.
function TrailerSlotBone(trailer, slot)
    if slot.bone then
        local idx = GetEntityBoneIndexByName(trailer, slot.bone)
        if idx ~= -1 then
            return idx, GetOffsetFromEntityGivenWorldCoords(trailer, GetWorldPositionOfEntityBone(trailer, idx))
        end
    end
    return 0, vec3(0.0, 0.0, 0.0)
end

--- Punktet på dekket for en plass, i forhold til beinet (eller hengeren). Uten
--- offset i configen regnes det ut fra hengerens størrelse.
function TrailerSlotPoint(trailer, slot)
    if slot.offset then return slot.offset end
    local tmin, tmax = GetModelDimensions(GetEntityModel(trailer))
    local length, height = tmax.y - tmin.y, tmax.z - tmin.z
    local point = vec3(0.0, (tmax.y + tmin.y) / 2 + (slot.y or 0.0) * length, tmin.z + (slot.z or 0.1) * height)
    local _, boneLocal = TrailerSlotBone(trailer, slot)
    return point - boneLocal
end

--- Fester en bil på en plass (bilens egen høyde legges til, så hjulene står på dekket).
function AttachToSlot(car, trailer, slot)
    local bone = TrailerSlotBone(trailer, slot)
    local point = TrailerSlotPoint(trailer, slot)
    local cmin = GetModelDimensions(GetEntityModel(car))
    FreezeEntityPosition(car, false)
    -- Uten kollisjon mot hengeren: med kollisjon presser fysikken bilen og hengeren
    -- mot hverandre hele tiden, og alt rister.
    AttachEntityToEntity(car, trailer, bone, point.x, point.y, point.z - cmin.z, slot.pitch or 0.0, 0.0, 0.0, false, false, false, false, 2, true)
    SetEntityNoCollisionEntity(car, trailer, false)
end

-- ---------------------------------------------------------------------------
-- Blips: lastebilen (følger posisjonen) og målet for steget man er på
-- ---------------------------------------------------------------------------
local function setName(b, label)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName(label)
    EndTextCommandSetBlipName(b)
end

local function removeBlip(key)
    if blips[key] and DoesBlipExist(blips[key]) then RemoveBlip(blips[key]) end
    blips[key] = nil
end

local function clearBlips()
    for key in pairs(blips) do removeBlip(key) end
end

local function coordBlip(key, coords, label, sprite, color)
    local b = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(b, sprite)
    SetBlipColour(b, color)
    SetBlipScale(b, 0.85)
    setName(b, label)
    blips[key] = b
    return b
end

--- Målet for steget: havna (hengeren) eller parkeringen ved butikken.
local function goal()
    local c = cfg()
    if not view or not c then return nil end
    if view.stage == 'truck' or view.stage == 'pickup' then return 'trailer', c.import.trailer.xyz, 'Import: hengeren ved havna', 478, 47 end
    if view.stage == 'transport' then return 'park', c.import.park.xyz, 'Import: parkering', 479, 2 end
end

local function updateBlips()
    if not view then clearBlips() return end
    local key, coords, label, sprite, color = goal()
    for _, k in ipairs({ 'trailer', 'park' }) do
        if k ~= key then removeBlip(k) end
    end
    if key and not blips[key] then coordBlip(key, coords, label, sprite, color) end
    -- Lastebilen: følger posisjonen (fra serveren, eller selve bilen når den er i nærheten).
    if not blips.truck then
        local b = AddBlipForCoord(0.0, 0.0, 0.0)
        SetBlipSprite(b, Config.Import.blip.sprite)
        SetBlipColour(b, Config.Import.blip.color)
        SetBlipScale(b, Config.Import.blip.scale)
        ShowHeadingIndicatorOnBlip(b, true)
        SetBlipDisplay(b, truckPos and 2 or 0)
        setName(b, 'Importlastebil')
        blips.truck = b
    end
end

local function moveTruckBlip(x, y, z, h)
    local b = blips.truck
    if not b or not DoesBlipExist(b) then return end
    SetBlipCoords(b, x, y, z)
    SetBlipRotation(b, math.floor(h + 0.5))
    SetBlipDisplay(b, 2)
end

RegisterNetEvent('shift_bilforhandler:importPos', function(id, pos)
    if not view or view.id ~= id then return end
    truckPos = pos
    if entity(view.truck) == 0 then moveTruckBlip(pos.x, pos.y, pos.z, pos.h) end
end)

-- Når lastebilen er i nærheten, følger blipen den jevnt; GPS-ruten bare for sjåføren.
CreateThread(function()
    local routed = nil
    while true do
        local sleep = 1500
        if view then
            local truck = entity(view.truck)
            if truck ~= 0 then
                sleep = 400
                local p = GetEntityCoords(truck)
                moveTruckBlip(p.x, p.y, p.z, GetEntityHeading(truck))
            end
            local key = goal()
            local driving = truck ~= 0 and cache.vehicle == truck and GetPedInVehicleSeat(truck, -1) == cache.ped
            local want = driving and key or nil
            if want ~= routed then
                for _, k in ipairs({ 'trailer', 'park' }) do
                    if blips[k] and DoesBlipExist(blips[k]) then
                        SetBlipRoute(blips[k], k == want)
                        if k == want then SetBlipRouteColour(blips[k], k == 'trailer' and 47 or 2) end
                    end
                end
                routed = want
            end
        else
            routed = nil
        end
        Wait(sleep)
    end
end)

-- Rampen (dørene på tr2), bare lokalt: brukes av /forhenger for å se om plassene
-- følger rampen.
function ApplyTrailerRamp(trailer, down)
    if trailer == 0 or not DoesEntityExist(trailer) then return end
    for door = 0, 7 do
        if GetIsDoorValid(trailer, door) then
            if down then SetVehicleDoorOpen(trailer, door, false, false) else SetVehicleDoorShut(trailer, door, false) end
        end
    end
end

-- ---------------------------------------------------------------------------
-- Bilene på hengeren: klienten som eier en bil, fester den på plassen sin
-- ---------------------------------------------------------------------------
CreateThread(function()
    while true do
        local sleep = 1500
        if view and view.trailer then
            local trailer = entity(view.trailer)
            if trailer ~= 0 then
                sleep = 800
                -- Sjåføren tar over bilene og hengeren, så alt simuleres hos én spiller.
                -- Med ulike eiere hopper bilene litt hver gang posisjonen synkroniseres.
                local truck = entity(view.truck)
                local driving = truck ~= 0 and cache.vehicle == truck and GetPedInVehicleSeat(truck, -1) == cache.ped
                if driving and not NetworkHasControlOfEntity(trailer) then NetworkRequestControlOfEntity(trailer) end
                for _, c in ipairs(view.cars) do
                    local car = c.status == 'loaded' and c.slot and entity(c.net) or 0
                    local slot = car ~= 0 and Config.TrailerSlots[c.slot]
                    if slot then
                        if driving and not NetworkHasControlOfEntity(car) then NetworkRequestControlOfEntity(car) end
                        if NetworkHasControlOfEntity(car) and not IsEntityAttachedToEntity(car, trailer) then
                            AttachToSlot(car, trailer, slot)
                        end
                    end
                end
            end
        end
        Wait(sleep)
    end
end)

-- ---------------------------------------------------------------------------
-- Parkeringsfeltet på bakken (som i Euro Truck Simulator)
-- ---------------------------------------------------------------------------
local corners = {}  -- [nøkkel] = bakkehøyde per hjørne (regnes én gang)

local function groundAt(x, y, z)
    local found, gz = GetGroundZFor_3dCoord(x, y, z + 2.0, false)
    return found and gz or nil
end

local function quad(a, b, c, d, r, g, bl, al)
    -- Begge vindingsretninger, så flaten synes fra alle kanter.
    DrawPoly(a.x, a.y, a.z, b.x, b.y, b.z, c.x, c.y, c.z, r, g, bl, al)
    DrawPoly(c.x, c.y, c.z, b.x, b.y, b.z, a.x, a.y, a.z, r, g, bl, al)
    DrawPoly(a.x, a.y, a.z, c.x, c.y, c.z, d.x, d.y, d.z, r, g, bl, al)
    DrawPoly(d.x, d.y, d.z, c.x, c.y, c.z, a.x, a.y, a.z, r, g, bl, al)
end

--- Størrelsen på feltet: hengerens fotavtrykk + litt luft.
local function spotSize()
    local tmin, tmax = GetModelDimensions(TRAILER)
    local m = Config.Parking.margin
    return (tmax.x - tmin.x) + m, (tmax.y - tmin.y) + m
end

--- Tegner feltet: grått, eller grønt når hengeren står riktig. spot = vec4 (midten
--- av fotavtrykket + retningen hengeren skal peke).
function DrawParkingSpot(spot, ok)
    local w, l = spotSize()
    local h = math.rad(spot.w)
    local fwd, right = vec3(-math.sin(h), math.cos(h), 0.0), vec3(math.cos(h), math.sin(h), 0.0)
    local key = ('%.2f:%.2f:%.2f:%.1f'):format(spot.x, spot.y, spot.z, spot.w)
    local function point(sx, sy)
        local p = spot.xyz + right * (sx * w / 2) + fwd * (sy * l / 2)
        local ck = key .. sx .. ':' .. sy
        -- Bakkehøyden huskes først når bakken er lastet inn.
        corners[ck] = corners[ck] or groundAt(p.x, p.y, spot.z)
        return vec3(p.x, p.y, (corners[ck] or spot.z) + 0.04)
    end
    -- Bakkehøyden mellom hjørnene interpoleres (feltet ligger på bakken i bakker).
    local bl, br, fr, fl = point(-1, -1), point(1, -1), point(1, 1), point(-1, 1)
    local function at(u, v) -- u: -1..1 (venstre-høyre), v: -1..1 (bak-frem)
        local a = bl + (br - bl) * ((u + 1) / 2)
        local b = fl + (fr - fl) * ((u + 1) / 2)
        return a + (b - a) * ((v + 1) / 2)
    end
    local fill = ok and { 60, 220, 110, 95 } or { 190, 195, 205, 60 }
    local line = ok and { 80, 255, 140, 235 } or { 235, 238, 245, 210 }
    quad(bl, br, fr, fl, fill[1], fill[2], fill[3], fill[4])
    -- Kantene (0,18 m brede striper).
    local tw, tl = 0.18 / (w / 2), 0.18 / (l / 2)
    quad(at(-1, -1), at(1, -1), at(1, -1 + tl), at(-1, -1 + tl), line[1], line[2], line[3], line[4])
    quad(at(-1, 1 - tl), at(1, 1 - tl), at(1, 1), at(-1, 1), line[1], line[2], line[3], line[4])
    quad(at(-1, -1), at(-1 + tw, -1), at(-1 + tw, 1), at(-1, 1), line[1], line[2], line[3], line[4])
    quad(at(1 - tw, -1), at(1, -1), at(1, 1), at(1 - tw, 1), line[1], line[2], line[3], line[4])
    -- Piler i midten: den veien hengeren skal peke (lastebilen står foran).
    for i = 0, 2 do
        local v = -0.35 + i * 0.3
        local tip, back = v + 0.12, v - 0.04
        quad(at(-0.55, back), at(-0.55, back + 0.035), at(0.0, tip + 0.035), at(0.0, tip), line[1], line[2], line[3], line[4])
        quad(at(0.0, tip), at(0.0, tip + 0.035), at(0.55, back + 0.035), at(0.55, back), line[1], line[2], line[3], line[4])
    end
end

--- Står hengeren riktig i feltet? Gir også avstand og vinkel.
function TrailerParkedIn(trailer, spot)
    local tmin, tmax = GetModelDimensions(GetEntityModel(trailer))
    local c = GetOffsetFromEntityInWorldCoords(trailer, (tmin.x + tmax.x) / 2, (tmin.y + tmax.y) / 2, 0.0)
    local dist = #(vec3(c.x, c.y, 0.0) - vec3(spot.x, spot.y, 0.0))
    local angle = math.abs((GetEntityHeading(trailer) - spot.w + 180.0) % 360.0 - 180.0)
    return dist <= Config.Parking.position and angle <= Config.Parking.heading, dist, angle
end

local parking = false
local function park(truck)
    if parking then return end
    parking = true
    local r = lib.callback.await('shift_bilforhandler:park', false)
    if r and r.ok then
        lib.notify({ type = 'success', title = 'Import', description = ('Parkert! %d av %d biler er på lager.'):format(r.stored, r.total), duration = 8000 })
        TaskLeaveVehicle(cache.ped, truck, 0)
    elseif r and r.error then
        lib.notify({ type = 'error', title = 'Import', description = r.error })
    end
    Wait(1000)
    parking = false
end

-- Feltet tegnes for alle ansatte i nærheten mens lasset er på vei hjem; sjåføren
-- trykker E når det er grønt.
CreateThread(function()
    local hint = nil
    while true do
        local sleep = 1000
        local c = cfg()
        local want = nil
        if view and c and view.stage == 'transport' and c.import.park then
            local spot = c.import.park
            if #(GetEntityCoords(cache.ped) - spot.xyz) < Config.Parking.showDistance then
                sleep = 0
                local truck, trailer = entity(view.truck), entity(view.trailer)
                local ok = false
                if trailer ~= 0 and truck ~= 0 then
                    ok = TrailerParkedIn(trailer, spot) and IsVehicleAttachedToTrailer(truck) and GetEntitySpeed(truck) <= Config.Parking.maxSpeed
                end
                DrawParkingSpot(spot, ok)
                local driving = truck ~= 0 and cache.vehicle == truck and GetPedInVehicleSeat(truck, -1) == cache.ped
                if driving then
                    want = ok and 'ok' or 'reverse'
                    if ok and IsControlJustPressed(0, 38) then CreateThread(function() park(truck) end) end
                end
            end
        end
        if want ~= hint then
            if want == 'ok' then lib.showTextUI('[E] Parker hengeren', { icon = 'square-parking', style = { backgroundColor = '#1f8f4e', color = '#fff' } })
            elseif want == 'reverse' then lib.showTextUI('Rygg hengeren inn i feltet', { icon = 'arrow-down' })
            else lib.hideTextUI() end
            hint = want
        end
        Wait(sleep)
    end
end)

-- ---------------------------------------------------------------------------
-- Tilstand fra serveren
-- ---------------------------------------------------------------------------
local function apply(dealer, newView)
    if not newView or not view or newView.id ~= view.id then truckPos = nil clearBlips() end
    myDealerKey = dealer
    view = newView
    updateBlips()
    AppMessage({ action = 'import', payload = view })
end

RegisterNetEvent('shift_bilforhandler:importUpdate', function(dealer, newView) apply(dealer, newView) end)

local function fetch()
    local v, dealer = lib.callback.await('shift_bilforhandler:importState', false)
    apply(dealer, v)
end
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function() Wait(2000) fetch() end)
RegisterNetEvent('QBCore:Client:OnJobUpdate', function() Wait(500) fetch() end)
CreateThread(function() Wait(3000) fetch() end)

-- ---------------------------------------------------------------------------
-- Kjøringen: hengeren ved havna og kobling
-- ---------------------------------------------------------------------------
local lastTry, started, busyNoted = 0, false, false

CreateThread(function()
    while true do
        local sleep = 1000
        local c = cfg()
        local truck, trailer = view and entity(view.truck) or 0, view and entity(view.trailer) or 0
        if view and c and truck ~= 0 and cache.vehicle == truck and GetPedInVehicleSeat(truck, -1) == cache.ped then
            sleep = 0
            local now = GetGameTimer()
            if view.stage == 'truck' and not started then
                started = true
                TriggerServerEvent('shift_bilforhandler:importStarted')
            end
            if now - lastTry > 1500 then
                lastTry = now
                local pos = GetEntityCoords(truck)
                if (view.stage == 'pickup' or view.stage == 'truck') and not view.trailerReady then
                    -- Nær havna: hengeren med bilene settes ut.
                    if #(pos - c.import.trailer.xyz) <= Config.Import.spawnDistance then
                        local r = lib.callback.await('shift_bilforhandler:nearTrailer', false)
                        if r and r.busy and not busyNoted then
                            busyNoted = true
                            lib.notify({ type = 'error', title = 'Import', description = 'Det står et kjøretøy der hengeren skal stå ved havna. Den settes ut når plassen er fri.', duration = 8000 })
                        end
                    end
                elseif view.stage == 'pickup' and trailer ~= 0 then
                    -- Rygg inn til hengeren: den kobles på.
                    if not IsVehicleAttachedToTrailer(truck) and GetEntitySpeed(truck) < 3.0 and #(GetEntityCoords(trailer) - pos) < Config.Import.hookDistance then
                        NetworkRequestControlOfEntity(trailer)
                        AttachVehicleToTrailer(truck, trailer, 1.1)
                    end
                    if IsVehicleAttachedToTrailer(truck) and lib.callback.await('shift_bilforhandler:hooked', false) then
                        lib.notify({ type = 'success', title = 'Import', description = 'Hengeren er koblet på. Kjør tilbake og rygg den inn på parkeringsfeltet ved butikken.', duration = 8000 })
                    end
                end
            end
        end
        if not view then started, busyNoted = false, false end
        Wait(sleep)
    end
end)

-- Markør over hengeren ved havna.
CreateThread(function()
    while true do
        local c = cfg()
        local sleep = 1500
        if view and c and view.stage == 'pickup' then
            local trailer = entity(view.trailer)
            local p = trailer ~= 0 and GetEntityCoords(trailer) or c.import.trailer.xyz
            if #(GetEntityCoords(cache.ped) - p) < 120.0 then
                sleep = 0
                DrawMarker(2, p.x, p.y, p.z + 4.5, 0, 0, 0, 180.0, 0, 0, 1.2, 1.2, 1.2, 255, 181, 71, 200, true, true, 2, false, nil, nil, false)
            end
        end
        Wait(sleep)
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    clearBlips()
    lib.hideTextUI()
end)
