-- Image data uses bounded latent events, never the reliable event queue.
-- Only small metadata and acknowledgements use regular network events.
local uploads = {}
local maxBytes, chunkBytes = 84*1024*1024, 65536
local function reply(src,id,index,ok,reason)
    TriggerClientEvent('uz_autoshot:client:uploadAck',src,id,index,ok,reason)
end
RegisterNetEvent('uz_autoshot:server:beginUpload',function(id,total,bytes)
    local src=source
    if type(id)~='string' or #id>80 then return end
    if Customize.AceRestricted and not IsPlayerAceAllowed(src,'command.'..(Customize.Command or 'shotmaker')) then reply(src,id,0,false,'Missing command.shotmaker ACE') return end
    if type(total)~='number' or type(bytes)~='number' or total%1~=0 or bytes%1~=0 or bytes<1 or bytes>maxBytes or total~=math.ceil(bytes/chunkBytes) then reply(src,id,0,false,'Invalid upload size') return end
    local count=0 for _ in pairs(uploads) do count=count+1 end
    if count>=8 and not uploads[src] then reply(src,id,0,false,'Photo server busy; try again shortly') return end
    uploads[src]={id=id,total=total,bytes=bytes,received=0,parts={},next=1,expires=GetGameTimer()+120000}
    reply(src,id,0,true)
end)
RegisterNetEvent('uz_autoshot:server:uploadChunk',function(id,index,data)
    local src=source
    local upload=uploads[src]
    if not upload or upload.id~=id then reply(src,id,index,false,'Upload session missing') return end
    if upload.expires<GetGameTimer() or index~=upload.next or type(data)~='string' or #data>chunkBytes or #data==0 then uploads[src]=nil reply(src,id,index,false,'Invalid or expired upload chunk') return end
    upload.expires=GetGameTimer()+30000
    upload.parts[index]=data upload.next=index+1 upload.received=upload.received+#data
    if upload.received>upload.bytes then uploads[src]=nil reply(src,id,index,false,'Upload exceeded declared size') return end
    reply(src,id,index,true)
    if index==upload.total then
        uploads[src]=nil
        if upload.received~=upload.bytes then TriggerClientEvent('uz_autoshot:client:captureSaved',src,id,false,'Incomplete image upload') return end
        local ok,payload=pcall(json.decode,table.concat(upload.parts))
        if not ok or type(payload)~='table' or payload.requestId~=id then TriggerClientEvent('uz_autoshot:client:captureSaved',src,id,false,'Invalid capture metadata') return end
        -- Local event: source is explicit, never obtained from an asynchronous global.
        TriggerEvent('uz_autoshot:server:processCaptureLocal',src,payload)
    end
end)
AddEventHandler('playerDropped',function() uploads[source]=nil end)
CreateThread(function()
    while true do
        Wait(30000)
        for src,upload in pairs(uploads) do if upload.expires<GetGameTimer() then uploads[src]=nil end end
    end
end)
