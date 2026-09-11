local lastRequest={}
RegisterNetEvent('uz_autoshot:server:imageIndex',function()
    local src=source
    local now=GetGameTimer()
    if lastRequest[src] and now-lastRequest[src]<1000 then return end
    lastRequest[src]=now
    local data=LoadResourceFile(GetCurrentResourceName(),'image-index.json') or '{}'
    TriggerLatentClientEvent('uz_autoshot:client:imageIndex',src,256000,data)
end)
AddEventHandler('playerDropped',function() lastRequest[source]=nil end)
