-- Breach: tilstanden til den bærbare laptopen (USB-er i portene, varme, logg)
-- ligger i laptopens metadata i shift_fruitos. Her regnes varme og VPN ut,
-- ladninger trekkes og politiet varsles.

local fruitos = exports.shift_fruitos

-- ---------------------------------------------------------------------------
-- Laptop og porter
-- ---------------------------------------------------------------------------
local function getLaptop(machineId)
    local machine = machineId and fruitos:GetMachine(machineId)
    if not machine or not machine.portable or not machine.meta then return nil end
    machine.meta.ports = machine.meta.ports or {}
    return machine
end

-- Metadata på USB-ene får standardverdier og en beskrivelse som vises i
-- inventaret og i port-menyen.
local function normalizeUsb(usb)
    local md = usb.metadata or {}
    usb.metadata = md
    if usb.name == Config.Breach.item then
        md.charges = math.max(0, math.min(Config.Breach.maxCharges, math.floor(tonumber(md.charges) or Config.Breach.maxCharges)))
        md.description = md.charges > 0 and ('%d / %d ladninger'):format(md.charges, Config.Breach.maxCharges) or 'Tom – ingen ladninger igjen'
    elseif usb.name == Config.Vpn.item then
        md.life = math.max(0, math.min(100, math.floor(tonumber(md.life) or 100)))
        md.description = md.life > 0 and ('Levetid %d %%'):format(md.life) or 'Utbrent'
    end
    return usb
end

-- Første port med denne USB-typen: nøkkel ('1', '2' …) og USB-en.
local function findPort(meta, itemName)
    for i = 1, Config.Ports do
        local key = tostring(i)
        local usb = meta.ports[key]
        if usb and usb.name == itemName then return key, normalizeUsb(usb) end
    end
end

local function vpnActive(meta)
    local _, usb = findPort(meta, Config.Vpn.item)
    return usb ~= nil and usb.metadata.life > 0, usb
end

-- ---------------------------------------------------------------------------
-- Varme
-- ---------------------------------------------------------------------------
local function currentHeat(meta)
    local heat = tonumber(meta.heat) or 0
    local at = tonumber(meta.heatAt) or os.time()
    local hours = math.max(0, os.time() - at) / 3600
    return math.max(0, heat - hours * Config.Heat.decayPerHour)
end

local function addLog(meta, text, kind)
    meta.log = type(meta.log) == 'table' and meta.log or {}
    table.insert(meta.log, 1, { t = os.time(), text = text, kind = kind or 'info' })
    while #meta.log > Config.LogLength do table.remove(meta.log) end
end

local function sendDispatch(machine)
    if GetResourceState('ps-dispatch') ~= 'started' then return end
    local d = Config.Dispatch
    TriggerEvent('ps-dispatch:server:notify', {
        message = d.message,
        codeName = d.codeName,
        code = d.code,
        icon = 'fas fa-laptop-code',
        priority = 2,
        coords = machine.coords,
        information = d.description,
        alertTime = nil,
        alert = {
            radius = d.radius,
            recipientList = d.jobs,
            sprite = d.sprite,
            color = d.color,
            scale = d.scale,
            length = d.length,
            sound = 'Lose_1st',
            sound2 = 'GTAO_FM_Events_Soundset',
            offset = true,
            flash = false
        },
        jobs = d.jobs
    })
end

-- Legger varme på laptopen. VPN i en port demper den (og slites).
-- Returnerer ny varme, eller nil hvis maskinen ikke er en bærbar laptop.
local function addHeat(machineId, amount, text)
    local machine = getLaptop(machineId)
    if not machine then return nil end
    local meta = machine.meta
    local gain = math.max(0, tonumber(amount) or Config.Heat.defaultGain)
    local vpnOn, vpn = vpnActive(meta)
    local sync = false
    if vpnOn and gain > 0 then
        gain = gain * Config.Vpn.heatFactor
        vpn.metadata.life = math.max(0, vpn.metadata.life - Config.Vpn.wearPerHack)
        normalizeUsb(vpn)
        sync = true   -- beskrivelsen på USB-en i port-menyen endres
        if vpn.metadata.life == 0 then addLog(meta, 'VPN-nøkkelen er utbrent', 'bad') end
    end
    local heat = math.min(Config.Heat.max, currentHeat(meta) + gain)
    meta.heat, meta.heatAt = heat, os.time()
    if text then addLog(meta, ('%s (+%d varme%s)'):format(text, math.floor(gain + 0.5), vpnOn and ', VPN' or ''), 'heat') end

    if heat >= Config.Heat.alertAt and os.time() - (tonumber(meta.alertAt) or 0) >= Config.Heat.alertCooldown then
        meta.alertAt = os.time()
        addLog(meta, 'Trafikken er sporet – politiet er varslet', 'bad')
        sendDispatch(machine)
    end
    fruitos:SetMachineMeta(machine.id, meta, sync)
    return heat
end

-- Trekker én ladning fra Breach-USB-en i laptopen. Returnerer ok, ladninger igjen.
local function useCharge(machineId)
    local machine = getLaptop(machineId)
    if not machine then return false, 0 end
    local _, usb = findPort(machine.meta, Config.Breach.item)
    if not usb or usb.metadata.charges <= 0 then return false, 0 end
    usb.metadata.charges = usb.metadata.charges - 1
    normalizeUsb(usb)
    fruitos:SetMachineMeta(machine.id, machine.meta, true)
    return true, usb.metadata.charges
end

exports('AddHeat', addHeat)
exports('UseCharge', useCharge)
exports('GetHeat', function(machineId)
    local machine = getLaptop(machineId)
    return machine and currentHeat(machine.meta) or nil
end)

-- ---------------------------------------------------------------------------
-- Mål (nettverk andre ressurser registrerer: butikker, minibanker, dører …).
-- def = { label, coords = vec3, range = meter, security = 1–5, heat = varme,
--         event = servereventet som utløses ved suksess (src, id, machineId) }
-- Minispillene kommer i neste runde; da kobles start/fullføring på her.
-- ---------------------------------------------------------------------------
local targets = {}

exports('RegisterTarget', function(id, def)
    if type(id) ~= 'string' or type(def) ~= 'table' or not def.coords then return false end
    targets[id] = {
        id = id,
        label = def.label or id,
        coords = vec3(def.coords.x, def.coords.y, def.coords.z),
        range = tonumber(def.range) or 40.0,
        security = math.max(1, math.min(5, math.floor(tonumber(def.security) or 2))),
        heat = tonumber(def.heat),
        event = def.event,
        resource = GetInvokingResource()
    }
    return true
end)

exports('RemoveTarget', function(id) targets[id] = nil end)

AddEventHandler('onResourceStop', function(res)
    for id, t in pairs(targets) do
        if t.resource == res then targets[id] = nil end
    end
end)

local function targetIp(id)
    local h = joaat(id) & 0xFFFFFF
    return ('10.%d.%d.%d'):format((h >> 16) & 0xFF, (h >> 8) & 0xFF, math.max(2, h & 0xFF))
end

local function targetsNear(coords)
    local list = {}
    for id, t in pairs(targets) do
        local dist = #(t.coords - coords)
        if dist <= t.range then
            list[#list + 1] = {
                id = id, label = t.label, ip = targetIp(id), security = t.security,
                signal = math.max(1, 4 - math.floor(dist / t.range * 4)), distance = math.floor(dist)
            }
        end
    end
    table.sort(list, function(a, b) return a.distance < b.distance end)
    return list
end

-- ---------------------------------------------------------------------------
-- Appen: tilstanden til laptopen spilleren sitter ved
-- ---------------------------------------------------------------------------
local function appState(machine)
    local meta = machine.meta
    local ports = {}
    for i = 1, Config.Ports do
        local usb = meta.ports[tostring(i)]
        if usb then
            normalizeUsb(usb)
            local md = usb.metadata
            local entry = { port = i, name = usb.name, label = md.label }
            if usb.name == Config.Breach.item then
                entry.kind, entry.charges, entry.max = 'breach', md.charges, Config.Breach.maxCharges
                entry.label = entry.label or 'Breach-USB'
            elseif usb.name == Config.Vpn.item then
                entry.kind, entry.life = 'vpn', md.life
                entry.label = entry.label or 'VPN-nøkkel'
            else
                entry.kind = 'other'
            end
            ports[#ports + 1] = entry
        else
            ports[#ports + 1] = { port = i, empty = true }
        end
    end
    local vpnOn = vpnActive(meta)
    return {
        machine = { label = meta.label, serial = meta.serial, locked = meta.pw ~= nil },
        ports = ports,
        heat = {
            value = math.floor(currentHeat(meta) + 0.5),
            max = Config.Heat.max,
            alertAt = Config.Heat.alertAt,
            decayPerHour = Config.Heat.decayPerHour,
            vpn = vpnOn,
            vpnCut = math.floor((1 - Config.Vpn.heatFactor) * 100 + 0.5)
        },
        targets = targetsNear(machine.coords),
        log = meta.log or {},
        now = os.time()
    }
end

lib.callback.register('shift_hacking:getState', function(src)
    local ok, machineId = fruitos:PlayerHasApp(src, Config.AppId)
    if not ok then return nil end
    local machine = getLaptop(machineId)
    if not machine then return nil end
    return appState(machine)
end)

-- ---------------------------------------------------------------------------
-- Admin: test varme/VPN/varsel uten minispill (står ved en laptop)
--   /breach varme <0–100>   setter varmen
--   /breach test            som en vellykket hack: én ladning + varme
-- ---------------------------------------------------------------------------
lib.addCommand('breach', {
    help = 'Breach-test ved nærmeste laptop (varme <n> | test)',
    params = {
        { name = 'action', type = 'string', help = 'varme | test' },
        { name = 'value', type = 'number', help = 'Varme 0–100', optional = true }
    },
    restricted = 'group.admin'
}, function(src, args)
    local ped = GetPlayerPed(src)
    local machineId = fruitos:FindPortable(GetEntityCoords(ped), 3.0)
    if not machineId then
        TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Ingen laptop innen 3 m.' })
        return
    end
    local machine = getLaptop(machineId)
    if not machine then
        TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Det er ikke en bærbar laptop.' })
        return
    end
    if args.action == 'varme' then
        local value = math.max(0, math.min(Config.Heat.max, args.value or 0))
        machine.meta.heat, machine.meta.heatAt = value, os.time()
        machine.meta.alertAt = nil
        addLog(machine.meta, ('Varme satt til %d av admin'):format(value), 'info')
        fruitos:SetMachineMeta(machineId, machine.meta, false)
        TriggerClientEvent('ox_lib:notify', src, { type = 'success', description = ('Varmen er %d.'):format(value) })
    elseif args.action == 'test' then
        local ok, left = useCharge(machineId)
        if not ok then
            TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Ingen Breach-USB med ladninger i laptopen.' })
            return
        end
        local heat = addHeat(machineId, Config.Heat.defaultGain, 'Test-hack (admin)')
        TriggerClientEvent('ox_lib:notify', src, { type = 'success',
            description = ('Test-hack: %d ladninger igjen, varme %d.'):format(left, math.floor(heat or 0)) })
    else
        TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Bruk: /breach varme <n> eller /breach test' })
    end
end)
