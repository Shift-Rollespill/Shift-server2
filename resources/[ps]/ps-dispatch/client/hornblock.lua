-- Hindrer bilhornet når du skal rykke ut på et dispatchvarsel.
--
-- "Rykk ut" ligger på samme tast som hornet i GTA (E / INPUT_VEH_HORN).
-- client/main.lua kaller BlockDispatchHorn(ms):
--   * når et varsel vises (i like lang tid som varselet står på skjermen)
--   * når du begynner å holde inne E
-- Så lenge blokken er aktiv og du sitter i et kjøretøy, er hornet slått av.
-- Etterpå virker hornet som normalt.

local HORN_CONTROL = 86 -- INPUT_VEH_HORN
local blockUntil = 0
local running = false

function BlockDispatchHorn(ms)
    if string.upper(Config.RespondKeybind or 'E') ~= 'E' then return end
    blockUntil = math.max(blockUntil, GetGameTimer() + (tonumber(ms) or 5000))

    if running then return end
    running = true
    CreateThread(function()
        while GetGameTimer() < blockUntil do
            if IsPedInAnyVehicle(PlayerPedId(), false) then
                DisableControlAction(0, HORN_CONTROL, true)
                DisableControlAction(1, HORN_CONTROL, true)
                DisableControlAction(2, HORN_CONTROL, true)
            end
            Wait(0)
        end
        running = false
    end)
end
