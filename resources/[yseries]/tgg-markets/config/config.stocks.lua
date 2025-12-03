Config = Config or {}
Config.Stocks = Config.Stocks or {}

-- ============================= --
--- Stock Configuration ---
-- ============================= --
-- WARNING: Maximum 20 enabled stocks allowed
-- Exceeding this limit will suppress API calls (resource continues running)
--
-- Supported stocks
-- Format: { symbol = { name, enabled, minShares, maxShares, transactionFee, icon? } }
-- icon: Optional custom icon URL. If not provided, will use fallback placeholder
Config.Stocks.Symbols = {
    ['AAPL'] = {
        name = 'Apple Inc.',
        enabled = true, -- Set to false to disable price tracking
        minShares = 1,
        maxShares = 10000,
        transactionFee = 0.015, -- 1.5% transaction fee
        -- icon = 'https://example.com/apple.png', -- Optional custom icon URL
    },
    ['GOOGL'] = {
        name = 'Alphabet Inc.',
        enabled = true,
        minShares = 1,
        maxShares = 10000,
        transactionFee = 0.015,
        -- icon = 'https://example.com/google.png', -- Optional custom icon URL
    },
    ['MSFT'] = {
        name = 'Microsoft Corporation',
        enabled = true,
        minShares = 1,
        maxShares = 10000,
        transactionFee = 0.015,
        -- icon = 'https://example.com/microsoft.png', -- Optional custom icon URL
    },
    ['TSLA'] = {
        name = 'Tesla Inc.',
        enabled = true,
        minShares = 1,
        maxShares = 10000,
        transactionFee = 0.015,
    },
    ['AMZN'] = {
        name = 'Amazon.com Inc.',
        enabled = true,
        minShares = 1,
        maxShares = 10000,
        transactionFee = 0.015,
    },
    ['META'] = {
        name = 'Meta Platforms Inc.',
        enabled = true,
        minShares = 1,
        maxShares = 10000,
        transactionFee = 0.015,
    },
    ['NVDA'] = {
        name = 'NVIDIA Corporation',
        enabled = true,
        minShares = 1,
        maxShares = 10000,
        transactionFee = 0.015,
    },
    ['NFLX'] = {
        name = 'Netflix Inc.',
        enabled = true,
        minShares = 1,
        maxShares = 10000,
        transactionFee = 0.015,
    },
    ['AMD'] = {
        name = 'Advanced Micro Devices',
        enabled = true,
        minShares = 1,
        maxShares = 10000,
        transactionFee = 0.015,
    },
    ['INTC'] = {
        name = 'Intel Corporation',
        enabled = true,
        minShares = 1,
        maxShares = 10000,
        transactionFee = 0.015,
    },
    ['JPM'] = {
        name = 'JPMorgan Chase & Co.',
        enabled = true,
        minShares = 1,
        maxShares = 10000,
        transactionFee = 0.015,
    },
    ['V'] = {
        name = 'Visa Inc.',
        enabled = true,
        minShares = 1,
        maxShares = 10000,
        transactionFee = 0.015,
    },
    ['JNJ'] = {
        name = 'Johnson & Johnson',
        enabled = true,
        minShares = 1,
        maxShares = 10000,
        transactionFee = 0.015,
    },
    ['WMT'] = {
        name = 'Walmart Inc.',
        enabled = true,
        minShares = 1,
        maxShares = 10000,
        transactionFee = 0.015,
    },
}

-- Trading hours configuration (24-hour format)
Config.Stocks.TradingHours = {
    enabled = false,
    openTime = '09:30',  -- Market open time
    closeTime = '16:00', -- Market close time
    timezone = 'EST',    -- Timezone for trading hours
}

-- Fallback logo URL for stocks without custom icon
Config.Stocks.FallbackLogo = 'https://cdn-icons-png.flaticon.com/512/11735/11735047.png'
