CollisionEscrow = {}

local Utils = CollisionUtils
local UNENCRYPTED_EXTENSIONS = {
    '.ymap',
    '.ytyp',
    '.ycd',
    '.ytd',
    '.meta'
}
local ALWAYS_UNENCRYPTED_LOOKUP = Utils.buildExtensionLookup(UNENCRYPTED_EXTENSIONS)

-- Read resource files through FiveM so escrow and virtual resource paths behave consistently.
local function readResourceFile(resourceName, fileName)
    if type(LoadResourceFile) ~= 'function' then
        return nil
    end

    local ok, data = pcall(LoadResourceFile, resourceName, fileName)

    if ok and type(data) == 'string' then
        return data
    end

    return nil
end

-- Check for metadata files through FiveM first, then fall back to raw filesystem access.
local function resourceFileExists(resourceName, fileName)
    if readResourceFile(resourceName, fileName) ~= nil then
        return true
    end

    if type(GetResourcePath) ~= 'function' or type(io) ~= 'table' or type(io.open) ~= 'function' then
        return false
    end

    local resourcePath = GetResourcePath(resourceName)

    if not resourcePath or resourcePath == '' then
        return false
    end

    local absolutePath = Utils.joinPath(resourcePath, fileName)
    local file = io.open(absolutePath, 'rb')

    if not file then
        return false
    end

    file:close()
    return true
end

-- Remove comments before parsing manifest directives so commented escrow_ignore blocks are ignored.
local function stripLuaComments(content)
    content = tostring(content or '')
    content = content:gsub('%-%-%[%[.-%]%]', '')
    content = content:gsub('%-%-[^\r\n]*', '')

    return content
end

-- Extract single- and double-quoted Lua strings without executing manifest code.
local function parseQuotedStrings(content)
    local values = {}
    local index = 1
    local length = #content

    while index <= length do
        local quote = content:sub(index, index)

        if quote == '\'' or quote == '"' then
            local value = {}
            index = index + 1

            while index <= length do
                local char = content:sub(index, index)

                if char == '\\' and index < length then
                    value[#value + 1] = content:sub(index + 1, index + 1)
                    index = index + 2
                elseif char == quote then
                    break
                else
                    value[#value + 1] = char
                    index = index + 1
                end
            end

            values[#values + 1] = table.concat(value)
        end

        index = index + 1
    end

    return values
end

-- Find the matching closing brace for an escrow_ignore table while respecting quoted strings.
local function findClosingBrace(content, openIndex)
    local depth = 0
    local index = openIndex
    local length = #content
    local quote = nil

    while index <= length do
        local char = content:sub(index, index)

        if quote then
            if char == '\\' then
                index = index + 1
            elseif char == quote then
                quote = nil
            end
        elseif char == '\'' or char == '"' then
            quote = char
        elseif char == '{' then
            depth = depth + 1
        elseif char == '}' then
            depth = depth - 1

            if depth <= 0 then
                return index
            end
        end

        index = index + 1
    end

    return nil
end

-- Normalize manifest glob paths to the same slash format used by scan results.
local function normalizePattern(pattern)
    pattern = Utils.normalizePath(pattern):gsub('^/', '')

    if pattern == '' then
        return nil
    end

    return pattern
end

-- Parse escrow_ignore directives from fxmanifest.lua or __resource.lua content.
local function extractEscrowIgnorePatterns(manifestContent)
    local patterns = {}
    local content = stripLuaComments(manifestContent)
    local searchIndex = 1

    while true do
        local startIndex, endIndex = content:find('escrow_ignore', searchIndex, true)

        if not startIndex then
            break
        end

        local nextIndex = endIndex + 1
        local nextCharIndex = content:find('%S', nextIndex)

        if not nextCharIndex then
            break
        end

        local nextChar = content:sub(nextCharIndex, nextCharIndex)
        local values = {}

        if nextChar == '{' then
            local closeIndex = findClosingBrace(content, nextCharIndex)

            if closeIndex then
                values = parseQuotedStrings(content:sub(nextCharIndex + 1, closeIndex - 1))
                searchIndex = closeIndex + 1
            else
                searchIndex = nextCharIndex + 1
            end
        elseif nextChar == '\'' or nextChar == '"' then
            local parsedValues = parseQuotedStrings(content:sub(nextCharIndex))
            values = parsedValues[1] and { parsedValues[1] } or {}
            searchIndex = nextCharIndex + 1
        else
            searchIndex = nextCharIndex + 1
        end

        for i = 1, #values do
            local pattern = normalizePattern(values[i])

            if pattern then
                patterns[#patterns + 1] = pattern
            end
        end
    end

    return patterns
end

local patternSpecialCharacters = {
    ['^'] = true,
    ['$'] = true,
    ['('] = true,
    [')'] = true,
    ['%'] = true,
    ['.'] = true,
    ['['] = true,
    [']'] = true,
    ['+'] = true,
    ['-'] = true,
    ['?'] = true
}

-- Escape Lua pattern metacharacters before adding glob wildcard support.
local function escapePatternChar(char)
    if patternSpecialCharacters[char] then
        return '%' .. char
    end

    return char
end

-- Convert common escrow_ignore globs into Lua patterns for best-effort matching.
local function globToLuaPattern(glob)
    local pattern = {}
    local index = 1
    local length = #glob

    while index <= length do
        local char = glob:sub(index, index)
        local nextChar = glob:sub(index + 1, index + 1)

        if char == '*' and nextChar == '*' then
            pattern[#pattern + 1] = '.*'
            index = index + 2
        elseif char == '*' then
            pattern[#pattern + 1] = '[^/]*'
            index = index + 1
        elseif char == '?' then
            pattern[#pattern + 1] = '[^/]'
            index = index + 1
        else
            pattern[#pattern + 1] = escapePatternChar(char)
            index = index + 1
        end
    end

    return '^' .. table.concat(pattern) .. '$'
end

-- Check whether a scanned path is covered by an escrow_ignore entry.
local function matchesEscrowIgnore(relativePath, pattern)
    relativePath = Utils.normalizePath(relativePath):gsub('^/', '')
    pattern = normalizePattern(pattern)

    if not pattern then
        return false
    end

    if relativePath == pattern then
        return true
    end

    if not pattern:find('[*?]', 1, false) then
        return relativePath:sub(1, #pattern + 1) == (pattern .. '/')
    end

    if relativePath:match(globToLuaPattern(pattern)) then
        return true
    end

    -- Treat **/ as zero or more directories, which is how escrow_ignore patterns are commonly written.
    if pattern:find('**/', 1, true) then
        local zeroDirectoryPattern = pattern:gsub('%*%*/', '')
        return relativePath:match(globToLuaPattern(zeroDirectoryPattern)) ~= nil
    end

    return false
end

-- Some GTA metadata/stream formats are never protected by FiveM escrow.
local function getAlwaysUnencryptedStatus(extension)
    return {
        status = 'none',
        label = 'Not encrypted',
        reason = ('Files with the %s extension are not escrow-encrypted and are treated as plain files.'):format(extension)
    }
end

-- Returns whether a path uses an extension that should always be shown as plain.
local function isAlwaysUnencryptedExtension(relativePath)
    local extension = Utils.extension(relativePath)

    if not extension then
        return false, nil
    end

    return ALWAYS_UNENCRYPTED_LOOKUP[extension] == true, extension
end

-- Inspect resource-level escrow metadata once before per-file status checks.
function CollisionEscrow.inspectResource(resourceName)
    local manifest = readResourceFile(resourceName, 'fxmanifest.lua') or readResourceFile(resourceName, '__resource.lua')

    return {
        hasFxap = resourceFileExists(resourceName, '.fxap'),
        manifestRead = manifest ~= nil,
        ignoredPatterns = manifest and extractEscrowIgnorePatterns(manifest) or {},
        fileStatusCache = {}
    }
end

-- Resolve a file's displayable escrow status for the admin report.
function CollisionEscrow.getFileStatus(resourceEscrow, relativePath)
    local normalizedPath = Utils.normalizePath(relativePath):gsub('^/', '')
    local alwaysUnencrypted, extension = isAlwaysUnencryptedExtension(normalizedPath)

    if alwaysUnencrypted then
        return getAlwaysUnencryptedStatus(extension)
    end

    if type(resourceEscrow) ~= 'table' then
        return {
            status = 'unknown',
            label = 'Escrow unknown',
            reason = 'Resource escrow metadata was not available.'
        }
    end

    resourceEscrow.fileStatusCache = type(resourceEscrow.fileStatusCache) == 'table' and resourceEscrow.fileStatusCache or {}

    if resourceEscrow.fileStatusCache[normalizedPath] then
        return resourceEscrow.fileStatusCache[normalizedPath]
    end

    local status

    if not resourceEscrow.hasFxap then
        status = {
            status = 'none',
            label = 'Not encrypted',
            reason = 'No .fxap file was found for this resource.'
        }
    else
        for i = 1, #(resourceEscrow.ignoredPatterns or {}) do
            if matchesEscrowIgnore(normalizedPath, resourceEscrow.ignoredPatterns[i]) then
                status = {
                    status = 'ignored',
                    label = 'Not encrypted',
                    reason = 'The file matches an escrow_ignore entry in the resource manifest.'
                }
                break
            end
        end

        if not status then
            status = {
                status = 'encrypted',
                label = 'Encrypted',
                reason = resourceEscrow.manifestRead
                    and 'A .fxap file exists and this file is not listed in escrow_ignore.'
                    or 'A .fxap file exists, but the manifest could not be read to check escrow_ignore.'
            }
        end
    end

    resourceEscrow.fileStatusCache[normalizedPath] = status
    return status
end
