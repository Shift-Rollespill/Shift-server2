-- shift_telefon - kamera og Bilder. Bildet tas i UI-en og lastes opp rett til Fivemanage med en
-- engangsadresse som serveren henter. Nokkelen forlater aldri serveren, og selve bildet gar aldri
-- gjennom serveren - her lagres bare lenken.
if not Telefon then return end

local API = 'https://api.fivemanage.com/api/v3/file/presigned-url'
local uploads = {}   -- [src] = { tidspunkter for de siste opplastingene }

local function phone(src)
    local active = Telefon.Require(src)
    return active and active.unlocked and active or nil
end

--- Godtar bare https-lenker til vertene i Config.Photos.Hosts (og underdomener av dem).
function Telefon.IsPhotoUrl(v)
    if type(v) ~= 'string' or #v > 512 then return false end
    local host = v:match('^https://([%w%.%-]+)/[^%s\'"()\\<>]*$')
    if not host then return false end
    host = host:lower()
    for _, allowed in ipairs(Config.Photos.Hosts) do
        if host == allowed or host:sub(-(#allowed + 1)) == '.' .. allowed then return true end
    end
    return false
end

local function cleanPlace(v)
    if type(v) ~= 'string' then return nil end
    v = v:gsub('[%c<>]', ''):sub(1, 60)
    return v:find('%S') and v or nil
end

local function view(row)
    return { id = row.id, src = row.url, fav = row.fav == 1 or row.fav == true, place = row.place, ts = tonumber(row.ts) or os.time() }
end

--- Engangsadresse for en opplasting. false nar nokkelen mangler, Fivemanage ikke svarer eller
--- spilleren har lastet opp for mye det siste minuttet.
lib.callback.register('shift_telefon:photoUploadUrl', function(src)
    if not phone(src) then return false end
    local key = GetConvar('shift_telefon_fivemanage', '')
    if key == '' then
        print('^3[shift_telefon]^7 Mangler Fivemanage-nokkel: set shift_telefon_fivemanage "..." i instans.cfg.')
        return false
    end

    local now, recent = os.time(), {}
    for _, t in ipairs(uploads[src] or {}) do
        if now - t < 60 then recent[#recent + 1] = t end
    end
    if #recent >= Config.Photos.UploadsPerMinute then uploads[src] = recent return false end
    recent[#recent + 1] = now
    uploads[src] = recent

    local p, settled = promise.new(), false
    local function done(v) if not settled then settled = true p:resolve(v) end end
    -- Svarer Fivemanage aldri, kalles aldri tilbakekallet. Da gir vi opp etter 10 sekunder.
    SetTimeout(10000, function() done(false) end)
    PerformHttpRequest(API, function(status, body)
        if status ~= 200 and status ~= 201 then
            print(('^1[shift_telefon]^7 Fivemanage ga ingen opplastingsadresse (%s).'):format(status))
            return done(false)
        end
        local ok, res = pcall(json.decode, body or '')
        local url = ok and type(res) == 'table' and type(res.data) == 'table' and res.data.presignedUrl
        done(type(url) == 'string' and url:match('^https://') and url or false)
    end, 'GET', '', { Authorization = key, ['User-Agent'] = 'shift_telefon' })
    return Citizen.Await(p)
end)

--- Lagrer lenken etter at UI-en har lastet opp bildet. data = { url, place? }
lib.callback.register('shift_telefon:savePhoto', function(src, data)
    local active = phone(src)
    if not active or type(data) ~= 'table' or not Telefon.IsPhotoUrl(data.url) then return false end
    local count = MySQL.scalar.await('SELECT COUNT(*) FROM telefon_photos WHERE number = ?', { active.number }) or 0
    if count >= Config.Photos.Max then return { error = 'fullt' } end
    local place = cleanPlace(data.place)
    local id = MySQL.insert.await('INSERT INTO telefon_photos (number, url, place) VALUES (?, ?, NULLIF(?, \'\'))', { active.number, data.url, place or '' })
    if not id then return false end
    return view({ id = id, url = data.url, place = place, fav = 0, ts = os.time() })
end)

lib.callback.register('shift_telefon:getPhotos', function(src)
    local active = phone(src)
    if not active then return false end
    local rows = MySQL.query.await([[
        SELECT id, url, place, fav, UNIX_TIMESTAMP(created_at) AS ts FROM telefon_photos
        WHERE number = ? ORDER BY id DESC LIMIT ?
    ]], { active.number, Config.Photos.Max }) or {}
    local out = {}
    for i, row in ipairs(rows) do out[i] = view(row) end
    return out
end)

lib.callback.register('shift_telefon:photoFav', function(src, data)
    local active = phone(src)
    if not active or type(data) ~= 'table' or type(data.id) ~= 'number' then return false end
    MySQL.update.await('UPDATE telefon_photos SET fav = ? WHERE id = ? AND number = ?', { data.fav and 1 or 0, data.id, active.number })
    return true
end)

lib.callback.register('shift_telefon:photoDelete', function(src, data)
    local active = phone(src)
    if not active or type(data) ~= 'table' or type(data.id) ~= 'number' then return false end
    MySQL.update.await('DELETE FROM telefon_photos WHERE id = ? AND number = ?', { data.id, active.number })
    return true
end)

AddEventHandler('playerDropped', function()
    uploads[source] = nil
end)
