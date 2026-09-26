--[[
    shift_stress - client/hoved.lua

    Offentlig klient-API (eksporter + lokale events) og synkronisering av
    stressverdien. Selve deteksjonen ligger i registrering.lua, effektene i
    effekter.lua - denne filen er kun "inngangsdøren" og den delte tilstanden.
]]

--- Gjeldende stress, alltid lest direkte fra statebagen qbx_core selv styrer.
--- Aldri skriv til denne fra klienten - server er alltid fasit.
function HentGjeldendeStress()
    return LocalPlayer.state.stress or 0
end

--- Multiplikator for effekt-styrke satt av en ev. aktiv modifikator (f.eks. shift_drugs).
function HentEffektStyrke()
    return LocalPlayer.state.shift_stress_effektstyrke or 1.0
end

-- ============================================================
-- HUD-EVENT
-- Sendes bare når verdien faktisk endres, siden AddStateBagChangeHandler
-- kun trigges på reelle endringer.
-- ============================================================

AddStateBagChangeHandler('stress', ('player:%s'):format(cache.serverId), function(_, _, value)
    TriggerEvent('shift_stress:klient:stressOppdatert', value or 0)
end)

CreateThread(function()
    -- Dekker /restart shift_stress midt i en økt - gi lyttere (HUD, effekter)
    -- gjeldende verdi med det samme i stedet for å vente på neste endring.
    TriggerEvent('shift_stress:klient:stressOppdatert', HentGjeldendeStress())
end)

-- ============================================================
-- OFFENTLIG API
-- Klient-eksportene gjelder alltid den lokale spilleren selv.
-- ============================================================

RegisterNetEvent('shift_stress:klient:leggTilStress', function(mengde, grunn)
    if not Funksjoner.ErGyldigTall(mengde) or mengde < 0 then return end
    TriggerServerEvent('shift_stress:server:leggTilStress', mengde, grunn)
end)

RegisterNetEvent('shift_stress:klient:fjernStress', function(mengde, grunn)
    if not Funksjoner.ErGyldigTall(mengde) or mengde < 0 then return end
    TriggerServerEvent('shift_stress:server:fjernStress', mengde, grunn)
end)

exports('LeggTilStress', function(mengde, grunn)
    TriggerEvent('shift_stress:klient:leggTilStress', mengde, grunn)
end)

exports('FjernStress', function(mengde, grunn)
    TriggerEvent('shift_stress:klient:fjernStress', mengde, grunn)
end)

exports('HentStress', function()
    return HentGjeldendeStress()
end)

-- Det finnes bevisst ingen egen nettverks-event for "sett eksakt verdi" fra
-- klienten (det ville vært en langt farligere angrepsflate enn å legge til/
-- trekke fra små, begrensede mengder). Denne eksporten regner i stedet ut
-- differansen og sender den gjennom de samme, allerede beskyttede veiene -
-- store hopp kan derfor bli klippet av de vanlige rate-takene.
exports('SettStress', function(mengde, grunn)
    if not Funksjoner.ErGyldigTall(mengde) then return end

    local diff = mengde - HentGjeldendeStress()

    if diff > 0 then
        TriggerEvent('shift_stress:klient:leggTilStress', diff, grunn)
    elseif diff < 0 then
        TriggerEvent('shift_stress:klient:fjernStress', -diff, grunn)
    end
end)
