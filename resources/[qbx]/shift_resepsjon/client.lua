local QBCore = exports['qb-core']:GetCoreObject()
local activeCam = nil
local currentPed = nil
local openedFromPed = false
local isMenuOpen = false

lib.onClose = function(id)
    isMenuOpen = false
    closeCam() -- Valgfritt: kun hvis du vil at cam avsluttes også
end


-- === Kontrollfrys-funksjon ===
function freezePlayerControls()
    CreateThread(function()
        while isMenuOpen do
            DisableControlAction(0, 1, true) -- Look left/right
            DisableControlAction(0, 2, true) -- Look up/down
            DisableControlAction(0, 30, true) -- Move left/right
            DisableControlAction(0, 31, true) -- Move forward/back
            DisableControlAction(0, 21, true) -- Sprint
            DisableControlAction(0, 24, true) -- Attack
            DisableControlAction(0, 25, true) -- Aim
            DisableControlAction(0, 22, true) -- Jump
            DisableControlAction(0, 44, true) -- Cover
            DisableControlAction(0, 37, true) -- Select weapon
            Wait(0)
        end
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


-- === NPC-meny ===
function showLobbyMenu(data)
    openedFromPed = true
    isMenuOpen = true
    freezePlayerControls()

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
                title = "Tilkall betjent",
                icon = "bell",
                onSelect = function()
                    exports['ps-dispatch']:mrpdmessage()
                    isMenuOpen = false
                    closeCam()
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
            { type = "input", label = "Klokkeslett (HH:MM)", required = true },
            { type = "input", label = "Sted", required = true }
        })

        if not input then return end

        local day, month = input[1]:match("^(%d%d?)%.(%d%d?)$")
        if not (day and month) then
            lib.notify({ title = "Feil", description = "Dato må være i format DD.MM", type = "error" })
            return
        end

        local formattedDate = string.format("%02d-%02d", tonumber(month), tonumber(day))

        local hours, minutes = input[2]:match("^(%d%d?):(%d%d)$")
        if not (hours and minutes) then
            lib.notify({ title = "Feil", description = "Klokkeslett må være i format HH:MM", type = "error" })
            return
        end

        local formattedTime = string.format("%02d:%02d", tonumber(hours), tonumber(minutes))

        TriggerServerEvent("police_lobby:addInterview", {
            date = formattedDate,
            time = formattedTime,
            location = input[3]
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
        title = "Klagerapporter",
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
RegisterNetEvent("police_lobby:client:showInterviews", function(options)
    if not options or #options == 0 then
        lib.registerContext({
            id = "interview_empty",
            title = "Intervju-tider",
            options = {
                {
                    title = "Ingen planlagte intervjuer",
                    icon = "xmark",
                    readOnly = true
                },
                {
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
            }
        })
        return lib.showContext("interview_empty")
    end

    table.insert(options, {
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
    })

    lib.registerContext({
        id = "interview_list",
        title = "Intervju-tider",
        options = options
    })

    lib.showContext("interview_list")
end)
