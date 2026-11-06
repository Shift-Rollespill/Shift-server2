--[[
    Politivarsel via ps-dispatch.

    ps-dispatch har ingen egen minibank-alert (AtmRobbery finnes ikke), så
    vi bygger varselet selv på samme måte som dens egne alerts gjør og
    sender det til 'ps-dispatch:server:notify'. Koordinatene er minibankens,
    ikke spillerens, så blippen havner riktig selv om raneren har gått.
--]]

local function genderLabel()
    local ok, data = pcall(function() return exports.qbx_core:GetPlayerData() end)
    local g = ok and data and data.charinfo and data.charinfo.gender
    if g == nil then return nil end
    return (g == 1 or g == '1' or g == 'female') and 'Kvinne' or 'Mann'
end

local function streetLabel(c)
    local s1, s2 = GetStreetNameAtCoord(c.x, c.y, c.z)
    local street = GetStreetNameFromHashKey(s1)
    if s2 and s2 ~= 0 then street = street .. ' / ' .. GetStreetNameFromHashKey(s2) end
    local zone = GetLabelText(GetNameOfZone(c.x, c.y, c.z))
    return zone and zone ~= 'NULL' and (street .. ', ' .. zone) or street
end

--- @param coords vector3 minibankens posisjon
--- @param witness boolean true = et vitne ringte inn
--- @param opened? boolean true = minibanken er åpnet
local function sendAlert(coords, witness, opened)
    if GetResourceState('ps-dispatch') ~= 'started' then return end
    local cfg = Config.dispatch
    coords = vec3(coords.x, coords.y, coords.z)

    local info
    if witness then
        info = locale('dispatch.witness')
    elseif opened then
        info = locale('dispatch.opened')
    else
        info = locale('dispatch.started')
    end

    TriggerServerEvent('ps-dispatch:server:notify', {
        message = locale('dispatch.title'),
        codeName = 'atmrobbery',
        code = cfg.code or '10-90',
        icon = 'fas fa-money-bill-wave',
        priority = 1,
        information = info,
        coords = coords,
        gender = witness and genderLabel() or nil,
        street = streetLabel(coords),
        alertTime = cfg.alertTime or 10,
        alert = {
            radius = cfg.blip.radius or 0,
            sprite = cfg.blip.sprite or 500,
            color = cfg.blip.color or 1,
            scale = cfg.blip.scale or 1.2,
            length = cfg.blip.length or 2,
            sound = 'robberysound',
            offset = cfg.blip.radius and cfg.blip.radius > 0 or false,
            flash = cfg.blip.flash == true,
        },
        jobs = { 'leo' },
    })
end

RegisterNetEvent('shift_minibankran:client:dispatch', function(coords, witness, opened)
    if not coords then return end
    local ok, err = pcall(sendAlert, coords, witness == true, opened == true)
    if not ok then
        lib.print.warn(('politivarsel feilet: %s'):format(err))
    end
end)
