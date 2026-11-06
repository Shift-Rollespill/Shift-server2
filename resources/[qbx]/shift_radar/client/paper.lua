-- Radarutskrift: arket som vises når itemet brukes, eller når noen viser det frem til deg.

local open = false

local function closePaper()
    if not open then return end
    open = false
    SendNUIMessage({ action = 'paper', open = false })
end

local function openPaper(radar, slot)
    if type(radar) ~= 'table' then return end
    open = true
    SendNUIMessage({ action = 'paper', open = true, data = radar, canShow = slot ~= nil })

    CreateThread(function()
        while open do
            -- ESC og backspace lukker arket i stedet for å åpne pausemenyen.
            DisableControlAction(0, 200, true)
            DisableControlAction(0, 199, true)
            DisableControlAction(0, 24, true)
            DisableControlAction(0, 25, true)

            if IsDisabledControlJustPressed(0, 200) or IsControlJustPressed(0, 177) then
                closePaper()
            elseif slot and IsControlJustPressed(0, 38) then
                TriggerServerEvent('shift_radar:server:show', slot)
            end

            if IsEntityDead(cache.ped) then closePaper() end
            Wait(0)
        end
    end)
end

-- ox_inventory: items.lua -> radarutskrift.client.export = 'shift_radar.usePaper'
exports('usePaper', function(_, slot)
    if open then return closePaper() end
    local metadata = slot and slot.metadata
    openPaper(metadata and metadata.radar, slot and slot.slot)
end)

RegisterNetEvent('shift_radar:client:viewPaper', function(radar)
    if open then closePaper() end
    openPaper(radar, nil)
end)

AddEventHandler('onResourceStop', function(resource)
    if resource == cache.resource then closePaper() end
end)
