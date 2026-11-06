-- /vec3 og /vec4: kopierer posisjonen din til utklippstavlen, klar til å lime
-- inn i config. Sitter du i et kjøretøy brukes kjøretøyets posisjon/heading.
-- Kun for admin (LocalPlayer.state.shiftAdmin, se shift_adminace).

local function fmt(n)
    return ('%.2f'):format(n)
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

RegisterCommand('vec3', function()
    if not erAdmin() then return end
    local c = GetEntityCoords(hentEntity())
    kopier(('vec3(%s, %s, %s)'):format(fmt(c.x), fmt(c.y), fmt(c.z)))
end, false)

RegisterCommand('vec4', function()
    if not erAdmin() then return end
    local entity = hentEntity()
    local c = GetEntityCoords(entity)
    kopier(('vec4(%s, %s, %s, %s)'):format(fmt(c.x), fmt(c.y), fmt(c.z), fmt(GetEntityHeading(entity))))
end, false)

TriggerEvent('chat:addSuggestion', '/vec3', 'Kopier posisjonen din som vec3')
TriggerEvent('chat:addSuggestion', '/vec4', 'Kopier posisjonen din + heading som vec4')
