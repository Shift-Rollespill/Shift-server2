local targetSystem

if Config.Framework == "QBCore" then
    targetSystem = "qb-target"
else
    targetSystem = "qtarget"
end

if GetResourceState("ox_target") ~= "missing" then
    targetSystem = "qtarget"    -- OX_Target have a backward compability to qtarget
end

function SpawnStartingPed()
    local model = `a_m_y_business_03`
    RequestModel(model)
	while not HasModelLoaded(model) do
		Citizen.Wait(50)
	end
    spawnedPed = CreatePed(0, model, vector4(-1243.86, -1241.11, 10.03, 20.86), false, true)
    FreezeEntityPosition(spawnedPed, true)
    SetBlockingOfNonTemporaryEvents(spawnedPed, true)
    SetEntityInvincible(spawnedPed, true)
    exports[targetSystem]:AddTargetEntity(spawnedPed, {
        options = {
            {
                event = "multiplayerCleaner:OpenMainMenu",
                icon = "fa-solid fa-handshake-simple",
                label = "Start Job",
                -- job = "RequiredJob",
                canInteract = function(entity)
                    return #(GetEntityCoords(PlayerPedId()) - vector3(-1243.86, -1241.11, 11.03)) < 5.0
                end
            },
        },
        distance = 2.5
    })
end

RegisterNetEvent("multiplayerCleaner:OpenMainMenu", function()
    OpenDutyMenu()
end)


-- ===========================================================================
-- Shift: "Gå inn på plattformen" og "Forlat plattformen" som ox_target.
-- Den låste delen av scriptet tegner fortsatt tekstene (DrawText3Ds) og
-- venter på E. Vi skjuler tekstene (se client/functions.lua), bruker at de
-- blir tegnet som signal på at valget er tilgjengelig, og lar target-valget
-- trykke "E" for deg via scriptets egen tastekommando.
-- ===========================================================================
EnterPromptLastShown = 0
ExitPromptLastShown = 0
ExitPromptCoords = nil

local function IsEnterPromptActive()
    return GetGameTimer() - EnterPromptLastShown < 600
end

local function IsExitPromptActive()
    return GetGameTimer() - ExitPromptLastShown < 600
end

-- Scriptet registrerer interaksjonstasten (E) med RegisterKeyMapping. Finn
-- kommandoen ressursen selv har registrert, og kjør den som et tastetrykk.
local interactCommand
local function FindInteractCommand()
    if interactCommand then return interactCommand end
    local resource = GetCurrentResourceName()
    local plain
    for _, cmd in ipairs(GetRegisteredCommands()) do
        if cmd.resource == resource then
            if cmd.name:sub(1, 1) == "+" then
                interactCommand = cmd.name
                return interactCommand
            elseif cmd.name:sub(1, 1) ~= "-" then
                plain = plain or cmd.name
            end
        end
    end
    interactCommand = plain
    return interactCommand
end

local function PressInteractOnce(cmd)
    ExecuteCommand(cmd)
    if cmd:sub(1, 1) == "+" then
        Wait(250)
        ExecuteCommand("-" .. cmd:sub(2))
    end
end

-- Trykker "E" og prøver igjen (opptil 4 ganger) hvis scriptet fortsatt viser
-- den samme teksten etterpå - da ble ikke trykket registrert. Scriptet sjekker
-- ikke tasten hver frame, så et enkelt trykk kan av og til gå tapt.
local pressing = false
local function PressInteract(isStillActive)
    if pressing then return end
    local cmd = FindInteractCommand()
    if not cmd then
        print("^1[17mov_WindowCleaning] Fant ingen tastekommando for E - target kan ikke brukes.^0")
        return
    end
    pressing = true
    CreateThread(function()
        for _ = 1, 4 do
            PressInteractOnce(cmd)
            Wait(700)
            if not isStillActive() then break end
        end
        pressing = false
    end)
end

-- Inngang: fast sone ved døra på hvert vaskested.
CreateThread(function()
    for i, location in ipairs(Config.JobLocations or {}) do
        local c = location.enterCoords
        if c then
            exports.ox_target:addSphereZone({
                coords = vec3(c.x, c.y, c.z + 1.0),
                radius = 1.5,
                debug = false,
                options = {
                    {
                        name = "multiplayerCleaner:enterPlatform" .. i,
                        icon = "fa-solid fa-door-open",
                        label = "Gå inn på plattformen",
                        distance = 2.5,
                        canInteract = function()
                            return IsEnterPromptActive()
                        end,
                        onSelect = function()
                            PressInteract(IsEnterPromptActive)
                        end,
                    },
                },
            })
        end
    end
end)

-- Utgang: plattformen flytter seg, så target-punktet følger teksten scriptet
-- tegner. Et usynlig, lite objekt flyttes dit og får target-valget.
local exitAnchor
local exitModel = `prop_golf_ball`

local function CreateExitAnchor(coords)
    RequestModel(exitModel)
    local timeout = GetGameTimer() + 2000
    while not HasModelLoaded(exitModel) and GetGameTimer() < timeout do Wait(0) end
    if not HasModelLoaded(exitModel) then return end

    exitAnchor = CreateObject(exitModel, coords.x, coords.y, coords.z, false, false, false)
    SetModelAsNoLongerNeeded(exitModel)
    SetEntityVisible(exitAnchor, false, false)
    SetEntityCollision(exitAnchor, false, false)
    FreezeEntityPosition(exitAnchor, true)
    SetEntityInvincible(exitAnchor, true)

    exports.ox_target:addLocalEntity(exitAnchor, {
        {
            name = "multiplayerCleaner:exitPlatform",
            icon = "fa-solid fa-person-walking-arrow-right",
            label = "Forlat plattformen",
            distance = 3.0,
            canInteract = function()
                return IsExitPromptActive()
            end,
            onSelect = function()
                PressInteract(IsExitPromptActive)
            end,
        },
    })
end

local function DeleteExitAnchor()
    if exitAnchor and DoesEntityExist(exitAnchor) then
        exports.ox_target:removeLocalEntity(exitAnchor)
        DeleteEntity(exitAnchor)
    end
    exitAnchor = nil
end

CreateThread(function()
    while true do
        if IsExitPromptActive() and ExitPromptCoords then
            if not exitAnchor or not DoesEntityExist(exitAnchor) then
                CreateExitAnchor(ExitPromptCoords)
            else
                SetEntityCoordsNoOffset(exitAnchor, ExitPromptCoords.x, ExitPromptCoords.y, ExitPromptCoords.z, false, false, false)
            end
            Wait(0)
        else
            if exitAnchor then DeleteExitAnchor() end
            Wait(250)
        end
    end
end)

AddEventHandler("onResourceStop", function(resource)
    if resource == GetCurrentResourceName() then DeleteExitAnchor() end
end)
