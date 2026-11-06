local active = false      -- kjører tutorialen nå?
local stepIndex = 0
local hasFocus = false    -- har vi NUI-fokus akkurat nå?
local uiVisible = false   -- står panelet framme (skjules mens pausemenyen er åpen)
local reopenPrompt = false -- inventaret ble lukket midt i inventarstegene
local mapOpening = false  -- vi har nettopp åpnet kartet fra navigasjonssteget
local replay = false      -- startet med /tutorial (tutorialen er allerede fullført)

local nextPhoneCheck = 0  -- når vi neste gang sjekker om spilleren har telefon
local nextCloseCheck = 0  -- når vi neste gang lukker inventar/telefon i infosteg
local FOCUS_TYPES = { info = true, map = true, finish = true }

local function debug(...)
    if Config.Debug then print('[shift_tutorial]', ...) end
end

---------------------------------------------------------------------------
-- Tasteoppslag (samme metode som shift_vehiclehints)
---------------------------------------------------------------------------

local registered = {}

local function refreshCommands()
    registered = {}
    for _, command in pairs(GetRegisteredCommands()) do
        registered[command.name] = true
    end
end

---@param raw string?
---@return string?
local function cleanButton(raw)
    if type(raw) ~= 'string' or #raw < 3 then return nil end
    -- "t_X" er en vanlig tast med tekst. Spesialtaster (TAB, ESC, mus osv.)
    -- kommer som "b_1004" o.l., en ikon-kode som ikke kan vises som tekst.
    -- Da bruker vi reservetasten fra config i stedet.
    if raw:sub(1, 2) ~= 't_' then return nil end
    local key = raw:sub(3):gsub('^%s+', ''):gsub('%s+$', '')
    if key == '' or #key > 12 then return nil end
    return key
end

---@param name string
---@return string?
local function keyForCommand(name)
    if not registered[name] then return nil end
    return cleanButton(GetControlInstructionalButton(0, joaat(name) | 0x80000000, true))
end

---@param def table
---@return string
local function resolveKey(def)
    if not def then return '?' end

    if def.control then
        local key = cleanButton(GetControlInstructionalButton(0, def.control, true))
        if key then return key end
    end

    for _, name in ipairs(def.commands or {}) do
        local key = keyForCommand(name)
        if key then return key end
    end

    return def.key or '?'
end

local keys = {}

local function resolveAllKeys()
    refreshCommands()
    for name, def in pairs(Config.Keys) do
        keys[name] = resolveKey(def)
        debug(('tast %-10s -> %s'):format(name, keys[name]))
    end
end

---------------------------------------------------------------------------
-- Tilstand i andre ressurser
---------------------------------------------------------------------------

local function inventoryOpen()
    return LocalPlayer.state.invOpen == true
end

--- Hvilken telefon som kjører: shift_telefon foretrekkes, lb-phone som reserve.
---@return string?
local function phoneResource()
    if GetResourceState('shift_telefon') == 'started' then return 'shift_telefon' end
    if GetResourceState('lb-phone') == 'started' then return 'lb-phone' end
    return nil
end

-- phoneOpen() spørres hvert bilde i telefonstegene. Svaret mellomlagres i
-- 150 ms, så vi ikke kaller exports og state bags hvert eneste bilde.
local phoneOpenCache, phoneOpenUntil = false, 0

local function phoneOpenUncached()
    local res = phoneResource()
    if res == 'shift_telefon' then
        -- shift_telefon setter denne selv når telefonen åpnes/lukkes.
        if LocalPlayer.state.telefonOpen == true then return true end
        local ok, open = pcall(function() return exports.shift_telefon:IsOpen() end)
        return ok and open == true
    elseif res == 'lb-phone' then
        local ok, open = pcall(function() return exports['lb-phone']:IsOpen() end)
        return ok and open == true
    end
    return false
end

local function phoneOpen()
    local now = GetGameTimer()
    if now >= phoneOpenUntil then
        phoneOpenCache = phoneOpenUncached()
        phoneOpenUntil = now + 150
    end
    return phoneOpenCache
end

--- shift_telefon åpner seg bare hvis du har telefon-gjenstanden på deg.
local function hasPhoneItem()
    if not phoneResource() then return false end
    if not Config.PhoneItem then return true end
    local ok, count = pcall(function() return exports.ox_inventory:Search('count', Config.PhoneItem) end)
    if not ok then return true end -- vet ikke: ikke hopp over
    return (tonumber(count) or 0) > 0
end

local function closeInventory()
    if inventoryOpen() then
        pcall(function() exports.ox_inventory:closeInventory() end)
    end
end

local function closePhone()
    if not phoneOpen() then return end
    if phoneResource() == 'shift_telefon' then
        pcall(function() exports.shift_telefon:Close() end)
    else
        pcall(function() exports['lb-phone']:ToggleOpen(false) end)
    end
end

local function pauseMenuOpen()
    return IsPauseMenuActive() or GetPauseMenuState() ~= 0
end

---------------------------------------------------------------------------
-- Skjermplassering for minimapet (samme formel som shift_hud/client/utils.lua)
---------------------------------------------------------------------------

local function minimapRect()
    local resX, resY = GetActiveScreenResolution()
    local aspect = GetAspectRatio(false)
    if not aspect or aspect <= 0 then aspect = resX / math.max(resY, 1) end

    local safe = math.max(0.8, math.min(GetSafeZoneSize(), 1.0))
    local safeInset = (1.0 - safe) / 2.0
    local height = 0.2 * safe
    local width = height / aspect

    return {
        left = 1.0 - safeInset - 0.01875 * safe - width,
        top = safeInset + 0.0625 * safe,
        width = width,
        height = height,
    }
end

---------------------------------------------------------------------------
-- NUI
---------------------------------------------------------------------------

local function setFocus(state)
    if hasFocus == state then return end
    hasFocus = state
    SetNuiFocus(state, state)
    SetNuiFocusKeepInput(false)
end

--- Bytter {inventory} osv. med [[F2]], som NUI tegner som en tastebrikke.
---@param text string
---@return string
local function fillKeys(text)
    return (text:gsub('{(%w+)}', function(name)
        return keys[name] and ('[[%s]]'):format(keys[name]) or ('{' .. name .. '}')
    end))
end

---@param step table
---@return string?
local function buttonKey(step)
    if step.key then return step.key end
    if step.type == 'openInv' then return keys.inventory end
    if step.type == 'openPhone' or step.type == 'inPhone' then return keys.phone end
    return nil
end

local function sendStep()
    local step = Config.Steps[stepIndex]
    if not step then return end

    local payload = {
        index = stepIndex,
        total = #Config.Steps,
        type = step.type,
        title = step.title,
        text = fillKeys(step.text or ''),
        button = step.button,
        key = buttonKey(step),
        position = step.position or 'center',
        highlight = step.highlight,
        mapKey = Config.MapKey,
        allowSkip = Config.AllowSkip == true,
        interactive = FOCUS_TYPES[step.type] == true,
    }

    if step.highlight == 'minimap' then
        payload.rect = minimapRect()
        -- Firkantet ramme rundt kartet og gatenavnene under det (ikke sirkel).
        payload.mapFrame = true
    elseif step.highlight and Config.Highlights[step.highlight] then
        payload.css = Config.Highlights[step.highlight]
        payload.round = Config.Highlights[step.highlight].round == true
    end

    -- Navigasjonssteget står ved siden av minimapet.
    if payload.position == 'map' then
        payload.mapRect = payload.rect or minimapRect()
    end

    if reopenPrompt then
        payload.type = 'openInv'
        payload.title = Config.Steps[stepIndex].title
        payload.text = 'Inventaret ble lukket. Åpne lommene igjen for å fortsette.'
        payload.button = 'for å åpne lommene'
        payload.key = keys.inventory
        payload.position = 'center'
        payload.highlight = nil
        payload.interactive = false
    end

    SendNUIMessage({ action = 'show', step = payload })
    uiVisible = true
    debug(('steg %d/%d: %s'):format(stepIndex, #Config.Steps, step.title))
end

local function stopTutorial(completed, skipped)
    if not active then return end
    active = false
    reopenPrompt = false
    mapOpening = false
    setFocus(false)
    SendNUIMessage({ action = 'hide' })
    uiVisible = false

    if completed and not replay then
        TriggerServerEvent('shift_tutorial:server:complete', skipped == true)
    end
    replay = false

end

local function goTo(index)
    if index > #Config.Steps then
        stopTutorial(true)
        return
    end

    stepIndex = index
    reopenPrompt = false

    sendStep()
end

local function nextStep()
    goTo(stepIndex + 1)
end

local function currentType()
    local step = Config.Steps[stepIndex]
    return step and step.type
end

---------------------------------------------------------------------------
-- NUI-callbacks
---------------------------------------------------------------------------

RegisterNUICallback('next', function(data, cb)
    cb('ok')
    if not active or reopenPrompt then return end
    -- Bare steg der vi selv har fokus kan gå videre fra NUI, og bare hvis
    -- klikket gjelder steget som faktisk vises (unngår dobbeltklikk-hopp).
    if data and data.index ~= stepIndex then return end
    if FOCUS_TYPES[currentType()] and currentType() ~= 'finish' then
        nextStep()
    end
end)

RegisterNUICallback('openMap', function(_, cb)
    cb('ok')
    if not active or currentType() ~= 'map' then return end

    mapOpening = true
    setFocus(false)
    SendNUIMessage({ action = 'visible', visible = false })
    uiVisible = false
    ActivateFrontendMenu(`FE_MENU_VERSION_MP_PAUSE`, false, -1)

    -- Gi pausemenyen litt tid til å åpne seg før hovedløkka begynner å se
    -- etter at den er lukket igjen.
    CreateThread(function()
        local deadline = GetGameTimer() + 2000
        while not pauseMenuOpen() and GetGameTimer() < deadline do Wait(0) end
        mapOpening = false
    end)
end)

RegisterNUICallback('settings', function(_, cb)
    cb('ok')
    if not active or currentType() ~= 'finish' then return end

    stopTutorial(true)

    CreateThread(function()
        Wait(150)
        -- LANDING_MENU åpner innstillingene direkte (Lyd > Stemmechat ligger der).
        ActivateFrontendMenu(`FE_MENU_VERSION_LANDING_MENU`, false, -1)
        Wait(500)
        if not pauseMenuOpen() then
            ActivateFrontendMenu(`FE_MENU_VERSION_MP_PAUSE`, false, -1)
        end
    end)
end)

RegisterNUICallback('skip', function(_, cb)
    cb('ok')
    if not active or not Config.AllowSkip then return end
    stopTutorial(true, true)
end)

---------------------------------------------------------------------------
-- Hovedløkke
---------------------------------------------------------------------------

local function tick()
    local stepType = currentType()
    if not stepType then return end

    -- Pausemenyen (kart, innstillinger) skal ikke ha tutorialen oppå seg.
    if pauseMenuOpen() or mapOpening then
        if uiVisible then
            SendNUIMessage({ action = 'visible', visible = false })
            uiVisible = false
        end
        setFocus(false)
        return
    elseif not uiVisible then
        SendNUIMessage({ action = 'visible', visible = true })
        uiVisible = true
        -- Minimapet kan ha flyttet seg (oppløsning/safezone endret i menyen).
        if Config.Steps[stepIndex].highlight == 'minimap' then sendStep() end
    end

    if FOCUS_TYPES[stepType] then
        -- Lukk ting spilleren rakk å åpne før steget startet. Sjekkes fire
        -- ganger i sekundet, ikke hvert bilde.
        local now = GetGameTimer()
        if now >= nextCloseCheck then
            nextCloseCheck = now + 250
            closeInventory()
            closePhone()
        end
        setFocus(true)
        return
    end

    setFocus(false)

    if stepType == 'openInv' then
        if inventoryOpen() then nextStep() end
    elseif stepType == 'inInv' then
        if not inventoryOpen() then
            if not reopenPrompt then
                reopenPrompt = true
                sendStep()
            end
            return
        end

        if reopenPrompt then
            reopenPrompt = false
            sendStep()
        end

        -- ox_inventory bruker SetNuiFocusKeepInput(true), så spillet ser
        -- fortsatt tastetrykk. Mellomrom (INPUT_JUMP) går videre.
        DisableControlAction(0, 22, true)
        if IsDisabledControlJustReleased(0, 22) then
            SendNUIMessage({ action = 'press' })
            nextStep()
        end
    elseif stepType == 'closeInv' then
        if not inventoryOpen() then nextStep() end
    elseif stepType == 'openPhone' then
        if inventoryOpen() then closeInventory() end
        if phoneOpen() then
            nextStep()
        elseif GetGameTimer() >= nextPhoneCheck and (function()
            nextPhoneCheck = GetGameTimer() + 1000 -- ikke spør ox_inventory hvert bilde
            return not hasPhoneItem()
        end)() then
            -- Ingen telefon på seg (eller ingen telefonressurs): hopp over
            -- telefonstegene i stedet for å stå fast.
            debug('ingen telefon, hopper over telefonstegene')
            local index = stepIndex + 1
            while Config.Steps[index] and Config.Steps[index].type == 'inPhone' do
                index = index + 1
            end
            goTo(index)
        end
    elseif stepType == 'inPhone' then
        if not phoneOpen() then nextStep() end
    end
end

local function startTutorial(isReplay)
    if active then return end
    if #Config.Steps == 0 then return end

    resolveAllKeys()
    closeInventory()
    closePhone()

    active = true
    replay = isReplay == true

    CreateThread(function()
        -- Intro-filmen først (intro.lua), så selve tutorialen.
        local intro = Config.Intro
        local alreadyPlayed = IntroPlayedForSpawn == true and not replay
        IntroPlayedForSpawn = false
        if intro and intro.Enabled and (not replay or intro.OnReplay) and not alreadyPlayed then
            -- PlayIntro ligger i intro.lua. Mangler den (f.eks. fordi serveren
            -- ikke har lest fxmanifest.lua på nytt), hopper vi bare over filmen.
            if type(PlayIntro) == 'function' then
                local ok, err = pcall(PlayIntro)
                if not ok then
                    print(('[shift_tutorial] intro-filmen feilet: %s'):format(err))
                    RenderScriptCams(false, false, 0, true, true)
                    ClearFocus()
                    FreezeEntityPosition(PlayerPedId(), false)
                    SetEntityInvincible(PlayerPedId(), false)
                    SetPlayerControl(PlayerId(), true, 0)
                    SendNUIMessage({ action = 'cine', state = 'close' })
                    pcall(function() exports.shift_hud:setSpawnHidden(false) end)
                    DoScreenFadeIn(300)
                end
            else
                print('[shift_tutorial] intro.lua er ikke lastet. Kjør "refresh" og så "restart shift_tutorial".')
            end
        end
        if not active then return end

        goTo(1)
        while active do
            tick()
            Wait(0)
        end
    end)
end

---------------------------------------------------------------------------
-- Oppstart etter spawn
---------------------------------------------------------------------------

--- Klar til å vise tutorialen: skjermen er tonet inn, ingen skriptkamera og
--- spilleren har kontroll. shift_multikarakter sender OnPlayerLoaded først når
--- spawn-introen er ferdig, rett før den viser HUD-en, så dette er som regel
--- allerede sant når vi kommer hit.
local function gameplayReady(ignoreFade)
    return (ignoreFade or IsScreenFadedIn())
        and IsPlayerControlOn(PlayerId())
        and GetRenderingCam() == -1
        and not pauseMenuOpen()
        and not IsPlayerSwitchInProgress()
end

local checking = false
local prefetched = nil -- svar fra serveren hentet allerede ved innlogging

-- qbx_core setter isLoggedIn når karakteren velges, før spawn-introen i
-- shift_multikarakter. Da spør vi serveren allerede nå, så vi vet svaret i
-- det øyeblikket spilleren er inne.
AddStateBagChangeHandler('isLoggedIn', ('player:%s'):format(GetPlayerServerId(PlayerId())), function(_, _, value)
    if not value then prefetched = nil return end
    CreateThread(function()
        prefetched = lib.callback.await('shift_tutorial:server:shouldShow', false)
    end)
end)

-- shift_multikarakter: spilleren valgte «Hopp over» på tutorial-steget da
-- karakteren ble laget. Serveren har allerede lagret det, men svaret vi hentet
-- ved innlogging (prefetched) kan være fra før det ble lagret. Neste
-- OnPlayerLoaded skal derfor ikke starte tutorialen.
local skipRequested = false

AddEventHandler('shift_tutorial:client:skipForNewCharacter', function()
    skipRequested = true
    prefetched = false
end)

local function checkAndStart()
    if active or checking then return end
    if skipRequested then
        skipRequested = false
        prefetched = nil
        return
    end
    checking = true

    -- Skal intro-filmen spilles, toner vi ut med en gang (synkront, før
    -- shift_multikarakter viser HUD-en), så HUD-en ikke blinker fram først.
    local introNext = prefetched == true and Config.Intro and Config.Intro.Enabled
        and IntroPlayedForSpawn ~= true -- allerede spilt før gåturen (ny karakter)
    if introNext then DoScreenFadeOut(250) end

    CreateThread(function()
        local shouldShow = prefetched
        if shouldShow == nil then
            shouldShow = lib.callback.await('shift_tutorial:server:shouldShow', false)
        end
        prefetched = nil -- brukt; hentes på nytt ved neste innlogging
        debug('skal vises:', tostring(shouldShow))

        if introNext and not shouldShow then DoScreenFadeIn(250) end

        if shouldShow then
            -- Sjekk hvert bilde (ikke hvert kvarter sekund) så vi treffer
            -- samme øyeblikk som HUD-en. Starter uansett etter 30 sek.
            local deadline = GetGameTimer() + 30000
            while not gameplayReady(introNext) and GetGameTimer() < deadline do Wait(0) end

            if Config.StartDelay > 0 then Wait(Config.StartDelay) end
            startTutorial(false)
        end

        checking = false
    end)
end

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', checkAndStart)

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    skipRequested = false
    stopTutorial(false)
end)

RegisterNetEvent('shift_tutorial:client:start', function()
    if GetInvokingResource() then return end -- kun fra serveren
    startTutorial(false)
end)

if Config.ReplayCommand then
    RegisterCommand(Config.ReplayCommand, function()
        if active then return end
        startTutorial(true)
    end, false)
end

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    if hasFocus then
        SetNuiFocus(false, false)
        SetNuiFocusKeepInput(false)
    end
end)

exports('IsActive', function() return active end)
exports('Start', function() startTutorial(true) end)
exports('Stop', function() stopTutorial(false) end)
