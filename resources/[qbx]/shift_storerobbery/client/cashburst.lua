--[[
    Kassa åpner seg og sedler spruter opp når skillchecken er klart.
    Bruker spillets egen sedel-partikkeleffekt, så ingenting blir liggende igjen.
    Alle i nærheten ser det.
--]]

local burst = {
    -- Kassemodeller som byttes til åpen versjon (hoppes over hvis modellen ikke finnes)
    tills = {
        { closed = `prop_till_01`, open = `prop_till_01_dam` },
        { closed = `prop_till_02`, open = `prop_till_02_dam` },
        { closed = `prop_till_03`, open = `prop_till_03_dam` },
    },
    -- rot = retningen effekten skytes i (grader x, y, z)
    -- looped = true for effekter som går kontinuerlig (som money_rain)
    ptfx = { asset = 'scr_xs_celebration', name = 'scr_xs_money_rain', scale = 1.0, rot = vec3(0.0, 0.0, 0.0), looped = true },
    -- Farge på sedlene (1.0 = original). Lavere tall = mørkere. Rekkefølge: rød, grønn, blå
    color = nil, -- f.eks. { r = 0.8, g = 0.9, b = 0.8 }
    durationMs = 30000, -- hvor lenge pengene flyr ut (ms) - samme som tømming av kassa
    everyMs = 600,      -- ny salve så ofte (lavere = tettere, høyere = færre penger)
    height = 0.15,      -- hvor høyt over kassa effekten starter
    viewDistance = 60.0,
}

local swaps = {}

local function registerCoords(storeId)
    local gabz = GetResourceState('cfx-gabz-247') == 'started'
    local fm = GetResourceState('cfx-fm-supermarkets') == 'started'
    local data = gabz and require 'data.gabz' or fm and require 'data.fmshop' or require 'data.default'
    return data.registers[storeId]
end

local function findTill(c)
    for _, t in ipairs(burst.tills) do
        local obj = GetClosestObjectOfType(c.x, c.y, c.z, 1.5, t.closed, false, false, false)
        if obj ~= 0 then return obj, t end
    end
end

local function openTill(storeId, c)
    local obj, t = findTill(c)
    if not obj then return c end
    local pos = GetEntityCoords(obj)
    if IsModelInCdimage(t.open) then
        RequestModel(t.open)
        local timeout = GetGameTimer() + 3000
        while not HasModelLoaded(t.open) and GetGameTimer() < timeout do Wait(0) end
        CreateModelSwap(pos.x, pos.y, pos.z, 0.5, t.closed, t.open, false)
        -- Flere kasser i samme butikk kan stå åpne (kasse 1 og kasse 2)
        swaps[storeId] = swaps[storeId] or {}
        table.insert(swaps[storeId], { pos = pos, closed = t.closed, open = t.open })
    end
    return pos
end

local function closeTill(storeId)
    local list = swaps[storeId]
    if not list then return end
    for _, s in ipairs(list) do
        RemoveModelSwap(s.pos.x, s.pos.y, s.pos.z, 0.5, s.closed, s.open, false)
    end
    swaps[storeId] = nil
end

local function spray(origin, fx)
    fx = fx or burst.ptfx
    RequestNamedPtfxAsset(fx.asset)
    local timeout = GetGameTimer() + 3000
    while not HasNamedPtfxAssetLoaded(fx.asset) and GetGameTimer() < timeout do Wait(0) end
    if not HasNamedPtfxAssetLoaded(fx.asset) then
        return lib.notify({ type = 'error', description = 'Fant ikke effekten ' .. fx.asset })
    end
    local r = fx.rot or vec3(0.0, 0.0, 0.0)
    if fx.looped then
        UseParticleFxAsset(fx.asset)
        local handle = StartParticleFxLoopedAtCoord(fx.name, origin.x, origin.y, origin.z, r.x, r.y, r.z, fx.scale or 1.0, false, false, false, false)
        if burst.color then
            SetParticleFxLoopedColour(handle, burst.color.r, burst.color.g, burst.color.b, false)
        end
        Wait(burst.durationMs)
        StopParticleFxLooped(handle, false)
        return
    end
    local start = GetGameTimer()
    while GetGameTimer() - start < burst.durationMs do
        UseParticleFxAsset(fx.asset)
        StartParticleFxNonLoopedAtCoord(fx.name, origin.x, origin.y, origin.z, r.x, r.y, r.z, fx.scale or 1.0, false, false, false)
        Wait(burst.everyMs)
    end
end

RegisterNetEvent('shift_storerobbery:tillOpen', function(storeId, tillCoords)
    local c = tillCoords or registerCoords(storeId)
    if not c or #(GetEntityCoords(cache.ped) - c) > burst.viewDistance then return end
    CreateThread(function()
        local pos = openTill(storeId, c)
        spray(vec3(pos.x, pos.y, pos.z + burst.height))
    end)
end)

RegisterNetEvent('shift_storerobbery:tillClose', function(storeId)
    closeTill(storeId)
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for storeId in pairs(swaps) do closeTill(storeId) end
end)
