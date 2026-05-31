if Config.Banking ~= 'shift_banking' then return end


---@param society string The society that the money will be added to
---@param price number The amount of money that will be added
---@param playerIdentifier string The identifier of the player that executes the action
function AddMoneyToSociety(society, price, playerIdentifier)
    if type(society) ~= 'string' or society == '' then return false end
    return exports['shift_banking']:AddSocietyMoney(society, price)
end

---@param society string The society that the money will be removed from
---@param price number The amount of money that will be removed
---@param playerIdentifier string The identifier of the player that executes the action
function RemoveMoneyFromSociety(society, price, playerIdentifier)
    if type(society) ~= 'string' or society == '' then return false end
    -- removeAccountMoney should check if the society has enough money but we will check it here too
    local money = exports['shift_banking']:GetSocietyAccountMoney(society) or 0
    if money < price then return false end

    local removed = exports['shift_banking']:RemoveSocietyMoney(society, price)
    return removed
end
