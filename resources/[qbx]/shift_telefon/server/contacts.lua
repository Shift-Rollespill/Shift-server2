-- shift_telefon - kontakter, blokkerte nummer, bedrifter og «personer i naerheten».
if not Telefon then return end

local function cleanName(v)
    if type(v) ~= 'string' then return nil end
    v = v:gsub('[%c<>]', ''):gsub('^%s+', ''):gsub('%s+$', '')
    return v ~= '' and v:sub(1, 40) or nil
end

--- Telefonnummer fra UI-en: bare sifre, 3-12 tegn (NPC-nummer kan vaere kortere enn 8).
function Telefon.CleanNumber(v)
    if type(v) ~= 'string' and type(v) ~= 'number' then return nil end
    v = tostring(v):gsub('%D', '')
    return (#v >= 3 and #v <= 12) and v or nil
end

--- Navnet en eier har lagret for et nummer, ellers nil.
function Telefon.ContactName(owner, number)
    return MySQL.scalar.await('SELECT name FROM telefon_contacts WHERE owner = ? AND number = ? LIMIT 1', { owner, number })
end

--- Om eieren har blokkert nummeret.
function Telefon.IsBlocked(owner, number)
    return MySQL.scalar.await('SELECT 1 FROM telefon_blocked WHERE owner = ? AND number = ?', { owner, number }) ~= nil
end

local function cleanPhoto(v)
    if type(v) ~= 'string' or #v > 512 then return nil end
    if v:match('^https://[^%s\'"()\\]+$') or v:match('^#%x%x%x%x%x%x$') or v:match('^linear%-gradient%([%w%s#%%,%.%-]+%)$') then return v end
    return nil
end

---------------------------------------------------------------------------------------------------
-- Kontakter
---------------------------------------------------------------------------------------------------

lib.callback.register('shift_telefon:getContacts', function(src)
    local active = Telefon.Require(src)
    if not active or not active.unlocked then return false end
    local contacts = MySQL.query.await('SELECT id, name, number, photo, fav FROM telefon_contacts WHERE owner = ? ORDER BY name', { active.number }) or {}
    local blocked = {}
    for _, row in ipairs(MySQL.query.await('SELECT number FROM telefon_blocked WHERE owner = ?', { active.number }) or {}) do
        blocked[row.number] = true
    end
    for _, c in ipairs(contacts) do
        c.fav = c.fav == 1 or c.fav == true
        c.blocked = blocked[c.number] or nil
    end
    return { contacts = contacts, businesses = Telefon.Businesses() }
end)

lib.callback.register('shift_telefon:saveContact', function(src, data)
    local active = Telefon.Require(src)
    if not active or not active.unlocked or type(data) ~= 'table' then return false end
    local name, number = cleanName(data.name), Telefon.CleanNumber(data.number)
    if not name or not number then return false end
    local photo = cleanPhoto(data.photo)

    if type(data.id) == 'number' then
        local n = MySQL.update.await('UPDATE telefon_contacts SET name = ?, number = ?, photo = ? WHERE id = ? AND owner = ?',
            { name, number, photo, data.id, active.number })
        return n and n > 0 and data.id or false
    end
    local count = MySQL.scalar.await('SELECT COUNT(*) FROM telefon_contacts WHERE owner = ?', { active.number }) or 0
    if count >= 500 then return false end
    return MySQL.insert.await('INSERT INTO telefon_contacts (owner, name, number, photo) VALUES (?, ?, ?, NULLIF(?, \'\'))', { active.number, name, number, photo or '' })
end)

lib.callback.register('shift_telefon:deleteContact', function(src, id)
    local active = Telefon.Require(src)
    if not active or not active.unlocked or type(id) ~= 'number' then return false end
    MySQL.update.await('DELETE FROM telefon_contacts WHERE id = ? AND owner = ?', { id, active.number })
    return true
end)

lib.callback.register('shift_telefon:favContact', function(src, id, fav)
    local active = Telefon.Require(src)
    if not active or not active.unlocked or type(id) ~= 'number' then return false end
    MySQL.update.await('UPDATE telefon_contacts SET fav = ? WHERE id = ? AND owner = ?', { fav and 1 or 0, id, active.number })
    return true
end)

lib.callback.register('shift_telefon:block', function(src, number, on)
    local active = Telefon.Require(src)
    number = Telefon.CleanNumber(number)
    if not active or not active.unlocked or not number or number == active.number then return false end
    if on then
        MySQL.insert.await('INSERT IGNORE INTO telefon_blocked (owner, number) VALUES (?, ?)', { active.number, number })
    else
        MySQL.update.await('DELETE FROM telefon_blocked WHERE owner = ? AND number = ?', { active.number, number })
    end
    return true
end)

---------------------------------------------------------------------------------------------------
-- Personer i naerheten (del kontakt, ansett, send aksjer)
---------------------------------------------------------------------------------------------------

--- Spillere naer en kilde, med karakternavn. Avstanden sjekkes her, ikke pa klienten.
function Telefon.Nearby(src)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return {} end
    local origin = GetEntityCoords(ped)
    local out = {}
    for _, id in ipairs(GetPlayers()) do
        local other = tonumber(id)
        if other ~= src then
            local otherPed = GetPlayerPed(other)
            local dist = otherPed ~= 0 and #(GetEntityCoords(otherPed) - origin) or 999
            if dist <= Config.NearbyRadius then
                local player = exports.qbx_core:GetPlayer(other)
                local info = player and player.PlayerData.charinfo
                if info then
                    out[#out + 1] = { id = other, name = ('%s %s'):format(info.firstname or '', info.lastname or ''), dist = math.floor(dist * 10) / 10 }
                end
            end
        end
    end
    table.sort(out, function(a, b) return a.dist < b.dist end)
    return out
end

function Telefon.IsNear(src, target)
    for _, p in ipairs(Telefon.Nearby(src)) do
        if p.id == target then return p end
    end
    return nil
end

-- Listen telefonen viser: du ser bare navnet hvis du har personen lagret som kontakt (ellers ville
-- telefonen avslore karakternavnet til fremmede). Ellers vises de som «Person i naerheten» med ID.
lib.callback.register('shift_telefon:nearby', function(src)
    local active = Telefon.Require(src)
    if not active then return {} end
    local out = {}
    for _, p in ipairs(Telefon.Nearby(src)) do
        local number = Telefon.NumberOf(p.id)
        out[#out + 1] = { id = p.id, dist = p.dist, name = number and Telefon.ContactName(active.number, number) or nil }
    end
    return out
end)

-- Del noe med en i naerheten (som AirDrop): kontaktkort, bilde eller notat legges rett inn pa telefonen
-- deres, med et varsel. data = { target, kind = 'contact'|'photo'|'note', name?, number?, photo?, title?, body? }
local shared = {}   -- [src] = { tidspunkter }
lib.callback.register('shift_telefon:shareNearby', function(src, data)
    local active = Telefon.Require(src)
    if not active or not active.unlocked or type(data) ~= 'table' or type(data.target) ~= 'number' then return false end
    if not Telefon.IsNear(src, data.target) then return false end
    local now, recent = os.time(), {}
    for _, t in ipairs(shared[src] or {}) do if now - t < 60 then recent[#recent + 1] = t end end
    if #recent >= 10 then return false end
    recent[#recent + 1] = now
    shared[src] = recent

    local to = Telefon.NumberOf(data.target)
    if not to then return false end
    local from = Telefon.ContactName(to, active.number) or 'Noen i nærheten'
    if data.kind == 'contact' then
        local name, number = cleanName(data.name), Telefon.CleanNumber(data.number)
        if not name or not number then return false end
        if not MySQL.scalar.await('SELECT 1 FROM telefon_contacts WHERE owner = ? AND number = ?', { to, number }) then
            MySQL.insert.await('INSERT INTO telefon_contacts (owner, name, number) VALUES (?, ?, ?)', { to, name, number })
        end
        Telefon.Notify(to, { app = 'telefon', title = 'Ny kontakt', body = ('%s delte kontakten %s med deg'):format(from, name) })
    elseif data.kind == 'photo' then
        if not Telefon.IsPhotoUrl(data.photo) then return false end
        MySQL.insert.await('INSERT INTO telefon_photos (number, url) VALUES (?, ?)', { to, data.photo })
        Telefon.Notify(to, { app = 'bilder', title = 'Nytt bilde', body = ('%s delte et bilde med deg'):format(from) })
    elseif data.kind == 'note' then
        local title = cleanName(data.title) or 'Delt notat'
        local body = type(data.body) == 'string' and data.body:gsub('[%z\1-\8\11\12\14-\31<>]', ''):sub(1, 4000) or ''
        MySQL.insert.await('INSERT INTO telefon_notes (number, title, body, folder) VALUES (?, ?, ?, ?)', { to, title, body, 'Privat' })
        Telefon.Notify(to, { app = 'notater', title = 'Nytt notat', body = ('%s delte «%s» med deg'):format(from, title) })
    else
        return false
    end
    return true
end)

AddEventHandler('playerDropped', function()
    shared[source] = nil
end)

-- Del kontakten min: mottakeren far kontaktkortet lagt inn og et varsel.
lib.callback.register('shift_telefon:shareContact', function(src, target)
    local active = Telefon.Require(src)
    if not active or not active.unlocked or type(target) ~= 'number' or not Telefon.IsNear(src, target) then return false end
    local targetNumber = Telefon.NumberOf(target)
    if not targetNumber then return false end
    local raw = MySQL.scalar.await('SELECT settings FROM telefon_phones WHERE number = ?', { active.number })
    local ok, settings = pcall(json.decode, raw or '')
    local name = ok and type(settings) == 'table' and settings.myName or nil
    if not name then
        local player = exports.qbx_core:GetPlayer(src)
        local info = player and player.PlayerData.charinfo or {}
        name = ('%s %s'):format(info.firstname or '', info.lastname or '')
    end
    if not MySQL.scalar.await('SELECT 1 FROM telefon_contacts WHERE owner = ? AND number = ?', { targetNumber, active.number }) then
        MySQL.insert.await('INSERT INTO telefon_contacts (owner, name, number) VALUES (?, ?, ?)', { targetNumber, name:sub(1, 40), active.number })
    end
    Telefon.Notify(targetNumber, { app = 'telefon', title = 'Ny kontakt', body = ('%s delte kontakten sin med deg'):format(name) })
    return true
end)

---------------------------------------------------------------------------------------------------
-- Bedrifter
---------------------------------------------------------------------------------------------------

local ICONS = { mechanic = 'wrench', police = 'shield', ambulance = 'shield', cardealer = 'car', realestate = 'store' }

-- jobb -> nodnummer (Config.EmergencyNumbers)
local emergencyNumber = {}
for number, em in pairs(Config.EmergencyNumbers or {}) do
    if em.job then emergencyNumber[em.job] = number end
end

function Telefon.Businesses()
    local list = {}
    for name, job in pairs(exports.qbx_core:GetJobs() or {}) do
        if not Config.HiddenBusinesses[name] then
            local count = exports.qbx_core:GetDutyCountJob(name) or 0
            local emergency = emergencyNumber[name]
            list[#list + 1] = {
                job = name, name = job.label or name, category = job.type == 'leo' and 'Nødetat' or (job.type == 'ems' and 'Nødetat' or 'Bedrift'),
                -- Nodetatene ringes pa 112/113 og kan alltid ringes (ingen svar = nodetaten far beskjed).
                open = emergency ~= nil or count > 0, icon = ICONS[name] or 'store', number = emergency,
            }
        end
    end
    -- Apne (noen pa jobb som kan svare) overst, ellers alfabetisk.
    table.sort(list, function(a, b)
        if a.open ~= b.open then return a.open end
        return a.name < b.name
    end)
    return list
end
