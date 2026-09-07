-- Røyk (sigarett/sigar) og snus. Selve avhengighets-/abstinensregningen og
-- stress/rustning/helse-effekten skjer utelukkende server-side
-- (server/nicotine.lua). Mekanikken her følger DEVCore Realistic Smoking sin
-- egen modell (referanse delt av bruker): sigaretten kan sitte i munnen
-- (hendene fri) eller holdes i hånden, du bytter mellom de to når du vil, og
-- ett trekk (E) ser/oppfører seg ulikt avhengig av hvilken av de to du er i -
-- akkurat som i referansen.
local cfg = Config.Nicotine
local activeSmoke = nil -- { itemName, item, prop, fx, inHand }
local dragKeybind, toggleKeybind, throwKeybind -- satt lenger ned, referert av startSmoking over dem

local function createProp(item)
    local model = lib.requestModel(item.prop)
    local prop = CreateObject(model, 0.0, 0.0, 0.0, true, true, false)
    SetModelAsNoLongerNeeded(model)
    return prop
end

local function attachAt(prop, bone, pos, rot)
    AttachEntityToEntity(prop, cache.ped, GetPedBoneIndex(cache.ped, bone),
        pos.x, pos.y, pos.z, rot.x, rot.y, rot.z,
        true, true, false, true, 1, true)
end

-- Partikkeleffekter (ptfx-natives) er kun synlige lokalt for klienten som
-- kaller dem - de synkroniseres ALDRI automatisk over nettverket, i
-- motsetning til ped-animasjoner (som allerede syncer av seg selv). Derfor
-- må hver effekt sendes via serveren og kringkastes til alle klienter (samme
-- mønster som referansescriptet selv bruker for akkurat dette), slik at
-- andre spillere faktisk ser røyken - ikke bare den som røyker.
local activeFxByNetId = {}

local function waitForNetworkEntity(netId)
    local timeout = 0
    while not NetworkDoesEntityExistWithNetworkId(netId) and timeout < 50 do
        Wait(50)
        timeout += 1
    end
    return NetworkGetEntityFromNetworkId(netId)
end

RegisterNetEvent('shift_drugs:client:smokeFxStart', function(propNetId, fx)
    if not fx then return end
    local entity = waitForNetworkEntity(propNetId)
    if not DoesEntityExist(entity) then return end

    RequestNamedPtfxAsset(fx.lib)
    while not HasNamedPtfxAssetLoaded(fx.lib) do Wait(0) end

    UseParticleFxAssetNextCall(fx.lib)
    activeFxByNetId[propNetId] = StartParticleFxLoopedOnEntity(fx.name, entity,
        fx.pos.x, fx.pos.y, fx.pos.z, fx.rot.x, fx.rot.y, fx.rot.z,
        fx.scale, false, false, false)
end)

RegisterNetEvent('shift_drugs:client:smokeFxStop', function(propNetId)
    local handle = activeFxByNetId[propNetId]
    if handle then
        StopParticleFxLooped(handle, false)
        activeFxByNetId[propNetId] = nil
    end
end)

-- Kort pust-sky fra munnen, spilles én gang per trekk - festet på den
-- røykendes egen ped (identifisert via nettverks-id), synlig for alle.
RegisterNetEvent('shift_drugs:client:smokeExhale', function(pedNetId, fx)
    if not fx then return end
    local ped = waitForNetworkEntity(pedNetId)
    if not DoesEntityExist(ped) then return end

    RequestNamedPtfxAsset(fx.lib)
    while not HasNamedPtfxAssetLoaded(fx.lib) do Wait(0) end

    UseParticleFxAssetNextCall(fx.lib)
    local handle = StartParticleFxLoopedOnEntityBone(fx.name, ped,
        0.0, 0.0, 0.0, 0.0, 0.0, 0.0, GetPedBoneIndex(ped, fx.bone),
        fx.scale, false, false, false)

    SetTimeout(fx.durationMs, function()
        if handle then StopParticleFxLooped(handle, false) end
    end)
end)

-- GTA sitt eget "instructional buttons"-scaleform (samme mønster som
-- shift_customs/dragcam.lua i denne kodebasen) i stedet for ox_lib sin
-- showTextUI-boks. Tegnes med DrawScaleformMovieFullscreen (spillets egen
-- standardplass/-skalering) - en tidligere versjon som prøvde å plassere den
-- oppe til høyre via DrawScaleformMovie med egne koordinater klemte
-- scaleformen sammen til den ble uleselig, siden instructional_buttons ikke
-- er laget for å skaleres ned til en liten boks.
local buttonsScaleform = nil
local buttonsActive = false

local function pushInstructionalButton(index, controlHash, text)
    BeginScaleformMovieMethod(buttonsScaleform, 'SET_DATA_SLOT')
    ScaleformMovieMethodAddParamInt(index)
    ScaleformMovieMethodAddParamPlayerNameString(GetControlInstructionalButton(0, controlHash, true))
    BeginTextCommandScaleformString('STRING')
    AddTextComponentSubstringKeyboardDisplay(text)
    EndTextCommandScaleformString()
    EndScaleformMovieMethod()
end

-- buttons = { { hash = keybind.hash, label = 'Trekk' }, ... }
local function showInstructionalButtons(buttons)
    buttonsScaleform = RequestScaleformMovie('instructional_buttons')
    while not HasScaleformMovieLoaded(buttonsScaleform) do Wait(0) end

    BeginScaleformMovieMethod(buttonsScaleform, 'CLEAR_ALL')
    EndScaleformMovieMethod()

    BeginScaleformMovieMethod(buttonsScaleform, 'SET_CLEAR_SPACE')
    ScaleformMovieMethodAddParamInt(200)
    EndScaleformMovieMethod()

    for i, btn in ipairs(buttons) do
        pushInstructionalButton(i - 1, btn.hash, btn.label)
    end

    BeginScaleformMovieMethod(buttonsScaleform, 'DRAW_INSTRUCTIONAL_BUTTONS')
    EndScaleformMovieMethod()

    BeginScaleformMovieMethod(buttonsScaleform, 'SET_BACKGROUND_COLOUR')
    ScaleformMovieMethodAddParamInt(0)
    ScaleformMovieMethodAddParamInt(0)
    ScaleformMovieMethodAddParamInt(0)
    ScaleformMovieMethodAddParamInt(80)
    EndScaleformMovieMethod()

    buttonsActive = true
end

local function hideInstructionalButtons()
    buttonsActive = false
    if buttonsScaleform then
        SetScaleformMovieAsNoLongerNeeded(buttonsScaleform)
        buttonsScaleform = nil
    end
end

CreateThread(function()
    while true do
        if buttonsActive and buttonsScaleform then
            DrawScaleformMovieFullscreen(buttonsScaleform, 255, 255, 255, 255, 0)
            Wait(0)
        else
            Wait(200)
        end
    end
end)

-- Spiller ett engangs-anim ferdig og venter så lenge klippet varer, slik at
-- neste steg (feste om propen/spille neste anim) skjer etter at bevegelsen
-- faktisk er ferdig å se på. Flagg 49 (overkropp + tillat spillerkontroll +
-- loop) er det samme referansescriptet selv bruker i sin egen playAnim() -
-- uten det låses hele karakteren fast og kan ikke gå/kjøre mens den spilles.
local function playOnce(dict, clip, durationMs)
    lib.requestAnimDict(dict)
    TaskPlayAnim(cache.ped, dict, clip, 1.0, -1.0, durationMs, 49, 1, false, false, false)
    Wait(durationMs)
end

-- Sitter den i munnen er "Ta ut" det eneste alternativet som vises - trekk/
-- kast krever at den først er tatt ut i hånden. I hånden vises alle tre.
local function refreshButtonsForState()
    if not activeSmoke then return end

    if activeSmoke.inHand then
        showInstructionalButtons({
            { hash = dragKeybind.hash, label = 'Trekk' },
            { hash = toggleKeybind.hash, label = 'Bytt' },
            { hash = throwKeybind.hash, label = 'Kast' },
        })
    else
        showInstructionalButtons({
            { hash = toggleKeybind.hash, label = 'Ta ut' },
        })
    end
end

local function startSmoking(itemDef, info)
    if activeSmoke then return end

    local itemName = info.name
    local slot = info.slot
    local item = cfg.smoking[itemName]
    if not item then return end

    if item.requiredItem and (exports.ox_inventory:Search('count', item.requiredItem) or 0) < 1 then
        lib.notify({ description = ('Du trenger en %s'):format(item.requiredLabel or item.requiredItem), type = 'error' })
        return
    end

    if not lib.callback.await('shift_drugs:server:startSmoking', false, itemName, slot) then return end

    local prop = createProp(item)
    attachAt(prop, item.handBone, item.handPos, item.handRot)
    local propNetId = NetworkGetNetworkIdFromEntity(prop)
    TriggerServerEvent('shift_drugs:server:smokeFxStart', propNetId, item.fx)
    activeSmoke = { itemName = itemName, item = item, prop = prop, propNetId = propNetId, inHand = true }

    -- lomme -> hånd (tent, klar til bruk med en gang - Trekk/Bytt/Kast vises
    -- med en gang, ikke bare "Ta ut". Munn er noe man aktivt bytter til med
    -- Bytt, ikke noe den automatisk havner i etter tenning.)
    playOnce(item.introDict, item.introClip, item.introDurationMs)

    if not activeSmoke then return end -- ble avsluttet (kastet/død) mens intro spilte

    refreshButtonsForState()
end

exports('useNicotine', startSmoking)

-- SetEntityHealth finnes ikke server-side - serveren bestemmer beløpet,
-- klienten utfører selve endringen på sin egen ped.
RegisterNetEvent('shift_drugs:client:applySmokeDamage', function(amount)
    local ped = cache.ped
    SetEntityHealth(ped, math.floor(math.max(cfg.minHealthFloor, GetEntityHealth(ped) - amount)))
end)

-- Bytt mellom å holde den i hånden og la den henge i munnen - samme
-- overgangsanimasjon (fidget_sniff_fingers) begge veier, som i referansen.
local function toggleHandMouth()
    if not activeSmoke then return end
    local item = activeSmoke.item
    local prop = activeSmoke.prop

    playOnce(item.takeOutDict, item.takeOutClip, item.takeOutDurationMs)
    if not activeSmoke then return end -- kastet/død mens overgangen spilte

    if activeSmoke.inHand then
        attachAt(prop, item.mouthBone, item.mouthPos, item.mouthRot)
        activeSmoke.inHand = false
    else
        attachAt(prop, item.handBone, item.handPos, item.handRot)
        activeSmoke.inHand = true
    end

    refreshButtonsForState()
end

-- Kvitt seg med den - én knapp, ingen kaste-animasjon (referansen har ingen).
-- Sitter den i munnen tas den først over i hånden (samme overgang som Bytt),
-- deretter forsvinner den stille uansett hvilken tilstand den startet i.
local function discardSmoke()
    if not activeSmoke then return end

    local item = activeSmoke.item
    local prop = activeSmoke.prop
    local wasInHand = activeSmoke.inHand

    hideInstructionalButtons()
    TriggerServerEvent('shift_drugs:server:endSmoking')
    TriggerServerEvent('shift_drugs:server:smokeFxStop', activeSmoke.propNetId)
    activeSmoke = nil -- markert avsluttet før overgangsanimasjonen, så en ny økt kan startes med en gang

    if prop and DoesEntityExist(prop) then
        if not wasInHand then
            attachAt(prop, item.handBone, item.handPos, item.handRot)
            playOnce(item.takeOutDict, item.takeOutClip, item.takeOutDurationMs)
        end
        DeleteEntity(prop)
    end

    ClearPedTasks(cache.ped)
end

local function openCigarettePack(itemDef, info)
    lib.callback.await('shift_drugs:server:openCigarettePack', false, info.slot)
end

exports('openCigarettePack', openCigarettePack)

dragKeybind = lib.addKeybind({
    name = 'shift_drugs_smoke_drag',
    description = 'Ta et trekk av røyken',
    defaultKey = 'E',
    onPressed = function()
        -- Kun tilgjengelig når den holdes i hånden - sitter den i munnen er
        -- "Ta ut" (Bytt-knappen) det eneste alternativet, se refreshButtonsForState.
        if not activeSmoke or not activeSmoke.inHand then return end
        local item = activeSmoke.item

        local ok, dragsLeft = lib.callback.await('shift_drugs:server:smokeDrag', false)
        if not ok then return end

        playOnce(item.dragDict, item.dragClip, item.dragDurationMs)
        if activeSmoke then
            TriggerServerEvent('shift_drugs:server:smokeExhale', NetworkGetNetworkIdFromEntity(cache.ped), item.exhaleFx)
        end

        if dragsLeft <= 0 then
            discardSmoke()
        end
    end,
})

toggleKeybind = lib.addKeybind({
    name = 'shift_drugs_smoke_toggle',
    description = 'Bytt mellom hånd og munn',
    defaultKey = 'H',
    onPressed = toggleHandMouth,
})

throwKeybind = lib.addKeybind({
    name = 'shift_drugs_smoke_throw',
    description = 'Kast røyken',
    defaultKey = 'G',
    onPressed = discardSmoke,
})

-- Sikkerhetsnett: aldri la anim/prop/tekstboks henge igjen på en død spiller
-- eller en avsluttende ressurs.
CreateThread(function()
    while true do
        Wait(1000)
        if activeSmoke and IsEntityDead(cache.ped) then
            discardSmoke()
        end
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName == GetCurrentResourceName() and activeSmoke then
        discardSmoke()
    end
end)

-- Snus: enkelt, momentant bruk (ingen økt/knapper) - boksen sitter igjen med
-- færre porsjoner igjen til den er tom.
local function useSnus(itemDef, info)
    local slot = info.slot
    local snusCfg = cfg.snus

    if lib.progressBar({
        duration = snusCfg.useDuration,
        label = 'Tar snus...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = false, car = false, combat = true },
        anim = snusCfg.useAnim,
    }) then
        lib.callback.await('shift_drugs:server:useSnus', false, slot)
    end
end

exports('useSnus', useSnus)

-- Tyggis: mottiltak mot avhengighet, reduserer nikotinnivået (skjult for
-- spilleren, som resten av systemet) - egen cooldown håndtert server-side.
local function useGum(itemDef, info)
    local slot = info.slot
    local gumCfg = cfg.gum

    if lib.progressBar({
        duration = gumCfg.useDuration,
        label = 'Tygger tyggis...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = false, car = false, combat = true },
        anim = gumCfg.useAnim,
    }) then
        local ok, err = lib.callback.await('shift_drugs:server:useGum', false, slot)
        if ok then
            lib.notify({ description = 'Du tygger tyggis.', type = 'success' })
        elseif err == 'cooldown' then
            lib.notify({ description = 'Du tygget nylig - vent litt til.', type = 'error' })
        end
    end
end

exports('useGum', useGum)

-- Abstinens-sjokk: trygg og alltid ufarlig - kamera-risting/uskarphet og et
-- kort fall i bevegelseshastighet. Ingen ragdoll, ingen kontrolltap i
-- kjøretøy, siden dette skal kunne skje midt i vanlig kjøring uten å
-- risikere en urettferdig krasj.
RegisterNetEvent('shift_drugs:client:nicotineShock', function()
    local ped = cache.ped
    local shake = cfg.shockShake

    ShakeGameplayCam(shake.name, shake.amplitude)
    TriggerScreenblurFadeIn(0.0)

    SetPedMoveRateOverride(ped, cfg.shockMoveRateOverride)

    SetTimeout(cfg.shockBlurMs, function()
        TriggerScreenblurFadeOut(300)
    end)

    SetTimeout(shake.durationMs, function()
        StopGameplayCamShaking(true)
        SetPedMoveRateOverride(ped, 1.0)
    end)
end)

-- Spying: animasjon + partikkeleffekt, hentet fra scully_emotemenu sin
-- vanlige "Puke"-emote (allerede installert her, ikke gjettet) - kringkastet
-- til ALLE klienter (identifisert via ped-nettverks-id) slik at andre
-- spillere faktisk ser det, ikke bare den som spyr.
local function playVomitAnim(ped, durationMs)
    -- Full-kropps spy-anim ser buggy ut (klipper gjennom karosseriet) på en
    -- ped som sitter i bil - hopp over anim+fx helt i det tilfellet, samme
    -- prinsipp som shockShake (aldri kontrolltap/rare effekter i kjøretøy).
    if IsPedInAnyVehicle(ped, false) then return end

    lib.requestAnimDict(cfg.sickVomitDict)
    TaskPlayAnim(ped, cfg.sickVomitDict, cfg.sickVomitClip, 8.0, -8.0, durationMs, 1, 0, false, false, false)

    local fx = cfg.sickVomitFx
    if fx then
        RequestNamedPtfxAsset(fx.lib)
        while not HasNamedPtfxAssetLoaded(fx.lib) do Wait(0) end

        UseParticleFxAssetNextCall(fx.lib)
        local handle = StartParticleFxLoopedOnEntityBone(fx.name, ped,
            0.0, 0.0, 0.0, 0.0, 0.0, 0.0, GetPedBoneIndex(ped, fx.bone),
            fx.scale, false, false, false)

        SetTimeout(durationMs, function()
            if handle then StopParticleFxLooped(handle, false) end
        end)
    end
end

RegisterNetEvent('shift_drugs:client:nicotineVomit', function(pedNetId)
    local ped = waitForNetworkEntity(pedNetId)
    if not DoesEntityExist(ped) then return end
    playVomitAnim(ped, cfg.sickVomitDurationMs)
end)

-- Svimmel-/skjermeffekten selv (SetTimecycleModifier/SetPedIsDrunk/
-- SetPedMotionBlur, samme trygge kombo som referansescriptets eget
-- "high"-nivå) - denne skal KUN påvirke den syke spilleren selv, sendes
-- derfor bare til den ene spilleren (ikke kringkastet som spyingen over).
-- Overlappende kall forlenger heller effekten enn å avbryte hverandre.
local sickEffectUntil = 0
local sickEffectActive = false

RegisterNetEvent('shift_drugs:client:nicotineSickEffect', function(durationSeconds, strength)
    sickEffectUntil = math.max(sickEffectUntil, GetGameTimer() + durationSeconds * 1000)

    if sickEffectActive then return end
    sickEffectActive = true

    local ped = cache.ped
    SetTimecycleModifier('spectator9')
    SetTimecycleModifierStrength(strength)
    SetPedIsDrunk(ped, true)
    SetPedMotionBlur(ped, true)

    CreateThread(function()
        while GetGameTimer() < sickEffectUntil do Wait(500) end

        ClearTimecycleModifier()
        SetPedIsDrunk(cache.ped, false)
        SetPedMotionBlur(cache.ped, false)
        sickEffectActive = false
    end)
end)
