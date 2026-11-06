-- FPS-vakt (server): slår sammen sammendragene fra spillerne til en periode
-- (fra restart til restart), lagrer den hvert 5. minutt og skriver rapporten for
-- forrige periode når ressursen starter igjen. Ingen spillerkommandoer; bare
-- konsollen (txAdmin) kan bruke «fpsvakt». Samme kode på dev og prod.
local Agg = require 'shared.agg'

local RESOURCE = GetCurrentResourceName()
local PERIOD_FILE = 'data/periode.json'
local SAVE_MS = 300000
local MIN_BATCH_GAP = 240 -- sekunder mellom sammendrag fra samme spiller (klienten sender hvert 300.)

local function fmtTime(t) return os.date('%Y-%m-%d %H:%M', t) end

local function readPeriod()
    local raw = LoadResourceFile(RESOURCE, PERIOD_FILE)
    if not raw or raw == '' then return nil end
    local ok, data = pcall(json.decode, raw)
    return ok and type(data) == 'table' and data or nil
end

local function writeReport(period, why)
    if not period or not period.total or (period.total.n or 0) == 0 then return nil end
    local name = ('rapporter/%s_til_%s'):format(os.date('%Y-%m-%d_%H%M', period.start), os.date('%Y-%m-%d_%H%M', period.last))
    SaveResourceFile(RESOURCE, name .. '.md', Agg.report(period, { formatTime = fmtTime }), -1)
    SaveResourceFile(RESOURCE, name .. '.json', json.encode(period), -1)
    print(('[fpsvakt] Rapport (%s) skrevet: %s/%s.md'):format(why, RESOURCE, name))
    return name
end

-- Forrige periode (fram til restarten) blir en rapport, så starter en ny.
local function normalize(p)
    -- JSON gjør tall-nøkler i histogrammet om til strenger/arrays; gjør dem til tall igjen.
    local hist = {}
    for k, v in pairs(p.hist or {}) do hist[tonumber(k)] = v end
    p.hist = hist
    p.players = {}
    return p
end

do
    local previous = readPeriod()
    if previous then
        writeReport(normalize(previous), 'forrige periode')
        -- Tøm filen, så samme periode ikke rapporteres igjen ved en rask ny restart.
        SaveResourceFile(RESOURCE, PERIOD_FILE, '', -1)
    end
end

local period = Agg.newPeriod(os.time())
local dirty = false
local lastBatch = {}

local function save()
    if not dirty then return end
    dirty = false
    -- players (spiller-id-er i økta) lagres ikke; bare antallet.
    local copy = {}
    for k, v in pairs(period) do if k ~= 'players' then copy[k] = v end end
    SaveResourceFile(RESOURCE, PERIOD_FILE, json.encode(copy), -1)
end

RegisterNetEvent('shift_fpsvakt:sammendrag', function(batch)
    local src = source
    local now = os.time()
    if lastBatch[src] and now - lastBatch[src] < MIN_BATCH_GAP then return end
    lastBatch[src] = now
    if Agg.merge(period, batch, src, now) then dirty = true end
end)

AddEventHandler('playerDropped', function()
    lastBatch[source] = nil
end)

CreateThread(function()
    while true do
        Wait(SAVE_MS)
        save()
    end
end)

AddEventHandler('txAdmin:events:serverShuttingDown', save)
AddEventHandler('onResourceStop', function(res)
    if res == RESOURCE then save() end
end)

-- Bare serverkonsollen (source 0): «fpsvakt» = status, «fpsvakt rapport» = rapport nå
-- uten å nullstille perioden.
RegisterCommand('fpsvakt', function(source, args)
    if source ~= 0 then return end
    if args[1] == 'rapport' then
        dirty = true
        save()
        writeReport(normalize(readPeriod() or {}), 'manuell, perioden fortsetter')
        return
    end
    local t = period.total
    print(('[fpsvakt] Periode fra %s: %d spillere, %.1f timer målt, snitt %.0f FPS, under 30: %.1f %%, fall: %.1f %%')
        :format(fmtTime(period.start), period.playerCount, t.n / 3600, t.n > 0 and t.sum / t.n or 0,
            t.n > 0 and t.low / t.n * 100 or 0, t.n > 0 and t.drop / t.n * 100 or 0))
end, true)
