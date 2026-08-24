if Config.Framework ~= 'qbox' then return end

debugPrint("QBX:Loading Framework")

local QBXPlayerData = exports.qbx_core:GetPlayerData()

PlayerData = {
    isLoggedIn = LocalPlayer.state.isLoggedIn,
    identifier = QBXPlayerData.citizenid,
    playerMoney = QBXPlayerData.money?.bank,
}

local lastBankingRefresh = 0
local function RefreshBankingUi()
    local now = GetGameTimer()
    if now - lastBankingRefresh < 500 then return end

    lastBankingRefresh = now
    SendNUIMessage({ action = 'ui:dashboard:refresh', internal = true })
    SendNUIMessage({ action = 'ui:banking:transactions:refresh', internal = true })
    SendNUIMessage({ action = 'ui:banking:transfers:refresh', internal = true })
end

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    PlayerData.isLoggedIn = true
    InitializeBanking()

    while not Loaded do Wait(100) end

    QBXPlayerData = exports.qbx_core:GetPlayerData()
    PlayerData.playerMoney = QBXPlayerData.money.bank
    PlayerData.identifier = QBXPlayerData.citizenid
end)

RegisterNetEvent('qbx_core:client:playerLoggedOut', function()
    PlayerData.isLoggedIn = false
    CloseBankingUI()
end)

AddEventHandler('onResourceStart', function(resourceName)
    if cache.resource ~= resourceName then return end
    if not PlayerData.isLoggedIn then return end
    while not Loaded do Wait(100) end

    QBXPlayerData = exports.qbx_core:GetPlayerData()
    PlayerData.playerMoney = QBXPlayerData.money.bank
    PlayerData.identifier = QBXPlayerData.citizenid
end)

RegisterNetEvent('QBCore:Client:OnMoneyChange', function(moneyType, amount, operation)
    if moneyType ~= 'bank' then return end

    if operation == 'add' then
        PlayerData.playerMoney = (PlayerData.playerMoney or 0) + amount
    elseif operation == 'remove' then
        PlayerData.playerMoney = (PlayerData.playerMoney or 0) - amount
    elseif operation == 'set' then
        PlayerData.playerMoney = amount
    end

    RefreshBankingUi()
end)

RegisterNetEvent('shift_banking:client:refresh', RefreshBankingUi)
