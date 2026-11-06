-- shift_telefon - animasjon og telefonen i handa. Handlingen er "default" (telefonen er oppe), "typing"
-- (du skriver i et felt), "call" (i en samtale, ogsa med telefonen lagt bort) eller "camera". Bytte spiller open og sa base, og nar
-- telefonen legges bort spilles close. Mens noe er aktivt sjekker en lokke to ganger i sekundet at
-- animasjonen og telefonen fortsatt er der (dorer, inn og ut av bil og ragdoll bryter animasjonen).

local style = PhoneAnimations[Config.AnimationStyle] or PhoneAnimations['default']
local action = nil
local prop = nil
local watching = false
local lastVehicle = false

local function anims(a)
    local s = style[a] or PhoneAnimations['default'][a]
    return s[cache.vehicle and 'inVehicle' or 'onFoot']
end

local loadedDicts = {}

local function play(d)
    if not d then return 0 end
    if not loadedDicts[d.dict] then
        if not lib.requestAnimDict(d.dict, 2000) then return 0 end
        loadedDicts[d.dict] = true
    end
    local duration = GetAnimDuration(d.dict, d.anim)
    TaskPlayAnim(cache.ped, d.dict, d.anim, d.blendInSpeed or 3.0, d.blendOutSpeed or 3.0, -1, d.flag, 0, false, false, false)
    return duration
end

--- Slipper animasjonene nar telefonen er lagt bort (litt etter close, sa den rekker a spilles ferdig).
local function releaseDicts()
    for dict in pairs(loadedDicts) do RemoveAnimDict(dict) end
    loadedDicts = {}
end

local function playing(d)
    return d and IsEntityPlayingAnim(cache.ped, d.dict, d.anim, 3)
end

local function ensureProp()
    local ped = cache.ped
    if prop and DoesEntityExist(prop) and IsEntityAttachedToEntity(prop, ped) then return end
    if prop and DoesEntityExist(prop) then DeleteEntity(prop) end
    prop = nil
    if not lib.requestModel(Config.Prop.model, 2000) then return end
    local c = GetEntityCoords(ped)
    prop = CreateObject(Config.Prop.model, c.x, c.y, c.z + 0.2, true, true, false)
    SetEntityCollision(prop, false, false)
    local o, r = Config.Prop.offset, Config.Prop.rotation
    AttachEntityToEntity(prop, ped, GetPedBoneIndex(ped, Config.Prop.bone), o.x, o.y, o.z, r.x, r.y, r.z, true, true, false, true, 1, true)
    SetModelAsNoLongerNeeded(Config.Prop.model)
end

local function removeProp()
    if prop and DoesEntityExist(prop) then DeleteEntity(prop) end
    prop = nil
end

-- Midt i et fall, klatring, svomming eller pa vei inn i en bil venter vi til karakteren er klar igjen.
local function busy(ped)
    return IsEntityDead(ped) or IsPedRagdoll(ped) or IsPedFalling(ped) or IsPedClimbing(ped) or IsPedVaulting(ped)
        or IsPedSwimming(ped) or IsPedGettingIntoAVehicle(ped) or IsPedJumpingOutOfVehicle(ped) or IsPedInParachuteFreeFall(ped)
end

local function watch()
    if watching then return end
    watching = true
    CreateThread(function()
        while action do
            Wait(500)
            local ped = cache.ped
            if action and not busy(ped) then
                local a = anims(action)
                local inVehicle = cache.vehicle and true or false
                if inVehicle ~= lastVehicle or not (playing(a.base) or playing(a.open)) then
                    lastVehicle = inVehicle
                    play(a.base)
                end
                ensureProp()
            end
        end
        watching = false
    end)
end

local SOFT_BLEND = 4.0   -- hvor fort skrive-stillingen glir inn og ut (hoyere = raskere)

local function setAction(new)
    if new == action then return end
    local old = action
    action = new
    if not new then
        play(anims(old or 'default').close)
        -- Telefonen forsvinner fra handa omtrent der den er ute av syne i close-animasjonen.
        SetTimeout(600, function()
            if not action then removeProp() end
        end)
        SetTimeout(2500, function()
            if not action then releaseDicts() end
        end)
        return
    end
    ensureProp()
    lastVehicle = cache.vehicle and true or false
    -- Mellom vanlig grep og skriving: rett over til den andre stillingen med en myk overgang, uten a
    -- dra telefonen opp pa nytt.
    if (old == 'default' and new == 'typing') or (old == 'typing' and new == 'default') then
        local b = anims(new).base
        play({ dict = b.dict, anim = b.anim, flag = b.flag, blendInSpeed = SOFT_BLEND, blendOutSpeed = SOFT_BLEND })
        watch()
        return
    end
    local duration = play(anims(new).open)
    CreateThread(function()
        Wait(math.max(0, math.floor(duration * 1000) - 80))
        if action == new then play(anims(new).base) end
    end)
    watch()
end

--- Finner riktig handling ut fra tilstanden (kamera > skriver > samtale > apen telefon) og bytter om noe er endret.
function Telefon.RefreshAnim()
    local want = nil
    if Telefon.CameraActive and Telefon.CameraActive() then
        want = 'camera'
    elseif Telefon.IsOpen and Telefon.IsOpen() and Telefon.IsTyping and Telefon.IsTyping() then
        want = 'typing'
    elseif Telefon.InCall and Telefon.InCall() then
        want = 'call'
    elseif Telefon.IsOpen and Telefon.IsOpen() then
        want = 'default'
    end
    setAction(want)
end

function Telefon.AnimCleanup()
    action = nil
    removeProp()
end

AddEventHandler('onResourceStop', function(name)
    if name == GetCurrentResourceName() and action then
        Telefon.AnimCleanup()
        ClearPedSecondaryTask(cache.ped)
    end
end)
