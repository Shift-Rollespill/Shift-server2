local activeCam = nil
local currentPed = nil

CreateThread(function()
    while not NetworkIsSessionStarted() do Wait(0) end

    for _, pedData in pairs(Config.Peds) do
        local model = joaat(pedData.model)
        RequestModel(model)
        while not HasModelLoaded(model) do Wait(0) end

        local ped = CreatePed(0, model, pedData.coords.x, pedData.coords.y, pedData.coords.z - 1.0, pedData.coords.w, false, true)
        FreezeEntityPosition(ped, true)
        SetEntityInvincible(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)

        exports.ox_target:addLocalEntity(ped, {
            {
                label = pedData.label,
                icon = 'fas fa-user-shield',
                onSelect = function()
                    openPedCamera(ped, pedData.camOffset)
                    currentPed = pedData
                    showLobbyMenu(pedData)
                end
            }
        })
    end
end)

--- Viser meny
function showLobbyMenu(pedData)
    lib.registerContext({
        id = "police_lobby_" .. pedData.locationId,
        title = pedData.label,
        options = {
            {
                title = "Skriv en anmeldelse",
                icon = "file",
                onSelect = function()
                    local input = lib.inputDialog("Anmeldelse", {
                        {label = "Hva ønsker du å anmelde?", type = "input", required = true},
                        {label = "Når og hvor skjedde det?", type = "input", required = true},
                        {label = "Fullt navn", type = "input", required = true},
                        {label = "Telefonnummer", type = "input", required = true}
                    })
                    if input then
                        TriggerServerEvent("police_lobby:submitReport", {
                            location = pedData.locationId,
                            reason = input[1],
                            timeplace = input[2],
                            name = input[3],
                            phone = input[4]
                        })
                        lib.notify({title = "Anmeldelse sendt", type = "success"})
                    end
                end
            },
            {
                title = "Vis klager (kun for sjefer)",
                icon = "folder-open",
                onSelect = function()
                    TriggerServerEvent("police_lobby:requestReports")
                end
            },
            {
                title = "Lukk meny",
                icon = "xmark",
                onSelect = function()
                    closeCam()
                end
            }
        }
    })
    lib.showContext("police_lobby_" .. pedData.locationId)
end

--- Lager kamera
function openPedCamera(ped, offset)
    closeCam()

    local coords = GetEntityCoords(ped)
    local target = coords + offset
    local cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    SetCamCoord(cam, target.x, target.y, target.z)
    PointCamAtEntity(cam, ped, 0.0, 0.0, 0.0, true)
    SetCamActive(cam, true)
    RenderScriptCams(true, true, 500, true, true)

    activeCam = cam

    CreateThread(function()
        while activeCam do
            if IsControlJustReleased(0, 322) then -- ESC
                closeCam()
            end
            Wait(0)
        end
    end)
end

function closeCam()
    if activeCam then
        RenderScriptCams(false, true, 500, true, true)
        DestroyCam(activeCam, false)
        activeCam = nil
    end
end

