-- Shift skrapelodd, server. Gevinsten trekkes her når loddet åpnes; klienten får bare rutenettet å vise.
-- Utbetaling skjer når loddet lukkes. Logger spilleren ut med loddet åpent, lagres gevinsten (KVP)
-- og betales neste gang karakteren logger inn, så et åpnet lodd aldri går tapt.
local ITEM = 'skrapelodd'
local active = {} -- [src] = { cid, prize, cells }

local function kr(n) return ('%s kr'):format(lib.math.groupdigits(n, ' ')) end
local function owedKey(cid) return ('skyld:%s'):format(cid) end

local function addOwed(cid, amount)
    SetResourceKvpInt(owedKey(cid), GetResourceKvpInt(owedKey(cid)) + amount)
end

local function pay(src, notify)
    local t = active[src]
    if not t then return end
    active[src] = nil -- nullstilles først: samme lodd kan aldri betales to ganger
    if t.prize > 0 then
        -- betal bare til karakteren som åpnet loddet (spilleren kan ha byttet karakter), ellers lagres gevinsten
        local player = exports.qbx_core:GetPlayer(src)
        local same = player and player.PlayerData.citizenid == t.cid
        if not same or not exports.qbx_core:AddMoney(src, 'cash', t.prize, 'skrapelodd-gevinst') then
            addOwed(t.cid, t.prize)
            return
        end
        if notify then exports.qbx_core:Notify(src, ('Du vant %s på skrapeloddet!'):format(kr(t.prize)), 'success') end
    elseif notify then
        exports.qbx_core:Notify(src, 'Ingen gevinst denne gangen.', 'inform')
    end
end

local function payOwed(src, cid)
    local owed = GetResourceKvpInt(owedKey(cid))
    if owed <= 0 then return end
    DeleteResourceKvp(owedKey(cid))
    if not exports.qbx_core:AddMoney(src, 'cash', owed, 'skrapelodd-gevinst (utestående)') then
        SetResourceKvpInt(owedKey(cid), owed) -- ikke tapt: prøves igjen ved neste innlogging
        return
    end
    exports.qbx_core:Notify(src, ('Gevinst fra skrapeloddet ditt: %s.'):format(kr(owed)), 'success')
end

local opening = {} -- [src] = true mens et lodd åpnes, så to samtidige kall ikke trekker to lodd

lib.callback.register('shift_skrapelodd:open', function(src, slot)
    local t = active[src]
    if t then return { cells = t.cells, prize = t.prize } end
    if opening[src] then return nil end

    local player = exports.qbx_core:GetPlayer(src)
    if not player then return nil end
    local n = tonumber(slot)
    slot = n and math.tointeger(n) or nil -- NaN, brøker og tekst blir nil (da brukes et hvilket som helst lodd)
    local item = slot and exports.ox_inventory:GetSlot(src, slot)
    if not item or item.name ~= ITEM then slot = nil end
    opening[src] = true
    local removed = exports.ox_inventory:RemoveItem(src, ITEM, 1, nil, slot)
    opening[src] = nil
    if not removed then return nil end

    t = Skrapelodd.new()
    t.cid = player.PlayerData.citizenid
    active[src] = t
    return { cells = t.cells, prize = t.prize }
end)

RegisterNetEvent('shift_skrapelodd:done', function()
    pay(source, true)
end)

AddEventHandler('playerDropped', function()
    local t = active[source]
    opening[source] = nil
    if not t then return end
    active[source] = nil
    if t.prize > 0 then addOwed(t.cid, t.prize) end
end)

AddEventHandler('QBCore:Server:PlayerLoaded', function(player)
    local data = type(player) == 'table' and player.PlayerData
    if data and data.source then SetTimeout(3000, function() payOwed(data.source, data.citizenid) end) end
end)

AddEventHandler('onResourceStart', function(name)
    if name ~= GetCurrentResourceName() then return end
    for _, data in ipairs(exports.qbx_core:GetPlayersData() or {}) do payOwed(data.source, data.citizenid) end
end)

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    for src in pairs(active) do pay(src, false) end
end)
