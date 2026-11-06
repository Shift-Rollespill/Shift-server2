-- Metalldetektor: hold detektoren (ekte GTA-våpen) på stranda, følg pipingen, grav med spade.
local D = Config.Detector
local detectorHash = joaat(D.weapon)
local sand = {}
for _, m in ipairs(D.sandMaterials) do sand[joaat(m)] = true end

local target -- vec3 fra serveren, med bakkehøyde fylt inn her
local digging = false

local function groundMaterial(x, y, z)
    local handle = StartExpensiveSynchronousShapeTestLosProbe(x, y, z + 2.0, x, y, z - 3.0, 1, cache.ped, 7)
    local _, hit, endCoords, _, material = GetShapeTestResultIncludingMaterial(handle)
    return hit == 1 and material or nil, endCoords
end

-- Godta punktet hvis det er tørt land nede ved vannkanten (og evt. sand).
local function validSpot(beach, x, y, fromZ)
    local found, z = GetGroundZFor_3dCoord(x, y, fromZ + 25.0, false)
    if not found or z > beach.maxZ then return nil end
    if GetWaterHeight(x, y, z) or IsPointOnRoad(x, y, z, 0) then return nil end
    if D.sandCheck and not sand[groundMaterial(x, y, z) or 0] then return nil end
    return vec3(x, y, z)
end

local function fetchTarget(reroll)
    local _, beach = FriluftZoneAt(D.beaches, GetEntityCoords(cache.ped))
    if not beach then return nil end
    for _ = 1, 4 do
        local t = lib.callback.await('shift_friluft:detectorTarget', false, reroll)
        if not t then return nil end
        local spot = validSpot(beach, t.x, t.y, GetEntityCoords(cache.ped).z)
        if spot then return spot end
        reroll = true
    end
end

local function detectorSlot()
    local slots = exports.ox_inventory:Search('slots', D.weapon)
    return slots and slots[1] and slots[1].slot
end

local digErrors = {
    none = 'Det er ingenting her.',
    far = 'Signalet er ikke akkurat her.',
    spade = 'Du trenger en spade for å grave.',
    wait = 'Du må lete litt før neste funn.',
    full = 'Du har ikke plass til det du fant.',
}

local function dig()
    if digging then return end
    if exports.ox_inventory:Search('count', D.spade) < 1 then return FriluftNotify(digErrors.spade, 'error') end
    digging = true
    local slot = detectorSlot()
    TriggerEvent('ox_inventory:disarm', true)
    Wait(300)
    local done = lib.progressBar({
        duration = D.digMs,
        label = 'Graver',
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = { dict = 'anim@scripted@player@freemode@cash_dig@male@', clip = 'action', flag = 1 },
        prop = { model = 'prop_ld_shovel', bone = 28422, pos = vec3(0.0, 0.0, 0.24), rot = vec3(0.0, 0.0, 0.0) },
    })
    if done then
        local ok, res = lib.callback.await('shift_friluft:dig', false)
        if ok then
            PlaySoundFrontend(-1, 'PICK_UP', 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
            FriluftNotify(('Du fant %s.'):format(FriluftLootText({ res })), 'success')
            target = nil
        else
            FriluftNotify(digErrors[res] or 'Noe gikk galt.', 'error')
            if res == 'none' then target = nil end
        end
    end
    digging = false
    if slot then exports.ox_inventory:useSlot(slot) end
end

local textUiShown = false
local running = false -- bare én løkke, selv om detektoren tas fram igjen rett etter graving

lib.onCache('weapon', function(weapon)
    if weapon ~= detectorHash or running then return end
    running = true
    CreateThread(function()
        local nextBeep, nextFetch, nextZone = 0, 0, 0
        local onBeach, outsideWarned = false, false
        while cache.weapon == detectorHash or digging do
            local now = GetGameTimer()
            if digging then
                Wait(250)
            else
                local pos = GetEntityCoords(cache.ped)
                -- sonesjekken trengs bare en gang i sekundet, ikke hver ramme
                if now >= nextZone then
                    nextZone = now + 1000
                    onBeach = FriluftZoneAt(D.beaches, pos) ~= nil
                end
                if not onBeach then
                    if not outsideWarned then outsideWarned = true FriluftNotify('Detektoren finner bare noe på strendene.', 'inform') end
                    if textUiShown then lib.hideTextUI() textUiShown = false end
                    Wait(1000)
                else
                    outsideWarned = false
                    if not target and now >= nextFetch then
                        nextFetch = now + 3000
                        target = fetchTarget(false)
                    end
                    local wait = 250 -- ingen funn å følge: tregt
                    if target then
                        local dist = #(vec2(pos.x, pos.y) - vec2(target.x, target.y))
                        if dist <= D.digRange then
                            wait = 0 -- E-tasten trenger hver ramme
                            if not textUiShown then lib.showTextUI('[E] Grav') textUiShown = true end
                            if IsControlJustPressed(0, 38) then
                                lib.hideTextUI() textUiShown = false
                                dig()
                            end
                        else
                            wait = dist <= 45.0 and 60 or 250
                            if textUiShown then lib.hideTextUI() textUiShown = false end
                        end
                        if now >= nextBeep and dist <= 45.0 then
                            PlaySoundFrontend(-1, dist <= D.digRange and 'Beep_Green' or 'Beep_Red', 'DLC_HEIST_HACKING_SNAKE_SOUNDS', true)
                            nextBeep = now + math.floor(math.max(120, math.min(1800, dist * 50)))
                        end
                    end
                    Wait(wait)
                end
            end
        end
        if textUiShown then lib.hideTextUI() textUiShown = false end
        running = false
    end)
end)

-- Blipper for strendene
local beachBlips = {}
CreateThread(function()
    for _, b in ipairs(D.beaches) do
        local blip = AddBlipForCoord(b.blip.x, b.blip.y, b.blip.z)
        SetBlipSprite(blip, 617) -- skattejakt
        SetBlipColour(blip, 46)
        SetBlipScale(blip, 0.7)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentSubstringPlayerName(('Metalldetektor: %s'):format(b.name))
        EndTextCommandSetBlipName(blip)
        beachBlips[#beachBlips + 1] = blip
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for _, b in ipairs(beachBlips) do RemoveBlip(b) end
    if textUiShown then lib.hideTextUI() end
end)

if Config.Debug then
    RegisterCommand('friluft_bakke', function()
        local pos = GetEntityCoords(cache.ped)
        local material = groundMaterial(pos.x, pos.y, pos.z - 0.9)
        local _, beach = FriluftZoneAt(D.beaches, pos)
        print(('[shift_friluft] material=%s sand=%s sone=%s'):format(tostring(material), tostring(sand[material or 0] == true), beach and beach.name or '-'))
    end, false)
end
