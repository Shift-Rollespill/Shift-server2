local active={}
RegisterNetEvent('uz_autoshot:server:protection',function(enabled)
    local src=source
    if enabled==true and Customize.AceRestricted and not IsPlayerAceAllowed(src,'command.'..Customize.Command) then return end
    if enabled~=true and not active[src] then return end
    active[src]=enabled==true or nil
    Player(src).state:set('uzPhotoStudio',enabled==true,true)
end)
AddEventHandler('playerDropped',function() active[source]=nil end)
AddEventHandler('onResourceStop',function(name)
    if name~=GetCurrentResourceName() then return end
    for src in pairs(active) do Player(src).state:set('uzPhotoStudio',false,true) end
end)
