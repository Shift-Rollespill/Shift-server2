local previewCam
local currentLocationIndex = 1
local currentCharacters = {}
local standToken = 0
local clockOverrideActive = false
local weatherOverrideActive = false
local freezeEnforceActive = false

-- Picked ONCE per client session (resource start = join/rejoin, this only
-- ever runs once per connection) -- stays fixed for the whole session
-- regardless of what "Bytt utsikt" location gets previewed. nil (and
-- doSpawn() falls back to the current preview location) if
-- Config.SpawnLocations hasn't been filled in yet.
local sessionSpawnCoords = #Config.SpawnLocations > 0 and Config.SpawnLocations[math.random(#Config.SpawnLocations)] or nil

-- NetworkOverrideClockTime doesn't reliably "stick" against the game's own
-- continuously-ticking synced clock if only called once -- kept alive every
-- frame here, mirroring the SetUseHiDof pattern below, for as long as
-- character-select is active.
CreateThread(function()
    while true do
        if clockOverrideActive then
            NetworkOverrideClockTime(Config.PreviewClockHour, 0, 0)
        end
        Wait(0)
    end
end)

-- Same reasoning as the clock thread -- weather can drift/get re-synced
-- from the server otherwise. Active for the whole character-select +
-- appearance-customization experience, cleared in doSpawn() right before
-- the player actually appears in the world.
CreateThread(function()
    while true do
        if weatherOverrideActive then
            SetWeatherTypePersist(Config.PreviewWeather)
            SetWeatherTypeNow(Config.PreviewWeather)
        end
        Wait(0)
    end
end)

-- FreezeEntityPosition only fully holds if reasserted continuously -- a
-- one-time freeze call (round 10) stopped the ped visibly spinning/falling,
-- but didn't stop a slow positional creep over time (e.g. from whatever the
-- "stand" scenario animations do internally), which becomes visible now
-- that the camera itself no longer tracks the ped (round 12) to compensate
-- for it. Re-applied every frame instead, for as long as the ped is meant
-- to be standing still in the preview.
CreateThread(function()
    while true do
        if freezeEnforceActive and cache.ped and DoesEntityExist(cache.ped) then
            FreezeEntityPosition(cache.ped, true)
        end
        Wait(0)
    end
end)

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

local function setPreviewBucket()
    TriggerServerEvent('shift_multichar_simple:server:setPreviewBucket')
end

local function clearPreviewBucket()
    TriggerServerEvent('shift_multichar_simple:server:clearPreviewBucket')
end

-- A bare freemode ped set via SetPlayerModel with no component data applied
-- afterward can render invisible/broken -- always apply a real appearance
-- table (Config.DefaultAppearance, copied from qbx_core's own reference)
-- right after the model, the same way previewPed() below does for existing
-- characters via their saved clothing.
local function setPedModel(model, appearance)
    local ok = pcall(function()
        lib.requestModel(model, 10000)
        SetPlayerModel(cache.playerId, model)
        if appearance then
            exports['illenium-appearance']:setPedAppearance(PlayerPedId(), appearance)
        end
        SetModelAsNoLongerNeeded(model)
    end)
    if not ok then
        pcall(function()
            lib.requestModel(`mp_m_freemode_01`, 10000)
            SetPlayerModel(cache.playerId, `mp_m_freemode_01`)
            exports['illenium-appearance']:setPedAppearance(PlayerPedId(), Config.DefaultAppearance.male)
        end)
    end
end

-- Used whenever there's no real character to preview (empty slot / brand
-- new character) -- always the base male freemode model, not a random pick,
-- so the create screen's gender toggle has a predictable starting point.
local function randomPed()
    setPedModel(`mp_m_freemode_01`, Config.DefaultAppearance.male)
end

---@param gender 'male'|'female'
local function previewGenderPed(gender)
    local isFemale = gender == 'female'
    setPedModel(isFemale and `mp_f_freemode_01` or `mp_m_freemode_01`, isFemale and Config.DefaultAppearance.female or Config.DefaultAppearance.male)
end

---@param citizenId? string
local function previewPed(citizenId)
    if not citizenId then
        randomPed()
        return
    end

    local ok = pcall(function()
        local clothing, model = lib.callback.await('qbx_core:server:getPreviewPedData', false, citizenId)
        if model and clothing then
            lib.requestModel(model, 10000)
            SetPlayerModel(cache.playerId, model)
            exports['illenium-appearance']:setPedAppearance(PlayerPedId(), json.decode(clothing))
            SetModelAsNoLongerNeeded(model)
        else
            randomPed()
        end
    end)

    if not ok then randomPed() end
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
    local ped = cache.ped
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

local function destroyPreviewCam()
    if not previewCam then return end
    RenderScriptCams(false, false, 500, true, true)
    DestroyCam(previewCam, true)
    previewCam = nil
    ClearFocus()
end

local function stopStandLoop()
    standToken = standToken + 1
    if cache.ped and DoesEntityExist(cache.ped) then
        ClearPedTasksImmediately(cache.ped)
    end
end

local function startStandLoop()
    standToken = standToken + 1
    local myToken = standToken
    local stands = Config.Locations[currentLocationIndex].stands or Config.Stands

    -- A location with a single fixed pose (e.g. Skøyenparken's ledge sit)
    -- plays once and holds -- restarting the same scenario on a timer would
    -- just make it visibly reset/jump every few seconds for no reason.
    if #stands == 1 then
        TaskStartScenarioInPlace(cache.ped, stands[1], 0, true)
        return
    end

    CreateThread(function()
        while myToken == standToken and cache.ped == PlayerPedId() do
            local scenario = stands[math.random(#stands)]
            TaskStartScenarioInPlace(cache.ped, scenario, 0, true)
            Wait(math.random(7000, 12000))
        end
    end)
end

local function teleportToLocation(index)
    local location = Config.Locations[index]
    if not location then return end
    currentLocationIndex = index

    SetEntityCoords(cache.ped, location.pedCoords.x, location.pedCoords.y, location.pedCoords.z, false, false, false, false)
    SetEntityHeading(cache.ped, location.pedCoords.w)
    RequestCollisionAtCoord(location.pedCoords.x, location.pedCoords.y, location.pedCoords.z)
    -- Tells the streaming system to prioritize this spot regardless of the
    -- player's own network position -- cheap insurance against a camera
    -- that looks at world data that hasn't streamed in yet.
    SetFocusPosAndVel(location.pedCoords.x, location.pedCoords.y, location.pedCoords.z, 0.0, 0.0, 0.0)

    -- A stronger, more explicit streaming hint than the two calls above --
    -- tells the engine to actively prioritize loading full-detail
    -- textures/geometry around this exact point right now, not just
    -- collision. Addresses reported texture pop-in/blurriness that
    -- RequestCollisionAtCoord alone (collision geometry only, not texture
    -- LOD) doesn't cover. Capped with a timeout so a slow connection can't
    -- hang the whole preview.
    NewLoadSceneStart(location.pedCoords.x, location.pedCoords.y, location.pedCoords.z, location.pedCoords.x, location.pedCoords.y, location.pedCoords.z, 20.0, 0)
    local loadSceneDeadline = GetGameTimer() + 2000
    while IsNewLoadSceneActive() and GetGameTimer() < loadSceneDeadline do Wait(0) end
end

local function refreshPreview()
    if previewCam then pointCameraAtPed(previewCam) end
    startStandLoop()
end

---@param citizenId? string
local function switchPreviewCharacter(citizenId)
    SetEntityVisible(cache.ped, false, false)
    previewPed(citizenId)
    FreezeEntityPosition(cache.ped, true)
    Wait(100)
    SetEntityVisible(cache.ped, true, false)
    refreshPreview()
end

local function sendCharacters()
    local characters, allowed = lib.callback.await('qbx_core:server:getCharacters', false)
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
            tebexUrl = Config.TebexUrl
        }
    })
end

local function openCharacterSelect()
    setPreviewBucket()
    DisplayRadar(false)
    SetPlayerControl(cache.playerId, false, 0)

    -- Locked to a fixed hour/weather so every location/preview looks the
    -- same regardless of the server's real time-of-day/weather, instead of
    -- sometimes landing in near-total darkness or rain. The background
    -- threads above keep reapplying these every frame; both cleared in
    -- doSpawn() before the player actually appears in the world.
    clockOverrideActive = true
    weatherOverrideActive = true
    freezeEnforceActive = true

    local characters = lib.callback.await('qbx_core:server:getCharacters', false)
    local firstId = pickDefaultCitizenId(characters)

    SetEntityVisible(cache.ped, false, false)
    previewPed(firstId)
    teleportToLocation(1)
    -- SetPlayerModel (inside previewPed/randomPed) swaps to a brand new ped
    -- entity, so freezing has to happen AFTER the model is set, not before
    -- -- freezing the old ped here would have no effect on the new one.
    -- Without this the ped is subject to normal physics (gravity settling,
    -- balance micro-adjustments) and visibly drifts/rotates, which the
    -- camera then appears to follow since it tracks the ped every frame.
    -- The freezeEnforceActive thread above takes over holding this from
    -- here on, every frame, not just this one-time call.
    FreezeEntityPosition(cache.ped, true)
    Wait(100)
    SetEntityVisible(cache.ped, true, false)

    setupPreviewCam()
    refreshPreview()

    -- Everything above (character fetch, model/appearance streaming,
    -- teleport, camera setup) happens BEFORE the loading screen is
    -- dismissed, not after -- previously the loading screen was torn down
    -- first and all of this ran live in front of the player, which is what
    -- made it look slow. Retried a few times over ~1.5s -- cheap, safe,
    -- no-op once already dismissed. A single unretried call can silently
    -- race shift_loading's own NUI frame init.
    for _ = 1, 6 do
        ShutdownLoadingScreen()
        ShutdownLoadingScreenNui()
        Wait(250)
    end

    -- Fade back to visible now that the scene is actually ready -- if
    -- anything above silently failed, the player still sees the
    -- world/default view instead of being stuck on a black faded-out
    -- screen forever.
    DoScreenFadeIn(500)
    local fadeDeadline = GetGameTimer() + 3000
    while not IsScreenFadedIn() and GetGameTimer() < fadeDeadline do Wait(0) end

    SetNuiFocus(true, true)
    sendCharacters()
end

---@param citizenId string
---@param overrideSpawnCoords? vector4 used for the brand-new-character flow (Config.NewCharacterSpawnCoords); defaults to the session-fixed spawn point for existing characters played via Spill
local function doSpawn(citizenId, overrideSpawnCoords)
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    destroyPreviewCam()
    stopStandLoop()
    clockOverrideActive = false
    weatherOverrideActive = false
    freezeEnforceActive = false
    NetworkClearClockTimeOverride()
    ClearOverrideWeather()
    ClearWeatherTypePersist()
    saveLastCharacterKvp(citizenId)

    -- Spawns at the fixed per-session location (Config.SpawnLocations,
    -- picked once at the top of this file) if one was configured, unless an
    -- explicit override was passed in (the brand-new-character flow always
    -- uses Config.NewCharacterSpawnCoords instead). "Bytt utsikt" only ever
    -- changes what's previewed, never where you actually end up. Falls back
    -- to whichever preview location is currently active if that list is
    -- still empty. Deliberately not a character's saved `position` -- stale/
    -- bad data from long before this resource existed is a real, concrete
    -- way to end up wedged in geometry or falling forever after spawning,
    -- reading as "can't move" even though control genuinely is enabled.
    local spawnCoords = overrideSpawnCoords or sessionSpawnCoords or Config.DefaultLocation.pedCoords

    DoScreenFadeOut(500)
    local fadeOutDeadline = GetGameTimer() + 3000
    while not IsScreenFadedOut() and GetGameTimer() < fadeOutDeadline do Wait(0) end

    FreezeEntityPosition(cache.ped, false)
    SetPlayerControl(cache.playerId, true, 0)

    -- Same stronger streaming hint teleportToLocation() already uses for
    -- the character-select preview spots -- the actual spawn point (Config.
    -- SpawnLocations / Config.NewCharacterSpawnCoords) never gets this
    -- treatment otherwise, since spawnmanager's own RequestCollisionAtCoord
    -- only covers collision, not full texture LOD. Addresses "texture loss
    -- og faller igjennom bakken" specifically reported at a brand-new
    -- location that's never been pre-streamed by anything before this exact
    -- moment (unlike existing-character spawns, which reuse a Bytt-utsikt
    -- spot the preview was likely already standing at moments earlier).
    RequestCollisionAtCoord(spawnCoords.x, spawnCoords.y, spawnCoords.z)
    SetFocusPosAndVel(spawnCoords.x, spawnCoords.y, spawnCoords.z, 0.0, 0.0, 0.0)
    NewLoadSceneStart(spawnCoords.x, spawnCoords.y, spawnCoords.z, spawnCoords.x, spawnCoords.y, spawnCoords.z, 20.0, 0)
    local spawnLoadSceneDeadline = GetGameTimer() + 2000
    while IsNewLoadSceneActive() and GetGameTimer() < spawnLoadSceneDeadline do Wait(0) end

    -- spawnmanager's spawnPlayer is async -- wait for its own completion
    -- callback (with a timeout guard) instead of assuming it already
    -- finished, then unconditionally fade back in as a fallback. Without
    -- this, a silent failure inside spawnmanager could leave the screen
    -- stuck black even after a successful spawn.
    local spawnDone = false
    pcall(function()
        exports.spawnmanager:spawnPlayer({
            x = spawnCoords.x,
            y = spawnCoords.y,
            z = spawnCoords.z,
            heading = spawnCoords.w or 0.0
        }, function() spawnDone = true end)
    end)

    local spawnDeadline = GetGameTimer() + 8000
    while not spawnDone and GetGameTimer() < spawnDeadline do Wait(0) end

    if IsScreenFadedOut() then DoScreenFadeIn(500) end

    -- Re-asserted here, after the spawn/resurrect, not just before it.
    -- stopStandLoop()'s ClearPedTasksImmediately at the top of this function
    -- runs BEFORE NetworkResurrectLocalPlayer (inside spawnmanager) -- a
    -- leftover "stand" scenario task (especially a seated one, like
    -- Skøyenparken's WORLD_HUMAN_SEAT_LEDGE) can survive the resurrect and
    -- leave the player unable to move afterward even with control
    -- nominally enabled. Clearing tasks and re-enabling control again here,
    -- after everything else has settled, guards against that.
    ClearPedTasksImmediately(cache.ped)
    FreezeEntityPosition(cache.ped, false)
    SetPlayerControl(cache.playerId, true, 0)

    clearPreviewBucket()
    DisplayRadar(true)
    TriggerServerEvent('QBCore:Server:OnPlayerLoaded')
    TriggerEvent('QBCore:Client:OnPlayerLoaded')

    -- Diagnostic, not a fix -- "spawns at 0,0,0" persists despite spawnCoords
    -- now coming exclusively from hardcoded, non-zero Config vectors (no
    -- code path in this file can produce a zero vector here), which means
    -- either something OTHER than this resource is repositioning the
    -- player after a correct spawn, or the requested coords themselves
    -- aren't what's expected for a reason not yet found. Prints BOTH what
    -- was actually requested (spawnCoords) and where the ped genuinely
    -- ended up (GetEntityCoords) ~2s after spawn, so this can finally be
    -- answered with real data instead of guessed again -- if these two
    -- disagree, something else is moving the player after the fact; if
    -- spawnCoords itself already reads (0,0,0), the bug is upstream of
    -- this function entirely. Also includes WaveShield's state (a known,
    -- previously-confirmed troublemaker on this exact server).
    CreateThread(function()
        Wait(2000)
        local actual = GetEntityCoords(cache.ped)
        print(('[shift_multichar_simple] post-spawn check -- requested=(%.2f, %.2f, %.2f) actual=(%.2f, %.2f, %.2f) control=%s dead=%s ragdoll=%s WaveShield=%s'):format(
            spawnCoords.x, spawnCoords.y, spawnCoords.z,
            actual.x, actual.y, actual.z,
            tostring(IsPlayerControlOn(cache.playerId)),
            tostring(IsEntityDead(cache.ped)),
            tostring(IsPedRagdoll(cache.ped)),
            GetResourceState('WaveShield')
        ))
    end)
end

RegisterNUICallback('cycleLocation', function(_, cb)
    if not Config.EnableCycleLocation then
        cb('disabled')
        return
    end

    local nextIndex = currentLocationIndex + 1
    if nextIndex > #Config.Locations then nextIndex = 1 end

    SetEntityVisible(cache.ped, false, false)
    teleportToLocation(nextIndex)
    FreezeEntityPosition(cache.ped, true)
    Wait(100)
    SetEntityVisible(cache.ped, true, false)
    refreshPreview()

    SendNUIMessage({ action = 'setLocationLabel', data = { locationLabel = Config.Locations[nextIndex].label } })
    cb('ok')
end)

RegisterNUICallback('previewCharacter', function(data, cb)
    switchPreviewCharacter(data and data.citizenid or nil)
    cb('ok')
end)

RegisterNUICallback('previewGender', function(data, cb)
    SetEntityVisible(cache.ped, false, false)
    previewGenderPed(data and data.gender == 'female' and 'female' or 'male')
    FreezeEntityPosition(cache.ped, true)
    Wait(100)
    SetEntityVisible(cache.ped, true, false)
    refreshPreview()
    cb('ok')
end)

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
    local result = lib.callback.await('qbx_core:server:createCharacter', false, {
        firstname = data.firstname,
        lastname = data.lastname,
        nationality = data.nationality or 'Ukjent',
        gender = data.gender == 'male' and 0 or 1,
        birthdate = data.birthdate
    })

    if not result or not result.citizenid then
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
    SendNUIMessage({ action = 'close' })
    SetNuiFocus(false, false)

    -- Fade fully to black and hide the ped, teleport to the dedicated
    -- appearance-customization spot while nothing is visible, then fade
    -- back in once it's actually there -- instead of just revealing
    -- wherever the character-select preview happened to be standing.
    DoScreenFadeOut(500)
    local createFadeOutDeadline = GetGameTimer() + 3000
    while not IsScreenFadedOut() and GetGameTimer() < createFadeOutDeadline do Wait(0) end

    SetEntityVisible(cache.ped, false, false)
    local appearanceCoords = Config.NewCharacterAppearanceCoords
    SetEntityCoords(cache.ped, appearanceCoords.x, appearanceCoords.y, appearanceCoords.z, false, false, false, false)
    SetEntityHeading(cache.ped, appearanceCoords.w)
    RequestCollisionAtCoord(appearanceCoords.x, appearanceCoords.y, appearanceCoords.z)
    SetFocusPosAndVel(appearanceCoords.x, appearanceCoords.y, appearanceCoords.z, 0.0, 0.0, 0.0)
    -- Same stronger streaming hint used everywhere else a ped teleports in
    -- this resource -- this specific spot is never pre-visited by anything
    -- before this exact moment, same texture-loss risk class as the actual
    -- spawn point.
    NewLoadSceneStart(appearanceCoords.x, appearanceCoords.y, appearanceCoords.z, appearanceCoords.x, appearanceCoords.y, appearanceCoords.z, 20.0, 0)
    local appearanceLoadSceneDeadline = GetGameTimer() + 2000
    while IsNewLoadSceneActive() and GetGameTimer() < appearanceLoadSceneDeadline do Wait(0) end
    FreezeEntityPosition(cache.ped, true)
    Wait(200)
    SetEntityVisible(cache.ped, true, false)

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
    exports['illenium-appearance']:startPlayerCustomization(function(appearance)
        if appearance then
            TriggerServerEvent('illenium-appearance:server:saveAppearance', appearance)
        end
        -- The dedicated new-character spawn point, not the random
        -- session-fixed one (that's only for existing characters played
        -- via Spill) -- doSpawn() already does the black-fade-out ->
        -- teleport -> spawn -> fade-in -> clear-bucket sequence for any
        -- spawn, so passing this override is the only change needed here.
        doSpawn(result.citizenid, Config.NewCharacterSpawnCoords)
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

    lib.callback.await('qbx_core:server:loadCharacter', false, data.citizenid)
    cb('ok')
    doSpawn(data.citizenid)
end)

RegisterNetEvent('qbx_core:client:playerLoggedOut', function()
    if GetInvokingResource() then return end
    openCharacterSelect()
end)

CreateThread(function()
    while true do
        Wait(0)
        if NetworkIsSessionStarted() then
            pcall(function() exports.spawnmanager:setAutoSpawn(false) end)
            Wait(250)
            openCharacterSelect()
            break
        end
    end
end)
