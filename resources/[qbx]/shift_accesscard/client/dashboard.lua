-- Bro mot shift_management sin laptop-UI (ui/app.js, "Adgangskort"-fanen). shift_management sin
-- NUI kan ikke naa var server direkte (egen NUI-kontekst/origin) - i stedet gar kall via disse
-- client-eksportene, som shift_management sin client/cl_accesscard.lua kaller synkront.
-- Server-callbacksene selv (server/callbacks.lua) er UENDRET av dette - kun inngangspunktet.

--- Generisk videresending: fn er navnet PA server-callbacken UTEN 'shift_accesscard:'-prefiks,
--- args er en liste med posisjonelle argumenter. Dekker alle enkle sok/liste/handling-kall.
exports('CallForManagementUI', function(fn, args)
    args = args or {}
    return lib.callback.await('shift_accesscard:' .. fn, false, table.unpack(args))
end)

--- Tar bilde av deg selv fra laptopen (MugShotBase64, transparent bakgrunn - se photo.lua).
exports('CaptureSelfPhoto', function()
    local photo = CapturePortraitPhoto(cache.ped)
    if not photo then return { ok = false, message = 'Klarte ikke a ta bilde. Prov igjen.' } end

    return lib.callback.await('shift_accesscard:takePhoto', false, photo)
end)

--- Finner naerliggende etat-ansatte (fysisk naerhet, IKKE avhengig av hvor laptopen star) som
--- kan velges som mal for et bilde.
exports('GetNearbyEmployeesForPhoto', function()
    local nearby = lib.getNearbyPlayers(GetEntityCoords(cache.ped), Config.NearbyPhotoRange, false)
    local serverIds = {}

    for _, entry in ipairs(nearby) do
        serverIds[#serverIds + 1] = GetPlayerServerId(entry.id)
    end

    if #serverIds == 0 then return {} end

    return lib.callback.await('shift_accesscard:resolveNearbyEmployees', false, serverIds)
end)

exports('CaptureNearbyPhoto', function(targetServerId)
    targetServerId = tonumber(targetServerId)
    local playerIndex = targetServerId and GetPlayerFromServerId(targetServerId)
    if not playerIndex or playerIndex == -1 then return {ok=false, message='Personen er ikke lenger i nærheten.'} end
    local targetPed = GetPlayerPed(playerIndex)

    if not targetPed or not DoesEntityExist(targetPed) then
        return { ok = false, message = 'Fant ikke personen lenger.' }
    end

    local photo = CapturePortraitPhoto(targetPed)
    if not photo then return { ok = false, message = 'Klarte ikke a ta bilde. Prov igjen.' } end

    return lib.callback.await('shift_accesscard:takePhoto', false, photo, targetServerId)
end)

--- Viser tjenestebeviset ditt fysisk (samme flip-kort-NUI som nar man bruker item-et), trigget
--- fra "Vis fysisk"-knappen pa tjenestebevis-siden i laptopen.
exports('ShowMyServiceCertificate', function()
    local result = lib.callback.await('shift_accesscard:getServiceCertificate', false)

    if result.ok then
        ShowServiceCertificate(result.certificate)
    end

    return result
end)
