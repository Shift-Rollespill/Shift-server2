-- Flecca-ran. Serveren eier tilstanden til hver filial:
--   idle -> hacking (noen står ved panelet) -> timelock (tidslåsen går) -> open (hvelvet er åpent)
-- og nullstiller banken etter Config.ResetMinutes, eller kort tid etter at siste boks er tømt.
local banks = {}         -- [i] = tilstand
local globalCooldown = 0 -- unix-tid

for i, def in ipairs(Config.Banks) do
    local lockers = {}
    for l = 1, #def.lockers do lockers[l] = { opened = false } end
    banks[i] = { status = 'idle', lockers = lockers, cooldownUntil = 0 }
end

FleecaState = banks -- testene leser denne

local function view(i)
    local b = banks[i]
    local lockers = {}
    for l, lk in ipairs(b.lockers) do lockers[l] = { opened = lk.opened, busy = lk.busyBy ~= nil } end
    return { status = b.status, openIn = b.openAt and math.max(0, b.openAt - os.time()) or nil, lockers = lockers }
end

local function broadcast(i) TriggerClientEvent('shift_fleecaran:state', -1, i, view(i)) end

local function near(src, coords, range)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return false end
    return #(GetEntityCoords(ped) - coords) <= range
end

local function player(src) return exports.qbx_core:GetPlayer(src) end
local function isPolice(src)
    local job = (player(src) or { PlayerData = {} }).PlayerData.job
    return job and (job.type == 'leo' or job.name == 'police') and job.onduty or false
end
local function copsOnDuty()
    local count = exports.qbx_core:GetDutyCountType('leo')
    return count or 0
end

local function reset(i, cooldownMinutes)
    local b = banks[i]
    b.status, b.openAt, b.startedAt, b.hacker, b.hackStarted, b.emptyAt = 'idle', nil, nil, nil, nil, nil
    for _, lk in ipairs(b.lockers) do lk.opened, lk.busyBy, lk.busySince = false, nil, nil end
    if cooldownMinutes then b.cooldownUntil = math.max(b.cooldownUntil, os.time() + cooldownMinutes * 60) end
    broadcast(i)
end

-- Mislykket/avbrutt forsøk: bankpause, og kort global pause så ingen kan spamme stille alarm
-- ved å hoppe mellom filialene.
local function failReset(i)
    globalCooldown = math.max(globalCooldown, os.time() + (Config.FailGlobalSeconds or 120))
    reset(i, Config.FailCooldownSeconds / 60)
end

local function anyActive()
    for _, b in ipairs(banks) do if b.status ~= 'idle' then return true end end
    return false
end

local function alarm(i)
    local def = Config.Banks[i]
    TriggerEvent('ps-dispatch:server:notify', {
        message = ('Ran: %s'):format(def.name),
        codeName = 'bankrobbery',
        code = Config.Dispatch.code,
        icon = Config.Dispatch.icon,
        priority = 1,
        information = 'Stille alarm fra hvelvpanelet.',
        coords = def.panel,
        alert = Config.Dispatch.blip,
        jobs = { 'leo' },
    })
end

lib.callback.register('shift_fleecaran:all', function()
    local out = {}
    for i in ipairs(banks) do out[i] = view(i) end
    return out
end)

---------------------------------------------------------------------------------------------------
-- Panelet
---------------------------------------------------------------------------------------------------

lib.callback.register('shift_fleecaran:startHack', function(src, i)
    local def, b = Config.Banks[tonumber(i) or -1], banks[tonumber(i) or -1]
    if not def then return false, 'error' end
    if not near(src, def.panel, 3.0) then return false, 'too_far' end
    if isPolice(src) then return false, 'police' end
    if b.status ~= 'idle' then return false, 'busy' end
    if os.time() < b.cooldownUntil then return false, 'cooldown', b.cooldownUntil - os.time() end
    if anyActive() or os.time() < globalCooldown then return false, 'global' end
    if copsOnDuty() < Config.CopsNeeded then return false, 'cops' end
    if (exports.ox_inventory:Search(src, 'count', Config.HackItem) or 0) < 1 then return false, 'no_item' end

    b.status, b.hacker, b.hackStarted = 'hacking', src, os.time()
    alarm(i)
    broadcast(i)
    return true
end)

lib.callback.register('shift_fleecaran:finishHack', function(src, i, passed)
    i = tonumber(i) or -1
    local def, b = Config.Banks[i], banks[i]
    if not b or b.status ~= 'hacking' or b.hacker ~= src then return false, 'error' end
    if os.time() - b.hackStarted > Config.HackTimeoutSeconds then
        failReset(i)
        return false, 'timeout'
    end
    if not near(src, def.panel, 4.0) then
        failReset(i)
        return false, 'too_far'
    end

    -- «passed» kommer fra klienten. En hacking kan ikke bli ferdig raskere enn fremdriftslinja
    -- og minispillet tar, så et for raskt «bestått» regnes som juks og teller som feilet.
    if passed and os.time() - b.hackStarted < (Config.HackMinSeconds or 7) then passed = false end

    if not passed then
        local broke = math.random() < Config.HackBreakChance
        if broke then exports.ox_inventory:RemoveItem(src, Config.HackItem, 1) end
        failReset(i)
        return true, 'failed', broke
    end

    if not exports.ox_inventory:RemoveItem(src, Config.HackItem, 1) then
        failReset(i)
        return false, 'no_item'
    end
    b.status, b.hacker = 'timelock', nil
    b.startedAt = os.time()
    b.openAt = os.time() + Config.TimelockSeconds
    globalCooldown = os.time() + Config.GlobalCooldownMinutes * 60
    broadcast(i)
    return true, 'timelock', Config.TimelockSeconds
end)

--- Politiet låser hvelvet og avslutter ranet.
lib.callback.register('shift_fleecaran:secure', function(src, i)
    i = tonumber(i) or -1
    local def, b = Config.Banks[i], banks[i]
    if not b or not isPolice(src) then return false, 'not_police' end
    if not near(src, def.panel, 3.0) then return false, 'too_far' end
    if b.status == 'idle' then return false, 'idle' end
    reset(i, Config.BankCooldownMinutes)
    return true
end)

---------------------------------------------------------------------------------------------------
-- Bankboksene
---------------------------------------------------------------------------------------------------

lib.callback.register('shift_fleecaran:startDrill', function(src, i, l)
    i, l = tonumber(i) or -1, tonumber(l) or -1
    local def, b = Config.Banks[i], banks[i]
    local lk = b and b.lockers[l]
    if not lk then return false, 'error' end
    if isPolice(src) then return false, 'police' end
    if b.status ~= 'open' then return false, 'closed' end
    if not near(src, def.lockers[l], 2.0) then return false, 'too_far' end
    if lk.opened then return false, 'opened' end
    if lk.busyBy and GetPlayerName(lk.busyBy) and os.time() - lk.busySince < Config.DrillTimeoutSeconds then return false, 'busy' end
    for _, other in ipairs(b.lockers) do
        if other ~= lk and other.busyBy == src then return false, 'already' end
    end
    if (exports.ox_inventory:Search(src, 'count', Config.DrillItem) or 0) < 1 then return false, 'no_drill' end
    lk.busyBy, lk.busySince = src, os.time()
    broadcast(i)
    return true
end)

local function reward(src)
    local r = Config.Rewards
    local got = {}
    local cash = math.random(r.money.min, r.money.max)
    exports.ox_inventory:AddItem(src, r.money.item, cash)
    got[#got + 1] = { item = r.money.item, count = cash }
    for _, e in ipairs(r.extras) do
        if math.random() < e.chance then
            local n = math.random(e.min, e.max)
            if exports.ox_inventory:AddItem(src, e.item, n) then got[#got + 1] = { item = e.item, count = n } end
        end
    end
    return got
end

lib.callback.register('shift_fleecaran:finishDrill', function(src, i, l, success)
    i, l = tonumber(i) or -1, tonumber(l) or -1
    local def, b = Config.Banks[i], banks[i]
    local lk = b and b.lockers[l]
    if not lk or lk.busyBy ~= src then return false, 'error' end
    local tooFast = os.time() - lk.busySince < Config.DrillMinSeconds
    lk.busyBy, lk.busySince = nil, nil

    if not success or tooFast or b.status ~= 'open' or not near(src, def.lockers[l], 2.5) then
        local broke = success ~= true and math.random() < Config.DrillBreakChance
        if broke then exports.ox_inventory:RemoveItem(src, Config.DrillItem, 1) end
        broadcast(i)
        return true, 'failed', broke
    end

    -- Kan ikke spilleren bære pengene, forblir boksen lukket i stedet for at loot forsvinner.
    if exports.ox_inventory:CanCarryItem(src, Config.Rewards.money.item, Config.Rewards.money.max) == false then
        broadcast(i)
        return true, 'full'
    end
    lk.opened = true
    local got = reward(src)
    local left = 0
    for _, other in ipairs(b.lockers) do if not other.opened then left = left + 1 end end
    if left == 0 then b.emptyAt = os.time() end
    broadcast(i)
    return true, 'opened', got, left
end)

---------------------------------------------------------------------------------------------------
-- Tidslås og nullstilling
---------------------------------------------------------------------------------------------------

function FleecaTick()
    local now = os.time()
    for i, b in ipairs(banks) do
        if b.status == 'hacking' and now - b.hackStarted > Config.HackTimeoutSeconds then
            failReset(i)
        elseif b.status == 'timelock' and now >= b.openAt then
            b.status = 'open'
            broadcast(i)
        elseif b.status == 'open' then
            if now - b.startedAt >= Config.ResetMinutes * 60
                or (b.emptyAt and now - b.emptyAt >= Config.ResetAfterEmptyMinutes * 60) then
                reset(i, Config.BankCooldownMinutes)
            end
        end
    end
end

CreateThread(function()
    while true do
        Wait(1000)
        FleecaTick()
    end
end)

AddEventHandler('playerDropped', function()
    local src = source
    for i, b in ipairs(banks) do
        if b.status == 'hacking' and b.hacker == src then failReset(i) end
        for _, lk in ipairs(b.lockers) do
            if lk.busyBy == src then lk.busyBy, lk.busySince = nil, nil broadcast(i) end
        end
    end
end)
