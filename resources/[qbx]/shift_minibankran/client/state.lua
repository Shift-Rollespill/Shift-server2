--- Delt klient-tilstand og småhjelpere.

Shared = {
    --- Minibanker som står åpne: [key] = { seed, piles, panel, inner, notes }
    open = {},
    --- Nøkkelen til minibanken som pryes nå, hvis noen.
    prying = nil,
}

local atmModels = {}
for i = 1, #Config.atmModels do
    atmModels[Config.atmModels[i]] = true
end

--- Er modellen en minibank vi kan rane?
--- @param model number
--- @return boolean
function IsAtmModel(model)
    return atmModels[model] == true
end

--- Finner minibank-entiteten som hører til en nøkkel igjen. Props streames
--- inn og ut, så handles kan ikke mellomlagres over tid.
--- @param key string
--- @param coords vector3
--- @return number? entity
function FindAtm(key, coords)
    for i = 1, #Config.atmModels do
        local obj = GetClosestObjectOfType(coords.x, coords.y, coords.z, 1.4, Config.atmModels[i], false, false, false)
        if obj ~= 0 and AtmKey(GetEntityCoords(obj)) == key then
            return obj
        end
    end
end

--- Hvilken side av propen spilleren står på (= minibankens front).
--- @param atm number
--- @return number side 1 eller -1
function AtmSide(atm)
    local toPed = GetEntityCoords(cache.ped) - GetEntityCoords(atm)
    local fwd = GetEntityForwardVector(atm)
    return (toPed.x * fwd.x + toPed.y * fwd.y) >= 0 and 1 or -1
end

--- Punkt foran minibankens FRONT (ikke propens origo - på veggmonterte
--- minibanker ligger origo inne i veggen, og da havnet ringen under
--- føttene til spilleren).
--- @param atm number
--- @param out number meter ut fra fronten
--- @param right number meter til siden
--- @return vector3 punkt på bakken
local function frontPoint(atm, out, right)
    local side = AtmSide(atm)
    local min, max = GetModelDimensions(GetEntityModel(atm))
    local faceY = side > 0 and max.y or min.y
    -- Samme midtpunkt som hullet i fronten (Config.atmFace), så spiller,
    -- ring og hull alltid er sentrert på samme sted.
    local f = Config.atmFace[GetEntityModel(atm)] or Config.atmFace.default
    local cx = (min.x + max.x) / 2 + (f.x or 0.0)
    -- Spilleren ser mot fronten, så hans høyre er lokal -x (snudd på baksiden).
    local p = GetOffsetFromEntityInWorldCoords(atm, cx - right * side, faceY + out * side, 0.0)
    local base = GetEntityCoords(atm)
    local found, gz = GetGroundZFor_3dCoord(p.x, p.y, base.z + max.z + 0.5, false)
    return vec3(p.x, p.y, found and gz or (base.z + min.z))
end

--- Punktet der ring-widgeten tegnes: på bakken et stykke foran og litt til
--- siden for spilleren, slik som i klippet - aldri under føttene.
--- @param atm number
--- @return vector3
function WidgetCoords(atm)
    local w = Config.widget
    local p = frontPoint(atm, w.forward, w.right)
    return vec3(p.x, p.y, p.z + w.zOffset)
end

--- Der spilleren skal stå mens han pryer: helt inntil fronten.
--- @param atm number
--- @return vector3 coords, number heading
function PryStand(atm)
    local p = frontPoint(atm, Config.anim.standDistance, Config.anim.standSide or 0.0)
    local side = AtmSide(atm)
    local heading = GetEntityHeading(atm) + (side > 0 and 180.0 or 0.0)
    return p, heading % 360.0
end
