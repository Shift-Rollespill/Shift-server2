local visible = false
local enabled = true
local signature = ''
local hideAt = 0
local hudState = false -- om speedometeret i shift_hud står framme (motoren går)

local registered = {}
local registeredAt = 0

--- Hvilke kommandoer som faktisk er registrert på klienten akkurat nå.
--- GetControlInstructionalButton gir tilfeldig tull tilbake for kommandonavn
--- som ikke finnes, så vi må sjekke mot denne lista før vi slår opp en tast.
local function refreshCommands()
    local now = GetGameTimer()
    if next(registered) and now - registeredAt < 10000 then return end

    registeredAt = now
    registered = {}

    for _, command in pairs(GetRegisteredCommands()) do
        registered[command.name] = true
    end
end

--- Rydder opp returverdien fra GetControlInstructionalButton.
--- Nativen gir strenger som "t_B"; de to første tegnene er en prefiks.
---@param raw string?
---@return string?
local function cleanButton(raw)
    if type(raw) ~= 'string' or #raw < 3 then return nil end

    local key = raw:sub(3):gsub('^%s+', ''):gsub('%s+$', '')
    if key == '' or #key > 12 then return nil end

    return key
end

--- Samme hash som ox_lib bruker for keybinds, slik at vi kan slå opp tasten
--- til en keybind som er registrert i en annen ressurs.
---@param command string kommandonavnet inkludert '+'
---@return number
local function commandHash(command)
    return joaat(command) | 0x80000000
end

---@param name string
---@return string?
local function keyForCommand(name)
    local command = '+' .. name
    if not registered[command] then return nil end

    return cleanButton(GetControlInstructionalButton(0, commandHash(command), true))
end

--- Leter etter en keybind vi ikke vet det eksakte navnet på (f.eks. fordi
--- ressursen er escrowet) ved å matche mot de registrerte kommandoene.
---@param pattern string
---@return string?
local function keyForPattern(pattern)
    for command in pairs(registered) do
        if command:sub(1, 1) == '+' and command:lower():find(pattern, 1, true) then
            local key = cleanButton(GetControlInstructionalButton(0, commandHash(command), true))
            if key then return key end
        end
    end

    return nil
end

---@param hint table
---@return string?
local function resolveKey(hint)
    refreshCommands()

    if hint.control then
        local key = cleanButton(GetControlInstructionalButton(0, hint.control, true))
        if key then return key end
    end

    if hint.command then
        local key = keyForCommand(hint.command)
        if key then return key end
    end

    if hint.commandPattern then
        local key = keyForPattern(hint.commandPattern)
        if key then return key end
    end

    return hint.key
end

---@param ped number
---@param vehicle number
---@return number? seat
local function getSeat(ped, vehicle)
    for seat = -1, GetVehicleMaxNumberOfPassengers(vehicle) - 1 do
        if GetPedInVehicleSeat(vehicle, seat) == ped then return seat end
    end

    return nil
end

---@param vehicle number
---@param isDriver boolean
---@return table[]
local function buildHints(vehicle, isDriver)
    local engineOn = GetIsVehicleEngineRunning(vehicle)
    local hints = {}

    for i = 1, #Config.Hints do
        local hint = Config.Hints[i]

        if isDriver or not hint.driverOnly then
            local key = resolveKey(hint)

            if key then
                hints[#hints + 1] = {
                    key = key,
                    label = (engineOn and hint.altLabel) or hint.label
                }
            end
        end
    end

    return hints
end

-- shift_hud sier fra rett før speedometeret glir inn (og venter selv litt,
-- se vehicleHudOpenDelay i shift_hud/configs/config.lua), så baren rekker å
-- flytte seg først. Uten shift_hud følger vi motoren i stedet.
local hudVisible = false

local function hudRunning()
    return GetResourceState('shift_hud') == 'started'
end

---@param vehicle number
---@return boolean
local function speedometerVisible(vehicle)
    if hudRunning() then return hudVisible end
    return GetIsVehicleEngineRunning(vehicle)
end

AddEventHandler('shift_hud:vehicleHudVisible', function(state)
    hudVisible = state == true

    -- Flytt baren med en gang i stedet for å vente på neste runde i loopen.
    if visible and Config.Animation.followHud ~= false and hudState ~= hudVisible then
        hudState = hudVisible
        SendNUIMessage({ action = 'hud', hud = hudVisible })
    end
end)

CreateThread(function()
    -- Plukk opp gjeldende tilstand hvis denne ressursen startes på nytt
    -- mens du allerede sitter i en bil med motoren i gang.
    if hudRunning() then
        local ok, state = pcall(function() return exports.shift_hud:isVehicleHudVisible() end)
        if ok then hudVisible = state == true end
    end
end)

local function hide()
    if not visible then return end

    visible = false
    signature = ''
    SendNUIMessage({ action = 'hide' })
    -- shift_radar flytter radarpanelet ned igjen når baren forsvinner.
    TriggerEvent('shift_vehiclehints:visible', false)
end

---@param vehicle number
---@param isDriver boolean
local function show(vehicle, isDriver)
    local hints = buildHints(vehicle, isDriver)

    if #hints == 0 then
        hide()
        return
    end

    -- Bare send til NUI når innholdet faktisk endrer seg.
    local new = ''
    for i = 1, #hints do
        new = new .. hints[i].key .. '\1' .. hints[i].label .. '\2'
    end

    local hud = Config.Animation.followHud ~= false and speedometerVisible(vehicle)

    if new ~= signature or not visible then
        signature = new
        hudState = hud
        SendNUIMessage({ action = 'show', hints = hints, hud = hud, anim = Config.Animation })
    elseif hud ~= hudState then
        hudState = hud
        SendNUIMessage({ action = 'hud', hud = hud })
    end

    if not visible then
        -- shift_radar flytter radarpanelet opp over baren mens den vises.
        TriggerEvent('shift_vehiclehints:visible', true)
    end
    visible = true
end

CreateThread(function()
    local lastVehicle, lastSeat

    while true do
        local wait = 300
        local ped = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(ped, false)
        local inVehicle = enabled and vehicle ~= 0 and not IsPedDeadOrDying(ped, true)

        if inVehicle then
            local seat = getSeat(ped, vehicle)
            local isDriver = seat == -1
            local tooFast = Config.HideAboveSpeed > 0
                and GetEntitySpeed(vehicle) * 3.6 > Config.HideAboveSpeed

            if vehicle ~= lastVehicle or (Config.ShowOnSeatChange and seat ~= lastSeat) then
                lastVehicle, lastSeat = vehicle, seat
                hideAt = Config.DisplayTime > 0 and GetGameTimer() + Config.DisplayTime or 0
            end

            if Config.DriverOnly and not isDriver then
                hide()
            elseif tooFast or (hideAt > 0 and GetGameTimer() >= hideAt) then
                hide()
            else
                show(vehicle, isDriver)
                -- Kort nok til at baren starter forflytningen samtidig som
                -- speedometeret glir inn, og START/STOPP MOTOR følger motoren.
                wait = 100
            end
        else
            lastVehicle, lastSeat = nil, nil
            hide()
        end

        Wait(wait)
    end
end)

AddEventHandler('onClientResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        SendNUIMessage({ action = 'hide' })
    end
end)

-- Skriver ut hvilken tast hver linje lander på, så du ser hvor en feil kommer fra.
RegisterCommand('vehiclehints', function()
    refreshCommands()
    print('[shift_vehiclehints] oppslag:')

    for i = 1, #Config.Hints do
        local hint = Config.Hints[i]
        print(('  %-14s -> %s'):format(hint.label, resolveKey(hint) or '(ingen tast - linja skjules)'))
    end
end, false)

--- Slår hele baren av eller på for denne spilleren.
---@param state boolean
exports('SetEnabled', function(state)
    enabled = state and true or false
    if not enabled then hide() end
end)

--- Om baren vises akkurat nå (brukes av shift_radar for å legge seg over den).
exports('IsVisible', function()
    return visible
end)

--- Viser baren på nytt i `duration` ms (eller Config.DisplayTime).
---@param duration number?
exports('Refresh', function(duration)
    local time = duration or Config.DisplayTime
    hideAt = time > 0 and GetGameTimer() + time or 0
end)
