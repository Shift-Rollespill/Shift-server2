Config = Config or {}

Config.DebugPrint = false -- Print debug messages to console

-- ============================= --
--- RECOMENDED TO LEAVE AS TRUE ---
-- ============================= --
Config.CheckForUpdates = true
Config.AutoImportSQL = true -- Automatically import/migrate database on server start

-- ============================= --
--- Trading Configuration ---
-- ============================= --
Config.Trading = {
    TradingFee = 0.001,             -- 0.1% fee on trades
    TransferFee = 0.001,            -- 0.1% fee on transfers
    MinTransferAmount = 0.00000001, -- Minimum crypto amount for transfer
}
