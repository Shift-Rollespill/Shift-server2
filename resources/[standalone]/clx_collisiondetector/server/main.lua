local Access = CollisionAccess
local Reporter = CollisionReporter
local scanInProgress = false
local activeScan = nil
local lastScanReport = nil

-- Keeps UI availability behind the same global detector switch.
local function isUiEnabled()
    return Config and Config.Enabled and type(Config.Ui) == 'table' and Config.Ui.Enabled ~= false
end

-- Uses the same roleplay-friendly GTA feed style as the image detector example.
local function notifyPlayer(source, description, notifyType)
    if source and source > 0 then
        TriggerClientEvent('clx_collisiondetector:client:notify', source, {
            description = description,
            type = notifyType or 'inform'
        })
    end
end

-- Opens or closes the admin UI after server-side access validation.
local function setAdminUi(source, open, reason)
    source = tonumber(source)

    if not source or source <= 0 then
        return false, 'A valid player source is needed to control the UI.'
    end

    if not isUiEnabled() then
        return false, 'The collision detector is currently unavailable.'
    end

    if not Access.isAllowed(source, Config) then
        return false, 'You do not have access to this check.'
    end

    TriggerClientEvent('clx_collisiondetector:client:setUiOpen', source, open == true)

    return true
end

-- Toggles the admin UI from commands or server-side exports.
local function toggleAdminUi(source, reason)
    source = tonumber(source)

    if not source or source <= 0 then
        return false, 'A valid player source is needed to control the UI.'
    end

    if not isUiEnabled() then
        return false, 'The collision detector is currently unavailable.'
    end

    if not Access.isAllowed(source, Config) then
        return false, 'You do not have access to this check.'
    end

    TriggerClientEvent('clx_collisiondetector:client:toggleUi', source)

    return true
end

-- Runs the filesystem scan only when an allowed admin presses the UI scan button.
local function runScan(source, scanState)
    local scanner = CollisionScanner.new(Config, function(progress)
        if source and source > 0 then
            TriggerClientEvent('clx_collisiondetector:client:scanProgress', source, progress)
        end
    end, function()
        return type(scanState) == 'table' and scanState.cancelRequested == true
    end)

    return Reporter.buildReport(scanner:scan(), Config)
end

-- Handles NUI scan requests and keeps all permission checks server-side.
local function handleRunScan(source)
    if not isUiEnabled() then
        return {
            ok = false,
            error = 'The collision detector is currently unavailable.'
        }
    end

    if not Access.isAllowed(source, Config) then
        return {
            ok = false,
            error = 'You do not have access to this check.'
        }
    end

    if scanInProgress then
        return {
            ok = false,
            error = 'A collision scan is already running.'
        }
    end

    scanInProgress = true
    activeScan = {
        source = source,
        cancelRequested = false
    }

    local delay = tonumber(Config.ScanDelay) or 0

    if delay > 0 then
        Wait(delay)
    end

    local ok, reportOrErr = pcall(function()
        return runScan(source, activeScan)
    end)
    activeScan = nil
    scanInProgress = false

    if not ok then
        return {
            ok = false,
            error = tostring(reportOrErr or 'Scan failed.')
        }
    end

    -- Keep the last report in memory so admins can reopen the UI without rescanning.
    lastScanReport = reportOrErr

    return {
        ok = true,
        report = reportOrErr
    }
end

local function handleGetLastReport(source)
    if not isUiEnabled() then
        return {
            ok = false,
            error = 'The collision detector is currently unavailable.'
        }
    end

    if not Access.isAllowed(source, Config) then
        return {
            ok = false,
            error = 'You do not have access to this check.'
        }
    end

    return {
        ok = true,
        report = lastScanReport
    }
end

local function handleCancelScan(source)
    if not isUiEnabled() then
        return {
            ok = false,
            error = 'The collision detector is currently unavailable.'
        }
    end

    if not Access.isAllowed(source, Config) then
        return {
            ok = false,
            error = 'You do not have access to this check.'
        }
    end

    if not scanInProgress or not activeScan then
        return {
            ok = false,
            error = 'No collision scan is running.'
        }
    end

    activeScan.cancelRequested = true

    return {
        ok = true,
        message = 'Cancel requested.'
    }
end

local commandConfig = type(Config.Ui) == 'table' and type(Config.Ui.Command) == 'table' and Config.Ui.Command or nil

if Config.Enabled and commandConfig and commandConfig.Enabled == true and type(commandConfig.Name) == 'string' and commandConfig.Name ~= '' then
    RegisterCommand(commandConfig.Name, function(source)
        if source <= 0 then
            return
        end

        local ok, err = toggleAdminUi(source, 'command')

        if not ok then
            notifyPlayer(source, err, 'error')
        end
    end, false)
end

RegisterNetEvent('clx_collisiondetector:server:request', function(requestId, action)
    local src = source
    local response

    if action == 'scan' then
        response = handleRunScan(src)
    elseif action == 'getLastReport' then
        response = handleGetLastReport(src)
    elseif action == 'cancelScan' then
        response = handleCancelScan(src)
    else
        response = {
            ok = false,
            error = 'Unknown action.'
        }
    end

    TriggerClientEvent('clx_collisiondetector:client:response', src, requestId, response)
end)

exports('OpenAdminUi', function(source)
    return setAdminUi(source, true, 'export')
end)

exports('CloseAdminUi', function(source)
    return setAdminUi(source, false, 'export')
end)

exports('ToggleAdminUi', function(source, open)
    if type(open) == 'boolean' then
        return setAdminUi(source, open, 'export')
    end

    return toggleAdminUi(source, 'export')
end)
