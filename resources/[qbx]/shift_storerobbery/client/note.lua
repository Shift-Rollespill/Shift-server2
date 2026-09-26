exports('readSafeNote',function(data,slot)
    exports.ox_inventory:useItem(data,function(result)
        if not result then return end
        local item=result
        local code=item and item.metadata and tostring(item.metadata.code or '')
        if not code or not code:match('^%d%d%d%d$') then return end
        SetNuiFocus(true,true)
        SendNUIMessage({type='safeNote',code=code})
    end)
end)
RegisterNUICallback('closeNote',function(_,cb)
    SetNuiFocus(false,false)
    cb({})
end)
AddEventHandler('onResourceStop',function(name)
    if name==GetCurrentResourceName() then SetNuiFocus(false,false) end
end)
