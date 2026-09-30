CollisionReporter = {}

local Utils = CollisionUtils

-- Return sorted table keys so reports stay stable between scans.
local function sortedKeys(tbl)
    local keys = {}

    for key in pairs(tbl or {}) do
        keys[#keys + 1] = key
    end

    table.sort(keys)

    return keys
end

-- Echo the configured extension list into the report so the UI can build its type filter.
local function collectConfiguredExtensions(config)
    local lookup = Utils.buildExtensionLookup(type(config) == 'table' and config.Extensions or nil)
    local extensions = sortedKeys(lookup)

    return extensions
end

-- Convert the scanner's filename index into duplicate-only groups.
function CollisionReporter.collectDuplicates(filesByName)
    local duplicates = {}
    local keys = sortedKeys(filesByName)

    for i = 1, #keys do
        local fileName = keys[i]
        local entries = filesByName[fileName]

        if entries and #entries > 1 then
            Utils.sortEntries(entries)
            duplicates[#duplicates + 1] = {
                fileName = fileName,
                count = #entries,
                entries = entries
            }
        end
    end

    return duplicates
end

-- Builds a serializable report for the admin UI instead of printing scan results to console.
function CollisionReporter.buildReport(results, config)
    results = results or {}
    local duplicates = CollisionReporter.collectDuplicates(results.filesByName)

    return {
        duplicates = duplicates,
        extensions = collectConfiguredExtensions(config),
        duplicateGroups = #duplicates,
        canceled = results.canceled == true,
        scannedResources = results.scannedResources or 0,
        scannedRoots = results.scannedRoots or 0,
        totalRoots = results.totalRoots or results.scannedRoots or 0,
        scannedPaths = results.scannedPaths or 0
    }
end
