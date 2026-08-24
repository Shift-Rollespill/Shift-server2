local QBCore = exports['qb-core']:GetCoreObject()
local calls = {}
local callCount = 0

local function getLBDepartment(job)
    if not job then return nil end

    local jobName = job.name
    local jobType = job.type

    if jobType == 'leo' or jobName == 'police' then
        return 'Police'
    elseif jobType == 'ems' or jobName == 'ambulance' then
        return 'Ambulance'
    end
end

local function getLBCallsign(citizenid, department)
    local resName = GetCurrentResourceName()
    local oxmysql = exports.oxmysql
    local function dbScalar(query, params)
        local p = promise.new()
        oxmysql['scalar'](nil, query, params, function(result) p:resolve(result) end, resName, false)
        return Citizen.Await(p)
    end

    local function safeScalar(query, params)
        local ok, result = pcall(dbScalar, query, params)
        if ok then return result end
    end

    if department then
        local cs = safeScalar('SELECT callsign FROM lbtablet_mdt_employees WHERE id = ? AND department = ? LIMIT 1', { citizenid, department })
        if cs then return tostring(cs) end
    end

    local cs = safeScalar('SELECT callsign FROM lbtablet_mdt_employees WHERE id = ? AND department = ? LIMIT 1', { citizenid, 'Police' })
    if not cs then
        cs = safeScalar('SELECT callsign FROM lbtablet_mdt_employees WHERE id = ? AND department = ? LIMIT 1', { citizenid, 'Ambulance' })
    end

    return cs and tostring(cs) or nil
end

local function validCallsign(callsign)
    callsign = callsign and tostring(callsign):gsub('^%s+', ''):gsub('%s+$', '') or ''

    if callsign == '' or callsign:upper() == 'NO CALLSIGN' then
        return nil
    end

    return callsign
end

local CallsignAlertCodes = {
    officerdown = true,
    emsdown = true,
}

local function shouldShowCallsignOnAlert(data)
    return data and CallsignAlertCodes[tostring(data.codeName or ''):lower()] == true
end

local function formatNameCallsign(firstname, lastname)
    firstname = tostring(firstname or ''):gsub('^%s+', ''):gsub('%s+$', '')
    lastname = tostring(lastname or ''):gsub('^%s+', ''):gsub('%s+$', '')
    if firstname == '' or lastname == '' then return nil end
    return firstname:sub(1, 1):upper() .. '. ' .. lastname
end

local function attachCallsignToDispatchData(source, data)
    data.callsign = validCallsign(data.callsign)

    if not shouldShowCallsignOnAlert(data) then
        data.callsign = nil
        return
    end

    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end

    local callsign = validCallsign(getLBCallsign(
        Player.PlayerData.citizenid,
        getLBDepartment(Player.PlayerData.job)
    ))

    if not callsign then
        local charinfo = Player.PlayerData.charinfo
        callsign = charinfo and formatNameCallsign(charinfo.firstname, charinfo.lastname)
    end

    if callsign then
        data.callsign = callsign
    end
end

-- Functions
exports('GetDispatchCalls', function()
    return calls
end)

-- Events
RegisterServerEvent('ps-dispatch:server:notify', function(data)
    local src = source
    callCount = callCount + 1
    data.id = callCount
    data.time = os.time() * 1000
    data.units = {}
    data.responses = {}
    if data.coords then
        data.street = GetStreetAndZone(data.coords)
    end

    local ok, err = pcall(attachCallsignToDispatchData, src, data)
    if not ok then
        print('[ps-dispatch] notify callsign error: ' .. tostring(err))
        data.callsign = shouldShowCallsignOnAlert(data) and validCallsign(data.callsign) or nil
    end

    if #calls > 0 then
        if calls[#calls] == data then
            return
        end
    end

    if #calls >= Config.MaxCallList then
        table.remove(calls, 1)
    end

    calls[#calls + 1] = data

    TriggerClientEvent('ps-dispatch:client:notify', -1, data)
    local expireId = data.id
    SetTimeout(30 * 60 * 1000, function()
        for i = 1, #calls do
            if calls[i].id == expireId then
                TriggerClientEvent('ps-dispatch:client:dispatchExpired', -1, expireId)
                calls[i].units = {}
                TriggerClientEvent('ps-dispatch:client:updateUnits', -1, expireId, {})
                return
            end
        end
    end)
end)

RegisterServerEvent('ps-dispatch:server:attach', function(id, player)
    local src = source
    local ok, err = pcall(function()
        local Player = QBCore.Functions.GetPlayer(src)
        if not Player then return end
        local cs = getLBCallsign(Player.PlayerData.citizenid, getLBDepartment(Player.PlayerData.job))
        if cs then
            player.metadata = player.metadata or {}
            player.metadata.callsign = cs
        end
    end)
    if not ok then print('[ps-dispatch] attach callsign error: ' .. tostring(err)) end
    for i=1, #calls do
        if calls[i]['id'] == id then
            for j = 1, #calls[i]['units'] do
                if calls[i]['units'][j]['citizenid'] == player.citizenid then
                    return
                end
            end
            player.status = 'rykker_ut'
            calls[i]['units'][#calls[i]['units'] + 1] = player
            TriggerClientEvent('ps-dispatch:client:updateUnits', -1, id, calls[i]['units'])
            return
        end
    end
end)

RegisterServerEvent('ps-dispatch:server:detach', function(id, player)
    for i = #calls, 1, -1 do
        if calls[i]['id'] == id then
            local removed = false
            if calls[i]['units'] and (#calls[i]['units'] or 0) > 0 then
                for j = #calls[i]['units'], 1, -1 do
                    if calls[i]['units'][j]['citizenid'] == player.citizenid then
                        table.remove(calls[i]['units'], j)
                        removed = true
                    end
                end
            end
            TriggerClientEvent('ps-dispatch:client:updateUnits', -1, id, calls[i]['units'])
            if removed and #calls[i]['units'] == 0 then
                TriggerClientEvent('ps-dispatch:client:dispatchExpired', -1, id)
            end
            return
        end
    end
end)

RegisterServerEvent('ps-dispatch:server:setUnitStatus', function(id, citizenid, status)
    for i = 1, #calls do
        if calls[i]['id'] == id then
            for j = 1, #calls[i]['units'] do
                if calls[i]['units'][j]['citizenid'] == citizenid then
                    local freshCallsign
                    pcall(function()
                        freshCallsign = getLBCallsign(citizenid, getLBDepartment(calls[i]['units'][j].job))
                    end)

                    calls[i]['units'][j]['status'] = status
                    if freshCallsign then
                        calls[i]['units'][j].metadata = calls[i]['units'][j].metadata or {}
                        calls[i]['units'][j].metadata.callsign = freshCallsign
                    end
                    TriggerClientEvent('ps-dispatch:client:updateUnits', -1, id, calls[i]['units'])
                    return
                end
            end
            return
        end
    end
end)

-- Periodisk kallesignal-refresh for alle aktive enheter
CreateThread(function()
    while true do
        Wait(10000)
        for i = 1, #calls do
            local call = calls[i]
            if call.units and #call.units > 0 then
                local updated = false
                for j = 1, #call.units do
                    local unit = call.units[j]
                    if unit.citizenid then
                        local ok, cs = pcall(getLBCallsign, unit.citizenid, getLBDepartment(unit.job))
                        if ok and cs then
                            unit.metadata = unit.metadata or {}
                            if unit.metadata.callsign ~= cs then
                                unit.metadata.callsign = cs
                                updated = true
                            end
                        end
                    end
                end
                if updated then
                    TriggerClientEvent('ps-dispatch:client:updateUnits', -1, call.id, call.units)
                end
            end
        end
    end
end)

-- Callbacks
lib.callback.register('ps-dispatch:callback:getLatestDispatch', function(source)
    return calls[#calls]
end)

lib.callback.register('ps-dispatch:callback:getCalls', function(source)
    return calls
end)

-- Commands
lib.addCommand('dispatch', {
    help = locale('open_dispatch')
}, function(source, raw)
    TriggerClientEvent("ps-dispatch:client:openMenu", source, calls)
end)

--[[lib.addCommand('112', {
    help = 'Send en melding til 112',
    params = { { name = 'message', type = 'string', help = '911 Message' }},
}, function(source, args, raw)
    local fullMessage = raw:sub(5)
    TriggerClientEvent('ps-dispatch:client:sendEmergencyMsg', source, fullMessage, "911", false)
end)
lib.addCommand('112a', {
    help = 'Send en annonym melding til 112',
    params = { { name = 'message', type = 'string', help = '911 Message' }},
}, function(source, args, raw)
    local fullMessage = raw:sub(5)
    TriggerClientEvent('ps-dispatch:client:sendEmergencyMsg', source, fullMessage, "911", true)
end)

lib.addCommand('113', {
    help = 'Send en melding til 113',
    params = { { name = 'message', type = 'string', help = '311 Message' }},
}, function(source, args, raw)
    local fullMessage = raw:sub(5)
    TriggerClientEvent('ps-dispatch:client:sendEmergencyMsg', source, fullMessage, "311", false)
end)

lib.addCommand('113a', {
    help = 'Send en annonym melding til 113',
    params = { { name = 'message', type = 'string', help = '311 Message' }},
}, function(source, args, raw)
    local fullMessage = raw:sub(5)
    TriggerClientEvent('ps-dispatch:client:sendEmergencyMsg', source, fullMessage, "311", true)
end)
]]
