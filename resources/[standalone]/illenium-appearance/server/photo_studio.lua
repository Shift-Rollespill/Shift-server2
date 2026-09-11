lib.callback.register('illenium-appearance:server:canCapturePhotos',function(source)
    if GetConvar('uz_autoshot_ace_restricted','true') ~= 'true' then return true end
    return IsPlayerAceAllowed(source,'command.' .. GetConvar('uz_autoshot_command','shotmaker'))
end)
