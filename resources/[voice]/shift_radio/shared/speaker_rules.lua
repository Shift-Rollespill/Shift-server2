RadioSpeakerRules = {}
function RadioSpeakerRules.channel(value, maximum)
    local n = tonumber(value)
    if not n or n ~= n or n < 0 or n > maximum or (n > 0 and n < 1) then return nil end
    return math.floor(n * 100 + 0.5) / 100
end
function RadioSpeakerRules.volume(value)
    local n = tonumber(value) or 50
    if n ~= n then n = 50 end
    return math.max(0, math.min(100, math.floor(n + 0.5)))
end
function RadioSpeakerRules.distance(a, b)
    return math.sqrt((a.x-b.x)^2 + (a.y-b.y)^2 + (a.z-b.z)^2)
end

-- Choose one receiver per talker/listener pair: multiple radios must not amplify a voice.
-- Player positions and radio ownership come from the server, never a client request.
function RadioSpeakerRules.routes(radios, players, channelMembers)
    local routes, grid = {}, {}
    local cell = 12
    for id, player in pairs(players) do
        local key = ('%s:%s:%s'):format(player.bucket, math.floor(player.coords.x/cell), math.floor(player.coords.y/cell))
        grid[key] = grid[key] or {}; grid[key][id] = player
    end
    for _, radio in ipairs(radios) do
        local candidates = {}
        if radio.private and players[radio.owner] then
            candidates[radio.owner] = players[radio.owner]
        else
            local reach = math.ceil(radio.range / cell)
            local x, y = math.floor(radio.coords.x/cell), math.floor(radio.coords.y/cell)
            for dx = -reach, reach do for dy = -reach, reach do
                local nearby = grid[('%s:%s:%s'):format(radio.bucket, x+dx, y+dy)] or {}
                for id, player in pairs(nearby) do candidates[id] = player end
            end end
        end
        for listener, player in pairs(candidates) do
            local distance = RadioSpeakerRules.distance(player.coords, radio.coords)
            if player.bucket == radio.bucket and distance < radio.range and radio.volume > 0 then
                local gain = radio.volume / 100 * (1-distance/radio.range)^2
                for talker in pairs(channelMembers[radio.channel] or {}) do
                    if talker ~= listener and talker ~= radio.owner then
                        routes[talker] = routes[talker] or {}
                        local previous = routes[talker][listener]
                        if not previous or gain > previous.gain then
                            routes[talker][listener] = {
                                radioId = radio.id, channel = radio.channel,
                                x = radio.coords.x, y = radio.coords.y, z = radio.coords.z,
                                range = radio.range, volume = radio.volume / 100,
                                private = radio.private or false, gain = gain,
                            }
                        end
                    end
                end
            end
        end
    end
    return routes
end
