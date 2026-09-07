local timer = {}

---@param name string -- The name of the timer
---@param action function -- The function to execute when the timer is up
---@vararg any -- Arguments to pass to the action function
local function WaitTimer(name, action, ...)
    if not Config.DefaultAlerts[name] then return end

    if not timer[name] then
        timer[name] = true
        action(...)
        Wait(Config.DefaultAlertsDelay * 1000)
        timer[name] = false
    end
end

---@param witnesses table | Array of peds that witnessed the event
---@param ped number | Ped ID to check
---@return boolean | Returns true if the ped is in the witnesses table
local function isPedAWitness(witnesses, ped)
    for k, v in pairs(witnesses) do
        if v == ped then
            return true
        end
    end
    return false
end

local function pointInPolygon(px, py, points)
    local inside = false
    local j = #points
    for i = 1, #points do
        local xi, yi = points[i].x, points[i].y
        local xj, yj = points[j].x, points[j].y
        if ((yi > py) ~= (yj > py)) and (px < (xj - xi) * (py - yi) / (yj - yi) + xi) then
            inside = not inside
        end
        j = i
    end
    return inside
end

local function distPointToSegment(px, py, ax, ay, bx, by)
    local dx, dy = bx - ax, by - ay
    local lenSq = dx * dx + dy * dy
    if lenSq == 0 then return math.sqrt((px - ax)^2 + (py - ay)^2) end
    local t = math.max(0, math.min(1, ((px - ax) * dx + (py - ay) * dy) / lenSq))
    return math.sqrt((px - (ax + t * dx))^2 + (py - (ay + t * dy))^2)
end

local function distToPolygon(px, py, points)
    local minDist = math.huge
    local n = #points
    for i = 1, n do
        local j = (i % n) + 1
        local d = distPointToSegment(px, py, points[i].x, points[i].y, points[j].x, points[j].y)
        if d < minDist then minDist = d end
    end
    return minDist
end

local function getZoneChance(zones, defaultChance)
    local coords = GetEntityCoords(cache.ped)
    local px, py = coords.x, coords.y
    for _, zone in ipairs(zones) do
        if pointInPolygon(px, py, zone.points) then
            return zone.chance
        end
    end
    local nearestChance = defaultChance
    local nearestDist = math.huge
    for _, zone in ipairs(zones) do
        local d = distToPolygon(px, py, zone.points)
        if d < nearestDist then
            nearestDist = d
            nearestChance = zone.chance
        end
    end
    return nearestChance
end

local function getShootingChance()
    return getZoneChance(Config.ShootingZones, Config.ShootingDefaultChance)
end

local function getFightChance()
    return getZoneChance(Config.FightZones, Config.FightDefaultChance)
end

---@param ped number | Ped ID to check
---@return boolean | Returns true if the ped is holding a whitelisted gun
local function BlacklistedWeapon(ped)
	for i = 1, #Config.WeaponWhitelist do
		local weaponHash = joaat(Config.WeaponWhitelist[i])
		if GetSelectedPedWeapon(ped) == weaponHash then
			return true -- Is a whitelisted weapon
		end
	end
	return false -- Is not a whitelisted weapon
end

AddEventHandler('CEventGunShot', function(witnesses, ped)
    if inNoDispatchZone then return end
    if BlacklistedWeapon(cache.ped) then return end
    if cache.ped ~= ped then return end

    WaitTimer('Shooting', function()
        if PlayerData.job.type == 'leo' then
            if not Config.Debug then
                return
            end
        end

        if inHuntingZone then
            exports['ps-dispatch']:Hunting()
            return
        end

        if witnesses and not isPedAWitness(witnesses, ped) then return end

        local chance = IsPedCurrentWeaponSilenced(cache.ped)
            and Config.ShootingSilencedChance
            or getShootingChance()

        if math.random() > chance then return end

        if cache.vehicle then
            exports['ps-dispatch']:VehicleShooting()
        else
            exports['ps-dispatch']:Shooting()
        end
    end)
end)

local FightTrigger = 0

AddEventHandler('CEventShockingSeenMeleeAction', function(witnesses, ped)
    if cache.ped ~= ped then return end
    WaitTimer('Melee', function()
        if witnesses and not isPedAWitness(witnesses, ped) then return end
        if not IsPedInMeleeCombat(ped) then return end

        local currentTime = GetGameTimer()
        if currentTime - FightTrigger < (Config.FightCooldown * 1000) then return end

        if math.random() > getFightChance() then return end

        exports['ps-dispatch']:Fight()
        FightTrigger = currentTime
    end)
end)

AddEventHandler('CEventPedJackingMyVehicle', function(_, ped)
    if cache.ped ~= ped then return end
    WaitTimer('Autotheft', function()
        local vehicle = GetVehiclePedIsUsing(ped, true)
        exports['ps-dispatch']:CarJacking(vehicle)
    end)
end)

AddEventHandler('CEventShockingCarAlarm', function(_, ped)
    if cache.ped ~= ped then return end
    WaitTimer('Autotheft', function()
        local vehicle = GetVehiclePedIsUsing(ped, true)
        exports['ps-dispatch']:VehicleTheft(vehicle)
    end)
end)

AddEventHandler('CEventExplosionHeard', function(witnesses, ped)
    if witnesses and not isPedAWitness(witnesses, ped) then return end
    WaitTimer('Explosion', function()
        exports['ps-dispatch']:Explosion()
    end)
end)

AddEventHandler('gameEventTriggered', function(name, args)
    if name ~= 'CEventNetworkEntityDamage' then return end
    local victim = args[1]
    local isDead = args[6] == 1
    if not victim or victim ~= cache.ped then return end
    if not isDead then return end
    WaitTimer('PlayerDowned', function()
        if PlayerData.job.type == 'leo' then
            exports['ps-dispatch']:OfficerDown()
        elseif PlayerData.job.type == 'ems' then
            exports['ps-dispatch']:EmsDown()
        else
            exports['ps-dispatch']:InjuriedPerson()
        end
    end)
end)

local SpeedingEvents = {
    'CEventShockingCarChase',
    'CEventShockingDrivingOnPavement',
    'CEventShockingBicycleOnPavement',
    'CEventShockingMadDriverBicycle',
    'CEventShockingMadDriverExtreme',
    'CEventShockingEngineRevved',
    'CEventShockingInDangerousVehicle'
}

local exemptVehicleClass = {
    [15] = true, -- Helicopters
    [16] = true, -- Planes
}

local SpeedTrigger = 0
for i = 1, #SpeedingEvents do
    local event = SpeedingEvents[i]
    AddEventHandler(event, function(_, ped)
        WaitTimer('Speeding', function()
            local currentTime = GetGameTimer()
            if currentTime - SpeedTrigger < 10000 then
                return
            end
            if cache.ped ~= ped then return end

            if PlayerData.job.type == 'leo' then
                if not Config.Debug then
                    return
                end
            end

            local vehicleClass = GetVehicleClass(cache.vehicle)
            if exemptVehicleClass[vehicleClass] then return end

            if GetEntitySpeed(cache.vehicle) * 3.6 < (80 + math.random(0, 20)) then return end

            if cache.ped ~= GetPedInVehicleSeat(cache.vehicle, -1) then return end

            exports['ps-dispatch']:SpeedingVehicle()
            SpeedTrigger = GetGameTimer()
        end)
    end)
end
