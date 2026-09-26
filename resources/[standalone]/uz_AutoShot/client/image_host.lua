local index=nil
local requestedAt=nil
local receivedAt=0
RegisterNetEvent('uz_autoshot:client:imageIndex',function(data)
    local ok,value=pcall(json.decode,data)
    if ok and type(value)=='table' then index=value requestedAt=nil receivedAt=GetGameTimer() end
end)
local function getIndex()
    if index and GetGameTimer()-receivedAt<300000 then return index end
    if not requestedAt then
        requestedAt=GetGameTimer()
        TriggerServerEvent('uz_autoshot:server:imageIndex')
    end
    local deadline=GetGameTimer()+15000
    while requestedAt and GetGameTimer()<deadline do Wait(10) end
    if requestedAt then requestedAt=nil end
    return index or {}
end
exports('getHostedPhotoIndex',getIndex)
RegisterNUICallback('getHostedPhotoIndex',function(_,cb) cb(getIndex()) end)

-- Warm the cache as soon as the client is ready, so the menu never has to wait on it.
CreateThread(getIndex)
