AddEventHandler('onResourceStart', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end

    MySQL.query([[
        CREATE TABLE IF NOT EXISTS police_lockers (
            id INT AUTO_INCREMENT PRIMARY KEY,
            name VARCHAR(255) NOT NULL,
            stash_name VARCHAR(255) NOT NULL UNIQUE,
            locker VARCHAR(50) NOT NULL
        );
    ]], {}, function()
        print('[shift_bevislager] Tabell "police_lockers" er klar.')

        MySQL.query('SELECT stash_name, name, locker FROM police_lockers', {}, function(results)
            if results and #results > 0 then
                for _, stash in ipairs(results) do
                    local locker = Config.EvidenceLockers[stash.locker]
                    local slots = locker and locker.stashSlots or 20
                    local weight = locker and locker.stashWeight or 500000
                    exports.ox_inventory:RegisterStash(stash.stash_name, stash.name, slots, weight, false)
                end
            end
        end)
    end)
end)

local function generateStashName(name)
    local cleanedName = name:gsub("%s+", "_"):gsub("[^%w_]", ""):lower()
    return 'police_locker_' .. cleanedName
end

local function getPlayerJobAndGrade(source)
    local player = exports.qbx_core:GetPlayer(source)
    if not player or not player.PlayerData then return nil, 0 end
    local job = player.PlayerData.job and player.PlayerData.job.name or nil
    local grade = player.PlayerData.job and (player.PlayerData.job.grade.level or player.PlayerData.job.grade) or 0
    return job, grade
end

local function hasJob(jobs, playerJob)
    for _, job in ipairs(jobs or {}) do
        if job == playerJob then return true end
    end
    return false
end

local playerCooldowns = {}

RegisterNetEvent('shift_bevislager:create')
AddEventHandler('shift_bevislager:create', function(lockerName, name)
    local src = source
    local job, grade = getPlayerJobAndGrade(src)
    local locker = Config.EvidenceLockers[lockerName]
    if not locker or not hasJob(locker.groups, job) then
        TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Du har ikke tilgang.' })
        return
    end

    local stashName = generateStashName(name)

    if playerCooldowns[src] and (os.time() - playerCooldowns[src]) < 10 then
        TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Vent litt før du prøver igjen.' })
        return
    end

    playerCooldowns[src] = os.time()

    if #stashName < 5 or #stashName > 50 then
        TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Ugyldig navn. Mellom 5 og 50 tegn.' })
        return
    end

    MySQL.scalar('SELECT stash_name FROM police_lockers WHERE stash_name = ?', { stashName }, function(result)
        if result then
            TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Bevislageret eksisterer allerede.' })
        else
            MySQL.insert('INSERT INTO police_lockers (name, stash_name, locker) VALUES (?, ?, ?)', { name, stashName, lockerName }, function()
                exports.ox_inventory:RegisterStash(stashName, name, locker.stashSlots, locker.stashWeight, false)
                TriggerClientEvent('ox_lib:notify', src, { type = 'success', description = 'Opprettet bevislager: ' .. name })
            end)
        end
    end)
end)

RegisterNetEvent('shift_bevislager:search')
AddEventHandler('shift_bevislager:search', function(lockerName, name)
    local src = source
    local job, grade = getPlayerJobAndGrade(src)
    local locker = Config.EvidenceLockers[lockerName]
    if not locker or not hasJob(locker.groups, job) then
        TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Du har ikke tilgang.' })
        return
    end

    local stashName = generateStashName(name)

    MySQL.scalar('SELECT stash_name FROM police_lockers WHERE stash_name = ? AND locker = ?', { stashName, lockerName }, function(result)
        if result then
            TriggerClientEvent('ox_inventory:openInventory', src, 'stash', stashName)
        else
            TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Bevislager ikke funnet.' })
        end
    end)
end)

RegisterNetEvent('shift_bevislager:showAll')
AddEventHandler('shift_bevislager:showAll', function(lockerName)
    local src = source
    local job, grade = getPlayerJobAndGrade(src)
    local locker = Config.EvidenceLockers[lockerName]
    if not locker or not hasJob(locker.groups, job) then
        TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Du har ikke tilgang.' })
        return
    end

    MySQL.query('SELECT name, stash_name FROM police_lockers WHERE locker = ?', { lockerName }, function(results)
        if #results > 0 then
            TriggerClientEvent('shift_bevislager:openMenu', src, lockerName, results)
        else
            TriggerClientEvent('ox_lib:notify', src, { type = 'info', description = 'Ingen bevislagre funnet.' })
        end
    end)
end)

RegisterNetEvent('shift_bevislager:clearMenu')
AddEventHandler('shift_bevislager:clearMenu', function(lockerName)
    local src = source
    local job, grade = getPlayerJobAndGrade(src)
    local locker = Config.EvidenceLockers[lockerName]
    if not locker or not hasJob(locker.groups, job) then
        TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Du har ikke tilgang.' })
        return
    end
    if grade < locker.clearRank then
        TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Du har ikke høy nok rang.' })
        return
    end

    MySQL.query('SELECT name, stash_name FROM police_lockers WHERE locker = ?', { lockerName }, function(results)
        if #results > 0 then
            TriggerClientEvent('shift_bevislager:openClearMenu', src, lockerName, results)
        else
            TriggerClientEvent('ox_lib:notify', src, { type = 'info', description = 'Ingen bevislagre funnet.' })
        end
    end)
end)

RegisterNetEvent('shift_bevislager:confirmClear')
AddEventHandler('shift_bevislager:confirmClear', function(lockerName, stashName)
    local src = source
    local job, grade = getPlayerJobAndGrade(src)
    local locker = Config.EvidenceLockers[lockerName]
    if not locker or not hasJob(locker.groups, job) then
        TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Du har ikke tilgang.' })
        return
    end
    if grade < locker.clearRank then
        TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Du har ikke høy nok rang.' })
        return
    end

    TriggerClientEvent('shift_bevislager:confirmClear', src, lockerName, stashName)
end)

RegisterNetEvent('shift_bevislager:clear')
AddEventHandler('shift_bevislager:clear', function(lockerName, stashName)
    local src = source
    local job, grade = getPlayerJobAndGrade(src)
    local locker = Config.EvidenceLockers[lockerName]
    if not locker or not hasJob(locker.groups, job) then
        TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Du har ikke tilgang.' })
        return
    end
    if grade < locker.clearRank then
        TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Du har ikke høy nok rang.' })
        return
    end

    exports.ox_inventory:ClearInventory(stashName)
    TriggerClientEvent('ox_lib:notify', src, { type = 'success', description = 'Bevislager tømt.' })
end)

RegisterNetEvent('shift_bevislager:deleteMenu')
AddEventHandler('shift_bevislager:deleteMenu', function(lockerName)
    local src = source
    local job, grade = getPlayerJobAndGrade(src)
    local locker = Config.EvidenceLockers[lockerName]
    if not locker or not hasJob(locker.groups, job) then
        TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Du har ikke tilgang.' })
        return
    end
    if grade < locker.deleteRank then
        TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Du har ikke høy nok rang.' })
        return
    end

    MySQL.query('SELECT name, stash_name FROM police_lockers WHERE locker = ?', { lockerName }, function(results)
        if #results > 0 then
            TriggerClientEvent('shift_bevislager:openDeleteMenu', src, lockerName, results)
        else
            TriggerClientEvent('ox_lib:notify', src, { type = 'info', description = 'Ingen bevislagre funnet.' })
        end
    end)
end)

RegisterNetEvent('shift_bevislager:confirmDelete')
AddEventHandler('shift_bevislager:confirmDelete', function(lockerName, stashName)
    local src = source
    local job, grade = getPlayerJobAndGrade(src)
    local locker = Config.EvidenceLockers[lockerName]
    if not locker or not hasJob(locker.groups, job) then
        TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Du har ikke tilgang.' })
        return
    end
    if grade < locker.deleteRank then
        TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Du har ikke høy nok rang.' })
        return
    end

    TriggerClientEvent('shift_bevislager:confirmDelete', src, lockerName, stashName)
end)

RegisterNetEvent('shift_bevislager:delete')
AddEventHandler('shift_bevislager:delete', function(lockerName, stashName)
    local src = source
    local job, grade = getPlayerJobAndGrade(src)
    local locker = Config.EvidenceLockers[lockerName]
    if not locker or not hasJob(locker.groups, job) then
        TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Du har ikke tilgang.' })
        return
    end
    if grade < locker.deleteRank then
        TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Du har ikke høy nok rang.' })
        return
    end

    MySQL.execute('DELETE FROM police_lockers WHERE stash_name = ? AND locker = ?', { stashName, lockerName }, function(affected)
        if affected > 0 then
            exports.ox_inventory:ClearInventory(stashName)
            TriggerClientEvent('ox_lib:notify', src, { type = 'success', description = 'Bevislager slettet.' })
        else
            TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Bevislager ikke funnet.' })
        end
    end)
end)
