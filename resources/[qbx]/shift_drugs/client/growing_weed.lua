-- Marihuanaplanter kan plantes hvor som helst på gyldig bakke. Hver klient
-- synker planter i nærheten periodisk (ikke alle planter på kartet) og
-- spawner/fjerner lokale propper deretter. All faktisk tilstand ligger
-- server-side - dette er ren visning + input.
local cfg = Config.WeedGrowing
local plantProps = {}     -- [plantId] = { entity = ..., model = ... }
local plantDataCache = {} -- [plantId] = sist synkroniserte data fra serveren
local burningEffects = {} -- [plantId] = { handle = ptfx-handle, entity = ..., startedAt = GetGameTimer() }
local startBurningEffect, stopBurningEffect -- forward-deklarert, se definisjon lenger ned

-- Vern mot en race: synk-løkken kan ha et svar "on the way" fra FØR en
-- lokal handling (høsting) fjernet planten - uten dette kunne det svaret
-- komme tilbake og spawne proppen på nytt rett etter at den ble fjernet, slik
-- at planten så ut til aldri å forsvinne. Tømmes etter hver fulle synk-runde,
-- siden det bare trengs å dekke det ene race-vinduet.
local recentlyRemoved = {}

-- ps-weedplanting selv bruker en flat objectZOffset for ALLE 5 stadiene og
-- har ingen "per-modell"-utregning - dvs. modellenes origo er faktisk
-- konsistente nok til at en flat justering fungerer i deres script. Den
-- forrige GetModelDimensions-utregningen her var derfor feil vei å gå
-- (gjorde det verre) - reversert til det samme flate mønsteret.
--
-- I TILLEGG: PlaceObjectOnGroundProperly kalles nå på HVER propp rett etter
-- spawn, som en ekte "alltid på bakken uansett hva"-garanti basert på
-- faktisk kollisjon, ikke gjettet/regnet Z. Denne kan feile stille for en
-- spiller som er langt unna og ikke har kollisjonen strømmet inn ennå (kjent
-- fra growing_coke.lua/pressing_coke.lua tidligere i dette prosjektet) - den
-- flate objectZOffset-plasseringen er derfor alltid satt FØRST som et
-- fornuftig utgangspunkt, og PlaceObjectOnGroundProperly får lov til å
-- forbedre den når den lykkes, i stedet for at vi stoler blindt på den.
local function snapToGround(obj)
    local ok = PlaceObjectOnGroundProperly(obj)
    return ok
end

-- Plassering via kamera-raycast, samme mønster som ps-weedplanting sin
-- useWeedSeed: en gjennomsiktig forhåndsvisning følger sikte-punktet i en
-- løkke til spilleren bekrefter med [E] på gyldig bakke eller avbryter med
-- [Backspace]. Ingenting forbrukes eller sendes til serveren før E er trykket
-- på gyldig grunn OG etterfølgende progressbar fullføres.
local placingSeed = false
local seedPlaced = false

local function plantFemaleSeed(itemDef, info)
    if cache.vehicle then return end
    if placingSeed then return end

    -- Sjekk varebeholdning FØR plasseringsmodus i det hele tatt starter.
    if (exports.ox_inventory:Search('count', cfg.femaleSeedItem) or 0) < 1 then
        lib.notify({ description = 'Du har ikke det frøet lenger.', type = 'error' })
        return
    end

    placingSeed = true
    seedPlaced = false

    lib.showTextUI('[E] Plant   [Backspace] Avbryt', { position = 'left-center', icon = 'fa-solid fa-cannabis' })

    local hit, _, endCoords, _, materialHash = lib.raycast.cam(511, 4, cfg.rayCastDistance)

    local previewModel = cfg.stages[1].model
    lib.requestModel(previewModel)
    local preview = CreateObject(previewModel, endCoords.x, endCoords.y, endCoords.z + cfg.objectZOffset, false, false, false)
    SetModelAsNoLongerNeeded(previewModel)
    SetEntityCollision(preview, false, false)
    SetEntityAlpha(preview, 200, true)

    while not seedPlaced do
        hit, _, endCoords, _, materialHash = lib.raycast.cam(511, 4, cfg.rayCastDistance)

        if IsControlPressed(0, 186) then -- Backspace: avbryt
            lib.hideTextUI()
            seedPlaced = false
            placingSeed = false
            DeleteObject(preview)
            return
        end

        if hit then
            -- Kun flat offset her - forhåndsvisningen trenger ikke perfekt
            -- bakke-snap hver frame, bare det faktisk plasserte stadiet gjør.
            SetEntityCoords(preview, endCoords.x, endCoords.y, endCoords.z + cfg.objectZOffset)

            if IsControlPressed(0, 38) then -- E: bekreft
                if cfg.groundHashes[materialHash] then
                    seedPlaced = true
                    lib.hideTextUI()
                    DeleteObject(preview)

                    local ped = cache.ped
                    lib.playAnim(ped, 'amb@medic@standing@kneel@base', 'base', 8.0, 8.0, -1, 1, 0, false, false, false)
                    lib.playAnim(ped, 'anim@gangops@facility@servers@bodysearch@', 'player_search', 8.0, 8.0, -1, 48, 0, false, false, false)

                    local completed = lib.progressBar({
                        duration = cfg.plantDurationMs,
                        label = 'Planter...',
                        useWhileDead = false,
                        canCancel = true,
                        disable = { move = true, car = true, combat = true },
                    })

                    ClearPedTasks(ped)
                    placingSeed = false

                    if not completed then
                        lib.notify({ description = 'Avbrutt.', type = 'error' })
                        return
                    end

                    local plantCoords = vector3(endCoords.x, endCoords.y, endCoords.z)
                    local ok, err = lib.callback.await('shift_drugs:server:plantWeedSeed', false, cfg.femaleSeedItem, plantCoords)

                    if ok then
                        lib.notify({ description = 'Du plantet et frø.', type = 'success' })
                    elseif err == 'too_close' then
                        lib.notify({ description = 'Det er en annen plante for nærme her.', type = 'error' })
                    elseif err == 'missing_seed' then
                        lib.notify({ description = 'Du har ikke det frøet lenger.', type = 'error' })
                    else
                        lib.notify({ description = 'Klarte ikke å plante.', type = 'error' })
                    end

                    return
                else
                    lib.notify({ description = 'Bakken her egner seg ikke til å plante i.', type = 'error' })
                    Wait(200)
                end
            end
        end

        Wait(0)
    end
end

exports('plantFemaleSeed', plantFemaleSeed)

-- Refyller kanna - krever bare at spilleren står i vann (IsEntityInWater), så
-- bruker "Bruk" på kanna direkte. Ingen bæring/sikting lenger - fjernet etter
-- eksplisitt ønske.
local function fillWaterCan(itemDef, info)
    local ped = cache.ped

    if not IsEntityInWater(ped) then
        lib.notify({ description = 'Du må stå i vann for å fylle kanna.', type = 'error' })
        return
    end

    local completed = lib.progressBar({
        duration = cfg.WaterCan.fillDurationMs,
        label = 'Fyller vannkanne...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = { dict = 'mp_common', clip = 'givetake1_a' },
    })

    if not completed then
        lib.notify({ description = 'Avbrutt.', type = 'error' })
        return
    end

    local ok = lib.callback.await('shift_drugs:server:fillWaterCan', false, info.slot)
    if ok then
        lib.notify({ description = 'Du fylte vannkanna.', type = 'success' })
    else
        lib.notify({ description = 'Klarte ikke å fylle vannkanna.', type = 'error' })
    end
end

exports('fillWaterCan', fillWaterCan)

local function removePlantProp(id)
    local entry = plantProps[id]
    if not entry then return end
    stopBurningEffect(id)
    exports.ox_target:removeLocalEntity(entry.entity, 'shift_drugs_weed_plant_' .. id)
    if DoesEntityExist(entry.entity) then DeleteEntity(entry.entity) end
    plantProps[id] = nil
end

-- Vanning/gjødsling: samme jerrycan-anim + fysisk kanne-propp på hånden +
-- vannsprut-partikkel som ps-weedplanting sin GiveWater/GiveFertilizer.
local function doWater(plantId)
    if (exports.ox_inventory:Search('count', cfg.waterCanItem) or 0) < 1 then
        lib.notify({ description = 'Du trenger en vannkanne.', type = 'error' })
        return
    end

    local ped = cache.ped
    local coords = GetEntityCoords(ped)
    local model = `prop_wateringcan`

    lib.requestModel(model)
    local obj = CreateObject(model, coords.x, coords.y, coords.z, true, true, true)
    AttachEntityToEntity(obj, ped, GetPedBoneIndex(ped, 28422), 0.4, 0.1, 0.0, 90.0, 180.0, 0.0, true, true, false, true, 1, true)
    SetModelAsNoLongerNeeded(model)

    lib.requestNamedPtfxAsset('core')
    UseParticleFxAsset('core')
    local effect = StartParticleFxLoopedOnEntity('ent_sht_water', obj, 0.35, 0.0, 0.25, 0.0, 0.0, 0.0, 2.0, false, false, false)

    local completed = lib.progressBar({
        duration = cfg.waterDurationMs,
        label = 'Vanner planten...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = { dict = 'weapon@w_sp_jerrycan', clip = 'fire', flags = 1 },
    })

    DeleteEntity(obj)
    StopParticleFxLooped(effect, 0)
    RemoveNamedPtfxAsset('core')

    if not completed then
        lib.notify({ description = 'Avbrutt.', type = 'error' })
        return
    end

    local ok, err = lib.callback.await('shift_drugs:server:waterWeedPlant', false, plantId)
    if ok then
        lib.notify({ description = 'Du vannet planten.', type = 'success' })
        -- Oppdater cachen med det samme - ellers viser menyen gammel verdi
        -- helt til neste periodiske synk (opptil 15 sek).
        if plantDataCache[plantId] then plantDataCache[plantId].waterPct = 100 end
    elseif err == 'no_can' then
        lib.notify({ description = 'Du har ingen vannkanne med vann igjen.', type = 'error' })
    elseif err == 'dead' then
        lib.notify({ description = 'Planten er død.', type = 'error' })
    elseif err == 'burning' then
        lib.notify({ description = 'Planten brenner - ingenting å redde nå.', type = 'error' })
    else
        lib.notify({ description = 'Klarte ikke å vanne planten.', type = 'error' })
    end
end

local function doFertilize(plantId)
    if (exports.ox_inventory:Search('count', cfg.fertilizerItem) or 0) < 1 then
        lib.notify({ description = 'Du trenger gjødsel.', type = 'error' })
        return
    end

    local ped = cache.ped
    local coords = GetEntityCoords(ped)
    local model = `w_am_jerrycan_sf`

    lib.requestModel(model)
    local obj = CreateObject(model, coords.x, coords.y, coords.z, true, true, true)
    AttachEntityToEntity(obj, ped, GetPedBoneIndex(ped, 28422), 0.3, 0.1, 0.0, 90.0, 180.0, 0.0, true, true, false, true, 1, true)
    SetModelAsNoLongerNeeded(model)

    local completed = lib.progressBar({
        duration = cfg.fertilizeDurationMs,
        label = 'Gjødsler planten...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = { dict = 'weapon@w_sp_jerrycan', clip = 'fire', flags = 1 },
    })

    DeleteEntity(obj)

    if not completed then
        lib.notify({ description = 'Avbrutt.', type = 'error' })
        return
    end

    local ok, err = lib.callback.await('shift_drugs:server:fertilizeWeedPlant', false, plantId)
    if ok then
        lib.notify({ description = 'Du gjødslet planten.', type = 'success' })
        if plantDataCache[plantId] then plantDataCache[plantId].nutritionPct = 100 end
    elseif err == 'no_fertilizer' then
        lib.notify({ description = 'Du trenger gjødsel.', type = 'error' })
    elseif err == 'dead' then
        lib.notify({ description = 'Planten er død.', type = 'error' })
    else
        lib.notify({ description = 'Klarte ikke å gjødsle planten.', type = 'error' })
    end
end

-- Bestøvning: samme kneel+search-kombinasjon som planting (ps-weedplanting
-- sin AddMaleSeed bruker akkurat denne).
local function doPollinate(plantId)
    if (exports.ox_inventory:Search('count', cfg.maleSeedItem) or 0) < 1 then
        lib.notify({ description = 'Du trenger et hannfrø.', type = 'error' })
        return
    end

    local ped = cache.ped
    lib.playAnim(ped, 'amb@medic@standing@kneel@base', 'base', 8.0, 8.0, -1, 1, 0, false, false, false)
    lib.playAnim(ped, 'anim@gangops@facility@servers@bodysearch@', 'player_search', 8.0, 8.0, -1, 48, 0, false, false, false)

    if lib.progressBar({
        duration = cfg.pollinateDurationMs,
        label = 'Bestøver planten...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
    }) then
        ClearPedTasks(ped)
        local ok, err = lib.callback.await('shift_drugs:server:pollinateWeedPlant', false, plantId)
        if ok then
            lib.notify({ description = 'Du bestøvet planten.', type = 'success' })
            if plantDataCache[plantId] then plantDataCache[plantId].pollinated = true end
        elseif err == 'no_male_seed' then
            lib.notify({ description = 'Du trenger et hannfrø.', type = 'error' })
        elseif err == 'already_pollinated' then
            lib.notify({ description = 'Planten er allerede bestøvet.', type = 'error' })
        elseif err == 'too_late' then
            lib.notify({ description = 'Planten er allerede moden.', type = 'error' })
        else
            lib.notify({ description = 'Klarte ikke å bestøve planten.', type = 'error' })
        end
    else
        ClearPedTasks(ped)
        lib.notify({ description = 'Avbrutt.', type = 'error' })
    end
end

-- Samme kneel+search-kombinasjon som ps-weedplanting sin egen HarvestPlant,
-- pluss en fysisk bud-propp (bkr_prop_weed_bud_02b) festet på hånden mens
-- man høster, som om man faktisk tar den av planten - i stedet for at
-- høsting bare er en usynlig progressbar.
local function doHarvest(plantId)
    local ped = cache.ped
    lib.playAnim(ped, 'amb@medic@standing@kneel@base', 'base', 8.0, 8.0, -1, 1, 0, false, false, false)
    lib.playAnim(ped, 'anim@gangops@facility@servers@bodysearch@', 'player_search', 8.0, 8.0, -1, 48, 0, false, false, false)

    local budModel = cfg.harvestBudPropModel
    lib.requestModel(budModel)
    local coords = GetEntityCoords(ped)
    local budProp = CreateObject(budModel, coords.x, coords.y, coords.z, true, true, true)
    AttachEntityToEntity(budProp, ped, GetPedBoneIndex(ped, cfg.harvestCarryBoneId), 0.02, 0.0, 0.0, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
    SetModelAsNoLongerNeeded(budModel)

    local completed = lib.progressBar({
        duration = cfg.harvestDurationMs,
        label = 'Høster planten...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
    })

    ClearPedTasks(ped)
    DeleteEntity(budProp)

    if not completed then
        lib.notify({ description = 'Avbrutt.', type = 'error' })
        return
    end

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
        recentlyRemoved[plantId] = true
    elseif err == 'not_mature' then
        lib.notify({ description = ('Planten må være minst %d%% vokst for å høstes.'):format(cfg.earlyHarvestPercent), type = 'error' })
    elseif err == 'dead' then
        lib.notify({ description = 'Planten er død - ingenting å høste.', type = 'error' })
    elseif err == 'inventory_full' then
        lib.notify({ description = 'Du har ikke plass i inventaret til det du høstet.', type = 'error' })
    else
        lib.notify({ description = 'Klarte ikke å høste.', type = 'error' })
    end
end

-- Ødelegg planten ved å brenne den med en lighter - IKKE eier-gatet, hvem som
-- helst kan gjøre dette mot hvem sin som helst plante, død eller levende
-- (bevisst sabotasje-mulighet). Samme kneel+search-kombinasjon som resten -
-- ingen verifisert "tenn lighter"-animasjon finnes i dette prosjektet fra før,
-- så gjenbruker det proven-fungerende i stedet for å gjette en ny.
local function doDestroy(plantId)
    if (exports.ox_inventory:Search('count', 'lighter') or 0) < 1 then
        lib.notify({ description = 'Du trenger en lighter.', type = 'error' })
        return
    end

    local ped = cache.ped
    lib.playAnim(ped, 'amb@medic@standing@kneel@base', 'base', 8.0, 8.0, -1, 1, 0, false, false, false)
    lib.playAnim(ped, 'anim@gangops@facility@servers@bodysearch@', 'player_search', 8.0, 8.0, -1, 48, 0, false, false, false)

    local completed = lib.progressBar({
        duration = cfg.clearDurationMs,
        label = 'Setter fyr på planten...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
    })

    ClearPedTasks(ped)
    if not completed then
        lib.notify({ description = 'Avbrutt.', type = 'error' })
        return
    end

    local ok, err = lib.callback.await('shift_drugs:server:destroyWeedPlant', false, plantId)
    if ok then
        -- IKKE fjern proppen her - planten brenner nå i noen minutter (se
        -- weedPlantIgnited-eventet), den forsvinner selv når brannen er over.
        lib.notify({ description = 'Du satte fyr på planten.', type = 'success' })
    elseif err == 'no_lighter' then
        lib.notify({ description = 'Du trenger en lighter.', type = 'error' })
    elseif err == 'already_burning' then
        lib.notify({ description = 'Planten brenner allerede.', type = 'error' })
    else
        lib.notify({ description = 'Klarte ikke å sette fyr på planten.', type = 'error' })
    end
end

local function openPlantMenu(plantId)
    local data = plantDataCache[plantId]
    if not data then return end

    local options = {
        { title = 'Cannabis', icon = 'fa-solid fa-cannabis', disabled = true },
    }

    if data.burning then
        options[#options + 1] = { title = 'Brenner', description = 'Denne planten står i brann og kan ikke reddes.', icon = 'fa-solid fa-fire', disabled = true }
    elseif data.dead then
        options[#options + 1] = { title = 'Død', icon = 'fa-solid fa-skull', disabled = true }
    elseif data.mature then
        options[#options + 1] = { title = 'Moden', icon = 'fa-solid fa-seedling', disabled = true }
        options[#options + 1] = {
            title = 'Høst',
            icon = 'fa-solid fa-scissors',
            onSelect = function() doHarvest(plantId) end,
        }
    else
        options[#options + 1] = { title = 'Vokser', icon = 'fa-solid fa-seedling', disabled = true }
        options[#options + 1] = {
            title = ('Vannnivå - %d%%'):format(math.floor(data.waterPct)),
            icon = 'fa-solid fa-droplet',
            progress = data.waterPct,
            colorScheme = 'cyan',
            onSelect = function() doWater(plantId) end,
        }
        options[#options + 1] = {
            title = ('Gjødselnivå - %d%%'):format(math.floor(data.nutritionPct)),
            icon = 'fa-solid fa-flask',
            progress = data.nutritionPct,
            colorScheme = 'orange',
            onSelect = function() doFertilize(plantId) end,
        }
        options[#options + 1] = {
            title = ('Vekstnivå - %d%%'):format(math.floor(data.growthPercent)),
            icon = 'fa-solid fa-chart-simple',
            progress = data.growthPercent,
            disabled = true,
        }
        if data.growthPercent >= cfg.earlyHarvestPercent then
            options[#options + 1] = {
                title = 'Høst tidlig',
                description = 'Gir mindre utbytte enn å vente til planten er 100% ferdig',
                icon = 'fa-solid fa-scissors',
                onSelect = function() doHarvest(plantId) end,
            }
        end
        if data.gender == 'female' and not data.pollinated then
            options[#options + 1] = {
                title = 'Kryss plante',
                description = 'Du kan krysse denne plantetypen med et hannfrø',
                icon = 'fa-solid fa-hourglass-half',
                onSelect = function() doPollinate(plantId) end,
            }
        end
    end

    -- Tilgjengelig i alle andre tilstander, for alle spillere (ikke bare
    -- eieren) - se doDestroy for hvorfor. Ikke vist når den allerede brenner.
    if not data.burning then
        options[#options + 1] = {
            title = 'Ødelegg plante',
            description = 'Ødelegg planten ved å brenne den med en lighter',
            icon = 'fa-solid fa-fire',
            onSelect = function() doDestroy(plantId) end,
        }
    end

    lib.registerContext({ id = 'shift_drugs_weed_plant_' .. plantId, title = 'Cannabis', options = options })
    lib.showContext('shift_drugs_weed_plant_' .. plantId)
end

-- Brann: gradvis flamme/røyk-effekt på KUN den ene planten som ble tent -
-- trappes opp fra liten til full styrke i stedet for å hoppe rett til full
-- effekt. Opptrappingstiden skaleres med den faktiske brenntiden (som igjen
-- er basert på proppens størrelse da den ble tent - se server) slik at en
-- liten plante som bare brenner ett minutt ikke bruker halve tiden bare på
-- å trappe opp. Kjøres av alle klienter uavhengig (relayet av serveren via
-- weedPlantIgnited + den vanlige data.burning-syncen for sent-tilkoblede
-- spillere), ikke en nettverks-ptfx - samme mønster som røyk-effektene i
-- nicotine.lua siden plante-proppene ikke er nettverkte entiteter.
startBurningEffect = function(plantId, burnDurationSeconds)
    local entry = plantProps[plantId]
    if not entry or not DoesEntityExist(entry.entity) then return end

    local existing = burningEffects[plantId]
    if existing and existing.entity == entry.entity and DoesParticleFxLoopedExist(existing.handle) then
        return -- brenner allerede på riktig entitet
    end
    if existing and DoesParticleFxLoopedExist(existing.handle) then
        StopParticleFxLooped(existing.handle, 0)
    end

    lib.requestNamedPtfxAsset(cfg.burnPtfxAsset)
    UseParticleFxAsset(cfg.burnPtfxAsset)
    local handle = StartParticleFxLoopedOnEntity(cfg.burnPtfxName, entry.entity, 0.0, 0.0, 0.3, 0.0, 0.0, 0.0, 0.1, false, false, false)

    burningEffects[plantId] = { handle = handle, entity = entry.entity, startedAt = GetGameTimer() }

    -- BUG (funnet i kodegjennomgang): dette regnet tidligere ut
    -- rampSeconds = min(burnMinMinutes-basert, faktisk-varighet-basert), som
    -- ALLTID kollapset til den minste plantens verdi siden en større plantes
    -- brenntid*fraction alltid er >= den minste sin - opptrappingen var derfor
    -- konstant uansett plantestørrelse, stikk i strid med hensikten. Bruker
    -- nå faktisk varighet direkte (kun fallback til minimum hvis varighet av
    -- en eller annen grunn ikke ble sendt med).
    local rampSeconds = (burnDurationSeconds or (cfg.burnMinMinutes * 60)) * cfg.burnRampUpFraction
    local rampMs = math.max(1000, rampSeconds * 1000)

    CreateThread(function()
        while burningEffects[plantId] and burningEffects[plantId].handle == handle do
            if not DoesParticleFxLoopedExist(handle) then break end
            local elapsed = GetGameTimer() - burningEffects[plantId].startedAt
            local scale = math.max(0.1, math.min(1.0, elapsed / rampMs))
            SetParticleFxLoopedScale(handle, scale)
            if scale >= 1.0 then break end
            Wait(500)
        end
    end)
end

stopBurningEffect = function(plantId)
    local existing = burningEffects[plantId]
    if not existing then return end
    if DoesParticleFxLoopedExist(existing.handle) then
        StopParticleFxLooped(existing.handle, 0)
    end
    burningEffects[plantId] = nil
end

RegisterNetEvent('shift_drugs:client:weedPlantBurntOut', function(plantId)
    stopBurningEffect(plantId)
end)

RegisterNetEvent('shift_drugs:client:weedPlantIgnited', function(plantId, burnDurationSeconds)
    if plantDataCache[plantId] then
        plantDataCache[plantId].burning = true
        plantDataCache[plantId].burnDurationSeconds = burnDurationSeconds
    end
    startBurningEffect(plantId, burnDurationSeconds)
end)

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
    local obj = CreateObject(plantData.model, plantData.coords.x, plantData.coords.y, plantData.coords.z + cfg.objectZOffset, false, false, false)
    snapToGround(obj) -- prøver ekte kollisjons-basert bakkeplassering - no-op (beholder flat offset) hvis det feiler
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
            if not recentlyRemoved[plantData.id] then
                seen[plantData.id] = true
                plantDataCache[plantData.id] = plantData
                ensurePlantProp(plantData)
                if plantData.burning then
                    startBurningEffect(plantData.id, plantData.burnDurationSeconds)
                else
                    stopBurningEffect(plantData.id)
                end
            end
        end

        for id in pairs(plantProps) do
            if not seen[id] then
                removePlantProp(id)
                plantDataCache[id] = nil
            end
        end

        recentlyRemoved = {}

        Wait(cfg.proximitySyncSeconds * 1000)
    end
end)
