-- Paycheck withdrawal is disabled. Salaries are paid directly to bank by qbx_core.

-- Jobbsøknader (flyttet inn fra sander-nav).
local QBCore = exports['qb-core']:GetCoreObject()

--- Henter spillerens LB-Phone-nummer fra serveren (synkront, via promise)
--- @return string|nil
local function getPhoneNumber()
    local p = promise.new()
    QBCore.Functions.TriggerCallback('jobApp:server:getPhoneNumber', function(number)
        p:resolve(number)
    end)
    return Citizen.Await(p)
end

--- Sender inn søknad
--- @param job string
--- @param header string
--- @param questions table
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

    -- lib.inputDialog sin egen bekreft-knapp henter teksten fra ox_lib sin globale
    -- locale.ui.confirm, som deles av alle andre skript på serveren som bruker samme
    -- dialog — den kan ikke endres kun for dette skjemaet. Legger derfor til et eget
    -- siste steg med en "Send inn"-knapp rett før søknaden faktisk sendes.
    local confirmed = lib.alertDialog({
        header = 'Send søknad',
        content = ('Send inn søknaden til **%s**?'):format(header),
        centered = true,
        cancel = true,
        labels = { cancel = 'Avbryt', confirm = 'Send inn' }
    })

    if confirmed ~= 'confirm' then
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

local navPed
local navPedInitialized = false
local isLoggedIn = LocalPlayer.state.isLoggedIn

local function removeNavPed()
    if navPed and DoesEntityExist(navPed) then
        DeleteEntity(navPed)
    end
    navPed = nil
end

--- Setter opp NAV-ped og blip
function StartUpPed()
    -- Uten denne sjekken spawnes en ny ped hver gang OnPlayerLoaded fyres (f.eks. ved
    -- karakterbytte), og ved en ren `restart shift_nav` mens spilleren alt er innlogget
    -- fyres ikke OnPlayerLoaded i det hele tatt, så peden ville aldri dukket opp uten
    -- late-init-sjekken lenger ned.
    if navPedInitialized then return end
    navPedInitialized = true

    local coords = Config.Nav

    lib.requestModel('a_f_y_business_01')
    navPed = CreatePed(3, 'a_f_y_business_01', coords.x, coords.y, coords.z - 1.0, coords.w, false, true)
    FreezeEntityPosition(navPed, true)
    SetEntityInvincible(navPed, true)
    SetBlockingOfNonTemporaryEvents(navPed, true)
    SetModelAsNoLongerNeeded('a_f_y_business_01')

    exports.ox_target:addLocalEntity(navPed, {{
        icon = 'fas fa-comments-dollar',
        label = 'Søk på jobb',
        event = 'jobApp:openJobs'
    }})
end

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    isLoggedIn = true
    Wait(1000)
    StartUpPed()
end)

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    isLoggedIn = false
    navPedInitialized = false
    removeNavPed()
end)

-- Dekker resource-restart mens spilleren allerede er innlogget (OnPlayerLoaded fyres da ikke igjen).
CreateThread(function()
    if not isLoggedIn then return end
    StartUpPed()
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    removeNavPed()
end)
