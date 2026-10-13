-- Blip på kartet for hver forhandler (Config.Dealerships[...].blip). Synlig for alle.
local blips = {}

CreateThread(function()
    for _, cfg in pairs(Config.Dealerships) do
        local b = cfg.blip
        if b and b.coords then
            local blip = AddBlipForCoord(b.coords.x, b.coords.y, b.coords.z)
            SetBlipSprite(blip, b.sprite or 832)
            SetBlipColour(blip, b.color or 3)
            SetBlipScale(blip, b.scale or 0.8)
            SetBlipDisplay(blip, 4)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentSubstringPlayerName(cfg.label)
            EndTextCommandSetBlipName(blip)
            blips[#blips + 1] = blip
        end
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for _, blip in ipairs(blips) do if DoesBlipExist(blip) then RemoveBlip(blip) end end
end)
