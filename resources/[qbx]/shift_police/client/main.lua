Config = lib.load("data.config")
local activeLoop = false

CreateThread(function()
    local blipConfigs = Config.stationBlips
    if not blipConfigs then return end

    for i = 1, #blipConfigs do
        local blipConfig = blipConfigs[i]
        if blipConfig and blipConfig.enabled ~= false and blipConfig.coords then
            local coords = blipConfig.coords
            local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
            SetBlipSprite(blip, blipConfig.sprite or 60)
            SetBlipDisplay(blip, blipConfig.display or 4)
            SetBlipScale(blip, blipConfig.scale or 0.8)
            SetBlipColour(blip, blipConfig.color or 29)
            SetBlipAsShortRange(blip, blipConfig.shortRange ~= false)

            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(blipConfig.name or "Politiet")
            EndTextCommandSetBlipName(blip)
        end
    end
end)

AddEventHandler("ox_inventory:currentWeapon", function(weaponData)
    local ammo = weaponData?.ammo
    
    if not ammo or activeLoop then
        activeLoop = false
        return
    end
    
    activeLoop = true

    while ammo and activeLoop do
        Wait(0)

        if IsPedShooting(cache.ped) then
            TriggerEvent("ND_Police:playerJustShot", weaponData)
        end
    end
end)

AddEventHandler("ND_Police:playerUnloaded", function()
    LocalPlayer.state:set('isCuffed', false, true)
    LocalPlayer.state:set('isEscorted', false, true)
end)
