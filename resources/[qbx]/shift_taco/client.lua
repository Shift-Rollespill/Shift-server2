-- client.lua
---@diagnostic disable: undefined-global
local QBCore = exports['qb-core']:GetCoreObject()

local function notify(text, ntype)
    if lib and lib.notify then
        lib.notify({ title = 'Taco Shop', description = text, type = ntype or 'inform' })
    else
        print('[TacoShop]', text)
    end
end

local function buildIngredientsText(ingredients)
    local t = {}
    for item, count in pairs(ingredients) do
        t[#t+1] = ('%s x%d'):format(item, count)
    end
    return table.concat(t, '\n')
end

-- helper: return heading if vec4 present
local function getHeadingIfExists(coord)
    if coord and coord.w then return coord.w end
    return nil
end

local function applyHeadingIfExists(coord)
    local h = getHeadingIfExists(coord)
    if h then SetEntityHeading(PlayerPedId(), h) end
end

-- wash hands
local function doWashHands()
    applyHeadingIfExists(Config.coords.sink)
    ExecuteCommand("e cleanhands")
    lib.progressBar({ duration = 5000, label = 'Vasker hendene...', useWhileDead = false, canCancel = false, disable = { move = true, combat = true, car = true } })
    ClearPedTasks(PlayerPedId())
    TriggerServerEvent('taco:server:log', GetPlayerServerId(PlayerId()), 'wash_hands')
end

-- open menu
local function openMenu(id, title, station)
    local options = {}
    for key, recipe in pairs(Config.recipes) do
        if recipe.station == station then
            options[#options+1] = {
                title = recipe.label,
                description = buildIngredientsText(recipe.ingredients),
                image = recipe.image,
                event = 'taco:client:selectRecipe',
                args = { recipe = key }
            }
        end
    end
    if #options == 0 then notify('Ingen oppskrifter her.', 'error') return end
    lib.registerContext({ id = id, title = title, options = options })
    lib.showContext(id)
end

-- select recipe
RegisterNetEvent('taco:client:selectRecipe', function(data)
    if not data or not data.recipe then return end
    local recipeKey = data.recipe
    local recipe = Config.recipes[recipeKey]
    if not recipe then return end

    local playerData = QBCore.Functions.GetPlayerData()
    if not playerData or not playerData.job or not playerData.job.onduty or playerData.job.name ~= Config.jobName then
        notify("Du må være på vakt for å jobbe!", "error")
        return
    end

    local input = lib.inputDialog('Hvor mange vil du lage?', { { type = 'number', label = 'Antall', default = 1, min = 1, icon = 'hashtag' } })
    if not input then return end
    local amount = tonumber(input[1]) or 1
    if amount < 1 then return end

    local ok = lib.callback.await('taco:server:checkIngredients', false, recipeKey, amount)
    if not ok then notify("Du har ikke nok ingredienser.", "error") return end

    -- apply heading only (no teleport)
    local stationCoord = Config.coords[recipe.station]
    applyHeadingIfExists(stationCoord)

    for i = 1, amount do
        -- start anim
        if recipe.station == 'drinks' then
            applyHeadingIfExists(Config.coords.drinks)
            ExecuteCommand("e mechanic")
        elseif recipe.station == 'chop' then
            applyHeadingIfExists(Config.coords.chop)
            ExecuteCommand("e uncuff")
        else
            applyHeadingIfExists(Config.coords.grill)
            ExecuteCommand("e bbq")
        end

        -- skill challenge per unit
        local passed = lib.skillCheck({ 'easy', 'easy', 'medium' }, { '1', '2', '3' })
        if not passed then
            notify("Du feilet under prosessen!", "error")
            ClearPedTasks(PlayerPedId())
            return
        end

        local success = lib.progressBar({ duration = recipe.cookTime, label = ('Lager %s (%d/%d)...'):format(recipe.label, i, amount), useWhileDead = false, canCancel = true, disable = { move = true, combat = true, car = true } })
        ClearPedTasks(PlayerPedId())
        if not success then notify("Avbrutt", "error") return end
    end

    TriggerServerEvent('taco:server:attemptCook', recipeKey, amount)
end)

-- update duty (listen to QBCore player loaded / jobchange)
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    -- noop: QBCore handles playerdata; we will read it when needed
end)
RegisterNetEvent('QBCore:Client:OnJobUpdate', function(job)
    if job and job.name == Config.jobName then
        local on = job.onduty and true or false
        if on then notify('Du er nå på vakt', 'inform') else notify('Du gikk av vakt', 'inform') end
    end
end)

-- client triggers for opening (backup)
RegisterNetEvent('taco:client:openStorage', function()
    exports.ox_inventory:openInventory('stash', { id = Config.storageName })
end)
RegisterNetEvent('taco:client:openTray', function(trayId)
    exports.ox_inventory:openInventory('stash', { id = trayId })
end)

-- setup targets
local function setupTargets()
    local jobOnlyTargets = {
        { coords = Config.coords.grill, label = 'Steke / Grill', icon = 'fa-fire', action = function() openMenu('taco_grill', 'Steke/stasjon', 'grill') end },
        { coords = Config.coords.chop, label = 'Kutte', icon = 'fa-utensil-knife', action = function() openMenu('taco_chop', 'Kuttebord', 'chop') end },
        { coords = Config.coords.drinks, label = 'Drikkestasjon', icon = 'fa-glass-water', action = function() openMenu('taco_drinks', 'Drikker', 'drinks') end },
        { coords = Config.coords.sink, label = 'Vask hender', icon = 'fa-hand-holding-water', action = doWashHands },
        { coords = Config.coords.storage, label = 'Åpne lagring', icon = 'fa-boxes-stacked', action = function() TriggerServerEvent('taco:server:openStorage') end },
        { coords = Config.coords.duty, label = 'Gå på / av vakt', icon = 'fa-user-clock', action = function() TriggerServerEvent('taco:server:toggleDuty') end },
        { coords = Config.coords.boss, label = 'Sjefsmeny', icon = 'fa-briefcase', action = function() TriggerEvent('qb-bossmenu:client:OpenMenu') end },
    }

    for _, t in ipairs(jobOnlyTargets) do
        exports.ox_target:addBoxZone({
            coords = t.coords,
            size = vec3(1.0, 1.0, 1.0),
            options = {
                {
                    name = 'taco_' .. t.label,
                    icon = 'fa-solid ' .. t.icon,
                    label = t.label,
                    onSelect = t.action,
                    groups = { [Config.jobName] = 0 }
                }
            }
        })
    end

    for _, tray in ipairs(Config.trays or {}) do
        exports.ox_target:addBoxZone({
            coords = tray.coords,
            size = vec3(0.8, 0.8, 1.0),
            options = {
                {
                    name = tray.id,
                    icon = 'fa-solid fa-tray',
                    label = tray.label,
                    onSelect = function() TriggerServerEvent('taco:server:openTray', tray.id) end
                }
            }
        })
    end
end

-- blip
local function setupBlips()
    local blip = AddBlipForCoord(Config.coords.shop)
    SetBlipSprite(blip, 489)
    SetBlipScale(blip, 0.8)
    SetBlipColour(blip, 46)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Taco Shop")
    EndTextCommandSetBlipName(blip)
end

CreateThread(function()
    Wait(1000)
    setupTargets()
    setupBlips()
end)
