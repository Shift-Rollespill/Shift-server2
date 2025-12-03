Config = Config or {}
Config.Crypto = Config.Crypto or {}

-- ============================= --
--- Cryptocurrency Configuration ---
-- ============================= --
-- WARNING: Maximum 20 enabled cryptocurrencies allowed
-- Exceeding this limit will suppress API calls (resource continues running)
--
-- Supported cryptocurrencies
-- Format: { symbol = { name, finnhubSymbol, enabled, minPurchase, maxPurchase, transactionFee, icon? } }
-- icon: Optional custom icon URL. If not provided, will use fallback placeholder
Config.Crypto.Currencies = {
    ['BTC'] = {
        name = 'Bitkon',
        finnhubSymbol = 'BINANCE:BTCUSDT', -- Finnhub exchange:pair format
        enabled = true,                    -- Set to false to disable price tracking
        minPurchase = 0.0001,
        maxPurchase = 100.0,
        transactionFee = 0.02, -- 2% transaction fee
        -- icon = 'https://example.com/ethereum.png', -- Optional custom icon URL
    },
    ['ETH'] = {
        name = 'Ethereum',
        finnhubSymbol = 'BINANCE:ETHUSDT',
        enabled = true,
        minPurchase = 0.001,
        maxPurchase = 1000.0,
        transactionFee = 0.02,
    },
    ['SOL'] = {
        name = 'Solana',
        finnhubSymbol = 'BINANCE:SOLUSDT',
        enabled = true,
        minPurchase = 0.01,
        maxPurchase = 10000.0,
        transactionFee = 0.02,
    },
    ['BNB'] = {
        name = 'Binance Coin',
        finnhubSymbol = 'BINANCE:BNBUSDT',
        enabled = true,
        minPurchase = 0.01,
        maxPurchase = 5000.0,
        transactionFee = 0.02,
    },
    ['ADA'] = {
        name = 'Cardano',
        finnhubSymbol = 'BINANCE:ADAUSDT',
        enabled = true,
        minPurchase = 1.0,
        maxPurchase = 100000.0,
        transactionFee = 0.02,
    },
    ['DOGE'] = {
        name = 'Dogecoin',
        finnhubSymbol = 'BINANCE:DOGEUSDT',
        enabled = true,
        minPurchase = 1.0,
        maxPurchase = 1000000.0,
        transactionFee = 0.02,
    },
    ['XRP'] = {
        name = 'Ripple',
        finnhubSymbol = 'BINANCE:XRPUSDT',
        enabled = true,
        minPurchase = 1.0,
        maxPurchase = 100000.0,
        transactionFee = 0.02,
    },
    ['MATIC'] = {
        name = 'Polygon',
        finnhubSymbol = 'BINANCE:MATICUSDT',
        enabled = true,
        minPurchase = 1.0,
        maxPurchase = 100000.0,
        transactionFee = 0.02,
    },
    ['DOT'] = {
        name = 'Polkadot',
        finnhubSymbol = 'BINANCE:DOTUSDT',
        enabled = true,
        minPurchase = 0.1,
        maxPurchase = 10000.0,
        transactionFee = 0.02,
    },
    ['AVAX'] = {
        name = 'Avalanche',
        finnhubSymbol = 'BINANCE:AVAXUSDT',
        enabled = true,
        minPurchase = 0.1,
        maxPurchase = 10000.0,
        transactionFee = 0.02,
    },
    ['LINK'] = {
        name = 'Chainlink',
        finnhubSymbol = 'BINANCE:LINKUSDT',
        enabled = true,
        minPurchase = 0.1,
        maxPurchase = 10000.0,
        transactionFee = 0.02,
    },
}

-- Fallback logo URL for cryptocurrencies without custom icon
Config.Crypto.FallbackLogo = 'https://cdn-icons-png.flaticon.com/512/5767/5767794.png'
