local dispatchCooldowns = {}

local function getPlayer(source)
    return exports.qbx_core:GetPlayer(source)
end

local function isPolice(source)
    if not getPlayer(source) then return false end
    return exports.qbx_core:HasPrimaryGroup(source, Config.Jobs.police)
end

local function notify(source, title, description, notifyType)
    TriggerClientEvent('ox_lib:notify', source, {
        title = title,
        description = description,
        type = notifyType or 'inform'
    })
end

local function callbackError(name, err)
    print(('^1[shift_resepsjon]^7 Callback %s feilet: %s'):format(name, err))

    return {
        ok = false,
        message = 'Noe gikk galt pa serveren. Sjekk serverkonsollen.'
    }
end

local function trim(value)
    if type(value) ~= 'string' then return '' end
    return value:gsub('^%s*(.-)%s*$', '%1')
end

local function tableContains(list, value)
    for i = 1, #list do
        if list[i].value == value or list[i] == value then
            return true
        end
    end

    return false
end

local function findLicenseProduct(item)
    for _, product in ipairs(Config.LicenseProducts) do
        if product.item == item and product.enabled ~= false then
            return product
        end
    end
end

local function getLicences(player)
    local metadata = player.PlayerData.metadata or {}
    metadata.licences = metadata.licences or {}
    return metadata.licences
end

local function setLicences(source, licences)
    exports.qbx_core:SetMetadata(source, 'licences', licences)
end

local function getCharacterName(player)
    local charinfo = player.PlayerData.charinfo or {}
    local firstname = charinfo.firstname or 'Ukjent'
    local lastname = charinfo.lastname or ''

    return trim(('%s %s'):format(firstname, lastname))
end

local function parseTime(value)
    local hour, minute = tostring(value or ''):match('^(%d%d?):(%d%d)$')
    hour = tonumber(hour)
    minute = tonumber(minute)

    if not hour or not minute or hour > 23 or minute > 59 then
        return nil
    end

    return hour, minute
end

-- Godtar DD.MM.YYYY (FruitOS-appen), YYYY-MM-DD og millisekunder (ox_lib date-input).
local function formatDateFromMs(value)
    if type(value) == 'string' then
        local day, month, year = value:match('^%s*(%d%d?)%.(%d%d?)%.(%d%d%d%d)%s*$')
        if not day then
            year, month, day = value:match('^%s*(%d%d%d%d)%-(%d%d?)%-(%d%d?)%s*$')
        end

        day, month, year = tonumber(day), tonumber(month), tonumber(year)
        if day then
            if month < 1 or month > 12 or day < 1 then return nil end
            local lastDay = os.date('*t', os.time({ year = year, month = month + 1, day = 0, hour = 12 })).day
            if day > lastDay then return nil end
            return ('%04d-%02d-%02d'):format(year, month, day)
        end
    end

    local timestamp = tonumber(value)
    if not timestamp then return nil end

    return os.date('%Y-%m-%d', math.floor(timestamp / 1000))
end

local function dbTime(value)
    if not value then return '?' end

    local text = tostring(value)
    return text:sub(1, 5)
end

local function formatDate(value)
    local text = tostring(value or '')
    local year, month, day = text:match('(%d+)-(%d+)-(%d+)')

    if not year then
        return 'Ukjent'
    end

    return ('%02d.%02d.%s'):format(tonumber(day), tonumber(month), year)
end

local function ensureAutoIncrementId(tableName)
    local column = MySQL.single.await(('SHOW COLUMNS FROM `%s` LIKE "id"'):format(tableName))

    if not column then
        MySQL.query.await(('ALTER TABLE `%s` ADD COLUMN id INT NOT NULL AUTO_INCREMENT PRIMARY KEY FIRST'):format(tableName))
        return
    end

    local primaryKey = MySQL.single.await(('SHOW INDEX FROM `%s` WHERE Key_name = "PRIMARY"'):format(tableName))
    if not primaryKey then
        MySQL.query.await(('ALTER TABLE `%s` ADD PRIMARY KEY (`id`)'):format(tableName))
    end

    if not tostring(column.Extra or ''):lower():find('auto_increment', 1, true) then
        MySQL.query.await(('ALTER TABLE `%s` MODIFY COLUMN id INT NOT NULL AUTO_INCREMENT'):format(tableName))
    end
end

local function getNextId(tableName)
    return (MySQL.scalar.await(('SELECT COALESCE(MAX(id), 0) + 1 FROM `%s`'):format(tableName)) or 1)
end

local function insertReport(name, phone, reason, timeplace, location)
    local ok, result = pcall(function()
        return MySQL.insert.await([[
            INSERT INTO police_reports (player_name, phone, reason, timeplace, location)
            VALUES (?, ?, ?, ?, ?)
        ]], { name, phone, reason, timeplace, location })
    end)

    if ok then
        return result
    end

    print(('^3[shift_resepsjon]^7 Vanlig report-insert feilet, prover med eksplisitt id: %s'):format(result))

    return MySQL.insert.await([[
        INSERT INTO police_reports (id, player_name, phone, reason, timeplace, location)
        VALUES (?, ?, ?, ?, ?, ?)
    ]], { getNextId('police_reports'), name, phone, reason, timeplace, location })
end

local function insertInterview(date, startTime, endTime, location, createdBy)
    local ok, result = pcall(function()
        return MySQL.insert.await([[
            INSERT INTO police_interviews (scheduled_date, scheduled_time, end_time, location, created_by)
            VALUES (?, ?, ?, ?, ?)
        ]], { date, startTime, endTime, location, createdBy })
    end)

    if ok then
        return result
    end

    print(('^3[shift_resepsjon]^7 Vanlig interview-insert feilet, prover med eksplisitt id: %s'):format(result))

    return MySQL.insert.await([[
        INSERT INTO police_interviews (id, scheduled_date, scheduled_time, end_time, location, created_by)
        VALUES (?, ?, ?, ?, ?, ?)
    ]], { getNextId('police_interviews'), date, startTime, endTime, location, createdBy })
end

local function ensureTables()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS police_reports (
            id INT AUTO_INCREMENT PRIMARY KEY,
            player_name VARCHAR(100) NOT NULL,
            phone VARCHAR(20) NOT NULL,
            reason TEXT NOT NULL,
            timeplace VARCHAR(100) NOT NULL,
            location VARCHAR(100) NOT NULL,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]])

    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS police_interviews (
            id INT AUTO_INCREMENT PRIMARY KEY,
            scheduled_date DATE NOT NULL,
            scheduled_time TIME NOT NULL,
            end_time TIME NOT NULL,
            location VARCHAR(100) NOT NULL,
            created_by VARCHAR(100),
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]])

    ensureAutoIncrementId('police_reports')
    ensureAutoIncrementId('police_interviews')

    local reportTimeColumn = MySQL.scalar.await("SHOW COLUMNS FROM police_reports LIKE 'time'")
    local reportCreatedColumn = MySQL.scalar.await("SHOW COLUMNS FROM police_reports LIKE 'created_at'")

    if reportTimeColumn and not reportCreatedColumn then
        MySQL.query.await('ALTER TABLE police_reports CHANGE `time` created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP')
    elseif not reportCreatedColumn then
        MySQL.query.await('ALTER TABLE police_reports ADD COLUMN created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP')
    end

    local interviewEndColumn = MySQL.scalar.await("SHOW COLUMNS FROM police_interviews LIKE 'end_time'")
    if not interviewEndColumn then
        MySQL.query.await([[ALTER TABLE police_interviews ADD COLUMN end_time TIME NOT NULL DEFAULT '00:00:00' AFTER scheduled_time]])
    end

    MySQL.query.await('DELETE FROM police_interviews WHERE CONCAT(scheduled_date, " ", end_time) < NOW()')
end

AddEventHandler('onResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then return end

    local ok, err = pcall(ensureTables)
    if ok then
        print('^2[shift_resepsjon]^7 Database klar.')
    else
        print(('^1[shift_resepsjon]^7 Databasefeil: %s'):format(err))
    end
end)

lib.callback.register('shift_resepsjon:getReceptionState', function(source)
    local now = os.time()
    local availableAt = dispatchCooldowns[source] or 0

    return {
        dispatchCooldown = math.max(availableAt - now, 0)
    }
end)

lib.callback.register('shift_resepsjon:requestOfficer', function(source)
    local now = os.time()
    local availableAt = dispatchCooldowns[source] or 0

    if availableAt > now then
        return {
            ok = false,
            message = ('Du kan tilkalle betjent igjen om %s sekunder.'):format(availableAt - now)
        }
    end

    dispatchCooldowns[source] = now + ((Config.Dispatch.cooldownMinutes or 5) * 60)

    return { ok = true }
end)

lib.callback.register('shift_resepsjon:submitReport', function(source, data)
    local ok, result = pcall(function()
        local player = getPlayer(source)
        if not player then
            return { ok = false, message = 'Fant ikke spilleren.' }
        end

        data = type(data) == 'table' and data or {}

        local name = trim(data.name)
        local phone = trim(data.phone)
        local reason = trim(data.reason)
        local timeplace = trim(data.timeplace)
        local location = trim(data.location)

        if name == '' then
            name = getCharacterName(player)
        end

        if phone == '' or not phone:match('^%d+$') then
            return { ok = false, message = 'Telefonnummer ma bare inneholde tall.' }
        end

        if #reason < Config.Report.minReasonLength then
            return { ok = false, message = ('Hendelsesforlopet ma ha minst %s tegn.'):format(Config.Report.minReasonLength) }
        end

        if #reason > Config.Report.maxReasonLength then
            return { ok = false, message = ('Hendelsesforlopet kan maks ha %s tegn.'):format(Config.Report.maxReasonLength) }
        end

        if timeplace == '' or location == '' then
            return { ok = false, message = 'Tidspunkt og sted ma fylles ut.' }
        end

        insertReport(name, phone, reason, timeplace, location)

        return { ok = true, message = 'Anmeldelsen er sendt til politiet.' }
    end)

    return ok and result or callbackError('submitReport', result)
end)

lib.callback.register('shift_resepsjon:getReports', function(source)
    if not isPolice(source) then return {} end

    local rows = MySQL.query.await([[
        SELECT id, player_name, phone, reason, timeplace, location, DATE_FORMAT(created_at, '%d.%m.%Y %H:%i') AS submitted_at
        FROM police_reports
        ORDER BY created_at DESC
        LIMIT ?
    ]], { Config.Report.maxList or 25 })

    local reports = {}

    for _, row in ipairs(rows or {}) do
        reports[#reports + 1] = {
            id = row.id,
            name = row.player_name,
            phone = row.phone,
            reason = row.reason,
            timeplace = row.timeplace,
            location = row.location,
            submittedAt = row.submitted_at or ''
        }
    end

    return reports
end)

lib.callback.register('shift_resepsjon:getReport', function(source, reportId)
    if not isPolice(source) then return nil end

    local row = MySQL.single.await([[
        SELECT id, player_name, phone, reason, timeplace, location, DATE_FORMAT(created_at, '%d.%m.%Y %H:%i') AS submitted_at
        FROM police_reports
        WHERE id = ?
    ]], { tonumber(reportId) })

    if not row then return nil end

    return {
        id = row.id,
        name = row.player_name,
        phone = row.phone,
        reason = row.reason,
        timeplace = row.timeplace,
        location = row.location,
        submittedAt = row.submitted_at or ''
    }
end)

lib.callback.register('shift_resepsjon:deleteReport', function(source, reportId)
    if not isPolice(source) then
        return { ok = false, message = 'Du har ikke tilgang.' }
    end

    local affected = MySQL.update.await('DELETE FROM police_reports WHERE id = ?', { tonumber(reportId) })

    return {
        ok = affected > 0,
        message = affected > 0 and 'Anmeldelsen ble slettet.' or 'Fant ikke anmeldelsen.'
    }
end)

lib.callback.register('shift_resepsjon:getInterviews', function()
    local rows = MySQL.query.await([[
        SELECT id, DATE_FORMAT(scheduled_date, '%d.%m.%Y') AS display_date, scheduled_time, end_time, location
        FROM police_interviews
        WHERE CONCAT(scheduled_date, " ", end_time) >= NOW()
        ORDER BY scheduled_date ASC, scheduled_time ASC
    ]])

    local interviews = {}

    for _, row in ipairs(rows or {}) do
        interviews[#interviews + 1] = {
            id = row.id,
            date = row.display_date or formatDate(row.scheduled_date),
            time = ('%s - %s'):format(dbTime(row.scheduled_time), dbTime(row.end_time)),
            location = row.location or 'Ukjent'
        }
    end

    return interviews
end)

lib.callback.register('shift_resepsjon:addInterview', function(source, data)
    local ok, result = pcall(function()
        if not isPolice(source) then
            return { ok = false, message = 'Du har ikke tilgang.' }
        end

        data = type(data) == 'table' and data or {}

        local date = formatDateFromMs(data.date)
        local startHour, startMinute = parseTime(data.startTime)
        local endHour, endMinute = parseTime(data.endTime)
        local location = trim(data.location)

        if not date then
            return { ok = false, message = 'Ugyldig dato.' }
        end

        if not startHour or not endHour then
            return { ok = false, message = 'Tid ma skrives som HH:MM.' }
        end

        local startMinutes = (startHour * 60) + startMinute
        local endMinutes = (endHour * 60) + endMinute

        if endMinutes <= startMinutes then
            return { ok = false, message = 'Sluttid ma vaere etter starttid.' }
        end

        if location == '' then
            return { ok = false, message = 'Sted ma fylles ut.' }
        end

        local player = getPlayer(source)
        local createdBy = player and getCharacterName(player) or GetPlayerName(source)

        insertInterview(date, data.startTime, data.endTime, location, createdBy)

        return { ok = true, message = 'Intervjuet ble lagt til.' }
    end)

    return ok and result or callbackError('addInterview', result)
end)

lib.callback.register('shift_resepsjon:deleteInterview', function(source, interviewId)
    if not isPolice(source) then
        return { ok = false, message = 'Du har ikke tilgang.' }
    end

    local affected = MySQL.update.await('DELETE FROM police_interviews WHERE id = ?', { tonumber(interviewId) })

    return {
        ok = affected > 0,
        message = affected > 0 and 'Intervjuet ble slettet.' or 'Fant ikke intervjuet.'
    }
end)

lib.callback.register('shift_resepsjon:getLicenses', function(source)
    local player = getPlayer(source)
    if not player then return { products = {} } end

    local licences = getLicences(player)
    local products = {}

    for _, product in ipairs(Config.LicenseProducts) do
        if product.enabled ~= false then
            local hasApproval = not product.requireApproval or licences[product.licenseKey] == true
            local hasItem = (exports.ox_inventory:GetItemCount(source, product.item) or 0) > 0
            local money = exports.qbx_core:GetMoney(source, 'cash') or 0
            local bank = exports.qbx_core:GetMoney(source, 'bank') or 0
            local canAfford = money >= product.price or bank >= product.price
            local status

            if product.requireApproval and not hasApproval then
                status = 'Mangler godkjenning i lisenssystemet.'
            elseif product.denyIfHasItem and hasItem then
                status = 'Du har allerede dette beviset.'
            elseif not canAfford then
                status = 'Du har ikke nok penger.'
            end

            products[#products + 1] = {
                item = product.item,
                label = product.label,
                description = product.description,
                price = product.price,
                licenseKey = product.licenseKey,
                hasApproval = hasApproval,
                hasItem = hasItem,
                canBuy = hasApproval and canAfford and not (product.denyIfHasItem and hasItem),
                status = status
            }
        end
    end

    return { products = products }
end)

lib.callback.register('shift_resepsjon:buyLicense', function(source, item, paymentMethod)
    local player = getPlayer(source)
    if not player then
        return { ok = false, message = 'Fant ikke spilleren.' }
    end

    local product = findLicenseProduct(item)
    if not product then
        return { ok = false, message = 'Ugyldig lisensprodukt.' }
    end

    if not tableContains(Config.PaymentMethods, paymentMethod) then
        return { ok = false, message = 'Ugyldig betalingsmate.' }
    end

    local licences = getLicences(player)

    if product.requireApproval and licences[product.licenseKey] ~= true then
        return { ok = false, message = 'Du mangler godkjenning i lisenssystemet.' }
    end

    if product.denyIfHasItem and (exports.ox_inventory:GetItemCount(source, product.item) or 0) > 0 then
        return { ok = false, message = 'Du har allerede dette beviset.' }
    end

    local balance = exports.qbx_core:GetMoney(source, paymentMethod) or 0

    if balance < product.price then
        return { ok = false, message = ('Du har ikke nok penger (%s kr kreves).'):format(product.price) }
    end

    if not exports.qbx_core:RemoveMoney(source, paymentMethod, product.price, 'police-reception-license') then
        return { ok = false, message = 'Betalingen feilet.' }
    end

    local added = exports.ox_inventory:AddItem(source, product.item, 1, {
        type = product.item,
        license = product.licenseKey,
        issued = os.date('%d.%m.%Y'),
        issuer = 'Politiets resepsjon'
    })

    if not added then
        exports.qbx_core:AddMoney(source, paymentMethod, product.price, 'police-reception-license-refund')
        return { ok = false, message = 'Du har ikke plass i inventaret. Pengene er refundert.' }
    end

    if product.licenseKey and licences[product.licenseKey] ~= true then
        licences[product.licenseKey] = true
        setLicences(source, licences)
    end

    return {
        ok = true,
        message = ('Du kjopte %s for %s kr.'):format(product.label, product.price)
    }
end)

-- Serverintern hendelse fra qbx_core: AddEventHandler (ikke RegisterNetEvent), ellers kunne en klient
-- sendt et falskt player-objekt og nullstilt førerkortene til en vilkårlig spiller. Leser dessuten
-- den ekte spillerdataen i stedet for å stole på tabellen som ble sendt med.
AddEventHandler('QBCore:Server:PlayerLoaded', function(player)
    local src = type(player) == 'table' and type(player.PlayerData) == 'table' and tonumber(player.PlayerData.source)
    if not src then return end

    local real = exports.qbx_core:GetPlayer(src)
    if not real or not real.PlayerData then return end

    local licences = real.PlayerData.metadata and real.PlayerData.metadata.licences
    if type(licences) ~= 'table' then
        exports.qbx_core:SetMetadata(src, 'licences', {})
    end
end)
