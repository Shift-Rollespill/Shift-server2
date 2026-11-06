-- shift_telefon - Torget: annonser for kjøretøy, eiendom og ting. Handelen skjer ved at folk møtes;
-- telefonen viser bare annonsen og lar kjøperen sende melding til selgeren.
if not Telefon then return end

local CATS = { ['Kjøretøy'] = 'car', ['Eiendom'] = 'house', ['Ting'] = 'wrench' }
local MAX_ACTIVE = 10
local DAYS = 14
local posted = {}   -- [src] = { tidspunkter }, mot spam

local function phone(src)
    local active = Telefon.Require(src)
    return active and active.unlocked and active or nil
end

local function text(v, max)
    if type(v) ~= 'string' then return '' end
    return (v:gsub('[%z\1-\8\11\12\14-\31<>]', '')):gsub('^%s+', ''):gsub('%s+$', ''):sub(1, max)
end

local function sellerName(src)
    local p = exports.qbx_core:GetPlayer(src)
    local c = p and p.PlayerData.charinfo
    return c and ('%s %s'):format(c.firstname or '', c.lastname or '') or 'Ukjent'
end

local function view(row, viewer)
    local ok, images = pcall(json.decode, row.images or '[]')
    return {
        id = row.id, title = row.title, cat = row.cat, icon = CATS[row.cat] or 'wrench',
        price = ('%s kr'):format(tostring(row.price):reverse():gsub('(%d%d%d)', '%1 '):reverse():gsub('^%s+', '')),
        place = row.place or '', desc = row.description or '', images = ok and type(images) == 'table' and images or {},
        seller = row.seller_name, number = row.seller, mine = row.seller == viewer, ts = tonumber(row.ts) or 0,
    }
end

lib.callback.register('shift_telefon:getAds', function(src)
    local active = phone(src)
    if not active then return false end
    local rows = MySQL.query.await([[
        SELECT id, seller, seller_name, title, cat, price, place, description, images, UNIX_TIMESTAMP(created_at) AS ts
        FROM telefon_ads WHERE status = 'aktiv' AND created_at > NOW() - INTERVAL ? DAY ORDER BY id DESC LIMIT 200
    ]], { DAYS }) or {}
    local out = {}
    for i, r in ipairs(rows) do out[i] = view(r, active.number) end
    return out
end)

--- data = { title, cat, price, desc, images = { lenke, ... }, place }
lib.callback.register('shift_telefon:publishAd', function(src, data)
    local active = phone(src)
    if not active or type(data) ~= 'table' then return false end
    local now, recent = os.time(), {}
    for _, t in ipairs(posted[src] or {}) do if now - t < 3600 then recent[#recent + 1] = t end end
    if #recent >= 5 then return { error = 'for_mange' } end

    local title = text(data.title, 60)
    local price = math.floor(tonumber(data.price) or -1)
    if title == '' or not CATS[data.cat] or price < 0 or price > 999999999 then return false end
    local count = MySQL.scalar.await("SELECT COUNT(*) FROM telefon_ads WHERE seller = ? AND status = 'aktiv' AND created_at > NOW() - INTERVAL ? DAY", { active.number, DAYS }) or 0
    if count >= MAX_ACTIVE then return { error = 'fullt' } end

    local images = {}
    if type(data.images) == 'table' then
        for i = 1, math.min(#data.images, 3) do
            if Telefon.IsPhotoUrl(data.images[i]) then images[#images + 1] = data.images[i] end
        end
    end
    recent[#recent + 1] = now
    posted[src] = recent
    local id = MySQL.insert.await([[
        INSERT INTO telefon_ads (seller, seller_name, title, cat, price, place, description, images) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
    ]], { active.number, sellerName(src), title, data.cat, price, text(data.place, 60), text(data.desc, 600), json.encode(images) })
    if not id then return false end
    return view({ id = id, seller = active.number, seller_name = sellerName(src), title = title, cat = data.cat, price = price,
        place = text(data.place, 60), description = text(data.desc, 600), images = json.encode(images), ts = now }, active.number)
end)

local function closeAd(src, data, status)
    local active = phone(src)
    if not active or type(data) ~= 'table' or type(data.id) ~= 'number' then return false end
    return (MySQL.update.await('UPDATE telefon_ads SET status = ? WHERE id = ? AND seller = ?', { status, data.id, active.number }) or 0) > 0
end

lib.callback.register('shift_telefon:soldAd', function(src, data) return closeAd(src, data, 'solgt') end)
lib.callback.register('shift_telefon:deleteAd', function(src, data) return closeAd(src, data, 'slettet') end)

AddEventHandler('playerDropped', function()
    posted[source] = nil
end)
