-- Kobling mot ox_doorlock. ALDRI rediger ox_doorlock sine egne filer - all integrasjon skjer
-- via exports.ox_doorlock:registerHook('doorAuthorization', ...), som lar oss GODKJENNE tilgang
-- pa dorer ox_doorlock ellers ikke ville apnet (den kan ikke overstyre en godkjenning fra dorens
-- egne characters/groups/items/passcode - se README/plan for detaljer). Kortdorer MA derfor
-- opprettes i ox_doorlock UTEN characters/groups/items/passcode/lockpick satt, ellers kan de
-- omgas uavhengig av kortstatus.

local DoorRequirements = {} -- [doorlockId] = { {doorlock_id, department, min_access_level, required_permission, label}, ... }

-- Hver etat har sitt eget inventory-item (se `item` i config/shared.lua) - bygget en gang her
-- fremfor a sla opp Config.Departments pa nytt for hver dor-sjekk.
local AccessCardItems = {}
for _, dept in pairs(Config.Departments) do
    if dept.item then AccessCardItems[#AccessCardItems + 1] = dept.item end
end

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

--- Sjekker om et kort sin `unit` ("avdeling") er konfigurert som en mesterenhet (Config.MasterUnits)
--- for kortets EGEN etat - en slik enhet apner alle dorer uansett hvilken etat/niva/spesialtilgang
--- doren selv krever. Se konfigurasjonskommentaren i config/shared.lua.
---@param department string
---@param unit string?
---@return boolean
local function isMasterUnit(department, unit)
    local units = Config.MasterUnits and Config.MasterUnits[department]
    if not units or not unit then return false end

    for _, key in ipairs(units) do
        if key == unit then return true end
    end

    return false
end

--- Enhetens ("avdeling" i UI-en) plassering i hierarkiet for en etat. REKKEFOLGEN pa
--- Config.Departments[dept].units ER selve hierarkiet - forste oppforte enhet (f.eks.
--- "patrulje") er LAVEST, siste (f.eks. "direktoratet") er HOYEST. Ingen egen konfig for dette -
--- admin styrer det bare ved a legge enhetene inn i onsket rekkefolge i config/shared.lua.
---@param department string
---@param unitKey string?
---@return number? rank 1-indeksert plassering, eller nil hvis enheten ikke finnes/ikke er satt
local function unitRank(department, unitKey)
    if not unitKey then return nil end

    local units = Config.Departments[department] and Config.Departments[department].units
    if not units then return nil end

    for i, unit in ipairs(units) do
        if unit.key == unitKey then return i end
    end

    return nil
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
--- serienummer som skal sjekkes. Nivakravet (access_level) sjekkes IKKE lenger her - kort kan
--- ikke lenger fa tildelt et hoyere niva fra UI-en, sa a fortsatt handheve det ville gjort enhver
--- dor konfigurert med minLevel > 1 permanent utilgjengelig for absolutt alle. Det ERSTATTES na
--- av et enhets-hierarki (min_unit, se unitRank over) - en dor krevd til den LAVESTE enheten
--- (f.eks. "patrulje") er i praksis apen for ALLE enheter, siden alle enheter har rank >= 1.
---@param src number
---@param citizenid string
---@param requirements table[] rader fra shift_accesscard_doors for denne doren
---@return table? card
function FindUsableCardForDoor(src, citizenid, requirements)
    -- Med >1 item-navn returnerer Search en tabell nokkel-satt pa item-navn (hver verdi sin egen
    -- slot-liste) i stedet for en flat slot-liste - flat den derfor ut her fremfor a anta formen.
    local itemsByName = exports.ox_inventory:Search(src, 'slots', AccessCardItems) or {}
    local items = {}

    for _, slots in pairs(itemsByName) do
        for _, slot in pairs(slots) do
            items[#items + 1] = slot
        end
    end

    for _, item in pairs(items) do
        local serial = item.metadata and item.metadata.serial

        if serial then
            local row = GetCardBySerial(serial)

            if row and row.status == 'active' then
                local ownerOk = not Config.StrictCardOwner or row.owner_citizenid == citizenid

                if ownerOk then
                    if isMasterUnit(row.department, row.unit) then
                        return row
                    end

                    for _, req in ipairs(requirements) do
                        local departmentOk = row.department == req.department
                        local permissionOk = not req.required_permission or permissionListContains(DecodePermissions(row.permissions), req.required_permission)
                        local unitOk = true

                        if req.min_unit then
                            local requiredRank = unitRank(req.department, req.min_unit)
                            -- Ingen enhet satt pa kortet = laveste niva (patrulje-tilsvarende) -
                            -- dette er en INNSKRENKING en dor aktivt kan fa, ikke noe som gjor
                            -- kort uten enhet ubrukelige som standard.
                            local cardRank = unitRank(row.department, row.unit) or 1
                            unitOk = requiredRank ~= nil and cardRank >= requiredRank
                        end

                        if departmentOk and permissionOk and unitOk then
                            return row
                        end
                    end
                end
            end
        end
    end

    return nil
end

--- Skriver/oppdaterer et dor-krav og laster cachen pa nytt umiddelbart. Delt av chat-kommandoen
--- og den interaktive "naermeste dor"-menyen (client/menu.lua sin openDoorAdminMenu).
--- min_access_level-kolonnen fylles alltid med sin DEFAULT (1) - niva handheves ikke lenger
--- (se FindUsableCardForDoor), sa dette er bevisst ikke lenger et parameter her. `minUnit` er
--- nil = ingen enhets-krav (apen for alle enheter i etaten, som for).
local function setDoorRequirement(doorlockId, department, minUnit, permission, label)
    MySQL.update.await([[
        INSERT INTO shift_accesscard_doors (doorlock_id, department, min_unit, required_permission, label)
        VALUES (?, ?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE min_unit = VALUES(min_unit), required_permission = VALUES(required_permission), label = VALUES(label)
    ]], { doorlockId, department, minUnit, permission, label })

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
    -- Kun admin (ikke shift_accesscard.doors) - kommandoen er i tillegg restricted lenger nede.
    if not actor or not IsPlayerAceAllowed(source, 'admin') then
        TriggerClientEvent('ox_lib:notify', source, { title = 'Adgangskort', description = 'Du har ikke rettigheter til dette.', type = 'error' })
        return
    end

    local sub = args[1]

    if sub == 'adddoor' then
        local doorlockId = tonumber(args[2])
        local department = args[3]
        local minUnit = args[4]
        local permission = args[5]

        if not doorlockId or not department or not Config.Departments[department] then
            TriggerClientEvent('ox_lib:notify', source, { title = 'Adgangskort', description = 'Bruk: /accesscard adddoor <doorlockId> <department> [minUnit] [permission]', type = 'error' })
            return
        end

        if minUnit and not unitRank(department, minUnit) then
            TriggerClientEvent('ox_lib:notify', source, { title = 'Adgangskort', description = 'Ugyldig enhet for denne etaten.', type = 'error' })
            return
        end

        setDoorRequirement(doorlockId, department, minUnit, permission, ('Dor #%s'):format(doorlockId))

        TriggerClientEvent('ox_lib:notify', source, {
            title = 'Adgangskort',
            description = ('Dor %s krever na %s%s%s.'):format(doorlockId, department, minUnit and (', min. ' .. minUnit) or '', permission and (', ' .. permission) or ''),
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
end, true)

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
    if not actor or not CanAdminDoors(source) then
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
    if not actor or not CanAdminDoors(source) then return {} end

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

lib.callback.register('shift_accesscard:setDoorRequirement', function(source, doorlockId, department, minUnit, permission)
    local actor = exports.qbx_core:GetPlayer(source)
    if not actor or not CanAdminDoors(source) then
        return { ok = false, message = 'Du har ikke rettigheter til dette.' }
    end

    doorlockId = tonumber(doorlockId)
    minUnit = minUnit ~= '' and minUnit or nil

    if not doorlockId or not Config.Departments[department] then
        return { ok = false, message = 'Ugyldige verdier.' }
    end

    if minUnit and not unitRank(department, minUnit) then
        return { ok = false, message = 'Ugyldig enhet for denne etaten.' }
    end

    setDoorRequirement(doorlockId, department, minUnit, permission ~= '' and permission or nil, ('Dor #%s'):format(doorlockId))

    return {
        ok = true,
        message = ('Dor %s krever na %s%s%s.'):format(
            doorlockId, department,
            minUnit and (', min. ' .. minUnit) or '',
            permission and permission ~= '' and (', ' .. permission) or ''
        ),
    }
end)

lib.callback.register('shift_accesscard:removeDoorRequirement', function(source, doorlockId, department)
    local actor = exports.qbx_core:GetPlayer(source)
    if not actor or not CanAdminDoors(source) then
        return { ok = false, message = 'Du har ikke rettigheter til dette.' }
    end

    removeDoorRequirement(tonumber(doorlockId), department)

    return { ok = true, message = 'Krav fjernet.' }
end)

local function registerDoorHook()
    if GetResourceState('ox_doorlock') ~= 'started' then return end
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
end

CreateThread(function()
    while not SchemaReady do Wait(50) end

    loadDoorRequirements()

    for _, door in ipairs(Config.Doors) do
        setDoorRequirement(door.doorlockId, door.department, door.minUnit, door.requiredPermission, door.label)
    end

    if #Config.Doors > 0 then
        loadDoorRequirements()
    end

    registerDoorHook()
end)

AddEventHandler('onResourceStart', function(resource)
    if resource == 'ox_doorlock' and SchemaReady then registerDoorHook() end
end)

exports('FindUsableCardForDoor', FindUsableCardForDoor)
