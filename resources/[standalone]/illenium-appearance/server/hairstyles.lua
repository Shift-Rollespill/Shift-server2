-- Shift: saved hairstyles at the barber (G «FRISYRER»). Stored in the character's qbx
-- metadata, no schema change:
--   savedHairstyles = { nextId = n, list = { { id, name, model, hair, beard } } }
-- hair = { style, color, highlight, texture }, beard = head overlay 1 (or nil).
if GetResourceState("qbx_core") == "missing" then return end

local function player(source)
    return exports.qbx_core:GetPlayer(source)
end

local function maxSlots()
    return Config.MaxHairstyles or Config.MaxOutfits or 8
end

local function store(p)
    local saved = p.PlayerData.metadata.savedHairstyles
    if type(saved) ~= "table" or type(saved.list) ~= "table" then saved = { nextId = 1, list = {} } end
    saved.nextId = tonumber(saved.nextId) or (#saved.list + 1)
    return saved
end

local function write(source, saved)
    exports.qbx_core:SetMetadata(source, "savedHairstyles", saved)
end

local function int(v)
    return type(v) == "number" and v == v and v % 1 == 0 and v >= -1 and v <= 100000
end

local function cleanHair(hair)
    if type(hair) ~= "table" then return nil end
    local out = {}
    for _, key in ipairs({ "style", "color", "highlight", "texture" }) do
        if not int(hair[key]) then return nil end
        out[key] = hair[key]
    end
    return out
end

local function cleanBeard(beard)
    if type(beard) ~= "table" or not int(beard.style) then return nil end
    local opacity = tonumber(beard.opacity) or 1.0
    if opacity ~= opacity then opacity = 1.0 end
    return {
        style = beard.style,
        opacity = math.max(0.0, math.min(1.0, opacity)),
        color = int(beard.color) and beard.color or 0,
        secondColor = int(beard.secondColor) and beard.secondColor or 0,
    }
end

local function cleanName(name)
    if type(name) ~= "string" then return nil end
    name = name:match("^%s*(.-)%s*$")
    if #name < 1 or #name > 50 then return nil end
    return name
end

local function find(saved, id)
    for i, item in ipairs(saved.list) do
        if item.id == id then return i, item end
    end
end

local function nameTaken(saved, model, name, exceptId)
    for _, item in ipairs(saved.list) do
        if item.model == model and item.id ~= exceptId and item.name:lower() == name:lower() then return true end
    end
    return false
end

lib.callback.register("illenium-appearance:server:getHairstyles", function(source)
    local p = player(source)
    return p and store(p).list or {}
end)

lib.callback.register("illenium-appearance:server:saveHairstyle", function(source, name, model, hair, beard)
    local p = player(source)
    if not p then return { ok = false, error = "player" } end
    name = cleanName(name)
    if not name then return { ok = false, error = "name" } end
    if type(model) ~= "string" or #model > 100 then return { ok = false, error = "appearance" } end
    hair = cleanHair(hair)
    if not hair then return { ok = false, error = "appearance" } end
    local saved = store(p)
    local count = 0
    for _, item in ipairs(saved.list) do
        if item.model == model then count = count + 1 end
    end
    if count >= maxSlots() then return { ok = false, error = "full" } end
    if nameTaken(saved, model, name) then return { ok = false, error = "duplicate" } end
    saved.list[#saved.list + 1] = { id = saved.nextId, name = name, model = model, hair = hair, beard = cleanBeard(beard) }
    saved.nextId = saved.nextId + 1
    write(source, saved)
    return { ok = true }
end)

lib.callback.register("illenium-appearance:server:renameHairstyle", function(source, id, name)
    local p = player(source)
    if not p then return { ok = false, error = "player" } end
    name = cleanName(name)
    if not name then return { ok = false, error = "name" } end
    local saved = store(p)
    local _, item = find(saved, id)
    if not item then return { ok = false, error = "invalid" } end
    if nameTaken(saved, item.model, name, id) then return { ok = false, error = "duplicate" } end
    item.name = name
    write(source, saved)
    return { ok = true }
end)

lib.callback.register("illenium-appearance:server:deleteHairstyle", function(source, id)
    local p = player(source)
    if not p then return { ok = false, error = "player" } end
    local saved = store(p)
    local index = find(saved, id)
    if not index then return { ok = false, error = "invalid" } end
    table.remove(saved.list, index)
    write(source, saved)
    return { ok = true }
end)
