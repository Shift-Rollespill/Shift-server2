local function getLicense(src)
    for _, id in ipairs(GetPlayerIdentifiers(src)) do
        if id:sub(1, 8) == 'license:' then return id end
    end
    return nil
end

-- Loadscreen music (track + volume) needs to survive reconnects, but the
-- player hasn't picked a character yet at this point -- there's no
-- citizenid to key it to, so it's tied to their license instead (one
-- preference per account, shared across all their characters).
--
-- Handed to the loading screen via deferrals.handover (arrives client-side
-- as window.nuiHandoverData) instead of relying on the NUI's own
-- localStorage -- FiveM's loading-screen browser context doesn't reliably
-- keep that between sessions, which is the actual bug being fixed here.
--
-- Uses server-side SetResourceKvpString/GetResourceKvpString on purpose,
-- not the client-side equivalent -- the client native is confirmed missing
-- on this server's build (see the pcall + comment around
-- GetResourceKvpString in shift-multikarakter/client/main.lua). The
-- server-side native is a separate implementation and isn't affected.
local function loadAudioState(license)
    if not license then return {} end
    local raw = GetResourceKvpString('audio:' .. license)
    if not raw then return {} end
    local ok, decoded = pcall(json.decode, raw)
    if not ok or type(decoded) ~= 'table' then return {} end
    return decoded
end

AddEventHandler('playerConnecting', function(_, _, deferrals)
    local src = source
    deferrals.defer()
    Wait(0) -- FiveM requires at least a tick between defer() and the next deferral call
    deferrals.handover({ shiftLoadingAudio = loadAudioState(getLicense(src)) })
    Wait(0) -- ...and again before done()
    deferrals.done()
end)

RegisterNetEvent('shift_loading:saveAudioState', function(state)
    if type(state) ~= 'table' then return end
    local license = getLicense(source)
    if not license then return end

    local safe = {
        volume = type(state.volume) == 'number' and math.max(0.0, math.min(1.0, state.volume)) or nil,
        trackIdx = type(state.trackIdx) == 'number' and math.floor(state.trackIdx) or nil
    }
    SetResourceKvpString('audio:' .. license, json.encode(safe))
end)

RegisterNetEvent('shift_loading:requestResources', function()
    local src = source
    local resources = {}
    for i = 0, GetNumResources() - 1 do
        local name = GetResourceByFindIndex(i)
        if name and name ~= '' then
            table.insert(resources, name)
        end
    end
    TriggerClientEvent('shift_loading:receiveResources', src, resources)
end)
