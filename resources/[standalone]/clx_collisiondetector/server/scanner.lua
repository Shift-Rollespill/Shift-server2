CollisionScanner = {}
CollisionScanner.__index = CollisionScanner

local Utils = CollisionUtils

-- Fail early when fxmanifest ordering changes and the utility module is unavailable.
if type(Utils) ~= 'table' or type(Utils.normalizePath) ~= 'function' then
    error('CollisionUtils failed to load before CollisionScanner. Check fxmanifest.lua server_scripts order.')
end

-- Normalize configured asset roots once so every scan compares paths in the same format.
local function normalizeAssetFolders(folders)
    local normalized = {}

    for i = 1, #(folders or {}) do
        local folder = folders[i]

        if type(folder) == 'string' and folder ~= '' then
            folder = Utils.normalizePath(folder):gsub('^/', ''):gsub('/$', '')

            if folder ~= '' then
                normalized[#normalized + 1] = folder
            end
        end
    end

    return normalized
end

-- Read throttle values from config while preventing negative wait/yield intervals.
local function readNonNegativeNumber(value, defaultValue)
    local number = tonumber(value)

    if not number then
        return defaultValue
    end

    return math.max(0, math.floor(number))
end

-- Prefer FiveM's game timer, but keep a Lua fallback for non-game test environments.
local function getTimerMs()
    if type(GetGameTimer) == 'function' then
        return GetGameTimer()
    end

    if type(os) == 'table' and type(os.clock) == 'function' then
        return math.floor(os.clock() * 1000)
    end

    return 0
end

-- Creates a scanner instance with all config-derived scan and throttle state.
function CollisionScanner.new(config, progressCallback, cancelCallback)
    local self = setmetatable({}, CollisionScanner)

    self.config = config or {}
    self.progressCallback = progressCallback
    self.cancelCallback = cancelCallback
    self.canceled = false
    self.escrow = type(CollisionEscrow) == 'table' and CollisionEscrow or nil
    self.resourceEscrowCache = {}
    self.validExtensions = Utils.buildExtensionLookup(self.config.Extensions)
    self.assetFolders = normalizeAssetFolders(self.config.AssetFolders)
    self.resourceStates = self.config.ResourceStates or {
        started = true,
        starting = true,
        stopping = true,
        stopped = true,
        uninitialized = true
    }
    self.rootBatchSize = math.max(1, tonumber(self.config.RootBatchSize) or 16)
    self.yieldEveryFiles = readNonNegativeNumber(self.config.YieldEveryFiles, 10)
    self.yieldEveryDirectories = readNonNegativeNumber(self.config.YieldEveryDirectories, 1)
    self.yieldEveryRoots = readNonNegativeNumber(self.config.YieldEveryRoots, 1)
    self.yieldDelay = readNonNegativeNumber(self.config.YieldDelay, 0)
    self.progressInterval = readNonNegativeNumber(self.config.ProgressInterval, 250)
    self.lastProgressEmit = 0
    self.yieldCounters = {
        files = 0,
        directories = 0,
        roots = 0
    }
    self.progress = {
        phase = 'idle',
        scannedRoots = 0,
        totalRoots = 0,
        scannedResources = 0,
        totalResources = 0,
        duplicateGroups = 0,
        scannedPaths = 0
    }

    return self
end

-- Cancellation is cooperative so long filesystem scans can stop at safe yield points.
function CollisionScanner:shouldCancel()
    if self.canceled then
        return true
    end

    if type(self.cancelCallback) ~= 'function' then
        return false
    end

    local ok, canceled = pcall(self.cancelCallback)

    if ok and canceled == true then
        self.canceled = true
    end

    return self.canceled
end

-- Cache escrow metadata per resource because each detected file may ask for its status.
function CollisionScanner:getResourceEscrow(resourceName)
    if self.resourceEscrowCache[resourceName] then
        return self.resourceEscrowCache[resourceName]
    end

    local escrow = {
        hasFxap = false,
        manifestRead = false,
        ignoredPatterns = {},
        fileStatusCache = {}
    }

    if self.escrow and type(self.escrow.inspectResource) == 'function' then
        escrow = self.escrow.inspectResource(resourceName)
    end

    self.resourceEscrowCache[resourceName] = escrow

    return escrow
end

-- Collect scan roots from active resources before doing any filesystem work.
function CollisionScanner:collectAssetRoots()
    local roots = {}
    local resourceCount = 0
    local totalResources = GetNumResources()
    local currentResource = GetCurrentResourceName()

    for index = 0, totalResources - 1 do
        local resourceName = GetResourceByFindIndex(index)

        if resourceName and resourceName ~= currentResource then
            local state = GetResourceState(resourceName)

            if self.resourceStates[state] then
                local basePath = GetResourcePath(resourceName)

                if basePath and basePath ~= '' then
                    resourceCount = resourceCount + 1
                    local escrow = self:getResourceEscrow(resourceName)

                    for folderIndex = 1, #self.assetFolders do
                        local folder = self.assetFolders[folderIndex]

                        roots[#roots + 1] = {
                            resource = resourceName,
                            root = Utils.normalizePath(Utils.joinPath(basePath, folder)),
                            relRoot = folder,
                            escrow = escrow
                        }
                    end
                end
            end
        end
    end

    table.sort(roots, function(left, right)
        if left.resource == right.resource then
            return left.root < right.root
        end

        return left.resource < right.resource
    end)

    return roots, resourceCount
end

-- Path containment is checked on normalized lowercase paths from the same platform.
local function isInsideRoot(path, root)
    return path == root or path:sub(1, #root + 1) == (root .. '/')
end

-- Maps an absolute filesystem path back to the resource root it came from.
function CollisionScanner:findRootForPath(path, roots)
    local normalizedPath = Utils.normalizePath(path)
    local comparablePath = normalizedPath:lower()

    for i = 1, #roots do
        local root = roots[i]
        local comparableRoot = root.compareRoot

        if isInsideRoot(comparablePath, comparableRoot) then
            return root, normalizedPath:sub(#root.root + 2)
        end
    end

    return nil, nil
end

-- Returns best-effort escrow information for a file shown in the report.
function CollisionScanner:getFileEscrowStatus(root, relativePath)
    if self.escrow and type(self.escrow.getFileStatus) == 'function' then
        return self.escrow.getFileStatus(root.escrow, relativePath)
    end

    return {
        status = 'unknown',
        label = 'Escrow unknown',
        reason = 'Escrow helper was not loaded.'
    }
end

-- Adds a file to the duplicate index when its extension is configured for scanning.
function CollisionScanner:addFile(foundFiles, root, relativePath, fullPath)
    local pathForExtension = fullPath or relativePath
    local extension = Utils.extension(pathForExtension)

    if not extension or not self.validExtensions[extension] then
        return false
    end

    local fileName = Utils.baseName(pathForExtension)
    local key = fileName:lower()
    local entries = foundFiles[key]

    if not entries then
        entries = {}
        foundFiles[key] = entries
    end

    local normalizedPath = Utils.normalizePath(Utils.joinPath(root.relRoot, relativePath))

    entries[#entries + 1] = {
        resource = root.resource,
        path = normalizedPath,
        encryption = self:getFileEscrowStatus(root, normalizedPath)
    }

    -- Count duplicate groups live when a filename reaches its second valid occurrence.
    if #entries == 2 then
        self.progress.duplicateGroups = (self.progress.duplicateGroups or 0) + 1
    end

    return true
end

-- Throttles UI progress updates so scans do not flood the NUI message bridge.
function CollisionScanner:emitProgress(phase, force)
    if type(self.progressCallback) ~= 'function' then
        return
    end

    self.progress.phase = phase or self.progress.phase or 'running'

    local now = getTimerMs()

    if not force and self.progressInterval > 0 and self.lastProgressEmit > 0 and (now - self.lastProgressEmit) < self.progressInterval then
        return
    end

    self.lastProgressEmit = now

    local totalRoots = self.progress.totalRoots or 0
    local totalResources = self.progress.totalResources or 0
    local scannedResources = self.progress.scannedResources or 0

    if totalRoots > 0 and totalResources > 0 then
        scannedResources = math.min(totalResources, math.floor((self.progress.scannedRoots / totalRoots) * totalResources))
    end

    if self.progress.phase == 'complete' then
        scannedResources = totalResources
    end

    self.progress.scannedResources = scannedResources

    pcall(self.progressCallback, {
        phase = self.progress.phase,
        scannedRoots = self.progress.scannedRoots,
        totalRoots = self.progress.totalRoots,
        scannedResources = self.progress.scannedResources,
        totalResources = self.progress.totalResources,
        duplicateGroups = self.progress.duplicateGroups,
        scannedPaths = self.progress.scannedPaths
    })
end

-- Initializes progress counters before the first root batch is scanned.
function CollisionScanner:startProgress(totalRoots, totalResources)
    self.progress.phase = 'running'
    self.progress.scannedRoots = 0
    self.progress.totalRoots = totalRoots or 0
    self.progress.scannedResources = 0
    self.progress.totalResources = totalResources or 0
    self.progress.duplicateGroups = 0
    self.progress.scannedPaths = 0
    self:emitProgress('running', true)
end

-- Adds completed root and file counts after a scanner backend processes work.
function CollisionScanner:addProgress(scannedRoots, scannedPaths)
    self.progress.scannedRoots = math.min(self.progress.totalRoots, self.progress.scannedRoots + math.max(0, scannedRoots or 0))
    self.progress.scannedPaths = self.progress.scannedPaths + math.max(0, scannedPaths or 0)
    self:emitProgress('running')
end

-- Emits a final complete progress state for the UI.
function CollisionScanner:finishProgress()
    self.progress.scannedRoots = self.progress.totalRoots
    self:emitProgress('complete', true)
end

-- Emits a final canceled progress state for the UI.
function CollisionScanner:cancelProgress()
    self.progress.phase = 'canceled'
    self:emitProgress('canceled', true)
end

-- Yields back to the server thread using the configured delay.
function CollisionScanner:yieldScan()
    if self.yieldDelay > 0 then
        Wait(self.yieldDelay)
        return
    end

    Wait(0)
end

-- Shared throttle helper used by file, directory, and root counters.
function CollisionScanner:throttle(counterName, threshold, increment)
    if threshold <= 0 then
        return
    end

    increment = increment or 1
    self.yieldCounters[counterName] = (self.yieldCounters[counterName] or 0) + increment

    if self.yieldCounters[counterName] < threshold then
        return
    end

    self.yieldCounters[counterName] = self.yieldCounters[counterName] % threshold
    self:yieldScan()
    self:shouldCancel()
end

-- Yield periodically while processing file entries.
function CollisionScanner:throttleFile()
    self:throttle('files', self.yieldEveryFiles, 1)
end

-- Yield periodically while opening directories.
function CollisionScanner:throttleDirectory()
    self:throttle('directories', self.yieldEveryDirectories, 1)
end

-- Yield periodically between asset roots.
function CollisionScanner:throttleRoot()
    self:throttle('roots', self.yieldEveryRoots, 1)
end

-- Open a mounted resource directory when FiveM exposes io.readdir.
function CollisionScanner:openDirectory(path)
    if type(io) ~= 'table' or type(io.readdir) ~= 'function' then
        return nil
    end

    local ok, handle = pcall(io.readdir, path)

    if ok and handle then
        return handle
    end

    return nil
end

-- Recursively scans a mounted resource path using FiveM's readdir support when available.
function CollisionScanner:scanMountedDirectory(root, mountPath, relativeDir, foundFiles)
    local handle = self:openDirectory(mountPath)

    if not handle then
        return 0, false
    end

    self:throttleDirectory()

    local scannedPaths = 0

    for entry in handle:lines() do
        if self:shouldCancel() then
            break
        end

        if entry and entry ~= '' and entry ~= '.' and entry ~= '..' then
            local normalizedEntry = Utils.normalizePath(entry)
            local relativePath = relativeDir ~= '' and Utils.joinPath(relativeDir, normalizedEntry) or normalizedEntry
            local extension = Utils.extension(normalizedEntry)

            -- io.readdir only returns names, not file type metadata. In FXServer it can return a
            -- handle for file paths too, so classify extension-based entries as files before recursing.
            if extension then
                scannedPaths = scannedPaths + 1

                self:addFile(foundFiles, root, relativePath)

                -- Yield periodically so very large map packs do not monopolize the server thread.
                self:throttleFile()
            else
                local childMountPath = Utils.joinPath(mountPath, normalizedEntry)
                local childHandle = self:openDirectory(childMountPath)

                if childHandle then
                    childHandle:close()

                    local childScannedPaths = self:scanMountedDirectory(root, childMountPath, relativePath, foundFiles)
                    scannedPaths = scannedPaths + childScannedPaths
                end
            end
        end
    end

    handle:close()

    return scannedPaths, true
end

-- Tries the mounted-resource scanner before falling back to host filesystem commands.
function CollisionScanner:scanRootBatchWithReaddir(roots, foundFiles)
    if type(io) ~= 'table' or type(io.readdir) ~= 'function' then
        return 0, false
    end

    local scannedPaths = 0
    local touchedAnyRoot = false
    local processedRoots = 0

    for i = 1, #roots do
        if self:shouldCancel() then
            break
        end

        local root = roots[i]
        local mountPath = ('@%s/%s'):format(root.resource, root.relRoot)
        local rootScannedPaths, touchedRoot = self:scanMountedDirectory(root, mountPath, '', foundFiles)

        if touchedRoot then
            touchedAnyRoot = true
            scannedPaths = scannedPaths + rootScannedPaths
            local completedRoot = not self.canceled
            processedRoots = processedRoots + (completedRoot and 1 or 0)
            self:addProgress(completedRoot and 1 or 0, rootScannedPaths)
            self:throttleRoot()
        end
    end

    if touchedAnyRoot and processedRoots < #roots and not self:shouldCancel() then
        self:addProgress(#roots - processedRoots, 0)
    end

    return scannedPaths, touchedAnyRoot
end

-- Scans one batch of resource roots using the safest available backend for the current host.
function CollisionScanner:scanRootBatch(roots, foundFiles)
    local paths = {}

    for i = 1, #roots do
        if self:shouldCancel() then
            return 0
        end

        roots[i].compareRoot = roots[i].root:lower()
        paths[#paths + 1] = roots[i].root
    end

    local readdirScannedPaths, readdirTouchedRoot = self:scanRootBatchWithReaddir(roots, foundFiles)

    if readdirTouchedRoot then
        return readdirScannedPaths
    end

    local commands = Utils.buildFileListCommands(paths)

    if not commands then
        self:addProgress(#roots, 0)
        return 0
    end

    local bestScannedPaths = 0

    for commandIndex = 1, #commands do
        if self:shouldCancel() then
            break
        end

        local command = commands[commandIndex]

        if command then
            local scannedPaths = self:runScanCommand(command, roots, foundFiles)

            bestScannedPaths = bestScannedPaths + scannedPaths

            if scannedPaths > 0 then
                self:addProgress(self.canceled and 0 or #roots, bestScannedPaths)
                return bestScannedPaths
            end
        end
    end

    local executeScannedPaths = self:runScanCommandToFile(paths, roots, foundFiles)

    if executeScannedPaths > 0 then
        self:addProgress(self.canceled and 0 or #roots, bestScannedPaths + executeScannedPaths)
        return bestScannedPaths + executeScannedPaths
    end

    self:addProgress(self.canceled and 0 or #roots, bestScannedPaths)

    return bestScannedPaths
end

-- Reads recursive file listing output directly from an io.popen pipe.
function CollisionScanner:runScanCommand(command, roots, foundFiles)
    if type(io) ~= 'table' or type(io.popen) ~= 'function' then
        return 0
    end

    local handle = io.popen(command)

    if not handle then
        return 0
    end

    local scannedPaths = 0

    for line in handle:lines() do
        if self:shouldCancel() then
            break
        end

        if line and line ~= '' then
            line = line:gsub('^\239\187\191', '')
            self:throttleFile()

            local root, relativePath = self:findRootForPath(line, roots)

            if root and relativePath then
                scannedPaths = scannedPaths + 1

                self:addFile(foundFiles, root, relativePath, line)
            end
        end
    end

    handle:close()

    return scannedPaths
end

-- Reads a temporary listing file through FiveM first, with raw io.open as a fallback.
function CollisionScanner:readTempFile(resourceName, tempFileName, tempFilePath)
    local data = nil

    if type(LoadResourceFile) == 'function' then
        data = LoadResourceFile(resourceName, tempFileName)

        if data ~= nil then
            return data
        end
    end

    if type(io) ~= 'table' or type(io.open) ~= 'function' then
        return nil
    end

    local file = io.open(tempFilePath, 'r')

    if not file then
        return nil
    end

    data = file:read('*a')
    file:close()

    return data or ''
end

-- Parses newline-delimited file listing output and adds matching assets to the duplicate index.
function CollisionScanner:readScanOutput(data, roots, foundFiles)
    if type(data) ~= 'string' then
        return 0
    end

    local scannedPaths = 0

    for line in data:gmatch('([^\r\n]+)') do
        if self:shouldCancel() then
            break
        end

        if line and line ~= '' then
            line = line:gsub('^\239\187\191', '')
            self:throttleFile()

            local root, relativePath = self:findRootForPath(line, roots)

            if root and relativePath then
                scannedPaths = scannedPaths + 1

                self:addFile(foundFiles, root, relativePath, line)
            end
        end
    end

    return scannedPaths
end

-- Runs listing commands through os.execute and reads their output from a temporary file.
function CollisionScanner:runScanCommandToFile(paths, roots, foundFiles)
    if type(os) ~= 'table' or type(os.execute) ~= 'function' then
        return 0
    end

    if type(LoadResourceFile) ~= 'function' and (type(io) ~= 'table' or type(io.open) ~= 'function') then
        return 0
    end

    local resourceName = GetCurrentResourceName()
    local resourcePath = GetResourcePath(resourceName)

    if not resourcePath or resourcePath == '' then
        return 0
    end

    -- Write inside this resource and read through LoadResourceFile, which is safer in FiveM than raw io.open.
    local tempFileName = 'clx_collisiondetector_scan.tmp'
    local tempFilePath = Utils.joinPath(resourcePath, tempFileName)
    local commands = Utils.buildFileListCommandsToFile(paths, tempFilePath)

    if not commands then
        return 0
    end

    local totalScannedPaths = 0

    for commandIndex = 1, #commands do
        if self:shouldCancel() then
            break
        end

        local command = commands[commandIndex]

        if command then
            if type(os.remove) == 'function' then
                pcall(os.remove, tempFilePath)
            end

            if type(SaveResourceFile) == 'function' then
                -- Touch the file through FiveM first so LoadResourceFile can reliably read the shell output.
                SaveResourceFile(resourceName, tempFileName, '', 0)
            end

            local executeOk = pcall(function()
                os.execute(command)
            end)

            if executeOk then
                local data = self:readTempFile(resourceName, tempFileName, tempFilePath)

                if data ~= nil then
                    local scannedPaths = self:readScanOutput(data, roots, foundFiles)

                    totalScannedPaths = totalScannedPaths + scannedPaths

                    if type(os.remove) == 'function' then
                        pcall(os.remove, tempFilePath)
                    end

                    if scannedPaths > 0 then
                        return totalScannedPaths
                    end
                end
            end
        end
    end

    if type(os.remove) == 'function' then
        pcall(os.remove, tempFilePath)
    end

    return totalScannedPaths
end

-- Executes the full scan lifecycle and returns raw duplicate index data for the reporter.
function CollisionScanner:scan()
    local foundFiles = {}
    local roots, resourceCount = self:collectAssetRoots()
    local scannedPaths = 0
    self:startProgress(#roots, resourceCount)

    for index = 1, #roots, self.rootBatchSize do
        if self:shouldCancel() then
            break
        end

        local batch = {}
        local maxIndex = math.min(index + self.rootBatchSize - 1, #roots)

        for rootIndex = index, maxIndex do
            batch[#batch + 1] = roots[rootIndex]
        end

        local batchScannedPaths = self:scanRootBatch(batch, foundFiles)
        scannedPaths = scannedPaths + batchScannedPaths

        -- Yield between batches to keep startup impact predictable.
        Wait(0)

        if self:shouldCancel() then
            break
        end
    end

    if self.canceled then
        self:cancelProgress()
    else
        self:finishProgress()
    end

    return {
        filesByName = foundFiles,
        scannedPaths = scannedPaths,
        scannedRoots = self.progress.scannedRoots,
        totalRoots = #roots,
        scannedResources = resourceCount,
        canceled = self.canceled
    }
end
