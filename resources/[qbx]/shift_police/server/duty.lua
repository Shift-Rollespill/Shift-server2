-- Serverside vaktbytte for vakt-punktene i data/duty.lua. Klienten sender bare hvilket
-- punkt; jobb, grad og avstand sjekkes her.
local punkter = lib.load("data.duty")

local MAKS_AVSTAND = 4.0
local COOLDOWN = 2000
local sist = {}

lib.callback.register('shift_police:toggleDuty', function(src, index)
    local punkt = punkter[tonumber(index) or 0]
    if not punkt then return nil end

    local naa = GetGameTimer()
    if sist[src] and naa - sist[src] < COOLDOWN then return nil end
    sist[src] = naa

    local player = exports.qbx_core:GetPlayer(src)
    if not player then return nil end
    local job = player.PlayerData.job
    local minGrad = punkt.jobber[job.name]
    if not minGrad or (job.grade and job.grade.level or 0) < minGrad then return nil end

    local pos = GetEntityCoords(GetPlayerPed(src))
    if #(pos - punkt.coords.xyz) > (punkt.radius or 0.8) + MAKS_AVSTAND then return nil end

    local paa = not job.onduty
    exports.qbx_core:SetJobDuty(src, paa)
    return paa
end)

AddEventHandler('playerDropped', function()
    sist[source] = nil
end)
