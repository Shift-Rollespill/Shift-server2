Citizen.CreateThread(function()
    for i, v in pairs(Config.Weapons) do
        SetWeaponDamageModifier(v.weapon_name, v.damage_multiplier)
    end
end)

-- Disable headshots
Citizen.CreateThread(function()
    while true do
        -- Ytelse: var hvert 5. ms. Flagget sitter på peden; settes på nytt hvert
        -- sekund i tilfelle ny ped (respawn/modellbytte).
        Wait(1000)
        SetPedSuffersCriticalHits(PlayerPedId(-1), Config.Headshots)
    end
    
end)