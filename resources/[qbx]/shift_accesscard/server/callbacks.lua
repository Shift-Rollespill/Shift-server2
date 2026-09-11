-- Server-callbacks som driver klient-menyene (client/menu.lua). Navngitt konsekvent
-- 'shift_accesscard:...' slik at de kan gjenbrukes uendret nar UI-en flyttes inn i
-- shift_management sitt NUI senere - kun klient-laget byttes ut da.

local function formatDate(value)
    value = NormalizeDbDate(value)
    if not value then return nil end
    local text = tostring(value)
    local year, month, day, hour, minute = text:match('(%d+)-(%d+)-(%d+) (%d+):(%d+)')
    if not year then return text end
    return ('%02d.%02d.%s %02d:%02d'):format(tonumber(day), tonumber(month), year, tonumber(hour), tonumber(minute))
end

local function serializeCard(row)
    return {
        serial = row.serial_number,
        ownerCitizenid = row.owner_citizenid,
        firstName = row.first_name,
        lastName = row.last_name,
        fullName = ('%s %s'):format(row.first_name, row.last_name),
        department = row.department,
        departmentLabel = (Config.Departments[row.department] or {}).label or row.department,
        rankLabel = row.rank_label,
        unit = row.unit,
        unitLabel = UnitLabel(row.department, row.unit),
        accessLevel = row.access_level,
        permissions = DecodePermissions(row.permissions),
        status = row.status,
        deactivationReason = row.deactivation_reason,
        issuedAt = formatDate(row.issued_at),
        expiresAt = formatDate(row.expires_at),
    }
end

lib.callback.register('shift_accesscard:getMenuContext', function(source)
    local player = exports.qbx_core:GetPlayer(source)
    if not player then return {} end

    local job = player.PlayerData.job
    local departments = {}

    for key, dept in pairs(Config.Departments) do
        departments[#departments + 1] = { key = key, label = dept.label, units = dept.units or {} }
    end

    return {
        department = job and Config.Departments[job.name] and job.name or nil,
        canIssue = CanIssueCards(player),
        canManage = CanManageCards(player),
        canAdminDoors = CanAdminDoors(source),
        knownPermissions = Config.KnownPermissions,
        departments = departments,
    }
end)

lib.callback.register('shift_accesscard:getMyCards', function(source)
    local player = exports.qbx_core:GetPlayer(source)
    if not player then return {} end

    local cards = {}
    for _, row in ipairs(GetPlayerCards(player.PlayerData.citizenid)) do
        cards[#cards + 1] = serializeCard(row)
    end

    return cards
end)

lib.callback.register('shift_accesscard:issueCard', function(source, targetCitizenid)
    local result = IssueCard(source, targetCitizenid)
    if result.card then
        result.card = serializeCard(result.card)
    end
    return result
end)

lib.callback.register('shift_accesscard:deactivateCard', function(source, serial, reason)
    return DeactivateCard(source, serial, reason)
end)

lib.callback.register('shift_accesscard:reactivateCard', function(source, serial)
    return ReactivateCard(source, serial)
end)

lib.callback.register('shift_accesscard:searchCards', function(source, query)
    local rows = SearchCards(source, query)
    local cards = {}

    for _, row in ipairs(rows) do
        cards[#cards + 1] = serializeCard(row)
    end

    return cards
end)

lib.callback.register('shift_accesscard:getCardHistory', function(source, serial)
    local player = exports.qbx_core:GetPlayer(source)
    if not player or not CanManageCards(player) then return {} end

    local card = GetCardBySerial(serial)
    if not card or (not CanAdminDoors(source) and card.department ~= player.PlayerData.job.name) then return {} end
    local rows = GetCardHistory(serial)
    local history = {}

    for _, row in ipairs(rows) do
        history[#history + 1] = {
            eventType = row.event_type,
            actorCitizenid = row.actor_citizenid,
            reason = row.reason,
            createdAt = formatDate(row.created_at),
        }
    end

    return history
end)

lib.callback.register('shift_accesscard:setCardAccessLevel', function(source, serial, accessLevel)
    return SetCardAccessLevel(source, serial, tonumber(accessLevel))
end)

lib.callback.register('shift_accesscard:setCardPermissions', function(source, serial, permissions)
    return SetCardPermissions(source, serial, permissions)
end)

lib.callback.register('shift_accesscard:setCardUnit', function(source, serial, unitKey)
    return SetCardUnit(source, serial, unitKey)
end)

--- Tjenestebeviset er en alternativ visning av samme kort/data (ikke et eget dokument i
--- databasen) - krever et aktivt kort, akkurat som a vise selve adgangskortet krever a fysisk
--- ha det. Fodselsdato hentes ferskt fra spillerens charinfo (aldri lagret pa kortet selv).
lib.callback.register('shift_accesscard:getServiceCertificate', function(source)
    local player = exports.qbx_core:GetPlayer(source)
    if not player then return { ok = false, message = 'Fant ikke spilleren.' } end

    local activeRow
    for _, row in ipairs(GetPlayerCards(player.PlayerData.citizenid)) do
        row = GetCardBySerial(row.serial_number)
        if row and row.status == 'active' then
            activeRow = row
            break
        end
    end

    if not activeRow then
        return { ok = false, message = 'Du har ikke et aktivt adgangskort a vise tjenestebevis for.' }
    end

    local dept = Config.Departments[activeRow.department] or {}
    local charinfo = player.PlayerData.charinfo or {}

    return {
        ok = true,
        certificate = {
            serial = activeRow.serial_number,
            department = activeRow.department,
            departmentLabel = dept.shortLabel or dept.label or activeRow.department,
            departmentColor = dept.color,
            departmentLogo = dept.logo,
            firstName = activeRow.first_name,
            lastName = activeRow.last_name,
            birthdate = charinfo.birthdate,
            serviceNumber = GetOrAssignServiceNumber(activeRow.owner_citizenid),
            photoUrl = activeRow.photo_snapshot_url,
            issuedAt = formatDate(activeRow.issued_at),
            expiresAt = formatDate(activeRow.expires_at),
        },
    }
end)

--- Lister pakoblede ansatte i en gitt avdeling (brukes til a velge hvem et kort skal skrives
--- ut for, nar en supervisor gjor det pa vegne av en annen).
lib.callback.register('shift_accesscard:getOnlineDepartmentEmployees', function(source, department)
    local actor = exports.qbx_core:GetPlayer(source)
    if not actor or not CanManageCards(actor) or not Config.Departments[department] then return {} end

    if not CanAdminDoors(source) and department ~= actor.PlayerData.job.name then return {} end
    local employees = {}

    for _, player in pairs(exports.qbx_core:GetQBPlayers()) do
        local job = player.PlayerData.job
        if job and job.name == department and CanManageCardOwner(actor, {department=job.name, owner_citizenid=player.PlayerData.citizenid}) then
            local charinfo = player.PlayerData.charinfo or {}
            employees[#employees + 1] = {
                citizenid = player.PlayerData.citizenid,
                name = ('%s %s'):format(charinfo.firstname or '', charinfo.lastname or ''):gsub('^%s*(.-)%s*$', '%1'),
                rankLabel = job.grade and job.grade.name or job.label,
            }
        end
    end

    return employees
end)

--- Losner en liste server-id-er (funnet av klienten via lib.getNearbyPlayers - reell fysisk
--- naerhet) til navn/avdeling for de som faktisk er gyldige etat-ansatte. Brukes av
--- "Ta bilde av ansatt i naerheten", siden bildefangst krever en faktisk ped a peke kameraet
--- mot - i motsetning til kortutstedelse trenger dette IKKE vaere samme avdeling som aktoren.
lib.callback.register('shift_accesscard:resolveNearbyEmployees', function(source, serverIds)
    local actor = exports.qbx_core:GetPlayer(source)
    if not actor or not CanManageCards(actor) or type(serverIds) ~= 'table' then return {} end

    local employees = {}

    if #serverIds > 128 then return {} end
    for _, serverId in ipairs(serverIds) do
        local player = exports.qbx_core:GetPlayer(tonumber(serverId))
        local job = player and player.PlayerData.job

        local a, b = GetPlayerPed(source), player and GetPlayerPed(player.PlayerData.source) or 0
        local near = a ~= 0 and b ~= 0 and GetPlayerRoutingBucket(source) == GetPlayerRoutingBucket(player.PlayerData.source) and #(GetEntityCoords(a)-GetEntityCoords(b)) <= Config.NearbyPhotoRange
        if job and Config.Departments[job.name] and near and CanManageCardOwner(actor, {department=job.name, owner_citizenid=player.PlayerData.citizenid}) then
            local charinfo = player.PlayerData.charinfo or {}
            employees[#employees + 1] = {
                serverId = player.PlayerData.source,
                name = ('%s %s'):format(charinfo.firstname or '', charinfo.lastname or ''):gsub('^%s*(.-)%s*$', '%1'),
                departmentLabel = Config.Departments[job.name].label,
                rankLabel = job.grade and job.grade.name or job.label,
            }
        end
    end

    return employees
end)
