-- Shift: skjuler PC-skjermene i MRPD (NoPixel 4-MLO-et). Modellene er MLO-ets egne, så de kan
-- skjules i hele området uten å treffe andre bygg. Ytyp-ene er binære, derfor gjøres det her.
-- TV-ene (prop_tv_flat_michael) og CCTV-kontrollen står igjen.
local CENTER = vec3(446.0, -985.0, 30.0)
local RADIUS = 120.0
local MODELS = {
    `sm_op_prop_pc_monitor_01`,
    `sm_op_prop_pc_monitor_01_disp_prints`,
    `sm_op_prop_dispatch_monitors`,
    `sm_op_prop_dispatch_monitors_02`,
}

local function hide()
    for _, model in ipairs(MODELS) do
        RemoveModelHide(CENTER.x, CENTER.y, CENTER.z, RADIUS, model, false)
        CreateModelHideExcludingScriptObjects(CENTER.x, CENTER.y, CENTER.z, RADIUS, model, true)
    end
end

-- Gjentas hver gang du kommer inn i området, i tilfelle interiøret strømmes inn på nytt.
CreateThread(function()
    local inside = false
    while true do
        local near = #(GetEntityCoords(PlayerPedId()) - CENTER) < RADIUS + 80.0
        if near and not inside then hide() end
        inside = near
        Wait(near and 5000 or 3000)
    end
end)

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    for _, model in ipairs(MODELS) do RemoveModelHide(CENTER.x, CENTER.y, CENTER.z, RADIUS, model, false) end
end)
