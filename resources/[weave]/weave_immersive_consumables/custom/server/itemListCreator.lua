local OxInventory = GetResourceState("ox_inventory") ~= 'missing'
local CreateItemsList = function()
    if Config.Framework == 'QBCore' then
        local qbItemsString = ''
        local qbShopItemsString = '\n-- FOR SHOP CONFIG --\n\n'
        local oxInventoryString = ''
        if OxInventory then oxInventoryString = '-- OX INVENTORY --\n\n' end    
        for k,v in pairs(Consumables) do
            if not v.itemlist_ignore then
                local itemString = k..' = {name = "'..k..'", label = "'..(v.label[Config.Language] or v.label.en or k)..'", weight = '..tostring(v.qbWeight or 200)..', type = "item"'..', image = "'..(v.image or 'tosti.png')..'", unique = false, useable = true, shouldClose = true, combinable = nil, description = "'..(v.description or 'Nice to eat')..'"},\n'
                qbItemsString = qbItemsString..itemString
                local shopItemString = '{name = "'..k..'",    price = '..tostring(v.price)..',  amount = 50, info = {}, type = "item"},\n'
                qbShopItemsString = qbShopItemsString..shopItemString
                if OxInventory then
                    local oxItemString = '["'..k..'"] = {\n\tlabel = "'..(v.label[Config.Language] or v.label.en or k)..'",\n\tweight = '..tostring(v.qbWeight or 200)..',\n\tstack = true,\n\tdescription = "'..(v.description or 'Nice to eat')..'"\n},\n'
                    oxInventoryString = oxInventoryString..oxItemString
                end
            end
        end  
        if OxInventory then qbItemsString = qbItemsString..oxInventoryString end
        qbItemsString = qbItemsString..qbShopItemsString
    
        return qbItemsString
    elseif Config.Framework == 'ESX' then   
        local esxItemsString = ' INSERT INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`) VALUES\n'
        local shopItems = '\n-- FOR SHOP CONFIG --\n\n'
        local oxInventoryString = ''
        if OxInventory then oxInventoryString = '-- OX INVENTORY --\n\n' end
        for k,v in pairs(Consumables) do
            if not v.itemlist_ignore then
                local itemString = '    ("'..k..'", "'..(v.label[Config.Language] or v.label.en or k)..'", '..tostring(v.esxWeight or 1)..', 0, 1),\n'
                esxItemsString = esxItemsString..itemString
                local shopItemString = '{\n    name = "'..k..'",\n    label = "'..(v.label[Config.Language] or v.label.en or k)..'",\n    price = '..tostring(v.price)..'\n},\n'
                shopItems = shopItems..shopItemString
                if OxInventory then
                    local oxItemString = '["'..k..'"] = {\n\tlabel = "'..(v.label[Config.Language] or v.label.en or k)..'",\n\tweight = '..tostring(v.esxWeight or 1)..',\n\tstack = true,\n\tdescription = "'..(v.description or 'Nice to eat')..'"\n},\n'
                    oxInventoryString = oxInventoryString..oxItemString
                end
            end
        end  
        if OxInventory then shopItems = oxInventoryString..shopItems end

        esxItemsString = esxItemsString:sub(2, -3)
        esxItemsString = esxItemsString..';'
    
        return esxItemsString, shopItems     
    end
end

local itemsList, itemsShop = CreateItemsList()

if Config.Framework == 'QBCore' then
    SaveResourceFile(GetCurrentResourceName(), 'additional/itemsList.lua', itemsList)
elseif Config.Framework == 'ESX' then  
    SaveResourceFile(GetCurrentResourceName(), 'additional/esxDbItems.sql', itemsList)
    SaveResourceFile(GetCurrentResourceName(), 'additional/itemsList.lua', itemsShop)
end
