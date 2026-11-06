-- Vakt-punkter med ox_target. Selve vaktbyttet skjer på serveren (shift_police:toggleDuty).
local punkter = lib.load("data.duty")

local paaVakt = false

local function oppdater(job)
    paaVakt = job and job.onduty or false
end

oppdater((exports.qbx_core:GetPlayerData() or {}).job)
RegisterNetEvent("QBCore:Client:OnPlayerLoaded", function() oppdater(exports.qbx_core:GetPlayerData().job) end)
RegisterNetEvent("QBCore:Client:OnJobUpdate", oppdater)
RegisterNetEvent("QBCore:Client:SetDuty", function(duty) paaVakt = duty end)

local function bytt(index)
    local paa = lib.callback.await("shift_police:toggleDuty", false, index)
    if paa == nil then return end
    lib.notify({
        title = "Vakt",
        description = paa and "Du er nå på vakt." or "Du er nå av vakt.",
        type = paa and "success" or "inform",
    })
end

for index, punkt in ipairs(punkter) do
    exports.ox_target:addSphereZone({
        coords = punkt.coords,
        radius = punkt.radius or 0.8,
        options = {
            {
                name = "shift_police_paa_vakt",
                label = "Gå på vakt",
                icon = "fa-solid fa-user-check",
                groups = punkt.jobber,
                canInteract = function() return not paaVakt end,
                onSelect = function() bytt(index) end,
            },
            {
                name = "shift_police_av_vakt",
                label = "Gå av vakt",
                icon = "fa-solid fa-user-xmark",
                groups = punkt.jobber,
                canInteract = function() return paaVakt end,
                onSelect = function() bytt(index) end,
            },
        },
    })
end
