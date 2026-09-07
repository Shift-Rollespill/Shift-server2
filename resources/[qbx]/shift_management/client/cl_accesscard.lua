-- Tynn bro mot shift_accesscard for "Adgangskort"-fanen i laptopen (ui/app.js). Selve NUI-en
-- her i shift_management kan ikke naa shift_accesscard sin server direkte (egen NUI-origin) -
-- kallene ga derfor via shift_accesscard sine client-eksporter (client/dashboard.lua), som selv
-- bruker lib.callback mot sin egen server. All faktisk logikk/validering bor i shift_accesscard;
-- denne filen skal aldri inneholde forretningslogikk, kun videresending.

local function bridgeAvailable()
    return GetResourceState('shift_accesscard') == 'started'
end

local UNAVAILABLE = { ok = false, message = 'Adgangskort-modulen er ikke tilgjengelig na.' }

--- Kjorer en bro-eksport trygt: skriver den FAKTISKE Lua-feilen til klientkonsollen (F8) hvis
--- eksportkallet feiler, istedenfor a bare svelge den og sende en generisk "utilgjengelig"-melding
--- til NUI-en - uten dette er det umulig a feilsoke en stille bro-svikt uten a lese kildekoden.
---@param label string navn pa kallet, kun til logging
---@param fn function selve eksport-kallet
---@param fallback table hva som skal sendes til NUI-en hvis fn() feiler
local function safeBridgeCall(label, fn, fallback)
    local ok, result = pcall(fn)

    if not ok then
        print(('^1[shift_management]^7 Adgangskort-bro (%s) feilet: %s'):format(label, tostring(result)))
        return fallback
    end

    if result == nil then
        print(('^1[shift_management]^7 Adgangskort-bro (%s) returnerte ingenting - sjekk at shift_accesscard/client/dashboard.lua sin eksport faktisk svarer.'):format(label))
        return fallback
    end

    return result
end

RegisterNUICallback('accesscard_call', function(data, cb)
    if not bridgeAvailable() then return cb(UNAVAILABLE) end

    cb(safeBridgeCall(data.fn, function()
        return exports.shift_accesscard:CallForManagementUI(data.fn, data.args or {})
    end, UNAVAILABLE))
end)

RegisterNUICallback('accesscard_takePhotoSelf', function(_, cb)
    if not bridgeAvailable() then return cb(UNAVAILABLE) end

    cb(safeBridgeCall('takePhotoSelf', function()
        return exports.shift_accesscard:CaptureSelfPhoto()
    end, UNAVAILABLE))
end)

RegisterNUICallback('accesscard_nearbyEmployees', function(_, cb)
    if not bridgeAvailable() then return cb({}) end

    cb(safeBridgeCall('nearbyEmployees', function()
        return exports.shift_accesscard:GetNearbyEmployeesForPhoto()
    end, {}))
end)

RegisterNUICallback('accesscard_takePhotoNearby', function(data, cb)
    if not bridgeAvailable() then return cb(UNAVAILABLE) end

    cb(safeBridgeCall('takePhotoNearby', function()
        return exports.shift_accesscard:CaptureNearbyPhoto(data.serverId)
    end, UNAVAILABLE))
end)

RegisterNUICallback('accesscard_showCertificate', function(_, cb)
    if not bridgeAvailable() then return cb(UNAVAILABLE) end

    cb(safeBridgeCall('showCertificate', function()
        return exports.shift_accesscard:ShowMyServiceCertificate()
    end, UNAVAILABLE))
end)
