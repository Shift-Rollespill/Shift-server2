local SKEL_HEAD = 31086

local function captureViaScreenshotBasic()
    local p = promise.new()

    local ok = pcall(function()
        exports['screenshot-basic']:requestScreenshot({
            encoding = 'jpg',
            quality = 0.92,
        }, function(data)
            p:resolve(data)
        end)
    end)

    if not ok then
        p:resolve(nil)
    end

    return Citizen.Await(p)
end

--- Skjuler naerliggende peder/kjoretoy/objekter midlertidig for a rydde opp i bakgrunnen pa
--- bildet (ekte hvit/transparent bakgrunn er ikke mulig uten et fysisk hvitt bakteppe i verden -
--- dette er den praktiske "godt nok"-forbedringen: ingen forbipasserende NPC-er/biler/gjenstander
--- i bildet). Gjenopprettes alltid etter fangst, ogsa hvis noe feiler underveis.
---@param aroundCoords vector3
---@return function restore
local function hideNearbyClutter(aroundCoords)
    local hidden = {}
    local pool = { GetGamePool('CPed'), GetGamePool('CVehicle'), GetGamePool('CObject') }

    for _, entities in ipairs(pool) do
        for _, entity in ipairs(entities) do
            if entity ~= PlayerPedId() and DoesEntityExist(entity) and #(GetEntityCoords(entity) - aroundCoords) <= 8.0 then
                SetEntityVisible(entity, false, false)
                hidden[#hidden + 1] = entity
            end
        end
    end

    return function()
        for _, entity in ipairs(hidden) do
            if DoesEntityExist(entity) then
                SetEntityVisible(entity, true, false)
            end
        end
    end
end

--- Rigger et scriptet naerbilde-kamera mot en peds ANSIKT (ikke nakken/halsen) og tar et
--- skjermbilde via screenshot-basic - fanger det faktiske renderede spillbildet i full
--- opplosning, i stedet for RegisterPedheadshot sin innebygde (svaert lav-opplost) headshot-
--- tekstur. Faller automatisk tilbake til MugShotBase64 hvis screenshot-basic ikke er
--- tilgjengelig eller feiler, slik at "Ta bilde" aldri feiler helt pa grunn av dette.
---
--- SKEL_Head-beinet sitter nederst pa skallen/ved nakken, ikke midt i ansiktet - a peke og
--- posisjonere kameraet rett mot det beinet (slik det gjorde for) treffer derfor nakke/hake pa
--- sa kort hold. Vi loefter siktepunktet opp til omtrent oyehoyde med et fast tillegg for a treffe
--- ansiktet, og bruker en litt lengre avstand + smalere synsfelt for en ordentlig passfoto-
--- komposisjon (hodet fyller det meste av bildet, med litt luft over).
---@param targetPed number
---@return string? dataUri
function CapturePortraitPhoto(targetPed)
    if not targetPed or not DoesEntityExist(targetPed) then return nil end

    if GetResourceState('screenshot-basic') ~= 'started' then
        return exports['MugShotBase64']:GetMugShotBase64(targetPed, false)
    end

    local headBone = GetPedBoneIndex(targetPed, SKEL_HEAD)
    local headBase = headBone ~= -1 and GetWorldPositionOfEntityBone(targetPed, headBone) or (GetEntityCoords(targetPed) + vector3(0.0, 0.0, 0.6))
    -- +0.14 loefter siktepunktet fra beinets posisjon (nakke/skallebase) opp til omtrent oyehoyde.
    local faceCoords = headBase + vector3(0.0, 0.0, 0.14)
    local forward = GetEntityForwardVector(targetPed)
    local camCoords = faceCoords - (forward * 0.75) + vector3(0.0, 0.0, 0.03)

    local restoreClutter = hideNearbyClutter(faceCoords)

    local cam = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', camCoords.x, camCoords.y, camCoords.z, 0.0, 0.0, 0.0, 24.0, false, 0)
    PointCamAtCoord(cam, faceCoords.x, faceCoords.y, faceCoords.z)
    SetCamActive(cam, true)
    RenderScriptCams(true, false, 0, true, true)
    DisplayHud(false)
    DisplayRadar(false)

    Wait(400) -- la kameraet rekke a rendre for skjermbildet tas

    local dataUri = captureViaScreenshotBasic()

    RenderScriptCams(false, false, 0, true, true)
    DestroyCam(cam, false)
    DisplayHud(true)
    DisplayRadar(true)
    restoreClutter()

    if not dataUri or dataUri == '' then
        return exports['MugShotBase64']:GetMugShotBase64(targetPed, false)
    end

    if not dataUri:find('^data:') then
        dataUri = 'data:image/jpeg;base64,' .. dataUri
    end

    return dataUri
end
