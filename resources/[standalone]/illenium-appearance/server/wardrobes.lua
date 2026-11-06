-- Job outfits (DESIGN.md «Jobbantrekk»). Stored in the character's qbx metadata,
-- no schema change:
--   jobOutfits[job][model] = { components, props }   the player's own job outfit
--   civilianClothes = { model, job, components, props } clothes worn before the job
--                                                       outfit; present = wearing job clothes
if GetResourceState("qbx_core") == "missing" then return end

local function player(source)
    return exports.qbx_core:GetPlayer(source)
end

-- Only clothing slots: face (0) and hair (2) always stay the player's own.
local function clothes(items, idKey)
    if type(items) ~= "table" or #items > 16 then return nil end
    local out = {}
    for _, item in ipairs(items) do
        if type(item) ~= "table" then return nil end
        local id, drawable, texture = item[idKey], item.drawable, item.texture
        for _, value in ipairs({ id, drawable, texture }) do
            if type(value) ~= "number" or value ~= value or value % 1 ~= 0 or value < -1 or value > 100000 then return nil end
        end
        if not (idKey == "component_id" and (id == 0 or id == 2)) then
            out[#out + 1] = { [idKey] = id, drawable = drawable, texture = texture }
        end
    end
    return out
end

local function outfit(model, components, props)
    if type(model) ~= "string" or #model > 100 then return nil end
    components, props = clothes(components, "component_id"), clothes(props, "prop_id")
    if not components or not props then return nil end
    return { model = model, components = components, props = props }
end

-- A job wardrobe is only usable for the player's own job while on duty.
local function onDutyFor(p, job)
    local current = p and p.PlayerData.job
    return current and current.name == job and current.onduty == true
end

local function jobAllowed(job)
    for _, wardrobe in ipairs(GetWardrobes()) do -- server/wardrobe_setup.lua (wardrobes.json)
        if wardrobe.type == "job" and wardrobe.job == job then return true end
    end
    return false
end

lib.callback.register("illenium-appearance:server:getJobOutfit", function(source, job, model)
    local p = player(source)
    if not p or type(job) ~= "string" or type(model) ~= "string" then return nil end
    local saved = (p.PlayerData.metadata.jobOutfits or {})[job]
    return saved and saved[model] or nil
end)

-- «Lagre» in the job editor: store the job outfit; remember civilian clothes when
-- the player came in wearing them. Never touches playerskins or player_outfits.
lib.callback.register("illenium-appearance:server:saveJobOutfit", function(source, job, data, civilian)
    local p = player(source)
    if not p or type(job) ~= "string" or not jobAllowed(job) then return { ok = false, error = "job" } end
    if not onDutyFor(p, job) then return { ok = false, error = "duty" } end
    local saved = type(data) == "table" and outfit(data.model, data.components, data.props)
    if not saved then return { ok = false, error = "appearance" } end
    local all = p.PlayerData.metadata.jobOutfits or {}
    all[job] = all[job] or {}
    all[job][saved.model] = { components = saved.components, props = saved.props }
    exports.qbx_core:SetMetadata(source, "jobOutfits", all)
    if civilian and not p.PlayerData.metadata.civilianClothes then
        local civ = type(civilian) == "table" and outfit(civilian.model, civilian.components, civilian.props)
        if civ then
            civ.job = job
            exports.qbx_core:SetMetadata(source, "civilianClothes", civ)
        end
    end
    return { ok = true }
end)

-- «Bytt til jobbklær»: remember civilian clothes, hand back the saved job outfit.
lib.callback.register("illenium-appearance:server:putOnJobClothes", function(source, job, civilian)
    local p = player(source)
    if not p or type(job) ~= "string" or not jobAllowed(job) then return { ok = false, error = "job" } end
    if not onDutyFor(p, job) then return { ok = false, error = "duty" } end
    if p.PlayerData.metadata.civilianClothes then return { ok = false, error = "wearing" } end
    local civ = type(civilian) == "table" and outfit(civilian.model, civilian.components, civilian.props)
    if not civ then return { ok = false, error = "appearance" } end
    local saved = ((p.PlayerData.metadata.jobOutfits or {})[job] or {})[civ.model]
    if not saved then return { ok = false, error = "noOutfit" } end
    civ.job = job
    exports.qbx_core:SetMetadata(source, "civilianClothes", civ)
    return { ok = true, outfit = saved }
end)

-- Shift: E «JOBBUNIFORMER». Checks that the player may wear this uniform (job, duty,
-- grade) and hands it back; the client saves it as the normal clothes. Any old memory
-- of "civilian clothes" from the earlier system is cleared, so nothing gets swapped back.
lib.callback.register("illenium-appearance:server:putOnUniform", function(source, job, id, model)
    local p = player(source)
    if not p or type(job) ~= "string" or not jobAllowed(job) then return { ok = false, error = "job" } end
    if not onDutyFor(p, job) then return { ok = false, error = "duty" } end
    if type(model) ~= "string" then return { ok = false, error = "appearance" } end
    local grade = p.PlayerData.job.grade and p.PlayerData.job.grade.level or 0
    local uniform = Uniforms.find(job, model, grade, id)
    if not uniform then return { ok = false, error = "noUniform" } end
    if p.PlayerData.metadata.civilianClothes then exports.qbx_core:SetMetadata(source, "civilianClothes", nil) end
    return { ok = true, outfit = { components = uniform.components, props = uniform.props } }
end)

-- «Bytt til sivile klær»: hand back exactly what was worn before and forget it.
lib.callback.register("illenium-appearance:server:takeCivilianClothes", function(source)
    local p = player(source)
    local civ = p and p.PlayerData.metadata.civilianClothes
    if not civ then return { ok = false, error = "notWearing" } end
    exports.qbx_core:SetMetadata(source, "civilianClothes", nil)
    return { ok = true, clothes = civ }
end)

-- After /reloadskin the player wears the saved (civilian) clothes again.
RegisterNetEvent("illenium-appearance:server:clearCivilianClothes", function()
    local p = player(source)
    if p and p.PlayerData.metadata.civilianClothes then exports.qbx_core:SetMetadata(source, "civilianClothes", nil) end
end)

-- Shift: klærne man har på (også uniform) er de lagrede klærne, så ingenting byttes
-- tilbake ved innlogging. Et gammelt «sivile klær»-minne fra før slettes.
local function wornJobClothes(p)
    -- Shift: clothes are no longer swapped back at login; clear any old memory.
    if p and p.PlayerData.metadata.civilianClothes then
        exports.qbx_core:SetMetadata(p.PlayerData.source, "civilianClothes", nil)
    end
    return nil
end

AddEventHandler("QBCore:Server:PlayerLoaded", function(p)
    wornJobClothes(p)
end)

lib.callback.register("illenium-appearance:server:getWornJobClothes", function(source)
    return wornJobClothes(player(source))
end)

function ProtectCivilianClothes(source, appearance)
    -- Shift: whatever is worn is what gets saved (uniform included).
    return appearance
end
