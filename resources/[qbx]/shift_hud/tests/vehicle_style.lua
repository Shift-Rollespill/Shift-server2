local file = assert(io.open('resources/[qbx]/shift_hud/client/client.lua', 'r'))
local source = file:read('*a')
file:close()
local allowed = assert(source:match('(local VALID_VEHICLE_HUD_STYLES = %b{})'))
local callback = assert(source:match('(local function registerEnumSettingCallback.-\nend)'))
local handler, savedKey, savedValue, result
local env = setmetatable({
    RegisterNUICallback = function(_, fn) handler = fn end,
    saveHudSetting = function(key, value) savedKey, savedValue = key, value end,
    TriggerEvent = function() end, -- registerEnumSettingCallback varsler shift_radar via shift_hud:settingChanged
}, { __index = _G })
assert(load(allowed .. '\n' .. callback .. '\n' .. [[
registerEnumSettingCallback('setVehicleHudStyle', 'vehicleHudStyle', 'style', VALID_VEHICLE_HUD_STYLES)
]], 'vehicle_style', 't', env))()
for _, style in ipairs({ 'linear', 'circular' }) do
    handler({style = style}, function(value) result = value end)
    assert(result.status == 'ok' and savedKey == 'vehicleHudStyle' and savedValue == style)
end
handler({style = 'unknown'}, function(value) result = value end)
assert(result.status == 'error' and savedValue == 'circular')
print('PASS: gjeldende bilstiler (linear, circular) er akseptert and saved; invalid styles rejected')
