local QBCore = exports['qb-core']:GetCoreObject()
local activeCam = nil
local currentPed = nil
local openedFromPed = false
local isMenuOpen = false

--- Sørger for å stoppe kontrollfrys og kamera ved meny-lukk
lib.onClose = function(id)
    isMenuOpen = false
    closeCam()
end

--- Sjekker om spilleren har en lisens basert på metadata
---@param licenseType string F.eks. 'weapon' eller 'id'
---@return boolean
function hasMetadataLicense(licenseType)
    local playerData = QBCore.Functions.GetPlayerData()
    local licences = playerData.metadata and playerData.metadata.licences
    return licences and licences[licenseType] == true
end


--- Håndterer lisenskjøp med alle nødvendige sjekker
---@param itemType string Itemnavn i inventory
---@param label string Visningsnavn
function handleLicensePurchase(itemType, label)
    if isMenuOpen then return end
isMenuOpen = true
    local player = QBCore.Functions.GetPlayerData()
    local licences = player.metadata and player.metadata.licences or {}
    local itemExists = exports.ox_inventory:Search('slots', itemType)
    local hasItem = itemExists and #itemExists > 0

    -- ❌ Dobbel-ID-kort
    if itemType == "id_card" and hasItem then
        lib.notify({
            title = "Lisenser",
            description = "Du har allerede et ID-kort.",
            type = "error"
        })
        isMenuOpen = false
        closeCam()
        return
    end

    -- ❌ Mangler metadata for våpenlisens
    if itemType == "weaponlicense" and licences.weapon ~= true then
        lib.notify({
            title = "Lisenser",
            description = "Du mangler våpenlisens godkjent i systemet.",
            type = "error"
        })
        isMenuOpen = false
        closeCam()
        return
    end

    if itemType == "lawyerpass" and licences.lawyer ~= true then
        lib.notify({
            title = "Lisenser",
            description = "Du mangler godkjenning som advokat i systemet.",
            type = "error"
        })
        isMenuOpen = false
        closeCam()
        return
    end
    

    -- 💵 Sjekk penger før dialog
    local price = Config.LicensePrices[itemType]
    local cash = player.money and player.money.cash or 0
    local bank = player.money and player.money.bank or 0

    if cash < price and bank < price then
        lib.notify({
            title = "Lisenser",
            description = ("Du har ikke nok penger (%s kr kreves)."):format(price),
            type = "error"
        })
        isMenuOpen = false
        closeCam()
        return
    end

    -- 💳 Velg betalingsmåte
    local choice = lib.alertDialog({
        header = 'Velg betalingsmåte',
        content = 'Hvordan vil du betale?',
        centered = true,
        cancel = true,
        labels = {
            confirm = 'Kontanter',
            cancel = 'Kort'
        }
    })

    if not choice then
        lib.notify({ title = 'Avbrutt', type = 'error' })
        return
    end

    local confirmed = lib.alertDialog({
        header = 'Bekreft kjøp',
        content = ('Er du sikker på at du vil kjøpe %s?'):format(label),
        centered = true,
        cancel = true
    })

    if not confirmed then
        lib.notify({ title = 'Kjøp avbrutt', type = 'error' })
        return
    end

    -- 📤 Send til server
    TriggerServerEvent('police_lobby:buyLicense', itemType, choice == 'confirm' and 'cash' or 'bank')

    isMenuOpen = false
    closeCam()
end


local freezeThread

function freezePlayerControls()
    if freezeThread then return end
    freezeThread = CreateThread(function()
        while isMenuOpen do
            DisableControlAction(0, 1, true)
            DisableControlAction(0, 2, true)
            DisableControlAction(0, 30, true)
            DisableControlAction(0, 31, true)
            DisableControlAction(0, 21, true)
            DisableControlAction(0, 24, true)
            DisableControlAction(0, 25, true)
            DisableControlAction(0, 22, true)
            DisableControlAction(0, 44, true)
            DisableControlAction(0, 37, true)
            Wait(0)
        end
        freezeThread = nil
    end)
end


-- === Ped-spawn ===
CreateThread(function()
    while not NetworkIsSessionStarted() do Wait(0) end

    for _, data in pairs(Config.Peds) do
        local model = joaat(data.model)
        RequestModel(model)
        while not HasModelLoaded(model) do Wait(0) end

        local ped = CreatePed(0, model, data.coords.x, data.coords.y, data.coords.z - 1.0, data.coords.w, false, true)
        FreezeEntityPosition(ped, true)
        SetEntityInvincible(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)

        exports.ox_target:addLocalEntity(ped, {
            {
                label = data.label,
                icon = 'fas fa-user-shield',
                onSelect = function()
                    openPedCamera(ped, data.camOffset)
                    currentPed = data
                    showIntroText(data)
                end
            }
        })
    end
end)

-- === Kamera ===
function openPedCamera(ped, offset)
    closeCam()
    local coords = GetEntityCoords(ped)
    local target = coords + offset
    local cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    SetCamCoord(cam, target.x, target.y, target.z)
    PointCamAtCoord(cam, coords.x, coords.y, coords.z + 0.9)
    SetCamActive(cam, true)
    RenderScriptCams(true, true, 500, true, true)
    activeCam = cam
end

function closeCam()
    if activeCam then
        RenderScriptCams(false, true, 500, true, true)
        DestroyCam(activeCam, false)
        activeCam = nil
    end
end

-- === Intro-tekst ===
function showIntroText(data)
    local text = (data.introText or "Hva gjelder henvendelsen?") .. "\n\n[E] Gå videre    [X] Avbryt"

    lib.showTextUI(text, {
        position = "bottom-center",
        icon = "question"
    })

    isMenuOpen = true
    freezePlayerControls()

    CreateThread(function()
        while true do
            if IsControlJustReleased(0, 38) then -- E
                lib.hideTextUI()
                showLobbyMenu(data)
                break
            elseif IsControlJustReleased(0, 73) then -- X
                lib.hideTextUI()
                isMenuOpen = false
                closeCam()
                break
            end
            Wait(0)
        end
    end)
end

local lastDispatchCall = 0
local DISPATCH_COOLDOWN = 5 * 60 * 1000  -- 5 minutter i millisekunder

function showLobbyMenu(data)
    lib.hideTextUI()
    openedFromPed = true
    isMenuOpen = true
    freezePlayerControls()

    local currentTime = GetGameTimer()
    local secondsRemaining = (lastDispatchCall + DISPATCH_COOLDOWN) - currentTime
    local isCooldown = secondsRemaining > 0
    local cooldownText = nil

    if isCooldown then
        local minutes = math.floor(secondsRemaining / 1000 / 60)
        local seconds = math.floor((secondsRemaining / 1000) % 60)
        cooldownText = ("Tilgjengelig igjen om %d min %02d sek."):format(minutes, seconds)
    end

    lib.registerContext({
        id = "police_menu_" .. data.locationId,
        title = "Hva gjelder henvendelsen?",
        options = {
            {
                title = "Skriv anmeldelse",
                icon = "file",
                onSelect = function()
                    local player = QBCore.Functions.GetPlayerData()
                    local name = player.charinfo and (player.charinfo.firstname .. " " .. player.charinfo.lastname) or "Ukjent spiller"

                    local input = lib.inputDialog("Anmeldelse", {
                        { type = "input", label = "Hva skjedde?", required = true },
                        { type = "input", label = "Når og hvor?", required = true },
                        { type = "input", label = "Telefon", required = true }
                    })

                    if input then
                        TriggerServerEvent("police_lobby:submitReport", {
                            location = data.locationId,
                            reason = input[1],
                            timeplace = input[2],
                            phone = input[3],
                            name = name
                        })
                        lib.notify({ title = "Anmeldelse sendt", type = "success" })
                    end

                    isMenuOpen = false
                    closeCam()
                end
            },
            {
                title = "Intervju-tider",
                icon = "calendar",
                onSelect = function()
                    TriggerServerEvent("police_lobby:getInterviews")
                end
            },
            {
                title = "Kjøp lisenser",
                icon = "id-card",
                onSelect = function()
                    lib.registerContext({
                        id = "license_purchase_menu",
                        title = "Lisenskontor",
                        options = {
                            {
                                title = "Kjøp ID-kort",
                                icon = "id-card",
                                onSelect = function()
                                    local choice = lib.alertDialog({
                                        header = 'Velg betalingsmåte',
                                        content = 'Ønsker du å betale med kontanter eller kort?',
                                        centered = true,
                                        cancel = true,
                                        labels = {
                                            confirm = 'Kontanter',
                                            cancel = 'Kort'
                                        }
                                    })
            
                                    if not choice then
                                        lib.notify({ title = 'Avbrutt', type = 'error' })
                                        return
                                    end
            
                                    local bekreft = lib.alertDialog({
                                        header = 'Bekreft kjøp',
                                        content = 'Er du sikker på at du vil kjøpe ID-kortet?',
                                        centered = true,
                                        cancel = true,
                                        labels = {
                                            confirm = 'Send',
                                            cancel = 'Avbryt'
                                        }
                                    })
            
                                    if not bekreft then
                                        lib.notify({ title = 'Kjøp avbrutt', type = 'error' })
                                        return
                                    end
            
                                    TriggerServerEvent('police_lobby:buyLicense', 'id_card', choice == 'confirm' and 'cash' or 'bank')
                                    isMenuOpen = false
                                    closeCam()
                                end
                            },
                            {
                                title = "Kjøp Våpenlisens",
                                icon = "gun",
                                onSelect = function()
                                    local choice = lib.alertDialog({
                                        header = 'Velg betalingsmåte',
                                        content = 'Ønsker du å betale med kontanter eller kort?',
                                        centered = true,
                                        cancel = true,
                                        labels = {
                                            confirm = 'Kontanter',
                                            cancel = 'Kort'
                                        }
                                    })
            
                                    if not choice then
                                        lib.notify({ title = 'Avbrutt', type = 'error' })
                                        return
                                    end
            
                                    local bekreft = lib.alertDialog({
                                        header = 'Bekreft kjøp',
                                        content = 'Er du sikker på at du vil kjøpe våpenlisens?',
                                        centered = true,
                                        cancel = true,
                                        labels = {
                                            confirm = 'Send',
                                            cancel = 'Avbryt'
                                        }
                                    })
            
                                    if not bekreft then
                                        lib.notify({ title = 'Kjøp avbrutt', type = 'error' })
                                        return
                                    end
            
                                    TriggerServerEvent('police_lobby:buyLicense', 'weaponlicense', choice == 'confirm' and 'cash' or 'bank')
                                    isMenuOpen = false
                                    closeCam()
                                end
                            },
                            {
                                title = "Kjøp Advokatlisens",
                                icon = "balance-scale",
                                onSelect = function()
                                    local choice = lib.alertDialog({
                                        header = 'Velg betalingsmåte',
                                        content = 'Ønsker du å betale med kontanter eller kort?',
                                        centered = true,
                                        cancel = true,
                                        labels = {
                                            confirm = 'Kontanter',
                                            cancel = 'Kort'
                                        }
                                    })
            
                                    if not choice then
                                        lib.notify({ title = 'Avbrutt', type = 'error' })
                                        return
                                    end
            
                                    local bekreft = lib.alertDialog({
                                        header = 'Bekreft kjøp',
                                        content = 'Er du sikker på at du vil kjøpe advokatlisens?',
                                        centered = true,
                                        cancel = true,
                                        labels = {
                                            confirm = 'Send',
                                            cancel = 'Avbryt'
                                        }
                                    })
            
                                    if not bekreft then
                                        lib.notify({ title = 'Kjøp avbrutt', type = 'error' })
                                        return
                                    end
            
                                    TriggerServerEvent('police_lobby:buyLicense', 'lawyerpass', choice == 'confirm' and 'cash' or 'bank')
                                    isMenuOpen = false
                                    closeCam()
                                end
                            },
                            {
                                title = "Tilbake",
                                icon = "arrow-left",
                                onSelect = function()
                                    showLobbyMenu(data)
                                end
                            }
                        }
                    })
            
                    lib.showContext("license_purchase_menu")
                end
            }
            ,

            {
                title = "Tilkall betjent",
                icon = "bell",
                description = cooldownText,
                disabled = isCooldown,
                onSelect = function()
                    local currentTime = GetGameTimer()
                    local secondsRemaining = (lastDispatchCall + DISPATCH_COOLDOWN) - currentTime

                    if secondsRemaining > 0 then
                        local minutes = math.floor(secondsRemaining / 1000 / 60)
                        local seconds = math.floor((secondsRemaining / 1000) % 60)

                        lib.notify({
                            title = "Vennligst vent",
                            description = ("Du kan tilkalle betjent igjen om %d min %02d sek."):format(minutes, seconds),
                            type = "error"
                        })
                        return
                    end

                    lastDispatchCall = currentTime
                    exports['ps-dispatch']:mrpdmessage()
                    isMenuOpen = false
                    closeCam()

                    lib.notify({
                        title = "Betjent tilkalt",
                        description = "En betjent er varslet og vil komme så snart som mulig.",
                        type = "inform"
                    })
                end
            },

            {
                title = "Lukk",
                icon = "xmark",
                onSelect = function()
                    isMenuOpen = false
                    closeCam()
                end
            }
        }
    })

    lib.showContext("police_menu_" .. data.locationId)
end

-- === Terminal-spawn ===
CreateThread(function()
    for _, data in ipairs(Config.Terminals) do
        local model = joaat(data.prop)
        RequestModel(model)
        while not HasModelLoaded(model) do Wait(0) end

        local obj = CreateObject(model, data.coords.x, data.coords.y, data.coords.z - 1.0, false, false, false)
        SetEntityHeading(obj, data.heading or 0.0)
        FreezeEntityPosition(obj, true)
        SetEntityInvincible(obj, true)

        exports.ox_target:addLocalEntity(obj, {
            {
                label = data.label,
                icon = "fas fa-folder-open",
                onSelect = function()
                    openedFromPed = false
                    isMenuOpen = true

                    lib.registerContext({
                        id = "police_terminal_menu",
                        title = "Terminal",
                        options = {
                            {
                                title = "Klager",
                                icon = "file",
                                onSelect = function()
                                    TriggerServerEvent("police_lobby:requestReports")
                                end
                            },
                            {
                                title = "Intervju-tider",
                                icon = "calendar",
                                onSelect = function()
                                    TriggerServerEvent("police_lobby:getInterviews")
                                end
                            },
                            {
                                title = "Legg til intervju",
                                icon = "plus",
                                onSelect = function()
                                    local input = lib.inputDialog("Nytt intervju", {
                                        { type = "input", label = "Dato (DD.MM)", required = true },
                                        { type = "input", label = "Klokkeslett (TT:MM)", required = true },
                                        { type = "input", label = "Sted", required = true }
                                    })
                            
                                    if not input then return end
                            
                                    -- Valider dato
                                    local day, month = input[1]:match("^(%d%d?)%.(%d%d?)$")
                                    day, month = tonumber(day), tonumber(month)
                                    if not (day and month and day >= 1 and day <= 31 and month >= 1 and month <= 12) then
                                        lib.notify({
                                            title = "Ugyldig dato",
                                            description = "Bruk formatet DD.MM – f.eks. 24.06",
                                            type = "error"
                                        })
                                        return
                                    end
                            
                                    -- Valider klokkeslett
                                    local hours, minutes = input[2]:match("^(%d%d?):(%d%d)$")
                                    hours, minutes = tonumber(hours), tonumber(minutes)
                                    if not (hours and minutes and hours >= 0 and hours <= 23 and minutes >= 0 and minutes <= 59) then
                                        lib.notify({
                                            title = "Ugyldig klokkeslett",
                                            description = "Bruk formatet TT:MM – f.eks. 14:30",
                                            type = "error"
                                        })
                                        return
                                    end
                            
                                    -- Send til server
                                    local formattedDate = string.format("%02d.%02d", day, month)
                                    local formattedTime = string.format("%02d:%02d", hours, minutes)
                                    local location = input[3]
                            
                                    TriggerServerEvent("police_lobby:addInterview", {
                                        date = formattedDate,
                                        time = formattedTime,
                                        location = location
                                    })
                            
                                    lib.notify({ title = "Intervju lagt til", type = "success" })
                                end
                            }                             
                        }
                    })

                    lib.showContext("police_terminal_menu")
                end,
                canInteract = function()
                    local player = QBCore.Functions.GetPlayerData()
                    return player and player.job and player.job.name == Config.BossAccess.job
                end
            }
        })
    end
end)

-- === Klagerapporter ===
RegisterNetEvent("police_lobby:client:showReportList", function(contextOptions)
    for _, option in ipairs(contextOptions) do
        option.onSelect = function()
            TriggerServerEvent("police_lobby:getReportDetails", option.args.reportId)
        end
    end

    lib.registerContext({
        id = "police_reports_context",
        title = "Anmeldelser",
        options = contextOptions
    })

    lib.showContext("police_reports_context")
end)

RegisterNetEvent("police_lobby:client:showReportDetails", function(report)
    local options = {
        { title = "Navn", description = report.title or "-", icon = "user" },
        { title = "Telefon", description = report.phone or "-", icon = "phone" },
        { title = "Innsendt", description = report.submitted_at or "-", icon = "calendar" },
        { title = "Tid og sted", description = report.timeplace or "-", icon = "clock" },
        { title = "Sted-ID", description = report.location or "-", icon = "map" },
        { title = "Hendelsesforløp", description = report.reason or "-", icon = "file" },
        {
            title = "Slett",
            icon = "trash",
            onSelect = function()
                TriggerServerEvent("police_lobby:deleteReport", report.id)
                TriggerServerEvent("police_lobby:requestReports")
            end
        },
        {
            title = "Tilbake",
            icon = "arrow-left",
            onSelect = function()
                TriggerServerEvent("police_lobby:requestReports")
            end
        }
    }

    lib.registerContext({
        id = "report_details_context",
        title = "Politiet | Anmeldelse",
        options = options
    })

    lib.showContext("report_details_context")
end)

-- === Intervju-tider ===
RegisterNetEvent("police_lobby:client:showInterviews", function(interviewData)
    local options = {}

    if not interviewData or #interviewData == 0 then
        options[#options+1] = {
            title = "Ingen planlagte intervjuer",
            icon = "circle-xmark",
            readOnly = true
        }
    else
        for _, interview in ipairs(interviewData) do
            local date = interview.date or "Ukjent"
            local time = interview.time or "Ukjent"
            local location = interview.location or "Ukjent"

            options[#options+1] = {
                title = ("%s kl %s"):format(date, time),
                description = location,
                icon = "calendar"
            }
        end
    end

    options[#options+1] = {
        title = "Tilbake",
        icon = "arrow-left",
        onSelect = function()
            isMenuOpen = true
            if openedFromPed and currentPed then
                showLobbyMenu(currentPed)
            else
                lib.showContext("police_terminal_menu")
            end
        end
    }
    

    lib.registerContext({
        id = "interview_list",
        title = "Intervju-tider",
        options = options
    })

    lib.showContext("interview_list")
end)
