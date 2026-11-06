local previewCam
local currentLocationIndex = 1
local currentCharacters = {}
local standToken = 0
local clockOverrideActive = false
local clockHour = nil -- overstyrer Config.PreviewClockHour (startskjermen bruker natt)
local weatherOverrideActive = false
local freezeEnforceActive = false
-- World point the preview/customization ped must stay at. SetPlayerModel
-- (and spawnmanager) can dump the live player ped at 0,0,0; this is the
-- coords we re-assert against while character-select is open.
local previewAnchor
local previewDataCache = {}
local previewSwitchToken = 0
local appearanceStreamWarmed = false
local characterSelectOpen = false
local characterSelectFocusGeneration = 0
local loadingScreenDismissed = false
local spawnInProgress = false

-- shift_hud re-opens itself on its own (e.g. when ox_inventory flips the
-- invOpen state bag during character load), which used to pop the HUD in
-- mid-cinematic. Keep it hidden from Spill until the spawn is fully done.
local function setHudSpawnHidden(hidden)
    if GetResourceState('shift_hud') ~= 'started' then return end
    pcall(function() exports.shift_hud:setSpawnHidden(hidden) end)
end

-- Closing a loadscreen NUI can clear the focus granted to the next NUI a few
-- frames later. Reclaim it while the character selector is still active.
local function claimCharacterSelectFocus()
    if not characterSelectOpen then return end

    SetNuiFocusKeepInput(false)
    SetNuiFocus(true, true)
end


-- Én felles løkke for klokke, vær og frys i karaktervalget. Den startes bare
-- når noe av dette faktisk trengs (ensurePreviewLoop), og avslutter seg selv
-- når alt er slått av igjen -- så i spillet kjører ingenting i bakgrunnen.
--   * Klokke/vær: NetworkOverrideClockTime og værtypen «sitter» ikke mot
--     serverens synk hvis de bare settes én gang, så de holdes hvert bilde.
--   * Frys: FreezeEntityPosition holder bare helt hvis den gjentas, og
--     SetPlayerModel kan slippe ped-en på 0,0,0 -- da settes den tilbake.
local previewLoopRunning = false

local function ensurePreviewLoop()
    if previewLoopRunning then return end
    previewLoopRunning = true
    CreateThread(function()
        while clockOverrideActive or weatherOverrideActive or freezeEnforceActive do
            if clockOverrideActive then
                NetworkOverrideClockTime(clockHour or Config.PreviewClockHour, 0, 0)
            end
            if weatherOverrideActive then
                SetWeatherTypePersist(Config.PreviewWeather)
                SetWeatherTypeNow(Config.PreviewWeather)
            end
            if freezeEnforceActive then
                local ped = PlayerPedId()
                if DoesEntityExist(ped) then
                    FreezeEntityPosition(ped, true)
                    if previewAnchor then
                        local pos = GetEntityCoords(ped)
                        if #(pos - vec3(previewAnchor.x, previewAnchor.y, previewAnchor.z)) > 8.0 then
                            SetEntityCoordsNoOffset(ped, previewAnchor.x, previewAnchor.y, previewAnchor.z, false, false, false)
                            SetEntityHeading(ped, previewAnchor.w or 0.0)
                        end
                    end
                end
            end
            Wait(0)
        end
        previewLoopRunning = false
    end)
end

local function getPlayerPed()
    local deadline = GetGameTimer() + 1000
    local ped = PlayerPedId()
    while (ped == 0 or not DoesEntityExist(ped)) and GetGameTimer() < deadline do
        Wait(0)
        ped = PlayerPedId()
    end
    return ped
end

-- SetPlayerModel swaps the player ped over the next few frames, not
-- instantly. Clothing applied after a single Wait(0) could land on the old
-- ped that is about to be replaced, leaving the new ped in bare
-- underwear -- wait until the live ped really is `model` first (same check
-- illenium-appearance's own setPlayerModel does).
local function waitForPlayerModel(model, timeoutMs)
    local deadline = GetGameTimer() + (timeoutMs or 3000)
    repeat
        Wait(0)
        local ped = PlayerPedId()
        if ped ~= 0 and DoesEntityExist(ped) and GetEntityModel(ped) == model then return end
    until GetGameTimer() > deadline
end

local function requestModelFast(model, timeoutMs)
    if not model then return false end
    if HasModelLoaded(model) then return true end
    RequestModel(model)
    local deadline = GetGameTimer() + (timeoutMs or 4000)
    while not HasModelLoaded(model) and GetGameTimer() < deadline do
        Wait(0)
    end
    return HasModelLoaded(model)
end

-- Fetches the logged-in character's active playerskins row (same callback
-- illenium-appearance's own InitAppearance uses) and applies it to the live
-- player ped. Only valid after qbx_core:server:loadCharacter has run.
--
-- Never blocks for more than `timeoutMs`: an unanswered lib.callback.await
-- here used to hang the Spill click forever (player stuck on the selector).
-- Uses setPedAppearance, not setPlayerAppearance -- the preview already put
-- the right model on, and setPlayerAppearance may swap the ped mid-spawn.
local function applySavedAppearance(timeoutMs)
    local appearance, answered = nil, false
    local ok = pcall(lib.callback, 'illenium-appearance:server:getAppearance', false, function(result)
        appearance, answered = result, true
    end)
    if not ok then return end

    local deadline = GetGameTimer() + (timeoutMs or 2000)
    while not answered and GetGameTimer() < deadline do Wait(0) end
    if type(appearance) ~= 'table' then return end

    pcall(function()
        exports['illenium-appearance']:setPedAppearance(PlayerPedId(), appearance)
    end)
end

-- Stream collision/scene at a point without waiting the old fixed 2s.
-- Exits as soon as collision is around the ped, or the timeout hits.
local function waitForScene(coords, timeoutMs)
    if not coords then return end
    RequestCollisionAtCoord(coords.x, coords.y, coords.z)
    SetFocusPosAndVel(coords.x, coords.y, coords.z, 0.0, 0.0, 0.0)
    if not IsNewLoadSceneActive() then
        NewLoadSceneStart(coords.x, coords.y, coords.z, coords.x, coords.y, coords.z, 40.0, 0)
    end
    local deadline = GetGameTimer() + (timeoutMs or 900)
    local ped = PlayerPedId()
    while GetGameTimer() < deadline do
        if DoesEntityExist(ped) and HasCollisionLoadedAroundEntity(ped) then
            break
        end
        Wait(0)
        ped = PlayerPedId()
    end
    if IsNewLoadSceneActive() then
        NewLoadSceneStop()
    end
end

local function warmStream(coords)
    if not coords then return end
    RequestCollisionAtCoord(coords.x, coords.y, coords.z)
    SetFocusPosAndVel(coords.x, coords.y, coords.z, 0.0, 0.0, 0.0)
    if not IsNewLoadSceneActive() then
        NewLoadSceneStart(coords.x, coords.y, coords.z, coords.x, coords.y, coords.z, 40.0, 0)
    end
end

---@param coords vector4
local function placePedAt(coords)
    if not coords then return end
    previewAnchor = coords

    RequestCollisionAtCoord(coords.x, coords.y, coords.z)
    SetFocusPosAndVel(coords.x, coords.y, coords.z, 0.0, 0.0, 0.0)

    -- Player peds often ignore SetEntityCoords on a stale ox_lib cache.ped
    -- after SetPlayerModel. Resurrect + NoOffset against PlayerPedId().
    pcall(function()
        NetworkResurrectLocalPlayer(coords.x, coords.y, coords.z, coords.w or 0.0, true, true)
    end)

    local ped = getPlayerPed()
    SetEntityCoordsNoOffset(ped, coords.x, coords.y, coords.z, false, false, false)
    SetEntityHeading(ped, coords.w or 0.0)
    FreezeEntityPosition(ped, true)

    waitForScene(coords, 900)

    -- Collision streaming can drop the ped through the world (or leave it
    -- at 0,0,0) — put it back once the scene has had a chance to load.
    ped = getPlayerPed()
    SetEntityCoordsNoOffset(ped, coords.x, coords.y, coords.z, false, false, false)
    SetEntityHeading(ped, coords.w or 0.0)
    FreezeEntityPosition(ped, true)
end

local function placeAtCurrentPreviewLocation()
    local location = Config.Locations[currentLocationIndex]
    if location then placePedAt(location.pedCoords) end
end

-- Wrapped in pcall -- SetResourceKvpString/GetResourceKvpString threw
-- "attempt to call a nil value" on this server's client (confirmed via a
-- real F8 error, not guessed), likely a native missing from this build's
-- lua54 runtime. An uncaught error here inside doSpawn() would silently
-- kill the rest of that function -- including the actual unfreeze/
-- control-enable/spawnmanager call -- leaving the player stuck exactly
-- like the "can't move after spawning" reports. "Remember last character"
-- degrades to always defaulting to slot 1 if the native is genuinely
-- unavailable; that's an acceptable trade for never blocking a real spawn.
local function getLastCharacterKvp()
    local ok, value = pcall(GetResourceKvpString, 'lastCharacter')
    return (ok and value) or nil
end

local function saveLastCharacterKvp(citizenId)
    pcall(SetResourceKvpString, 'lastCharacter', citizenId)
end

---@param characters PlayerEntity[]
---@return string?
local function pickDefaultCitizenId(characters)
    local lastCitizenId = getLastCharacterKvp()
    local firstId = nil
    for i = 1, #characters do
        if characters[i] then
            firstId = firstId or characters[i].citizenid
            if characters[i].citizenid == lastCitizenId then
                return lastCitizenId
            end
        end
    end
    return firstId
end

---@param characters PlayerEntity[]
---@param citizenId? string
---@return 'male'|'female'?
local function findCharacterGender(characters, citizenId)
    if not citizenId then return nil end
    for i = 1, #characters do
        local character = characters[i]
        if character and character.citizenid == citizenId then
            return character.charinfo and character.charinfo.gender == 1 and 'female' or 'male'
        end
    end
    return nil
end

-- Awaited (not fire-and-forget) so the caller is guaranteed to already be
-- in an isolated bucket -- with nobody else in it -- before it does anything
-- else, in particular before the loading screen is dismissed in
-- openCharacterSelect() below.
local function setPreviewBucket()
    lib.callback.await('shift_multikarakter:server:setPreviewBucket', false)
end

local function clearPreviewBucket()
    TriggerServerEvent('shift_multikarakter:server:clearPreviewBucket')
end

-- A bare freemode ped set via SetPlayerModel with no component data applied
-- afterward can render invisible/broken -- always apply a real appearance
-- table (Config.DefaultAppearance, copied from qbx_core's own reference)
-- right after the model, the same way previewPed() below does for existing
-- characters via their saved clothing.
--
-- `token` (a previewSwitchToken snapshot) is optional and, when given, is
-- re-checked right after the streaming wait -- SET_PLAYER_MODEL crashing
-- the client (native 0x00A1CADD00108836, confirmed from a real crash log)
-- has been observed here, and the two conditions that reliably cause it are
-- both guarded against below: (1) calling it with a hash that never
-- actually finished streaming in (requestModelFast timing out -- ignoring
-- that and calling SetPlayerModel anyway used to be exactly what happened),
-- and (2) two switches racing (rapid character-slot/gender clicks) so an
-- older, now-superseded switch's SetPlayerModel/SetModelAsNoLongerNeeded
-- still fires after a newer one has already taken over the same ped.
local function setPedModel(model, appearance, token)
    local function isCurrent() return token == nil or token == previewSwitchToken end

    local ok = pcall(function()
        local loaded = requestModelFast(model, 4000)
        if not isCurrent() then return end
        if not loaded then
            -- Never hand SetPlayerModel a hash that hasn't finished
            -- streaming -- fall back to the base freemode model, which
            -- prefetchPreviewData already guarantees is loaded before
            -- character select ever opens.
            model = `mp_m_freemode_01`
            appearance = Config.DefaultAppearance.male
            requestModelFast(model, 4000)
            if not isCurrent() then return end
        end
        getPlayerPed() -- never hand SetPlayerModel a not-yet-real ped
        SetPlayerModel(cache.playerId, model)
        waitForPlayerModel(model)
        if appearance then
            exports['illenium-appearance']:setPedAppearance(PlayerPedId(), appearance)
        end
        SetModelAsNoLongerNeeded(model)
    end)
    if not ok then
        pcall(function()
            requestModelFast(`mp_m_freemode_01`, 4000)
            if not isCurrent() then return end
            getPlayerPed()
            SetPlayerModel(cache.playerId, `mp_m_freemode_01`)
            waitForPlayerModel(`mp_m_freemode_01`)
            exports['illenium-appearance']:setPedAppearance(PlayerPedId(), Config.DefaultAppearance.male)
        end)
    end
end

local function getPreviewData(citizenId)
    if not citizenId then return nil, nil end
    local cached = previewDataCache[citizenId]
    if cached then return cached.clothing, cached.model end

    local clothing, model = lib.callback.await('qbx_core:server:getPreviewPedData', false, citizenId)
    if clothing and model then
        previewDataCache[citizenId] = { clothing = clothing, model = model }
    end
    return clothing, model
end

local function prefetchPreviewData(characters)
    CreateThread(function()
        requestModelFast(`mp_m_freemode_01`, 4000)
        requestModelFast(`mp_f_freemode_01`, 4000)
        for i = 1, #characters do
            local character = characters[i]
            if character and character.citizenid and not previewDataCache[character.citizenid] then
                getPreviewData(character.citizenid)
                local cached = previewDataCache[character.citizenid]
                if cached and cached.model then
                    RequestModel(cached.model)
                end
            end
        end
    end)
end

-- Used whenever there's no real character to preview (empty slot / brand
-- new character) -- defaults to the base male freemode model, not a random
-- pick, so the create screen's gender toggle has a predictable starting
-- point. `gender`, when given, overrides that default -- previewPed() below
-- passes the REAL character's own gender here so its error/timeout
-- fallbacks show the right sex instead of always male (a female character
-- whose model was still streaming, or whose data hadn't arrived yet, used
-- to render as the male default until the player switched away and back).
local function randomPed(token, gender)
    local isFemale = gender == 'female'
    setPedModel(isFemale and `mp_f_freemode_01` or `mp_m_freemode_01`, isFemale and Config.DefaultAppearance.female or Config.DefaultAppearance.male, token)
end

---@param gender 'male'|'female'
local function previewGenderPed(gender, token)
    randomPed(token, gender)
end

---@param citizenId? string
---@param fallbackGender? 'male'|'female' this character's real gender, used if the actual model/data fails to load in time
local function previewPed(citizenId, token, fallbackGender)
    if not citizenId then
        randomPed(token)
        return
    end

    local function isCurrent() return token == nil or token == previewSwitchToken end

    local ok = pcall(function()
        local clothing, model = getPreviewData(citizenId)
        if not isCurrent() then return end
        if model and clothing then
            local loaded = requestModelFast(model, 4000)
            if not isCurrent() then return end
            if not loaded then
                randomPed(token, fallbackGender)
                return
            end
            getPlayerPed() -- never hand SetPlayerModel a not-yet-real ped
            SetPlayerModel(cache.playerId, model)
            waitForPlayerModel(model)
            exports['illenium-appearance']:setPedAppearance(PlayerPedId(), json.decode(clothing))
            SetModelAsNoLongerNeeded(model)
        else
            randomPed(token, fallbackGender)
        end
    end)

    if not ok then randomPed(token, fallbackGender) end
end

-- Computes the camera position from the ped's own forward vector instead of
-- relying on hand-tuned rotation numbers per location -- avoids the camera
-- ever pointing at empty space.
--
-- Must be pos + forward (a point the ped is walking/facing towards), not
-- pos - forward -- the camera needs to stand where the ped is looking and
-- look back at them to see their face; placing it behind the ped instead
-- pointed the camera at the back of their head (confirmed via an in-game
-- screenshot).
--
-- Pulled back to a chest-up framing (was a tight face-only shot) so the
-- arm/hand movement of whichever "stand" scenario is playing is actually
-- visible, not just cropped out above the frame.
local function pointCameraAtPed(cam)
    local ped = getPlayerPed()
    local forward = GetEntityForwardVector(ped)
    local pos = GetEntityCoords(ped)
    local lookHeight = 0.55
    -- A location can override the default distance (Skøyenparken's seated
    -- ledge pose needs a wider shot to show the legs/hands, not just chest-up).
    local distance = Config.Locations[currentLocationIndex].camDistance or 1.85
    local camPos = pos + (forward * distance) + vector3(0.0, 0.0, lookHeight)
    local lookAt = pos + vector3(0.0, 0.0, lookHeight)
    SetCamCoord(cam, camPos.x, camPos.y, camPos.z)
    -- PointCamAtCoord aims once at a fixed world point and leaves the
    -- camera alone. The previous PointCamAtEntity(..., true) keeps
    -- re-tracking the ped's actual bone position every single frame --
    -- including whatever subtle sway the "stand" scenario's idle animation
    -- causes -- so the camera kept micro-adjusting/drifting even with the
    -- ped's root position frozen (round 10). A fixed look-at point is what
    -- actually keeps the camera still; it's only recomputed when this
    -- function is deliberately called again (switching character/gender/
    -- location), never on its own.
    PointCamAtCoord(cam, lookAt.x, lookAt.y, lookAt.z)
end

local function setupPreviewCam()
    if previewCam then return end
    previewCam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    SetCamFov(previewCam, 40.0)
    SetCamActive(previewCam, true)
    RenderScriptCams(true, false, 500, true, true)
    -- Near/far DOF distances re-tuned to match the wider chest-up framing
    -- (subject now sits ~1.85 units from the camera, not ~0.95) -- these
    -- were still set for the old tight face shot and would have blurred
    -- the ped itself rather than the background.
    SetCamUseShallowDofMode(previewCam, true)
    SetCamNearDof(previewCam, 1.0)
    SetCamFarDof(previewCam, 2.2)
    SetCamDofStrength(previewCam, 1.0)

    -- SetUseHiDof() has to be called every single frame for shallow DOF to
    -- actually render at full strength -- without it the background barely
    -- blurs regardless of the strength/near/far values above. Matches
    -- qbx_core's own reference preview camera (config/client/character.lua),
    -- which this resource's camera code hadn't carried over until now.
    local cam = previewCam
    CreateThread(function()
        while previewCam == cam and DoesCamExist(cam) do
            SetUseHiDof()
            Wait(0)
        end
    end)
end

local function destroyPreviewCam(keepScriptCam)
    if not previewCam then return end
    if not keepScriptCam then
        RenderScriptCams(false, false, 500, true, true)
    end
    -- Stripene i bakgrunnen i karaktervalget er spillets egen uskarphet
    -- (shallow DOF + SetUseHiDof på dette kameraet). Slås eksplisitt av her,
    -- så de aldri blir med videre inn i spillet.
    if DoesCamExist(previewCam) then
        SetCamUseShallowDofMode(previewCam, false)
        SetCamDofStrength(previewCam, 0.0)
    end
    DestroyCam(previewCam, true)
    previewCam = nil
    if not keepScriptCam then
        ClearFocus()
    end
end

local function stopStandLoop()
    standToken = standToken + 1
    local ped = PlayerPedId()
    if DoesEntityExist(ped) then
        ClearPedTasksImmediately(ped)
    end
end

-- Sitteplasser (f.eks. Skøyenparken: på kanten av skaterampen). Samme plass,
-- retning og kamera som før, men karakteren senkes med seatZOffset før
-- sitte-animasjonen starter, så den sitter på kanten og ikke i lufta.
-- Høyden kan finjusteres i spillet med /sittehoyde (se nederst i fila).
local seatZOverride = {} -- label -> offset satt med /sittehoyde (bare denne økta)

local function seatOffsetFor(location)
    local v = seatZOverride[location.label]
    if v ~= nil then return v end
    return location.seatZOffset or 0.0
end

local function seatPedAtLocation(location, scenario, token)
    local c = location.pedCoords
    local z = c.z + seatOffsetFor(location)
    local ped = getPlayerPed()
    ClearPedTasksImmediately(ped)
    SetEntityCoordsNoOffset(ped, c.x, c.y, z, false, false, false)
    SetEntityHeading(ped, c.w or 0.0)
    FreezeEntityPosition(ped, true)
    previewAnchor = vec4(c.x, c.y, z, c.w or 0.0)
    if token ~= standToken then return end
    TaskStartScenarioInPlace(ped, scenario, 0, true)
end

local function startStandLoop()
    standToken = standToken + 1
    local myToken = standToken
    local stands = Config.Locations[currentLocationIndex].stands or Config.Stands
    if #stands == 0 then return end

    -- A location with a single fixed pose (e.g. Skøyenparken's ledge sit)
    -- plays once and holds -- restarting the same scenario on a timer would
    -- just make it visibly reset/jump every few seconds for no reason.
    if #stands == 1 then
        local location = Config.Locations[currentLocationIndex]
        if location.seat then
            CreateThread(function() seatPedAtLocation(location, stands[1], myToken) end)
        else
            TaskStartScenarioInPlace(getPlayerPed(), stands[1], 0, true)
        end
        return
    end

    CreateThread(function()
        while myToken == standToken do
            local livePed = PlayerPedId()
            if not DoesEntityExist(livePed) then break end
            local scenario = stands[math.random(#stands)]
            TaskStartScenarioInPlace(livePed, scenario, 0, true)
            Wait(math.random(7000, 12000))
        end
    end)
end

local function teleportToLocation(index)
    local location = Config.Locations[index]
    if not location then return end
    currentLocationIndex = index
    placePedAt(location.pedCoords)
end

local function headingForward(heading)
    local rad = math.rad(heading or 0.0)
    return vector3(-math.sin(rad), math.cos(rad), 0.0)
end

local function snapPedToStand(coords)
    previewAnchor = coords
    local ped = getPlayerPed()
    SetEntityCoordsNoOffset(ped, coords.x, coords.y, coords.z, false, false, false)
    SetEntityHeading(ped, coords.w or 0.0)
    FreezeEntityPosition(ped, true)
end

local function shouldWalkInPreview()
    if not Config.PreviewWalkIn then return false end
    local location = Config.Locations[currentLocationIndex]
    -- Seated / custom-stand spots look wrong if the ped walks onto them.
    if location and location.stands then return false end
    return true
end

local function walkPedIntoPreview(token)
    local location = Config.Locations[currentLocationIndex]
    if not location then return end
    local stand = location.pedCoords
    local forward = headingForward(stand.w)
    local dist = Config.PreviewWalkInDistance or 2.9
    local start = vector3(stand.x - forward.x * dist, stand.y - forward.y * dist, stand.z)

    freezeEnforceActive = false
    local ped = getPlayerPed()
    ClearPedTasksImmediately(ped)
    SetEntityCoordsNoOffset(ped, start.x, start.y, start.z, false, false, false)
    SetEntityHeading(ped, stand.w or 0.0)
    FreezeEntityPosition(ped, false)
    SetEntityVisible(ped, true, false)

    TaskGoStraightToCoord(ped, stand.x, stand.y, stand.z, 1.2, 3500, stand.w or 0.0, 0.15)

    local deadline = GetGameTimer() + 3500
    while GetGameTimer() < deadline and token == previewSwitchToken do
        ped = PlayerPedId()
        local pos = GetEntityCoords(ped)
        if #(vector3(pos.x, pos.y, stand.z) - vector3(stand.x, stand.y, stand.z)) < 0.4 then
            break
        end
        Wait(0)
    end

    if token ~= previewSwitchToken then return end

    ClearPedTasksImmediately(getPlayerPed())
    snapPedToStand(stand)
    freezeEnforceActive = true
    ensurePreviewLoop()
    startStandLoop()
    if previewCam then pointCameraAtPed(previewCam) end
end

local function refreshPreview()
    if previewCam then pointCameraAtPed(previewCam) end
    startStandLoop()
end

---@param citizenId? string
local function switchPreviewCharacter(citizenId)
    previewSwitchToken = previewSwitchToken + 1
    local token = previewSwitchToken
    local walkIn = shouldWalkInPreview() and citizenId ~= nil

    local ped = getPlayerPed()
    SetEntityVisible(ped, false, false)
    previewPed(citizenId, token, findCharacterGender(currentCharacters, citizenId))
    if token ~= previewSwitchToken then return end

    if walkIn then
        walkPedIntoPreview(token)
        return
    end

    snapPedToStand(Config.Locations[currentLocationIndex].pedCoords)
    ped = getPlayerPed()
    FreezeEntityPosition(ped, true)
    SetEntityVisible(ped, true, false)
    refreshPreview()
end

-- Karakterinfo-stegene (bank og tutorial) etter karakterskaperen. Bare det
-- som er slått på og faktisk finnes, sendes til NUI-et; resten hoppes over.
local function bankChoiceForNui()
    local cfg = Config.BankChoice
    if not cfg or not cfg.Enabled then return { enabled = false } end

    local banks = {}
    for _, bank in ipairs(cfg.Banks or {}) do
        local perks = {}
        for _, perk in ipairs(bank.perks or {}) do
            if type(perk) == 'string' then
                perks[#perks + 1] = { label = perk }
            else
                perks[#perks + 1] = { icon = perk.icon, label = perk.label, value = perk.value }
            end
        end
        banks[#banks + 1] = {
            id = bank.id,
            label = bank.label,
            color = bank.color,
            logo = bank.logo,
            logoOnDark = bank.logoOnDark,
            fee = bank.fee,
            bonus = tonumber(bank.bonus) or 0,
            perks = perks,
        }
    end

    return {
        enabled = #banks > 0,
        allowLater = cfg.AllowLater ~= false,
        currency = cfg.Currency,
        banks = banks,
    }
end

local function tutorialChoiceAvailable()
    return Config.TutorialChoice ~= nil
        and Config.TutorialChoice.Enabled == true
        and GetResourceState('shift_tutorial') == 'started'
end

---@param characters? PlayerEntity[] already-fetched character list; re-fetched if omitted (e.g. after a delete)
---@param allowed? integer
---@param startScreen? table vis startskjermen først (bare ved første åpning)
local function sendCharacters(characters, allowed, startScreen)
    if not characters then
        characters, allowed = lib.callback.await('qbx_core:server:getCharacters', false)
    end
    currentCharacters = characters

    local slots = {}
    for i = 1, allowed do
        local c = characters[i]
        slots[i] = c and {
            citizenid = c.citizenid,
            firstname = c.charinfo.firstname,
            lastname = c.charinfo.lastname,
            birthdate = c.charinfo.birthdate,
            job = c.job and c.job.label or nil,
            exists = true
        } or { exists = false, slot = i }
    end

    SendNUIMessage({
        action = 'setCharacters',
        data = {
            characters = slots,
            lastCitizenId = getLastCharacterKvp(),
            locationLabel = Config.Locations[currentLocationIndex].label,
            enableCycleLocation = Config.EnableCycleLocation,
            previewWalkIn = Config.PreviewWalkIn ~= false,
            startScreen = startScreen,
        }
    })
end

---------------------------------------------------------------------------
-- Startskjerm («Trykk Enter for å starte»)
---------------------------------------------------------------------------
-- Vises over et eget kamera ut over byen, gjort uskarpt med spillets egen
-- skjermblur, før karaktervalget. Enter/klikk -> 'startPressed' under, som
-- toner over til forhåndsvisningskameraet.
local startCam
local startScreenShown = false

local function startScreenWanted()
    local cfg = Config.StartScreen
    if not cfg or not cfg.Enabled then return false end
    if cfg.OnlyFirstOpen ~= false and startScreenShown then return false end
    return true
end

local function beginStartScreen()
    local cfg = Config.StartScreen
    local cam = cfg.Camera
    if cam and cam.coords then
        local pos = cam.coords
        startCam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
        SetCamCoord(startCam, pos.x, pos.y, pos.z)
        if cam.lookAt then
            PointCamAtCoord(startCam, cam.lookAt.x, cam.lookAt.y, cam.lookAt.z)
        end
        SetCamFov(startCam, cam.fov or 50.0)
        if previewCam then SetCamActive(previewCam, false) end
        SetCamActive(startCam, true)
        RenderScriptCams(true, false, 0, true, true)

        -- Last inn byen rundt kameraet (vi står ikke der selv).
        SetFocusPosAndVel(pos.x, pos.y, pos.z, 0.0, 0.0, 0.0)
        if IsNewLoadSceneActive() then NewLoadSceneStop() end
        NewLoadSceneStartSphere(pos.x, pos.y, pos.z, 400.0, 0)
        local deadline = GetGameTimer() + (cfg.LoadTimeoutMs or 4000)
        while not IsNewLoadSceneLoaded() and GetGameTimer() < deadline do Wait(0) end
        NewLoadSceneStop()
        SetFocusPosAndVel(pos.x, pos.y, pos.z, 0.0, 0.0, 0.0)
    end
    if cfg.Blur ~= false then
        TriggerScreenblurFadeIn(0.0)
    end

    -- Eget klokkeslett på startskjermen, hvis satt (bare hos denne spilleren).
    -- Uten ClockHour brukes samme kveldslys som karaktervalget.
    clockHour = cfg.ClockHour or nil
    clockOverrideActive = true
    ensurePreviewLoop()

    -- Kameraet glir sakte fram og tilbake (Camera.drift meter over
    -- Camera.driftSeconds sekunder), så bildet bak tittelen lever.
    if startCam and cam and cam.lookAt and (cam.drift or 6.0) > 0 then
        local camRef = startCam
        local from = cam.coords
        local dir = cam.lookAt - from
        dir = dir / #dir
        local to = from + dir * (cam.drift or 6.0)
        local period = (cam.driftSeconds or 24.0) * 1000.0
        CreateThread(function()
            local t0 = GetGameTimer()
            while startCam == camRef and DoesCamExist(camRef) do
                local t = ((GetGameTimer() - t0) % (period * 2)) / period
                if t > 1.0 then t = 2.0 - t end
                local e = t * t * (3.0 - 2.0 * t)
                local p = from + (to - from) * e
                SetCamCoord(camRef, p.x, p.y, p.z)
                PointCamAtCoord(camRef, cam.lookAt.x, cam.lookAt.y, cam.lookAt.z)
                Wait(0)
            end
        end)
    end

    return {
        title = cfg.Title or 'Shift Rollespill',
        tagline = cfg.Tagline or '',
        version = cfg.Version or '',
        style = cfg.Style or 'center',
    }
end

local function endStartScreen()
    startScreenShown = true
    clockHour = nil -- tilbake til Config.PreviewClockHour i karaktervalget
    TriggerScreenblurFadeOut(0.0)
    if not startCam then return end

    DoScreenFadeOut(350)
    local deadline = GetGameTimer() + 2000
    while not IsScreenFadedOut() and GetGameTimer() < deadline do Wait(0) end

    SetCamActive(startCam, false)
    DestroyCam(startCam, true)
    startCam = nil
    if previewCam then
        SetCamActive(previewCam, true)
        RenderScriptCams(true, false, 0, true, true)
    end
    if previewAnchor then waitForScene(previewAnchor, 1500) end
    refreshPreview()

    DoScreenFadeIn(500)
end

RegisterNUICallback('startPressed', function(_, cb)
    endStartScreen()
    cb('ok')
end)

local function openCharacterSelect()
    -- NetworkIsSessionStarted() (checked by callers) doesn't guarantee the
    -- local player ped actually exists yet -- this function's own first
    -- SetPlayerModel call, further down via previewPed() (native
    -- 0x00A1CADD00108836), has been observed crashing the client when it
    -- lands before the ped is real. That guard used to live only in the
    -- initial-connect caller below; the qbx_core:client:playerLoggedOut
    -- handler (fired on every subsequent character switch, not just the
    -- first login) called straight into this function with no such wait,
    -- which is the far more common way to hit the race. Centralized here so
    -- every caller is covered instead of only the one that remembered to.
    local pedDeadline = GetGameTimer() + 8000
    while (not DoesEntityExist(PlayerPedId()) or not NetworkIsPlayerActive(PlayerId())) and GetGameTimer() < pedDeadline do
        Wait(0)
    end

    setPreviewBucket()
    characterSelectOpen = true
    characterSelectFocusGeneration = characterSelectFocusGeneration + 1
    local focusGeneration = characterSelectFocusGeneration
    TriggerEvent('shift_loading:charSelectProgress', 0.93)
    DisplayRadar(false)
    SetPlayerControl(cache.playerId, false, 0)

    -- Locked to a fixed hour/weather so every location/preview looks the
    -- same regardless of the server's real time-of-day/weather, instead of
    -- sometimes landing in near-total darkness or rain. The background
    -- threads above keep reapplying these every frame; both cleared in
    -- doSpawn() before the player actually appears in the world.
    clockOverrideActive = true
    ensurePreviewLoop()
    weatherOverrideActive = true
    ensurePreviewLoop()
    freezeEnforceActive = true
    ensurePreviewLoop()

    -- Clothing changes made while playing are saved to playerskins, but this
    -- cache lived for the whole client session -- logging out to character
    -- select showed (and spawned with) the outfit from the first fetch.
    previewDataCache = {}

    local characters, allowed = lib.callback.await('qbx_core:server:getCharacters', false)
    TriggerEvent('shift_loading:charSelectProgress', 0.96)
    prefetchPreviewData(characters)
    local firstId = pickDefaultCitizenId(characters)
    currentLocationIndex = math.random(#Config.Locations)

    -- Place first so collision starts loading at the preview spot, then
    -- apply the character model (SetPlayerModel resets the live ped to
    -- 0,0,0), then place the NEW ped. Teleporting only before the model
    -- change leaves the player at world origin with the UI on top.
    local ped = getPlayerPed()
    SetEntityVisible(ped, false, false)
    teleportToLocation(currentLocationIndex)
    previewPed(firstId, nil, findCharacterGender(characters, firstId))
    TriggerEvent('shift_loading:charSelectProgress', 0.98)
    teleportToLocation(currentLocationIndex)
    ped = getPlayerPed()
    FreezeEntityPosition(ped, true)
    Wait(100)
    SetEntityVisible(ped, true, false)

    setupPreviewCam()
    refreshPreview()

    local startScreen = startScreenWanted() and beginStartScreen() or nil

    -- Render underneath the loading screen without stealing its mouse input.
    sendCharacters(characters, allowed, startScreen)

    if not loadingScreenDismissed then
        -- Mark shift_loading finished BEFORE shutdown so playerSpawned cannot
        -- trigger a second teardown after the selector has acquired focus.
        TriggerEvent('shift_loading:charSelectReady')
        ShutdownLoadingScreen()
        ShutdownLoadingScreenNui()
        loadingScreenDismissed = true
        Wait(100)
    end

    -- Release any stale focus entry before giving this UI keyboard and mouse.
    SetNuiFocus(false, false)
    claimCharacterSelectFocus()
    SetCursorLocation(0.5, 0.5)

    -- Allow for asynchronous CEF teardown, but never reclaim focus for a
    -- closed selector or an earlier opening of the menu.
    for _, delay in ipairs({ 100, 250, 500, 1000 }) do
        SetTimeout(delay, function()
            if focusGeneration ~= characterSelectFocusGeneration then return end
            claimCharacterSelectFocus()
        end)
    end

    -- Fade back to visible now that the scene is actually ready -- if
    -- anything above silently failed, the player still sees the
    -- world/default view instead of being stuck on a black faded-out
    -- screen forever.
    DoScreenFadeIn(500)
    local fadeDeadline = GetGameTimer() + 3000
    while not IsScreenFadedIn() and GetGameTimer() < fadeDeadline do Wait(0) end
end

---@param pos? vector3|vector4|table
---@return vector4?
local function coordsFromPosition(pos)
    if not pos then return nil end
    local x, y, z = pos.x, pos.y, pos.z
    if type(x) ~= 'number' or type(y) ~= 'number' or type(z) ~= 'number' then return nil end
    if x == 0.0 and y == 0.0 and z == 0.0 then return nil end
    return vec4(x, y, z, pos.w or 0.0)
end

-- After loadCharacter, qbx_core has the character's saved `position` on
-- PlayerData. Fall back to the same field on the character-select list if
-- PlayerData hasn't synced yet.
---@return vector4?
local function getLastLocationCoords(citizenId)
    local playerData = exports.qbx_core:GetPlayerData()
    local fromPlayer = coordsFromPosition(playerData and playerData.position)
    if fromPlayer then return fromPlayer end

    for i = 1, #currentCharacters do
        local character = currentCharacters[i]
        if character and character.citizenid == citizenId then
            return coordsFromPosition(character.position)
        end
    end
end

local function smoothstep(t)
    t = math.min(math.max(t, 0.0), 1.0)
    return t * t * (3.0 - 2.0 * t)
end

local function easeOutCubic(t)
    t = math.min(math.max(t, 0.0), 1.0)
    local u = 1.0 - t
    return 1.0 - u * u * u
end

local function easeInOutCubic(t)
    t = math.min(math.max(t, 0.0), 1.0)
    if t < 0.5 then
        return 4.0 * t * t * t
    end
    local u = -2.0 * t + 2.0
    return 1.0 - (u * u * u) / 2.0
end

local function lerp(a, b, t)
    return a + (b - a) * t
end

local function lerpVec3(a, b, t)
    return vector3(
        lerp(a.x, b.x, t),
        lerp(a.y, b.y, t),
        lerp(a.z, b.z, t)
    )
end

-- Camera around the ped, relative to their heading. 0 offset = directly
-- behind (where the gameplay camera sits). Positive offset rotates toward
-- the ped's right so the intro can start on a 3/4 and ease to behind.
local function camAroundPed(ped, angleFromBehindDeg, radius, height)
    local pos = GetEntityCoords(ped)
    local camHeading = GetEntityHeading(ped) + 180.0 + (angleFromBehindDeg or 0.0)
    local rad = math.rad(camHeading)
    local camPos = vector3(
        pos.x - math.sin(rad) * radius,
        pos.y + math.cos(rad) * radius,
        pos.z + height
    )
    local lookAt = pos + vector3(0.0, 0.0, 0.48)
    return camPos, lookAt
end

local function beginCinematicVeil(fadeMs)
    SendNUIMessage({
        action = 'spawnIntroStart',
        data = { fadeMs = fadeMs }
    })
    if IsScreenFadedOut() then DoScreenFadeIn(0) end
    Wait(40)
    SendNUIMessage({ action = 'spawnIntroFade' })
end

local function endCinematic(spawnCam, returnMs)
    SetFollowPedCamViewMode(1)
    SetGameplayCamRelativeHeading(0.0)
    SetGameplayCamRelativePitch(-6.0, 1.0)

    local blend = returnMs or 1700
    RenderScriptCams(false, true, blend, true, true)
    local untilTime = GetGameTimer() + blend
    while GetGameTimer() < untilTime do
        DisableAllControlActions(0)
        HideHudAndRadarThisFrame()
        Wait(0)
    end

    if spawnCam and DoesCamExist(spawnCam) then DestroyCam(spawnCam, true) end
    ClearFocus()
    local ped = PlayerPedId()
    ClearPedTasks(ped)
    FreezeEntityPosition(ped, false)

    SendNUIMessage({ action = 'spawnIntroEnd' })
    DisplayHud(true)
    DisplayRadar(true)
    SetPlayerControl(cache.playerId, true, 0)
    -- Only now can the player actually move -- switch out of the isolated
    -- preview bucket at this exact moment, not before (not while the
    -- cinematic is still flying/dropping the camera in).
    clearPreviewBucket()
end

local function lockForCinematic()
    local ped = getPlayerPed()
    SetPlayerControl(cache.playerId, false, 0)
    DisplayRadar(false)
    DisplayHud(false)
    ClearPedTasksImmediately(ped)
    return ped
end

local function applyCamPose(cam, pos, lookAt, fov)
    SetCamCoord(cam, pos.x, pos.y, pos.z)
    PointCamAtCoord(cam, lookAt.x, lookAt.y, lookAt.z)
    if fov then SetCamFov(cam, fov) end
    SetFocusPosAndVel(lookAt.x, lookAt.y, lookAt.z, 0.0, 0.0, 0.0)
end

local function holdScriptCam(cam)
    DisableAllControlActions(0)
    HideHudAndRadarThisFrame()
    if cam and DoesCamExist(cam) then
        SetCamActive(cam, true)
        RenderScriptCams(true, false, 0, true, true)
    end
    if IsScreenFadedOut() then DoScreenFadeIn(0) end
end

-- Existing character (Spill): pitch to a top-down shot directly over the
-- character, rise straight up into the sky from there, arc across to
-- directly above the last location (one continuous curve, no stop/hover
-- halfway across the map), then drop in behind the player. Camera path is
-- continuous throughout (no jumps). The ped is moved to last location only
-- after the initial rise, so they do not vanish while the camera is still
-- on them.
---@param pedPos vector3 the previewed character's world position at the moment Spill was pressed
local function runExistingFlyoverIntro(spawnCoords, startCamPos, startLookAt, startFov, pedPos)
    local intro = Config.SpawnIntro
    if not intro or intro.Enabled == false then return end

    local fly = intro.Flyover or {}
    local ped = lockForCinematic()
    FreezeEntityPosition(ped, true)

    local spawnCam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    SetCamUseShallowDofMode(spawnCam, false)
    SetCamCoord(spawnCam, startCamPos.x, startCamPos.y, startCamPos.z)
    PointCamAtCoord(spawnCam, startLookAt.x, startLookAt.y, startLookAt.z)
    SetCamFov(spawnCam, startFov or fly.StartFov or 40.0)
    SetCamActive(spawnCam, true)
    RenderScriptCams(true, false, 0, true, true)
    destroyPreviewCam(true)

    local dest = vector3(spawnCoords.x, spawnCoords.y, spawnCoords.z)
    local overHeight = fly.OverHeight or 45.0
    local cruiseHeight = fly.CruiseHeight or 420.0
    local arriveHeight = fly.ArriveHeight or 58.0
    local arcBulge = fly.ArcBulge or 90.0
    local overMs = fly.OverMs or 900
    local riseMs = fly.RiseMs or 1100
    local descendMs = fly.DescendMs or 2800
    local startFovVal = startFov or fly.StartFov or 40.0
    local cruiseFov = fly.CruiseFov or 62.0
    local endFov = fly.EndFov or 50.0
    local behindRadius = fly.BehindRadius or 3.35
    local behindHeight = fly.BehindHeight or 0.72
    local msPerMeter = fly.TravelMsPerMeter or 1.85
    local minTravel = fly.MinTravelMs or 2400
    local maxTravel = fly.MaxTravelMs or 6800

    -- Directly above the character, looking straight down (90°) at them.
    local overPos = vector3(pedPos.x, pedPos.y, pedPos.z + overHeight)
    local overLook = pedPos
    -- Straight up from there, same spot, full cruise altitude.
    local highPos = vector3(pedPos.x, pedPos.y, pedPos.z + cruiseHeight)
    local destHigh = vector3(dest.x, dest.y, dest.z + arriveHeight)
    local destLook = dest + vector3(0.0, 0.0, 0.55)

    local function travelMs(from, to)
        local dist = #(from - to)
        return math.max(minTravel, math.min(maxTravel, math.floor(dist * msPerMeter)))
    end

    RequestCollisionAtCoord(dest.x, dest.y, dest.z)

    local spawnReady = false
    local function beginSpawnAtLastLocation()
        CreateThread(function()
            RequestCollisionAtCoord(dest.x, dest.y, dest.z)
            local spawnDone = false
            pcall(function()
                exports.spawnmanager:spawnPlayer({
                    x = spawnCoords.x,
                    y = spawnCoords.y,
                    z = spawnCoords.z,
                    heading = spawnCoords.w or 0.0
                }, function() spawnDone = true end)
            end)
            local deadline = GetGameTimer() + 8000
            while not spawnDone and GetGameTimer() < deadline do
                Wait(0)
            end
            -- Re-assert the saved outfit once the ped is at its real spawn.
            applySavedAppearance()
            local live = PlayerPedId()
            ClearPedTasksImmediately(live)
            SetEntityCoordsNoOffset(live, spawnCoords.x, spawnCoords.y, spawnCoords.z, false, false, false)
            SetEntityHeading(live, spawnCoords.w or 0.0)
            FreezeEntityPosition(live, true)
            SetPlayerControl(cache.playerId, false, 0)
            SetEntityVisible(live, true, false)
            -- Bucket switch happens later, in endCinematic(), once control
            -- is actually handed back -- not here, while the camera is
            -- still mid-flight/dropping in.
            spawnReady = true
        end)
    end

    local function tickCam(durationMs, poseFn, easeFn)
        local startedAt = GetGameTimer()
        while true do
            local elapsed = GetGameTimer() - startedAt
            local raw = math.min(1.0, elapsed / math.max(durationMs, 1))
            local t = easeFn and easeFn(raw) or smoothstep(raw)
            local pos, look, fov = poseFn(t)
            applyCamPose(spawnCam, pos, look, fov)
            holdScriptCam(spawnCam)
            if elapsed >= durationMs then break end
            Wait(0)
        end
    end

    local function holdPose(durationMs, pos, look, fov)
        local untilTime = GetGameTimer() + durationMs
        while GetGameTimer() < untilTime do
            applyCamPose(spawnCam, pos, look, fov)
            holdScriptCam(spawnCam)
            Wait(0)
        end
    end

    -- 1) Pitch to a top-down (90°) shot directly over the character.
    tickCam(overMs, function(t)
        local pos = lerpVec3(startCamPos, overPos, t)
        local look = lerpVec3(startLookAt, overLook, t)
        return pos, look, lerp(startFovVal, cruiseFov, t)
    end, easeInOutCubic)

    -- 2) Straight up from there into the sky, same spot, still looking down.
    tickCam(riseMs, function(t)
        return lerpVec3(overPos, highPos, t), overLook, cruiseFov
    end, easeInOutCubic)

    beginSpawnAtLastLocation()

    -- 3) One continuous arc across to directly above the last location --
    -- no stop/hover halfway across the map. ArcBulge bows the path upward
    -- at the midpoint so it reads as a curve, not a flat straight line.
    tickCam(travelMs(highPos, destHigh), function(t)
        local pos = lerpVec3(highPos, destHigh, t)
        pos = pos + vector3(0.0, 0.0, math.sin(t * math.pi) * arcBulge)
        local look = lerpVec3(overLook, destLook, t)
        RequestCollisionAtCoord(dest.x, dest.y, dest.z)
        return pos, look, lerp(cruiseFov, endFov, t * 0.45)
    end, easeInOutCubic)

    local hoverDeadline = GetGameTimer() + 6000
    while not spawnReady and GetGameTimer() < hoverDeadline do
        applyCamPose(spawnCam, destHigh, destLook, endFov)
        holdScriptCam(spawnCam)
        Wait(0)
    end

    ped = PlayerPedId()
    SetEntityCoordsNoOffset(ped, spawnCoords.x, spawnCoords.y, spawnCoords.z, false, false, false)
    SetEntityHeading(ped, spawnCoords.w or 0.0)
    FreezeEntityPosition(ped, true)
    SetEntityVisible(ped, true, false)
    Wait(0)

    holdPose(fly.HoverMs or 180, destHigh, destLook, endFov)

    -- 4) Drop from overhead to directly behind the player (never a side stop).
    tickCam(descendMs, function(t)
        ped = PlayerPedId()
        local behindPos, behindLook = camAroundPed(ped, 0.0, behindRadius, behindHeight)
        -- Pull slightly back while descending so the path is above -> behind,
        -- not above -> side of the ped.
        local mid = vector3(
            lerp(destHigh.x, behindPos.x, 0.35),
            lerp(destHigh.y, behindPos.y, 0.35),
            lerp(destHigh.z, behindPos.z, 0.55)
        )
        local pos
        if t < 0.55 then
            pos = lerpVec3(destHigh, mid, t / 0.55)
        else
            pos = lerpVec3(mid, behindPos, (t - 0.55) / 0.45)
        end
        local look = lerpVec3(destLook, behindLook, t)
        return pos, look, lerp(endFov, fly.EndFov or 50.0, t)
    end, easeOutCubic)

    local settleUntil = GetGameTimer() + 280
    while GetGameTimer() < settleUntil do
        ped = PlayerPedId()
        local behindPos, behindLook = camAroundPed(ped, 0.0, behindRadius, behindHeight)
        applyCamPose(spawnCam, behindPos, behindLook, endFov)
        holdScriptCam(spawnCam)
        Wait(0)
    end

    endCinematic(spawnCam, intro.ReturnToGameplayMs or 1400)
end

local function followWalkCamera(ped, cam, dist, height, side)
    local pos = GetEntityCoords(ped)
    local fwd = GetEntityForwardVector(ped)
    local right = vector3(-fwd.y, fwd.x, 0.0)
    local camPos = pos - (fwd * dist) + (right * side) + vector3(0.0, 0.0, height)
    local lookAt = pos + vector3(0.0, 0.0, 0.55)
    SetCamCoord(cam, camPos.x, camPos.y, camPos.z)
    PointCamAtCoord(cam, lookAt.x, lookAt.y, lookAt.z)
    SetFocusPosAndVel(lookAt.x, lookAt.y, lookAt.z, 0.0, 0.0, 0.0)
end

-- New character: walk from the airport start point to the spawn location
-- with a follow camera that eases onto the ped's back, then gameplay.
local function runNewCharacterWalkIntro(destCoords)
    local intro = Config.SpawnIntro
    if not intro or intro.Enabled == false then return end

    local start = Config.NewCharacterWalkStart or destCoords
    local dest = destCoords or Config.NewCharacterSpawnCoords
    local ped = lockForCinematic()

    FreezeEntityPosition(ped, false)
    SetEntityCoordsNoOffset(ped, start.x, start.y, start.z, false, false, false)
    SetEntityHeading(ped, start.w or dest.w or 0.0)
    SetEntityVisible(ped, true, false)

    local spawnCam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    SetCamFov(spawnCam, 44.0)
    local dist = intro.WalkCamDistance or 3.35
    local height = intro.WalkCamHeight or 1.05
    local side = intro.WalkCamSide or 0.55
    followWalkCamera(ped, spawnCam, dist + 0.6, height + 0.35, side + 0.45)
    SetCamActive(spawnCam, true)
    RenderScriptCams(true, false, 0, true, true)

    beginCinematicVeil(intro.FadeInMs or 900)

    local speed = intro.WalkSpeed or 1.05
    local timeout = intro.WalkTimeoutMs or 10000
    TaskFollowNavMeshToCoord(ped, dest.x, dest.y, dest.z, speed, timeout, 0.35, 0, dest.w or 0.0)

    local startedAt = GetGameTimer()
    while GetGameTimer() - startedAt < timeout do
        ped = PlayerPedId()
        DisableAllControlActions(0)
        HideHudAndRadarThisFrame()

        local t = smoothstep((GetGameTimer() - startedAt) / math.min(timeout, 4500))
        followWalkCamera(ped, spawnCam, lerp(dist + 0.55, dist, t), lerp(height + 0.3, height, t), lerp(side + 0.4, 0.05, t))

        local pos = GetEntityCoords(ped)
        if #(vector3(pos.x, pos.y, dest.z) - vector3(dest.x, dest.y, dest.z)) < 0.55 then
            break
        end
        Wait(0)
    end

    ped = PlayerPedId()
    ClearPedTasksImmediately(ped)
    SetEntityCoordsNoOffset(ped, dest.x, dest.y, dest.z, false, false, false)
    SetEntityHeading(ped, dest.w or 0.0)
    FreezeEntityPosition(ped, true)

    local settleUntil = GetGameTimer() + 450
    while GetGameTimer() < settleUntil do
        DisableAllControlActions(0)
        HideHudAndRadarThisFrame()
        followWalkCamera(PlayerPedId(), spawnCam, dist, height, 0.0)
        Wait(0)
    end

    endCinematic(spawnCam, intro.ReturnToGameplayMs or 1700)
end

local function restoreWorldAtmosphere()
    clockOverrideActive = false
    weatherOverrideActive = false
    NetworkClearClockTimeOverride()
    ClearOverrideWeather()
    ClearWeatherTypePersist()
end

-- Ny karakter: shift_tutorial spiller intro-filmen sin (byen, "SHIFT
-- ROLLESPILL") mens skjermen er svart, FØR gåturen fra flyplassen. Vi venter
-- til den sier fra at den er ferdig. Uten shift_tutorial skjer ingenting.
local function playTutorialIntro()
    if GetResourceState('shift_tutorial') ~= 'started' then return end

    -- Karaktervalgets egne vær-/klokkeløkker (forhåndsvisningen) må av, ellers
    -- krangler de med soloppgangen i filmen hvert bilde.
    clockOverrideActive = false
    weatherOverrideActive = false

    local done = false
    local handler = AddEventHandler('shift_tutorial:client:spawnIntroDone', function() done = true end)
    TriggerEvent('shift_tutorial:client:playSpawnIntro')

    local deadline = GetGameTimer() + 120000
    while not done and GetGameTimer() < deadline do Wait(0) end
    RemoveEventHandler(handler)
end

--- Laster flyplassen (start og mål for gåturen) ordentlig inn mens skjermen
--- er svart: hele området OG interiøret. waitForScene alene sjekker kollisjon
--- rundt spilleren, som fortsatt står ved karakterskaperen, og slutter derfor
--- å vente nesten med en gang. Da ser man gjennom vegger når bildet toner inn,
--- særlig etter intro-filmen som har lastet helt andre deler av byen.
local function preloadSpawnArea(coords, timeoutMs)
    if not coords then return end
    local deadline = GetGameTimer() + (timeoutMs or 6000)

    SetFocusPosAndVel(coords.x, coords.y, coords.z, 0.0, 0.0, 0.0)
    RequestCollisionAtCoord(coords.x, coords.y, coords.z)
    if IsNewLoadSceneActive() then NewLoadSceneStop() end
    NewLoadSceneStartSphere(coords.x, coords.y, coords.z, 80.0, 0)
    while not IsNewLoadSceneLoaded() and GetGameTimer() < deadline do Wait(0) end
    NewLoadSceneStop()

    local interior = GetInteriorAtCoords(coords.x, coords.y, coords.z)
    if interior ~= 0 then
        PinInteriorInMemory(interior)
        while not IsInteriorReady(interior) and GetGameTimer() < deadline do Wait(0) end
    end

    -- Litt ekstra tid til teksturer og detaljer.
    Wait(400)
end

---@param citizenId string
---@param overrideSpawnCoords? vector4 used for the brand-new-character flow (Config.NewCharacterSpawnCoords); existing characters spawn at last saved position
local function doSpawn(citizenId, overrideSpawnCoords)
    local isNewCharacter = overrideSpawnCoords ~= nil
    local spawnCoords = overrideSpawnCoords or getLastLocationCoords(citizenId) or Config.NewCharacterSpawnCoords
    local fly = Config.SpawnIntro and Config.SpawnIntro.Flyover
    local useFlyover = (not isNewCharacter)
        and Config.SpawnIntro
        and Config.SpawnIntro.Enabled ~= false
        and (not fly or fly.Enabled ~= false)

    local startCamPos, startLookAt, startFov, pedPos
    if useFlyover then
        pedPos = GetEntityCoords(PlayerPedId())
        startLookAt = pedPos + vector3(0.0, 0.0, 0.55)
        if previewCam and DoesCamExist(previewCam) then
            startCamPos = GetCamCoord(previewCam)
            startFov = GetCamFov(previewCam)
        else
            local fwd = GetEntityForwardVector(PlayerPedId())
            startCamPos = pedPos + (fwd * 1.85) + vector3(0.0, 0.0, 0.55)
            startFov = 40.0
        end
    end

    characterSelectOpen = false
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    SendNUIMessage({ action = 'close' })
    stopStandLoop()
    freezeEnforceActive = false
    previewAnchor = nil
    saveLastCharacterKvp(citizenId)

    SetPlayerControl(cache.playerId, false, 0)
    DisplayRadar(false)
    DisplayHud(false)

    if useFlyover then
        runExistingFlyoverIntro(spawnCoords, startCamPos, startLookAt, startFov, pedPos)
    else
        destroyPreviewCam()
        local introStart = (isNewCharacter and Config.NewCharacterWalkStart) or spawnCoords

        DoScreenFadeOut(350)
        local fadeOutDeadline = GetGameTimer() + 3000
        while not IsScreenFadedOut() and GetGameTimer() < fadeOutDeadline do Wait(0) end

        -- Intro-filmen fra shift_tutorial før gåturen (bare nye karakterer),
        -- og så flyplassen ordentlig lastet før vi toner inn ved døra.
        if isNewCharacter then
            playTutorialIntro()
            preloadSpawnArea(introStart, 6000)
            preloadSpawnArea(spawnCoords, 3000)
            SetFocusPosAndVel(introStart.x, introStart.y, introStart.z, 0.0, 0.0, 0.0)
        end

        FreezeEntityPosition(PlayerPedId(), true)

        waitForScene(introStart, 1200)
        if isNewCharacter then
            waitForScene(spawnCoords, 600)
        end

        local spawnDone = false
        pcall(function()
            exports.spawnmanager:spawnPlayer({
                x = introStart.x,
                y = introStart.y,
                z = introStart.z,
                heading = introStart.w or 0.0
            }, function() spawnDone = true end)
        end)

        local spawnDeadline = GetGameTimer() + 8000
        while not spawnDone and GetGameTimer() < spawnDeadline do Wait(0) end

        ClearPedTasksImmediately(PlayerPedId())
        FreezeEntityPosition(PlayerPedId(), true)
        SetPlayerControl(cache.playerId, false, 0)

        if Config.SpawnIntro and Config.SpawnIntro.Enabled ~= false and isNewCharacter then
            runNewCharacterWalkIntro(spawnCoords)
        else
            if IsScreenFadedOut() then DoScreenFadeIn(500) end
            FreezeEntityPosition(PlayerPedId(), false)
            SetPlayerControl(cache.playerId, true, 0)
            -- Only now can the player actually move -- switch out of the
            -- isolated preview bucket at this exact moment, not before.
            clearPreviewBucket()
            DisplayRadar(true)
            DisplayHud(true)
        end
    end

    restoreWorldAtmosphere()

    -- Ny karakter: la spilleren få et lite øyeblikk etter gåturen før HUD-en
    -- (og tutorialen i shift_tutorial) kommer fram.
    if isNewCharacter then
        Wait((Config.SpawnIntro and Config.SpawnIntro.HudDelayMs) or 1500)
    end

    TriggerServerEvent('QBCore:Server:OnPlayerLoaded')
    TriggerEvent('QBCore:Client:OnPlayerLoaded')
    -- Only now -- control is back and the cinematic is over.
    setHudSpawnHidden(false)

    if Config.Debug then
        CreateThread(function()
            Wait(2000)
            local actual = GetEntityCoords(cache.ped)
            print(('[shift_multikarakter] post-spawn check -- requested=(%.2f, %.2f, %.2f) actual=(%.2f, %.2f, %.2f) control=%s dead=%s ragdoll=%s WaveShield=%s'):format(
                spawnCoords.x, spawnCoords.y, spawnCoords.z,
                actual.x, actual.y, actual.z,
                tostring(IsPlayerControlOn(cache.playerId)),
                tostring(IsEntityDead(cache.ped)),
                tostring(IsPedRagdoll(cache.ped)),
                GetResourceState('WaveShield')
            ))
        end)
    end
end

RegisterNUICallback('cycleLocation', function(_, cb)
    if not Config.EnableCycleLocation then
        cb('disabled')
        return
    end

    local nextIndex = currentLocationIndex + 1
    if nextIndex > #Config.Locations then nextIndex = 1 end

    local ped = getPlayerPed()
    SetEntityVisible(ped, false, false)
    teleportToLocation(nextIndex)
    ped = getPlayerPed()
    FreezeEntityPosition(ped, true)
    Wait(100)
    SetEntityVisible(ped, true, false)
    refreshPreview()

    SendNUIMessage({ action = 'setLocationLabel', data = { locationLabel = Config.Locations[nextIndex].label } })
    cb('ok')
end)

RegisterNUICallback('previewCharacter', function(data, cb)
    switchPreviewCharacter(data and data.citizenid or nil)
    cb('ok')
end)

RegisterNUICallback('previewGender', function(data, cb)
    -- Same cancellation token as switchPreviewCharacter -- a gender click
    -- racing a character-slot click (or two gender clicks in a row) used to
    -- let both SetPlayerModel calls fire regardless of which one actually
    -- "won", which is one of the two conditions that reliably crashes the
    -- client on this native (see setPedModel's comment).
    previewSwitchToken = previewSwitchToken + 1
    local token = previewSwitchToken

    local ped = getPlayerPed()
    SetEntityVisible(ped, false, false)
    previewGenderPed(data and data.gender == 'female' and 'female' or 'male', token)
    if token ~= previewSwitchToken then
        cb('ok')
        return
    end

    placeAtCurrentPreviewLocation()
    ped = getPlayerPed()
    FreezeEntityPosition(ped, true)
    Wait(100)
    SetEntityVisible(ped, true, false)
    refreshPreview()
    cb('ok')
end)

---------------------------------------------------------------------------
-- Karakterinfo etter karakterskaperen: bank og tutorial
---------------------------------------------------------------------------
local setupAnswer

RegisterNUICallback('setupDone', function(data, cb)
    data = type(data) == 'table' and data or {}
    setupAnswer = {
        bank = type(data.bank) == 'string' and data.bank or nil,
        tutorial = data.tutorial == 'skip' and 'skip' or 'view',
    }
    cb('ok')
end)

--- Viser bank- og tutorialstegene, venter på svaret og lagrer det på
--- serveren. Returnerer når spilleren er ferdig (eller ingenting skal vises).
local function runCharacterSetup(handoffCam)
    local bankChoice = bankChoiceForNui()
    local tutorial = tutorialChoiceAvailable()

    local answer = {}
    if bankChoice.enabled or tutorial then
        setupAnswer = nil

        -- Bakgrunn: samme utsikt over byen som startskjermen, uskarp. Vi
        -- står fortsatt der karakterskaperen var, så spilleren fryses mens
        -- kameraet er et annet sted.
        local bg = Config.SetupBackground or {}
        local camCfg = bg.Camera or (Config.StartScreen and Config.StartScreen.Camera)
        local setupCam
        if bg.Enabled ~= false and camCfg and camCfg.coords then
            DoScreenFadeOut(250)
            local outDeadline = GetGameTimer() + 2000
            while not IsScreenFadedOut() and GetGameTimer() < outDeadline do Wait(0) end

            FreezeEntityPosition(PlayerPedId(), true)
            if handoffCam and DoesCamExist(handoffCam) then DestroyCam(handoffCam, false) end
            handoffCam = nil
            local pos = camCfg.coords
            setupCam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
            SetCamCoord(setupCam, pos.x, pos.y, pos.z)
            if camCfg.lookAt then PointCamAtCoord(setupCam, camCfg.lookAt.x, camCfg.lookAt.y, camCfg.lookAt.z) end
            SetCamFov(setupCam, camCfg.fov or 50.0)
            SetCamActive(setupCam, true)
            RenderScriptCams(true, false, 0, true, true)

            SetFocusPosAndVel(pos.x, pos.y, pos.z, 0.0, 0.0, 0.0)
            if IsNewLoadSceneActive() then NewLoadSceneStop() end
            NewLoadSceneStartSphere(pos.x, pos.y, pos.z, 400.0, 0)
            local loadDeadline = GetGameTimer() + 4000
            while not IsNewLoadSceneLoaded() and GetGameTimer() < loadDeadline do Wait(0) end
            NewLoadSceneStop()
            SetFocusPosAndVel(pos.x, pos.y, pos.z, 0.0, 0.0, 0.0)

            -- Kveldslys over byen, samme som karaktervalget.
            clockOverrideActive = true
            ensurePreviewLoop()
            weatherOverrideActive = true
            ensurePreviewLoop()
            if bg.Blur ~= false then TriggerScreenblurFadeIn(0.0) end
            DoScreenFadeIn(400)
        elseif bg.PedCamera ~= false then
            -- Menyen kommer foran karakteren: et kamera rett foran ham/henne,
            -- så karakteren står bak menyen og synes på sidene.
            local ped = PlayerPedId()
            FreezeEntityPosition(ped, true)
            ClearPedTasks(ped)
            local pos = GetEntityCoords(ped)
            local fwd = GetEntityForwardVector(ped)
            local dist = bg.PedCamDistance or 2.6
            local camPos = pos + (fwd * dist) + vector3(0.0, 0.0, bg.PedCamHeight or 0.35)
            setupCam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
            SetCamCoord(setupCam, camPos.x, camPos.y, camPos.z)
            PointCamAtCoord(setupCam, pos.x, pos.y, pos.z + 0.2)
            SetCamFov(setupCam, bg.PedCamFov or 50.0)
            if handoffCam and DoesCamExist(handoffCam) then
                -- Glir rett fra karakterskaperens kamera, uten å innom
                -- spillkameraet.
                SetCamActiveWithInterp(setupCam, handoffCam, 900, 1, 1)
                local oldCam = handoffCam
                handoffCam = nil
                SetTimeout(1000, function()
                    if DoesCamExist(oldCam) then DestroyCam(oldCam, false) end
                end)
            else
                SetCamActive(setupCam, true)
                RenderScriptCams(true, true, 600, true, true)
            end
        end

        SendNUIMessage({ action = 'showSetup', data = { bankChoice = bankChoice, tutorialChoice = tutorial } })
        SetNuiFocusKeepInput(false)
        SetNuiFocus(true, true)

        DisplayRadar(false)
        local deadline = GetGameTimer() + 30 * 60000
        while not setupAnswer and GetGameTimer() < deadline do
            DisableAllControlActions(0)
            HideHudAndRadarThisFrame()
            Wait(0)
        end
        answer = setupAnswer or {}

        -- Svart før UI-et forsvinner, så man ikke ser karakterskaper-stedet.
        DoScreenFadeOut(300)
        local fadeDeadline = GetGameTimer() + 2000
        while not IsScreenFadedOut() and GetGameTimer() < fadeDeadline do Wait(0) end
        SetNuiFocus(false, false)
        SendNUIMessage({ action = 'close' })

        TriggerScreenblurFadeOut(0.0)
        if setupCam then
            SetCamActive(setupCam, false)
            DestroyCam(setupCam, true)
            RenderScriptCams(false, false, 0, true, true)
            ClearFocus()
        end
    end

    -- Ingen meny (alt slått av): kameraet fra karakterskaperen må fortsatt
    -- bort, bak svart skjerm.
    if handoffCam and DoesCamExist(handoffCam) then
        DoScreenFadeOut(300)
        local fd = GetGameTimer() + 2000
        while not IsScreenFadedOut() and GetGameTimer() < fd do Wait(0) end
        DestroyCam(handoffCam, false)
        RenderScriptCams(false, false, 0, true, true)
    end

    local skipTutorial = tutorial and answer.tutorial == 'skip'
    local saved = lib.callback.await('shift_multikarakter:server:finishCreate', false, {
        bank = answer.bank,
        tutorial = skipTutorial and 'skip' or 'view',
    })
    if not saved then
        print('[shift_multikarakter] bank-/tutorialvalg ble ikke lagret for den nye karakteren')
    end
    if skipTutorial then
        -- shift_tutorial spør serveren allerede ved innlogging. Det svaret kan
        -- være fra før «hopp over» ble lagret, så si fra lokalt også.
        TriggerEvent('shift_tutorial:client:skipForNewCharacter')
    end
end

RegisterNUICallback('createCharacter', function(data, cb)
    if not data or not data.firstname or not data.lastname or not data.birthdate or not data.gender then
        cb('error')
        return
    end

    -- Not faded out here anymore -- an early, un-awaited DoScreenFadeOut(150)
    -- used to run before this DB round-trip, immediately followed (a couple
    -- lines later) by a second, properly-awaited fade-out right before the
    -- teleport. Calling DoScreenFadeOut twice in a row like that turned out
    -- unreliable ("ikke en svart skjerm" reported) -- one single, fully
    -- awaited fade-out (below, right before the teleport) is simpler and
    -- was already the one doing the real work.
    -- Serveren husker hvilke karakterer lisensen allerede har, så bankvalget
    -- og velkomstbonusen etter karakterskaperen bare godtas for en karakter
    -- som faktisk ble laget nå (se server/main.lua).
    local okBegin = lib.callback.await('shift_multikarakter:server:beginCreate', false)
    if not okBegin then
        cb('error')
        return
    end

    setHudSpawnHidden(true)
    local result = lib.callback.await('qbx_core:server:createCharacter', false, {
        firstname = data.firstname,
        lastname = data.lastname,
        nationality = data.nationality or 'Ukjent',
        gender = data.gender == 'male' and 0 or 1,
        birthdate = data.birthdate
    })

    if not result or not result.citizenid then
        setHudSpawnHidden(false)
        cb('error')
        return
    end

    cb('ok')

    -- qbx_core:server:createCharacter already logs the player in as part of
    -- creating the character (same Login() call loadCharacter uses). Going
    -- back to the select screen and clicking Spill would call loadCharacter
    -- a second time on an already-logged-in player, and qbx_core's own
    -- anti-cheat check (QBX.Players[source] already set) drops the player
    -- for "attempting to login twice". Route straight into appearance
    -- customization instead, matching qbx_core's own reference flow.
    destroyPreviewCam()
    stopStandLoop()
    characterSelectOpen = false
    SendNUIMessage({ action = 'close' })
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)

    -- Fade fully to black and hide the ped, teleport to the dedicated
    -- appearance-customization spot while nothing is visible, then fade
    -- back in once it's actually there -- instead of just revealing
    -- wherever the character-select preview happened to be standing.
    DoScreenFadeOut(500)
    local createFadeOutDeadline = GetGameTimer() + 3000
    while not IsScreenFadedOut() and GetGameTimer() < createFadeOutDeadline do Wait(0) end

    SetEntityVisible(PlayerPedId(), false, false)
    placePedAt(Config.NewCharacterAppearanceCoords)
    Wait(200)
    SetEntityVisible(PlayerPedId(), true, false)

    DoScreenFadeIn(500)
    local createFadeInDeadline = GetGameTimer() + 3000
    while not IsScreenFadedIn() and GetGameTimer() < createFadeInDeadline do Wait(0) end

    -- Deliberately NOT using illenium-appearance's own InitializeCharacter
    -- wrapper -- it changes the player to its own routing bucket and then
    -- resets it to bucket 0 (public) the instant appearance is confirmed,
    -- before the player has actually spawned. Calling its lower-level
    -- startPlayerCustomization export directly instead means our own
    -- preview bucket (set back in openCharacterSelect) stays active for
    -- the entire customization step, only cleared inside doSpawn() once
    -- the player is genuinely about to appear in the world.
    exports['illenium-appearance']:startPlayerCustomization(function(appearance, handoffCam)
        if appearance then
            TriggerServerEvent('illenium-appearance:server:saveAppearance', appearance)
        end
        CreateThread(function()
            -- Karakterinfo (bank og tutorial) kommer etter at karakteren er
            -- designet, rett før spilleren kommer inn i byen.
            runCharacterSetup(handoffCam)
            -- Brand-new characters have no last world position yet.
            doSpawn(result.citizenid, Config.NewCharacterSpawnCoords)
        end)
    end, {
        -- Gender/model was already locked in via our own Mann/Kvinne toggle
        -- on the create screen -- ped = false hides illenium-appearance's
        -- own model dropdown so it can't be changed again in here.
        ped = false,
        headBlend = true,
        faceFeatures = true,
        headOverlays = true,
        components = true,
        componentConfig = { masks = true, upperBody = true, lowerBody = true, bags = true, shoes = true, scarfAndChains = true, bodyArmor = true, shirts = true, decals = true, jackets = true },
        props = true,
        propConfig = { hats = true, glasses = true, ear = true, watches = true, bracelets = true },
        tattoos = true,
        enableExit = false,
        -- Kameraet glir rett over til bank-/tutorialmenyen i stedet for å gå
        -- tilbake til spillkameraet først (se illenium game/customization.lua).
        keepCamera = true,
    })
end)

RegisterNUICallback('deleteCharacter', function(data, cb)
    if not data or not data.citizenid then
        cb('error')
        return
    end

    TriggerServerEvent('qbx_core:server:deleteCharacter', data.citizenid)
    Wait(500)
    sendCharacters()

    -- sendCharacters() only updates the slot list/text -- the actual 3D
    -- preview ped was never told to switch, so it kept showing the just-
    -- deleted character's model/clothing even though the UI had already
    -- moved on to a different slot. Explicitly re-point the preview at
    -- whichever character the list now defaults to (same rule as opening
    -- character select), so what's shown always matches what's selected.
    switchPreviewCharacter(pickDefaultCitizenId(currentCharacters))
    cb('ok')
end)

RegisterNUICallback('playCharacter', function(data, cb)
    if not data or not data.citizenid then
        cb('error')
        return
    end

    if spawnInProgress then
        cb('busy')
        return
    end
    spawnInProgress = true

    -- Drop the UI and its focus immediately (the JS side already hid it)
    -- instead of waiting on the server-side character load first.
    cb('ok')
    SendNUIMessage({ action = 'close' })
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    setHudSpawnHidden(true)

    lib.callback.await('qbx_core:server:loadCharacter', false, data.citizenid)
    -- Saved outfit is fetched in parallel, never delaying the spawn start
    -- (the preview ped already wears it; this only corrects a stale one).
    CreateThread(function() applySavedAppearance(3000) end)
    doSpawn(data.citizenid)
    spawnInProgress = false
end)

RegisterNetEvent('qbx_core:client:playerLoggedOut', function()
    if GetInvokingResource() then return end
    openCharacterSelect()
end)

CreateThread(function()
    pcall(function() exports.spawnmanager:setAutoSpawn(false) end)
    while true do
        Wait(0)
        if NetworkIsSessionStarted() then
            pcall(function() exports.spawnmanager:setAutoSpawn(false) end)
            TriggerEvent('shift_loading:charSelectProgress', 0.92)

            -- The ped-existence wait now lives inside openCharacterSelect()
            -- itself (see its comment) so both this initial-connect path and
            -- the playerLoggedOut re-open path are covered. Small settle
            -- delay kept here on top of that for the very first open.
            Wait(250)
            openCharacterSelect()
            break
        end
    end
end)

-- Hjelpekommando for å flytte startskjermens kamera: se dit du vil ha
-- utsikten, skriv /startkamera, og lim inn linjene i Config.StartScreen.Camera.
RegisterCommand('startkamera', function()
    local pos = GetFinalRenderedCamCoord()
    local rot = GetFinalRenderedCamRot(2)
    local pitch, yaw = math.rad(rot.x), math.rad(rot.z)
    local dir = vector3(-math.sin(yaw) * math.cos(pitch), math.cos(yaw) * math.cos(pitch), math.sin(pitch))
    local look = pos + dir * 200.0
    local text = ('coords = vec3(%.1f, %.1f, %.1f),\nlookAt = vec3(%.1f, %.1f, %.1f),\nfov = %.1f,'):format(
        pos.x, pos.y, pos.z, look.x, look.y, look.z, GetFinalRenderedCamFov())
    print(text)
    pcall(function() lib.setClipboard(text) end)
    pcall(function()
        lib.notify({ title = 'Startkamera', description = 'Kopiert. Lim inn under Config.StartScreen.Camera.', type = 'success' })
    end)
end, false)

-- Finjuster sittehøyden på plassen som vises nå i karaktervalget:
--   /sittehoyde -0.1   (senk 10 cm)   /sittehoyde 0.05   (hev 5 cm)
-- Skriver ut verdien som skal stå som seatZOffset i shared/config.lua.
RegisterCommand('sittehoyde', function(_, args)
    local location = Config.Locations[currentLocationIndex]
    if not characterSelectOpen or not location or not location.seat then
        print('[shift_multikarakter] /sittehoyde virker bare i karaktervalget, på en sitteplass')
        return
    end
    local delta = tonumber(args[1] or '') or 0.0
    local value = seatOffsetFor(location) + delta
    seatZOverride[location.label] = value
    startStandLoop()
    local text = ('seatZOffset = %.2f'):format(value)
    print(('[shift_multikarakter] %s: %s'):format(location.label, text))
    pcall(function() lib.setClipboard(text) end)
    pcall(function()
        lib.notify({ title = location.label, description = text .. ' (kopiert)', type = 'inform' })
    end)
end, false)
