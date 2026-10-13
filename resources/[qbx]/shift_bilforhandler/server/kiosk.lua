-- Katalogskjermene (se Config.KioskProps): /forskjerm erstatt skjuler en prop (FruitOS
-- sin /fjernprop-liste) og setter forhandlerens katalogskjerm inn på samme sted.
-- Katalogen er bare til visning og lik for alle.
local kiosks = {}

local function row2kiosk(row)
    local k = { id = row.id, dealer = row.dealer, model = row.model, kind = row.kind,
        coords = vec3(row.x, row.y, row.z), normal = vec3(row.nx, row.ny, row.nz), heading = row.heading or 0.0, hideId = row.hide_id }
    if row.base_x then k.base = vec3(row.base_x, row.base_y, row.base_z) end
    return k
end

local function sync(target) TriggerClientEvent('shift_bilforhandler:kiosks', target or -1, kiosks) end

AddEventHandler('shift_bilforhandler:dbReady', function()
    -- Gammelt oppsett: skjermer som byttet tekstur på MLO-props (alle kopier i hele
    -- bygget fikk katalogen) fjernes, og props som er byttet ut flyttes til den nye.
    local removed = MySQL.update.await("DELETE FROM shift_bilforhandler_kiosks WHERE kind IS NULL OR kind <> 'erstatt'") or 0
    if removed > 0 then print(('[shift_bilforhandler] %d gamle teksturskjermer er fjernet (bruk /forskjerm erstatt).'):format(removed)) end
    for old, new in pairs(Config.KioskRename or {}) do
        MySQL.update.await('UPDATE shift_bilforhandler_kiosks SET model = ? WHERE model = ?', { new, old })
    end
    kiosks = {}
    for _, row in ipairs(MySQL.query.await('SELECT * FROM shift_bilforhandler_kiosks') or {}) do
        if Config.KioskProps[row.model] and row.base_x then kiosks[#kiosks + 1] = row2kiosk(row) end
    end
    sync()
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

local function isVec3(v) return type(v) == 'vector3' end

local function insert(src, k)
    local player = exports.qbx_core:GetPlayer(src)
    k.id = MySQL.insert.await([[
        INSERT INTO shift_bilforhandler_kiosks (dealer, model, kind, x, y, z, nx, ny, nz, heading, base_x, base_y, base_z, hide_id, created_by)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ]], { k.dealer, k.model, k.kind, k.coords.x, k.coords.y, k.coords.z, k.normal.x, k.normal.y, k.normal.z, k.heading or 0.0,
        k.base and k.base.x, k.base and k.base.y, k.base and k.base.z, k.hideId, player and player.PlayerData.citizenid })
    kiosks[#kiosks + 1] = k
    sync()
    return k.id
end

-- data = { base, heading, screen, normal, hide = { model, x, y, z } }
lib.callback.register('shift_bilforhandler:replaceKiosk', function(src, dealer, model, data)
    if not Access.isAdmin(src) then return { ok = false, error = 'Bare admin.' } end
    local prop = Config.KioskProps[model]
    if not Config.Dealerships[dealer] or not prop or type(data) ~= 'table'
        or not isVec3(data.base) or not isVec3(data.screen) or not isVec3(data.normal) then
        return { ok = false, error = 'Ugyldig.' }
    end
    local ped = GetPlayerPed(src)
    if ped == 0 or #(GetEntityCoords(ped) - data.base) > 25.0 then return { ok = false, error = 'Du står for langt unna.' } end
    local hideId
    if type(data.hide) == 'table' then
        if GetResourceState('shift_fruitos') ~= 'started' then return { ok = false, error = 'shift_fruitos kjører ikke (trengs for å skjule propen).' } end
        hideId = exports.shift_fruitos:HideProp(src, { model = data.hide.model, x = data.hide.x, y = data.hide.y, z = data.hide.z, radius = 0.3 })
        if not hideId then return { ok = false, error = 'Kunne ikke skjule propen.' } end
    end
    local id = insert(src, { dealer = dealer, model = model, kind = 'erstatt', coords = data.screen, normal = data.normal,
        heading = tonumber(data.heading) or 0.0, base = data.base, hideId = hideId })
    return { ok = true, id = id }
end)

lib.callback.register('shift_bilforhandler:removeKiosk', function(src, id)
    if not Access.isAdmin(src) then return { ok = false, error = 'Bare admin.' } end
    for i, k in ipairs(kiosks) do
        if k.id == id then
            table.remove(kiosks, i)
            MySQL.query('DELETE FROM shift_bilforhandler_kiosks WHERE id = ?', { id })
            -- Den skjulte propen kommer tilbake.
            if k.hideId and GetResourceState('shift_fruitos') == 'started' then exports.shift_fruitos:UnhideProp(k.hideId) end
            sync()
            return { ok = true }
        end
    end
    return { ok = false, error = 'Fant ikke skjermen.' }
end)

lib.callback.register('shift_bilforhandler:isAdmin', function(src) return Access.isAdmin(src) end)
