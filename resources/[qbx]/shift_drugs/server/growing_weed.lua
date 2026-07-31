-- Marihuanaplanter: plasseres fritt (klienten sjekker bakken, se
-- client/growing_weed.lua), eies av den som plantet dem. Alt av
-- vann/næring/helse regnes ut når noen faktisk samhandler med eller synker
-- planten - ingen løkke som går gjennom alle planter på tvers av kartet.
local cfg = Config.WeedGrowing
local plants = {} -- [id] = row (i minnet, skrives gjennom til DB ved endring)

local function loadPlants()
    local rows = MySQL.query.await('SELECT * FROM shift_drugs_weed_plants', {})
    for _, row in ipairs(rows or {}) do
        plants[row.id] = row
    end
end

CreateThread(loadPlants)

local function persistPlant(plant)
    MySQL.update.await([[
        UPDATE shift_drugs_weed_plants SET
            last_watered_at = ?, last_fertilized_at = ?, last_health_check_at = ?,
            health = ?, pollinated = ?, dead = ?
        WHERE id = ?
    ]], {
        plant.last_watered_at, plant.last_fertilized_at, plant.last_health_check_at,
        plant.health, plant.pollinated and 1 or 0, plant.dead and 1 or 0, plant.id,
    })
end

local function deletePlant(id)
    plants[id] = nil
    MySQL.update.await('DELETE FROM shift_drugs_weed_plants WHERE id = ?', { id })
end

local function getGrowthPercent(plant, now)
    local elapsedMinutes = (now - plant.planted_at) / 60
    return math.min(100, (elapsedMinutes / cfg.totalGrowMinutes) * 100)
end

local function isMature(growthPercent)
    return growthPercent >= 100
end

local function getStageModel(growthPercent)
    for _, stage in ipairs(cfg.stages) do
        if growthPercent <= stage.untilPercent then return stage.model end
    end
    return cfg.stages[#cfg.stages].model
end

-- Regner ut vann/næring nå, og "fanger opp" eventuell helseskade som skulle
-- ha skjedd siden sist noen så på denne planten. Skriver bare til DB hvis
-- noe faktisk endret seg.
local function refreshPlant(plant, now)
    if plant.dead then return 0, 0 end

    local waterPct = math.max(0, 100 - ((now - plant.last_watered_at) / 60) * cfg.waterDecayPerMinute)
    local nutritionPct = math.max(0, 100 - ((now - plant.last_fertilized_at) / 60) * cfg.nutritionDecayPerMinute)

    local intervalSeconds = cfg.healthCheckIntervalMinutes * 60
    local ticksElapsed = math.floor((now - plant.last_health_check_at) / intervalSeconds)

    if ticksElapsed > 0 then
        if waterPct < cfg.waterThreshold and nutritionPct < cfg.nutritionThreshold then
            plant.health = math.max(0, plant.health - cfg.healthDecayPerTick * ticksElapsed)
        end
        plant.last_health_check_at = plant.last_health_check_at + (ticksElapsed * intervalSeconds)
        if plant.health <= 0 then plant.dead = true end
        persistPlant(plant)
    end

    return waterPct, nutritionPct
end

local function countActivePlantsForPlayer(citizenid)
    local count = 0
    for _, plant in pairs(plants) do
        if plant.owner_citizenid == citizenid then count = count + 1 end
    end
    return count
end

local function getOwnedPlant(source, plantId)
    local player = exports.qbx_core:GetPlayer(source)
    if not player then return nil end

    local plant = plants[plantId]
    if not plant or plant.owner_citizenid ~= player.PlayerData.citizenid then return nil end
    return plant
end

lib.callback.register('shift_drugs:server:getNearbyWeedPlants', function(source)
    local ped = GetPlayerPed(source)
    if not ped or ped == 0 then return {} end

    local playerCoords = GetEntityCoords(ped)
    local now = os.time()
    local result = {}

    for id, plant in pairs(plants) do
        local plantCoords = vector3(plant.coord_x, plant.coord_y, plant.coord_z)
        if #(playerCoords - plantCoords) <= cfg.proximityRadius then
            local waterPct, nutritionPct = refreshPlant(plant, now)
            local growthPercent = getGrowthPercent(plant, now)

            result[#result + 1] = {
                id = id,
                coords = plantCoords,
                gender = plant.gender,
                dead = plant.dead,
                mature = isMature(growthPercent),
                model = getStageModel(growthPercent), -- vises selv om planten er død, så man kan targete den for å fjerne den
                waterPct = waterPct,
                nutritionPct = nutritionPct,
                health = plant.health,
                pollinated = plant.pollinated,
            }
        end
    end

    return result
end)

lib.callback.register('shift_drugs:server:plantWeedSeed', function(source, seedItem, coords)
    local player = exports.qbx_core:GetPlayer(source)
    if not player then return false, 'no_player' end

    local gender = seedItem == cfg.femaleSeedItem and 'female' or (seedItem == cfg.maleSeedItem and 'male' or nil)
    if not gender then return false, 'invalid_seed' end

    if countActivePlantsForPlayer(player.PlayerData.citizenid) >= cfg.maxActivePlantsPerPlayer then
        return false, 'too_many_plants'
    end

    for _, plant in pairs(plants) do
        local plantCoords = vector3(plant.coord_x, plant.coord_y, plant.coord_z)
        if #(coords - plantCoords) < cfg.minDistanceBetweenPlants then
            return false, 'too_close'
        end
    end

    if (exports.ox_inventory:Search(source, 'count', seedItem) or 0) < 1 then
        return false, 'missing_seed'
    end

    if not exports.ox_inventory:RemoveItem(source, seedItem, 1) then
        return false, 'remove_failed'
    end

    local now = os.time()
    local id = MySQL.insert.await([[
        INSERT INTO shift_drugs_weed_plants
            (owner_citizenid, coord_x, coord_y, coord_z, gender, planted_at, last_watered_at, last_fertilized_at, last_health_check_at, health, pollinated, dead)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 100, 0, 0)
    ]], {
        player.PlayerData.citizenid, coords.x, coords.y, coords.z, gender, now, now, now, now,
    })

    plants[id] = {
        id = id, owner_citizenid = player.PlayerData.citizenid,
        coord_x = coords.x, coord_y = coords.y, coord_z = coords.z,
        gender = gender, planted_at = now, last_watered_at = now, last_fertilized_at = now,
        last_health_check_at = now, health = 100, pollinated = false, dead = false,
    }

    return true, id
end)

lib.callback.register('shift_drugs:server:waterWeedPlant', function(source, plantId)
    local plant = getOwnedPlant(source, plantId)
    if not plant then return false, 'not_yours' end
    if plant.dead then return false, 'dead' end

    if (exports.ox_inventory:Search(source, 'count', cfg.waterCanItem) or 0) < 1 then
        return false, 'no_can'
    end

    refreshPlant(plant, os.time())
    if plant.dead then return false, 'dead' end

    plant.last_watered_at = os.time()
    persistPlant(plant)
    return true
end)

lib.callback.register('shift_drugs:server:fertilizeWeedPlant', function(source, plantId)
    local plant = getOwnedPlant(source, plantId)
    if not plant then return false, 'not_yours' end
    if plant.dead then return false, 'dead' end

    if not exports.ox_inventory:RemoveItem(source, cfg.fertilizerItem, 1) then
        return false, 'no_fertilizer'
    end

    refreshPlant(plant, os.time())
    if plant.dead then return false, 'dead' end

    plant.last_fertilized_at = os.time()
    persistPlant(plant)
    return true
end)

lib.callback.register('shift_drugs:server:pollinateWeedPlant', function(source, plantId)
    local plant = getOwnedPlant(source, plantId)
    if not plant then return false, 'not_yours' end
    if plant.dead then return false, 'dead' end
    if plant.gender ~= 'female' then return false, 'not_female' end
    if plant.pollinated then return false, 'already_pollinated' end

    local now = os.time()
    if isMature(getGrowthPercent(plant, now)) then return false, 'too_late' end

    if not exports.ox_inventory:RemoveItem(source, cfg.maleSeedItem, 1) then
        return false, 'no_male_seed'
    end

    refreshPlant(plant, now)
    if plant.dead then return false, 'dead' end

    plant.pollinated = true
    persistPlant(plant)
    return true
end)

lib.callback.register('shift_drugs:server:harvestWeedPlant', function(source, plantId)
    local plant = getOwnedPlant(source, plantId)
    if not plant then return false, 'not_yours' end
    if plant.dead then return false, 'dead' end

    local now = os.time()
    refreshPlant(plant, now)
    if plant.dead then return false, 'dead' end
    if not isMature(getGrowthPercent(plant, now)) then return false, 'not_mature' end

    if plant.gender == 'male' then
        local seedCount = math.random(cfg.yieldSeedsMale.min, cfg.yieldSeedsMale.max)
        if not exports.ox_inventory:AddItem(source, cfg.maleSeedItem, seedCount) then
            return false, 'inventory_full'
        end
        deletePlant(plant.id)
        return true, { branches = 0, seeds = seedCount }
    end

    local branchCount = math.random(cfg.yieldBranchesFemale.min, cfg.yieldBranchesFemale.max)
    local bonusSeeds = 0

    if plant.pollinated then
        branchCount = math.max(1, math.floor(branchCount * (1 - cfg.pollinationBranchPenaltyPercent / 100)))
        bonusSeeds = math.random(cfg.pollinationBonusSeeds.min, cfg.pollinationBonusSeeds.max)
    end

    if not exports.ox_inventory:AddItem(source, cfg.branchItem, branchCount) then
        return false, 'inventory_full'
    end

    if bonusSeeds > 0 then
        exports.ox_inventory:AddItem(source, cfg.femaleSeedItem, bonusSeeds)
    end

    deletePlant(plant.id)
    return true, { branches = branchCount, seeds = bonusSeeds }
end)

lib.callback.register('shift_drugs:server:clearDeadWeedPlant', function(source, plantId)
    local plant = getOwnedPlant(source, plantId)
    if not plant then return false, 'not_yours' end
    if not plant.dead then return false, 'not_dead' end

    deletePlant(plant.id)
    return true
end)
