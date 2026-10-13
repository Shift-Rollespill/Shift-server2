-- Open hint (DESIGN.md «Åpne-hint», Figma 88:2): a key strip bottom right that
-- tells the player which keys open the system at this place. Drawn by the NUI
-- without focus. Callers ask for it while the player stands at a place, either
-- once per tick or every frame; it hides itself when nobody has asked for a while.
local client = client
local kinds = { clothing = true, wardrobe = true, barber = true, tattoo = true, surgeon = true, jobCivil = true, jobWorking = true }
local HIDE_AFTER = 300 -- ms without a request

local shown, wanted, requestedAt = nil, nil, 0

local function send(kind)
    if shown == kind then return end
    shown = kind
    SendNuiMessage(json.encode({
        type = "appearance_hint",
        kind = kind,
        locale = GetConvar("illenium-appearance:uiLocale", "nb")
    }))
end

-- Nothing else on screen should compete with the hint, and it must never show
-- over the editor, a menu with focus, the pause menu, a vehicle or a dead player.
local function blocked()
    local ped = cache.ped
    return client.getConfig() ~= nil
        or IsNuiFocused()
        or IsPauseMenuActive()
        or cache.vehicle
        or IsEntityDead(ped)
        or IsPedFatallyInjured(ped)
end

function ShowOpenHint(kind)
    if not kinds[kind] then return end
    wanted, requestedAt = kind, GetGameTimer()
    send(not blocked() and kind or nil)
end

function HideOpenHint()
    wanted = nil
    send(nil)
end

-- Can the player act on the hint right now (same rules as showing it)?
function OpenHintActive()
    return shown ~= nil
end

CreateThread(function()
    while true do
        Wait(100)
        if wanted and GetGameTimer() - requestedAt > HIDE_AFTER then
            HideOpenHint()
        elseif wanted then
            send(not blocked() and wanted or nil)
        end
    end
end)

exports("showHint", ShowOpenHint)
exports("hideHint", HideOpenHint)
