-- Vektor-verktøy for admin (LocalPlayer.state.shiftAdmin, se shift_adminace).
--   /vektor  meny: velg vec3/vec4 for din posisjon, eller sikt på et objekt
--   /vec3    kopier posisjonen din som vec3 (snarvei)
--   /vec4    kopier posisjonen din + heading som vec4 (snarvei)
--   /vektorsikt  sikt på objekt/kjøretøy/ped/bakke og kopier vektoren derfra
-- Sitter du i et kjøretøy brukes kjøretøyets posisjon/heading.

local function fmt(n)
    return ('%.2f'):format(n)
end

local function tilVec3(c)
    return ('vec3(%s, %s, %s)'):format(fmt(c.x), fmt(c.y), fmt(c.z))
end

local function tilVec4(c, h)
    return ('vec4(%s, %s, %s, %s)'):format(fmt(c.x), fmt(c.y), fmt(c.z), fmt(h))
end

local function hentEntity()
    return cache.vehicle or cache.ped
end

local function kopier(tekst)
    lib.setClipboard(tekst)
    print(tekst)
    lib.notify({ title = 'Kopiert', description = tekst, type = 'success' })
end

local function erAdmin()
    if LocalPlayer.state.shiftAdmin then return true end
    lib.notify({ description = 'Du har ikke tilgang til denne kommandoen.', type = 'error' })
    return false
end

local function kopierEgen(format)
    local entity = hentEntity()
    local c = GetEntityCoords(entity)
    kopier(format == 4 and tilVec4(c, GetEntityHeading(entity)) or tilVec3(c))
end

-- Sikte-modus --------------------------------------------------------------

local KEY_VEC3, KEY_VEC4, KEY_MODELL, KEY_AVBRYT, KEY_AVBRYT2 = 38, 47, 74, 177, 25 -- E, G, H, Backspace, høyreklikk
local RAY_LENGDE = 60.0
local sikter = false

local function kameraRetning()
    local rot = GetFinalRenderedCamRot(2)
    local x, z = math.rad(rot.x), math.rad(rot.z)
    local cx = math.abs(math.cos(x))
    return vec3(-math.sin(z) * cx, math.cos(z) * cx, math.sin(x))
end

-- Synkron probe så markøren tegnes hver frame uten flimring.
local function raycast()
    local fra = GetFinalRenderedCamCoord()
    local til = fra + kameraRetning() * RAY_LENGDE
    local handle = StartExpensiveSynchronousShapeTestLosProbe(fra.x, fra.y, fra.z, til.x, til.y, til.z, 511, cache.ped, 4)
    local _, hit, punkt, _, entity = GetShapeTestResult(handle)
    if not hit or hit == 0 then return nil end
    if entity ~= 0 and not DoesEntityExist(entity) then entity = 0 end
    -- Bygninger/terreng (ikke-nettverks map-entiteter) har ingen nyttig origo å kopiere.
    if entity ~= 0 and GetEntityType(entity) == 0 then entity = 0 end
    return punkt, entity
end

local typeNavn = { [1] = 'Ped', [2] = 'Kjøretøy', [3] = 'Objekt' }

local function hjelpetekst(entity)
    if entity ~= 0 then
        return ('%s · modell %s  \n[E] vec3 · [G] vec4 · [H] modell · [Backspace] avbryt')
            :format(typeNavn[GetEntityType(entity)] or 'Entitet', GetEntityModel(entity))
    end
    return 'Bakke/punkt  \n[E] vec3 · [G] vec4 (din heading) · [Backspace] avbryt'
end

local function stoppSikting()
    sikter = false
end

local function startSikting()
    if sikter then return stoppSikting() end
    sikter = true
    pcall(function() exports.ox_target:disableTargeting(true) end)

    CreateThread(function()
        local forrige, tekstFor = 0, nil

        while sikter do
            DisablePlayerFiring(cache.playerId, true)
            DisableControlAction(0, 24, true)
            DisableControlAction(0, KEY_VEC3, true)
            DisableControlAction(0, KEY_VEC4, true)
            DisableControlAction(0, KEY_MODELL, true)
            DisableControlAction(0, KEY_AVBRYT, true)
            DisableControlAction(0, KEY_AVBRYT2, true)

            local punkt, entity = raycast()
            entity = entity or 0

            if entity ~= forrige then
                if forrige ~= 0 and DoesEntityExist(forrige) then SetEntityDrawOutline(forrige, false) end
                if entity ~= 0 then
                    SetEntityDrawOutlineColor(0, 220, 255, 255)
                    SetEntityDrawOutline(entity, true)
                end
                forrige = entity
            end

            local tekst = punkt and hjelpetekst(entity) or 'Sikt på et objekt eller bakken  \n[Backspace] avbryt'
            if tekst ~= tekstFor then
                lib.showTextUI(tekst, { position = 'right-center' })
                tekstFor = tekst
            end

            if punkt then
                -- Treffpunktet (hvit) og entitetens origo (cyan) – origo er det som kopieres.
                DrawMarker(28, punkt.x, punkt.y, punkt.z, 0, 0, 0, 0, 0, 0, 0.05, 0.05, 0.05, 255, 255, 255, 200, false, false, 2, false, nil, nil, false)
                local maal = entity ~= 0 and GetEntityCoords(entity) or punkt
                if entity ~= 0 then
                    DrawMarker(28, maal.x, maal.y, maal.z, 0, 0, 0, 0, 0, 0, 0.08, 0.08, 0.08, 0, 220, 255, 220, false, false, 2, false, nil, nil, false)
                    DrawLine(punkt.x, punkt.y, punkt.z, maal.x, maal.y, maal.z, 0, 220, 255, 160)
                end

                if IsDisabledControlJustPressed(0, KEY_VEC3) then
                    kopier(tilVec3(maal))
                elseif IsDisabledControlJustPressed(0, KEY_VEC4) then
                    local h = entity ~= 0 and GetEntityHeading(entity) or GetEntityHeading(cache.ped)
                    kopier(tilVec4(maal, h))
                elseif entity ~= 0 and IsDisabledControlJustPressed(0, KEY_MODELL) then
                    kopier(tostring(GetEntityModel(entity)))
                end
            end

            if IsDisabledControlJustPressed(0, KEY_AVBRYT) or IsDisabledControlJustPressed(0, KEY_AVBRYT2) then
                sikter = false
            end

            Wait(0)
        end

        if forrige ~= 0 and DoesEntityExist(forrige) then SetEntityDrawOutline(forrige, false) end
        lib.hideTextUI()
        pcall(function() exports.ox_target:disableTargeting(false) end)
    end)
end

-- Meny ---------------------------------------------------------------------

local function visMeny()
    local entity = hentEntity()
    local c = GetEntityCoords(entity)
    local h = GetEntityHeading(entity)

    lib.registerContext({
        id = 'shift_vektor',
        title = 'Vektor-verktøy',
        options = {
            {
                title = 'Min posisjon – vec3',
                description = tilVec3(c),
                icon = 'location-dot',
                onSelect = function() kopierEgen(3) end,
            },
            {
                title = 'Min posisjon – vec4',
                description = tilVec4(c, h),
                icon = 'compass',
                onSelect = function() kopierEgen(4) end,
            },
            {
                title = 'Sikt på objekt',
                description = 'Sikt på et objekt, kjøretøy, ped eller bakken og kopier vektoren derfra',
                icon = 'crosshairs',
                onSelect = startSikting,
            },
        },
    })
    lib.showContext('shift_vektor')
end

RegisterCommand('vektor', function()
    if not erAdmin() then return end
    visMeny()
end, false)

RegisterCommand('vektorsikt', function()
    if not erAdmin() then return end
    startSikting()
end, false)

RegisterCommand('vec3', function()
    if not erAdmin() then return end
    kopierEgen(3)
end, false)

RegisterCommand('vec4', function()
    if not erAdmin() then return end
    kopierEgen(4)
end, false)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and sikter then
        sikter = false
        lib.hideTextUI()
    end
end)

TriggerEvent('chat:addSuggestion', '/vektor', 'Vektor-verktøy: velg vec3/vec4 eller sikt på et objekt')
TriggerEvent('chat:addSuggestion', '/vektorsikt', 'Sikt på et objekt og kopier vektoren (E vec3, G vec4, H modell)')
TriggerEvent('chat:addSuggestion', '/vec3', 'Kopier posisjonen din som vec3')
TriggerEvent('chat:addSuggestion', '/vec4', 'Kopier posisjonen din + heading som vec4')
