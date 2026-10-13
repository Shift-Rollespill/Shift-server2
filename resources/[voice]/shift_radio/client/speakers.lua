local props, wanted = {}, {}
local model = joaat('prop_cs_hand_radio')
RegisterNetEvent('shift_radio:client:groundRadios', function(radios)
    wanted = {}
    for _, radio in ipairs(radios) do wanted[radio.id] = radio.coords end
    for id, entity in pairs(props) do
        if not wanted[id] then DeleteEntity(entity); props[id] = nil end
    end
end)
CreateThread(function()
    while true do
        Wait(350)
        for id, position in pairs(wanted) do
            if not props[id] then
                lib.requestModel(model)
                -- The snapshot may have changed while the model was loading.
                if wanted[id] then
                    local found, ground = GetGroundZFor_3dCoord(position.x,position.y,position.z+1.0,false)
                    local z = found and math.abs(ground-position.z)<2.0 and ground or position.z
                    local entity = CreateObjectNoOffset(model,position.x,position.y,z+.035,false,false,false)
                    SetEntityRotation(entity,90.0,0.0,25.0,2,true)
                    FreezeEntityPosition(entity,true)
                    SetEntityCollision(entity,false,false)
                    props[id] = entity
                end
                SetModelAsNoLongerNeeded(model)
            end
        end
    end
end)
RegisterNetEvent('shift_radio:client:activeItemLost', function(id)
    if Radio.activeRadioId ~= id then return end
    if Radio.onRadio then Radio:leaveradio() end
    if Radio.usingRadio then TriggerEvent('shift_radio:client:remove') end
end)
AddEventHandler('onResourceStop',function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for _, entity in pairs(props) do DeleteEntity(entity) end
end)
RegisterNetEvent('shift_radio:client:accessories', function(slot)
    if type(slot) ~= 'number' then return end
    local ownedSlot = lib.callback.await('shift_radio:server:accessories', false, slot)
    if ownedSlot then exports.ox_inventory:openInventory('container', ownedSlot) end
end)
