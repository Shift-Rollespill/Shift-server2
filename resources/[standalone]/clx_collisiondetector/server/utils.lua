local Utils = {}

-- Detect Windows paths from resource roots instead of using package.config, which is not always exposed by FiveM.
local function isWindowsPath(path)
    path = tostring(path or '')
    return path:match('^%a:[/\\]') ~= nil or path:find('\\', 1, true) ~= nil
end

local function toWindowsPath(path)
    return tostring(path or ''):gsub('/', '\\')
end

-- Quote paths for cmd.exe commands without accepting characters that would break the command line.
local function windowsCommandQuote(path)
    path = toWindowsPath(path)

    if path == '' or path:find('%z') or path:find('"', 1, true) then
        return nil
    end

    return '"' .. path .. '"'
end

-- Quote literal PowerShell paths and escape single quotes using PowerShell's own quoting rules.
local function powerShellQuote(path)
    return "'" .. toWindowsPath(path):gsub("'", "''") .. "'"
end

-- Normalize paths so Windows and Linux scan output can be compared consistently.
function Utils.normalizePath(path)
    path = tostring(path or ''):gsub('\\', '/'):gsub('/+', '/')

    if #path > 1 and path:sub(-1) == '/' then
        path = path:sub(1, -2)
    end

    return path
end

-- Join path segments without depending on platform-specific path separators.
function Utils.joinPath(left, right)
    left = tostring(left or '')
    right = tostring(right or '')

    if left == '' then
        return right
    end

    if left:sub(-1) == '/' or left:sub(-1) == '\\' then
        return left .. right
    end

    return left .. '/' .. right
end

-- Return the filename part of a normalized or native path.
function Utils.baseName(path)
    path = Utils.normalizePath(path)
    return path:match('([^/]+)$') or path
end

-- Return a lowercase extension including the dot, or nil when there is no extension.
function Utils.extension(path)
    local fileName = Utils.baseName(path)
    local extension = fileName:match('^.+(%.[^%.]+)$')

    if not extension then
        return nil
    end

    return extension:lower()
end

-- Normalize configured extensions so ".meta" and "meta" are treated the same.
function Utils.normalizeExtension(extension)
    extension = tostring(extension or ''):lower():gsub('^%s+', ''):gsub('%s+$', '')

    if extension == '' then
        return nil
    end

    if extension:sub(1, 1) ~= '.' then
        extension = '.' .. extension
    end

    return extension
end

-- Build a lookup table for extension checks while keeping optional defaults server-side.
function Utils.buildExtensionLookup(extensions, defaultExtensions)
    local lookup = {}

    local function addValues(values)
        for i = 1, #(values or {}) do
            local extension = Utils.normalizeExtension(values[i])

            if extension then
                lookup[extension] = true
            end
        end
    end

    addValues(defaultExtensions)
    addValues(extensions)

    return lookup
end

-- Quote a path for the current platform shell. Returns nil for paths that cannot be quoted safely.
function Utils.shellQuote(path, isWindows)
    path = tostring(path or '')

    if path == '' or path:find('%z') then
        return nil
    end

    if isWindows then
        -- Double quotes inside paths are not expected in resource folders and are unsafe for cmd quoting.
        if path:find('"', 1, true) then
            return nil
        end

        return '"' .. path .. '"'
    end

    return "'" .. path:gsub("'", "'\\''") .. "'"
end

-- Build a Windows recursive listing command based on where.exe.
local function buildWindowsWhereCommand(paths)
    local parts = {}

    for i = 1, #paths do
        local scanPath = toWindowsPath(paths[i])

        if scanPath ~= '' and not scanPath:find('%z') then
            local existsPath = scanPath

            if existsPath:sub(-1) ~= '\\' then
                existsPath = existsPath .. '\\'
            end

            local quotedScanPath = windowsCommandQuote(scanPath)
            local quotedExistsPath = windowsCommandQuote(existsPath)

            if quotedScanPath and quotedExistsPath then
                parts[#parts + 1] = '(if exist ' .. quotedExistsPath .. ' where /r ' .. quotedScanPath .. ' *)'
            end
        end
    end

    if #parts == 0 then
        return nil
    end

    -- where /r lists recursively without using batch variables, which is more reliable from io.popen.
    return table.concat(parts, ' & ')
end

-- Build a Windows recursive listing command based on the dir built-in.
local function buildWindowsDirCommand(paths)
    local parts = {}

    for i = 1, #paths do
        local scanPath = toWindowsPath(paths[i])

        if scanPath ~= '' and not scanPath:find('%z') then
            local existsPath = scanPath

            if existsPath:sub(-1) ~= '\\' then
                existsPath = existsPath .. '\\'
            end

            local quotedScanPath = windowsCommandQuote(scanPath)
            local quotedExistsPath = windowsCommandQuote(existsPath)

            if quotedScanPath and quotedExistsPath then
                parts[#parts + 1] = '(if exist ' .. quotedExistsPath .. ' dir /a:-d /s /b ' .. quotedScanPath .. ')'
            end
        end
    end

    if #parts == 0 then
        return nil
    end

    -- dir is a cmd built-in and is often more reliable than where for simple recursive file listing.
    return table.concat(parts, ' & ')
end

-- Wrap Windows commands so command chaining, redirection, and built-ins run under cmd.exe.
local function wrapWindowsCommand(command)
    if not command or command == '' then
        return nil
    end

    -- Explicitly run through cmd so redirection and built-ins work when os.execute does not invoke a shell.
    return 'cmd /d /c "' .. command:gsub('"', '^"') .. '"'
end

-- Build a where.exe command that writes results to a temp file when io.popen is unavailable.
local function buildWindowsWhereCommandToFile(paths, outputPath)
    local command = buildWindowsWhereCommand(paths)
    local quotedOutputPath = windowsCommandQuote(outputPath)

    if not command or not quotedOutputPath then
        return nil
    end

    return wrapWindowsCommand('(' .. command .. ') > ' .. quotedOutputPath .. ' 2>nul')
end

-- Return the raw where.exe redirection command as an alternate FiveM shell fallback.
local function buildWindowsWhereCommandToFileRaw(paths, outputPath)
    local command = buildWindowsWhereCommand(paths)
    local quotedOutputPath = windowsCommandQuote(outputPath)

    if not command or not quotedOutputPath then
        return nil
    end

    return '(' .. command .. ') > ' .. quotedOutputPath .. ' 2>nul'
end

-- Build a dir command that writes results to a temp file.
local function buildWindowsDirCommandToFile(paths, outputPath)
    local command = buildWindowsDirCommand(paths)
    local quotedOutputPath = windowsCommandQuote(outputPath)

    if not command or not quotedOutputPath then
        return nil
    end

    return wrapWindowsCommand('(' .. command .. ') > ' .. quotedOutputPath .. ' 2>nul')
end

-- Return the raw dir redirection command as an alternate FiveM shell fallback.
local function buildWindowsDirCommandToFileRaw(paths, outputPath)
    local command = buildWindowsDirCommand(paths)
    local quotedOutputPath = windowsCommandQuote(outputPath)

    if not command or not quotedOutputPath then
        return nil
    end

    return '(' .. command .. ') > ' .. quotedOutputPath .. ' 2>nul'
end

-- Build a pure cmd.exe for-loop listing command for Windows hosts where dir/where are unreliable.
local function buildWindowsForCommand(paths)
    local parts = {}

    for i = 1, #paths do
        local scanPath = toWindowsPath(paths[i])

        if scanPath ~= '' and not scanPath:find('%z') then
            local existsPath = scanPath

            if existsPath:sub(-1) ~= '\\' then
                existsPath = existsPath .. '\\'
            end

            local quotedScanPath = windowsCommandQuote(scanPath)
            local quotedExistsPath = windowsCommandQuote(existsPath)

            if quotedScanPath and quotedExistsPath then
                parts[#parts + 1] = '(if exist ' .. quotedExistsPath .. ' for /r ' .. quotedScanPath .. ' %F in (*) do @echo %F)'
            end
        end
    end

    if #parts == 0 then
        return nil
    end

    -- Uses cmd built-ins only; this is the most reliable Windows path for FiveM io.popen.
    return table.concat(parts, ' & ')
end

-- Build a for-loop command that writes results to a temp file.
local function buildWindowsForCommandToFile(paths, outputPath)
    local command = buildWindowsForCommand(paths)
    local quotedOutputPath = windowsCommandQuote(outputPath)

    if not command or not quotedOutputPath then
        return nil
    end

    return wrapWindowsCommand('(' .. command .. ') > ' .. quotedOutputPath .. ' 2>nul')
end

-- Return the raw for-loop redirection command as an alternate FiveM shell fallback.
local function buildWindowsForCommandToFileRaw(paths, outputPath)
    local command = buildWindowsForCommand(paths)
    local quotedOutputPath = windowsCommandQuote(outputPath)

    if not command or not quotedOutputPath then
        return nil
    end

    return '(' .. command .. ') > ' .. quotedOutputPath .. ' 2>nul'
end

-- Build a PowerShell fallback because LiteralPath handles folders with wildcard characters.
local function buildWindowsPowerShellCommand(paths)
    local literalPaths = {}

    for i = 1, #paths do
        local path = tostring(paths[i] or '')

        if path ~= '' and not path:find('%z') then
            literalPaths[#literalPaths + 1] = powerShellQuote(path)
        end
    end

    if #literalPaths == 0 then
        return nil
    end

    -- PowerShell LiteralPath handles spaces and bracket folders reliably when available on Windows.
    return 'powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -Command "Get-ChildItem -LiteralPath @(' ..
        table.concat(literalPaths, ',') ..
        ') -Recurse -File -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FullName"'
end

-- Build a PowerShell temp-file fallback for hosts where pipes are blocked or truncated.
local function buildWindowsPowerShellCommandToFile(paths, outputPath)
    local literalPaths = {}
    local quotedOutputPath = powerShellQuote(outputPath)

    for i = 1, #paths do
        local path = tostring(paths[i] or '')

        if path ~= '' and not path:find('%z') then
            literalPaths[#literalPaths + 1] = powerShellQuote(path)
        end
    end

    if #literalPaths == 0 or not quotedOutputPath then
        return nil
    end

    -- LiteralPath keeps folders like [debug] from being treated as wildcard patterns.
    return 'powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -Command "$output = ' ..
        quotedOutputPath ..
        '; New-Item -ItemType File -Force -Path $output | Out-Null; Get-ChildItem -LiteralPath @(' ..
        table.concat(literalPaths, ',') ..
        ') -Recurse -File -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName } | Set-Content -LiteralPath $output -Encoding UTF8"'
end

-- Build the Unix recursive listing command used on Linux FXServer hosts.
local function buildUnixFindCommand(paths)
    local quotedPaths = {}

    for i = 1, #paths do
        local quoted = Utils.shellQuote(paths[i], false)

        if quoted then
            quotedPaths[#quotedPaths + 1] = quoted
        end
    end

    if #quotedPaths == 0 then
        return nil
    end

    return 'find ' .. table.concat(quotedPaths, ' ') .. ' -type f 2>/dev/null'
end

-- Build the Unix temp-file fallback for file listing output.
local function buildUnixFindCommandToFile(paths, outputPath)
    local quotedPaths = {}
    local quotedOutputPath = Utils.shellQuote(outputPath, false)

    if not quotedOutputPath then
        return nil
    end

    for i = 1, #paths do
        local quoted = Utils.shellQuote(paths[i], false)

        if quoted then
            quotedPaths[#quotedPaths + 1] = quoted
        end
    end

    if #quotedPaths == 0 then
        return nil
    end

    return 'find ' .. table.concat(quotedPaths, ' ') .. ' -type f > ' .. quotedOutputPath .. ' 2>/dev/null'
end

-- Remove nil commands while preserving the fallback order supplied by the caller.
local function compactCommands(...)
    local commands = {}

    for i = 1, select('#', ...) do
        local command = select(i, ...)

        if command then
            commands[#commands + 1] = command
        end
    end

    return commands
end

-- Build recursive file listing commands for a batch of asset roots.
function Utils.buildFileListCommands(paths)
    local isWindows = false

    for i = 1, #paths do
        if isWindowsPath(paths[i]) then
            isWindows = true
            break
        end
    end

    if isWindows then
        return compactCommands(
            buildWindowsDirCommand(paths),
            buildWindowsWhereCommand(paths),
            buildWindowsForCommand(paths),
            buildWindowsPowerShellCommand(paths)
        )
    end

    return compactCommands(
        buildUnixFindCommand(paths)
    )
end

-- Build a command that writes recursive file listing output to a file instead of using a pipe.
function Utils.buildFileListCommandsToFile(paths, outputPath)
    local isWindows = false

    for i = 1, #paths do
        if isWindowsPath(paths[i]) then
            isWindows = true
            break
        end
    end

    if isWindows then
        return compactCommands(
            buildWindowsDirCommandToFileRaw(paths, outputPath),
            buildWindowsDirCommandToFile(paths, outputPath),
            buildWindowsWhereCommandToFileRaw(paths, outputPath),
            buildWindowsWhereCommandToFile(paths, outputPath),
            buildWindowsForCommandToFileRaw(paths, outputPath),
            buildWindowsForCommandToFile(paths, outputPath),
            buildWindowsPowerShellCommandToFile(paths, outputPath)
        )
    end

    return compactCommands(
        buildUnixFindCommandToFile(paths, outputPath)
    )
end

-- Sort entries by resource and path so scan results are stable between runs.
function Utils.sortEntries(entries)
    table.sort(entries, function(left, right)
        if left.resource == right.resource then
            return left.path < right.path
        end

        return left.resource < right.resource
    end)
end

CollisionUtils = Utils
