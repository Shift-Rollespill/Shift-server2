-- Garderobeoppsett i spillet (/klesoppsett). Garderobene lagres i wardrobes.json i
-- ressursmappen og sendes til alle spillere. Første gang fila mangler lages den fra
-- Config.Wardrobes, så de gamle punktene kan redigeres i spillet de også.
--
-- En garderobe:
--   { id, label, type = "job"|"regular", job, mode = "zone"|"target",
--     coords = {x,y,z}, size = {x,y,z}, heading,   -- mode "zone": boks for E og G
--     radius }                                     -- mode "target": ox_target-kule
local RESOURCE = GetCurrentResourceName()
local FILE = "wardrobes.json"

local wardrobes = {}

local function vec(t)
    return { x = t.x + 0.0, y = t.y + 0.0, z = t.z + 0.0 }
end

local function seedFromConfig()
    local list = {}
    for i, w in ipairs(Config.Wardrobes or {}) do
        local size = (Config.WardrobeRadius or 1.5) * 2
        list[#list + 1] = {
            id = i,
            label = w.label or (w.type == "job" and ("Garderobe " .. w.job) or "Garderobe"),
            type = w.type == "job" and "job" or "regular",
            job = w.type == "job" and w.job or nil,
            mode = "zone",
            coords = vec(w.coords),
            size = { x = size, y = size, z = size },
            heading = 0.0,
        }
    end
    return list
end

local function save()
    return SaveResourceFile(RESOURCE, FILE, json.encode(wardrobes, { indent = true }), -1)
end

local function load()
    local raw = LoadResourceFile(RESOURCE, FILE)
    local ok, data = pcall(json.decode, raw or "")
    if raw and ok and type(data) == "table" then
        wardrobes = data
    else
        wardrobes = seedFromConfig()
        save()
        print(("^3[illenium-appearance] %s fantes ikke, laget fra Config.Wardrobes (%d garderober)^7"):format(FILE, #wardrobes))
    end
end
load()

function GetWardrobes()
    return wardrobes
end

local function allowed(source)
    return IsPlayerAceAllowed(source, "admin")
end

local function number(value, min, max)
    return type(value) == "number" and value == value and value >= min and value <= max
end

local function point(t, min, max)
    return type(t) == "table" and number(t.x, -min, min) and number(t.y, -min, min) and number(t.z, -max, max)
end

local function sizeOk(t)
    return type(t) == "table" and number(t.x, 0.3, 30) and number(t.y, 0.3, 30) and number(t.z, 0.3, 30)
end

-- Bare kjente felt slippes gjennom; alt annet fra klienten kastes.
local function clean(data)
    if type(data) ~= "table" then return nil, "data" end
    local label = type(data.label) == "string" and data.label:gsub("^%s+", ""):gsub("%s+$", "") or ""
    if label == "" or #label > 50 then return nil, "Navnet må være 1–50 tegn." end
    if data.type ~= "job" and data.type ~= "regular" then return nil, "Ugyldig type." end
    if data.type == "job" then
        local jobs = exports.qbx_core:GetJobs()
        if type(data.job) ~= "string" or not jobs[data.job] then return nil, "Jobben finnes ikke." end
    end
    if data.mode ~= "zone" and data.mode ~= "target" then return nil, "Ugyldig interaksjon." end
    if not point(data.coords, 10000, 3000) then return nil, "Ugyldig plassering." end
    local out = {
        label = label,
        type = data.type,
        job = data.type == "job" and data.job or nil,
        mode = data.mode,
        coords = vec(data.coords),
    }
    if data.mode == "zone" then
        if not sizeOk(data.size) then return nil, "Ugyldig sonestørrelse." end
        if not number(data.heading, -720, 720) then return nil, "Ugyldig retning." end
        out.size = vec(data.size)
        out.heading = (data.heading % 360) + 0.0
    else
        if not number(data.radius, 0.2, 3) then return nil, "Ugyldig target-størrelse." end
        out.radius = data.radius + 0.0
    end
    return out
end

local function indexOf(id)
    for i, w in ipairs(wardrobes) do
        if w.id == id then return i end
    end
end

local function broadcast()
    TriggerClientEvent("illenium-appearance:client:setWardrobes", -1, wardrobes)
end

lib.callback.register("illenium-appearance:server:getWardrobes", function()
    return wardrobes
end)

lib.callback.register("illenium-appearance:server:wardrobeSetupAllowed", function(source)
    return allowed(source)
end)

lib.callback.register("illenium-appearance:server:saveWardrobe", function(source, id, data)
    if not allowed(source) then return { ok = false, error = "Du har ikke tilgang." } end
    local wardrobe, err = clean(data)
    if not wardrobe then return { ok = false, error = err } end
    local index = id and indexOf(id)
    if id and not index then return { ok = false, error = "Garderoben finnes ikke lenger." } end
    if index then
        wardrobe.id = id
        wardrobes[index] = wardrobe
    else
        local nextId = 0
        for _, w in ipairs(wardrobes) do nextId = math.max(nextId, w.id or 0) end
        wardrobe.id = nextId + 1
        wardrobes[#wardrobes + 1] = wardrobe
    end
    if not save() then return { ok = false, error = "Kunne ikke skrive " .. FILE .. "." } end
    broadcast()
    print(("[illenium-appearance] %s lagret garderobe #%d «%s» (%s, %s)"):format(GetPlayerName(source), wardrobe.id, wardrobe.label, wardrobe.job or "vanlig", wardrobe.mode))
    return { ok = true, id = wardrobe.id }
end)

lib.callback.register("illenium-appearance:server:deleteWardrobe", function(source, id)
    if not allowed(source) then return { ok = false, error = "Du har ikke tilgang." } end
    local index = indexOf(id)
    if not index then return { ok = false, error = "Garderoben finnes ikke lenger." } end
    local removed = table.remove(wardrobes, index)
    if not save() then return { ok = false, error = "Kunne ikke skrive " .. FILE .. "." } end
    broadcast()
    print(("[illenium-appearance] %s slettet garderobe #%d «%s»"):format(GetPlayerName(source), removed.id, removed.label))
    return { ok = true }
end)
