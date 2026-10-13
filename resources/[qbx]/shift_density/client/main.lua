SetRelationshipBetweenGroups(1, `AMBIENT_GANG_HILLBILLY`, `PLAYER`)
SetRelationshipBetweenGroups(1, `AMBIENT_GANG_BALLAS`, `PLAYER`)
SetRelationshipBetweenGroups(1, `AMBIENT_GANG_MEXICAN`, `PLAYER`)
SetRelationshipBetweenGroups(1, `AMBIENT_GANG_FAMILY`, `PLAYER`)
SetRelationshipBetweenGroups(1, `AMBIENT_GANG_MARABUNTE`, `PLAYER`)
SetRelationshipBetweenGroups(1, `AMBIENT_GANG_SALVA`, `PLAYER`)
SetRelationshipBetweenGroups(1, `AMBIENT_GANG_LOST`, `PLAYER`)
SetRelationshipBetweenGroups(1, `GANG_1`, `PLAYER`)
SetRelationshipBetweenGroups(1, `GANG_2`, `PLAYER`)
SetRelationshipBetweenGroups(1, `GANG_9`, `PLAYER`)
SetRelationshipBetweenGroups(1, `GANG_10`, `PLAYER`)
SetRelationshipBetweenGroups(1, `FIREMAN`, `PLAYER`)
SetRelationshipBetweenGroups(1, `MEDIC`, `PLAYER`)
SetRelationshipBetweenGroups(1, `COP`, `PLAYER`)
SetRelationshipBetweenGroups(1, `PRISONER`, `PLAYER`)

local density = lib.load('config.client')

local function setDensity(type, value)
    if type == 'parked' then
        density.parked = value
    elseif type == 'vehicle' then
        density.vehicle = value
    elseif type == 'randomvehicles' then
        density.randomvehicles = value
    elseif type == 'peds' then
        density.peds = value
    elseif type == 'scenario' then
        density.scenario = value
    end
end

exports('SetDensity', setDensity)

-- "ThisFrame"-nativene må kalles hver frame, så tråden må gå per frame.
-- Ytelse: nativene caches som lokale, og en multiplikator på 1.0 (spillets
-- standard) hoppes over i stedet for å settes til det den allerede er.
CreateThread(function()
    local setParked = SetParkedVehicleDensityMultiplierThisFrame
    local setVehicle = SetVehicleDensityMultiplierThisFrame
    local setRandom = SetRandomVehicleDensityMultiplierThisFrame
    local setPeds = SetPedDensityMultiplierThisFrame
    local setScenario = SetScenarioPedDensityMultiplierThisFrame
    local wait = Wait
    while true do
        local d = density
        if d.parked ~= 1.0 then setParked(d.parked) end
        if d.vehicle ~= 1.0 then setVehicle(d.vehicle) end
        if d.randomvehicles ~= 1.0 then setRandom(d.randomvehicles) end
        if d.peds ~= 1.0 then setPeds(d.peds) end
        if d.scenario ~= 1.0 then setScenario(d.scenario, d.scenario) end -- Walking NPC Density
        wait(0)
    end
end)