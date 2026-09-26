local lastRequest={}
RegisterNetEvent('uz_autoshot:server:imageIndex',function()
    local src=source
    local now=GetGameTimer()
    if lastRequest[src] and now-lastRequest[src]<1000 then return end
    lastRequest[src]=now
    local data=LoadResourceFile(GetCurrentResourceName(),'image-index.json') or '{}'
    TriggerLatentClientEvent('uz_autoshot:client:imageIndex',src,8000000,data)
end)
AddEventHandler('playerDropped',function() lastRequest[source]=nil end)

-- Manual capture mode: tell the client which of these candidate filenames don't
-- have a photo yet, so it only queues items actually missing one.
RegisterNetEvent('uz_autoshot:server:filterMissing',function(reqId,names)
    local src=source
    if type(reqId)~='string' or #reqId>40 or type(names)~='table' or #names>2000 then return end
    local missing={}
    for _,name in ipairs(names) do
        if type(name)=='string' and #name<=140 and not name:find('%.%.') then
            local ok,data=pcall(LoadResourceFile,GetCurrentResourceName(),'shots/'..name..'.png')
            if not ok or not data or #data<=32 then missing[#missing+1]=name end
        end
    end
    TriggerClientEvent('uz_autoshot:client:missingPhotos',src,reqId,missing)
end)
