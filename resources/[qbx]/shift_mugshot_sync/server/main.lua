local MAX_MUGSHOT_LENGTH = 3 * 1024 * 1024 -- 3MB, sanity cap against abuse

---@param dataUri string base64 data URI, e.g. "data:image/png;base64,...."
---@param filename string
---@return string? url
local function UploadMugshotToFivemanage(dataUri, filename)
    local p = promise.new()

    PerformHttpRequest('https://api.fivemanage.com/api/v3/file/base64', function(statusCode, body)
        if statusCode ~= 200 and statusCode ~= 201 then
            print(('^1[shift_mugshot_sync]^7 Fivemanage upload failed (%s): %s'):format(statusCode, tostring(body)))
            return p:resolve(nil)
        end

        local ok, decoded = pcall(json.decode, body)
        if not ok or not decoded or not decoded.data or not decoded.data.url then
            print('^1[shift_mugshot_sync]^7 Fivemanage upload returned an unexpected response: ' .. tostring(body))
            return p:resolve(nil)
        end

        p:resolve(decoded.data.url)
    end, 'POST', json.encode({
        base64 = dataUri,
        filename = filename
    }), {
        ['Content-Type'] = 'application/json',
        ['Authorization'] = Config.FivemanageApiKey
    })

    return Citizen.Await(p)
end

---@param citizenid string
---@param department string
---@return boolean missing
local function IsAvatarMissing(citizenid, department)
    local existing = MySQL.scalar.await(
        "SELECT avatar FROM lbtablet_mdt_profiles WHERE profile_id = ? AND department = ? AND profile_type = 'player'",
        { citizenid, department }
    )

    return not existing or existing == ''
end

RegisterNetEvent('shift_mugshot_sync:server:saveMugshot', function(mugshot)
    local src = source

    if type(mugshot) ~= 'string' or #mugshot > MAX_MUGSHOT_LENGTH or not mugshot:find('^data:image/') then
        return
    end

    local player = exports.qbx_core:GetPlayer(src)
    if not player or not player.PlayerData then return end

    local citizenid = player.PlayerData.citizenid
    if not citizenid then return end

    local departmentsNeeded = {}

    for i = 1, #Config.Departments do
        local department = Config.Departments[i]

        if not Config.OnlyIfMissing or IsAvatarMissing(citizenid, department) then
            departmentsNeeded[#departmentsNeeded + 1] = department
        end
    end

    if #departmentsNeeded == 0 then return end

    local avatarUrl = UploadMugshotToFivemanage(mugshot, ('mugshot_%s.png'):format(citizenid))
    if not avatarUrl then return end

    for i = 1, #departmentsNeeded do
        MySQL.update.await([[
            INSERT INTO lbtablet_mdt_profiles (profile_id, department, avatar, profile_type)
            VALUES (?, ?, ?, 'player')
            ON DUPLICATE KEY UPDATE avatar = VALUES(avatar)
        ]], { citizenid, departmentsNeeded[i], avatarUrl })
    end
end)
