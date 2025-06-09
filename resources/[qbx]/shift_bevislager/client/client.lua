local function getPlayerGroups()
    local player = exports.qbx_core:GetPlayerData()
    local groupList = {}

    if player then
        if player.job and player.job.name and player.job.name ~= "unemployed" then
            table.insert(groupList, player.job.name)
        end

        if player.gang and player.gang.name and player.gang.name ~= "unganged" then
            table.insert(groupList, player.gang.name)
        end
    end

    return groupList
end

local function hasGroup(allowedGroups, playerGroups)
    for _, group in ipairs(playerGroups) do
        for _, allowed in ipairs(allowedGroups) do
            if group == allowed then return true end
        end
    end
    return false
end

local function openContextMenu(lockerName)
    lib.registerContext({
        id = 'shift_bevislager_menu_' .. lockerName,
        title = "Bevislager",
        options = {
            {
                title = 'Opprett nytt lager',
                description = 'Opprett et nytt bevislager for en arrestert person',
                icon = 'fa-solid fa-folder-plus',
                onSelect = function()
                    local input = lib.inputDialog('Opprett nytt lager', { 'Skriv inn navnet på den arresterte personen' })
                    if input and input[1] then
                        TriggerServerEvent('shift_bevislager:create', lockerName, input[1])
                    end
                end
            },
            {
                title = 'Søk etter et lager',
                description = 'Søk etter et bevislager etter navn',
                icon = 'fa-solid fa-search',
                onSelect = function()
                    local input = lib.inputDialog('Søk etter et lager', { 'Skriv inn navnet på den arresterte personen' })
                    if input and input[1] then
                        TriggerServerEvent('shift_bevislager:search', lockerName, input[1])
                    end
                end
            },
            {
                title = 'Vis alle lagre',
                description = 'Vis en liste over alle opprettede lagre',
                icon = 'fa-solid fa-list',
                onSelect = function()
                    TriggerServerEvent('shift_bevislager:showAll', lockerName)
                end
            }
        }
    })
    lib.showContext('shift_bevislager_menu_' .. lockerName)
end

RegisterNetEvent('shift_bevislager:openMenu', function(lockerName, lockers)
    local options = {
        {
            title = 'Tilbake',
            icon = 'fa-solid fa-arrow-left',
            onSelect = function() openContextMenu(lockerName) end
        }
    }

    for _, locker in ipairs(lockers) do
        table.insert(options, {
            title = locker.name,
            description = 'Åpne lageret for ' .. locker.name,
            onSelect = function()
                TriggerServerEvent('shift_bevislager:search', lockerName, locker.name)
            end
        })
    end

    lib.registerContext({
        id = 'shift_bevislager_list_' .. lockerName,
        title = 'Velg et lager',
        description = 'Velg et lager du vil åpne',
        options = options
    })
    lib.showContext('shift_bevislager_list_' .. lockerName)
end)

RegisterNetEvent('shift_bevislager:openClearMenu', function(lockerName, lockers)
    local options = {
        {
            title = 'Tilbake',
            icon = 'fa-solid fa-arrow-left',
            onSelect = function() openContextMenu(lockerName) end
        }
    }

    for _, locker in ipairs(lockers) do
        table.insert(options, {
            title = locker.name,
            description = 'Velg et lager du vil tømme ' .. locker.name,
            icon = 'fa-solid fa-trash',
            onSelect = function()
                TriggerServerEvent('shift_bevislager:confirmClear', lockerName, locker.stash_name)
            end
        })
    end

    lib.registerContext({
        id = 'shift_bevislager_clear_' .. lockerName,
        title = 'Tøm lager',
        options = options
    })
    lib.showContext('shift_bevislager_clear_' .. lockerName)
end)

RegisterNetEvent('shift_bevislager:confirmClear', function(lockerName, stashName)
    local confirmed = lib.alertDialog({
        header = 'Tøm lager',
        content = 'Du er i ferd med å tømme et lager. Er du sikker på at du vil gjøre dette?',
        centered = true,
        cancel = true,
        size = 'md',
        labels = { cancel = 'Avbryt', confirm = 'Bekreft' }
    })

    if confirmed == 'confirm' then
        TriggerServerEvent('shift_bevislager:clear', lockerName, stashName)
    end
end)

RegisterNetEvent('shift_bevislager:openDeleteMenu', function(lockerName, lockers)
    local options = {
        {
            title = 'Tilbake',
            icon = 'fa-solid fa-arrow-left',
            onSelect = function() openContextMenu(lockerName) end
        }
    }

    for _, locker in ipairs(lockers) do
        table.insert(options, {
            title = locker.name,
            description = 'Velg et lager du vil slette ' .. locker.name,
            icon = 'fa-solid fa-triangle-exclamation',
            onSelect = function()
                TriggerServerEvent('shift_bevislager:confirmDelete', lockerName, locker.stash_name)
            end
        })
    end

    lib.registerContext({
        id = 'shift_bevislager_delete_' .. lockerName,
        title = 'Slett lager',
        options = options
    })
    lib.showContext('shift_bevislager_delete_' .. lockerName)
end)

RegisterNetEvent('shift_bevislager:confirmDelete', function(lockerName, stashName)
    local confirmed = lib.alertDialog({
        header = 'Slett lager',
        content = 'Du er i ferd med å slette et lager. Er du sikker på at du vil fortsette?',
        centered = true,
        cancel = true,
        size = 'md',
        labels = { cancel = 'Avbryt', confirm = 'Bekreft' }
    })

    if confirmed == 'confirm' then
        TriggerServerEvent('shift_bevislager:delete', lockerName, stashName)
    end
end)

local stashZones = {}

local function createStashZones()
    for name, locker in pairs(Config.EvidenceLockers) do
        if not stashZones[name] then
      if Config.Interact == "ox_target" then
        stashZones[name] = exports.ox_target:addBoxZone({
          coords = locker.coords,
          size = vec3(locker.length or 1.0, locker.width or 1.0, (locker.maxZ and locker.minZ) and (locker.maxZ - locker.minZ) or 1.0),
          rotation = locker.heading or 0.0,
          minZ = locker.minZ,
          maxZ = locker.maxZ,
          debug = false,
                    options = {
                        {
                            label = 'Åpne bevislager',
                            icon = 'fa-solid fa-archive',
                            onSelect = function()
                                openContextMenu(name)
                            end,
                            canInteract = function()
    local groups = getPlayerGroups()
    return hasGroup(locker.groups, groups)
                            end
                        }
                    }
                })
            end
        end
    end
end

local function removeStashZones()
    for name, zone in pairs(stashZones) do
        if Config.Interact == "ox_target" then
            exports.ox_target:removeZone(zone)
        end
        stashZones[name] = nil
    end
end

CreateThread(function()
    while true do
        local playerCoords = GetEntityCoords(PlayerPedId())
        local nearby = false
        for name, locker in pairs(Config.EvidenceLockers) do
            if #(playerCoords - locker.coords) < 50 then
                nearby = true
                break
            end
        end

        if nearby then
            createStashZones()
        else
            removeStashZones()
        end

        Wait(7500)
    end
end)
