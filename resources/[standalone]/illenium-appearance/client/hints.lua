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

-- /klesdiag: stand at a shop or wardrobe and run it, F8 shows why the hint
-- (and E/G) is missing. No request = no zone/wardrobe sees the player there;
-- a request but blocked = one of the reasons below; shown but not visible = NUI.
RegisterCommand("klesdiag", function()
    -- Admin only (set from the admin ACE by shift_adminace).
    if not LocalPlayer.state.shiftAdmin then return end
    local ped = cache.ped
    local age = requestedAt > 0 and GetGameTimer() - requestedAt or nil
    local function yes(v) return v and "^1JA^7" or "nei" end
    print("^3[illenium-appearance] klesdiag^7")
    print(("  hint ønsket: %s (%s)"):format(tostring(wanted),
        age and (age .. " ms siden") or "aldri - ingen sone/garderobe har sett deg"))
    print(("  hint vist:   %s"):format(tostring(shown)))
    print(("  editor/meny åpen (config): %s"):format(yes(client.getConfig() ~= nil)))
    print(("  NUI-fokus (en ressurs):    %s"):format(yes(IsNuiFocused())))
    print(("  pausemeny:                 %s"):format(yes(IsPauseMenuActive())))
    print(("  i kjøretøy (cache):        %s"):format(yes(cache.vehicle)))
    print(("  død/skadet:                %s"):format(yes(IsEntityDead(ped) or IsPedFatallyInjured(ped))))
    print(("  cache.ped = %s, PlayerPedId = %s"):format(tostring(ped), tostring(PlayerPedId())))
    print(("  posisjon: %s"):format(tostring(GetEntityCoords(PlayerPedId()))))
end, false)

exports("showHint", ShowOpenHint)
exports("hideHint", HideOpenHint)
