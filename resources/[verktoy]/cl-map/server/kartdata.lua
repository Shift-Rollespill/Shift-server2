-- Kartdata for cl-map: steder (GTA-soner gruppert under egne navn), veier, punkter (POI)
-- bilder og kategorier. Lages og endres i webkartskaperen (tools/webserver.mjs), som skriver
-- data/kart/<id>.json; data/aktivt.txt sier hvilket kart som brukes i spillet. Serveren leser
-- bare fila og sender den til spillerne, og sjekker jevnlig om den er endret.

local RES = GetCurrentResourceName()

local Kart = { steder = {}, veier = {}, punkter = {}, bilder = {}, aktiveGtaSoner = {}, kategorier = {} }
local sistRaw = nil

local function fil()
    local id = (LoadResourceFile(RES, 'data/aktivt.txt') or ''):gsub('%s', '')
    if id:match('^[%w%-]+$') then return ('data/kart/%s.json'):format(id) end
    return 'data/kartdata.json'
end

local function last()
    local raw = LoadResourceFile(RES, fil())
    if not raw or raw == '' or raw == sistRaw then return false end
    local ok, d = pcall(json.decode, raw)
    if not ok or type(d) ~= 'table' then
        print(('[cl-map] %s kunne ikke leses (ugyldig JSON)'):format(fil()))
        return false
    end
    sistRaw = raw
    d.steder, d.veier, d.punkter, d.bilder = d.steder or {}, d.veier or {}, d.punkter or {}, d.bilder or {}
    d.aktiveGtaSoner, d.kategorier = d.aktiveGtaSoner or {}, d.kategorier or {}
    Kart = d
    return true
end

RegisterNetEvent('cl-map:server:hent', function()
    TriggerLatentClientEvent('cl-map:client:data', source, 200000, { kart = Kart })
end)

CreateThread(function()
    last()
    while true do
        Wait(5000)
        if last() then
            print(('[cl-map] Kart «%s» lastet (%d steder, %d veier, %d punkter, %d bilder)'):format(tostring(Kart.navn), #Kart.steder, #Kart.veier, #Kart.punkter, #Kart.bilder))
            TriggerLatentClientEvent('cl-map:client:data', -1, 200000, { kart = Kart })
        end
    end
end)
