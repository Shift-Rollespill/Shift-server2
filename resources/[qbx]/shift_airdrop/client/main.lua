local drops = {}            -- [id] = { coords, state, opened, stash, crate, flare, fallCrate, fallChute }

local CRATE = `prop_drop_crate_01`
local CHUTE = `p_cargo_chute_s`

local function loadModel(m)
    lib.requestModel(m, 5000)
end

local function groundAt(c)
    RequestCollisionAtCoord(c.x, c.y, c.z)
    for z = c.z + 60.0, c.z - 40.0, -10.0 do
        local ok, gz = GetGroundZFor_3dCoord(c.x, c.y, z, false)
        if ok then return gz end
    end
    return c.z
end

local function removeCrate(d)
    if d.flare then
        StopParticleFxLooped(d.flare, false)
        d.flare = nil
    end
    if d.crate and DoesEntityExist(d.crate) then
        exports.ox_target:removeLocalEntity(d.crate)
        DeleteEntity(d.crate)
    end
    d.crate = nil
end

local function openCrate(id)
    local d = drops[id]
    if not d then return end
    if not d.opened then
        if not lib.callback.await('shift_airdrop:begin', false, id) then
            lib.notify({ type = 'error', description = 'Du kan ikke bryte opp kassen na.' })
            return
        end
        local done = lib.progressCircle({
            duration = Config.openTime,
            label = 'Bryter opp kassen ...',
            position = 'bottom',
            canCancel = true,
            disable = { move = true, car = true, combat = true },
            anim = { dict = 'mini@repair', clip = 'fixing_a_ped' },
        })
        if not done then return end
        -- full politivarsel naar kassen brytes
        if GetResourceState('ps-dispatch') == 'started' then
            exports['ps-dispatch']:CustomAlert({
                coords = GetEntityCoords(PlayerPedId()), message = 'Airdrop-kasse brytes opp', dispatchCode = 'airdrop',
                code = '10-90', icon = 'fas fa-box-open', priority = 1, radius = 60,
                sprite = 478, color = 1, scale = 1.0, length = 3, sound = 'Lose_1st', flash = true,
            })
        end
    end
    local ok, stash = lib.callback.await('shift_airdrop:open', false, id)
    if ok and stash then
        d.opened = true
        exports.ox_inventory:openInventory('stash', stash)
    else
        lib.notify({ type = 'error', description = 'Kassen lar seg ikke apne.' })
    end
end

local function placeCrate(id)
    local d = drops[id]
    if not d or d.crate then return end
    loadModel(CRATE)
    local gz = groundAt(d.coords)
    local obj = CreateObject(CRATE, d.coords.x, d.coords.y, gz, false, false, false)
    PlaceObjectOnGroundProperly(obj)
    FreezeEntityPosition(obj, true)
    d.crate = obj
    SetModelAsNoLongerNeeded(CRATE)

    UseParticleFxAssetNextCall('core')
    local p = GetEntityCoords(obj)
    d.flare = StartParticleFxLoopedAtCoord('exp_grd_flare', p.x, p.y, p.z + 0.2, 0.0, 0.0, 0.0, 2.0, false, false, false, false)

    exports.ox_target:addLocalEntity(obj, {
        {
            name = 'shift_airdrop_open' .. id,
            icon = 'fa-solid fa-box-open',
            label = 'Bryt opp kassen',
            distance = 2.5,
            canInteract = function() return not d.opened end,
            onSelect = function() openCrate(id) end,
        },
        {
            name = 'shift_airdrop_look' .. id,
            icon = 'fa-solid fa-box-open',
            label = 'Se i kassen',
            distance = 2.5,
            canInteract = function() return d.opened end,
            onSelect = function() openCrate(id) end,
        },
    })
end

-- Cinematisk: fly + fallskjerm. Rent kosmetisk, kassen havner uansett i sonen.
local function playDrop(id, coords)
    local d = drops[id]
    local heading = d.heading or 0.0
    local rad = math.rad(heading)
    local dir = vec3(-math.sin(rad), math.cos(rad), 0.0)
    local height = coords.z + Config.planeHeight
    local startPos = coords - dir * 1800.0
    local endPos = coords + dir * 2400.0

    loadModel(`cuban800`)
    loadModel(`s_m_m_pilot_01`)
    local plane = CreateVehicle(`cuban800`, startPos.x, startPos.y, height, heading, false, false)
    SetEntityRotation(plane, 0.0, 0.0, heading, 2, true)
    local pilot = CreatePedInsideVehicle(plane, 4, `s_m_m_pilot_01`, -1, false, false)
    SetVehicleEngineOn(plane, true, true, false)
    ControlLandingGear(plane, 3)
    SetVehicleForwardSpeed(plane, 45.0)
    SetBlockingOfNonTemporaryEvents(pilot, true)
    SetEntityInvincible(plane, true)
    d.plane, d.pilot = plane, pilot
    TaskPlaneMission(pilot, plane, 0, 0, endPos.x, endPos.y, height, 4, 55.0, 0.0, heading, height + 50.0, height - 50.0)

    local released = false
    local t0 = GetGameTimer()
    while DoesEntityExist(plane) and GetGameTimer() - t0 < 90000 do
        local pp = GetEntityCoords(plane)
        if not released and #(vec2(pp.x, pp.y) - vec2(coords.x, coords.y)) < 150.0 then
            released = true
            CreateThread(function()
                loadModel(CRATE)
                loadModel(CHUTE)
                local crate = CreateObject(CRATE, pp.x, pp.y, pp.z - 3.0, false, false, false)
                local chute = CreateObject(CHUTE, pp.x, pp.y, pp.z, false, false, false)
                AttachEntityToEntity(chute, crate, 0, 0.0, 0.0, 0.1, 0.0, 0.0, 0.0, false, false, false, false, 2, true)
                FreezeEntityPosition(crate, true)
                d.fallCrate, d.fallChute = crate, chute
                local gz = groundAt(coords)
                local x, y, z = pp.x, pp.y, pp.z - 3.0
                while z > gz + 0.5 and drops[id] and drops[id].state ~= 'landed' do
                    z = z - 5.5 * GetFrameTime()
                    x = x + (coords.x - x) * 0.002
                    y = y + (coords.y - y) * 0.002
                    SetEntityCoordsNoOffset(crate, x, y, z, false, false, false)
                    Wait(0)
                end
                if DoesEntityExist(chute) then DeleteEntity(chute) end
                if DoesEntityExist(crate) then DeleteEntity(crate) end
                d.fallCrate, d.fallChute = nil, nil
                -- legg ut den faste kassen med en gang (ellers forsvinner den til 'landed' kommer)
                if drops[id] then placeCrate(id) end
            end)
        end
        if #(pp - coords) > 2600.0 then break end
        Wait(500)
    end
    if DoesEntityExist(pilot) then DeleteEntity(pilot) end
    if DoesEntityExist(plane) then DeleteEntity(plane) end
    d.plane, d.pilot = nil, nil
    SetModelAsNoLongerNeeded(`cuban800`)
    SetModelAsNoLongerNeeded(`s_m_m_pilot_01`)
end

RegisterNetEvent('shift_airdrop:drop', function(info, coords)
    drops[info.id] = { coords = coords, state = info.state, opened = info.opened, heading = info.heading }
    if #(GetEntityCoords(PlayerPedId()) - coords) < Config.viewDistance then
        CreateThread(function() playDrop(info.id, coords) end)
    end
end)

-- Drop i naerheten som ble bestilt for en stund siden (ingen flyanimasjon, kassen legges ut av lokken under)
RegisterNetEvent('shift_airdrop:known', function(info, coords)
    if type(info) ~= 'table' or not info.id or drops[info.id] then return end
    drops[info.id] = { coords = coords, state = info.state, opened = info.opened, heading = info.heading }
end)

RegisterNetEvent('shift_airdrop:landed', function(id)
    local d = drops[id]
    if not d then return end
    d.state = 'landed'
    -- faller kassen fortsatt, plasserer fall-traaden den selv naar den er nede
    if not d.fallCrate and #(GetEntityCoords(PlayerPedId()) - d.coords) < 250.0 then placeCrate(id) end
end)

RegisterNetEvent('shift_airdrop:opened', function(id)
    local d = drops[id]
    if d then d.opened = true end
end)

RegisterNetEvent('shift_airdrop:remove', function(id)
    local d = drops[id]
    if not d then return end
    removeCrate(d)
    drops[id] = nil
end)

-- Spawner/rydder kasse etter avstand (sparer ytelse og tar seg av folk som kommer til senere)
CreateThread(function()
    while true do
        -- ingen aktive drops: sov lenge og gjor ingenting
        if next(drops) == nil then
            Wait(10000)
            goto continue
        end
        Wait(2000)
        local pc = GetEntityCoords(PlayerPedId())
        for id, d in pairs(drops) do
            if d.state == 'landed' then
                local dist = #(pc - d.coords)
                if dist < 250.0 and not d.crate and not d.fallCrate then
                    placeCrate(id)
                elseif dist > 320.0 and d.crate then
                    removeCrate(d)
                end
            end
        end
        ::continue::
    end
end)

local function syncAll()
    local list = lib.callback.await('shift_airdrop:sync', false)
    for _, info in ipairs(list or {}) do
        drops[info.id] = { coords = info.coords, state = info.state, opened = info.opened, heading = info.heading }
    end
end

AddEventHandler('onClientResourceStart', function(res)
    if res == GetCurrentResourceName() then CreateThread(syncAll) end
end)

-- spiller som logger inn mens et drop pagar
AddStateBagChangeHandler('isLoggedIn', ('player:%s'):format(GetPlayerServerId(PlayerId())), function(_, _, value)
    if value then CreateThread(syncAll) end
end)

local callerBlips = {}

local function callerBlip(info)
    local blip = AddBlipForRadius(info.x, info.y, 0.0, info.radius)
    SetBlipColour(blip, 1)
    SetBlipAlpha(blip, 120)
    local pin = AddBlipForCoord(info.x, info.y, 0.0)
    SetBlipSprite(pin, 478)
    SetBlipColour(pin, 1)
    SetBlipScale(pin, 0.8)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString('Airdrop (ca.)')
    EndTextCommandSetBlipName(pin)
    callerBlips[#callerBlips + 1] = blip
    callerBlips[#callerBlips + 1] = pin
    SetTimeout(info.seconds * 1000, function()
        RemoveBlip(blip)
        RemoveBlip(pin)
    end)
end

-- Burner-telefonen (export fra ox_inventory-item)
exports('useBurner', function(data, slot)
    if not slot then return end
    local done = lib.progressCircle({
        duration = 6000, label = 'Ringer ...', position = 'bottom', canCancel = true,
        disable = { car = true, combat = true },
        anim = { dict = 'cellphone@', clip = 'cellphone_call_listen_base', flag = 49 },
    })
    if not done then return end
    local success, msg, info = lib.callback.await('shift_airdrop:call', false, slot.slot or slot)
    if not success then
        lib.notify({ type = 'error', description = msg or 'Ingen svar.' })
        return
    end
    lib.notify({ type = 'success', title = 'Ukjent nummer', description = 'Fly er pa vei. Se kartet for omradet.', duration = 8000 })
    callerBlip(info)
    -- dempet politivarsel: vagt omrade, ikke eksakt posisjon
    if GetResourceState('ps-dispatch') == 'started' then
        exports['ps-dispatch']:CustomAlert({
            coords = vec3(info.x, info.y, 0.0), message = 'Mistenkelig fly i omradet', dispatchCode = 'airdropplane',
            code = '10-31', icon = 'fas fa-plane', priority = 3, radius = 500, sprite = 307,
            color = 5, scale = 1.0, length = 2, sound = 'Lose_1st',
        })
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for _, d in pairs(drops) do
        removeCrate(d)
        if d.fallCrate and DoesEntityExist(d.fallCrate) then DeleteEntity(d.fallCrate) end
        if d.fallChute and DoesEntityExist(d.fallChute) then DeleteEntity(d.fallChute) end
        if d.pilot and DoesEntityExist(d.pilot) then DeleteEntity(d.pilot) end
        if d.plane and DoesEntityExist(d.plane) then DeleteEntity(d.plane) end
    end
    for _, b in ipairs(callerBlips) do RemoveBlip(b) end
end)
