Funksjoner = {}

--- Klemmer en verdi mellom min og maks.
---@param verdi number
---@param min number
---@param maks number
---@return number
function Funksjoner.Clamp(verdi, min, maks)
    if verdi < min then return min end
    if verdi > maks then return maks end
    return verdi
end

--- Sjekker at en verdi faktisk er et gyldig, endelig tall (ikke NaN/inf, ikke streng osv).
---@param verdi any
---@return boolean
function Funksjoner.ErGyldigTall(verdi)
    if type(verdi) ~= 'number' then return false end
    if verdi ~= verdi then return false end -- NaN
    if verdi == math.huge or verdi == -math.huge then return false end
    return true
end

--- Runder av til nærmeste heltall.
---@param verdi number
---@return number
function Funksjoner.Avrund(verdi)
    return math.floor(verdi + 0.5)
end

--- Finner riktig effekt-terskel (Config.Effekter.terskler) for et gitt stressnivå.
---@param stress number
---@return table?
function Funksjoner.HentTerskel(stress)
    if stress < Config.Effekter.startNivaa then return nil end

    for _, terskel in ipairs(Config.Effekter.terskler) do
        if stress >= terskel.min and stress <= terskel.maks then
            return terskel
        end
    end

    return nil
end

--- Tilfeldig heltall mellom min og maks (inklusiv), begge i millisekunder.
---@param min number
---@param maks number
---@return number
function Funksjoner.TilfeldigMellom(min, maks)
    if maks <= min then return min end
    return math.random(min, maks)
end
