local locales = LoadResourceFile(GetCurrentResourceName(), ('locales/%s.json'):format(Config.Locale))

if not locales then
    print(('^3[WARNING]^7 Locale file [%s.json] does not exist'):format(Config.Locale))
end

locales = json.decode(locales)

function Locale(localeName, ...)
    return locales[localeName] and locales[localeName]:format(...) or ("Locale [%s] does not exist"):format(localeName)
end