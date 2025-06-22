if Config.Inventory ~= "qs-inventory" then return end

---@param item { info: { cardNumber: string } }
---@return string|nil
function GetCardNumberFromItem(item)
    return item?.info?.cardNumber or nil
end

function GetCardItems()
    local items = {}

    for _, itemName in ipairs(Config.CardItems) do
        local inventory = exports['qs-inventory']:getUserInventory()

        for itemname, itemdata in pairs(inventory) do
            if itemname == itemName then
                items[#items + 1] = itemdata
            end
        end
    end

    return items
end

RegisterNetEvent('banking:use-card-on-atm', function(cardItem)
    UseCardOnAtm(cardItem)
end)
