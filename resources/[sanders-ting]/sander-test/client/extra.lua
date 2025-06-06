exports.ox_target:addBoxZone({
    coords = vec3(467.96, -1002.54, 29.69),
    size = vec3(1, 1, 1),
    rotation = 0.0,
    debug = false,
    options = {
        {
            name = 'ped_menu_open',
            icon = 'fas fa-user',
            label = 'Åpne klesmeny',
            onSelect = function()
                TriggerEvent("illenium-appearance:client:openClothingShop", OpenClothingShop)
            end
        }
    }
})
