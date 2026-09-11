--- Laster et base64 data-URI-bilde opp til Fivemanage og returnerer den hostede URL-en.
--- Samme teknikk som shift_mugshot_sync bruker - vi lagrer aldri råbase64 i databasen,
--- kun den ferdige URL-en (unngår enorme DB-rader og treg nettverkstrafikk ved oppslag).
---
--- Har en egen 15-sekunders "vaktbikkje"-tidsavbrudd: hvis Fivemanage aldri svarer i det hele
--- tatt (nettverksheng, DNS-problem, tjenesten nede), ville PerformHttpRequest sin callback
--- ALDRI blitt kalt, og Citizen.Await under ville hengt i uendelig tid - dette hang igjen HELE
--- shift_accesscard:takePhoto-kallet, som til slutt traff ox_lib sin egen (5 minutter lange)
--- klient-tidsavbrudd og viste en kryptisk "callback timed out"-feil til spilleren. Nå feiler
--- opplastingen raskt og tydelig i stedet.
---@param dataUri string
---@param filename string
---@return string? url
local function uploadPhotoToFivemanage(dataUri, filename)
    local p = promise.new()
    local settled = false

    local function resolveOnce(value)
        if settled then return end
        settled = true
        p:resolve(value)
    end

    SetTimeout(15000, function()
        if settled then return end
        print('^1[shift_accesscard]^7 Fivemanage-opplasting fikk aldri svar innen 15 sekunder - avbryter.')
        resolveOnce(nil)
    end)

    PerformHttpRequest('https://api.fivemanage.com/api/v3/file/base64', function(statusCode, body)
        if statusCode ~= 200 and statusCode ~= 201 then
            print(('^1[shift_accesscard]^7 Fivemanage-opplasting feilet (%s): %s'):format(statusCode, tostring(body)))
            return resolveOnce(nil)
        end

        local ok, decoded = pcall(json.decode, body)
        if not ok or not decoded or not decoded.data or not decoded.data.url then
            print('^1[shift_accesscard]^7 Fivemanage returnerte et uventet svar: ' .. tostring(body))
            return resolveOnce(nil)
        end

        resolveOnce(decoded.data.url)
    end, 'POST', json.encode({
        base64 = dataUri,
        filename = filename,
    }), {
        ['Content-Type'] = 'application/json',
        ['Authorization'] = Config.FivemanageApiKey,
    })

    return Citizen.Await(p)
end

--- Henter siste lagrede bilde-URL for en ansatt, eller nil hvis vedkommende aldri har tatt bilde.
---@param citizenid string
---@return string? url
function GetPlayerLatestPhoto(citizenid)
    return MySQL.scalar.await('SELECT latest_photo_url FROM shift_accesscard_profiles WHERE citizenid = ?', { citizenid })
end

local function randomServiceNumber()
    return ('%s%03d'):format(string.char(math.random(65, 90)), math.random(0, 999))
end

--- Tildeler et permanent tjenestenummer (stor bokstav + 3 sifre, f.eks. "A243") til en ansatt
--- første gang det trengs. IKKE knyttet til ett enkelt kort - dette er en personlig identitet
--- som blir stående uendret på tvers av senere kortutskrifter/fornyelser, akkurat som et ekte
--- politi-tjenestenummer. `service_number` har en UNIQUE-constraint (sql/install.sql), så
--- kollisjoner oppdages av databasen selv - vi prøver bare igjen med et nytt tilfeldig nummer.
---@param citizenid string
---@return string? serviceNumber
function GetOrAssignServiceNumber(citizenid)
    local existing = MySQL.scalar.await('SELECT service_number FROM shift_accesscard_profiles WHERE citizenid = ?', { citizenid })
    if existing then return existing end

    for _ = 1, 25 do
        local candidate = randomServiceNumber()

        local ok, affected = pcall(function()
            return MySQL.update.await(
                'UPDATE shift_accesscard_profiles SET service_number = ? WHERE citizenid = ? AND service_number IS NULL',
                { candidate, citizenid }
            )
        end)

        if ok and affected and affected > 0 then
            return candidate
        end

        if ok and affected == 0 then
            -- Fantes ikke profilrad, eller nummeret ble allerede satt av et konkurrerende kall - les på nytt.
            return MySQL.scalar.await('SELECT service_number FROM shift_accesscard_profiles WHERE citizenid = ?', { citizenid })
        end

        -- ok == false: kandidaten kolliderte med en annen ansatts UNIQUE tjenestenummer - prøv igjen.
    end

    print(('^1[shift_accesscard]^7 Klarte ikke å generere et unikt tjenestenummer for %s etter flere forsøk.'):format(citizenid))
    return nil
end

-- Enkel per-spiller rate limit mot spam av bildeopplastinger (hver opplasting går til en
-- ekstern tjeneste og skriver til databasen).
local photoCooldown = {}
local PHOTO_COOLDOWN_MS = 5000

--- Tar imot et ferskt bilde fra klienten, laster det opp og lagrer det som personens nyeste
--- profilbilde. Feiler opplastingen beholdes det gamle bildet uendret - vi overskriver aldri
--- et gyldig bilde med tomt/korrupt data.
---
--- targetServerId er valgfri: nil/samme som source = tar bilde av seg selv (alltid lov).
--- Et annet tall = tar bilde av en annen pålogget person i nærheten - krever CanManageCards,
--- siden det er en handling en supervisor gjør PÅ VEGNE AV en ansatt, ikke noe alle kan gjøre
--- mot hvem som helst.
---@param source number
---@param dataUri string
---@param targetServerId number?
---@return { ok: boolean, message: string, photoUrl: string? }
local function takePhoto(source, dataUri, targetServerId)
    local now = GetGameTimer()
    local availableAt = photoCooldown[source] or 0

    if now < availableAt then
        return { ok = false, message = 'Vent litt før du tar et nytt bilde.' }
    end

    photoCooldown[source] = now + PHOTO_COOLDOWN_MS

    if type(dataUri) ~= 'string' or dataUri == '' or not dataUri:match('^data:image/png;base64,[A-Za-z0-9+/=]+$') then
        return { ok = false, message = 'Klarte ikke å ta bilde. Prøv igjen.' }
    end

    if #dataUri > Config.MaxPhotoBytes then
        return { ok = false, message = 'Bildet er for stort.' }
    end

    local actor = exports.qbx_core:GetPlayer(source)
    if not actor then return { ok = false, message = 'Fant ikke spilleren.' } end

    local targetSrc = source

    if targetServerId and tonumber(targetServerId) ~= source then
        if not CanManageCards(actor) then
            return { ok = false, message = 'Du har ikke rettigheter til å ta bilde av andre ansatte.' }
        end

        targetSrc = tonumber(targetServerId)
    end

    local target = exports.qbx_core:GetPlayer(targetSrc)
    if not target or not target.PlayerData.citizenid then
        return { ok = false, message = 'Fant ikke personen bildet gjelder for.' }
    end

    if targetSrc ~= source then
        if not CanManageCardOwner(actor, {department=target.PlayerData.job.name, owner_citizenid=target.PlayerData.citizenid}) then
            return {ok=false, message='Du kan bare ta bilde for lavere rangerte ansatte i egen etat.'}
        end
        local a, b = GetPlayerPed(source), GetPlayerPed(targetSrc)
        if a == 0 or b == 0 or GetPlayerRoutingBucket(source) ~= GetPlayerRoutingBucket(targetSrc)
            or #(GetEntityCoords(a)-GetEntityCoords(b)) > Config.NearbyPhotoRange then
            return {ok=false, message='Personen er ikke lenger i nærheten.'}
        end
    end

    local citizenid = target.PlayerData.citizenid
    local url = uploadPhotoToFivemanage(dataUri, ('accesscard_%s_%s.png'):format(citizenid, os.time()))

    if not url then
        return { ok = false, message = 'Kunne ikke lagre bildet. Det gamle bildet (om noe) er fortsatt gyldig.' }
    end

    MySQL.update.await([[
        INSERT INTO shift_accesscard_profiles (citizenid, latest_photo_url)
        VALUES (?, ?)
        ON DUPLICATE KEY UPDATE latest_photo_url = VALUES(latest_photo_url), photo_updated_at = CURRENT_TIMESTAMP
    ]], { citizenid, url })

    LogEvent('photo_taken', { actorCitizenid = actor.PlayerData.citizenid, targetCitizenid = citizenid })

    local isSelf = targetSrc == source
    return {
        ok = true,
        message = isSelf and 'Bildet er lagret. Det brukes automatisk på neste kort du skriver ut.'
            or ('Bilde av %s %s er lagret.'):format(target.PlayerData.charinfo.firstname or '', target.PlayerData.charinfo.lastname or ''),
        photoUrl = url,
    }
end

lib.callback.register('shift_accesscard:takePhoto', function(source, dataUri, targetServerId)
    local ok, result = pcall(takePhoto, source, dataUri, targetServerId)

    if not ok then
        print(('^1[shift_accesscard]^7 takePhoto feilet: %s'):format(result))
        return { ok = false, message = 'Noe gikk galt på serveren. Sjekk serverkonsollen.' }
    end

    return result
end)

AddEventHandler('playerDropped', function()
    photoCooldown[source] = nil
end)
