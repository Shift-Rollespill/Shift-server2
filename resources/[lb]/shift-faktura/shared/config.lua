Config = {}

Config.LateFee = {
    percent      = 5,  -- % gebyr per eskaleringssteq
    graceDays    = 7,  -- dager etter forfall før første gebyr
    escalateDays = 2,  -- dager mellom hvert gebyrsteg etter første
}

Config.PersonalTransferFee = {
    freeLimit24h = 20000,
    yearlyLimit = 500000,
    feePercent = 1,
}
