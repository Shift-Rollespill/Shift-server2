-- Marihuanaplanter kan plantes hvor som helst på gyldig bakke. Hver klient
-- synker planter i nærheten periodisk (ikke alle planter på kartet) og
-- spawner/fjerner lokale propper deretter. All faktisk tilstand ligger
-- server-side - dette er ren visning + input.
local cfg = Config.WeedGrowing
local plantProps = {}     -- [plantId] = { entity = ..., model = ... }
local plantDataCache = {} -- [plantId] = sist synkroniserte data fra serveren

local function getGroundMaterialAt(coords)
    local rayHandle = StartShapeTestRay(coords.x, coords.y, coords.z + 2.0, coords.x, coords.y, coords.z - 2.0, 1, cache.ped, 0)
    local _, hit, _, _, materialHash = GetShapeTestResult(rayHandle)
    if hit == 1 then return materialHash end
    return nil
end

local function isValidGround(materialHash)
    if not materialHash then return false end
    for _, valid in ipairs(cfg.validGroundMaterials) do
        if materialHash == valid then return true end
    end
    return false
end

local function plantSeed(seedItem)
    local coords = GetEntityCoords(cache.ped)

    if not isValidGround(getGroundMaterialAt(coords)) then
        lib.notify({ description = 'Bakken her egner seg ikke til å plante i.', type = 'error' })
        return
    end

    if not lib.progressBar({
        duration = cfg.plantDurationMs,
        label = 'Planter...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = { dict = 'mp_common', clip = 'givetake1_a' },
    }) then
        return
    end

    local ok, err = lib.callback.await('shift_drugs:server:plantWeedSeed', false, seedItem, coords)

    if ok then
        lib.notify({ description = 'Du plantet et frø.', type = 'success' })
    elseif err == 'too_many_plants' then
        lib.notify({ description = ('Du har allerede %sx planter i live.'):format(cfg.maxActivePlantsPerPlayer), type = 'error' })
    elseif err == 'too_close' then
        lib.notify({ description = 'Det er en annen plante for nærme her.', type = 'error' })
    elseif err == 'missing_seed' then
        lib.notify({ description = 'Du har ikke det frøet lenger.', type = 'error' })
    else
        lib.notify({ description = 'Klarte ikke å plante.', type = 'error' })
    end
end

exports('plantFemaleSeed', function(slot) plantSeed(cfg.femaleSeedItem) end)
exports('plantMaleSeed', function(slot) plantSeed(cfg.maleSeedItem) end)

local function removePlantProp(id)
    local entry = plantProps[id]
    if not entry then return end
    exports.ox_target:removeLocalEntity(entry.entity, 'shift_drugs_weed_plant_' .. id)
    if DoesEntityExist(entry.entity) then DeleteEntity(entry.entity) end
    plantProps[id] = nil
end

local function doWater(plantId)
    if lib.progressBar({
        duration = cfg.waterDurationMs,
        label = 'Vanner planten...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = { dict = 'mp_common', clip = 'givetake1_a' },
    }) then
        local ok, err = lib.callback.await('shift_drugs:server:waterWeedPlant', false, plantId)
        if ok then
            lib.notify({ description = 'Du vannet planten.', type = 'success' })
        elseif err == 'no_can' then
            lib.notify({ description = 'Du trenger en vannkanne.', type = 'error' })
        elseif err == 'dead' then
            lib.notify({ description = 'Planten er død.', type = 'error' })
        else
            lib.notify({ description = 'Klarte ikke å vanne planten.', type = 'error' })
        end
    end
end

local function doFertilize(plantId)
    if lib.progressBar({
        duration = cfg.fertilizeDurationMs,
        label = 'Gjødsler planten...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = { dict = 'mp_common', clip = 'givetake1_a' },
    }) then
        local ok, err = lib.callback.await('shift_drugs:server:fertilizeWeedPlant', false, plantId)
        if ok then
            lib.notify({ description = 'Du gjødslet planten.', type = 'success' })
        elseif err == 'no_fertilizer' then
            lib.notify({ description = 'Du trenger gjødsel.', type = 'error' })
        elseif err == 'dead' then
            lib.notify({ description = 'Planten er død.', type = 'error' })
        else
            lib.notify({ description = 'Klarte ikke å gjødsle planten.', type = 'error' })
        end
    end
end

local function doPollinate(plantId)
    if lib.progressBar({
        duration = cfg.waterDurationMs,
        label = 'Bestøver planten...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = { dict = 'mp_common', clip = 'givetake1_a' },
    }) then
        local ok, err = lib.callback.await('shift_drugs:server:pollinateWeedPlant', false, plantId)
        if ok then
            lib.notify({ description = 'Du bestøvet planten.', type = 'success' })
        elseif err == 'no_male_seed' then
            lib.notify({ description = 'Du trenger et hannfrø.', type = 'error' })
        elseif err == 'already_pollinated' then
            lib.notify({ description = 'Planten er allerede bestøvet.', type = 'error' })
        elseif err == 'too_late' then
            lib.notify({ description = 'Planten er allerede moden.', type = 'error' })
        else
            lib.notify({ description = 'Klarte ikke å bestøve planten.', type = 'error' })
        end
    end
end

local function doHarvest(plantId)
    TaskStartScenarioInPlace(cache.ped, cfg.pickAnimScenario, 0, true)

    local completed = lib.progressBar({
        duration = cfg.harvestDurationMs,
        label = 'Høster planten...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
    })

    ClearPedTasks(cache.ped)
    if not completed then return end

    local ok, result, err = lib.callback.await('shift_drugs:server:harvestWeedPlant', false, plantId)

    if ok then
        if result.branches > 0 then
            lib.notify({ description = ('Du høstet %sx grener.'):format(result.branches), type = 'success' })
        end
        if result.seeds > 0 then
            lib.notify({ description = ('Du fikk også %sx frø.'):format(result.seeds), type = 'success' })
        end
        removePlantProp(plantId)
        plantDataCache[plantId] = nil
    elseif err == 'not_mature' then
        lib.notify({ description = 'Planten er ikke moden ennå.', type = 'error' })
    elseif err == 'dead' then
        lib.notify({ description = 'Planten er død - ingenting å høste.', type = 'error' })
    else
        lib.notify({ description = 'Klarte ikke å høste.', type = 'error' })
    end
end

local function doClear(plantId)
    local ok = lib.callback.await('shift_drugs:server:clearDeadWeedPlant', false, plantId)
    if ok then
        lib.notify({ description = 'Du fjernet den døde planten.', type = 'success' })
        removePlantProp(plantId)
        plantDataCache[plantId] = nil
    else
        lib.notify({ description = 'Klarte ikke å fjerne planten.', type = 'error' })
    end
end

local function openPlantMenu(plantId)
    local data = plantDataCache[plantId]
    if not data then return end

    local options = {}

    if data.dead then
        options[#options + 1] = { title = 'Planten er død', disabled = true }
        options[#options + 1] = {
            title = 'Fjern planten',
            icon = 'fa-solid fa-trash',
            onSelect = function() doClear(plantId) end,
        }
    elseif data.mature then
        options[#options + 1] = {
            title = 'Høst',
            icon = 'fa-solid fa-scissors',
            onSelect = function() doHarvest(plantId) end,
        }
    else
        options[#options + 1] = {
            title = ('Vann %d%% / Næring %d%% / Helse %d%%'):format(math.floor(data.waterPct), math.floor(data.nutritionPct), math.floor(data.health)),
            disabled = true,
        }
        options[#options + 1] = {
            title = 'Vann planten',
            icon = 'fa-solid fa-droplet',
            onSelect = function() doWater(plantId) end,
        }
        options[#options + 1] = {
            title = 'Gjødsle planten',
            icon = 'fa-solid fa-seedling',
            onSelect = function() doFertilize(plantId) end,
        }
        if data.gender == 'female' and not data.pollinated then
            options[#options + 1] = {
                title = 'Bestøv med hannfrø',
                icon = 'fa-solid fa-dna',
                onSelect = function() doPollinate(plantId) end,
            }
        end
    end

    lib.registerContext({ id = 'shift_drugs_weed_plant_' .. plantId, title = 'Marihuanaplante', options = options })
    lib.showContext('shift_drugs_weed_plant_' .. plantId)
end

local function ensurePlantProp(plantData)
    local entry = plantProps[plantData.id]
    if entry and entry.model == plantData.model then return end

    if entry then
        exports.ox_target:removeLocalEntity(entry.entity, 'shift_drugs_weed_plant_' .. plantData.id)
        if DoesEntityExist(entry.entity) then DeleteEntity(entry.entity) end
        plantProps[plantData.id] = nil
    end

    if not plantData.model then return end

    lib.requestModel(plantData.model)
    local obj = CreateObject(plantData.model, plantData.coords.x, plantData.coords.y, plantData.coords.z, false, false, false)
    FreezeEntityPosition(obj, true)
    SetEntityAsMissionEntity(obj, true, true)

    exports.ox_target:addLocalEntity(obj, {
        {
            name = 'shift_drugs_weed_plant_' .. plantData.id,
            label = 'Stell planten',
            icon = 'fa-solid fa-cannabis',
            distance = 2.0,
            onSelect = function() openPlantMenu(plantData.id) end,
        },
    })

    plantProps[plantData.id] = { entity = obj, model = plantData.model }
end

CreateThread(function()
    while true do
        local nearby = lib.callback.await('shift_drugs:server:getNearbyWeedPlants', false) or {}
        local seen = {}

        for _, plantData in ipairs(nearby) do
            seen[plantData.id] = true
            plantDataCache[plantData.id] = plantData
            ensurePlantProp(plantData)
        end

        for id in pairs(plantProps) do
            if not seen[id] then
                removePlantProp(id)
                plantDataCache[id] = nil
            end
        end

        Wait(cfg.proximitySyncSeconds * 1000)
    end
end)
