-- shift_telefon - Lifeinvader. Hver telefon har en personlig konto, og alle som jobber i en bedrift deler
-- bedriftens konto. Innlegg, likes, deling, bokmerker, følging, demping/blokkering og varsler.
if not Telefon then return end

local posted = {}   -- [src] = { tidspunkter }

local function text(v, max)
    if type(v) ~= 'string' then return '' end
    return (v:gsub('[%z\1-\8\11\12\14-\31<>]', '')):gsub('^%s+', ''):gsub('%s+$', ''):sub(1, max)
end

local function handleOf(v)
    v = type(v) == 'string' and v:lower():gsub('^@+', ''):gsub('[^a-z0-9_.]', '') or ''
    return v:sub(1, 15)
end

local function placeholders(n) return ('?,'):rep(n):sub(1, -2) end

local function uniqueHandle(base)
    base = handleOf(base)
    if #base < 3 then base = base .. 'bruker' end
    local h, n = base, 1
    while MySQL.scalar.await('SELECT 1 FROM telefon_li_accounts WHERE handle = ?', { h }) do
        n = n + 1
        h = base:sub(1, 15 - #tostring(n)) .. n
    end
    return h
end

local function view(a, viewer)
    if not a then return nil end
    local following = MySQL.scalar.await('SELECT COUNT(*) FROM telefon_li_follows WHERE follower = ?', { a.id }) or 0
    local followers = MySQL.scalar.await('SELECT COUNT(*) FROM telefon_li_follows WHERE followee = ?', { a.id }) or 0
    local out = { id = a.id, name = a.name, handle = '@' .. a.handle, bio = a.bio or '', photo = a.photo, following = following, followers = followers, biz = a.job ~= nil }
    if viewer and viewer ~= a.id then
        out.isFollowing = MySQL.scalar.await('SELECT 1 FROM telefon_li_follows WHERE follower = ? AND followee = ?', { viewer, a.id }) ~= nil
        out.hidden = MySQL.scalar.await('SELECT kind FROM telefon_li_hidden WHERE account = ? AND target = ?', { viewer, a.id })
    end
    return out
end

--- Kontoene denne spilleren kan bruke: den personlige (telefonen) og bedriftens (jobben).
local function myAccounts(src)
    local active = Telefon.Require(src)
    if not active or not active.unlocked then return nil end
    local list = {}
    local mine = MySQL.single.await('SELECT * FROM telefon_li_accounts WHERE owner = ? LIMIT 1', { active.number })
    if not mine then
        local p = exports.qbx_core:GetPlayer(src)
        local c = p and p.PlayerData.charinfo or {}
        local name = text(('%s %s'):format(c.firstname or '', c.lastname or ''), 30)
        if name == '' then name = 'Ny bruker' end
        local id = MySQL.insert.await('INSERT INTO telefon_li_accounts (owner, handle, name) VALUES (?, ?, ?)', { active.number, uniqueHandle((c.firstname or '') .. (c.lastname or '')), name })
        mine = id and MySQL.single.await('SELECT * FROM telefon_li_accounts WHERE id = ?', { id })
    end
    if mine then list[#list + 1] = mine end

    local p = exports.qbx_core:GetPlayer(src)
    local job = p and p.PlayerData.job
    if job and job.name ~= 'unemployed' and job.name ~= '' then
        local biz = MySQL.single.await('SELECT * FROM telefon_li_accounts WHERE job = ? LIMIT 1', { job.name })
        if not biz then
            local id = MySQL.insert.await('INSERT INTO telefon_li_accounts (job, handle, name) VALUES (?, ?, ?)', { job.name, uniqueHandle(job.name), text(job.label or job.name, 30) })
            biz = id and MySQL.single.await('SELECT * FROM telefon_li_accounts WHERE id = ?', { id })
        end
        if biz then list[#list + 1] = biz end
    end
    return list, active
end

local function useAccount(src, id)
    local list, active = myAccounts(src)
    for _, a in ipairs(list or {}) do
        if a.id == tonumber(id) then return a, active end
    end
    return nil
end

local function accountByHandle(h)
    return MySQL.single.await('SELECT * FROM telefon_li_accounts WHERE handle = ?', { handleOf(h) })
end

--- Om kontoen har blokkert (eller med kind = nil: dempet eller blokkert) en annen konto.
local function hides(account, other, kind)
    local k = MySQL.scalar.await('SELECT kind FROM telefon_li_hidden WHERE account = ? AND target = ?', { account, other })
    if kind then return k == kind end
    return k ~= nil
end

local function notify(target, kind, actor, post)
    if not target or target.id == actor.id then return end
    -- Ingen varsler fra kontoer du har dempet eller blokkert.
    if hides(target.id, actor.id) then return end
    -- Samme handling to ganger (like, fjern like, like igjen) gir bare ett varsel.
    if MySQL.scalar.await('SELECT 1 FROM telefon_li_notifs WHERE account = ? AND kind = ? AND actor = ? AND post <=> NULLIF(?, 0) LIMIT 1',
        { target.id, kind, actor.id, post or 0 }) then return end
    MySQL.insert.await('INSERT INTO telefon_li_notifs (account, kind, actor, post) VALUES (?, ?, ?, NULLIF(?, 0))', { target.id, kind, actor.id, post or 0 })
    if target.owner then
        local words = { fav = 'likte innlegget ditt', reply = 'svarte deg', rt = 'delte innlegget ditt', follow = 'begynte å følge deg' }
        Telefon.Notify(target.owner, { app = 'lifeinvader', title = actor.name, body = words[kind] or '' })
    end
end

--- Legger på tellere og hva seeren selv har gjort, og løser opp delinger til originalen.
local function decorate(viewer, rows)
    if #rows == 0 then return {} end
    local origIds, originals = {}, {}
    for _, r in ipairs(rows) do if r.repost_of then origIds[#origIds + 1] = r.repost_of end end
    if #origIds > 0 then
        for _, o in ipairs(MySQL.query.await(([[
            SELECT p.id, p.account, p.text, p.photo, p.place, p.reply_to, UNIX_TIMESTAMP(p.created_at) AS ts, a.name, a.handle, a.photo AS avatar
            FROM telefon_li_posts p JOIN telefon_li_accounts a ON a.id = p.account WHERE p.id IN (%s)]]):format(placeholders(#origIds)), origIds) or {}) do
            originals[o.id] = o
        end
    end
    local ids = {}
    for _, r in ipairs(rows) do ids[#ids + 1] = r.repost_of or r.id end
    local ph = placeholders(#ids)
    local favs, rts, faved, rted, saved = {}, {}, {}, {}, {}
    for _, x in ipairs(MySQL.query.await(('SELECT post, COUNT(*) AS n FROM telefon_li_likes WHERE post IN (%s) GROUP BY post'):format(ph), ids) or {}) do favs[x.post] = x.n end
    for _, x in ipairs(MySQL.query.await(('SELECT repost_of, COUNT(*) AS n FROM telefon_li_posts WHERE repost_of IN (%s) GROUP BY repost_of'):format(ph), ids) or {}) do rts[x.repost_of] = x.n end
    local args = { viewer, table.unpack(ids) }
    for _, x in ipairs(MySQL.query.await(('SELECT post FROM telefon_li_likes WHERE account = ? AND post IN (%s)'):format(ph), args) or {}) do faved[x.post] = true end
    for _, x in ipairs(MySQL.query.await(('SELECT post FROM telefon_li_bookmarks WHERE account = ? AND post IN (%s)'):format(ph), args) or {}) do saved[x.post] = true end
    for _, x in ipairs(MySQL.query.await(('SELECT repost_of FROM telefon_li_posts WHERE account = ? AND repost_of IN (%s)'):format(ph), args) or {}) do rted[x.repost_of] = true end

    local out = {}
    for _, r in ipairs(rows) do
        local src = r.repost_of and originals[r.repost_of] or (not r.repost_of and r)
        if src then
            local id = src.id
            out[#out + 1] = {
                key = r.id, id = id, account = src.account, name = src.name, handle = '@' .. src.handle, avatar = src.avatar,
                text = src.text, photo = src.photo, place = src.place, replyTo = src.reply_to and ('@' .. src.reply_to) or nil,
                ts = tonumber(src.ts) or 0, favs = favs[id] or 0, rts = rts[id] or 0,
                faved = faved[id] == true, rted = rted[id] == true, saved = saved[id] == true,
                repost = r.repost_of and r.name or nil,
            }
        end
    end
    return out
end

local POST_SELECT = [[
    SELECT p.id, p.account, p.text, p.photo, p.place, p.reply_to, p.repost_of, UNIX_TIMESTAMP(p.created_at) AS ts, a.name, a.handle, a.photo AS avatar
    FROM telefon_li_posts p JOIN telefon_li_accounts a ON a.id = p.account
]]

---------------------------------------------------------------------------------------------------
-- Lese
---------------------------------------------------------------------------------------------------

lib.callback.register('shift_telefon:liInit', function(src)
    local list = myAccounts(src)
    if not list then return false end
    local out = {}
    for _, a in ipairs(list) do out[#out + 1] = view(a) end
    return out
end)

lib.callback.register('shift_telefon:liFeed', function(src, data)
    local me = type(data) == 'table' and useAccount(src, data.account)
    if not me then return false end
    local rows = MySQL.query.await(POST_SELECT .. [[
        WHERE p.account NOT IN (SELECT target FROM telefon_li_hidden WHERE account = ?)
        ORDER BY p.id DESC LIMIT 80]], { me.id }) or {}
    return decorate(me.id, rows)
end)

lib.callback.register('shift_telefon:liProfile', function(src, data)
    local me = type(data) == 'table' and useAccount(src, data.account)
    if not me then return false end
    local a = data.handle and accountByHandle(data.handle) or me
    if not a then return false end
    local rows = MySQL.query.await(POST_SELECT .. ' WHERE p.account = ? ORDER BY p.id DESC LIMIT 60', { a.id }) or {}
    return { profile = view(a, me.id), posts = decorate(me.id, rows) }
end)

lib.callback.register('shift_telefon:liNotifs', function(src, data)
    local me = type(data) == 'table' and useAccount(src, data.account)
    if not me then return false end
    local rows = MySQL.query.await([[
        SELECT n.kind, UNIX_TIMESTAMP(n.created_at) AS ts, a.name, a.handle, a.photo, p.text AS snippet
        FROM telefon_li_notifs n JOIN telefon_li_accounts a ON a.id = n.actor LEFT JOIN telefon_li_posts p ON p.id = n.post
        WHERE n.account = ? ORDER BY n.id DESC LIMIT 50]], { me.id }) or {}
    for _, r in ipairs(rows) do r.handle = '@' .. r.handle end
    return rows
end)

lib.callback.register('shift_telefon:liExplore', function(src, data)
    local me = type(data) == 'table' and useAccount(src, data.account)
    if not me then return false end
    local q = text(data.query, 30):gsub('[%%_\\]', '')
    local people
    if #q > 0 then
        people = MySQL.query.await('SELECT * FROM telefon_li_accounts WHERE (name LIKE ? OR handle LIKE ?) AND id <> ? LIMIT 20', { '%' .. q .. '%', '%' .. handleOf(q) .. '%', me.id }) or {}
    else
        people = MySQL.query.await([[
            SELECT a.*, (SELECT COUNT(*) FROM telefon_li_follows f WHERE f.followee = a.id) AS fans FROM telefon_li_accounts a
            WHERE a.id <> ? AND a.id NOT IN (SELECT followee FROM telefon_li_follows WHERE follower = ?)
            ORDER BY fans DESC, a.id DESC LIMIT 6]], { me.id, me.id }) or {}
    end
    local out = { people = {}, topics = {} }
    for _, a in ipairs(people) do out.people[#out.people + 1] = view(a, me.id) end
    -- Populært: emneknagger fra den siste uken.
    local counts = {}
    for _, r in ipairs(MySQL.query.await('SELECT text FROM telefon_li_posts WHERE created_at > NOW() - INTERVAL 7 DAY AND repost_of IS NULL ORDER BY id DESC LIMIT 500') or {}) do
        for tag in (r.text or ''):gmatch('#[%wæøåÆØÅ_]+') do counts[tag] = (counts[tag] or 0) + 1 end
    end
    for tag, n in pairs(counts) do out.topics[#out.topics + 1] = { tag = tag, n = n } end
    table.sort(out.topics, function(a, b) return a.n > b.n end)
    for i = #out.topics, 6, -1 do out.topics[i] = nil end
    return out
end)

lib.callback.register('shift_telefon:liTopic', function(src, data)
    local me = type(data) == 'table' and useAccount(src, data.account)
    if not me or type(data.tag) ~= 'string' then return false end
    local tag = data.tag:gsub('[%%_\\]', ''):sub(1, 40)
    local rows = MySQL.query.await(POST_SELECT .. ' WHERE p.text LIKE ? AND p.repost_of IS NULL ORDER BY p.id DESC LIMIT 60', { '%' .. tag .. '%' }) or {}
    return decorate(me.id, rows)
end)

lib.callback.register('shift_telefon:liLists', function(src, data)
    local me = type(data) == 'table' and useAccount(src, data.account)
    if not me then return false end
    local saved = MySQL.query.await(POST_SELECT .. ' JOIN telefon_li_bookmarks b ON b.post = p.id WHERE b.account = ? ORDER BY p.id DESC LIMIT 60', { me.id }) or {}
    local hidden = { mute = {}, block = {} }
    for _, a in ipairs(MySQL.query.await('SELECT a.*, h.kind FROM telefon_li_hidden h JOIN telefon_li_accounts a ON a.id = h.target WHERE h.account = ?', { me.id }) or {}) do
        local list = hidden[a.kind]
        if list then list[#list + 1] = view(a) end
    end
    return { bookmarks = decorate(me.id, saved), muted = hidden.mute, blocked = hidden.block }
end)

---------------------------------------------------------------------------------------------------
-- Skrive
---------------------------------------------------------------------------------------------------

--- data = { account, text, photo?, place?, replyTo? }
lib.callback.register('shift_telefon:liPost', function(src, data)
    local me = type(data) == 'table' and useAccount(src, data.account)
    if not me then return false end
    local now, recent = os.time(), {}
    for _, t in ipairs(posted[src] or {}) do if now - t < 60 then recent[#recent + 1] = t end end
    if #recent >= 6 then return { error = 'for_mange' } end
    local body = text(data.text, 280)
    if body == '' then return false end
    local photo = Telefon.IsPhotoUrl(data.photo) and data.photo or nil
    local replyTo = data.replyTo and handleOf(data.replyTo) or nil
    if replyTo == '' then replyTo = nil end
    local replyAcc = replyTo and accountByHandle(replyTo)
    if replyAcc and hides(replyAcc.id, me.id, 'block') then return { error = 'blokkert' } end
    recent[#recent + 1] = now
    posted[src] = recent
    local id = MySQL.insert.await("INSERT INTO telefon_li_posts (account, text, photo, place, reply_to) VALUES (?, ?, NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''))",
        { me.id, body, photo or '', text(data.place, 60), replyTo or '' })
    if not id then return false end
    if replyAcc then notify(replyAcc, 'reply', me, id) end
    return decorate(me.id, { { id = id, account = me.id, text = body, photo = photo, place = data.place, reply_to = replyTo, ts = now, name = me.name, handle = me.handle, avatar = me.photo } })[1]
end)

local function post(id) return MySQL.single.await('SELECT * FROM telefon_li_posts WHERE id = ?', { tonumber(id) }) end
local function ownerOf(p) return p and MySQL.single.await('SELECT * FROM telefon_li_accounts WHERE id = ?', { p.account }) end

lib.callback.register('shift_telefon:liLike', function(src, data)
    local me = type(data) == 'table' and useAccount(src, data.account)
    local p = me and post(data.post)
    if not p then return false end
    if data.on and hides(p.account, me.id, 'block') then return false end
    if data.on then
        if (MySQL.update.await('INSERT IGNORE INTO telefon_li_likes (account, post) VALUES (?, ?)', { me.id, p.id }) or 0) > 0 then notify(ownerOf(p), 'fav', me, p.id) end
    else
        MySQL.update.await('DELETE FROM telefon_li_likes WHERE account = ? AND post = ?', { me.id, p.id })
    end
    return true
end)

lib.callback.register('shift_telefon:liRepost', function(src, data)
    local me = type(data) == 'table' and useAccount(src, data.account)
    local p = me and post(data.post)
    if not p or p.repost_of then return false end
    if data.on and hides(p.account, me.id, 'block') then return false end
    local existing = MySQL.scalar.await('SELECT id FROM telefon_li_posts WHERE account = ? AND repost_of = ?', { me.id, p.id })
    if data.on and not existing then
        MySQL.insert.await('INSERT INTO telefon_li_posts (account, repost_of) VALUES (?, ?)', { me.id, p.id })
        notify(ownerOf(p), 'rt', me, p.id)
    elseif not data.on and existing then
        MySQL.update.await('DELETE FROM telefon_li_posts WHERE id = ?', { existing })
    end
    return true
end)

lib.callback.register('shift_telefon:liBookmark', function(src, data)
    local me = type(data) == 'table' and useAccount(src, data.account)
    local p = me and post(data.post)
    if not p then return false end
    if data.on then MySQL.update.await('INSERT IGNORE INTO telefon_li_bookmarks (account, post) VALUES (?, ?)', { me.id, p.id })
    else MySQL.update.await('DELETE FROM telefon_li_bookmarks WHERE account = ? AND post = ?', { me.id, p.id }) end
    return true
end)

lib.callback.register('shift_telefon:liDelete', function(src, data)
    local me = type(data) == 'table' and useAccount(src, data.account)
    local p = me and post(data.post)
    if not p or p.account ~= me.id then return false end
    MySQL.update.await('DELETE FROM telefon_li_posts WHERE id = ? OR repost_of = ?', { p.id, p.id })
    MySQL.update.await('DELETE FROM telefon_li_likes WHERE post = ?', { p.id })
    MySQL.update.await('DELETE FROM telefon_li_bookmarks WHERE post = ?', { p.id })
    return true
end)

lib.callback.register('shift_telefon:liFollow', function(src, data)
    local me = type(data) == 'table' and useAccount(src, data.account)
    local a = me and accountByHandle(data.handle)
    if not a or a.id == me.id then return false end
    -- Blokkert (av dem eller av deg): ingen folging.
    if data.on and (hides(a.id, me.id, 'block') or hides(me.id, a.id, 'block')) then return false end
    if data.on then
        if (MySQL.update.await('INSERT IGNORE INTO telefon_li_follows (follower, followee) VALUES (?, ?)', { me.id, a.id }) or 0) > 0 then notify(a, 'follow', me) end
    else
        MySQL.update.await('DELETE FROM telefon_li_follows WHERE follower = ? AND followee = ?', { me.id, a.id })
    end
    return true
end)

--- Demp eller blokker (kind = 'mute' | 'block'), on = false opphever.
lib.callback.register('shift_telefon:liHide', function(src, data)
    local me = type(data) == 'table' and useAccount(src, data.account)
    local a = me and accountByHandle(data.handle)
    if not a or a.id == me.id or (data.kind ~= 'mute' and data.kind ~= 'block') then return false end
    if data.on then
        MySQL.update.await('INSERT INTO telefon_li_hidden (account, target, kind) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE kind = VALUES(kind)', { me.id, a.id, data.kind })
        if data.kind == 'block' then MySQL.update.await('DELETE FROM telefon_li_follows WHERE (follower = ? AND followee = ?) OR (follower = ? AND followee = ?)', { me.id, a.id, a.id, me.id }) end
    else
        MySQL.update.await('DELETE FROM telefon_li_hidden WHERE account = ? AND target = ?', { me.id, a.id })
    end
    return true
end)

--- data = { account, name, handle, bio, photo }
lib.callback.register('shift_telefon:liSaveProfile', function(src, data)
    local me = type(data) == 'table' and useAccount(src, data.account)
    if not me then return false end
    -- Bedriftskontoen kan alle ansatte poste fra, men bare sjefen kan endre navn, @ og bilde.
    if me.job then
        local p = exports.qbx_core:GetPlayer(src)
        local job = p and p.PlayerData.job
        if not (job and job.name == me.job and job.isboss) then return { error = 'ikke_sjef' } end
    end
    local name, h = text(data.name, 30), handleOf(data.handle)
    if name == '' or not h:match('^[a-z0-9_.]+$') or #h < 3 then return { error = 'ugyldig' } end
    if h ~= me.handle and MySQL.scalar.await('SELECT 1 FROM telefon_li_accounts WHERE handle = ?', { h }) then return { error = 'opptatt' } end
    local photo = (data.photo == false or data.photo == nil) and nil or (Telefon.IsPhotoUrl(data.photo) and data.photo or me.photo)
    MySQL.update.await('UPDATE telefon_li_accounts SET name = ?, handle = ?, bio = ?, photo = ? WHERE id = ?', { name, h, text(data.bio, 160), photo, me.id })
    return view(MySQL.single.await('SELECT * FROM telefon_li_accounts WHERE id = ?', { me.id }))
end)

AddEventHandler('playerDropped', function()
    posted[source] = nil
end)
