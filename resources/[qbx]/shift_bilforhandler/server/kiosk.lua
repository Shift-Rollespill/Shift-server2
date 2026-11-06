-- Katalogskjermene. Spilleren sikter på skjermen i spillet (/forskjerm plasser), og
-- punktet + retningen lagres. Katalogen (bare visning) er lik for alle.
local kiosks = {}

AddEventHandler('shift_bilforhandler:dbReady', function()
    -- Faste stativer fra config (kioskSpots): coords er nullpunktet til propen i
    -- MLO-en. Klienten finner skjermen og retningen selv (auto = true).
    for dealer, cfg in pairs(Config.Dealerships) do
        for i, spot in ipairs(cfg.kioskSpots or {}) do
            kiosks[#kiosks + 1] = { id = ('cfg_%s_%d'):format(dealer, i), dealer = dealer, model = cfg.kiosks and cfg.kiosks[1] or '', coords = spot, auto = true }
        end
    end
    for _, row in ipairs(MySQL.query.await('SELECT * FROM shift_bilforhandler_kiosks') or {}) do
        kiosks[#kiosks + 1] = { id = row.id, dealer = row.dealer, model = row.model, coords = vec3(row.x, row.y, row.z), normal = vec3(row.nx, row.ny, row.nz) }
    end
    TriggerClientEvent('shift_bilforhandler:kiosks', -1, kiosks)
end)

lib.callback.register('shift_bilforhandler:getKiosks', function()
    DB.await()
    return kiosks
end)

-- Katalogen er offentlig: alle kan bla (bare lesing).
local catalogueCache = {}
lib.callback.register('shift_bilforhandler:kioskCatalogue', function(_, dealer)
    local cfg = Config.Dealerships[dealer]
    if not cfg then return nil end
    local cached = catalogueCache[dealer]
    if cached and os.time() - cached.at < 20 then return cached.data end
    local list = {}
    for _, v in ipairs(Utils.Catalogue(dealer)) do
        list[#list + 1] = { model = v.model, name = v.name, brand = v.brand, category = v.category, price = v.price, class = v.class, seats = v.seats, stock = Stock.count(dealer, v.model), image = VehicleImage(v.model) }
    end
    local data = { brand = cfg.brand, label = cfg.label, categories = Utils.Categories(dealer), vehicles = list }
    catalogueCache[dealer] = { at = os.time(), data = data }
    return data
end)

lib.callback.register('shift_bilforhandler:placeKiosk', function(src, dealer, model, coords, normal)
    if not Access.isAdmin(src) then return { ok = false, error = 'Kun for admin.' } end
    if not Config.Dealerships[dealer] or type(coords) ~= 'vector3' or type(normal) ~= 'vector3' then return { ok = false, error = 'Ugyldig.' } end
    local player = exports.qbx_core:GetPlayer(src)
    local id = MySQL.insert.await('INSERT INTO shift_bilforhandler_kiosks (dealer, model, x, y, z, nx, ny, nz, created_by) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
        { dealer, tostring(model or ''), coords.x, coords.y, coords.z, normal.x, normal.y, normal.z, player and player.PlayerData.citizenid })
    kiosks[#kiosks + 1] = { id = id, dealer = dealer, model = tostring(model or ''), coords = coords, normal = normal }
    TriggerClientEvent('shift_bilforhandler:kiosks', -1, kiosks)
    return { ok = true, id = id }
end)

lib.callback.register('shift_bilforhandler:removeKiosk', function(src, id)
    if not Access.isAdmin(src) then return { ok = false } end
    for i, k in ipairs(kiosks) do
        if k.id == id then
            if k.auto then return { ok = false } end -- faste stativer styres i config (kioskSpots)
            table.remove(kiosks, i)
            MySQL.query('DELETE FROM shift_bilforhandler_kiosks WHERE id = ?', { id })
            TriggerClientEvent('shift_bilforhandler:kiosks', -1, kiosks)
            return { ok = true }
        end
    end
    return { ok = false }
end)
