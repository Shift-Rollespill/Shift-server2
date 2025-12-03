-- ========================= --
--- Resource Detection ---
-- ========================= --

Config = Config or {}

-- Resource integration flags (auto-detected via shared/resourceDetection.lua)
Config.HasBanking = false
Config.HasPhone = false

-- Detect tgg-banking resource
if GetResourceState('tgg-banking'):find('start') then
    Config.HasBanking = true
    debugPrint('tgg-banking resource detected - Banking integration enabled')
else
    Config.HasBanking = false
    debugPrint('tgg-banking resource not found - Banking integration disabled')
end

-- Detect yseries phone resource
if GetResourceState('yseries'):find('start') then
    Config.HasPhone = true
    debugPrint('yseries resource detected - Phone integration enabled')
else
    Config.HasPhone = false
    debugPrint('yseries resource not found - Phone integration disabled')
end
