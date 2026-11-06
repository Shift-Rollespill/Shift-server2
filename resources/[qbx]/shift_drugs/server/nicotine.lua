-- Nikotin-avhengighet: se config/config_nicotine.lua for tallene.
-- Nivå holdes i minnet mens spilleren er innlogget ([source] = data) og
-- skrives gjennom til DB. Lastes ved QBCore:Server:PlayerLoaded (ikke bare
-- ved første bruk) slik at en spiller som logger inn etter lang tid borte
-- fra nikotin faktisk kan bli sjekket for abstinens med en gang.
local cfg = Config.Nicotine
local nic = {} -- [source] = { citizenid, level, lastUseAt, lastDecayAt }
local sessions = {} -- [source] = { itemName, dragsLeft, lastDragAt } (aktiv røyk-økt)
local activeSnus = {} -- [source] = { untilTime, nextTickAt }

local function loadRow(citizenid)
    local row = MySQL.single.await('SELECT level, dependency, is_addicted, last_use, last_decay FROM shift_drugs_nicotine WHERE citizenid = ?', { citizenid })
    if row then return row end

    local now = os.time()
    MySQL.insert.await('INSERT INTO shift_drugs_nicotine (citizenid, level, dependency, is_addicted, last_use, last_decay) VALUES (?, 0, 0, 0, 0, ?)', { citizenid, now })
    return { level = 0, dependency = 0, is_addicted = 0, last_use = 0, last_decay = now }
end

-- Skriver til DB synkront (med .await, ikke fire-and-forget) og logger til
-- konsollen hvis noe faktisk gikk galt, slik at et mislykket lagringsforsøk
-- aldri bare forsvinner stille - avhengighetsnivået skal 100% kunne stoles på.
local function persist(source)
    local d = nic[source]
    if not d then return end

    local affectedRows = MySQL.update.await(
        'UPDATE shift_drugs_nicotine SET level = ?, dependency = ?, is_addicted = ?, last_use = ?, last_decay = ? WHERE citizenid = ?', {
            d.level, d.dependency, d.addicted and 1 or 0, d.lastUseAt, d.lastDecayAt, d.citizenid,
        })

    if not affectedRows or affectedRows == 0 then
        print(('[shift_drugs] ADVARSEL: klarte ikke å lagre nikotindata for citizenid %s (source %s)'):format(d.citizenid, source))
    end
end

-- "Addicted" er en sticky/hysterese-tilstand styrt UTELUKKENDE av
-- "dependency" (dybde-avhengighet), aldri av det korttidssvingende "level"
-- - man BLIR avhengig ved å krysse dependencyAddictionThreshold (se
-- giveDose), men slutter først å være avhengig når dependency har forfalt
-- helt ned til dependencyCuredThreshold, en mye lavere linje. Uten dette
-- ville f.eks. én tyggis som dyttet dependency litt ned gjort en "frisk"
-- momentant, selv om man fortsatt er dypt inne i avhengighet.
local function checkRecovery(d)
    if d.addicted and d.dependency <= cfg.dependencyCuredThreshold then
        d.addicted = false
    end
end

-- Regner ut forfall siden sist raden ble rørt, i stedet for en tikkende
-- løkke. "dependency" (dybde-avhengighet) forfaller mye saktere enn selve
-- nivået, og jo høyere den er, jo saktere forfaller nivået selv - lang/tung
-- bruk gjør hele "bli frisk"-kurven lengre, ikke bare et fast antall timer.
local function applyDecay(d, now)
    local hours = (now - d.lastDecayAt) / 3600
    if hours > 0 then
        local effectiveDecay = cfg.decayPerHour / (1 + (d.dependency / 100) * cfg.dependencySlowdown)
        d.level = math.max(0, d.level - hours * effectiveDecay)
        d.dependency = math.max(0, d.dependency - hours * cfg.dependencyDecayPerHour)
        d.lastDecayAt = now
        checkRecovery(d)
    end
end

local function applyStress(source, delta)
    local state = Player(source).state
    state:set('stress', lib.math.clamp((state.stress or 0) + delta, 0, 100), true)
end

-- Legger til nikotin-dose på et lastet nivå og oppdaterer siste-brukt-tid.
-- Returnerer tre flagg til kalleren: becameAddicted (krysset
-- dependencyAddictionThreshold oppover akkurat nå), becameOverdosed (krysset
-- overdoseThreshold oppover - typisk fra å spamme bruk fortere enn forfallet
-- klarer å holde tritt med), og isFirstUse (spilleren har aldri brukt
-- nikotin før i det hele tatt).
local function giveDose(d, amount)
    local now = os.time()
    local isFirstUse = d.lastUseAt == 0
    local wasAddicted = d.addicted
    -- Kun FØRSTE dose i en ny "økt" (minst sessionGapMinutes siden forrige
    -- dose) bygger reell dependency - å ta flere rett etter hverandre (flere
    -- trekk på én sigarett, flere sigaretter på rappen) gir ikke ekstra.
    local isNewSession = isFirstUse or (now - d.lastUseAt) >= cfg.sessionGapMinutes * 60

    applyDecay(d, now)
    local wasBelowOverdose = d.level < cfg.overdoseThreshold

    d.level = math.min(100, d.level + amount)
    if isNewSession then
        d.dependency = math.min(100, d.dependency + cfg.dependencyGainPerSession)
    end
    d.lastUseAt = now

    if d.dependency >= cfg.dependencyAddictionThreshold then
        d.addicted = true
    end

    -- Varselet skal kun fyres på en ekte overgang fra ren til avhengig - ikke
    -- hver gang nivået krysser addictionThreshold på nytt mens man allerede
    -- sitter fast i den sticky avhengig-tilstanden (f.eks. etter et tilbakefall).
    local becameAddicted = (not wasAddicted) and d.addicted
    local becameOverdosed = wasBelowOverdose and d.level >= cfg.overdoseThreshold

    if becameOverdosed then
        d.level = math.max(0, d.level - cfg.overdoseLevelCut)
        checkRecovery(d)
    end

    return becameAddicted, becameOverdosed, isFirstUse
end

local function notifyBecomingAddicted(source)
    TriggerClientEvent('ox_lib:notify', source, {
        title = 'Nikotin',
        description = 'Du merker at du begynner å bli avhengig av nikotin.',
        type = 'warning',
    })
end

-- Selve svimmel-/skjermeffekten (SetTimecycleModifier/SetPedIsDrunk/
-- SetPedMotionBlur) skal KUN påvirke den syke spilleren selv - sendes bare
-- til source. Spyingen (animasjon + partikkeleffekt) skal derimot være
-- synlig for alle andre også, så den kringkastes separat til -1 (samme
-- mønster som røyk-effektene), identifisert via spillerens ped-nettverks-id.
-- Ingen spying i kjøretøy - animasjonen/propen ville sett helt feil ut sittende
-- i et sete. Den syke skjermeffekten spilles fortsatt uansett (se over), man
-- unngår bare selve spye-handlingen mens man kjører.
local function broadcastVomit(source)
    local ped = GetPlayerPed(source)
    if IsPedInAnyVehicle(ped, false) then return end

    local pedNetId = NetworkGetNetworkIdFromEntity(ped)
    TriggerClientEvent('shift_drugs:client:nicotineVomit', -1, pedNetId)
end

local function triggerFirstUseEffect(source)
    TriggerClientEvent('shift_drugs:client:nicotineSickEffect', source, cfg.firstUseEffectSeconds, cfg.firstUseEffectStrength)
    broadcastVomit(source)
    TriggerClientEvent('ox_lib:notify', source, {
        title = 'Nikotin',
        description = 'Du kjenner deg plutselig kvalm...',
        type = 'error',
    })
end

local function triggerOverdose(source)
    applyStress(source, math.random(cfg.overdoseStress.min, cfg.overdoseStress.max))
    TriggerClientEvent('shift_drugs:client:nicotineSickEffect', source, cfg.overdoseEffectSeconds, cfg.overdoseEffectStrength)
    broadcastVomit(source)
    TriggerClientEvent('ox_lib:notify', source, {
        title = 'Nikotin',
        description = 'Du har fått i deg alt for mye nikotin på for kort tid.',
        type = 'error',
    })
end

-- Håndterer alle tre varsel-/effekt-utfallene av en giveDose()-kalling på ett sted.
local function handleDoseResult(source, becameAddicted, becameOverdosed, isFirstUse)
    if isFirstUse then triggerFirstUseEffect(source) end
    if becameOverdosed then triggerOverdose(source) end
    if becameAddicted then notifyBecomingAddicted(source) end
end

local function hydrate(source, citizenid)
    local row = loadRow(citizenid)
    nic[source] = {
        citizenid = citizenid,
        level = row.level,
        dependency = row.dependency,
        addicted = row.is_addicted == 1,
        lastUseAt = row.last_use,
        lastDecayAt = row.last_decay,
        lastGumAt = 0, -- kun i minnet, bare en anti-spam-cooldown for tyggis
    }
    return nic[source]
end

AddEventHandler('QBCore:Server:PlayerLoaded', function(player)
    hydrate(player.PlayerData.source, player.PlayerData.citizenid)
end)

-- I tilfelle ressursen restartes mens spillere er innlogget: PlayerLoaded
-- fyrer bare ved karakterlasting, så uten dette ville data for allerede
-- innloggede spillere mangle helt til de relogget.
local function ensureLoaded(source)
    if nic[source] then return nic[source] end
    local player = exports.qbx_core:GetPlayer(source)
    if not player then return nil end
    return hydrate(source, player.PlayerData.citizenid)
end

CreateThread(function()
    for _, playerId in ipairs(GetPlayers()) do
        ensureLoaded(tonumber(playerId))
    end
end)

AddEventHandler('playerDropped', function()
    local source = source --[[@as number]]
    if nic[source] then
        persist(source)
        nic[source] = nil
    end
    sessions[source] = nil
    activeSnus[source] = nil
end)

local function triggerShock(source, d)
    local levelFactor = d.level / 100
    local stressAmount = math.floor(math.random(cfg.shockStress.min, cfg.shockStress.max) * (0.5 + levelFactor))

    applyStress(source, stressAmount)
    TriggerClientEvent('shift_drugs:client:nicotineShock', source)
    TriggerClientEvent('ox_lib:notify', source, {
        title = 'Nikotin',
        description = cfg.cravingMessages[math.random(#cfg.cravingMessages)],
        type = 'warning',
    })

    d.level = math.max(0, d.level - math.random(cfg.shockLevelPenalty.min, cfg.shockLevelPenalty.max))
    checkRecovery(d)
end

-- Periodisk abstinens-sjekk for alle innloggede spillere som har et nikotinnivå.
CreateThread(function()
    while true do
        Wait(cfg.checkIntervalMinutes * 60000)
        local now = os.time()

        for source, d in pairs(nic) do
            local beforeLevel, beforeDependency, beforeAddicted = d.level, d.dependency, d.addicted

            applyDecay(d, now)

            if d.level >= cfg.curedThreshold and d.lastUseAt > 0 then
                local hoursSinceUse = (now - d.lastUseAt) / 3600
                if hoursSinceUse >= cfg.withdrawalOnsetHours then
                    local chance = cfg.shockBaseChance
                        + math.min(0.3, math.max(0, d.level - cfg.addictionThreshold) * cfg.shockChancePerLevelAbove)
                        + math.min(0.3, (hoursSinceUse - cfg.withdrawalOnsetHours) * cfg.shockChancePerHourOverdue)

                    if math.random() < chance then
                        triggerShock(source, d)
                    end
                end
            end

            -- Most connected players have never touched nicotine (level/dependency
            -- always 0) -- skip the DB write for the common case where this pass
            -- changed nothing, instead of one unconditional UPDATE per player every
            -- checkIntervalMinutes.
            if d.level ~= beforeLevel or d.dependency ~= beforeDependency or d.addicted ~= beforeAddicted then
                persist(source)
            end
        end
    end
end)

--- Sigarettpakke ---

lib.callback.register('shift_drugs:server:openCigarettePack', function(source, slot)
    local pack = cfg.cigarettePack
    if not exports.ox_inventory:RemoveItem(source, pack.item, 1, nil, slot) then return false end
    exports.ox_inventory:AddItem(source, pack.givesItem, pack.givesCount)
    return true
end)

--- Røyk: sigarett/sigar ---

lib.callback.register('shift_drugs:server:startSmoking', function(source, itemName, slot)
    local item = cfg.smoking[itemName]
    if not item then return false end

    if item.requiredItem and (exports.ox_inventory:Search(source, 'count', item.requiredItem) or 0) < 1 then
        return false
    end

    if not exports.ox_inventory:RemoveItem(source, itemName, 1, nil, slot) then return false end

    sessions[source] = { itemName = itemName, dragsLeft = item.dragCount, lastDragAt = 0 }
    return true
end)

lib.callback.register('shift_drugs:server:smokeDrag', function(source)
    local session = sessions[source]
    if not session then return false end

    local item = cfg.smoking[session.itemName]
    local now = GetGameTimer()
    if now - session.lastDragAt < item.dragCooldownMs then return false end
    if session.dragsLeft <= 0 then return false end

    session.dragsLeft -= 1
    session.lastDragAt = now

    local ped = GetPlayerPed(source)
    applyStress(source, -(item.totalStress / item.dragCount))
    SetPedArmour(ped, math.floor(math.min(100, GetPedArmour(ped) + item.totalArmour / item.dragCount)))
    -- SetEntityHealth er en klient-only native (finnes ikke server-side, i
    -- motsetning til GetEntityHealth/SetPedArmour) - må derfor utføres av
    -- klienten selv på sin egen ped.
    TriggerClientEvent('shift_drugs:client:applySmokeDamage', source, item.totalDamageHealth / item.dragCount)

    local d = ensureLoaded(source)
    if d then
        handleDoseResult(source, giveDose(d, item.totalDose / item.dragCount))
        persist(source)
    end

    local dragsLeft = session.dragsLeft
    if dragsLeft <= 0 then
        sessions[source] = nil
    end

    return true, dragsLeft
end)

RegisterNetEvent('shift_drugs:server:endSmoking', function()
    local source = source --[[@as number]]
    sessions[source] = nil
end)

--- Snus ---

lib.callback.register('shift_drugs:server:useSnus', function(source, slot)
    local slotData = exports.ox_inventory:GetSlot(source, slot)
    if not slotData or slotData.name ~= 'snus' then return false end

    local uses = (slotData.metadata and slotData.metadata.uses) or cfg.snus.usesPerTin
    if uses <= 0 then return false end

    uses -= 1
    if uses <= 0 then
        exports.ox_inventory:RemoveItem(source, 'snus', 1, nil, slot)
    else
        exports.ox_inventory:SetMetadata(source, slot, { uses = uses, label = ('Snus (%dx)'):format(uses) })
    end

    local d = ensureLoaded(source)
    if d then
        handleDoseResult(source, giveDose(d, cfg.snus.totalDose))
        persist(source)
    end

    local now = os.time()
    activeSnus[source] = { untilTime = now + cfg.snus.durationSeconds, nextTickAt = now + cfg.snus.tickSeconds }

    return true
end)

CreateThread(function()
    local ticksPerEffect = math.floor(cfg.snus.durationSeconds / cfg.snus.tickSeconds)
    local reliefPerTick = cfg.snus.totalStressRelief / ticksPerEffect

    while true do
        Wait(cfg.snus.tickSeconds * 1000)
        local now = os.time()

        for source, s in pairs(activeSnus) do
            if now >= s.untilTime then
                activeSnus[source] = nil
            elseif now >= s.nextTickAt then
                applyStress(source, -reliefPerTick)
                s.nextTickAt = now + cfg.snus.tickSeconds
            end
        end
    end
end)

--- Tyggis (mottiltak mot avhengighet) ---

lib.callback.register('shift_drugs:server:useGum', function(source, slot)
    local d = ensureLoaded(source)
    if not d then return false end

    local now = os.time()
    local cooldownSeconds = cfg.gum.cooldownMinutes * 60
    if now - d.lastGumAt < cooldownSeconds then return false, 'cooldown' end

    if not exports.ox_inventory:RemoveItem(source, cfg.gum.item, 1, nil, slot) then return false end

    applyDecay(d, now)
    d.level = math.max(0, d.level - cfg.gum.levelReduction)
    d.dependency = math.max(0, d.dependency - cfg.gum.dependencyReduction)
    checkRecovery(d)
    d.lastGumAt = now
    persist(source)

    return true
end)

--- Røyk-partikkeleffekter: relayes til ALLE klienter (samme mønster som
-- referansescriptet) siden ptfx-natives kun er synlige lokalt for den som
-- kaller dem - uten dette ser bare den som røyker sin egen røyk.

-- Alle tre relayes til alle klienter, så de begrenses: maks ett kall per kilde hvert 250. ms
-- (ellers kan en juksa klient oversvømme alle spillere med partikkeleffekter), og bare riktige typer.
local lastRelay = {}
local function throttled(src, kind)
    local key = src .. ':' .. kind
    local now = GetGameTimer()
    if lastRelay[key] and now - lastRelay[key] < 250 then return true end
    lastRelay[key] = now
    return false
end
AddEventHandler('playerDropped', function()
    local prefix = source .. ':'
    for key in pairs(lastRelay) do if key:sub(1, #prefix) == prefix then lastRelay[key] = nil end end
end)

RegisterServerEvent('shift_drugs:server:smokeFxStart')
AddEventHandler('shift_drugs:server:smokeFxStart', function(propNetId, fx)
    local src = source
    if type(propNetId) ~= 'number' or (fx ~= nil and type(fx) ~= 'table' and type(fx) ~= 'string') or throttled(src, 'start') then return end
    TriggerClientEvent('shift_drugs:client:smokeFxStart', -1, propNetId, fx)
end)

RegisterServerEvent('shift_drugs:server:smokeFxStop')
AddEventHandler('shift_drugs:server:smokeFxStop', function(propNetId)
    local src = source
    if type(propNetId) ~= 'number' or throttled(src, 'stop') then return end
    TriggerClientEvent('shift_drugs:client:smokeFxStop', -1, propNetId)
end)

RegisterServerEvent('shift_drugs:server:smokeExhale')
AddEventHandler('shift_drugs:server:smokeExhale', function(pedNetId, fx)
    local src = source
    if type(pedNetId) ~= 'number' or (fx ~= nil and type(fx) ~= 'table' and type(fx) ~= 'string') or throttled(src, 'exhale') then return end
    TriggerClientEvent('shift_drugs:client:smokeExhale', -1, pedNetId, fx)
end)

-- Brukt av den fjernbare test-kommandoen i server/nicotine_debug.lua - ikke
-- fjern denne selv om debug-filen slettes, den er harmløs å beholde og kan
-- være nyttig for andre ting (admin-kommandoer o.l.) senere.
exports('isAddicted', function(source)
    local d = nic[source]
    return d ~= nil and d.addicted == true
end)
