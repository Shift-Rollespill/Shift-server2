-- Reparasjonsbenk for politiet. Serveren sjekker jobb, vakt, avstand og at ingen mekanikere er på vakt.
local lastRepair = {}

local function allowedJob(src)
    local p = exports.qbx_core:GetPlayer(src)
    local job = p and p.PlayerData.job
    return job and (Config.Jobs[job.name] or Config.Jobs[job.type]) and job.onduty or false
end

local function mechanicsOnDuty()
    local total = 0
    for _, job in ipairs(Config.MechanicJobs) do
        local count = exports.qbx_core:GetDutyCountJob(job)
        total = total + (count or 0)
    end
    return total
end

local function nearBench(src, index)
    local bench = Config.Benches[tonumber(index) or -1]
    local ped = GetPlayerPed(src)
    if not bench or not ped or ped == 0 then return false end
    return #(GetEntityCoords(ped) - bench.coords) <= bench.radius + 2.0
end

--- Kan spilleren bruke benken nå? Svarer med en grunn hvis ikke.
lib.callback.register('shift_politireparasjon:canRepair', function(src, index)
    if not allowedJob(src) then return false, 'job' end
    if not nearBench(src, index) then return false, 'far' end
    if mechanicsOnDuty() > 0 then return false, 'mechanics' end
    if lastRepair[src] and os.time() - lastRepair[src] < Config.CooldownSeconds then return false, 'cooldown' end
    return true
end)

--- Etter at reparasjonen er ferdig: samme sjekker igjen, så klienten får lov til å reparere.
lib.callback.register('shift_politireparasjon:finish', function(src, index)
    if not allowedJob(src) or not nearBench(src, index) or mechanicsOnDuty() > 0 then return false end
    lastRepair[src] = os.time()
    return true
end)

AddEventHandler('playerDropped', function() lastRepair[source] = nil end)
