-- Kobling mot ox_doorlock. ALDRI rediger ox_doorlock sine egne filer - all integrasjon skjer
-- via exports.ox_doorlock:registerHook('doorAuthorization', ...), som lar oss GODKJENNE tilgang
-- pa dorer ox_doorlock ellers ikke ville apnet (den kan ikke overstyre en godkjenning fra dorens
-- egne characters/groups/items/passcode - se README/plan for detaljer). Kortdorer MA derfor
-- opprettes i ox_doorlock UTEN characters/groups/items/passcode/lockpick satt, ellers kan de
-- omgas uavhengig av kortstatus.

local DoorRequirements = {} -- [doorlockId] = { {doorlock_id, department, min_access_level, required_permission, label}, ... }

--- Delt hjelpefunksjon (global, brukt ogsa av server/callbacks.lua): oxmysql returnerer
--- JSON-kolonner som rastekst, ikke automatisk dekodet - denne haandterer begge tilfeller
--- defensivt.
---@param value string|table?
---@return string[]
function DecodePermissions(value)
    if type(value) == 'table' then return value end
    if type(value) ~= 'string' or value == '' then return {} end

    local ok, decoded = pcall(json.decode, value)
    if ok and type(decoded) == 'table' then return decoded end

    return {}
end

local function permissionListContains(list, permission)
    for i = 1, #list do
        if list[i] == permission then return true end
    end

    return false
end

local function loadDoorRequirements()
    local fresh = {}
    local rows = MySQL.query.await('SELECT * FROM shift_accesscard_doors') or {}

    for _, row in ipairs(rows) do
        fresh[row.doorlock_id] = fresh[row.doorlock_id] or {}
        table.insert(fresh[row.doorlock_id], row)
    end

    DoorRequirements = fresh
end

--- Finner et gyldig, fysisk kort spilleren har pa seg som tilfredsstiller ett av dorens krav.
--- Databasen (via GetCardBySerial) er alltid fasit - item-metadata brukes kun til a vite hvilket
--- serienummer som skal sjekkes.
---@param src number
---@param citizenid string
---@param requirements table[] rader fra shift_accesscard_doors for denne doren
---@return table? card
function FindUsableCardForDoor(src, citizenid, requirements)
    local items = exports.ox_inventory:Search(src, 'slots', 'access_card') or {}

    for _, item in pairs(items) do
        local serial = item.metadata and item.metadata.serial

        if serial then
            local row = GetCardBySerial(serial)

            if row and row.status == 'active' then
                for _, req in ipairs(requirements) do
                    local departmentOk = row.department == req.department
                    local levelOk = row.access_level >= req.min_access_level
                    local permissionOk = not req.required_permission or permissionListContains(DecodePermissions(row.permissions), req.required_permission)
                    local ownerOk = not Config.StrictCardOwner or row.owner_citizenid == citizenid

                    if departmentOk and levelOk and permissionOk and ownerOk then
                        return row
                    end
                end
            end
        end
    end

    return nil
end

--- Skriver/oppdaterer et dor-krav og laster cachen pa nytt umiddelbart. Delt av chat-kommandoen
--- og den interaktive "naermeste dor"-menyen (client/menu.lua sin openDoorAdminMenu).
local function setDoorRequirement(doorlockId, department, minLevel, permission, label)
    MySQL.update.await([[
        INSERT INTO shift_accesscard_doors (doorlock_id, department, min_access_level, required_permission, label)
        VALUES (?, ?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE min_access_level = VALUES(min_access_level), required_permission = VALUES(required_permission), label = VALUES(label)
    ]], { doorlockId, department, minLevel, permission, label })

    loadDoorRequirements()
end

local function removeDoorRequirement(doorlockId, department)
    MySQL.update.await('DELETE FROM shift_accesscard_doors WHERE doorlock_id = ? AND department = ?', { doorlockId, department })
    loadDoorRequirements()
end

RegisterCommand('accesscard', function(source, args)
    if source == 0 then
        print('^1[shift_accesscard]^7 /accesscard kan kun brukes in-game (redigering skjer da mot databasen med tilgangskontroll). Bruk heller "Administrer dorer" i adgangskort-menyen for en enklere, veiledet flyt.')
        return
    end

    local actor = exports.qbx_core:GetPlayer(source)
    if not actor or not CanManageCards(actor) then
        TriggerClientEvent('ox_lib:notify', source, { title = 'Adgangskort', description = 'Du har ikke rettigheter til dette.', type = 'error' })
        return
    end

    local sub = args[1]

    if sub == 'adddoor' then
        local doorlockId = tonumber(args[2])
        local department = args[3]
        local minLevel = tonumber(args[4]) or 1
        local permission = args[5]

        if not doorlockId or not department or not Config.Departments[department] then
            TriggerClientEvent('ox_lib:notify', source, { title = 'Adgangskort', description = 'Bruk: /accesscard adddoor <doorlockId> <department> <minLevel> [permission]', type = 'error' })
            return
        end

        setDoorRequirement(doorlockId, department, minLevel, permission, ('Dor #%s'):format(doorlockId))

        TriggerClientEvent('ox_lib:notify', source, {
            title = 'Adgangskort',
            description = ('Dor %s krever na %s (niva %s%s).'):format(doorlockId, department, minLevel, permission and (', ' .. permission) or ''),
            type = 'success',
        })
    elseif sub == 'removedoor' then
        local doorlockId = tonumber(args[2])
        local department = args[3]

        if not doorlockId or not department then
            TriggerClientEvent('ox_lib:notify', source, { title = 'Adgangskort', description = 'Bruk: /accesscard removedoor <doorlockId> <department>', type = 'error' })
            return
        end

        removeDoorRequirement(doorlockId, department)

        TriggerClientEvent('ox_lib:notify', source, { title = 'Adgangskort', description = ('Krav fjernet fra dor %s.'):format(doorlockId), type = 'success' })
    else
        TriggerClientEvent('ox_lib:notify', source, { title = 'Adgangskort', description = 'Bruk: /accesscard adddoor|removedoor ... (eller "Administrer dorer" i menyen)', type = 'inform' })
    end
end, false)

--- Flagger om en ox_doorlock-dor har krav satt (characters/groups/items) som vil GJORE HOOKEN
--- VIRKNINGSLOS (se toppen av filen) - den vanligste feilen ved manuelt oppsett. passcode/
--- lockpick eksponeres dessverre ikke av ox_doorlock sin getAllDoors(), sa de ma sjekkes
--- manuelt i /doorlock UI-et om noe fortsatt virker feil selv uten disse flagget.
local function doorHasConflict(door)
    return (door.characters and #door.characters > 0)
        or (door.groups and next(door.groups) ~= nil)
        or (door.items and #door.items > 0)
        or false
end

--- Finner naermeste ox_doorlock-dor til spilleren (nyttig hvis admin faktisk star ved doren).
lib.callback.register('shift_accesscard:findNearestDoor', function(source)
    if GetResourceState('ox_doorlock') ~= 'started' then
        return { ok = false, message = 'ox_doorlock er ikke startet.' }
    end

    local actor = exports.qbx_core:GetPlayer(source)
    if not actor or not CanManageCards(actor) then
        return { ok = false, message = 'Du har ikke rettigheter til dette.' }
    end

    local playerCoords = GetEntityCoords(GetPlayerPed(source))
    local doors = exports.ox_doorlock:getAllDoors() or {}

    local closest, closestDist
    for _, door in pairs(doors) do
        if door.coords then
            local dist = #(playerCoords - vector3(door.coords.x, door.coords.y, door.coords.z))
            if not closestDist or dist < closestDist then
                closest, closestDist = door, dist
            end
        end
    end

    if not closest or closestDist > 10.0 then
        return { ok = false, message = 'Fant ingen ox_doorlock-dor i naerheten (innen 10m). Opprett en forst med /doorlock.' }
    end

    return {
        ok = true,
        id = closest.id,
        name = closest.name,
        distance = closestDist,
        existing = DoorRequirements[closest.id] or {},
        hasConflict = doorHasConflict(closest),
    }
end)

--- Lister ALLE ox_doorlock-dorer med navn + eksisterende adgangskort-krav - brukt av
--- "Dorer"-siden i shift_management sin laptop, siden man der IKKE nodvendigvis star fysisk
--- ved doren man vil konfigurere (i motsetning til findNearestDoor).
lib.callback.register('shift_accesscard:listAllDoors', function(source)
    if GetResourceState('ox_doorlock') ~= 'started' then return {} end

    local actor = exports.qbx_core:GetPlayer(source)
    if not actor or not CanManageCards(actor) then return {} end

    local doors = exports.ox_doorlock:getAllDoors() or {}
    local list = {}

    for _, door in pairs(doors) do
        list[#list + 1] = {
            id = door.id,
            name = door.name or ('Dor #%s'):format(door.id),
            existing = DoorRequirements[door.id] or {},
            hasConflict = doorHasConflict(door),
        }
    end

    table.sort(list, function(a, b) return (a.name or '') < (b.name or '') end)

    return list
end)

lib.callback.register('shift_accesscard:setDoorRequirement', function(source, doorlockId, department, minLevel, permission)
    local actor = exports.qbx_core:GetPlayer(source)
    if not actor or not CanManageCards(actor) then
        return { ok = false, message = 'Du har ikke rettigheter til dette.' }
    end

    doorlockId = tonumber(doorlockId)
    minLevel = tonumber(minLevel) or 1

    if not doorlockId or not Config.Departments[department] then
        return { ok = false, message = 'Ugyldige verdier.' }
    end

    setDoorRequirement(doorlockId, department, minLevel, permission ~= '' and permission or nil, ('Dor #%s'):format(doorlockId))

    return { ok = true, message = ('Dor %s krever na %s (niva %s%s).'):format(doorlockId, department, minLevel, permission and permission ~= '' and (', ' .. permission) or '') }
end)

lib.callback.register('shift_accesscard:removeDoorRequirement', function(source, doorlockId, department)
    local actor = exports.qbx_core:GetPlayer(source)
    if not actor or not CanManageCards(actor) then
        return { ok = false, message = 'Du har ikke rettigheter til dette.' }
    end

    removeDoorRequirement(tonumber(doorlockId), department)

    return { ok = true, message = 'Krav fjernet.' }
end)

CreateThread(function()
    while not SchemaReady do Wait(50) end

    loadDoorRequirements()

    for _, door in ipairs(Config.Doors) do
        MySQL.update.await([[
            INSERT INTO shift_accesscard_doors (doorlock_id, department, min_access_level, required_permission, label)
            VALUES (?, ?, ?, ?, ?)
            ON DUPLICATE KEY UPDATE min_access_level = VALUES(min_access_level), required_permission = VALUES(required_permission), label = VALUES(label)
        ]], { door.doorlockId, door.department, door.minAccessLevel or 1, door.requiredPermission, door.label })
    end

    if #Config.Doors > 0 then
        loadDoorRequirements()
    end

    if GetResourceState('ox_doorlock') ~= 'started' then
        print('^1[shift_accesscard]^7 ox_doorlock er ikke startet - dor-integrasjonen er inaktiv inntil den startes.')
        return
    end

    exports.ox_doorlock:registerHook('doorAuthorization', function(payload)
        local requirements = DoorRequirements[payload.door.id]
        if not requirements then return end -- ikke en kortdor: ingen mening, ikke bland deg inn

        local player = exports.qbx_core:GetPlayer(payload.source)
        if not player then return false end

        local card = FindUsableCardForDoor(payload.source, player.PlayerData.citizenid, requirements)

        LogEvent(card and 'access_granted' or 'access_denied', {
            actorCitizenid = player.PlayerData.citizenid,
            targetCitizenid = player.PlayerData.citizenid,
            serial = card and card.serial_number or nil,
            doorId = payload.door.id,
        })

        return card ~= nil
    end)

    print('^2[shift_accesscard]^7 ox_doorlock-hook registrert.')
end)

exports('FindUsableCardForDoor', FindUsableCardForDoor)
