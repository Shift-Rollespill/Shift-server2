-- Utstillingsbilene: dreieskivene i PDM, faste plasser på Route 68 og ekstra plasser
-- lagt til med /forshowroom plasser (slot = 100 + id). Bilene settes ut lokalt hos
-- hver spiller; serveren husker plassene og modell/farge per plass. Alle biler i
-- forhandlerens sortiment kan stilles ut (de er bare pynt).
Showroom = {}
local chosen = {}   -- [dealer][slot] = { model, color }
local spots = {}    -- [dealer] = { { slot, coords, rotate, extra, id } }

local function rebuild(dealer)
    local cfg = Config.Dealerships[dealer]
    local list = {}
    for i, s in ipairs(cfg.showroom or {}) do
        list[#list + 1] = { slot = i, coords = s.coords, rotate = s.rotate, default = s.model, color = s.color or 0 }
    end
    for _, s in ipairs(spots[dealer] and spots[dealer].extra or {}) do list[#list + 1] = s end
    spots[dealer] = spots[dealer] or {}
    spots[dealer].list = list
end

--- Alt klientene trenger: [dealer] = { { slot, coords, rotate, model, color } }
local function payload()
    local out = {}
    for dealer in pairs(Config.Dealerships) do
        local list = {}
        for _, s in ipairs(spots[dealer] and spots[dealer].list or {}) do
            local c = chosen[dealer] and chosen[dealer][s.slot]
            local model = c and c.model or s.default
            if model then list[#list + 1] = { slot = s.slot, coords = s.coords, rotate = s.rotate, model = model, color = c and c.color or s.color or 0 } end
        end
        out[dealer] = list
    end
    return out
end

local function sync(target) TriggerClientEvent('shift_bilforhandler:showroom', target or -1, payload()) end

AddEventHandler('shift_bilforhandler:dbReady', function()
    for dealer in pairs(Config.Dealerships) do chosen[dealer] = {} spots[dealer] = { extra = {} } end
    for _, row in ipairs(MySQL.query.await('SELECT * FROM shift_bilforhandler_spots') or {}) do
        if spots[row.dealer] then
            local extra = spots[row.dealer].extra
            extra[#extra + 1] = { slot = 100 + row.id, id = row.id, coords = vec4(row.x, row.y, row.z, row.h), rotate = row.rotate, color = 0, extra = true }
        end
    end
    for dealer in pairs(Config.Dealerships) do rebuild(dealer) end
    for _, row in ipairs(MySQL.query.await('SELECT dealer, slot, model, color FROM shift_bilforhandler_showroom') or {}) do
        if chosen[row.dealer] then chosen[row.dealer][row.slot] = { model = row.model, color = row.color } end
    end
    sync()
end)

function Showroom.view(dealer)
    local out = {}
    for _, s in ipairs(payload()[dealer] or {}) do
        out[#out + 1] = { slot = s.slot, model = s.model, name = Utils.VehicleName(s.model), color = s.color, image = VehicleImage(s.model), rotates = s.rotate ~= nil, extra = s.slot > 100 }
    end
    -- Plasser uten bil ennå (nye ekstra plasser).
    for _, s in ipairs(spots[dealer] and spots[dealer].list or {}) do
        local has = false
        for _, o in ipairs(out) do if o.slot == s.slot then has = true break end end
        if not has then out[#out + 1] = { slot = s.slot, model = nil, name = 'Tom plass', color = 0, rotates = s.rotate ~= nil, extra = true } end
    end
    table.sort(out, function(a, b) return a.slot < b.slot end)
    return out
end

lib.callback.register('shift_bilforhandler:getShowroom', function()
    DB.await()
    return payload()
end)

local function slotExists(dealer, slot)
    for _, s in ipairs(spots[dealer] and spots[dealer].list or {}) do if s.slot == slot then return true end end
    return false
end

lib.callback.register('shift_bilforhandler:setShowroom', function(src, slot, model, color)
    local player, dealer = Access.atApp(src)
    if not player then return { ok = false, error = 'Du har ikke tilgang.' } end
    slot = tonumber(slot)
    if not slot or not slotExists(dealer, slot) then return { ok = false, error = 'Ugyldig plass.' } end
    if not Utils.Sells(dealer, model) then return { ok = false, error = 'Bilen er ikke i sortimentet.' } end
    color = math.max(0, math.min(160, math.floor(tonumber(color) or 0)))
    chosen[dealer][slot] = { model = model, color = color }
    MySQL.insert('INSERT INTO shift_bilforhandler_showroom (dealer, slot, model, color) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE model = VALUES(model), color = VALUES(color)', { dealer, slot, model, color })
    sync()
    return { ok = true, showroom = Showroom.view(dealer) }
end)

-- /forshowroom plasser
lib.callback.register('shift_bilforhandler:addSpot', function(src, dealer, coords, rotate)
    if not Access.isAdmin(src) then return { ok = false, error = 'Bare admin.' } end
    if not Config.Dealerships[dealer] or type(coords) ~= 'vector4' then return { ok = false, error = 'Ugyldig.' } end
    local player = exports.qbx_core:GetPlayer(src)
    local speed = rotate and -0.4 or nil
    local id = MySQL.insert.await('INSERT INTO shift_bilforhandler_spots (dealer, x, y, z, h, rotate, created_by) VALUES (?, ?, ?, ?, ?, ?, ?)',
        { dealer, coords.x, coords.y, coords.z, coords.w, speed, player and player.PlayerData.citizenid })
    local extra = spots[dealer].extra
    extra[#extra + 1] = { slot = 100 + id, id = id, coords = coords, rotate = speed, color = 0, extra = true }
    -- Ny plass får den billigste bilen i sortimentet til noen bytter.
    local first = Utils.Catalogue(dealer)[1]
    if first then
        chosen[dealer][100 + id] = { model = first.model, color = 0 }
        MySQL.insert('INSERT INTO shift_bilforhandler_showroom (dealer, slot, model, color) VALUES (?, ?, ?, 0) ON DUPLICATE KEY UPDATE model = VALUES(model)', { dealer, 100 + id, first.model })
    end
    rebuild(dealer)
    sync()
    return { ok = true, slot = 100 + id }
end)

-- /forshowroom slett (bare ekstra plasser, nærmeste innen 4 m)
lib.callback.register('shift_bilforhandler:removeSpot', function(src, coords)
    if not Access.isAdmin(src) then return { ok = false, error = 'Bare admin.' } end
    if type(coords) ~= 'vector3' then return { ok = false, error = 'Ugyldig.' } end
    local best, bestDealer, bestIndex, bestD = nil, nil, nil, 4.0
    for dealer, d in pairs(spots) do
        for i, s in ipairs(d.extra or {}) do
            local dist = #(coords - s.coords.xyz)
            if dist < bestD then best, bestDealer, bestIndex, bestD = s, dealer, i, dist end
        end
    end
    if not best then return { ok = false, error = 'Ingen ekstra utstillingsplass innen 4 m (de faste i configen kan ikke slettes her).' } end
    table.remove(spots[bestDealer].extra, bestIndex)
    chosen[bestDealer][best.slot] = nil
    MySQL.query('DELETE FROM shift_bilforhandler_spots WHERE id = ?', { best.id })
    MySQL.query('DELETE FROM shift_bilforhandler_showroom WHERE dealer = ? AND slot = ?', { bestDealer, best.slot })
    rebuild(bestDealer)
    sync()
    return { ok = true }
end)
