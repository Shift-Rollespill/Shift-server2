--- @type QBCore
local QBCore = exports['qb-core']:GetCoreObject()

--- Sender inn søknad
--- @param job string
--- @param header string
--- @param questions table
--- Henter spillerens LB-Phone-nummer fra serveren (synkront, via promise)
--- @return string|nil
local function getPhoneNumber()
    local p = promise.new()
    QBCore.Functions.TriggerCallback('jobApp:server:getPhoneNumber', function(number)
        p:resolve(number)
    end)
    return Citizen.Await(p)
end

local function DoApplication(job, header, questions)
    -- Telefonnummer skal alltid være spillerens eget LB-Phone-nummer og ikke redigerbart i
    -- søknadsskjemaet.
    local phoneNumber = getPhoneNumber()
    local rows = {}
    for i, question in ipairs(questions) do
        rows[i] = question
        if question.label == 'Telefonnummer' then
            rows[i] = {
                type = question.type,
                label = question.label,
                required = question.required,
                default = phoneNumber or '',
                disabled = true,
            }
        end
    end

    local input = lib.inputDialog(header, rows)
    if not input then
        lib.notify({
            title = 'Jobbsøknad',
            description = 'Søknaden ble ikke sendt',
            type = 'error'
        })
        return
    end

    -- Kobler hvert svar til spørsmålsteksten det hørte til, i stedet for en løs liste
    local answers = {}
    for i, question in ipairs(questions) do
        answers[#answers + 1] = {
            question = question.label,
            answer = input[i]
        }
    end

    lib.notify({
        title = 'Jobbsøknad',
        description = 'Søknaden ble sendt!',
        type = 'success'
    })

    TriggerServerEvent("jobApp:apply", job, json.encode(answers))
end

--- Åpner NAV-meny for søknader
RegisterNetEvent('jobApp:openJobs', function()
    local options = {}

    for k, v in pairs(Config.Workplaces) do
        options[#options + 1] = {
            title = v.label,
            description = v.description,
            icon = 'briefcase',
            onSelect = function()
                DoApplication(k, v.label, Config.ApplicationSettings.Questions)
            end
        }
    end

    lib.registerContext({
        id = 'nav_jobs',
        title = 'NAV',
        options = options
    })

    lib.showContext('nav_jobs')
end)

-- Søknader vises og behandles nå i shift_management sitt NUI (se jobApp:server:getApplicationsForJob
-- / jobApp:server:setStatus / jobApp:server:setNotes i server.lua) i stedet for her.

--- Setter opp NAV-ped og blip
function StartUpPed()
    local coords = Config.Nav
    -- local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
    -- SetBlipSprite(blip, 475)
    -- SetBlipDisplay(blip, 2)
    -- SetBlipScale(blip, 0.8)
    -- SetBlipAsShortRange(blip, true)
    -- SetBlipColour(blip, 82)
    -- BeginTextCommandSetBlipName('STRING')
    -- AddTextComponentSubstringPlayerName('NAV')
    -- EndTextCommandSetBlipName(blip)

    lib.requestModel('a_f_y_business_01')
    local ped = CreatePed(3, 'a_f_y_business_01', coords.x, coords.y, coords.z - 1.0, coords.w, false, true)
    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)

    exports.ox_target:addLocalEntity(ped, {{
        icon = 'fas fa-comments-dollar',
        label = 'Søk på jobb',
        event = 'jobApp:openJobs'
    }})
end

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    Wait(1000)
    StartUpPed()
end)
