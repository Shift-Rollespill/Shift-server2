-- Hvem får gjøre hva. Alt appen gjør sjekkes her på serveren.
Access = {}

function Access.name(player)
    local c = player and player.PlayerData.charinfo
    return c and ('%s %s'):format(c.firstname or '', c.lastname or ''):gsub('^%s+', ''):gsub('%s+$', '') or 'Ukjent'
end

function Access.notify(src, kind, text, title)
    TriggerClientEvent('ox_lib:notify', src, { type = kind, title = title or 'Bilforhandler', description = text })
end

--- Ansatt hos en forhandler (på vakt hvis Config.RequireDuty).
---@return table? player, string? dealer, table? cfg, integer grade, boolean isBoss
function Access.employee(src)
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return nil, nil, nil, 0, false end
    local job = player.PlayerData.job
    local cfg = job and Config.Dealerships[job.name]
    if not cfg then return nil, nil, nil, 0, false end
    if Config.RequireDuty and not job.onduty then return nil, nil, nil, 0, false end
    local grade = type(job.grade) == 'table' and (job.grade.level or 0) or (job.grade or 0)
    local boss = job.isboss == true or grade >= (cfg.bossGrade or Config.BossGrade)
    return player, job.name, cfg, grade, boss
end

--- Ansatt som sitter ved en FruitOS-maskin med bilforhandler-appen for sin forhandler.
function Access.atApp(src)
    local player, dealer, cfg, grade, boss = Access.employee(src)
    if not player then return nil end
    if GetResourceState('shift_fruitos') ~= 'started' then return nil end
    local ok, _, _, params = exports.shift_fruitos:PlayerHasApp(src, Config.AppId)
    if not ok then return nil end
    if params and params.dealer and params.dealer ~= dealer then return nil end
    return player, dealer, cfg, grade, boss
end

function Access.distance(a, b)
    local pa, pb = GetPlayerPed(a), GetPlayerPed(b)
    if pa == 0 or pb == 0 then return math.huge end
    return #(GetEntityCoords(pa) - GetEntityCoords(pb))
end

--- Ansatte (online) hos forhandleren.
function Access.employees(dealer)
    local out = {}
    for _, src in ipairs(GetPlayers()) do
        src = tonumber(src)
        local player = exports.qbx_core:GetPlayer(src)
        if player and player.PlayerData.job and player.PlayerData.job.name == dealer then out[#out + 1] = src end
    end
    return out
end

--- Verktøyene (/forskjerm, /forshowroom …). Config.RequireAdmin = false slipper alle til.
function Access.isAdmin(src)
    return src == 0 or Config.RequireAdmin == false or IsPlayerAceAllowed(src, Config.AdminAce)
end
