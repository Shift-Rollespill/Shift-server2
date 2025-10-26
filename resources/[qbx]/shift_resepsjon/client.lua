local QBCore = exports['qb-core']:GetCoreObject()
local activeCam = nil
local currentPed = nil
local openedFromPed = false
local isMenuOpen = false

--- Enkel formattering av dato på client siden
---@param unixTimestamp number
---@return string
function FormatDate(unixTimestamp)
    if not unixTimestamp or type(unixTimestamp) ~= "number" then
        return "Valgt dato"
    end

    local date = os and os.date -- failsafe hvis noen gjenoppretter os i runtime
    if not date then
        -- bruk natives hvis os ikke finnes (FiveM client)
        local d = GetClockDayOfMonth()
        local m = GetClockMonth() + 1
        local y = GetClockYear()
        return string.format("%02d.%02d.%d", d, m, y)
    end

    return date("%d.%m.%Y", unixTimestamp)
end

CreateThread(function()
    while isMenuOpen do
        if IsControlJustPressed(0, 177) then -- Escape (X)
            lib.hideTextUI()  -- Skjuler tekstgrensesnitt
            isMenuOpen = false
            closeCam()         -- Lukk kamera
            break
        end
        Wait(0)
    end
end)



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

    -- License validation
    if itemType == "id_card" and hasItem then
        return notifyAndClose("Du har allerede et ID-kort.")
    end

    if itemType == "weaponlicense" and licences.weapon ~= true then
        return notifyAndClose("Du mangler våpenlisens godkjent i systemet.")
    end

    if itemType == "lawyerpass" and licences.lawyer ~= true then
        return notifyAndClose("Du mangler godkjenning som advokat i systemet.")
    end

    local price = Config.LicensePrices[itemType]
    local cash = player.money and player.money.cash or 0
    local bank = player.money and player.money.bank or 0

    if cash < price and bank < price then
        return notifyAndClose(("Du har ikke nok penger (%s kr kreves)."):format(price))
    end

    -- Unified dialog for payment choice and confirmation
    local choice = lib.alertDialog({
        header = 'Velg betalingsmåte',
        content = ('Er du sikker på at du vil kjøpe %s for %s kr?'):format(label, price),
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

    -- Send to server
    TriggerServerEvent('police_lobby:buyLicense', itemType, choice == 'confirm' and 'cash' or 'bank')

    -- Reset menu
    isMenuOpen = false
    closeCam()
end


function notifyAndClose(message)
    lib.notify({
        title = "Lisenser",
        description = message,
        type = "error"
    })
    isMenuOpen = false
    closeCam()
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

RegisterNetEvent("police_lobby:client:receiveLicenses", function(licences)
    -- 🔒 Fiks: sørg for at 'licences' alltid er en tabell
    if type(licences) ~= "table" then
        licences = {}
    end

    local player = QBCore.Functions.GetPlayerData()
    local licenseOptions = {}


    for itemType, label in pairs(Config.LicenseLabels) do
        local description = Config.LicenseDescriptions[itemType] or "Ingen beskrivelse tilgjengelig."
        local price = Config.LicensePrices[itemType] or 0

        -- 🧩 Nå bruker vi data fra serveren direkte
        local hasLicense = licences[itemType] == true
        local hasItem = exports.ox_inventory:Search('slots', itemType) or 0
        local cash = player.money and player.money.cash or 0
        local bank = player.money and player.money.bank or 0
        local canBuy = cash >= price or bank >= price

        table.insert(licenseOptions, {
            title = label,
            icon = "id-card",
            description = description .. "\nPris: " .. price .. " kr",
            disabled = hasLicense or not canBuy,
            onSelect = function()
                if hasLicense then
                    lib.notify({
                        title = "Lisenser",
                        description = "Du har allerede denne lisensen.",
                        type = "error"
                    })
                    return
                end

                if not canBuy then
                    lib.notify({
                        title = "Lisenser",
                        description = "Du har ikke nok penger.",
                        type = "error"
                    })
                    return
                end

                showPaymentDialog(itemType, label, price)
            end
        })
    end

    table.insert(licenseOptions, {
        title = "Tilbake",
        icon = "arrow-left",
        onSelect = function()
            if currentPed then
                showLobbyMenu(currentPed)
            else
                lib.notify({
                    title = "Feil",
                    description = "Fant ikke menyen du kom fra.",
                    type = "error"
                })
            end
        end
    })

    lib.registerContext({
        id = "license_menu",
        title = "Velg lisens å kjøpe",
        options = licenseOptions,
        canClose = false
    })

    lib.showContext("license_menu")
end)


-- === Show the Lobby Menu ===
function showLobbyMenu(data)
    lib.hideTextUI()
    openedFromPed = true
    isMenuOpen = true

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
    {
        type = "number",
        label = "Telefonnummer",
        description = "Skriv kun tall, f.eks. 12345678",
        required = true,
    },
    {
        type = "input",
        label = "Hendelsesforløp",
        description = "Beskriv hva som skjedde",
        required = true
    },
    {
        type = "input",
        label = "Tidspunkt",
        description = "Format: HH:MM (f.eks. 14:30)",
        required = true,
    },
    {
        type = "input",
        label = "Hvor skjedde det?",
        description = "Skriv sted (f.eks. Sentrum, Paleto, etc.)",
        required = true
    },
})




                    if input then
TriggerServerEvent("police_lobby:submitReport", {
    name = name,
    phone = input[1],
    reason = input[2],
    timeplace = input[3],
    location = input[4]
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
                    TriggerServerEvent("police_lobby:getPlayerLicenses")
                end
            },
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
        },
        canClose = false
    })

    lib.showContext("police_menu_" .. data.locationId)
end


function showLicenseMenu()
    local player = QBCore.Functions.GetPlayerData()
    local licences = player.metadata and player.metadata.licences or {}

    local licenseOptions = {}

    -- Legg til alternativer for alle lisensene
    for itemType, label in pairs(Config.LicenseLabels) do
        local description = Config.LicenseDescriptions[itemType] or "Ingen beskrivelse tilgjengelig."
        local price = Config.LicensePrices[itemType] or 0

        local hasLicense = licences[itemType] == true
        local hasItem = exports.ox_inventory:Search('slots', itemType) or 0
        local cash = player.money and player.money.cash or 0
        local bank = player.money and player.money.bank or 0
        local canBuy = cash >= price or bank >= price

        table.insert(licenseOptions, {
            title = label,
            icon = "id-card",
            description = description .. "\nPris: " .. price .. " kr",
            disabled = hasLicense or not canBuy,
            onSelect = function()
                if not canBuy then
                    lib.notify({
                        title = "Lisenser",
                        description = "Du har ikke nok penger eller itemet for å kjøpe denne lisensen.",
                        type = "error"
                    })
                    return
                end
                showPaymentDialog(itemType, label, price)
            end
        })
    end

    -- Legg til "Tilbake"-knapp nederst
    table.insert(licenseOptions, {
        title = "Tilbake",
        icon = "arrow-left",
        onSelect = function()
            if currentPed then
                showLobbyMenu(currentPed)
            else
                lib.notify({ title = "Feil", description = "Fant ikke menyen du kom fra.", type = "error" })
            end
        end
    })

    -- Registrer og vis menyen
    lib.registerContext({
        id = "license_menu",
        title = "Velg lisens å kjøpe",
        options = licenseOptions,
        canClose = false -- 🚫 Ikke la spilleren lukke menyen med ESC
    })

    lib.showContext("license_menu")
end


-- === Handle the Payment Dialog for License Purchase ===
function showPaymentDialog(itemType, label, price)
    local choice = lib.alertDialog({
        header = 'Velg betalingsmåte',
        content = ('Hvordan vil du betale for %s? Prisen er %s kr.'):format(label, price),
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

    -- Bekreft kjøpet
    local confirmed = lib.alertDialog({
        header = 'Bekreft kjøp',
        content = ('Er du sikker på at du vil kjøpe %s for %s kr?'):format(label, price),
        centered = true,
        cancel = true
    })

    if not confirmed then
        lib.notify({ title = 'Kjøp avbrutt', type = 'error' })
        return
    end

    -- Send til server for behandling av kjøpet
    TriggerServerEvent('police_lobby:buyLicense', itemType, choice == 'confirm' and 'cash' or 'bank')

    isMenuOpen = false
    closeCam()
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
                                title = "Anmeldelser",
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
            { type = "date", label = "Dato", icon = {'far', 'calendar'}, required = true },
            { type = "input", label = "Starttid (HH:MM)", description = "F.eks. 14:00", required = true },
            { type = "input", label = "Sluttid (HH:MM)", description = "F.eks. 15:00", required = true },
            { type = "input", label = "Sted", required = true }
        })

        if not input then return end

        local timestamp = math.floor(input[1] / 1000) -- date timestamp
        local start_time = input[2]
        local end_time = input[3]
        local location = input[4]

        -- Valider tidsformat
        local function parseTime(t)
            local h, m = t:match("^(%d%d?):(%d%d)$")
            return h and m and tonumber(h), tonumber(m)
        end

        local sh, sm = parseTime(start_time)
        local eh, em = parseTime(end_time)

        if not (sh and sm) then
            lib.notify({
                title = "Ugyldig starttid",
                description = "Bruk formatet HH:MM (f.eks. 14:00)",
                type = "error"
            })
            return
        end

        if not (eh and em) then
            lib.notify({
                title = "Ugyldig sluttid",
                description = "Bruk formatet HH:MM (f.eks. 15:00)",
                type = "error"
            })
            return
        end

        -- Beregn tid i minutter for sammenligning
        local startMinutes = sh * 60 + sm
        local endMinutes = eh * 60 + em

        if endMinutes <= startMinutes then
            lib.notify({
                title = "Feil tidspunkt",
                description = "Sluttiden må være etter starttiden.",
                type = "error"
            })
            return
        end

        -- Send data til server
        TriggerServerEvent("police_lobby:addInterview", {
            date = input[1],
            start_time = start_time,
            end_time = end_time,
            location = location
        })

lib.notify({
    title = "Intervju lagt til",
    description = ("Dato: %s | %s - %s @ %s"):format(
        FormatDate(timestamp), start_time, end_time, location
    ),
    type = "success"
})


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
        for index, interview in ipairs(interviewData) do
            local date = interview.date or "Ukjent"
            local time = interview.time or "Ukjent"
            local location = interview.location or "Ukjent"

            -- Vanlig spiller-visning (fra PED)
            if openedFromPed then
                options[#options+1] = {
                    title = ("%s kl %s"):format(date, time),
                    description = location,
                    icon = "calendar",
                    readOnly = true -- Ikke klikkbar
                }
            else
                -- Terminal-visning (f.eks. politiboss)
                options[#options+1] = {
                    title = ("%s kl %s"):format(date, time),
                    description = location,
                    icon = "calendar",
                    onSelect = function()
                        local confirmed = lib.alertDialog({
                            header = "Slett intervju",
                            content = ("Vil du slette intervjuet: %s - %s?"):format(date, time),
                            centered = true,
                            cancel = true
                        })
                        if confirmed then
                            TriggerServerEvent("police_lobby:deleteInterview", interview.id)
                            -- Refresh listen etter sletting
                            TriggerServerEvent("police_lobby:getInterviews")
                        end
                    end
                }
            end
        end
    end

    -- Felles "Tilbake"-knapp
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

RegisterNetEvent("police_lobby:forceReloadInterviews", function()
    TriggerServerEvent("police_lobby:getInterviews")
end)
