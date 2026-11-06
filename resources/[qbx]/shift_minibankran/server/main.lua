--[[
    Serveren eier all tilstand.

    Klienten tegner ringen og rapporterer når et trinn er fullført, men det er
    her trinnene telles, avstand og tid valideres, loot rulles og minibanken
    faktisk åpnes. En klient kan ikke åpne en minibank eller plukke en haug to
    ganger, uansett hva den sender.
--]]

--- [key] = { coords, done, lastStageAt, pryingBy, openedAt, lastRobbed, data }
local atms = {}
--- [lisens] = os.time() for sist fullførte ran
local playerCooldown = {}
local globalCooldownUntil = 0

GlobalState.shiftMinibankLocked = {}

--- Nøkkelen klienten sender må se ut som en nøkkel, ellers er det tull.
--- @param key unknown
--- @return boolean
local function validKey(key)
    return type(key) == 'string' and #key <= 32 and key:match('^%-?%d+%.%d:%-?%d+%.%d:%-?%d+%.%d$') ~= nil
end

--- @param coords unknown
--- @return vector3?
local function validCoords(coords)
    if type(coords) ~= 'table' and type(coords) ~= 'vector3' then return end
    local x, y, z = coords.x, coords.y, coords.z
    if type(x) ~= 'number' or type(y) ~= 'number' or type(z) ~= 'number' then return end
    return vec3(x, y, z)
end

--- Stemmer nøkkelen med koordinatene? Nøkkelen er %.1f-avrundet, så en
--- flyttallsforskjell i siste desimal (float32 over nettverket) kan ellers
--- avvise et helt legitimt ran. Tillater derfor 0.06 slingring per akse.
--- @param key string
--- @param coords vector3
--- @return boolean
local function keyMatches(key, coords)
    if AtmKey(coords) == key then return true end

    local kx, ky, kz = key:match('^(%-?%d+%.%d):(%-?%d+%.%d):(%-?%d+%.%d)$')
    if not kx then return false end

    return math.abs(tonumber(kx) - coords.x) <= 0.06
        and math.abs(tonumber(ky) - coords.y) <= 0.06
        and math.abs(tonumber(kz) - coords.z) <= 0.06
end

--- @param source number
--- @param coords vector3
--- @param max number
--- @return boolean
local function nearby(source, coords, max)
    local ped = GetPlayerPed(source)
    if ped == 0 then return false end
    return #(GetEntityCoords(ped) - coords) <= max
end

--- Hvem cooldownen bokføres på. Lisensen brukes, ikke citizenid, av to
--- grunner: exports.qbx_core:GetPlayer serialiserer hele PlayerData over
--- ressursgrensen, og en cooldown per konto kan ikke omgås ved å bytte
--- karakter.
--- @param source number
--- @return string?
local function cooldownId(source)
    return GetPlayerIdentifierByType(source, 'license')
end

local function lockedState()
    local locked = {}
    for key, atm in pairs(atms) do
        if atm.openedAt then locked[key] = true end
    end
    GlobalState.shiftMinibankLocked = locked
end

--- Ruller loot og deler det i haugene som sedlene legger seg i.
--- @return { seed: number, piles: { amount: number, taken: boolean }[] }
local function rollLoot()
    local total = math.random(Config.loot.min, Config.loot.max)
    local piles = {}

    -- Bunker på en fast størrelse (f.eks. 300-500) til totalen er nådd.
    if Config.loot.stackMin and Config.loot.stackMax then
        local left = total
        while left > 0 do
            local amount = math.min(left, math.random(Config.loot.stackMin, Config.loot.stackMax))
            -- Ikke la en bitteliten rest bli en egen bunke - legg den på forrige.
            if left - amount > 0 and left - amount < Config.loot.stackMin then amount = left end
            piles[#piles + 1] = { amount = amount, taken = false }
            left = left - amount
        end
        return { seed = math.random(1, 2147483000), piles = piles }
    end

    local count = math.random(Config.loot.pilesMin, Config.loot.pilesMax)
    local left = total

    for i = 1, count do
        local amount
        if i == count then
            amount = left
        else
            -- Del resten noenlunde jevnt, men ikke helt likt.
            local avg = math.floor(left / (count - i + 1))
            amount = math.max(1, math.random(math.floor(avg * 0.6), math.ceil(avg * 1.4)))
            amount = math.min(amount, left - (count - i))
        end

        left = left - amount
        piles[i] = { amount = amount, taken = false }
    end

    return { seed = math.random(1, 2147483000), piles = piles }
end

--- Automatisk varsel (uten vitner). Config.dispatch.chance = 0 slår det av.
--- @param source number
--- @param coords vector3 minibanken
--- @param open boolean true = minibanken ble åpnet, false = drillingen startet
local function alertPolice(source, coords, open)
    if not Config.dispatch.enable then return end
    if GetResourceState('ps-dispatch') ~= 'started' then return end
    if (Config.dispatch.chance or 0) <= 0 or math.random() > Config.dispatch.chance then return end

    TriggerClientEvent('shift_minibankran:client:dispatch', source, coords, false, open)
end

--- @param key string
local function resetAtm(key)
    local atm = atms[key]
    if not atm then return end

    atm.openedAt = nil
    atm.done = 0
    atm.data = nil
    atm.pryingBy = nil
    atm.lastStageAt = nil
    atm.robbery = nil

    lockedState()
    TriggerClientEvent('shift_minibankran:client:reset', -1, key)
end

--- @param source number
--- @param key string
local function openAtm(source, key)
    local atm = atms[key]
    if not atm or atm.openedAt then return end

    atm.data = rollLoot()
    atm.data.side = atm.side or 1
    atm.openedAt = os.time()
    atm.lastRobbed = atm.openedAt
    atm.pryingBy = nil
    atm.done = Config.minigame.stages

    local cid = cooldownId(source)
    if cid and Config.cooldown.perPlayer > 0 then
        playerCooldown[cid] = atm.openedAt
    end
    if Config.cooldown.global > 0 then
        globalCooldownUntil = atm.openedAt + Config.cooldown.global
    end

    lockedState()

    TriggerClientEvent('shift_minibankran:client:opened', -1, key, atm.coords, atm.data)

    if Config.dispatch.alertOnOpen then
        alertPolice(source, atm.coords, true)
    end

    lib.logger(source, 'minibankran-apnet', ('minibank %s åpnet'):format(key), ('key:%s'):format(key))

    if Config.cooldown.perAtm > 0 then
        SetTimeout(Config.cooldown.perAtm * 1000, function()
            resetAtm(key)
        end)
    end
end

lib.callback.register('shift_minibankran:begin', function(source, key, rawCoords, side)
    if not validKey(key) then return { ok = false, reason = 'error.generic' } end

    local coords = validCoords(rawCoords)
    if not coords or not keyMatches(key, coords) then return { ok = false, reason = 'error.generic' } end
    if not nearby(source, coords, 3.0) then return { ok = false, reason = 'error.too-far' } end

    local now = os.time()

    if Config.cooldown.global > 0 and now < globalCooldownUntil then
        return { ok = false, reason = 'error.cooldown-global' }
    end

    if Config.police.required > 0 then
        -- GetDutyCountType('leo') i stedet for ett GetDutyCountJob-kall per
        -- jobb: då treffer alle LEO-jobber uansett hva de heter, samme
        -- konvensjon som ps-dispatch bruker i sine egne varsler.
        local count = exports.qbx_core:GetDutyCountType('leo')
        if count < Config.police.required then
            return { ok = false, reason = 'error.no-police' }
        end
    end

    if Config.requiredItem then
        local count = exports.ox_inventory:Search(source, 'count', Config.requiredItem)
        if not count or count < 1 then return { ok = false, reason = 'error.missing-item' } end
    end

    -- Posten lagres først når alle sjekkene er bestått (ellers kunne en klient fylle serverminnet
    -- med nøkler ved å kalle begin med nye koordinater igjen og igjen).
    local atm = atms[key]
    local isNew = atm == nil
    if isNew then atm = { coords = coords, done = 0 } end

    if atm.openedAt then return { ok = false, reason = 'error.already-open' } end

    if atm.lastRobbed and Config.cooldown.perAtm > 0
        and now - atm.lastRobbed < Config.cooldown.perAtm then
        return { ok = false, reason = 'error.cooldown-atm' }
    end

    -- Slipp en pryer som har mistet forbindelsen eller gått fra maskinen.
    if atm.pryingBy and atm.pryingBy ~= source then
        local other = GetPlayerPed(atm.pryingBy)
        if other ~= 0 and nearby(atm.pryingBy, coords, 3.0) then
            return { ok = false, reason = 'error.busy' }
        end
        atm.pryingBy = nil
    end

    local cid = cooldownId(source)
    if cid and Config.cooldown.perPlayer > 0 and playerCooldown[cid]
        and now - playerCooldown[cid] < Config.cooldown.perPlayer then
        return { ok = false, reason = 'error.cooldown-player' }
    end

    if isNew then atms[key] = atm end
    atm.pryingBy = source
    atm.lastStageAt = GetGameTimer()
    -- Hvilken side av propen raneren står på. Bestemmer hvilken vei panelet
    -- og sedlene kommer ut hos alle klienter.
    atm.side = side == -1 and -1 or 1

    -- Ett ran = én runde med vitner/varsel. Et ran som ble avbrutt og
    -- forlatt for lenge siden regnes som nytt.
    if not atm.robbery or now - atm.robbery.startedAt > 20 * 60 then
        atm.robbery = { startedAt = now, called = false }
        alertPolice(source, coords, false)
    end
    atm.robbery.robber = source

    if Config.requiredItem and Config.consumeRequiredItem then
        exports.ox_inventory:RemoveItem(source, Config.requiredItem, 1)
    end

    return { ok = true, stages = Config.minigame.stages, done = atm.done,
        witness = Config.dispatch.enable and not atm.robbery.called }
end)

-- Et vitne har ringt ferdig. Bare ett varsel per ran.
RegisterNetEvent('shift_minibankran:witnessCall', function(key)
    local source = source
    if not validKey(key) then return end
    if not Config.dispatch.enable then return end

    local atm = atms[key]
    local robbery = atm and atm.robbery
    if not robbery or robbery.called or robbery.robber ~= source then return end
    -- Vitner ringer bare mens ranet pågår (inkl. mens pengene spruter).
    if os.time() - robbery.startedAt > 15 * 60 then return end

    robbery.called = true
    TriggerClientEvent('shift_minibankran:client:dispatch', source, atm.coords, true, atm.openedAt ~= nil)
    lib.logger(source, 'minibankran-vitne', ('vitne ringte politiet om minibank %s'):format(key), ('key:%s'):format(key))
end)

lib.callback.register('shift_minibankran:stage', function(source, key, done)
    if not validKey(key) or type(done) ~= 'number' then return false end

    local atm = atms[key]
    if not atm or atm.openedAt then return false end
    if atm.pryingBy ~= source then return false end
    if not nearby(source, atm.coords, 3.0) then return false end

    -- Trinnene må komme i rekkefølge, ett om gangen.
    if done ~= atm.done + 1 then return false end

    -- Raskeste mulige trinn: antall trykk som trengs x minste tid mellom
    -- trykk (tapCooldownMs). Raskere enn det er umulig uten juks. 85 %
    -- av det gir slingring for nettverk. I 'hold'-modus: halve stageSeconds.
    local mg = Config.minigame
    local minMs
    if mg.mode == 'tap' then
        minMs = math.ceil(1.0 / mg.tapGain) * mg.tapCooldownMs * 0.85
    else
        minMs = mg.stageSeconds * 500
    end
    local now = GetGameTimer()
    if atm.lastStageAt and now - atm.lastStageAt < minMs then return false end

    atm.done = done
    atm.lastStageAt = now

    if done >= Config.minigame.stages then
        openAtm(source, key)
    end

    return true
end)

lib.callback.register('shift_minibankran:collect', function(source, key, index)
    if not validKey(key) or type(index) ~= 'number' then return { ok = false, reason = 'error.generic' } end

    local atm = atms[key]
    if not atm or not atm.openedAt or not atm.data then return { ok = false, reason = 'error.generic' } end

    local pile = atm.data.piles[index]
    if not pile or pile.taken then return { ok = false, reason = 'error.generic' } end

    -- Haugene ligger innenfor et par meter av minibanken.
    if not nearby(source, atm.coords, 5.0) then return { ok = false, reason = 'error.too-far' } end

    if not exports.ox_inventory:CanCarryItem(source, Config.loot.item, pile.amount) then
        return { ok = false, reason = 'error.full' }
    end

    -- Marker FØR vi deler ut, så to samtidige kall ikke kan ta samme haug.
    pile.taken = true

    if not exports.ox_inventory:AddItem(source, Config.loot.item, pile.amount) then
        pile.taken = false
        return { ok = false, reason = 'error.full' }
    end

    TriggerClientEvent('shift_minibankran:client:collected', -1, key, index)

    lib.logger(source, 'minibankran-loot',
        ('tok %d %s fra minibank %s'):format(pile.amount, Config.loot.item, key),
        ('key:%s'):format(key))

    return { ok = true, amount = pile.amount }
end)

RegisterNetEvent('shift_minibankran:abort', function(key)
    local source = source
    if not validKey(key) then return end

    local atm = atms[key]
    if not atm or atm.pryingBy ~= source then return end

    atm.pryingBy = nil

    -- Det påbegynte trinnet går tapt, de fullførte beholdes - slik klippet
    -- oppfører seg når man slipper minibanken og kommer tilbake.
    if Config.minigame.cancelStagePenalty >= 1.0 then
        atm.lastStageAt = nil
    end
end)

--- Raneren har tatt fram / lagt bort drillen. Videresendes til alle, så de
--- andre kan vise drillen i hånda hans og spille lyden (Trello #129).
--- @param source number
--- @param atm table
--- @param on boolean
local function broadcastDrill(source, atm, on)
    TriggerClientEvent('shift_minibankran:client:drill', -1, source, atm.coords, on)
end

RegisterNetEvent('shift_minibankran:drillState', function(key, on)
    local source = source
    if not validKey(key) then return end
    local atm = atms[key]
    if not atm then return end

    if on == true then
        -- Bare den som faktisk driller denne minibanken nå, og bare én gang.
        if atm.pryingBy ~= source or atm.openedAt or atm.drillBy == source then return end
        if not nearby(source, atm.coords, 3.0) then return end
        atm.drillBy = source
        broadcastDrill(source, atm, true)
    elseif atm.drillBy == source then
        atm.drillBy = nil
        broadcastDrill(source, atm, false)
    end
end)

RegisterNetEvent('shift_minibankran:requestSync', function()
    local source = source
    local payload = {}

    for key, atm in pairs(atms) do
        if atm.openedAt and atm.data then
            payload[key] = { coords = atm.coords, data = atm.data }
        end
    end

    if next(payload) then
        TriggerClientEvent('shift_minibankran:client:sync', source, payload)
    end
end)

AddEventHandler('playerDropped', function()
    local source = source
    for _, atm in pairs(atms) do
        if atm.pryingBy == source then atm.pryingBy = nil end
        if atm.drillBy == source then
            atm.drillBy = nil
            broadcastDrill(source, atm, false)
        end
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    GlobalState.shiftMinibankLocked = {}
end)
