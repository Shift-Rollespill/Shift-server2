-- Shift skrapelodd, klient. Viser rutenettet serveren har trukket og lar spilleren skrape med musa.
-- Esc lukker; serveren betaler ut når loddet lukkes.
local open = false

local function close()
    if not open then return end
    open = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    TriggerServerEvent('shift_skrapelodd:done')
end

exports('use', function(data, slot)
    if open then return end
    local s = type(slot) == 'table' and slot.slot or type(data) == 'table' and data.slot
    local ticket = lib.callback.await('shift_skrapelodd:open', false, s)
    if not ticket then
        return exports.qbx_core:Notify('Du har ikke noe skrapelodd.', 'error')
    end
    open = true
    SendNUIMessage({ action = 'open', cells = ticket.cells, prize = ticket.prize })
    SetNuiFocus(true, true)
end)

RegisterNUICallback('close', function(_, cb)
    cb(1)
    close()
end)

AddEventHandler('onResourceStop', function(name)
    if name == GetCurrentResourceName() and open then SetNuiFocus(false, false) end
end)
