--[[ ============================================================================
    sander-test • Kart-editor (NUI)  (karteditor.lua)
    ============================================================================
    /karteditor  – åpner editoren:
      * Tegn soner (polygon) og veier (linjer) rett på kartbildet med musa
      * Sett/endre navn, slett – alt lagres i zonenavn.json via serveren
      * «Kalibrer» kobler kartbildet til spillverdenen (2 punkter)

    Kartbildet: legg et skjermbilde av kartet ditt i  karteditor/map.png
    (åpne pausekartet, zoom helt ut, ta skjermbilde, beskjær til selve kartet).
============================================================================ ]]--

local editorOpen = false
local Data = { areas = {}, roads = {}, calib = nil }

-- Samme synk-event som vei.lua bruker (flere lyttere er OK)
RegisterNetEvent('sander:zone:sync', function(data)
    data = data or {}
    Data.areas = data.areas or {}
    Data.roads = data.roads or {}
    Data.calib = data.calib
    if editorOpen then
        SendNUIMessage({ action = 'data', areas = Data.areas, roads = Data.roads, calib = Data.calib })
    end
end)

local function closeEditor()
    editorOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end

RegisterCommand('karteditor', function()
    if editorOpen then closeEditor() return end
    editorOpen = true
    SetNuiFocus(true, true)
    local c = GetEntityCoords(PlayerPedId())
    SendNUIMessage({
        action = 'open',
        areas  = Data.areas,
        roads  = Data.roads,
        calib  = Data.calib,
        player = { x = c.x, y = c.y },
    })
end, false)

RegisterNUICallback('close', function(_, cb)
    closeEditor()
    cb('ok')
end)

RegisterNUICallback('saveZone', function(d, cb)
    if type(d) == 'table' and type(d.name) == 'string' and type(d.points) == 'table' then
        TriggerServerEvent('sander:area:add', { name = d.name, poly = d.points })
    end
    cb('ok')
end)

RegisterNUICallback('saveRoad', function(d, cb)
    if type(d) == 'table' and type(d.name) == 'string' and type(d.points) == 'table' then
        TriggerServerEvent('sander:road:add', { name = d.name, points = d.points })
    end
    cb('ok')
end)

RegisterNUICallback('deleteZone', function(d, cb)
    if type(d) == 'table' then TriggerServerEvent('sander:area:delete', tonumber(d.id)) end
    cb('ok')
end)

RegisterNUICallback('deleteRoad', function(d, cb)
    if type(d) == 'table' then TriggerServerEvent('sander:road:delete', tonumber(d.id)) end
    cb('ok')
end)

RegisterNUICallback('renameZone', function(d, cb)
    if type(d) == 'table' and type(d.name) == 'string' then
        TriggerServerEvent('sander:area:rename', tonumber(d.id), d.name)
    end
    cb('ok')
end)

-- Skal sonenavnet trykkes inn på selve kartet ved neste baking?
RegisterNUICallback('toggleKart', function(d, cb)
    if type(d) == 'table' then
        TriggerServerEvent('sander:area:kart', tonumber(d.id), d.on == true)
    end
    cb('ok')
end)

RegisterNUICallback('renameRoad', function(d, cb)
    if type(d) == 'table' and type(d.name) == 'string' then
        TriggerServerEvent('sander:road:rename', tonumber(d.id), d.name)
    end
    cb('ok')
end)

-- Kalibreringspunkt: UI sender bildepiksel, vi legger til spillerens
-- verdensposisjon – sammen gir to slike punkter hele transformasjonen.
RegisterNUICallback('calibPoint', function(d, cb)
    if type(d) == 'table' then
        local c = GetEntityCoords(PlayerPedId())
        TriggerServerEvent('sander:calib:set',
            tonumber(d.index), tonumber(d.px), tonumber(d.py), c.x, c.y)
    end
    cb('ok')
end)

-- GTA-sonegrenser til editoren: skanner hele kartet i 100 m-rutenett og
-- sender kodene til UI-et, som tegner grensene som rosa linjer.
-- Skannes én gang og mellomlagres (ca. 11 000 oppslag, spredt over frames).
local gtaGridCache = nil
local gtaGridBusy = false

RegisterNUICallback('requestGtaZones', function(_, cb)
    cb('ok')
    if gtaGridCache then
        SendNUIMessage({ action = 'gtaZones', grid = gtaGridCache })
        return
    end
    if gtaGridBusy then return end
    gtaGridBusy = true
    CreateThread(function()
        local minX, maxX = -4200.0, 4600.0
        local minY, maxY = -4400.0, 8200.0
        local step = 100.0
        local cols = math.floor((maxX - minX) / step) + 1
        local rows = math.floor((maxY - minY) / step) + 1
        local names, nameIdx, codes = {}, {}, {}
        local n = 0
        for r = 0, rows - 1 do
            local y = minY + r * step
            for c = 0, cols - 1 do
                local x = minX + c * step
                local code = GetNameOfZone(x, y, 30.0) or ''
                local idx = nameIdx[code]
                if not idx then
                    names[#names + 1] = code
                    idx = #names
                    nameIdx[code] = idx
                end
                n = n + 1
                codes[n] = idx
            end
            if r % 8 == 7 then Wait(0) end   -- ikke heng spillet
        end
        gtaGridCache = {
            minX = minX, minY = minY, step = step,
            cols = cols, rows = rows, names = names, codes = codes,
        }
        gtaGridBusy = false
        SendNUIMessage({ action = 'gtaZones', grid = gtaGridCache })
    end)
end)
