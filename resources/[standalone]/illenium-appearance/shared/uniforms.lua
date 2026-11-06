-- Shift: ready job uniforms (E «JOBBUNIFORMER» at a job wardrobe). Read from
-- Config.JobUniforms (shared/jobuniforms.lua: groups by grade, short {drawable, texture}),
-- or for jobs not there, from Config.Outfits[job][gender] as before.
Uniforms = {}

local componentIds = { mask = 1, arms = 3, pants = 4, bag = 5, shoes = 6, accessory = 7, ["t-shirt"] = 8, vest = 9, decals = 10, torso2 = 11 }
local propIds = { hat = 0, glass = 1, ear = 2, watch = 6, bracelet = 7 }

function Uniforms.gender(model)
    return model == "mp_f_freemode_01" and "Female" or "Male"
end

-- {drawable, texture} (jobuniforms.lua) or {item = n, texture = n} (Config.Outfits).
local function part(value)
    if type(value) ~= "table" then return nil end
    local drawable = value.item or value[1]
    local texture = value.texture or value[2] or 0
    if type(drawable) ~= "number" or type(texture) ~= "number" then return nil end
    return drawable, texture
end

local function convert(clothes)
    local components, props = {}, {}
    for key, value in pairs(type(clothes) == "table" and clothes or {}) do
        local drawable, texture = part(value)
        if drawable then
            if componentIds[key] then
                components[#components + 1] = { component_id = componentIds[key], drawable = drawable, texture = math.max(texture, 0) }
            elseif propIds[key] then
                props[#props + 1] = { prop_id = propIds[key], drawable = drawable, texture = drawable < 0 and -1 or math.max(texture, 0) }
            end
        end
    end
    table.sort(components, function(a, b) return a.component_id < b.component_id end)
    table.sort(props, function(a, b) return a.prop_id < b.prop_id end)
    return components, props
end

-- Name of a grade in qbx_core, used when a group has no label.
local jobsCache, jobsCachedAt = nil, 0
local function gradeName(job, grade)
    if GetResourceState("qbx_core") ~= "started" then return nil end
    -- GetJobs copies every job across resources: fetch it at most once a minute.
    if not jobsCache or GetGameTimer() - jobsCachedAt > 60000 then
        local ok, jobs = pcall(function() return exports.qbx_core:GetJobs() end)
        jobsCache, jobsCachedAt = ok and type(jobs) == "table" and jobs or {}, GetGameTimer()
    end
    local info = jobsCache[job]
    local g = info and info.grades and (info.grades[grade] or info.grades[tostring(grade)])
    return g and (g.name or g.label) or nil
end

local function fromJobUniforms(groups, model, grade)
    local out, gender = {}, Uniforms.gender(model) == "Female" and "female" or "male"
    for gi, group in ipairs(groups) do
        local min, max = tonumber(group.minGrade) or 0, tonumber(group.maxGrade)
        if grade >= min and (not max or grade <= max) then
            local label = group.label
            if not label then
                local name = gradeName(group.job, min)
                label = name and (min > 0 and (name .. " og oppover") or name) or (min > 0 and ("Grad " .. min .. " og oppover") or "Alle grader")
            end
            for ui, uniform in ipairs(type(group.uniforms) == "table" and group.uniforms or {}) do
                local clothes = type(uniform) == "table" and uniform[gender]
                if type(clothes) == "table" then
                    local components, props = convert(clothes)
                    out[#out + 1] = { id = gi * 1000 + ui, group = label, name = tostring(uniform.name or ("Uniform " .. ui)), components = components, props = props }
                end
            end
        end
    end
    return out
end

local function gradeAllowed(uniform, grade)
    if type(uniform.grades) ~= "table" then return true end
    for _, g in ipairs(uniform.grades) do
        if g == grade then return true end
    end
    return false
end

local function fromOutfits(job, model, grade)
    local byGender = type(Config.Outfits) == "table" and Config.Outfits[job]
    local list = byGender and byGender[Uniforms.gender(model)] or {}
    local out = {}
    for i, uniform in ipairs(list) do
        if type(uniform) == "table" and gradeAllowed(uniform, grade) then
            local components, props = convert(uniform.outfitData)
            out[#out + 1] = { id = i, name = tostring(uniform.name or ("Uniform " .. i)), components = components, props = props }
        end
    end
    return out
end

-- Uniforms this job and grade may wear on this model:
-- { { id, group, name, components, props } }, in the order of the config.
function Uniforms.list(job, model, grade)
    grade = tonumber(grade) or 0
    local groups = type(Config.JobUniforms) == "table" and Config.JobUniforms[job]
    if type(groups) == "table" then
        for _, group in ipairs(groups) do group.job = job end
        return fromJobUniforms(groups, model, grade)
    end
    return fromOutfits(job, model, grade)
end

function Uniforms.find(job, model, grade, id)
    for _, uniform in ipairs(Uniforms.list(job, model, grade)) do
        if uniform.id == id then return uniform end
    end
end
