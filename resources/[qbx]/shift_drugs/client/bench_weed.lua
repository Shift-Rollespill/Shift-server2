-- Pakkebenk for hasj. Rent verdens-basert - ingen NUI. Bordet spawner en
-- posepropp (Config.WeedBench.bagPropModel) og budCountPerBag løse bud-propper
-- (budPropModel) man fysisk plukker opp (festes til hånden) og bærer bort til
-- posen. Trykker man "Pakk hasj" uten nok bud+poser i inventaret kommer man
-- ikke lenger enn til en feilmelding - selve buddene spawnes aldri.
local cfg = Config.WeedBench
local stationBusy = {}

local function notifyResult(ok, err)
    if ok then
        lib.notify({ description = ('Du pakket hasjen i %sx pose.'):format(cfg.outputCount), type = 'success' })
    elseif err == 'missing_bud' then
        lib.notify({ description = ('Du trenger %sx %s.'):format(cfg.budCountPerBag, cfg.budItem), type = 'error' })
    elseif err == 'missing_bag' then
        lib.notify({ description = ('Du trenger %sx tomme poser.'):format(cfg.bagCountPerBag), type = 'error' })
    elseif err == 'inventory_full' then
        lib.notify({ description = 'Du har ikke plass til posen.', type = 'error' })
    elseif err == 'too_far' then
        lib.notify({ description = 'Du er ikke ved benken lenger.', type = 'error' })
    else
        lib.notify({ description = 'Klarte ikke å pakke.', type = 'error' })
    end
end

local function runBenchSession(stationIndex, station, tableObj)
    stationBusy[stationIndex] = true

    local bagCoords = GetOffsetFromEntityInWorldCoords(tableObj, 0.0, 0.35, 0.95)
    lib.requestModel(cfg.bagPropModel)
    local bagObj = CreateObjectNoOffset(cfg.bagPropModel, bagCoords.x, bagCoords.y, bagCoords.z, false, false, false)
    FreezeEntityPosition(bagObj, true)
    SetEntityAsMissionEntity(bagObj, true, true)
    SetModelAsNoLongerNeeded(cfg.bagPropModel)

    local buds = {}
    local carried = nil
    local delivered = 0

    local function despawnBud(obj)
        buds[obj] = nil
        exports.ox_target:removeLocalEntity(obj)
        if DoesEntityExist(obj) then DeleteEntity(obj) end
    end

    local function endSession()
        stationBusy[stationIndex] = false
        for obj in pairs(buds) do despawnBud(obj) end
        if DoesEntityExist(carried) then DeleteEntity(carried) end
        exports.ox_target:removeLocalEntity(bagObj)
        if DoesEntityExist(bagObj) then DeleteEntity(bagObj) end
    end

    local function pickupBud(obj)
        if carried then return end

        despawnBud(obj)

        local ped = PlayerPedId()
        FreezeEntityPosition(obj, false)
        SetEntityAsMissionEntity(obj, true, true)
        AttachEntityToEntity(obj, ped, GetPedBoneIndex(ped, cfg.carryBoneId), 0.02, 0.0, 0.0, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
        carried = obj
    end

    local function depositBud()
        if not carried then return end

        DeleteEntity(carried)
        carried = nil
        delivered += 1

        if delivered >= cfg.budCountPerBag then
            endSession()
            local ok, err = lib.callback.await('shift_drugs:server:packWeedBench', false)
            notifyResult(ok, err)
        end
    end

    local function spawnBud()
        local scatter = GetOffsetFromEntityInWorldCoords(tableObj, math.random(-30, 30) / 100, math.random(-30, -5) / 100, 0.95)
        local obj = CreateObjectNoOffset(cfg.budPropModel, scatter.x, scatter.y, scatter.z, false, false, false)
        FreezeEntityPosition(obj, true)
        SetEntityAsMissionEntity(obj, true, true)
        buds[obj] = true

        exports.ox_target:addLocalEntity(obj, {
            {
                name = 'shift_drugs_weedbud_' .. obj,
                label = 'Ta opp bud',
                icon = 'fa-solid fa-hand',
                distance = 2.0,
                canInteract = function() return carried == nil end,
                onSelect = function() pickupBud(obj) end,
            },
        })
    end

    lib.requestModel(cfg.budPropModel)
    for _ = 1, cfg.budCountPerBag do spawnBud() end
    SetModelAsNoLongerNeeded(cfg.budPropModel)

    exports.ox_target:addLocalEntity(bagObj, {
        {
            name = 'shift_drugs_weedbag_deposit',
            label = 'Legg bud i pose',
            icon = 'fa-solid fa-bag-shopping',
            distance = 2.0,
            canInteract = function() return carried ~= nil end,
            onSelect = depositBud,
        },
    })

    CreateThread(function()
        while stationBusy[stationIndex] do
            if #(GetEntityCoords(PlayerPedId()) - station.xyz) > 15.0 then
                endSession()
                lib.notify({ description = 'Du gikk for langt unna benken - pakkingen ble avbrutt.', type = 'error' })
                return
            end
            Wait(1000)
        end
    end)
end

local function tryStartBench(stationIndex, station, tableObj)
    if stationBusy[stationIndex] then
        lib.notify({ description = 'Denne benken er allerede i bruk.', type = 'error' })
        return
    end

    if (exports.ox_inventory:Search('count', cfg.budItem) or 0) < cfg.budCountPerBag then
        lib.alertDialog({
            header = 'Pakkebenk',
            content = ('Du trenger %sx %s for å bruke benken.'):format(cfg.budCountPerBag, cfg.budItem),
            centered = true,
            cancel = false,
        })
        return
    end

    if (exports.ox_inventory:Search('count', cfg.bagItem) or 0) < cfg.bagCountPerBag then
        lib.alertDialog({
            header = 'Pakkebenk',
            content = ('Du trenger %sx tomme poser for å bruke benken.'):format(cfg.bagCountPerBag),
            centered = true,
            cancel = false,
        })
        return
    end

    runBenchSession(stationIndex, station, tableObj)
end

CreateThread(function()
    local model = cfg.propModel
    lib.requestModel(model)

    for i, station in ipairs(cfg.stations) do
        local obj = CreateObject(model, station.x, station.y, station.z, false, false, false)
        SetEntityHeading(obj, station.w or 0.0)
        FreezeEntityPosition(obj, true)
        SetEntityAsMissionEntity(obj, true, true)

        exports.ox_target:addLocalEntity(obj, {
            {
                name = 'shift_drugs_weedbench_' .. i,
                label = 'Pakk hasj',
                icon = 'fa-solid fa-hand-sparkles',
                distance = 2.0,
                onSelect = function()
                    tryStartBench(i, station, obj)
                end,
            },
        })
    end

    SetModelAsNoLongerNeeded(model)
end)
