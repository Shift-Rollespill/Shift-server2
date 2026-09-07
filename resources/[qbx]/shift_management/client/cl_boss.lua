local QBCore = exports['qb-core']:GetCoreObject()
local PlayerJob = QBCore.Functions.GetPlayerData().job
local menuOpen = false
local shownBossMenu = false
local DynamicMenuItems = {}

-- UTIL

local function CloseMenuFull()
    if not menuOpen then return end
    menuOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    exports['qb-core']:HideText()
    shownBossMenu = false
end

--- Normaliserer et dynamisk meny-element (qb-menu-format ELLER ox_lib-context-format)
--- til det flate formatet NUI-en forstår.
local function normalizeMenuItem(item)
    local params = item.params or {}
    return {
        label = item.header or item.title or '',
        description = item.txt or item.description or '',
        icon = item.icon,
        event = params.event or item.event,
        args = params.args or item.args,
        isServer = params.isServer == true,
    }
end

local function AddBossMenuItem(data, id)
    local menuID = id or (#DynamicMenuItems + 1)
    DynamicMenuItems[menuID] = deepcopy(data)
    return menuID
end

exports('AddBossMenuItem', AddBossMenuItem)

local function RemoveBossMenuItem(id)
    DynamicMenuItems[id] = nil
end

exports('RemoveBossMenuItem', RemoveBossMenuItem)

AddEventHandler('onResourceStart', function(resource)
    if resource == GetCurrentResourceName() then
        PlayerJob = QBCore.Functions.GetPlayerData().job
    end
end)

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    PlayerJob = QBCore.Functions.GetPlayerData().job
end)

RegisterNetEvent('QBCore:Client:OnJobUpdate', function(JobInfo)
    PlayerJob = JobInfo
    if menuOpen then
        SendNUIMessage({ action = 'job', job = PlayerJob })
    end
end)

-- Toast fra shift_bilkjop (kjøretøy-tilgang lagret/feilet) videresendes til vårt NUI
RegisterNetEvent('shift_bilkjop:notify', function(message, notifyType)
    if not menuOpen then return end
    SendNUIMessage({ action = 'toast', message = message, toastType = notifyType })
end)

-- ÅPNE/LUKK

RegisterNetEvent('qb-bossmenu:client:OpenMenu', function()
    -- Frisk lokal PlayerData i stedet for den bufrede PlayerJob-variabelen, i tilfelle den
    -- ikke har rukket å oppdateres ennå (f.eks. rett etter en gradsendring).
    PlayerJob = QBCore.Functions.GetPlayerData().job
    if not PlayerJob.name or not PlayerJob.isboss then return end

    -- Autoritativ server-sjekk før menyen faktisk åpnes — klienten skal aldri kunne
    -- tvinge menyen opp basert på lokal (ev. utdatert) state alene.
    QBCore.Functions.TriggerCallback('shift_management:server:canOpenBossMenu', function(allowed)
        if not allowed then return end
        OpenBossMenuNUI()
    end)
end)

function OpenBossMenuNUI()
    menuOpen = true
    SetNuiFocus(true, true)

    local dynamicItems = {}
    for _, item in pairs(DynamicMenuItems) do
        dynamicItems[#dynamicItems + 1] = normalizeMenuItem(item)
    end

    local PlayerData = QBCore.Functions.GetPlayerData()
    local charinfo = PlayerData.charinfo
    SendNUIMessage({
        action = 'open',
        job = PlayerJob,
        name = charinfo and (charinfo.firstname .. ' ' .. charinfo.lastname) or '',
        citizenid = PlayerData.citizenid,
        isPolice = PlayerJob.name == 'police',
        dynamicItems = dynamicItems,
    })
end

RegisterNUICallback('close', function(_, cb)
    CloseMenuFull()
    cb('ok')
end)

RegisterNUICallback('openStash', function(_, cb)
    TriggerServerEvent('qb-bossmenu:server:RegisterStash', string.format('boss_%s', PlayerJob.name))
    exports.ox_inventory:openInventory('stash', string.format('boss_%s', PlayerJob.name))
    cb('ok')
end)

RegisterNUICallback('openWardrobe', function(_, cb)
    TriggerEvent('qb-clothing:client:openOutfitMenu')
    cb('ok')
end)

RegisterNUICallback('triggerDynamicItem', function(data, cb)
    if not data.event then
        cb('error')
        return
    end

    if data.isServer then
        TriggerServerEvent(data.event, data.args)
    else
        TriggerEvent(data.event, data.args)
    end

    cb('ok')
end)

-- ANSATTE

RegisterNUICallback('getEmployees', function(_, cb)
    QBCore.Functions.TriggerCallback('qb-bossmenu:server:GetEmployees', function(employees)
        cb(employees or {})
    end, PlayerJob.name)
end)

RegisterNUICallback('getNearbyPlayers', function(_, cb)
    QBCore.Functions.TriggerCallback('qb-bossmenu:getplayers', function(players)
        cb(players or {})
    end)
end)

RegisterNUICallback('getGrades', function(_, cb)
    QBCore.Functions.TriggerCallback('qb-bossmenu:server:GetGrades', function(grades)
        cb(grades or {})
    end)
end)

RegisterNUICallback('hireEmployee', function(data, cb)
    TriggerServerEvent('qb-bossmenu:server:HireEmployee', tonumber(data.source), tonumber(data.grade))
    cb('ok')
end)

RegisterNUICallback('fireEmployee', function(data, cb)
    TriggerServerEvent('qb-bossmenu:server:FireEmployee', data.citizenid)
    cb('ok')
end)

RegisterNUICallback('promoteEmployee', function(data, cb)
    TriggerServerEvent('qb-bossmenu:server:GradeUpdate', {
        cid = data.citizenid,
        grade = tonumber(data.grade),
        gradename = data.gradename,
    })
    cb('ok')
end)

RegisterNUICallback('giveBonus', function(data, cb)
    QBCore.Functions.TriggerCallback('shift_management:server:giveBonus', function(result)
        cb(result)
    end, data.citizenid, tonumber(data.amount))
end)

RegisterNUICallback('getDutyStats', function(data, cb)
    QBCore.Functions.TriggerCallback('shift_management:server:getDutyStats', function(result)
        cb(result)
    end, data.citizenid)
end)

RegisterNUICallback('getDutyAverage', function(data, cb)
    QBCore.Functions.TriggerCallback('shift_management:server:getDutyAverage', function(result)
        cb(result)
    end, data.citizenids)
end)

-- DASHBOARD / ØKONOMI

RegisterNUICallback('getDashboard', function(_, cb)
    QBCore.Functions.TriggerCallback('shift_management:server:getDashboard', function(result)
        cb(result)
    end)
end)

RegisterNUICallback('getTransactions', function(data, cb)
    QBCore.Functions.TriggerCallback('shift_management:server:getTransactions', function(result)
        cb(result)
    end, tonumber(data.page) or 1)
end)

RegisterNUICallback('depositSociety', function(data, cb)
    QBCore.Functions.TriggerCallback('shift_management:server:depositSociety', function(result)
        cb(result)
    end, tonumber(data.amount))
end)

RegisterNUICallback('withdrawSociety', function(data, cb)
    QBCore.Functions.TriggerCallback('shift_management:server:withdrawSociety', function(result)
        cb(result)
    end, tonumber(data.amount))
end)

RegisterNUICallback('announcement', function(data, cb)
    TriggerServerEvent('shift_management:server:announcement', tostring(data.message or ''))
    cb('ok')
end)

-- JOBBSØKNADER (eies av sander-nav)

RegisterNUICallback('getApplications', function(_, cb)
    QBCore.Functions.TriggerCallback('jobApp:server:getApplicationsForJob', function(result)
        cb(result or {})
    end, PlayerJob.name)
end)

RegisterNUICallback('setApplicationStatus', function(data, cb)
    TriggerServerEvent('jobApp:server:setStatus', tonumber(data.id), data.status, data.reason)
    cb('ok')
end)

RegisterNUICallback('setApplicationNotes', function(data, cb)
    TriggerServerEvent('jobApp:server:setNotes', tonumber(data.id), tostring(data.notes or ''))
    cb('ok')
end)

-- KJØRETØY (kun politi — snakker direkte med shift_bilkjop sin egen backend)

RegisterNUICallback('vehicleGetCategories', function(_, cb)
    QBCore.Functions.TriggerCallback('shift_bilkjop:getAssignableCategories', function(result)
        cb(result or {})
    end)
end)

RegisterNUICallback('vehicleGetAccessContext', function(_, cb)
    QBCore.Functions.TriggerCallback('shift_bilkjop:getAccessContext', function(result)
        cb(result)
    end)
end)

RegisterNUICallback('vehicleSearchPlayers', function(data, cb)
    QBCore.Functions.TriggerCallback('shift_bilkjop:searchPlayers', function(result)
        cb(result or {})
    end, tostring(data.query or ''))
end)

RegisterNUICallback('vehicleSavePlayerAccess', function(data, cb)
    TriggerServerEvent('shift_bilkjop:savePlayerAccess', data.target, data.categories)
    cb('ok')
end)

RegisterNUICallback('vehicleSaveVehicleAccess', function(data, cb)
    TriggerServerEvent('shift_bilkjop:saveVehicleAccess', data.target, data.vehicles)
    cb('ok')
end)

RegisterNUICallback('vehicleSaveDepartmentAdmins', function(data, cb)
    TriggerServerEvent('shift_bilkjop:saveDepartmentAdmins', data.target, data.departments)
    cb('ok')
end)

RegisterNUICallback('vehicleSaveDepartmentAccess', function(data, cb)
    TriggerServerEvent('shift_bilkjop:saveDepartmentAccess', data.target, data.departments)
    cb('ok')
end)

-- MAIN THREAD (uendret trigger-logikk, bare NUI i stedet for qb-menu)

CreateThread(function()
    if Config.UseTarget then
        for job, zones in pairs(Config.BossMenus) do
            for index, coords in ipairs(zones) do
                local zoneName = job .. '_bossmenu_' .. index
                exports.ox_target:addBoxZone({
                    coords = coords,
                    size = vec3(0.5, 0.5, 2.0),
                    rotation = 0.0,
                    debug = false,
                    options = {
                        {
                            name = zoneName,
                            event = 'qb-bossmenu:client:OpenMenu',
                            icon = 'fas fa-sign-in-alt',
                            label = Lang:t('target.label'),
                            type = 'client',
                            canInteract = function(entity, distance, coords)
                                local currentJob = QBCore.Functions.GetPlayerData().job
                                return currentJob and job == currentJob.name and currentJob.isboss == true
                            end,
                        }
                    }
                })
            end
        end
    else
        while true do
            local wait = 2500
            local inRangeBoss = false
            local nearBossmenu = false
            local menus = PlayerJob and PlayerJob.isboss and Config.BossMenus[PlayerJob.name]
            if menus then
                local pos = GetEntityCoords(PlayerPedId())
                for _, coords in ipairs(menus) do
                    if #(pos - coords) < 5.0 then
                        wait = 0
                        inRangeBoss = true
                        if #(pos - coords) <= 1.5 then
                            nearBossmenu = true
                            if not shownBossMenu then
                                exports['qb-core']:DrawText(Lang:t('drawtext.label'), 'left')
                                shownBossMenu = true
                            end
                            if IsControlJustReleased(0, 38) then
                                exports['qb-core']:HideText()
                                TriggerEvent('qb-bossmenu:client:OpenMenu')
                            end
                        end

                        if not nearBossmenu and shownBossMenu then
                            exports['qb-core']:HideText()
                            shownBossMenu = false
                        end
                    end
                end
                if not inRangeBoss then
                    wait = 1500
                    if shownBossMenu then
                        exports['qb-core']:HideText()
                        shownBossMenu = false
                    end
                end
            end
            Wait(wait)
        end
    end
end)
