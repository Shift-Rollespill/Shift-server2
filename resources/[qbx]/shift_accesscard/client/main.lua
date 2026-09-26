exports.ox_inventory:displayMetadata({
    serial = 'Serienummer',
    department = 'Avdeling',
    firstName = 'Fornavn',
    lastName = 'Etternavn',
    rankLabel = 'Stilling',
    issuedAt = 'Utstedt',
})

--- Global (brukes ogsa av client/cardview.lua for a spawne kort-propen i handen).
function LoadModel(model)
    local hash = type(model) == 'number' and model or joaat(model)
    if not IsModelValid(hash) then return nil end

    RequestModel(hash)
    while not HasModelLoaded(hash) do
        Wait(0)
    end

    return hash
end

--- Brukes av server nar noen viser ID-kortet sitt til deg selv, for a evt. finne naermeste
--- person i stedet (Config.AllowShowToOthers) - samme monster som shift_idcard.
lib.callback.register('shift_accesscard:getClosestPlayer', function()
    local closest = lib.getClosestPlayer(GetEntityCoords(cache.ped), Config.ShowToOthersRange, false)
    if not closest then return 0 end

    return GetPlayerServerId(closest)
end)

-- Kortets fysiske visning nar itemet BRUKES - enten adgangskortet (showCard) eller
-- tjenestebeviset (showCertificate), avgjort server-side av server/main.lua ut fra etatens
-- cardStyle. Administrasjon (ta bilde/skriv ut/soke/dorer) skjer na fra "Adgangskort"-fanen i
-- shift_management sin laptop (se client/dashboard.lua for bro-eksportene den kaller).
RegisterNetEvent('shift_accesscard:client:showCard', function(payload)
    ShowAccessCard(payload)
end)

RegisterNetEvent('shift_accesscard:client:showCertificate', function(payload)
    ShowServiceCertificate(payload)
end)
