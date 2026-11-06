-- shift_telefon - Firma. Bygger på shift_management: ansatte, ansettelse, oppsigelse og rang går gjennom
-- de samme funksjonene som sjefsmenyen (QBCore-callbacks kjørt som spilleren selv), så rettighetene,
-- 10-meters-grensen og loggingen er nøyaktig de samme.
if not Telefon then return end

local QB
local function core()
    if not QB then
        local ok, obj = pcall(function() return exports['qb-core']:GetCoreObject() end)
        QB = ok and obj or nil
    end
    return QB
end

--- Kjører en av shift_management sine callbacks som spilleren (src). nil hvis den ikke svarer.
local function mgmt(src, name, ...)
    local qb = core()
    if not qb or GetResourceState('shift_management') ~= 'started' then return nil end
    local p, settled = promise.new(), false
    SetTimeout(5000, function() if not settled then settled = true p:resolve(nil) end end)
    qb.Functions.TriggerCallback(name, src, function(res) if not settled then settled = true p:resolve({ res }) end end, ...)
    local out = Citizen.Await(p)
    return out and out[1]
end

local function isBoss(src)
    if GetResourceState('shift_management') ~= 'started' then return false end
    local ok, res = pcall(function() return exports.shift_management:HasBossPermission(src, 'employees') end)
    return ok and res == true
end

local function numberOfCid(cid)
    local p = exports.qbx_core:GetPlayerByCitizenId(cid)
    return p and p.PlayerData.source and Telefon.NumberOf(p.PlayerData.source) or nil
end

-- Hvor ofte lønnen betales (qbx_core: money.paycheckTimeout i minutter).
local paycheckMinutes
local function payInterval()
    if paycheckMinutes == nil then
        local cfg = LoadResourceFile('qbx_core', 'config/server.lua') or ''
        paycheckMinutes = tonumber(cfg:match('paycheckTimeout%s*=%s*(%d+)')) or false
    end
    return paycheckMinutes or nil
end

local function weekSeconds(cid, job)
    local t = os.date('*t')
    local monday = os.date('%Y-%m-%d', os.time({ year = t.year, month = t.month, day = t.day - (t.wday + 5) % 7, hour = 12 }))
    local ok, res = pcall(MySQL.scalar.await, 'SELECT COALESCE(SUM(seconds), 0) FROM shift_management_duty_log WHERE citizenid = ? AND job = ? AND work_date >= ?', { cid, job, monday })
    return ok and tonumber(res) or 0
end

lib.callback.register('shift_telefon:getFirma', function(src)
    local active = Telefon.Require(src)
    if not active or not active.unlocked then return false end
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return false end
    local job = player.PlayerData.job
    if not job or job.name == 'unemployed' or job.name == '' then return { none = true } end

    local out = {
        job = job.name, label = job.label, grade = job.grade.name, level = job.grade.level,
        onduty = job.onduty == true, payment = job.payment or 0, boss = isBoss(src),
        hoursWeek = weekSeconds(player.PlayerData.citizenid, job.name), payEvery = payInterval(),
        colleagues = {}, payGrades = {},
    }

    -- Kolleger på jobb (alle ansatte kan se dem og ringe dem).
    local _, onDuty = exports.qbx_core:GetDutyCountJob(job.name)
    for _, s in ipairs(onDuty or {}) do
        if s ~= src then
            local p = exports.qbx_core:GetPlayer(s)
            if p then
                out.colleagues[#out.colleagues + 1] = {
                    name = ('%s %s'):format(p.PlayerData.charinfo.firstname or '', p.PlayerData.charinfo.lastname or ''),
                    grade = p.PlayerData.job.grade.name, number = Telefon.NumberOf(s),
                }
            end
        end
    end

    local jobDef = exports.qbx_core:GetJob(job.name)
    for level, g in pairs(jobDef and jobDef.grades or {}) do
        out.payGrades[#out.payGrades + 1] = { level = tonumber(level), name = g.name, payment = g.payment or 0 }
    end
    table.sort(out.payGrades, function(a, b) return a.level < b.level end)

    if out.boss then
        local dash = mgmt(src, 'shift_management:server:getDashboard')
        out.balance = dash and tonumber(dash.balance) or nil
        out.employees = {}
        for _, e in ipairs(mgmt(src, 'qb-bossmenu:server:GetEmployees', job.name) or {}) do
            out.employees[#out.employees + 1] = {
                cid = e.citizenid, name = e.name, grade = e.grade and e.grade.name or '', level = e.grade and e.grade.level or 0,
                online = e.online == true, onduty = e.onduty == true, payment = tonumber(e.payment) or 0,
                number = e.online and numberOfCid(e.citizenid) or nil,
                me = e.citizenid == player.PlayerData.citizenid,
            }
        end
        out.grades = {}
        for _, g in ipairs(mgmt(src, 'qb-bossmenu:server:GetGrades') or {}) do
            out.grades[#out.grades + 1] = { level = g.level, name = g.name, payment = g.payment or 0 }
        end
    end
    return out
end)

local function result(res)
    if type(res) ~= 'table' then return { ok = false, message = 'Sjefsmenyen svarer ikke.' } end
    return { ok = res.ok == true, message = res.message }
end

lib.callback.register('shift_telefon:firmaHire', function(src, data)
    if type(data) ~= 'table' or not Telefon.Require(src) then return { ok = false } end
    return result(mgmt(src, 'qb-bossmenu:server:HireEmployee', tonumber(data.id), tonumber(data.grade)))
end)

lib.callback.register('shift_telefon:firmaFire', function(src, data)
    if type(data) ~= 'table' or type(data.cid) ~= 'string' or not Telefon.Require(src) then return { ok = false } end
    return result(mgmt(src, 'qb-bossmenu:server:FireEmployee', data.cid))
end)

lib.callback.register('shift_telefon:firmaGrade', function(src, data)
    if type(data) ~= 'table' or type(data.cid) ~= 'string' or not Telefon.Require(src) then return { ok = false } end
    return result(mgmt(src, 'qb-bossmenu:server:GradeUpdate', { cid = data.cid, grade = tonumber(data.grade) }))
end)

lib.callback.register('shift_telefon:firmaDuty', function(src)
    local player = Telefon.Require(src) and exports.qbx_core:GetPlayer(src)
    if not player or player.PlayerData.job.name == 'unemployed' then return nil end
    local on = not player.PlayerData.job.onduty
    exports.qbx_core:SetJobDuty(src, on)
    return on
end)
