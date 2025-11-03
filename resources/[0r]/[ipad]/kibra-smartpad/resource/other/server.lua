lib.callback.register('Kibra:SmartPad:BuyTablet', function(source)
    local xPlayer = Resmon.Lib.GetPlayerFromSource(source)
    local paymentStatus = false

    if xPlayer then
        local PlayerBank = xPlayer.bank 
        local PlayerCash = xPlayer.cash
        local balance = PlayerBank
        local payType = 'bank'
        if PlayerBank <= PlayerCash then
            payType = 'cash'
            balance = PlayerCash
        end
        
        if balance >= Shared.SalesmanData.TabletPrice then
            xPlayer.RemoveMoney(payType, Shared.SalesmanData.TabletPrice) 
            exports["kibra-smartpad"]:GiveTablet(source)
            paymentStatus = true
        end
    end

    return paymentStatus
end)