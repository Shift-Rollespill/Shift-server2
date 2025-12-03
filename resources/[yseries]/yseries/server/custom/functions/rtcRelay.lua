--[[
╔════════════════════════════════════════════════════════════════════════════════╗
║                         RTC RELAY SERVER MODULE                                ║
╠════════════════════════════════════════════════════════════════════════════════╣
║  Handles dynamic TURN server credential generation for video calls.            ║
║  Currently supports Cloudflare's TURN service.                                 ║
╚════════════════════════════════════════════════════════════════════════════════╝
--]]

if not Config.RTCRelay or not Config.RTCRelay.Enabled then
    return
end

if Config.RTCRelay.Provider == "cloudflare" then
    if not RTCRelaySecrets or type(RTCRelaySecrets) ~= "table" or not RTCRelaySecrets.token or not RTCRelaySecrets.apiKey then
        lib.print.error("RTC Relay is enabled but credentials are missing. Please set them in server/apiKeys.lua")
        return
    end

    lib.print.info("RTC Relay enabled, using Cloudflare as the provider.")
end

-- Store active credentials per player (source -> username mapping)
local activeCredentials = {}

--[[
    Revoke Cloudflare TURN credentials for a player
    @param source number Player source ID
--]]
local function RevokeCloudflareCredentials(source)
    local username = activeCredentials[source]

    if not username then
        return
    end

    local url = string.format("https://rtc.live.cloudflare.com/v1/turn/keys/%s/credentials/%s/revoke",
        RTCRelaySecrets.token, username)

    PerformHttpRequest(url, function(status, body, headers, errorData)
        if status >= 200 and status < 300 then
            lib.print.debug(string.format("Successfully revoked RTC relay credentials for player %d (%s).", source, username))
        else
            lib.print.warn(string.format("Failed to revoke RTC relay credentials for player %d (%s). Status: %d", source, username, status))
            if Config.DebugPrint then
                print("Response body:", body)
                print("Error data:", json.encode(errorData))
            end
        end
    end, "POST", "", {
        ["Authorization"] = "Bearer " .. RTCRelaySecrets.apiKey,
        ["Content-Type"] = "application/json"
    })

    activeCredentials[source] = nil
end

--[[
    Generate Cloudflare TURN credentials for a player
    @param source number Player source ID
    @return table|nil ICE servers configuration or nil on failure
--]]
local function GetCloudflareCredentials(source)
    -- Revoke any existing credentials first
    RevokeCloudflareCredentials(source)

    local url = string.format("https://rtc.live.cloudflare.com/v1/turn/keys/%s/credentials/generate-ice-servers",
        RTCRelaySecrets.token)

    local credentialsPromise = promise.new()

    local ttl = Config.RTCRelay.CredentialTTL or 86400
    if ttl > 86400 then
        ttl = 86400 -- Max 24 hours
    end

    PerformHttpRequest(url, function(status, body, headers, errorData)
        if status ~= 201 then
            lib.print.error(string.format("Failed to get RTC relay credentials from Cloudflare. Status: %d", status))
            if Config.DebugPrint then
                print("Response body:", body)
                print("Headers:", json.encode(headers))
                print("Error data:", json.encode(errorData))
            end

            credentialsPromise:resolve(nil)
            return
        end

        local success, credentials = pcall(json.decode, body)

        if not success or not credentials or not credentials.iceServers then
            lib.print.error("Failed to parse RTC relay credentials from Cloudflare. Invalid response.")
            if Config.DebugPrint then
                print("Response body:", body)
            end

            credentialsPromise:resolve(nil)
            return
        end

        -- Extract username from credentials for revocation tracking
        local username = nil
        for i = 1, #credentials.iceServers do
            if credentials.iceServers[i].username then
                username = credentials.iceServers[i].username
                break
            end
        end

        if username then
            activeCredentials[source] = username
        end

        credentialsPromise:resolve(credentials.iceServers)
    end, "POST", json.encode({
        ttl = ttl
    }), {
        ["Authorization"] = "Bearer " .. RTCRelaySecrets.apiKey,
        ["Content-Type"] = "application/json",
        ["Accept"] = "application/json"
    })

    return Citizen.Await(credentialsPromise)
end

--[[
    Server callback to get RTC relay credentials
    @param source number Player source ID
    @return table|nil ICE servers configuration or nil on failure
--]]
lib.callback.register('yseries:server:rtc:get-relay-credentials', function(source)
    if Config.RTCRelay.Provider == "cloudflare" then
        return GetCloudflareCredentials(source)
    end

    lib.print.error("RTC Relay is enabled but no valid provider was configured.")
    return nil
end)

-- Cleanup credentials when player disconnects
AddEventHandler("playerDropped", function()
    local src = source

    if Config.RTCRelay.Provider == "cloudflare" then
        RevokeCloudflareCredentials(src)
    end
end)

-- Cleanup all credentials when resource stops
local function RevokeAllCredentials()
    for source in pairs(activeCredentials) do
        if Config.RTCRelay.Provider == "cloudflare" then
            RevokeCloudflareCredentials(source)
        end
    end
end

AddEventHandler("onResourceStop", function(resourceName)
    if resourceName == GetCurrentResourceName() then
        RevokeAllCredentials()
    end
end)

AddEventHandler("txAdmin:events:serverShuttingDown", function()
    RevokeAllCredentials()
end)
