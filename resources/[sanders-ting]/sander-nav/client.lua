--- @type QBCore
local QBCore = exports['qb-core']:GetCoreObject()

--- Sender inn søknad
--- @param job string
--- @param header string
--- @param questions table
local function DoApplication(job, header, questions)
    local input = lib.inputDialog(header, questions)
    if not input then
        lib.notify({
            title = 'Jobbsøknad',
            description = 'Søknaden ble ikke sendt',
            type = 'error'
        })
        return
    end

    lib.notify({
        title = 'Jobbsøknad',
        description = 'Søknaden ble sendt!',
        type = 'success'
    })

    TriggerServerEvent("jobApp:apply", job, json.encode(input))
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

--- Viser søknader i sjefsmeny
RegisterNetEvent('jobApp:client:viewApplications', function(job)
    QBCore.Functions.TriggerCallback('jobApp:getApplications', function(apps)
        local opts = {}

        for _, v in pairs(apps or {}) do
            if v.job == job then
                table.insert(opts, {
                    title = v.name,
                    description = 'Trykk for detaljer',
                    icon = 'file',
                    onSelect = function()
                        TriggerEvent('jobApp:client:applicationInfo', v)
                    end
                })
            end
        end

        if #opts == 0 then
            table.insert(opts, {
                title = 'Ingen søknader',
                icon = 'circle-xmark',
                description = 'Det er ingen søknader enda.'
            })
        end

        lib.registerContext({
            id = 'view_apps',
            title = 'Søknader - ' .. job,
            options = opts
        })

        lib.showContext('view_apps')
    end)
end)

--- Viser detaljer for én søknad
RegisterNetEvent('jobApp:client:applicationInfo', function(apply)
    local decoded = type(apply.info) == "table" and apply.info or json.decode(apply.info or '{}')

    lib.registerContext({
        id = 'app_info',
        title = apply.name,
        options = {
            {
                title = 'Se søknad',
                description = 'Klikk for å lese',
                icon = 'eye',
                onSelect = function()
                    lib.inputDialog('Søknad fra ' .. apply.name, decoded)
                end
            },
            {
                title = 'Slett søknad',
                description = 'Fjern denne søknaden',
                icon = 'trash',
                onSelect = function()
                    TriggerServerEvent('jobApp:deleteApplication', apply.id)
                end
            }
        }
    })

    lib.showContext('app_info')
end)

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
