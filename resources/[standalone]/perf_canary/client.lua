-- Kjent kostnad: bruker nøyaktig GlobalState.canaryMs CPU-tid i Lua hvert bilde.
local now = os.nanotime

CreateThread(function()
    while true do
        local ms = GlobalState.canaryMs or 0
        if ms > 0 then
            local stopAt = now() + ms * 1e6
            while now() < stopAt do end
            Wait(0)
        else
            Wait(500)
        end
    end
end)

AddStateBagChangeHandler('canaryRaf', 'global', function(_, _, value)
    SendNUIMessage({ raf = value == true })
end)
