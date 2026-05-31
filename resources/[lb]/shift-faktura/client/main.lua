local QBX = exports['qbx_core']

local function pd()
    return QBX:GetPlayerData()
end

local function fullName(data)
    return data.charinfo.firstname .. ' ' .. data.charinfo.lastname
end

local function safeCall(fn, fallback)
    local ok, result = pcall(fn)
    return ok and result or fallback
end

RegisterNUICallback('getInitialData', function(_, cb)
    local p = pd()
    local serverData = safeCall(function()
        return lib.callback.await('shift-faktura:getServerData', false, p.citizenid, p.job.name)
    end, { companyBalance = 0, identity = 'personal' })

    cb({
        citizenid      = p.citizenid,
        name           = fullName(p),
        job            = p.job.name,
        jobLabel       = p.job.label,
        gradeLevel     = p.job.grade.level,
        bankBalance    = p.money.bank,
        companyBalance = serverData.companyBalance,
        identity       = serverData.identity,
        canCompanyInvoice = serverData.canCompanyInvoice == true,
        hasCompany     = p.job.name ~= 'unemployed' and p.job.name ~= 'civ' and p.job.name ~= '',
        lateFeeConfig  = serverData.lateFeeConfig,
    })
end)

RegisterNUICallback('getInvoices', function(_, cb)
    local p = pd()
    local result = safeCall(function()
        return lib.callback.await('shift-faktura:getInvoices', false, p.citizenid, p.job.name)
    end, { sent = {}, received = {} })
    cb(result)
end)

RegisterNUICallback('getTransactions', function(_, cb)
    local p = pd()
    local result = safeCall(function()
        return lib.callback.await('shift-faktura:getTransactions', false, p.citizenid, p.job.name)
    end, {})
    cb(result)
end)

RegisterNUICallback('createInvoice', function(data, cb)
    local p = pd()
    local result = safeCall(function()
        return lib.callback.await('shift-faktura:createInvoice', false,
            data, p.citizenid, fullName(p), p.job.name, p.job.label)
    end, { ok = false, msg = 'Serverfeil' })
    cb(result)
end)

RegisterNUICallback('payInvoice', function(data, cb)
    local p = pd()
    local result = safeCall(function()
        return lib.callback.await('shift-faktura:payInvoice', false,
            data.invoiceId, p.citizenid, fullName(p))
    end, { ok = false, msg = 'Serverfeil' })
    cb(result)
end)

RegisterNUICallback('declineInvoice', function(data, cb)
    local result = safeCall(function()
        return lib.callback.await('shift-faktura:declineInvoice', false, data.invoiceId)
    end, { ok = false, msg = 'Serverfeil' })
    cb(result)
end)

RegisterNUICallback('sendMoney', function(data, cb)
    local p = pd()
    local result = safeCall(function()
        return lib.callback.await('shift-faktura:sendMoney', false,
            data, p.citizenid, fullName(p), p.job.name)
    end, { ok = false, msg = 'Serverfeil' })
    cb(result)
end)

RegisterNUICallback('searchPlayers', function(data, cb)
    local result = safeCall(function()
        return lib.callback.await('shift-faktura:searchPlayers', false, data.query or '')
    end, {})
    cb(result)
end)

RegisterNUICallback('searchCompanies', function(data, cb)
    local result = safeCall(function()
        return lib.callback.await('shift-faktura:searchCompanies', false, data.query or '')
    end, {})
    cb(result)
end)

RegisterNUICallback('getRecurringInvoices', function(_, cb)
    local p = pd()
    local result = safeCall(function()
        return lib.callback.await('shift-faktura:getRecurringInvoices', false, p.citizenid, p.job.name)
    end, {})
    cb(result)
end)

RegisterNUICallback('cancelRecurring', function(data, cb)
    local p = pd()
    local result = safeCall(function()
        return lib.callback.await('shift-faktura:cancelRecurring', false, data.invoiceId, p.citizenid, p.job.name)
    end, { ok = false, msg = 'Serverfeil' })
    cb(result)
end)

RegisterNUICallback('setIdentity', function(data, cb)
    local p = pd()
    TriggerServerEvent('shift-faktura:setIdentity', p.citizenid, data.identity)
    cb({ ok = true })
end)

RegisterNUICallback('refreshBalance', function(_, cb)
    local p = pd()
    local serverData = safeCall(function()
        return lib.callback.await('shift-faktura:getServerData', false, p.citizenid, p.job.name)
    end, { companyBalance = 0 })
    cb({
        bankBalance    = p.money.bank,
        companyBalance = serverData.companyBalance,
    })
end)

RegisterNetEvent('shift-faktura:refresh', function()
    SendNUIMessage({ action = 'refresh' })
end)

RegisterNetEvent('shift-faktura:pushNotify', function(data)
    TriggerEvent('phone:sendNotification', {
        app         = 'shift-faktura',
        title       = data.title or 'Bank',
        description = data.content,
        sound       = true,
    })
end)
