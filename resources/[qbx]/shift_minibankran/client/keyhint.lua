--- Tastehintet nederst til høyre ("[E] TAP / [ESC] STOPP"), slik NoPixel
--- viser det mens man pryer.

local visible = false

--- @param rows { key: string, label: string }[]
function ShowKeyHint(rows)
    visible = true
    SendNUIMessage({ action = 'keyhint', rows = rows, visible = true })
end

function HideKeyHint()
    if not visible then return end
    visible = false
    SendNUIMessage({ action = 'keyhint', visible = false })
end

AddEventHandler('onResourceStop', function(resource)
    if resource == cache.resource then HideKeyHint() end
end)
