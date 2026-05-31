----
-- NOTICE: This inventory integration is provided as-is.
-- TeamsGG does not provide official support for this integration.
----

if Config.Inventory ~= "tgiann-inventory" then return end

---@type table|nil
local framework = nil

if Config.Framework == "qb" or Config.Framework == "qbox" then
    framework = exports["qb-core"]:GetCoreObject()
elseif Config.Framework == "esx" then
    framework = exports["es_extended"]:getSharedObject()
end

--- Give a card item to player's inventory.
---@param playerId number The player's ID
---@param cardId number The card's unique ID
---@param cardNumber number The card number
---@param expirationDate number Expiration date in UNIX timestamp (ms)
---@param cvv string The CVV of the card
---@param displayName string The display name of the card
---@param accountType 'personal' | 'business' | 'shared' The type of account
---@return { success: boolean, message: string }
function GiveCardItem(playerId, cardId, cardNumber, expirationDate, cvv, displayName, accountType)
    if not playerId or not tonumber(playerId) then return { success = false, message = "Invalid player ID" } end
    if not cardNumber or #cardNumber ~= 16 then return { success = false, message = "Invalid card number" } end
    if not AccountTypeToCardItem[accountType] then return { success = false, message = "Invalid account type" } end

    local cardItem = AccountTypeToCardItem[accountType]

    local canCarryExists, canCarry = pcall(function()
        return exports["tgiann-inventory"]:CanCarryItem(playerId, cardItem, 1)
    end)

    if (canCarryExists and canCarry) or not canCarryExists then
        local success = exports["tgiann-inventory"]:AddItem(playerId, cardItem, 1, nil, {
            cardId = cardId,
            displayName = displayName,
            cardNumber = FormatCardNumber(cardNumber),
            expirationDate = os.date("%m/%y", expirationDate / 1000),
            cvv = cvv,
        })

        if success then
            return { success = true, message = "Card added to your inventory" }
        else
            return { success = false, message = "Failed to add card to your inventory" }
        end
    else
        return { success = false, message = "You do not have enough space in your inventory" }
    end
end

--- Registers debit card items as usable for the active framework.
---@param itemName string
local function registerUsableCardItem(itemName)
    if not framework then return end

    if Config.Framework == "qb" or Config.Framework == "qbox" then
        framework.Functions.CreateUseableItem(itemName, function(source, item)
            if item then
                TriggerClientEvent("banking:use-card-on-atm", source, item)
            end
        end)
    elseif Config.Framework == "esx" then
        framework.RegisterUsableItem(itemName, function(source, _, item)
            if item then
                TriggerClientEvent("banking:use-card-on-atm", source, item)
            end
        end)
    end
end

for i = 1, #Config.CardItems do
    registerUsableCardItem(Config.CardItems[i])
end
