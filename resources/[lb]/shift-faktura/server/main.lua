local QBX = exports['qbx_core']

-- ─── Helpers ──────────────────────────────────────────────────────────────────

local bankingResources = { 'shift_banking', 'tgg-banking' }

local function validCompany(job)
    return job and job ~= '' and job ~= 'unemployed' and job ~= 'civ'
end

local function bankingCall(exportName, ...)
    local args = table.pack(...)

    if (exportName == 'GetSocietyAccount'
        or exportName == 'GetSocietyAccountMoney'
        or exportName == 'AddSocietyMoney'
        or exportName == 'RemoveSocietyMoney'
        or exportName == 'CreateBusinessAccount')
        and not validCompany(args[1]) then
        return nil
    end

    for _, resource in ipairs(bankingResources) do
        if GetResourceState(resource) == 'started' then
            local ok, result = pcall(function()
                return exports[resource][exportName](table.unpack(args, 1, args.n))
            end)

            if ok and result ~= nil then
                return result
            end
        end
    end
end

local function getCompanyAccountRow(job)
    if not validCompany(job) then return nil end

    local rows = MySQL.query.await([[
        SELECT iban, ownerId, name, type, balance
        FROM tgg_banking_accounts
        WHERE type = 'business'
          AND closed = 0
          AND (ownerId IN (?, ?, ?) OR name = ?)
        ORDER BY balance DESC, createdAt DESC
        LIMIT 1
    ]], { job, 'society_' .. job, 'society:' .. job, job })

    return rows and rows[1] or nil
end

local function createCompanyAccountRow(job, displayName)
    if not validCompany(job) then return nil end

    local settings = json.encode({ hideBalance = false })

    for _ = 1, 10 do
        local iban = tostring(math.random(100000, 999999))
        local inserted = MySQL.insert.await([[
            INSERT IGNORE INTO tgg_banking_accounts
                (iban, ownerId, name, type, balance, color, settings)
            VALUES (?, ?, ?, 'business', 0, '#00A8FF', ?)
        ]], { iban, job, displayName or job, settings })

        if inserted and inserted > 0 then
            return getCompanyAccountRow(job)
        end
    end

    return getCompanyAccountRow(job)
end

local function getCompanyAccount(job)
    if not validCompany(job) then return nil end

    local row = getCompanyAccountRow(job)
    if row then return row end

    return nil
end

local function getCompanyBalance(job)
    if not validCompany(job) then return nil end

    local account = getCompanyAccountRow(job)
    if account then
        return math.floor(tonumber(account.balance) or 0)
    end

    return nil
end

local function ensureCompanyAccount(job, displayName)
    if not validCompany(job) then return 0 end

    local balance = getCompanyBalance(job)
    if balance ~= nil then
        return balance
    end

    createCompanyAccountRow(job, displayName)
    return getCompanyBalance(job) or 0
end

local function companyIban(job)
    local account = getCompanyAccount(job)
    return account and account.iban or nil
end

local function insertBankTransaction(toIban, fromIban, amount, description, playerId)
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then return end
    description = tostring(description or ''):sub(1, 255)

    MySQL.insert.await([[
        INSERT INTO tgg_banking_transactions
            (toIban, fromIban, cardId, playerId, transactionType, amount, description)
        VALUES (?, ?, NULL, ?, 'custom', ?, ?)
    ]], {
        toIban,
        fromIban,
        playerId and tostring(playerId) or '',
        amount,
        description
    })
end

local function addBankTransaction(toJob, fromJob, amount, description, title, playerId)
    if not toJob and not fromJob then return end

    insertBankTransaction(
        toJob and companyIban(toJob) or nil,
        fromJob and companyIban(fromJob) or nil,
        amount,
        description or title or 'Faktura',
        playerId
    )
end

local function addCompanyBalance(job, amount, description, fromJob, playerId)
    local account = getCompanyAccountRow(job)
    local ok = false

    if account then
        ok = (MySQL.update.await([[
            UPDATE tgg_banking_accounts
            SET balance = balance + ?
            WHERE iban = ?
        ]], { amount, account.iban }) or 0) > 0
    else
        ok = bankingCall('AddSocietyMoney', job, amount)
    end

    if ok then
        addBankTransaction(job, fromJob, amount, description, 'Faktura innbetalt', playerId)
    end
    return ok
end

local function removeCompanyBalance(job, amount, description, toJob, playerId)
    local account = getCompanyAccountRow(job)
    local ok = false

    if account then
        ok = (MySQL.update.await([[
            UPDATE tgg_banking_accounts
            SET balance = balance - ?
            WHERE iban = ? AND balance >= ?
        ]], { amount, account.iban, amount }) or 0) > 0
    else
        ok = bankingCall('RemoveSocietyMoney', job, amount)
    end

    if ok then
        addBankTransaction(toJob, job, amount, description, 'Faktura betalt', playerId)
    end
    return ok
end

local function addOfflineBank(citizenid, amount)
    MySQL.update.await([[
        UPDATE players
        SET money = JSON_SET(money, '$.bank',
            CAST(JSON_EXTRACT(money, '$.bank') AS SIGNED) + ?)
        WHERE citizenid = ?
    ]], { amount, citizenid })
end

local function removeOfflineBank(citizenid, amount)
    MySQL.update.await([[
        UPDATE players
        SET money = JSON_SET(money, '$.bank',
            CAST(JSON_EXTRACT(money, '$.bank') AS SIGNED) - ?)
        WHERE citizenid = ?
    ]], { amount, citizenid })
end

local function getOfflineBankBalance(citizenid)
    return MySQL.scalar.await([[
        SELECT CAST(JSON_EXTRACT(money, '$.bank') AS SIGNED) FROM players WHERE citizenid = ?
    ]], { citizenid }) or 0
end

local function pushNotify(src, content)
    local phone = GetResourceState('shift_telefon') == 'started' and 'shift_telefon' or GetResourceState('lb-phone') == 'started' and 'lb-phone'
    if not phone then return end
    pcall(function()
        exports[phone]:SendNotification(src, {
            title   = 'Bank',
            content = content,
            icon    = 'https://cfx-nui-shift-faktura/ui/bank.jpg',
            sound   = true,
        })
    end)
end

local function kr(amount)
    return 'kr ' .. tostring(math.floor(amount))
end

local function calcLateFee(inv)
    if (inv.late_fee ~= 1 and inv.late_fee ~= true) or not inv.due_date or inv.status ~= 'pending' then
        return 0
    end
    local dueTs = inv.due_date
    if type(dueTs) == 'string' then
        local y,mo,d,h,mi,s = dueTs:match('(%d+)-(%d+)-(%d+) (%d+):(%d+):(%d+)')
        dueTs = os.time({ year=tonumber(y), month=tonumber(mo), day=tonumber(d),
                          hour=tonumber(h), min=tonumber(mi), sec=tonumber(s) })
    end
    local now = os.time()
    local overdueDays = math.floor((now - dueTs) / 86400)
    if overdueDays < Config.LateFee.graceDays then return 0 end
    local steps = 1 + math.floor((overdueDays - Config.LateFee.graceDays) / Config.LateFee.escalateDays)
    local rate = steps * Config.LateFee.percent / 100
    return math.floor(inv.amount * rate)
end

local function logTx(citizenId, job, txType, amount, description, otherParty)
    MySQL.insert.await([[
        INSERT INTO shift_transactions (citizen_id, job, type, amount, description, other_party)
        VALUES (?, ?, ?, ?, ?, ?)
    ]], { citizenId, job, txType, amount, description, otherParty })
end

local function getPersonalTransferFees(senderCitizenId, receiverName, amount)
    local feeConfig = Config.PersonalTransferFee or {}
    local freeLimit = tonumber(feeConfig.freeLimit24h) or 5000
    local yearlyLimit = tonumber(feeConfig.yearlyLimit) or 500000
    local feePercent = tonumber(feeConfig.feePercent) or 1

    local sent24h = MySQL.scalar.await([[
        SELECT COALESCE(SUM(amount), 0)
        FROM shift_transactions
        WHERE citizen_id = ?
          AND job IS NULL
          AND type = 'send'
          AND other_party = ?
          AND created_at >= DATE_SUB(NOW(), INTERVAL 24 HOUR)
    ]], { senderCitizenId, receiverName }) or 0

    local sent365d = MySQL.scalar.await([[
        SELECT COALESCE(SUM(amount), 0)
        FROM shift_transactions
        WHERE citizen_id = ?
          AND job IS NULL
          AND type = 'send'
          AND created_at >= DATE_SUB(NOW(), INTERVAL 365 DAY)
    ]], { senderCitizenId }) or 0

    if sent365d + amount > yearlyLimit then
        return nil, 'Du kan ikke sende mer enn ' .. kr(yearlyLimit) .. ' totalt per 365 dager'
    end

    local fee = 0
    if amount > freeLimit or sent24h + amount > freeLimit then
        fee = math.ceil(amount * feePercent / 100)
    end

    return {
        fee = fee,
        total = amount + fee,
        sent24h = sent24h,
        sent365d = sent365d,
    }
end

local CompanyInvoiceMinGrades = {
    police = 12, -- Politimester og høyere
    ambulance = 10, -- Helsedirektør og høyere
}

local function playerName(playerData)
    local charinfo = playerData and playerData.charinfo or {}
    return ((charinfo.firstname or '') .. ' ' .. (charinfo.lastname or '')):gsub('^%s+', ''):gsub('%s+$', '')
end

local function getPlayerJobData(source)
    local player = QBX:GetPlayer(source)
    if not player then return nil end

    local playerData = player.PlayerData
    local job = playerData.job or {}

    return {
        citizenid = playerData.citizenid,
        name = playerName(playerData),
        jobName = job.name,
        jobLabel = job.label,
        gradeLevel = job.grade and job.grade.level or 0,
    }
end

local function canCreateCompanyInvoice(source, jobName)
    local minGrade = CompanyInvoiceMinGrades[jobName]

    if not minGrade then
        return true
    end

    local playerData = getPlayerJobData(source)

    return playerData and playerData.jobName == jobName and playerData.gradeLevel >= minGrade
end

local function paySender(inv, amount)
    if inv.sender_type == 'company' and inv.sender_job then
        addCompanyBalance(inv.sender_job, amount, inv.description or 'Fakturabetaling', inv.receiver_job)
    else
        local senderPlayer = QBX:GetPlayerByCitizenId(inv.sender_citizen_id)
        if senderPlayer then
            senderPlayer.Functions.AddMoney('bank', amount, 'abonnement-innbetaling')
        else
            addOfflineBank(inv.sender_citizen_id, amount)
        end
    end
end

-- ─── Auto-charge subscriptions ────────────────────────────────────────────────

local function createInvoice(data, senderCitizenId, senderName, senderJob, senderJobLabel)
    if data.senderType == 'company' then
        if not senderJob or senderJob == '' or senderJob == 'unemployed' or senderJob == 'civ' then
            return { ok = false, msg = 'Ingen gyldig bedrift' }
        end

        ensureCompanyAccount(senderJob, senderJobLabel)
    end

    if not data.receiverCitizenId and not data.receiverJob then
        return { ok = false, msg = 'Ingen mottaker valgt' }
    end

    if data.receiverJob then
        ensureCompanyAccount(data.receiverJob, data.receiverName)
    end

    if (tonumber(data.amount) or 0) <= 0 then
        return { ok = false, msg = 'Ugyldig belop' }
    end

    local id = MySQL.insert.await([[
        INSERT INTO shift_invoices
            (sender_citizen_id, sender_name, sender_type, sender_job, sender_job_label,
             receiver_citizen_id, receiver_name, receiver_job,
             amount, description, due_date, late_fee, recurring, recurring_days, status)
        VALUES (?,?,?,?,?, ?,?,?, ?,?,?,?,?,?,'pending')
    ]], {
        senderCitizenId, senderName, data.senderType, senderJob, senderJobLabel,
        data.receiverCitizenId, data.receiverName, data.receiverJob,
        tonumber(data.amount), data.description, data.dueDate,
        data.lateFee and 1 or 0, data.recurring and 1 or 0,
        data.recurring and tonumber(data.recurringDays) or nil,
    })

    if not id then return { ok = false, msg = 'Kunne ikke opprette faktura' } end

    logTx(senderCitizenId, senderJob, 'invoice_sent', tonumber(data.amount),
        data.description, data.receiverName)

    if data.senderType == 'company' and data.receiverJob then
        addBankTransaction(data.receiverJob, senderJob, tonumber(data.amount),
            data.description or ('Faktura #' .. id), 'Faktura sendt')
    end

    if data.receiverCitizenId then
        local receiverPlayer = QBX:GetPlayerByCitizenId(data.receiverCitizenId)
        if receiverPlayer then
            local receiverSrc = receiverPlayer.PlayerData.source
            local isRequest = data.senderType == 'personal'
            local typeLabel = isRequest and 'betalingsforesporsel' or (data.recurring and 'abonnement' or 'faktura')
            local displayName = (data.senderType == 'company' and senderJobLabel) or senderName
            pushNotify(receiverSrc,
                displayName .. ' har sendt deg et ' .. typeLabel .. ' pa ' .. kr(tonumber(data.amount)))
        end
    elseif data.receiverJob then
        for _, idStr in ipairs(GetPlayers()) do
            local target = tonumber(idStr)
            local targetPlayer = QBX:GetPlayer(target)
            local targetJob = targetPlayer and targetPlayer.PlayerData.job

            if targetJob and targetJob.name == data.receiverJob then
                pushNotify(target, (senderJobLabel or senderName) .. ' har sendt bedriften en faktura pa ' .. kr(tonumber(data.amount)))
                TriggerClientEvent('shift-faktura:refresh', target)
            end
        end
    end

    return { ok = true, id = id }
end

exports('CreateInvoice', function(data)
    if type(data) ~= 'table' then
        return { ok = false, msg = 'Ugyldig fakturadata' }
    end

    return createInvoice(data, data.senderCitizenId, data.senderName, data.senderJob, data.senderJobLabel)
end)

CreateThread(function()
    while true do
        Wait(60000)
        local subs = MySQL.query.await([[
            SELECT * FROM shift_invoices
            WHERE recurring = 1 AND status = 'paid'
              AND due_date IS NOT NULL AND due_date <= NOW()
        ]])
        for _, inv in ipairs(subs or {}) do
            local days = inv.recurring_days or 7
            local amount = inv.amount
            local charged = false

            local receiverPlayer = QBX:GetPlayerByCitizenId(inv.receiver_citizen_id)
            if receiverPlayer then
                if receiverPlayer.PlayerData.money.bank >= amount then
                    receiverPlayer.Functions.RemoveMoney('bank', amount, 'abonnement')
                    charged = true
                else
                    pushNotify(receiverPlayer.PlayerData.source,
                        'Ikke nok penger for abonnement: ' .. (inv.description or kr(amount)))
                end
            elseif inv.receiver_citizen_id then
                local bal = getOfflineBankBalance(inv.receiver_citizen_id)
                if bal >= amount then
                    removeOfflineBank(inv.receiver_citizen_id, amount)
                    charged = true
                end
            end

            if charged then
                paySender(inv, amount)

                MySQL.update.await([[
                    UPDATE shift_invoices
                    SET due_date = DATE_ADD(due_date, INTERVAL ? DAY)
                    WHERE id = ?
                ]], { days, inv.id })

                local desc = 'Abonnement: ' .. (inv.description or '')
                logTx(inv.receiver_citizen_id, nil, 'send', amount, desc, inv.sender_name)
                logTx(inv.sender_citizen_id, inv.sender_type == 'company' and inv.sender_job or nil, 'receive', amount, desc, inv.receiver_name)

                if receiverPlayer then
                    pushNotify(receiverPlayer.PlayerData.source,
                        'Abonnement belastet ' .. kr(amount) .. (inv.description and ' · ' .. inv.description or ''))
                end

                local senderPlayer = QBX:GetPlayerByCitizenId(inv.sender_citizen_id)
                if senderPlayer then
                    pushNotify(senderPlayer.PlayerData.source,
                        'Abonnement innbetalt ' .. kr(amount) .. (inv.description and ' · ' .. inv.description or ''))
                end
            end
        end
    end
end)

-- ─── Callbacks ────────────────────────────────────────────────────────────────

lib.callback.register('shift-faktura:getServerData', function(source, citizenid, job)
    local companyBalance = ensureCompanyAccount(job)
    local identity = MySQL.scalar.await(
        'SELECT identity FROM shift_player_settings WHERE citizenid = ?', { citizenid })
    return {
        companyBalance = companyBalance,
        identity = identity or 'personal',
        lateFeeConfig = Config.LateFee,
        canCompanyInvoice = canCreateCompanyInvoice(source, job),
    }
end)

lib.callback.register('shift-faktura:getInvoices', function(source, citizenid, job)
    local sent = MySQL.query.await([[
        SELECT * FROM shift_invoices
        WHERE sender_citizen_id = ? OR sender_job = ?
        ORDER BY created_at DESC LIMIT 50
    ]], { citizenid, job })

    local received = MySQL.query.await([[
        SELECT * FROM shift_invoices
        WHERE receiver_citizen_id = ? OR receiver_job = ?
        ORDER BY created_at DESC LIMIT 50
    ]], { citizenid, job })

    return { sent = sent or {}, received = received or {} }
end)

lib.callback.register('shift-faktura:getTransactions', function(source, citizenid, job)
    local rows = MySQL.query.await([[
        SELECT * FROM shift_transactions
        WHERE citizen_id = ? OR job = ?
        ORDER BY created_at DESC LIMIT 100
    ]], { citizenid, job })
    return rows or {}
end)

lib.callback.register('shift-faktura:createInvoice', function(source, data, senderCitizenId, senderName, senderJob, senderJobLabel)
    local playerData = getPlayerJobData(source)

    if not playerData then
        return { ok = false, msg = 'Spiller ikke funnet' }
    end

    senderCitizenId = playerData.citizenid
    senderName = playerData.name
    senderJob = playerData.jobName
    senderJobLabel = playerData.jobLabel

    if data.senderType == 'company' and not canCreateCompanyInvoice(source, senderJob) then
        return { ok = false, msg = 'Du har ikke tilgang til å sende faktura fra denne bedriften' }
    end

    do return createInvoice(data, senderCitizenId, senderName, senderJob, senderJobLabel) end

    if data.senderType == 'company' then
        if not senderJob or senderJob == '' or senderJob == 'unemployed' or senderJob == 'civ' then
            return { ok = false, msg = 'Ingen gyldig bedrift' }
        end
    end
    if not data.receiverCitizenId and not data.receiverJob then
        return { ok = false, msg = 'Ingen mottaker valgt' }
    end
    if (tonumber(data.amount) or 0) <= 0 then
        return { ok = false, msg = 'Ugyldig beløp' }
    end

    local id = MySQL.insert.await([[
        INSERT INTO shift_invoices
            (sender_citizen_id, sender_name, sender_type, sender_job, sender_job_label,
             receiver_citizen_id, receiver_name, receiver_job,
             amount, description, due_date, late_fee, recurring, recurring_days, status)
        VALUES (?,?,?,?,?, ?,?,?, ?,?,?,?,?,?,'pending')
    ]], {
        senderCitizenId, senderName, data.senderType, senderJob, senderJobLabel,
        data.receiverCitizenId, data.receiverName, data.receiverJob,
        tonumber(data.amount), data.description, data.dueDate,
        data.lateFee and 1 or 0, data.recurring and 1 or 0,
        data.recurring and tonumber(data.recurringDays) or nil,
    })

    if not id then return { ok = false, msg = 'Kunne ikke opprette faktura' } end

    logTx(senderCitizenId, senderJob, 'invoice_sent', tonumber(data.amount),
        data.description, data.receiverName)

    if data.receiverCitizenId then
        local receiverPlayer = QBX:GetPlayerByCitizenId(data.receiverCitizenId)
        if receiverPlayer then
            local receiverSrc = receiverPlayer.PlayerData.source
            local isRequest = data.senderType == 'personal'
            local typeLabel = isRequest and 'betalingsforespørsel' or (data.recurring and 'abonnement' or 'faktura')
            local displayName = (data.senderType == 'company' and senderJobLabel) or senderName
            pushNotify(receiverSrc,
                displayName .. ' har sendt deg et ' .. typeLabel .. ' på ' .. kr(tonumber(data.amount)))
        end
    end

    return { ok = true, id = id }
end)

lib.callback.register('shift-faktura:payInvoice', function(source, invoiceId, payerCitizenId, payerName)
    local player = QBX:GetPlayer(source)
    if not player then return { ok = false, msg = 'Spiller ikke funnet' } end

    local rows = MySQL.query.await(
        'SELECT * FROM shift_invoices WHERE id = ? AND status = "pending"', { invoiceId })
    if not rows or #rows == 0 then
        return { ok = false, msg = 'Faktura ikke funnet eller allerede betalt' }
    end
    local inv = rows[1]

    local fee = calcLateFee(inv)
    local totalAmount = inv.amount + fee
    local payerJob = player.PlayerData.job and player.PlayerData.job.name or nil
    local paidFromJob = nil

    if inv.receiver_job and inv.receiver_job ~= '' then
        if payerJob ~= inv.receiver_job then
            return { ok = false, msg = 'Du har ikke tilgang til denne bedriftsfakturaen', fee = fee }
        end

        local balance = ensureCompanyAccount(inv.receiver_job, inv.receiver_name)
        if balance < totalAmount then
            return { ok = false, msg = 'Ikke nok penger pa bedriftskontoen', fee = fee }
        end

        if not removeCompanyBalance(inv.receiver_job, totalAmount, inv.description or 'Fakturabetaling', inv.sender_job, source) then
            return { ok = false, msg = 'Kunne ikke trekke penger fra bedriftskontoen', fee = fee }
        end

        paidFromJob = inv.receiver_job
    else
        if inv.receiver_citizen_id and inv.receiver_citizen_id ~= payerCitizenId then
            return { ok = false, msg = 'Du har ikke tilgang til denne fakturaen', fee = fee }
        end

    if player.PlayerData.money.bank < totalAmount then
        return { ok = false, msg = 'Ikke nok penger på bankkontoen', fee = fee }
    end

    player.Functions.RemoveMoney('bank', totalAmount, 'faktura-betaling')
    end
    paySender(inv, totalAmount)

    local isRecurring = inv.recurring == 1 or inv.recurring == true
    if isRecurring then
        -- Keep recurring=1 + status='paid' as the active-subscription marker; due_date = next charge
        local days = inv.recurring_days or 7
        MySQL.update.await([[
            UPDATE shift_invoices
            SET status = 'paid',
                paid_at = NOW(),
                due_date = DATE_ADD(NOW(), INTERVAL ? DAY)
            WHERE id = ?
        ]], { days, invoiceId })
    else
        MySQL.update.await(
            'UPDATE shift_invoices SET status = "paid", paid_at = NOW() WHERE id = ?', { invoiceId })
    end

    local txDesc = isRecurring
        and ('Abonnement godkjent: ' .. (inv.description or ''))
        or (inv.sender_type == 'company'
            and ('Fakturabetaling: ' .. (inv.description or ''))
            or  ('Forespørsel: '    .. (inv.description or '')))
    logTx(payerCitizenId, paidFromJob, 'send', totalAmount, txDesc, inv.sender_name)
    logTx(inv.sender_citizen_id, inv.sender_type == 'company' and inv.sender_job or nil, 'receive', totalAmount, txDesc, payerName)

    local senderCreator = QBX:GetPlayerByCitizenId(inv.sender_citizen_id)
    if senderCreator then
        local senderSrc = senderCreator.PlayerData.source
        local typeLabel = isRecurring and 'abonnementet'
            or (inv.sender_type == 'personal' and 'forespørselen' or 'fakturaen')
        pushNotify(senderSrc,
            payerName .. ' godkjente ' .. typeLabel .. ' på ' .. kr(totalAmount))
    end

    local updatedPlayer = QBX:GetPlayer(source)
    return {
        ok = true,
        fee = fee,
        recurring = isRecurring,
        newBankBalance = updatedPlayer and updatedPlayer.PlayerData.money.bank or nil,
        newCompanyBalance = paidFromJob and getCompanyBalance(paidFromJob) or nil,
    }
end)

lib.callback.register('shift-faktura:declineInvoice', function(source, invoiceId)
    local rows = MySQL.query.await(
        'SELECT * FROM shift_invoices WHERE id = ? AND status = "pending"', { invoiceId })
    if not rows or #rows == 0 then
        return { ok = false, msg = 'Faktura ikke funnet eller allerede behandlet' }
    end
    local inv = rows[1]

    MySQL.update.await(
        'UPDATE shift_invoices SET status = "declined" WHERE id = ?', { invoiceId })

    local senderPlayer = QBX:GetPlayerByCitizenId(inv.sender_citizen_id)
    if senderPlayer then
        local senderSrc = senderPlayer.PlayerData.source
        local declLabel = inv.recurring == 1 and 'abonnement'
            or (inv.sender_type == 'personal' and 'betalingsforespørsel' or 'faktura')
        pushNotify(senderSrc,
            'Din ' .. declLabel .. ' på ' .. kr(inv.amount) .. ' ble avslått')
    end

    return { ok = true }
end)

lib.callback.register('shift-faktura:sendMoney', function(source, data, fromCitizenId, fromName, fromJob)
    local player = QBX:GetPlayer(source)
    if not player then return { ok = false, msg = 'Spiller ikke funnet' } end

    local playerData = getPlayerJobData(source)
    if not playerData then return { ok = false, msg = 'Spiller ikke funnet' } end

    fromCitizenId = playerData.citizenid
    fromName = playerData.name
    fromJob = playerData.jobName

    local amount = tonumber(data.amount) or 0
    if amount <= 0 then return { ok = false, msg = 'Ugyldig belop' } end

    if data.fromType == 'company' or data.toJob then
        return { ok = false, msg = 'Pengeoverføring er kun tillatt privat til privat' }
    end

    if not data.toCitizenId then
        return { ok = false, msg = 'Ingen privat mottaker valgt' }
    end

    local fee = 0
    local totalDebit = amount
    local isPersonalTransfer = data.fromType ~= 'company' and data.toCitizenId and not data.toJob

    if isPersonalTransfer then
        local feeData, feeError = getPersonalTransferFees(fromCitizenId, data.toName, amount)
        if not feeData then
            return { ok = false, msg = feeError or 'Overforingen kunne ikke gjennomfores' }
        end

        fee = feeData.fee
        totalDebit = feeData.total
    end

    local transferDescription = data.description or ''

    if data.fromType == 'company' then
        local bal = ensureCompanyAccount(fromJob)
        if bal < amount then return { ok = false, msg = 'Ikke nok penger på bedriftskontoen' } end
        removeCompanyBalance(
            fromJob,
            amount,
            transferDescription ~= '' and transferDescription or ('Overforing til ' .. (data.toName or 'mottaker')),
            data.toJob,
            source
        )
    else
        if player.PlayerData.money.bank < totalDebit then
            return { ok = false, msg = 'Ikke nok penger på bankkontoen' }
        end
        player.Functions.RemoveMoney('bank', totalDebit, 'shift-overfor')
    end

    if data.toJob then
        ensureCompanyAccount(data.toJob)
        addCompanyBalance(data.toJob, amount)
    elseif data.toCitizenId then
        local rec = QBX:GetPlayerByCitizenId(data.toCitizenId)
        if rec then
            rec.Functions.AddMoney('bank', amount, 'shift-overfor')
            local recSrc = rec.PlayerData.source
            pushNotify(recSrc, fromName .. ' sendte deg ' .. kr(amount))
            TriggerClientEvent('shift-faktura:refresh', recSrc)
        else
            addOfflineBank(data.toCitizenId, amount)
        end
    end

    local senderDescription = transferDescription
    if fee > 0 then
        senderDescription = senderDescription ~= ''
            and (senderDescription .. ' | Gebyr: ' .. kr(fee))
            or ('Gebyr: ' .. kr(fee))
    end

    logTx(fromCitizenId, data.fromType == 'company' and fromJob or nil,
        'send', amount, senderDescription, data.toName)
    logTx(data.toCitizenId, data.toJob,
        'receive', amount, data.description or '', fromName)

    local newBankBalance = nil
    local newCompanyBalance = nil
    local updatedPlayer = QBX:GetPlayer(source)
    if data.fromType == 'company' then
        newCompanyBalance = getCompanyBalance(fromJob)
    elseif updatedPlayer then
        newBankBalance = updatedPlayer.PlayerData.money.bank
    end
    return { ok = true, newBankBalance = newBankBalance, newCompanyBalance = newCompanyBalance, fee = fee, total = totalDebit }
end)

lib.callback.register('shift-faktura:searchPlayers', function(source, query)
    if not query or #query < 2 then return {} end
    local q = '%' .. query .. '%'
    local rows = MySQL.query.await([[
        SELECT
            citizenid,
            JSON_UNQUOTE(JSON_EXTRACT(charinfo, '$.firstname')) AS firstname,
            JSON_UNQUOTE(JSON_EXTRACT(charinfo, '$.lastname'))  AS lastname,
            JSON_UNQUOTE(JSON_EXTRACT(charinfo, '$.phone'))     AS phone
        FROM players
        WHERE JSON_UNQUOTE(JSON_EXTRACT(charinfo, '$.firstname')) LIKE ?
           OR JSON_UNQUOTE(JSON_EXTRACT(charinfo, '$.lastname'))  LIKE ?
           OR JSON_UNQUOTE(JSON_EXTRACT(charinfo, '$.phone'))     LIKE ?
        LIMIT 10
    ]], { q, q, q })

    local out = {}
    for _, r in ipairs(rows or {}) do
        table.insert(out, {
            citizenid = r.citizenid,
            name      = (r.firstname or '') .. ' ' .. (r.lastname or ''),
            phone     = r.phone or '',
        })
    end
    return out
end)

lib.callback.register('shift-faktura:searchCompanies', function(source, query)
    if not query or #query < 2 then return {} end
    local q = query:lower()
    local jobs = exports['qbx_core']:GetJobs()
    local out = {}
    local skip = { unemployed = true, civ = true, [''] = true }
    for name, job in pairs(jobs) do
        if not skip[name] then
            local label = (job.label or name):lower()
            if label:find(q, 1, true) or name:lower():find(q, 1, true) then
                table.insert(out, { job = name, name = job.label or name })
                if #out >= 10 then break end
            end
        end
    end
    return out
end)

lib.callback.register('shift-faktura:getRecurringInvoices', function(source, citizenid, job)
    local rows = MySQL.query.await([[
        SELECT *,
            CASE WHEN (sender_citizen_id = ? OR sender_job = ?) THEN 'sent' ELSE 'received' END AS direction
        FROM shift_invoices
        WHERE recurring = 1 AND status = 'paid'
          AND (sender_citizen_id = ? OR sender_job = ? OR receiver_citizen_id = ? OR receiver_job = ?)
        ORDER BY created_at DESC
    ]], { citizenid, job, citizenid, job, citizenid, job })
    return rows or {}
end)

lib.callback.register('shift-faktura:cancelRecurring', function(source, invoiceId, citizenid, job)
    local rows = MySQL.query.await(
        'SELECT * FROM shift_invoices WHERE id = ? AND recurring = 1 AND status = "paid"', { invoiceId })
    if not rows or #rows == 0 then return { ok = false, msg = 'Abonnement ikke funnet' } end
    local inv = rows[1]
    -- Both sender and receiver can cancel
    if inv.sender_citizen_id ~= citizenid and inv.sender_job ~= job
       and inv.receiver_citizen_id ~= citizenid and inv.receiver_job ~= job then
        return { ok = false, msg = 'Ingen tilgang' }
    end
    MySQL.update.await(
        'UPDATE shift_invoices SET status = "expired", recurring = 0 WHERE id = ?', { invoiceId })
    return { ok = true }
end)

-- ─── Events ───────────────────────────────────────────────────────────────────

RegisterNetEvent('shift-faktura:setIdentity', function(citizenid, identity)
    MySQL.update.await([[
        INSERT INTO shift_player_settings (citizenid, identity)
        VALUES (?, ?)
        ON DUPLICATE KEY UPDATE identity = VALUES(identity)
    ]], { citizenid, identity })
end)
