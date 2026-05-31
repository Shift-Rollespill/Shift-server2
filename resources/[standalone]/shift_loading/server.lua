RegisterNetEvent('shift_loading:requestResources', function()
    local src = source
    local resources = {}
    for i = 0, GetNumResources() - 1 do
        local name = GetResourceByFindIndex(i)
        if name and name ~= '' then
            table.insert(resources, name)
        end
    end
    TriggerClientEvent('shift_loading:receiveResources', src, resources)
end)
