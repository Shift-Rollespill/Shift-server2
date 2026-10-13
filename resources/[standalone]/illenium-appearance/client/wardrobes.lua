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

-- Wearing job clothes = the server remembers civilian clothes for this character.
function WearingJobClothes()
    if not Config.NewInterface then return false end
    local data = playerData()
    return data ~= nil and data.metadata ~= nil and data.metadata.civilianClothes ~= nil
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

local function hintFor(wardrobe)
    if wardrobe.type == "job" then
        if not onDutyFor(wardrobe.job) then return nil end -- not on duty: no hint, no keys
        return WearingJobClothes() and "jobWorking" or "jobCivil"
    end
    return "wardrobe"
end

CreateThread(function()
    if not Config.NewInterface then return end
    local radius = Config.WardrobeRadius or 1.5
    while true do
        local sleep = 500
        local coords = GetEntityCoords(cache.ped)
        for _, wardrobe in ipairs(Config.Wardrobes or {}) do
            if #(coords - wardrobe.coords) < radius then
                sleep = 0
                local kind = not swapping and hintFor(wardrobe)
                if kind then
                    ShowOpenHint(kind)
                    if OpenHintActive() then
                        if IsControlJustReleased(0, 38) then
                            if wardrobe.type == "job" then customiseJobOutfit(wardrobe) else openRegularWardrobe() end
                        elseif IsControlJustReleased(0, 47) then
                            if wardrobe.type == "job" then swapClothes(wardrobe) else OpenOutfitsMenu() end
                        end
                    end
                end
                break
            end
        end
        Wait(sleep)
    end
end)
