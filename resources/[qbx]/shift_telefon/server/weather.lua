-- shift_telefon - Vær. Været kommer fra Renewed_Weathersync (værmeldingen via exports.getForecast hvis den
-- finnes, ellers bare været nå). Temperaturen er laget for Oslo: værtype, måned og tid på døgnet.
if not Telefon then return end

-- Grunntemperatur per værtype (en vanlig dag i mai/september).
local BASE = {
    EXTRASUNNY = 19, CLEAR = 16, CLOUDS = 13, OVERCAST = 11, CLEARING = 12, SMOG = 13, FOGGY = 9,
    RAIN = 9, THUNDER = 10, SNOW = -2, SNOWLIGHT = 0, BLIZZARD = -7, XMAS = -4, HALLOWEEN = 7, NEUTRAL = 12,
}
-- Hvor mye varmere/kaldere hver måned er enn grunnen (Oslo).
local MONTH = { -13, -12, -8, -3, 2, 5, 7, 6, 2, -3, -8, -12 }
local KIND = {
    EXTRASUNNY = 'sol', CLEAR = 'sol', CLOUDS = 'delvis', CLEARING = 'delvis', SMOG = 'delvis', NEUTRAL = 'delvis',
    OVERCAST = 'sky', FOGGY = 'sky', RAIN = 'regn', SNOW = 'sky', SNOWLIGHT = 'sky', BLIZZARD = 'sky',
    THUNDER = 'torden', XMAS = 'sky', HALLOWEEN = 'sky',
}
local DAYS = { 'Søn', 'Man', 'Tir', 'Ons', 'Tor', 'Fre', 'Lør' }

local function temp(weather, hour)
    local base = (BASE[weather] or 12) + MONTH[tonumber(os.date('%m'))]
    -- Varmest rundt kl. 15, kaldest rundt kl. 04.
    return math.floor(base + 4 * math.cos((hour - 15) / 24 * 2 * math.pi) + 0.5)
end

local function kind(weather, hour)
    local k = KIND[weather] or 'delvis'
    if (hour >= 22 or hour < 6) and (k == 'sol' or k == 'delvis') then return 'natt' end
    return k
end

local function forecast()
    local list
    if GetResourceState('Renewed_Weathersync') == 'started' then
        local ok, res = pcall(function() return exports.Renewed_Weathersync:getForecast() end)
        if ok and type(res) == 'table' and #res > 0 then list = res end
    end
    if not list then
        local now = GlobalState.weather
        list = { { weather = type(now) == 'table' and now.weather or 'CLEAR', time = 99999 } }
    end
    return list
end

--- Været om så mange ekte minutter (listen er værtyper med minutter igjen, den første er nå).
local function weatherAt(list, minutes)
    local t = 0
    for _, w in ipairs(list) do
        t = t + (tonumber(w.time) or 0)
        if minutes < t then return w.weather end
    end
    return list[#list].weather
end

lib.callback.register('shift_telefon:getWeather', function(src)
    if not Telefon.Require(src) then return false end
    local list = forecast()
    local clock = GlobalState.currentTime
    local hour = type(clock) == 'table' and tonumber(clock.hour) or tonumber(os.date('%H'))
    -- Så mange ekte minutter per spilltime (timeScale er millisekunder per spillminutt).
    local perHour = (tonumber(GlobalState.timeScale) or 2000) * 60 / 60000

    local now = list[1].weather
    local out = { temp = temp(now, hour), kind = kind(now, hour), hours = {}, days = {} }
    for i = 0, 5 do
        local h = (hour + i) % 24
        local w = weatherAt(list, i * perHour)
        out.hours[#out.hours + 1] = { i == 0 and 'Nå' or ('%02d'):format(h), kind(w, h), temp(w, h) }
    end
    local weekday = tonumber(os.date('%w'))
    local lo, hi
    for d = 0, 9 do
        local noon = math.max(0, (d * 24 + 14 - hour) * perHour)
        local w = weatherAt(list, noon)
        local dlo, dhi = temp(w, 4), temp(w, 15)
        if d == 0 then lo, hi = dlo, dhi end
        out.days[#out.days + 1] = { d == 0 and 'I dag' or DAYS[(weekday + d) % 7 + 1], KIND[w] or 'delvis', dlo, dhi }
    end
    out.lo, out.hi = lo, hi
    return out
end)
