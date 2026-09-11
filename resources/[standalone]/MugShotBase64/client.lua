local nextId, requests = 0, {}
local busy = false

local function settle(id, answer)
    local request = requests[id]
    if not request then return end
    requests[id] = nil
    if request.handle then UnregisterPedheadshot(request.handle) end
    request.promise:resolve(answer)
end

function GetMugShotBase64(ped, transparent)
    if not ped or not DoesEntityExist(ped) or busy then return nil end
    busy = true
    nextId = nextId + 1
    local id = nextId
    -- Bruk spillets alfakanal, slik at hår og uniform ikke klippes av en segmenteringsmodell.
    local handle = transparent and RegisterPedheadshotTransparent(ped) or RegisterPedheadshot(ped)
    local deadline = GetGameTimer() + 5000
    while handle and (not IsPedheadshotReady(handle) or not IsPedheadshotValid(handle)) and GetGameTimer() < deadline do Wait(10) end
    if not handle or not IsPedheadshotReady(handle) or not IsPedheadshotValid(handle) then
        if handle then UnregisterPedheadshot(handle) end
        busy = false
        return nil
    end
    local answer = promise.new()
    requests[id] = {handle=handle, promise=answer}
    SetTimeout(10000, function() settle(id, nil) end)
    SendNUIMessage({type='convert', pMugShotTxd=GetPedheadshotTxdString(handle), transparent=transparent == true, id=id})
    local result = Citizen.Await(answer)
    busy = false
    return result
end
exports('GetMugShotBase64', GetMugShotBase64)

RegisterNUICallback('Answer', function(data, cb)
    local answer = type(data.Answer) == 'string' and data.Answer:match('^data:image/png;base64,') and data.Answer or nil
    settle(tonumber(data.Id), answer)
    cb('ok')
end)
AddEventHandler('onClientResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for id in pairs(requests) do settle(id, nil) end
    busy = false
end)
