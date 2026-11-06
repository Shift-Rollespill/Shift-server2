local QBCore = exports['qb-core']:GetCoreObject()
local ready = promise.new()
MySQL.ready(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS shift_management_boss_access (
            citizenid VARCHAR(50) NOT NULL, job VARCHAR(50) NOT NULL,
            sections TEXT NOT NULL, PRIMARY KEY (citizenid, job)
        )
    ]])
    ready:resolve(true)
end)

local function playerById(cid)
    if type(cid) ~= 'string' or cid == '' or #cid > 50 then return end
    return QBCore.Functions.GetPlayerByCitizenId(cid) or QBCore.Functions.GetOfflinePlayerByCitizenId(cid)
end

function CanManageEmployee(actor, target)
    if not actor or not target then return false end
    local a, b = actor.PlayerData, target.PlayerData
    return a.citizenid ~= b.citizenid and a.job.name == b.job.name
        and tonumber(a.job.grade.level) > tonumber(b.job.grade.level)
end

local function isDirector(player)
    local job = exports.qbx_core:GetJob(player.PlayerData.job.name)
    local highest = -1
    for level in pairs(job and job.grades or {}) do highest = math.max(highest, tonumber(level) or -1) end
    return player.PlayerData.job.isboss == true and player.PlayerData.job.grade.level == highest
end

function GetAllowedBossSections(citizenid, jobName)
    Citizen.Await(ready)
    local player = playerById(citizenid)
    if not player or player.PlayerData.job.name ~= jobName then return {} end
    if isDirector(player) then return Config.BossSections end
    local row = MySQL.single.await('SELECT sections FROM shift_management_boss_access WHERE citizenid = ? AND job = ?', { citizenid, jobName })
    if not row then
        local defaults = {}
        if player.PlayerData.job.isboss then
            for _, key in ipairs(Config.BossSections) do
                local delegators = Config.DefaultAccessDelegators and Config.DefaultAccessDelegators[jobName]
                if key ~= 'manage_access' or (delegators and delegators[player.PlayerData.job.grade.level]) then defaults[#defaults + 1] = key end
            end
        end
        return defaults
    end
    local ok, decoded = pcall(json.decode, row.sections)
    return ok and type(decoded) == 'table' and decoded or {}
end

function HasBossPermission(player, section)
    if not player then return false end
    for _, key in ipairs(GetAllowedBossSections(player.PlayerData.citizenid, player.PlayerData.job.name)) do
        if not section or key == section then return true end
    end
    return false
end

function SetAllowedBossSections(citizenid, jobName, sections)
    Citizen.Await(ready)
    local valid, filtered, seen = {}, {}, {}
    for _, key in ipairs(Config.BossSections) do valid[key] = true end
    for _, key in ipairs(sections or {}) do
        if type(key) == 'string' and valid[key] and not seen[key] then
            seen[key] = true
            filtered[#filtered + 1] = key
        end
    end
    MySQL.update.await([[
        INSERT INTO shift_management_boss_access (citizenid, job, sections) VALUES (?, ?, ?)
        ON DUPLICATE KEY UPDATE sections = VALUES(sections)
    ]], { citizenid, jobName, json.encode(filtered) })
end

--- Delegert liste fra databasen, eller nil når personen bare følger gradens standard.
local function storedBossSections(citizenid, jobName)
    Citizen.Await(ready)
    local row = MySQL.single.await('SELECT sections FROM shift_management_boss_access WHERE citizenid = ? AND job = ?', { citizenid, jobName })
    if not row then return nil end
    local ok, decoded = pcall(json.decode, row.sections)
    return ok and type(decoded) == 'table' and decoded or {}
end

--- Fjerner delegerte tilganger, slik at personen igjen følger standarden for graden sin.
function ClearBossSections(citizenid, jobName)
    Citizen.Await(ready)
    MySQL.update.await('DELETE FROM shift_management_boss_access WHERE citizenid = ? AND job = ?', { citizenid, jobName })
end

--- Kalles etter at graden er endret. Standardtilganger lagres aldri, de følger alltid graden.
--- Degradering fjerner også delegerte tilganger. Forfremmelse beholder dem, og blir personen
--- sjef, legges sjefsgradens standard til.
function ApplyGradeChangeToBossSections(citizenid, jobName, oldLevel, newLevel)
    local stored = storedBossSections(citizenid, jobName)
    if not stored or newLevel == oldLevel then return end
    ClearBossSections(citizenid, jobName)
    if newLevel < oldLevel then return end

    local player = playerById(citizenid)
    if not player or player.PlayerData.job.name ~= jobName or not player.PlayerData.job.isboss then
        SetAllowedBossSections(citizenid, jobName, stored)
        return
    end
    local merged = { table.unpack(stored) }
    for _, key in ipairs(GetAllowedBossSections(citizenid, jobName)) do merged[#merged + 1] = key end
    SetAllowedBossSections(citizenid, jobName, merged)
end

exports('GetAllowedBossSections', GetAllowedBossSections)
exports('HasBossPermission', function(source, section)
    return HasBossPermission(QBCore.Functions.GetPlayer(source), section)
end)

QBCore.Functions.CreateCallback('shift_management:server:getBossSections', function(source, cb, targetCitizenid)
    local actor = QBCore.Functions.GetPlayer(source)
    if not actor then cb({}) return end
    local cid = targetCitizenid or actor.PlayerData.citizenid
    if cid ~= actor.PlayerData.citizenid then
        if not HasBossPermission(actor, 'manage_access') or not CanManageEmployee(actor, playerById(cid)) then cb({}) return end
    end
    cb(GetAllowedBossSections(cid, actor.PlayerData.job.name))
end)

local function setSections(source, targetCitizenid, sections)
    local actor = QBCore.Functions.GetPlayer(source)
    local target = playerById(targetCitizenid)
    if not HasBossPermission(actor, 'manage_access') or not CanManageEmployee(actor, target) then
        return { ok = false, message = 'Du kan bare administrere tilganger for lavere rangerte ansatte i egen jobb.' }
    end
    if type(sections) ~= 'table' or #sections > #Config.BossSections then
        return { ok = false, message = 'Ugyldige tilganger.' }
    end
    local jobName = actor.PlayerData.job.name
    local actorHas = {}
    for _, key in ipairs(GetAllowedBossSections(actor.PlayerData.citizenid, jobName)) do actorHas[key] = true end
    local selected, final = {}, {}
    for _, key in ipairs(sections) do
        if type(key) ~= 'string' or not actorHas[key] then
            return { ok = false, message = 'Du kan bare delegere rettigheter du selv har.' }
        end
        selected[key] = true
        final[#final + 1] = key
    end
    -- Faner aktøren selv ikke har, vises ikke for aktøren og skal derfor ikke røres:
    -- de beholdes slik en høyere sjef satte dem.
    for _, key in ipairs(GetAllowedBossSections(targetCitizenid, jobName)) do
        if not actorHas[key] and not selected[key] then
            selected[key] = true
            final[#final + 1] = key
        end
    end
    if selected.manage_access and not selected.employees then
        return {ok=false, message='Velg også Ansatte for å kunne administrere sjefsmenytilganger.'}
    end
    SetAllowedBossSections(targetCitizenid, jobName, final)
    if target.PlayerData.source then TriggerClientEvent('shift_management:client:accessChanged', target.PlayerData.source) end
    return { ok = true, message = 'Sjefsmenytilganger lagret.' }
end

QBCore.Functions.CreateCallback('shift_management:server:setBossSections', function(source, cb, cid, sections)
    cb(setSections(source, cid, sections))
end)
RegisterNetEvent('shift_management:server:setBossSections', function(cid, sections)
    local result = setSections(source, cid, sections)
    TriggerClientEvent('QBCore:Notify', source, result.message, result.ok and 'success' or 'error')
end)
