-- ============================= --
--- API Keys Configuration ---
-- ============================= --
-- WARNING: This file contains sensitive API keys
-- Never commit this file to public repositories
-- Keep this file secure and server-side only

Config = Config or {}
Config.ApiKeys = Config.ApiKeys or {}

-- Finnhub API Key
-- Get your free API key from: https://finnhub.io/register
Config.ApiKeys.Finnhub = GetConvar('marketsApiKey', '')
