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
            health = ?, pollinated = ?, dead = ?, died_at = ?, burning_started_at = ?,
            burn_duration_seconds = ?
        WHERE id = ?
    ]], {
        plant.last_watered_at, plant.last_fertilized_at, plant.last_health_check_at,
        plant.health, plant.pollinated and 1 or 0, plant.dead and 1 or 0, plant.died_at,
        plant.burning_started_at, plant.burn_duration_seconds, plant.id,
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

local function getStageIndex(growthPercent)
    for i, stage in ipairs(cfg.stages) do
        if growthPercent <= stage.untilPercent then return i end
    end
    return #cfg.stages
end

-- Brenntid basert på proppens størrelse (stadiet) da den ble tent - lite
-- stadie brenner fortere ferdig enn et stort/modent, lineært interpolert.
local function getBurnDurationSeconds(stageIndex)
    local numStages = #cfg.stages
    local t = numStages > 1 and (stageIndex - 1) / (numStages - 1) or 1
    local minutes = cfg.burnMinMinutes + t * (cfg.burnMaxMinutes - cfg.burnMinMinutes)
    return math.floor(minutes * 60)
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
        if plant.health <= 0 and not plant.dead then
            plant.dead = true
            plant.died_at = now -- brukes av den periodiske opprydderen lenger ned
        end
        persistPlant(plant)
    end

    return waterPct, nutritionPct
end

-- Rydder opp forlatte døde planter periodisk, slik at det ikke er noen cap på
-- antall planter en spiller kan ha samtidig UTEN at antall rader/propper
-- vokser i det uendelige. En død plante slettes først når den har vært død i
-- minst abandonedCleanupAfterMinutes OG ingen spiller er innenfor
-- proximityRadius av den akkurat nå (så den aldri forsvinner rett foran noen
-- som står og ser på den). died_at er DB-persistert, så nedtellingen
-- overlever en server-restart.
local function isAnyPlayerNearby(coords, radius)
    for _, playerId in ipairs(GetPlayers()) do
        local ped = GetPlayerPed(playerId)
        if ped and ped ~= 0 and #(GetEntityCoords(ped) - coords) <= radius then
            return true
        end
    end
    return false
end

CreateThread(function()
    while true do
        Wait(cfg.abandonedCleanupIntervalMinutes * 60000)

        local now = os.time()
        local abandonedAfterSeconds = cfg.abandonedCleanupAfterMinutes * 60
        local toDelete = {}

        for id, plant in pairs(plants) do
            if plant.dead and plant.died_at and (now - plant.died_at) >= abandonedAfterSeconds then
                local coords = vector3(plant.coord_x, plant.coord_y, plant.coord_z)
                if not isAnyPlayerNearby(coords, cfg.proximityRadius) then
                    toDelete[#toDelete + 1] = id
                end
            end
        end

        for _, id in ipairs(toDelete) do
            deletePlant(id)
        end
    end
end)

-- Spilleren må stå ved planten. Uten dette kunne alle callbackene kalles fra hvor som helst.
local INTERACT_RANGE = 12.0
local function nearPlant(source, plant, range)
    local ped = GetPlayerPed(source)
    if not ped or ped == 0 then return false end
    return #(GetEntityCoords(ped) - vector3(plant.coord_x, plant.coord_y, plant.coord_z)) <= (range or INTERACT_RANGE)
end

local function getOwnedPlant(source, plantId)
    local player = exports.qbx_core:GetPlayer(source)
    if not player then return nil end

    local plant = plants[plantId]
    if not plant or plant.owner_citizenid ~= player.PlayerData.citizenid then return nil end
    if not nearPlant(source, plant) then return nil end
    return plant
end

-- Returnerer ALLE planter, uansett avstand - propper skal ikke despawne bare
-- fordi en spiller går langt unna (eksplisitt krav). proximityRadius brukes
-- fortsatt av den periodiske opprydderen (se lenger ned), bare ikke her.
lib.callback.register('shift_drugs:server:getNearbyWeedPlants', function(source)
    local now = os.time()
    local result = {}

    for id, plant in pairs(plants) do
        local waterPct, nutritionPct = refreshPlant(plant, now)
        local growthPercent = getGrowthPercent(plant, now)

        result[#result + 1] = {
            id = id,
            coords = vector3(plant.coord_x, plant.coord_y, plant.coord_z),
            gender = plant.gender,
            dead = plant.dead,
            burning = plant.burning_started_at ~= nil,
            burnDurationSeconds = plant.burn_duration_seconds,
            mature = isMature(growthPercent),
            model = getStageModel(growthPercent), -- vises selv om planten er død, så man kan targete den for å fjerne den
            waterPct = waterPct,
            nutritionPct = nutritionPct,
            growthPercent = growthPercent,
            health = plant.health,
            pollinated = plant.pollinated,
        }
    end

    return result
end)

lib.callback.register('shift_drugs:server:plantWeedSeed', function(source, seedItem, coords)
    local player = exports.qbx_core:GetPlayer(source)
    if not player then return false, 'no_player' end

    -- Hannfrø brukes kun til bestøvning (pollinateWeedPlant) - kan ikke
    -- plantes som en egen fysisk plante.
    if seedItem ~= cfg.femaleSeedItem then return false, 'invalid_seed' end
    local gender = 'female'

    -- Posisjonen kommer fra klienten: den må være et punkt, og nær spilleren (raycast-rekkevidden).
    if type(coords) ~= 'vector3' and type(coords) ~= 'table' then return false, 'invalid_coords' end
    coords = vector3(tonumber(coords.x) or 0.0, tonumber(coords.y) or 0.0, tonumber(coords.z) or 0.0)
    local ped = GetPlayerPed(source)
    if not ped or ped == 0 or #(GetEntityCoords(ped) - coords) > (cfg.rayCastDistance or 10.0) + 5.0 then
        return false, 'too_far'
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
            (owner_citizenid, coord_x, coord_y, coord_z, gender, planted_at, last_watered_at, last_fertilized_at, last_health_check_at, health, pollinated, dead, died_at, burning_started_at, burn_duration_seconds)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 100, 0, 0, NULL, NULL, NULL)
    ]], {
        player.PlayerData.citizenid, coords.x, coords.y, coords.z, gender, now, now, now, now,
    })

    plants[id] = {
        id = id, owner_citizenid = player.PlayerData.citizenid,
        coord_x = coords.x, coord_y = coords.y, coord_z = coords.z,
        gender = gender, planted_at = now, last_watered_at = now, last_fertilized_at = now,
        last_health_check_at = now, health = 100, pollinated = false, dead = false, died_at = nil,
        burning_started_at = nil, burn_duration_seconds = nil,
    }

    return true, id
end)

-- Kanner er ikke lenger stabelbare og har hver sin egen ladning
-- (metadata.charge). Plukker den første kanna spilleren har med charge > 0 -
-- resten er urørt. Tomme kanner blir liggende (ikke fjernet), refylles ved
-- vann (fillWaterCan under).
local function findChargedWaterCan(source)
    local slots = exports.ox_inventory:Search(source, 'slots', cfg.waterCanItem) or {}
    for _, slotData in ipairs(slots) do
        local charge = (slotData.metadata and slotData.metadata.charge) or 100
        if charge > 0 then return slotData, charge end
    end
    return nil
end

lib.callback.register('shift_drugs:server:waterWeedPlant', function(source, plantId)
    local plant = getOwnedPlant(source, plantId)
    if not plant then return false, 'not_yours' end
    if plant.dead then return false, 'dead' end
    if plant.burning_started_at then return false, 'burning' end

    if not findChargedWaterCan(source) then return false, 'no_can' end

    -- BUG (funnet i kodegjennomgang): fant tidligere vannkanna FØR
    -- refreshPlant, som kan yielde (persistPlant -> MySQL.update.await).
    -- Spillerens inventar kunne i teorien endre seg i det vinduet, så den
    -- slotten vi leste før yield ikke lenger nødvendigvis er samme kanne når
    -- vi skriver ladningen tilbake etterpå. Finner kanna på nytt HER, rett
    -- før forbruk, uten noe yield mellom lesing og skriving.
    refreshPlant(plant, os.time())
    if plant.dead then return false, 'dead' end

    local slotData, charge = findChargedWaterCan(source)
    if not slotData then return false, 'no_can' end

    charge = math.max(0, charge - cfg.WaterCan.chargePerUse)
    if charge <= 0 then
        exports.ox_inventory:SetMetadata(source, slotData.slot, { charge = 0, label = 'Vannkanne (tom)' })
    else
        exports.ox_inventory:SetMetadata(source, slotData.slot, { charge = charge, label = ('Vannkanne (%d%%)'):format(charge) })
    end

    plant.last_watered_at = os.time()
    persistPlant(plant)
    return true
end)

lib.callback.register('shift_drugs:server:fertilizeWeedPlant', function(source, plantId)
    local plant = getOwnedPlant(source, plantId)
    if not plant then return false, 'not_yours' end
    if plant.dead then return false, 'dead' end
    if plant.burning_started_at then return false, 'burning' end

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
    if plant.burning_started_at then return false, 'burning' end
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
    if plant.burning_started_at then return false, 'burning' end

    local now = os.time()
    refreshPlant(plant, now)
    if plant.dead then return false, 'dead' end

    local growthPercent = getGrowthPercent(plant, now)
    if growthPercent < cfg.earlyHarvestPercent then return false, 'not_mature' end

    -- Tidlig høsting (fra earlyHarvestPercent, under 100%) gir proporsjonalt
    -- mindre utbytte - full 100% vekst gir alt, 80% gir 80% osv.
    local yieldMultiplier = math.min(1, growthPercent / 100)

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
        branchCount = math.floor(branchCount * (1 + cfg.pollinationYieldBonusPercent / 100))
        if math.random(100) <= cfg.pollinationSeedReturnChance then
            bonusSeeds = math.random(cfg.pollinationBonusSeeds.min, cfg.pollinationBonusSeeds.max)
        end
    end

    branchCount = math.max(1, math.floor(branchCount * yieldMultiplier))

    if not exports.ox_inventory:AddItem(source, cfg.branchItem, branchCount) then
        return false, 'inventory_full'
    end

    if bonusSeeds > 0 then
        exports.ox_inventory:AddItem(source, cfg.femaleSeedItem, bonusSeeds)
    end

    deletePlant(plant.id)
    return true, { branches = branchCount, seeds = bonusSeeds }
end)

-- IKKE eier-gatet med vilje - hvem som helst kan ødelegge hvem sin som helst
-- plante (død eller levende) med en lighter. Reell sabotasje-mulighet,
-- eksplisitt bekreftet av bruker - ikke en glipp. Planten tar IKKE fyr
-- momentant - brenntiden avhenger av proppens størrelse (vekststadiet) da
-- den ble tent, den blir så svidd (dead) i stedet for å slettes momentant -
-- se brann-tråden lenger ned. Alle klienter varsles med det samme slik at
-- flammer/røyk vises for alle, ikke bare den som tente.
lib.callback.register('shift_drugs:server:destroyWeedPlant', function(source, plantId)
    local plant = plants[plantId]
    if not plant then return false, 'not_found' end
    if plant.burning_started_at then return false, 'already_burning' end
    if not nearPlant(source, plant, 8.0) then return false, 'too_far' end

    if (exports.ox_inventory:Search(source, 'count', 'lighter') or 0) < 1 then
        return false, 'no_lighter'
    end

    local now = os.time()
    local stageIndex = getStageIndex(getGrowthPercent(plant, now))

    plant.burning_started_at = now
    plant.burn_duration_seconds = getBurnDurationSeconds(stageIndex)
    persistPlant(plant)

    TriggerClientEvent('shift_drugs:client:weedPlantIgnited', -1, plantId, plant.burn_duration_seconds)

    return true
end)

-- Sjekker periodisk om noen branner er ferdige (plantens EGEN
-- burn_duration_seconds, satt ut fra størrelsen da den ble tent) og gjør
-- planten "svidd" (dead) da i stedet for å slette den momentant - den følger
-- deretter samme forlatt-opprydder som andre døde planter. Alt DB-persistert,
-- så dette overlever en server-restart.
CreateThread(function()
    while true do
        Wait(cfg.burnCheckIntervalSeconds * 1000)

        local now = os.time()
        local burntOut = {}

        for id, plant in pairs(plants) do
            if plant.burning_started_at and plant.burn_duration_seconds
                and (now - plant.burning_started_at) >= plant.burn_duration_seconds then
                burntOut[#burntOut + 1] = id
            end
        end

        for _, id in ipairs(burntOut) do
            local plant = plants[id]
            plant.burning_started_at = nil
            plant.dead = true
            plant.died_at = now
            persistPlant(plant)
            TriggerClientEvent('shift_drugs:client:weedPlantBurntOut', -1, id)
        end
    end
end)

-- Refyller EN spesifikk vannkanne (identifisert ved slot) til 100% - krever
-- at spilleren faktisk står i vann, sjekket client-side før kallet, men det
-- er ingen server-autoritativ posisjonssjekk her siden vannposisjon ikke er
-- noe serveren enkelt kan verifisere uten å duplisere klientens IsEntityInWater-sjekk.
lib.callback.register('shift_drugs:server:fillWaterCan', function(source, slot)
    local slotData = exports.ox_inventory:GetSlot(source, slot)
    if not slotData or slotData.name ~= cfg.waterCanItem then return false end

    exports.ox_inventory:SetMetadata(source, slot, { charge = 100, label = 'Vannkanne' })
    return true
end)
