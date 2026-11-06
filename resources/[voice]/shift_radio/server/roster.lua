-- Who is on which channel, for the radio screen and the on-screen channel lists.
--
-- The speaker refresh (server/speakers.lua) already reads every inventory twice a
-- second; it hands the result here as tuned[source] = {tx = channel|0, rx = {...}}.
-- Each player is only ever sent the channels they are tuned to themselves.
--
-- Name:      the character, as "Etternavn. F" (lastname + first letter of firstname).
-- Callsign:  lb-tablet, through shift_dutygps' cache (exports.shift_dutygps:getCallsignInfo).
-- Colour:    shift_dutygps Config.CallsignColors -> the same colour as the map blip.

RadioRoster = {}

local tuned = {}       -- last snapshot from the speaker refresh
local talking = {}     -- talking[source] = channel they are transmitting on right now
local lastSent = {}    -- lastSent[source] = encoded payload, so unchanged lists are not resent
local identities = {}  -- identities[source] = { expires, name, callsign, colour }

local function firstLetter(text)
    if type(text) ~= 'string' or text == '' then return '' end
    return text:match(utf8.charpattern) or text:sub(1, 1)
end

function RadioRoster.formatName(firstname, lastname)
    firstname = type(firstname) == 'string' and firstname:gsub('^%s+', ''):gsub('%s+$', '') or ''
    lastname = type(lastname) == 'string' and lastname:gsub('^%s+', ''):gsub('%s+$', '') or ''
    if lastname == '' then return firstname end
    if firstname == '' then return lastname end
    return ('%s. %s'):format(lastname, firstLetter(firstname))
end

local function callsignInfo(source)
    if GetResourceState('shift_dutygps') ~= 'started' then return nil end
    local ok, info = pcall(function() return exports.shift_dutygps:getCallsignInfo(source) end)
    return ok and type(info) == 'table' and info or nil
end

function RadioRoster.identity(source)
    local now = GetGameTimer()
    local cached = identities[source]
    if cached and now < cached.expires then return cached end
    local player = exports.qbx_core:GetPlayer(source)
    local charinfo = player and player.PlayerData and player.PlayerData.charinfo or {}
    local info = callsignInfo(source)
    local identity = {
        -- shift_dutygps answers from a cache and fills it in the background; ask
        -- again soon while it has nothing, so a fresh login gets its callsign quickly.
        expires = now + (info and 5000 or 1500),
        name = RadioRoster.formatName(charinfo.firstname, charinfo.lastname),
        callsign = info and info.callsign or nil,
        colour = info and Shared.BlipColours[tonumber(info.colour)] or Shared.NoCallsignColour,
    }
    if identity.name == '' then identity.name = GetPlayerName(source) or ('#' .. source) end
    identities[source] = identity
    return identity
end

local function sortMembers(a, b)
    if a.talking ~= b.talking then return a.talking end
    if a.tx ~= b.tx then return a.tx end
    if a.name ~= b.name then return a.name < b.name end
    return a.id < b.id
end

-- Builds and sends every player's lists from the current snapshot.
function RadioRoster.publish()
    local channels = {}
    for source, entry in pairs(tuned) do
        if entry.tx > 0 then
            channels[entry.tx] = channels[entry.tx] or {}
            channels[entry.tx][source] = true
        end
        for _, channel in ipairs(entry.rx) do
            channels[channel] = channels[channel] or {}
            channels[channel][source] = channels[channel][source] or false
        end
    end
    local lists = {}
    for channel, members in pairs(channels) do
        local list = {}
        for source, tx in pairs(members) do
            local identity = RadioRoster.identity(source)
            list[#list+1] = {
                id = source, name = identity.name, callsign = identity.callsign, colour = identity.colour,
                tx = tx, talking = tx and talking[source] == channel or false,
            }
        end
        table.sort(list, sortMembers)
        lists[channel] = list
    end
    for source, entry in pairs(tuned) do
        local payload = {}
        local order = {}
        if entry.tx > 0 then order[1] = entry.tx end
        for _, channel in ipairs(entry.rx) do order[#order+1] = channel end
        for _, channel in ipairs(order) do
            payload[#payload+1] = { channel = channel, tx = channel == entry.tx, members = lists[channel] or {} }
        end
        local encoded = json.encode(payload)
        if lastSent[source] ~= encoded then
            lastSent[source] = encoded
            TriggerClientEvent('shift_radio:client:roster', source, payload)
        end
    end
    for source in pairs(lastSent) do
        if not tuned[source] then
            lastSent[source] = nil
            TriggerClientEvent('shift_radio:client:roster', source, {})
        end
    end
end

function RadioRoster.update(snapshot)
    tuned = snapshot or {}
    for source, channel in pairs(talking) do
        if not tuned[source] or tuned[source].tx ~= channel then talking[source] = nil end
    end
    RadioRoster.publish()
end

-- pma-voice reports push-to-talk per transmit channel (server/module/radio.lua).
AddEventHandler('pma-voice:radioTalkingChanged', function(source, channel, isTalking)
    source = tonumber(source)
    channel = tonumber(channel)
    if not source or not channel then return end
    if isTalking and channel > 0 then
        talking[source] = channel
    elseif talking[source] then
        talking[source] = nil
    else
        return
    end
    RadioRoster.publish()
end)

AddEventHandler('playerDropped', function()
    local source = source
    tuned[source], talking[source], lastSent[source], identities[source] = nil, nil, nil, nil
end)

-- Job changes can give or take a callsign: drop the cached identity.
AddEventHandler('QBCore:Server:OnJobUpdate', function(source)
    identities[tonumber(source) or source] = nil
end)

-- The "Deg" row on the radio screen.
lib.callback.register('shift_radio:server:identity', function(source)
    local identity = RadioRoster.identity(source)
    return { id = source, name = identity.name, callsign = identity.callsign, colour = identity.colour }
end)
