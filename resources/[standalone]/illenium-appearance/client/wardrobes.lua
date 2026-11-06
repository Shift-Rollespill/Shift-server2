-- Wardrobes and job outfits (DESIGN.md «Jobbantrekk», «Åpne-hint»).
-- Job wardrobe: E «Tilpass jobbantrekk», G «Bytt til jobbklær / sivile klær».
-- Regular wardrobe: E «Åpne garderobe», G «Antrekk».
local client = client
local swapping = false

local function notify(description, kind)
    lib.notify({ description = description, type = kind or "inform", position = Config.NotifyOptions.position })
end

local function playerData()
    if GetResourceState("qbx_core") ~= "started" then return nil end
    return exports.qbx_core:GetPlayerData()
end

-- Shift: no more "job clothes" state. A uniform is put on like any other clothes and
-- stays on until something else is put on, so nothing is ever locked or swapped back.
function WearingJobClothes()
    return false
end

-- Clothing shop, home wardrobe, ped menu and saved outfits refuse while job clothes are on,
-- so job clothes can never be saved as the character's normal clothes.
function BlockedByJobClothes()
    if not WearingJobClothes() then return false end
    notify("Bytt til sivile klær først.", "error")
    return true
end

-- Only clothing: face and hair stay the player's own.
local function currentClothes()
    local ped = cache.ped
    local components = {}
    for _, item in ipairs(client.getPedComponents(ped)) do
        if item.component_id ~= 0 and item.component_id ~= 2 then components[#components + 1] = item end
    end
    return { model = client.getPedModel(ped), components = components, props = client.getPedProps(ped) }
end

local function wear(clothes)
    if not clothes then return end
    client.setPedComponents(cache.ped, clothes.components)
    client.setPedProps(cache.ped, clothes.props)
end

local function onDutyFor(job)
    local data = playerData()
    return data and data.job and data.job.name == job and data.job.onduty == true
end

-- Hvilken jobb uniformen som er på hører til (nil = egne klær).
local function wornJob()
    local data = playerData()
    local civ = data and data.metadata and data.metadata.civilianClothes
    return civ and civ.job or nil
end

-- Etter innlogging/restart: serveren sier om uniformen var på, og den legges på igjen
-- over de vanlige klærne InitAppearance nettopp satte.
function ReapplyJobClothes()
    -- Shift: nothing to put back: the uniform (if any) is saved as the normal clothes.
end

-- «Tilpass jobbantrekk»: civilian clothes are remembered first, the saved job outfit
-- is put on, and the same menu as the clothing shop opens (Klær og Annet, free).
local function customiseJobOutfit(wardrobe)
    local data = playerData()
    local wearing = WearingJobClothes()
    local before = currentClothes()
    local saved = lib.callback.await("illenium-appearance:server:getJobOutfit", false, wardrobe.job, before.model)
    if not wearing and saved then wear(saved) end
    local config = GetDefaultConfig()
    config.components = true
    config.props = true
    config.freeCustomization = true
    config.jobWardrobe = wardrobe.job
    config.jobLabel = data and data.job and data.job.label or wardrobe.job
    config.civilianClothes = not wearing and before or nil
    local started = client.startPlayerCustomization(function(appearance)
        if appearance then
            notify("Jobbantrekket er lagret.", "success")
        elseif not wearing then
            -- «Avbryt»: nothing changes, the player keeps the clothes worn before.
            wear(before)
        end
        Framework.CachePed()
    end, config)
    if started == false and not wearing then wear(before) end
end

local function swapClothes(wardrobe)
    if swapping then return end
    local wearing = WearingJobClothes()
    local civilian
    if not wearing then
        civilian = currentClothes()
        if not lib.callback.await("illenium-appearance:server:getJobOutfit", false, wardrobe.job, civilian.model) then
            notify("Lag et jobbantrekk først.", "error")
            return
        end
    end
    swapping = true
    HideOpenHint()
    LocalPlayer.state:set("invBusy", true, false)
    local done = lib.progressBar({
        duration = Config.ClothingSwapDuration,
        label = wearing and "SKIFTER TIL SIVILE KLÆR…" or "SKIFTER TIL JOBBKLÆR…",
        useWhileDead = false,
        allowRagdoll = false,
        allowCuffed = false,
        allowFalling = false,
        canCancel = true,
        disable = { move = true, sprint = true, car = true, combat = true },
        anim = { dict = "clothingshirt", clip = "try_shirt_positive_d", flag = 1 },
    })
    LocalPlayer.state:set("invBusy", false, false)
    -- The clothes change only when the bar has finished; a cancel keeps what is worn.
    if done then
        if wearing then
            local result = lib.callback.await("illenium-appearance:server:takeCivilianClothes", false)
            if result and result.ok then wear(result.clothes) end
        else
            local result = lib.callback.await("illenium-appearance:server:putOnJobClothes", false, wardrobe.job, civilian)
            if result and result.ok then
                wear(result.outfit)
            elseif result and result.error == "noOutfit" then
                notify("Lag et jobbantrekk først.", "error")
            elseif result and result.error == "duty" then
                notify("Du må være på vakt.", "error")
            end
        end
        Framework.CachePed()
    end
    swapping = false
end

local function openRegularWardrobe()
    if BlockedByJobClothes() then return end
    local config = GetDefaultConfig()
    config.components = true
    config.props = true
    client.startPlayerCustomization(function(appearance)
        if appearance then TriggerServerEvent("illenium-appearance:server:saveAppearance", appearance) end
        Framework.CachePed()
    end, config)
end

-- Saved outfits (DESIGN.md «Lagrede antrekk»): the same camera session as the editor,
-- with only the outfit row on screen.
function OpenOutfitsMenu()
    if BlockedByJobClothes() then return end
    if client.getConfig() then return end
    local config = GetDefaultConfig()
    config.outfitsMenu = true
    config.maxOutfits = Config.MaxOutfits
    -- The outfit callbacks (preview / list) only work for sessions that may change clothes.
    config.components = true
    config.props = true
    client.startPlayerCustomization(function(appearance)
        if appearance then TriggerServerEvent("illenium-appearance:server:saveAppearance", appearance) end
        Framework.CachePed()
    end, config)
end
exports("openOutfits", function()
    if Config.NewInterface then OpenOutfitsMenu() else OpenMenu(nil, "outfit") end
end)

-- Shift: job wardrobe = E «JOBBUNIFORMER» (ready uniforms) / G «ANTREKK» (own saved outfits;
-- uniforms come from Config.Outfits). The own job outfit editor is no longer used here.

-- G at a job wardrobe: the player's own saved outfits, over whatever is worn now.
local function openOutfitsAtJob()
    OpenOutfitsMenu()
end

-- E at a job wardrobe: the list of ready uniforms for the job and grade. The chosen
-- uniform is saved as the character's clothes, like an outfit (game/nui.lua).
function OpenUniformMenu(wardrobe)
    if client.getConfig() then return end
    if not onDutyFor(wardrobe.job) then notify("Du må være på vakt.", "error") return end
    local data = playerData()
    local grade = data and data.job and data.job.grade and data.job.grade.level or 0
    if #Uniforms.list(wardrobe.job, client.getPedModel(cache.ped), grade) == 0 then
        notify("Det finnes ingen uniformer for jobben og graden din.", "error")
        return
    end
    local config = GetDefaultConfig()
    config.outfitsMenu = "uniform"
    config.uniformJob = wardrobe.job
    config.jobLabel = data and data.job and data.job.label or wardrobe.job
    config.components = true
    config.props = true
    client.startPlayerCustomization(function(appearance)
        if appearance then TriggerServerEvent("illenium-appearance:server:saveAppearance", appearance) end
        Framework.CachePed()
    end, config)
end

local function hintFor(wardrobe)
    if wardrobe.type == "job" then
        if onDutyFor(wardrobe.job) then return "job" end
        return nil -- not on duty: no hint, no keys
    end
    return "wardrobe"
end

-- Garderobene kommer fra serveren (wardrobes.json, /klesoppsett). mode "zone" = boks
-- med E og G; mode "target" = ox_target-kule på punktet.
local wardrobes = {}
local targetZones = {}

local function toVec(t) return vec3(t.x, t.y, t.z) end

-- Er punktet inne i boksen (sentrum, størrelse, rotasjon rundt z)?
function WardrobeZoneContains(wardrobe, point)
    local d = point - wardrobe._coords
    if #d > wardrobe._reach then return false end
    local h = math.rad(-(wardrobe.heading or 0))
    local c, s = math.cos(h), math.sin(h)
    local lx, ly = d.x * c - d.y * s, d.x * s + d.y * c
    local size = wardrobe.size
    return math.abs(lx) <= size.x / 2 and math.abs(ly) <= size.y / 2 and math.abs(d.z) <= size.z / 2
end

local function targetOptions(wardrobe)
    if wardrobe.type == "job" then
        local function canUse() return not swapping and onDutyFor(wardrobe.job) end
        return {
            { name = "wardrobe_job_uniform", label = "Jobbuniformer", icon = "fa-solid fa-shirt", canInteract = canUse,
              onSelect = function() OpenUniformMenu(wardrobe) end },
            { name = "wardrobe_job_outfits", label = "Antrekk", icon = "fa-solid fa-layer-group", canInteract = canUse,
              onSelect = openOutfitsAtJob },
        }
    end
    return {
        { name = "wardrobe_open", label = "Åpne garderobe", icon = "fa-solid fa-shirt", onSelect = openRegularWardrobe },
        { name = "wardrobe_outfits", label = "Antrekk", icon = "fa-solid fa-layer-group", onSelect = OpenOutfitsMenu },
    }
end

local function clearTargets()
    for _, id in ipairs(targetZones) do exports.ox_target:removeZone(id, true) end
    targetZones = {}
end

local function setWardrobes(list)
    clearTargets()
    wardrobes = {}
    local hasTarget = GetResourceState("ox_target") == "started"
    for _, w in ipairs(type(list) == "table" and list or {}) do
        w._coords = toVec(w.coords)
        if w.mode == "zone" then
            w._reach = #(vec3(w.size.x, w.size.y, w.size.z)) / 2
        elseif hasTarget then
            targetZones[#targetZones + 1] = exports.ox_target:addSphereZone({
                coords = w._coords, radius = w.radius or 0.5, debug = false, options = targetOptions(w),
            })
        end
        wardrobes[#wardrobes + 1] = w
    end
end

function GetWardrobeList()
    return wardrobes
end

RegisterNetEvent("illenium-appearance:client:setWardrobes", setWardrobes)

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() then clearTargets() end
end)

-- ox_target mister sonene sine når den restartes.
AddEventHandler("onClientResourceStart", function(name)
    if name == "ox_target" then targetZones = {} setWardrobes(wardrobes) end
end)

CreateThread(function()
    if not Config.NewInterface then return end
    setWardrobes(lib.callback.await("illenium-appearance:server:getWardrobes", false))
    while true do
        local sleep = 500
        local coords = GetEntityCoords(cache.ped)
        for _, wardrobe in ipairs(wardrobes) do
            if wardrobe.mode == "zone" and not WardrobeSetupEditing and WardrobeZoneContains(wardrobe, coords) then
                sleep = 0
                local kind = not swapping and hintFor(wardrobe)
                if kind then
                    ShowOpenHint(kind)
                    if OpenHintActive() then
                        if IsControlJustReleased(0, 38) then
                            if wardrobe.type == "job" then OpenUniformMenu(wardrobe) else openRegularWardrobe() end
                        elseif IsControlJustReleased(0, 47) then
                            if wardrobe.type == "job" then openOutfitsAtJob() else OpenOutfitsMenu() end
                        end
                    end
                end
                break
            end
        end
        Wait(sleep)
    end
end)
