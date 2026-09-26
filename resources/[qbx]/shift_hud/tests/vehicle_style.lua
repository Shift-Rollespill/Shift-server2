local file = assert(io.open('resources/[qbx]/shift_hud/client/client.lua', 'r'))
local source = file:read('*a')
file:close()
local allowed = assert(source:match('(local VALID_VEHICLE_HUD_STYLES = %b{})'))
local callback = assert(source:match('(local function registerEnumSettingCallback.-\nend)'))
local handler, savedKey, savedValue, result
local env = setmetatable({
    RegisterNUICallback = function(_, fn) handler = fn end,
    saveHudSetting = function(key, value) savedKey, savedValue = key, value end,
}, { __index = _G })
assert(load(allowed .. '\n' .. callback .. '\n' .. [[
registerEnumSettingCallback('setVehicleHudStyle', 'vehicleHudStyle', 'style', VALID_VEHICLE_HUD_STYLES)
]], 'vehicle_style', 't', env))()
for _, style in ipairs({ 'linear', 'circular', 'bars', 'speedometer-column' }) do
    handler({style = style}, function(value) result = value end)
    assert(result.status == 'ok' and savedKey == 'vehicleHudStyle' and savedValue == style)
end
handler({style = 'unknown'}, function(value) result = value end)
assert(result.status == 'error' and savedValue == 'speedometer-column')
print('PASS: new and existing vehicle styles are accepted and saved; invalid styles rejected')
