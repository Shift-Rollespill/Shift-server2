-- shift_telefon - klient, fase 3: kamera, bilder, notater og kalender.
-- Kameraet virker som i lb-phone: et eget kamera ved hodet som du kan ga rundt med. Uten peker (Alt)
-- sikter musa. UI-en tegner spillbildet i sokeren og tar selve bildet, sa her styres bare kameraet.
-- Lokka gar bare mens kameraet er apent.

local C = Config.Camera
local HEAD = 31086

local active = false
local cam = nil
local selfie = false
local fov, pitch, yaw, roll = C.DefaultFov, 0.0, 0.0, 0.0
local rollDir = 0
local flashUntil = 0
local focusDist = nil
local hudWasHidden = nil

-- Kontroller som ellers ville skutt, siktet eller byttet vapen mens du tar bilder.
local BLOCKED = { 14, 15, 16, 17, 24, 25, 37, 140, 141, 142, 199, 200, 257, 263, 264 }

local function limits()
    if selfie then return C.Selfie.MinFov, C.Selfie.MaxFov end
    return C.MinFov, C.MaxFov
end

local function clamp(v, lo, hi) return v < lo and lo or v > hi and hi or v end

local function direction(p, y)
    local rp, ry = math.rad(p), math.rad(y)
    return vec3(-math.sin(ry) * math.cos(rp), math.cos(ry) * math.cos(rp), math.sin(rp))
end

local function keyToken(command)
    return ('~INPUT_%08X~'):format((GetHashKey(command) | 0x80000000) & 0xFFFFFFFF)
end

local function resetView()
    fov = selfie and C.Selfie.DefaultFov or C.DefaultFov
    pitch, roll = 0.0, 0.0
    focusDist = nil
    if cam then SetCamUseShallowDofMode(cam, false) end
    local veh = cache.vehicle
    yaw = veh and 0.0 or GetGameplayCamRot(2).z
end

--- shift_hud skjules mens kameraet er oppe (samme bryter som ved spawn), og kommer tilbake etterpa.
local function hideHud(hide)
    if GetResourceState('shift_hud') ~= 'started' then return end
    if hide then
        local ok, state = pcall(function() return exports.shift_hud:getHudState() end)
        hudWasHidden = ok and type(state) == 'table' and state.spawnHidden == true
        if not hudWasHidden then pcall(function() exports.shift_hud:setSpawnHidden(true) end) end
    elseif hudWasHidden == false then
        pcall(function() exports.shift_hud:setSpawnHidden(false) end)
        hudWasHidden = nil
    end
end

--- Fokus pa det som er midt i bildet. Treffer du ingenting (himmelen), blir alt skarpt igjen.
local function focus()
    local from = GetCamCoord(cam)
    local rot = GetCamRot(cam, 2)
    local to = from + direction(rot.x, rot.z) * C.Focus.MaxDistance
    local ray = StartExpensiveSynchronousShapeTestLosProbe(from.x, from.y, from.z, to.x, to.y, to.z, -1, selfie and 0 or cache.ped, 7)
    local _, hit, point = GetShapeTestResult(ray)
    if hit == true or hit == 1 then
        focusDist = #(point - from)
        SetCamUseShallowDofMode(cam, true)
        SetCamNearDof(cam, math.max(0.05, focusDist * C.Focus.Near))
        SetCamFarDof(cam, focusDist * C.Focus.Far + 0.5)
        SetCamDofStrength(cam, 1.0)
    else
        focusDist = nil
        SetCamUseShallowDofMode(cam, false)
    end
    SendNUIMessage({ action = 'cameraKey', data = 'focus' })
end

local function frame()
    local ped = cache.ped
    local veh = cache.vehicle
    local cursorOn = Telefon.HasCursor()

    -- Scrollehjulet zoomer i stedet for a bytte vapen, musetastene tar bilde og fokuserer i stedet for a
    -- skyte og sikte. Skjul HUD og kart, ellers kommer de med pa bildet.
    for i = 1, #BLOCKED do DisableControlAction(0, BLOCKED[i], true) end
    if not cursorOn then
        if IsDisabledControlJustPressed(0, 24) then SendNUIMessage({ action = 'cameraKey', data = 'shoot' }) end
        if IsDisabledControlJustPressed(0, 25) then focus() end
    end
    if focusDist then SetUseHiDof() end
    if C.ShowTip and not cursorOn then
        BeginTextCommandDisplayHelp('TELEFON_KAMERA')
        EndTextCommandDisplayHelp(0, false, false, -1)
    else
        HideHudAndRadarThisFrame()
    end

    local lo, hi = limits()
    -- Hjulet gir enten vapenhjul- eller pekerhendelser avhengig av fokus, sa begge leses.
    if IsDisabledControlJustPressed(0, 241) or IsDisabledControlJustPressed(0, 15) then fov = clamp(fov - 5.0, lo, hi) end
    if IsDisabledControlJustPressed(0, 242) or IsDisabledControlJustPressed(0, 14) then fov = clamp(fov + 5.0, lo, hi) end
    if C.Roll and rollDir ~= 0 then roll = clamp(roll + rollDir * 1.5, -45.0, 45.0) end

    local dx, dy = 0.0, 0.0
    if not cursorOn then
        local speed = 8.0 * (fov / C.DefaultFov)
        dx = GetDisabledControlNormal(0, 1) * speed
        dy = GetDisabledControlNormal(0, 2) * speed
    end

    if selfie then
        if dx ~= 0.0 and not veh then SetEntityHeading(ped, GetEntityHeading(ped) - dx) end
        pitch = clamp(pitch - dy, -20.0, 20.0)
        local o = C.Selfie.Offset
        local pos = GetOffsetFromEntityInWorldCoords(ped, o.x, o.y, o.z)
        SetCamCoord(cam, pos.x, pos.y, pos.z)
        SetCamRot(cam, C.Selfie.Pitch + pitch, roll, GetEntityHeading(ped) - 180.0, 2)
    else
        local worldYaw
        if veh then
            local v = C.Vehicle
            yaw = clamp(yaw - dx, -v.MaxLeftRight, v.MaxLeftRight)
            pitch = clamp(pitch - dy, v.MaxLookDown, v.MaxLookUp)
            worldYaw = GetEntityHeading(veh) + yaw
        else
            yaw = yaw - dx
            pitch = clamp(pitch - dy, C.MaxLookDown, C.MaxLookUp)
            worldYaw = yaw
            -- Karakteren snur seg dit du ser, sa W gar framover i bildet.
            if dx ~= 0.0 then SetEntityHeading(ped, worldYaw) end
            SetGameplayCamRelativeHeading(0.0)
        end
        local head = GetPedBoneCoords(ped, HEAD, 0.0, 0.0, 0.0)
        local pos = head + direction(pitch, worldYaw) * 0.25
        SetCamCoord(cam, pos.x, pos.y, pos.z + 0.03)
        SetCamRot(cam, pitch, roll, worldYaw, 2)
    end
    SetCamFov(cam, fov)

    if GetGameTimer() < flashUntil then
        local p = GetCamCoord(cam)
        DrawLightWithRange(p.x, p.y, p.z, 255, 255, 255, 8.0, 6.0)
    end
end

local function start(wantSelfie)
    if active or not Telefon.IsOpen() then return active end
    active = true
    selfie = wantSelfie == true
    resetView()
    cam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    RenderScriptCams(true, false, 0, true, true)
    Telefon.RefreshAnim()
    hideHud(true)
    SendNUIMessage({ action = 'cameraKeys', data = Telefon.CameraKeyLabels() })
    -- Kameraet apnes for a sikte: pekeren gar bort til du trykker Alt.
    Telefon.SetCursor(false)
    if C.ShowTip then
        AddTextEntry('TELEFON_KAMERA', table.concat({
            keyToken('+telefon_kamera_foto') .. ' Ta bilde',
            keyToken('+telefon_kamera_snu') .. ' Snu kameraet',
            keyToken('+telefon_kamera_blits') .. ' Blits',
            keyToken('+telefon_fokus') .. ' Peker',
        }, '~n~'))
    end
    CreateThread(function()
        while active do
            frame()
            Wait(0)
        end
    end)
    return true
end

--- closing = true nar hele telefonen legges bort (da tar main.lua seg av animasjonen).
local function stop(closing)
    if not active then return end
    active = false
    rollDir = 0
    focusDist = nil
    hideHud(false)
    RenderScriptCams(false, false, 0, true, true)
    if cam then DestroyCam(cam, false) end
    cam = nil
    if C.ShowTip then ClearHelp(true) end
    -- Legges hele telefonen bort, tar close() seg av animasjonen.
    if not closing and Telefon.IsOpen() then
        Telefon.RefreshAnim()
        Telefon.SetCursor(true)
    end
end

Telefon.CameraStop = stop
Telefon.CameraActive = function() return active end

---------------------------------------------------------------------------------------------------
-- Taster (som i lb-phone). Spillerne kan endre dem i GTA.
---------------------------------------------------------------------------------------------------

local function usable()
    return active and not Telefon.IsTyping() and not (Telefon.IsRinging and Telefon.IsRinging())
end

local function cameraKey(command, label, key, onPress, onRelease)
    RegisterCommand('+' .. command, function() if usable() then onPress() end end, false)
    RegisterCommand('-' .. command, function() if onRelease then onRelease() end end, false)
    RegisterKeyMapping('+' .. command, 'Telefon: ' .. label, 'keyboard', key)
end

local K = C.Keys
cameraKey('telefon_kamera_foto', 'ta bilde', K.Shoot, function() SendNUIMessage({ action = 'cameraKey', data = 'shoot' }) end)
cameraKey('telefon_kamera_snu', 'snu kameraet', K.Flip, function()
    selfie = not selfie
    resetView()
    SendNUIMessage({ action = 'cameraKey', data = selfie and 'selfie' or 'rear' })
end)
cameraKey('telefon_kamera_blits', 'blits av/pa', K.Flash, function() SendNUIMessage({ action = 'cameraKey', data = 'flash' }) end)
cameraKey('telefon_kamera_forrige', 'forrige format', K.PrevMode, function() SendNUIMessage({ action = 'cameraKey', data = 'prev' }) end)
cameraKey('telefon_kamera_neste', 'neste format', K.NextMode, function() SendNUIMessage({ action = 'cameraKey', data = 'next' }) end)
cameraKey('telefon_kamera_vipp_v', 'vipp til venstre', K.RollLeft, function() rollDir = -1 end, function() if rollDir == -1 then rollDir = 0 end end)
cameraKey('telefon_kamera_vipp_h', 'vipp til hoyre', K.RollRight, function() rollDir = 1 end, function() if rollDir == 1 then rollDir = 0 end end)
cameraKey('telefon_kamera_skjul', 'skjul knappene (liggende)', K.HideUi, function() SendNUIMessage({ action = 'cameraKey', data = 'hide' }) end)

-- Navnet pa tasten spilleren har valgt (de kan endre dem i GTA), ellers standardtasten fra config.
local FRIENDLY = { RETURN = 'ENTER', LMENU = 'ALT', RMENU = 'ALT GR', UP = '↑', DOWN = '↓', LEFT = '←', RIGHT = '→', BACK = 'BACKSPACE', SPACE = 'SPACE' }
local function keyLabel(command, fallback)
    local hash = (GetHashKey(command) | 0x80000000) & 0xFFFFFFFF
    local s = GetControlInstructionalButton(0, hash, true)
    if type(s) == 'string' and s:sub(1, 2) == 't_' and #s > 2 then return s:sub(3):upper() end
    return FRIENDLY[fallback] or fallback
end

function Telefon.CameraKeyLabels()
    return {
        shoot = keyLabel('+telefon_kamera_foto', K.Shoot), flip = keyLabel('+telefon_kamera_snu', K.Flip),
        flash = keyLabel('+telefon_kamera_blits', K.Flash), rollLeft = keyLabel('+telefon_kamera_vipp_v', K.RollLeft),
        rollRight = keyLabel('+telefon_kamera_vipp_h', K.RollRight), cursor = keyLabel('+telefon_fokus', K.Focus),
        hide = keyLabel('+telefon_kamera_skjul', K.HideUi),
    }
end

---------------------------------------------------------------------------------------------------
-- NUI
---------------------------------------------------------------------------------------------------

RegisterNUICallback('cameraOpen', function(data, cb)
    cb(start(type(data) == 'table' and data.selfie) == true)
end)

RegisterNUICallback('cameraClose', function(_, cb)
    stop(false)
    cb(true)
end)

RegisterNUICallback('cameraFlip', function(_, cb)
    if active then
        selfie = not selfie
        resetView()
    end
    cb(selfie)
end)

-- Fokus fra knappen i fullskjerm (samme som hoyre musetast).
RegisterNUICallback('cameraFocus', function(_, cb)
    if active then focus() end
    cb(focusDist ~= nil)
end)

-- Blitsen lyser litt for UI-en tar bildet, sa lyset kommer med.
RegisterNUICallback('cameraFlash', function(_, cb)
    if active then
        flashUntil = GetGameTimer() + 220
        Wait(80)
    end
    cb(true)
end)

RegisterNUICallback('photoUploadUrl', function(_, cb)
    cb(lib.callback.await('shift_telefon:photoUploadUrl', false))
end)

RegisterNUICallback('savePhoto', function(data, cb)
    if type(data) ~= 'table' then return cb(false) end
    local c = GetEntityCoords(cache.ped)
    cb(lib.callback.await('shift_telefon:savePhoto', false, {
        url = data.url,
        place = GetStreetNameFromHashKey(GetStreetNameAtCoord(c.x, c.y, c.z)),
    }))
end)

-- GPS til bil eller eiendom: serveren finner stedet, klienten setter punktet.
for _, name in ipairs({ 'garageWaypoint', 'propertyWaypoint' }) do
    RegisterNUICallback(name, function(data, cb)
        local res = lib.callback.await('shift_telefon:' .. name, false, data)
        if type(res) == 'table' and res.x then
            SetNewWaypoint(res.x + 0.0, res.y + 0.0)
            return cb(true)
        end
        cb(type(res) == 'table' and res.error or false)
    end)
end

-- Ny annonse: stedet er gaten du star i.
RegisterNUICallback('publishAd', function(data, cb)
    if type(data) ~= 'table' then return cb(false) end
    local c = GetEntityCoords(cache.ped)
    data.place = GetStreetNameFromHashKey(GetStreetNameAtCoord(c.x, c.y, c.z))
    cb(lib.callback.await('shift_telefon:publishAd', false, data))
end)

-- Vær: værmeldingen fra serveren, området der du står (samme navn som på kartet).
RegisterNUICallback('getWeather', function(_, cb)
    local w = lib.callback.await('shift_telefon:getWeather', false)
    if type(w) == 'table' then
        local c = GetEntityCoords(cache.ped)
        local ok, area = pcall(function() return exports['sander-test']:GetZoneName(c) end)
        w.area = ok and type(area) == 'string' and area ~= '' and area or GetLabelText(GetNameOfZone(c.x, c.y, c.z))
    end
    cb(w or false)
end)

-- Stack: samme toppliste som arkaden i FruitOS (shift_fruitos_scores).
RegisterNUICallback('getScores', function(data, cb)
    if GetResourceState('shift_fruitos') ~= 'started' then return cb(false) end
    cb(lib.callback.await('shift_fruitos:getScores', false, type(data) == 'table' and data.game or 'stabel'))
end)
RegisterNUICallback('submitScore', function(data, cb)
    if GetResourceState('shift_fruitos') ~= 'started' or type(data) ~= 'table' then return cb(false) end
    cb(lib.callback.await('shift_fruitos:submitScore', false, data.game or 'stabel', tonumber(data.score) or 0))
end)

-- Berging: appen går gjennom shift_berging sin klient-export (den legger til posisjon og kjøretøy).
RegisterNUICallback('berging', function(data, cb)
    if GetResourceState('shift_berging') ~= 'started' or type(data) ~= 'table' then return cb(false) end
    local ok, res = pcall(function() return exports.shift_berging:App(data.action, data.data) end)
    cb(ok and res or false)
end)

-- shift_berging sier fra når oppdragslisten eller bestillingen er endret.
RegisterNetEvent('shift_berging:changed', function()
    SendNUIMessage({ action = 'berging' })
end)

-- Resten gar rett til serveren.
for _, name in ipairs({ 'getPhotos', 'photoFav', 'photoDelete', 'getNotes', 'saveNote', 'deleteNote', 'getEvents', 'saveEvent', 'deleteEvent',
    'getFirma', 'firmaHire', 'firmaFire', 'firmaGrade', 'firmaDuty', 'getVehicles', 'getProperties', 'getAds', 'soldAd', 'deleteAd',
    'liInit', 'liFeed', 'liProfile', 'liNotifs', 'liExplore', 'liTopic', 'liLists', 'liPost', 'liLike', 'liRepost', 'liBookmark',
    'liDelete', 'liFollow', 'liHide', 'liSaveProfile', 'cryptoMarket', 'cryptoSeries', 'cryptoTrade', 'cryptoSend',
    'bankInit', 'bankTx', 'bankInvoices', 'bankSearch', 'bankSend', 'bankPay', 'bankDecline', 'bankCancel', 'bankInvoice' }) do
    RegisterNUICallback(name, function(data, cb)
        cb(lib.callback.await('shift_telefon:' .. name, false, data))
    end)
end

AddEventHandler('onResourceStop', function(name)
    if name == GetCurrentResourceName() and active then
        hideHud(false)
        RenderScriptCams(false, false, 0, true, true)
        if cam then DestroyCam(cam, false) end
    end
end)
