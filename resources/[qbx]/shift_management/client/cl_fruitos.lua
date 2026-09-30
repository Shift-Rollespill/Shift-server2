-- Sjefsmenyen som app i FruitOS (shift_fruitos). Appen er den vanlige
-- sjefsmenyen (ui/index.html) i FruitOS-modus: uten laptop-ramme, og den henter
-- åpne-dataene selv via 'fruitosOpen' i cl_boss.lua. Serveren sjekker fortsatt
-- sjefsrettighetene. Hvilke maskiner som har appen styres i shift_fruitos/config.lua.
local function registerApp()
    if GetResourceState('shift_fruitos') ~= 'started' then return end
    exports['shift_fruitos']:RegisterApp({
        id = 'sjefsmeny',
        label = 'Sjefsmeny',
        icon = 'boss',
        color = { '#22d3e6', '#00818f' },
        -- Den vanlige sjefsmenyen (ui/index.html) uten laptop-rammen.
        url = ('nui://%s/ui/index.html'):format(GetCurrentResourceName()),
        width = 1000,
        height = 560,
        -- Sjefsmenyen er laget for 1100 × 620 og skaleres i takt med vinduet.
        designWidth = 1100,
        designHeight = 620,
        -- Innloggingen for de som ikke jobber her får sjefsmenyens farger (ui/style.css).
        login = {
            background = '#080c12', surface = '#0c1119', field = '#10151d', line = 'rgba(55, 58, 64, .8)',
            accent = '#00b4c8', accentText = '#ffffff', text = '#ffffff', muted = 'rgba(255, 255, 255, .6)'
        }
    })
end

AddEventHandler('shift_fruitos:ready', registerApp)
CreateThread(function()
    Wait(1000)
    registerApp()
end)
