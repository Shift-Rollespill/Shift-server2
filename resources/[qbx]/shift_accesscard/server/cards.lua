-- In-memory cache, holdt konsistent ved a bli blanket synkront pa enhver skriving (utstedelse/
-- deaktivering/reaktivering/utlop). Ingen TTL - det finnes derfor aldri et "stale" vindu hvor
-- et deaktivert kort fortsatt fremstar som gyldig.
local cardCache = {}

--- Blanker cachen for et serienummer. Kalles etter ALLE skrivinger til shift_accesscard_cards.
---@param serial string
function InvalidateCardCache(serial)
    cardCache[serial] = nil
end

--- oxmysql (mysql2 under panseret) returnerer DATETIME/TIMESTAMP-kolonner som millisekund-epoke-
--- tall som standard (dateStrings er ikke skrudd pa i denne installasjonen) - IKKE som "YYYY-MM-DD
--- HH:MM:SS"-strenger. Uten denne konverteringen krasjer enhver sammenligning/formatering av en
--- dato hentet fra databasen (tall <= streng er en runtime-feil i Lua). Delt globalt (brukes ogsa
--- av server/callbacks.lua sin formatDate).
---@param value number|string|nil
---@return string?
function NormalizeDbDate(value)
    if type(value) == 'number' then
        return os.date('%Y-%m-%d %H:%M:%S', math.floor(value / 1000))
    end

    return value
end

local function rowIsExpired(row)
    local expiresAt = NormalizeDbDate(row.expires_at)
    return Config.CardExpiry.enabled and expiresAt and expiresAt <= os.date('%Y-%m-%d %H:%M:%S')
end

--- Henter et kort fra databasen (med cache). Lazy-utloper kortet (flipper status til 'expired')
--- hvis CardExpiry er pa og fristen er passert. Returnerer alltid fersk sannhet, aldri klientdata.
---@param serial string
---@return table? row
function GetCardBySerial(serial)
    if not serial or serial == '' then return nil end

    if type(serial) ~= 'string' or #serial > 32 then return nil end
    if cardCache[serial] and not rowIsExpired(cardCache[serial]) then return cardCache[serial] end

    local row = MySQL.single.await('SELECT * FROM shift_accesscard_cards WHERE serial_number = ?', { serial })

    if row and row.status == 'active' and rowIsExpired(row) then
        MySQL.update.await("UPDATE shift_accesscard_cards SET status = 'expired' WHERE serial_number = ?", { serial })
        row.status = 'expired'
        LogEvent('card_expired', { targetCitizenid = row.owner_citizenid, serial = serial })
    end

    cardCache[serial] = row or false
    return row
end

---@param citizenid string
---@return table[] rows alle kort (uansett status), nyeste forst
function GetPlayerCards(citizenid)
    return MySQL.query.await('SELECT * FROM shift_accesscard_cards WHERE owner_citizenid = ? ORDER BY issued_at DESC', { citizenid }) or {}
end

---@param player table qbx_core player object
---@return boolean
function CanIssueCards(player)
    local job = player.PlayerData.job
    local rule = job and Config.CardIssuers[job.name]
    return rule ~= nil and job.grade.level >= rule.minGrade
end

---@param player table qbx_core player object
---@return boolean
function CanAdminDoors(source)
    return source and source > 0 and (IsPlayerAceAllowed(source, 'admin') or IsPlayerAceAllowed(source, 'shift_accesscard.doors')) or false
end

function CanManageCards(player)
    if not player then return false end
    if CanAdminDoors(player.PlayerData.source) then return true end
    if GetResourceState('shift_management') == 'started' then
        return exports.shift_management:HasBossPermission(player.PlayerData.source, 'accesscard')
    end
    local job = player.PlayerData.job
    local rule = job and Config.CardManagers[job.name]
    return rule ~= nil and job.grade.level >= rule.minGrade
end

function CanManageCardOwner(actor, row)
    if not CanManageCards(actor) or not row then return false end
    if CanAdminDoors(actor.PlayerData.source) then return true end
    local data = actor.PlayerData
    if row.department ~= data.job.name or row.owner_citizenid == data.citizenid then return false end
    local target = exports.qbx_core:GetPlayerByCitizenId(row.owner_citizenid) or exports.qbx_core:GetOfflinePlayer(row.owner_citizenid)
    return target and target.PlayerData.job.name == data.job.name
        and target.PlayerData.job.grade.level < data.job.grade.level or false
end

--- Bygger det pene, lesbare serienummeret fra radens EGEN auto_increment-id (garantert unikt av
--- databasen selv - ingen tilfeldig generering, ingen kollisjon mulig, og dermed ingen "klarte
--- ikke a generere et unikt serienummer"-feil a fa i det hele tatt).
---@param department string
---@param id number
---@return string
local function buildSerial(department, id)
    local prefix = Config.SerialPrefix[department] or department:upper()
    return ('%s-%s-%06d'):format(prefix, os.date('%Y'), id)
end

--- Bygger den kosmetiske metadataen som legges pa inventory-itemet. ALDRI brukt til
-- sikkerhetsavgjorelser - kun til visning i inventar-tooltip og som referanse for hvilket
-- serienummer klienten skal spore opp naar kortet vises.
local function buildItemMetadata(row)
    return {
        serial = row.serial_number,
        department = row.department,
        firstName = row.first_name,
        lastName = row.last_name,
        rankLabel = row.rank_label,
        issuedAt = NormalizeDbDate(row.issued_at),
    }
end

local function deactivateOldCards(citizenid, department, reason, actorCitizenid, newSerial)
    local rows = MySQL.query.await("SELECT serial_number FROM shift_accesscard_cards WHERE owner_citizenid = ? AND department = ? AND status = 'active' AND serial_number <> ?", { citizenid, department, newSerial }) or {}

    for _, row in ipairs(rows) do
        MySQL.update.await("UPDATE shift_accesscard_cards SET status = 'inactive', deactivation_reason = ?, deactivated_at = CURRENT_TIMESTAMP, deactivated_by = ? WHERE serial_number = ?", { reason, actorCitizenid, row.serial_number })
        InvalidateCardCache(row.serial_number)
        LogEvent('card_deactivated', { actorCitizenid = actorCitizenid, targetCitizenid = citizenid, serial = row.serial_number, reason = reason })
    end
end

-- Enkel per-spiller rate limit mot spam av kortutskrifter (hver utskrift genererer serienummer,
-- skriver til databasen og gir et inventory-item).
local issueCooldown = {}
local ISSUE_COOLDOWN_MS = 10000

AddEventHandler('playerDropped', function()
    issueCooldown[source] = nil
end)

--- Skriver ut et nytt kort. actorSrc er alltid den som star ved terminalen; targetCitizenid er
--- hvem kortet gjelder for - nil/samme som actor = selvbetjening (krever CardIssuers), en annen
--- person = utstedelse pa vegne av andre (krever CardManagers, og personen ma vaere online).
---@param actorSrc number
---@param targetCitizenid string?
---@return { ok: boolean, message: string, card: table? }
local function issueCardInternal(actorSrc, targetCitizenid)
    local now = GetGameTimer()
    local availableAt = issueCooldown[actorSrc] or 0

    if now < availableAt then
        return { ok = false, message = 'Vent litt for du skriver ut et nytt kort.' }
    end

    issueCooldown[actorSrc] = now + ISSUE_COOLDOWN_MS

    local actor = exports.qbx_core:GetPlayer(actorSrc)
    if not actor then return { ok = false, message = 'Fant ikke spilleren.' } end

    local targetSrc = actorSrc
    local isSelf = not targetCitizenid or targetCitizenid == actor.PlayerData.citizenid

    if isSelf then
        if not CanIssueCards(actor) then
            return { ok = false, message = 'Du har ikke rettigheter til a skrive ut ditt eget kort.' }
        end
    else
        if not CanManageCards(actor) then
            return { ok = false, message = 'Du har ikke rettigheter til a skrive ut kort for andre.' }
        end

        local targetPlayer = exports.qbx_core:GetPlayerByCitizenId(targetCitizenid)
        if not targetPlayer then
            return { ok = false, message = 'Personen ma vaere pakoblet for a fa skrevet ut et kort.' }
        end

        targetSrc = targetPlayer.PlayerData.source
    end

    local target = exports.qbx_core:GetPlayer(targetSrc)
    if not target then return { ok = false, message = 'Fant ikke personen kortet gjelder for.' } end

    local job = target.PlayerData.job
    local department = job and job.name

    if not isSelf and not CanManageCardOwner(actor, {department=department, owner_citizenid=target.PlayerData.citizenid}) then
        return {ok=false, message='Du kan bare utstede kort til lavere rangerte ansatte i egen etat.'}
    end

    if not department or not Config.Departments[department] then
        return { ok = false, message = 'Personen har ikke en jobb som kan fa adgangskort.' }
    end

    local photoUrl = GetPlayerLatestPhoto(target.PlayerData.citizenid)
    if not photoUrl then
        return { ok = false, message = 'Du ma ta et bilde for adgangskortet kan skrives ut.' }
    end

    local charinfo = target.PlayerData.charinfo or {}
    local firstName = charinfo.firstname or ''
    local lastName = charinfo.lastname or ''
    local rankLabel = job.grade and job.grade.name or job.label

    -- Nytt kort far avdelingens FORSTE konfigurerte enhet som standard (f.eks. "Patrulje" for
    -- politiet) - kan endres etterpa i administrasjons-UI-en. Ingen enheter konfigurert = nil.
    local deptConfig = Config.Departments[department]
    local defaultUnit = deptConfig and deptConfig.units and deptConfig.units[1] and deptConfig.units[1].key or nil

    -- expires_at regnes ut INNI selve INSERT-en (raw SQL, ikke en bundet parameter) - a hente
    -- verdien tilbake til Lua forst via MySQL.scalar.await og sende den inn igjen feilet, fordi
    -- oxmysql returnerer DATETIME-kolonner som millisekund-epoke-tall, ikke som en DATETIME-streng,
    -- og MySQL godtar ikke det tallet tilbake som en gyldig dato. Config.CardExpiry.durationDays
    -- er en tallverdi fra var egen config (ikke spillerinndata), sa det er trygt a sette den
    -- direkte inn i spørringsteksten.
    local expiresAtSql = 'NULL'

    if Config.CardExpiry.enabled then
        local days = math.floor(tonumber(Config.CardExpiry.durationDays) or 0)
        expiresAtSql = ('DATE_ADD(NOW(), INTERVAL %d DAY)'):format(days)
    end

    -- serial_number er NOT NULL + UNIQUE (VARCHAR(32)), sa raden settes inn med UUID-en sin
    -- plassloese hex-form som midlertidig plassholder (32 tegn - passer eksakt, og kollisjon er
    -- praktisk talt umulig) - deretter bygges det pene, LESBARE serienummeret (PREFIX-AR-000123)
    -- fra radens egen auto_increment-id, som databasen selv garanterer er unik. Dette fjerner den
    -- gamle "prov tilfeldig tall pa nytt"-logikken (og feilmeldingen "klarte ikke a generere et
    -- unikt serienummer") fullstendig - den eneste maten dette kan feile pa na er en ekte
    -- databasefeil, som logges under.
    local ok, insertId = pcall(function()
        return MySQL.insert.await(([[
            INSERT INTO shift_accesscard_cards
                (serial_number, owner_citizenid, department, job_name, unit, access_level, permissions, photo_snapshot_url, first_name, last_name, rank_label, issued_by, expires_at)
            VALUES (REPLACE(UUID(), '-', ''), ?, ?, ?, ?, 1, JSON_ARRAY(), ?, ?, ?, ?, ?, %s)
        ]]):format(expiresAtSql), { target.PlayerData.citizenid, department, department, defaultUnit, photoUrl, firstName, lastName, rankLabel, actor.PlayerData.citizenid })
    end)

    if not ok or not insertId or insertId <= 0 then
        print(('^1[shift_accesscard]^7 IssueCard: klarte ikke a sette inn kortet i databasen: %s'):format(tostring(insertId)))
        LogEvent('card_issue_failed', { actorCitizenid = actor.PlayerData.citizenid, targetCitizenid = target.PlayerData.citizenid, reason = 'insert_failed', details = { error = tostring(insertId) } })
        return { ok = false, message = 'Klarte ikke a skrive kortet til databasen. Sjekk serverkonsollen (se etter "IssueCard: klarte ikke...").' }
    end

    local serial = buildSerial(department, insertId)
    MySQL.update.await('UPDATE shift_accesscard_cards SET serial_number = ? WHERE id = ?', { serial, insertId })

    -- Blank enhver (usannsynlig, men mulig) negativ cache-oppslag pa dette serienummeret fra for
    -- det fantes, slik at vi garantert leser det ferske skrevne raden og ikke et gammelt "finnes
    -- ikke"-resultat.
    InvalidateCardCache(serial)

    local row = GetCardBySerial(serial)
    local metadata = buildItemMetadata(row)
    local current = exports.qbx_core:GetPlayer(targetSrc)
    local sameOwner = current and current.PlayerData.citizenid == target.PlayerData.citizenid and current.PlayerData.job.name == department
    local itemName = deptConfig.item or 'access_card'
    local added = sameOwner and exports.ox_inventory:AddItem(targetSrc, itemName, 1, metadata)

    if not added then
        MySQL.update.await('DELETE FROM shift_accesscard_cards WHERE id = ?', { insertId })
        InvalidateCardCache(serial)
        LogEvent('card_issue_failed', { actorCitizenid = actor.PlayerData.citizenid, targetCitizenid = target.PlayerData.citizenid, serial = serial, reason = 'inventory_full' })
        return { ok = false, message = 'Personen har ikke plass i inventaret. Kortet ble ikke opprettet.' }
    end

    if Config.NewCardInvalidatesOldCards then
        deactivateOldCards(target.PlayerData.citizenid, department, 'REPLACED', actor.PlayerData.citizenid, serial)
        InvalidateCardCache(serial)
    end

    LogEvent('card_issued', { actorCitizenid = actor.PlayerData.citizenid, targetCitizenid = target.PlayerData.citizenid, serial = serial })

    return { ok = true, message = ('Adgangskort %s er skrevet ut.'):format(serial), card = GetCardBySerial(serial) }
end

local issuing = {}
function IssueCard(actorSrc, targetCitizenid)
    local actor = exports.qbx_core:GetPlayer(actorSrc)
    if not actor then return {ok=false, message='Fant ikke spilleren.'} end
    local cid = targetCitizenid or actor.PlayerData.citizenid
    if type(cid) ~= 'string' or #cid > 50 then return {ok=false, message='Ugyldig ansatt.'} end
    if issuing[cid] then return {ok=false, message='Et kort til denne personen skrives allerede ut. Vent litt.'} end
    issuing[cid] = true
    local ok, result = pcall(issueCardInternal, actorSrc, targetCitizenid)
    issuing[cid] = nil
    if not ok then
        print(('^1[shift_accesscard]^7 Kortutstedelse feilet: %s'):format(result))
        return {ok=false, message='Kortutstedelsen feilet. Prøv igjen om litt.'}
    end
    return result
end

---@param actorSrc number
---@param serial string
---@param reason string
---@return { ok: boolean, message: string }
function DeactivateCard(actorSrc, serial, reason)
    local actor = exports.qbx_core:GetPlayer(actorSrc)
    if not actor or not CanManageCards(actor) then
        return { ok = false, message = 'Du har ikke rettigheter til a deaktivere kort.' }
    end

    local validReasons = { LOST = true, STOLEN = true, REPLACED = true, EMPLOYMENT_TERMINATED = true, DAMAGED = true, SECURITY_INCIDENT = true, OTHER = true }
    if not validReasons[reason] then
        return { ok = false, message = 'Ugyldig arsak.' }
    end

    local row = GetCardBySerial(serial)
    if not row then
        return { ok = false, message = 'Fant ikke kortet.' }
    end

    if not CanManageCardOwner(actor, row) then return {ok=false, message='Du kan bare endre kort for lavere rangerte ansatte i egen etat.'} end

    if row.status ~= 'active' then
        return { ok = false, message = 'Kortet er ikke aktivt.' }
    end

    MySQL.update.await("UPDATE shift_accesscard_cards SET status = 'inactive', deactivation_reason = ?, deactivated_at = CURRENT_TIMESTAMP, deactivated_by = ? WHERE serial_number = ?", { reason, actor.PlayerData.citizenid, serial })
    InvalidateCardCache(serial)
    LogEvent('card_deactivated', { actorCitizenid = actor.PlayerData.citizenid, targetCitizenid = row.owner_citizenid, serial = serial, reason = reason })

    return { ok = true, message = ('Kort %s er deaktivert (%s).'):format(serial, reason) }
end

---@param actorSrc number
---@param serial string
---@return { ok: boolean, message: string }
function ReactivateCard(actorSrc, serial)
    local actor = exports.qbx_core:GetPlayer(actorSrc)
    if not actor or not CanManageCards(actor) then
        return { ok = false, message = 'Du har ikke rettigheter til a reaktivere kort.' }
    end

    local row = GetCardBySerial(serial)
    if not row then
        return { ok = false, message = 'Fant ikke kortet.' }
    end

    if not CanManageCardOwner(actor, row) then return {ok=false, message='Ingen tilgang til dette kortet.'} end
    if rowIsExpired(row) or row.deactivation_reason == 'EMPLOYMENT_TERMINATED' or row.deactivation_reason == 'REPLACED' then
        return {ok=false, message='Dette kortet må erstattes med et nytt kort.'}
    end
    if row.status == 'active' then
        return { ok = false, message = 'Kortet er allerede aktivt.' }
    end

    if row.status == 'expired' then
        return { ok = false, message = 'Kortet er utlopt og kan ikke reaktiveres - skriv ut et nytt.' }
    end

    MySQL.update.await("UPDATE shift_accesscard_cards SET status = 'active', deactivation_reason = NULL, reactivated_at = CURRENT_TIMESTAMP, reactivated_by = ? WHERE serial_number = ?", { actor.PlayerData.citizenid, serial })
    InvalidateCardCache(serial)
    LogEvent('card_reactivated', { actorCitizenid = actor.PlayerData.citizenid, targetCitizenid = row.owner_citizenid, serial = serial })

    return { ok = true, message = ('Kort %s er reaktivert.'):format(serial) }
end

---@param actorSrc number
---@param query string navn eller serienummer
---@return table[] resultater (maks 25)
function SearchCards(actorSrc, query)
    local actor = exports.qbx_core:GetPlayer(actorSrc)
    if not actor or not CanManageCards(actor) then return {} end

    query = tostring(query or ''):gsub('^%s*(.-)%s*$', '%1')
    if query == '' then return {} end

    return MySQL.query.await([[
        SELECT * FROM shift_accesscard_cards
        WHERE (serial_number LIKE ? OR first_name LIKE ? OR last_name LIKE ? OR owner_citizenid = ?) AND (? = 1 OR department = ?)
        ORDER BY issued_at DESC LIMIT 25
    ]], { '%' .. query .. '%', '%' .. query .. '%', '%' .. query .. '%', query, CanAdminDoors(actorSrc) and 1 or 0, actor.PlayerData.job.name }) or {}
end

---@param actorSrc number
---@param serial string
---@param accessLevel number
---@return { ok: boolean, message: string }
function SetCardAccessLevel(actorSrc, serial, accessLevel)
    local actor = exports.qbx_core:GetPlayer(actorSrc)
    if not actor or not CanManageCards(actor) then
        return { ok = false, message = 'Du har ikke rettigheter til dette.' }
    end

    local row = GetCardBySerial(serial)
    if not row then return { ok = false, message = 'Fant ikke kortet.' } end
    if not CanManageCardOwner(actor, row) then return {ok=false, message='Du kan bare endre kort for lavere rangerte ansatte i egen etat.'} end


    local valid = false
    for _, level in ipairs(Config.AccessLevels) do if level.level == accessLevel then valid = true end end
    if not valid then return {ok=false, message='Ugyldig tilgangsnivå.'} end
    MySQL.update.await('UPDATE shift_accesscard_cards SET access_level = ? WHERE serial_number = ?', { accessLevel, serial })
    InvalidateCardCache(serial)
    LogEvent('card_access_level_changed', { actorCitizenid = actor.PlayerData.citizenid, targetCitizenid = row.owner_citizenid, serial = serial, reason = tostring(accessLevel) })

    return { ok = true, message = 'Tilgangsniva oppdatert.' }
end

---@param actorSrc number
---@param serial string
---@param permissions string[]
---@return { ok: boolean, message: string }
function SetCardPermissions(actorSrc, serial, permissions)
    local actor = exports.qbx_core:GetPlayer(actorSrc)
    if not actor or not CanManageCards(actor) then
        return { ok = false, message = 'Du har ikke rettigheter til dette.' }
    end

    local row = GetCardBySerial(serial)
    if not row then return { ok = false, message = 'Fant ikke kortet.' } end
    if not CanManageCardOwner(actor, row) then return {ok=false, message='Du kan bare endre kort for lavere rangerte ansatte i egen etat.'} end


    if type(permissions) ~= 'table' or #permissions > #Config.KnownPermissions then return {ok=false, message='Ugyldige tilganger.'} end
    for _, permission in ipairs(permissions) do
        local valid = false
        for _, known in ipairs(Config.KnownPermissions) do if permission == known then valid = true end end
        if not valid then return {ok=false, message='Ukjent tilgang.'} end
    end
    MySQL.update.await('UPDATE shift_accesscard_cards SET permissions = ? WHERE serial_number = ?', { json.encode(permissions or {}) , serial })
    InvalidateCardCache(serial)
    LogEvent('card_permissions_changed', { actorCitizenid = actor.PlayerData.citizenid, targetCitizenid = row.owner_citizenid, serial = serial, details = permissions })

    return { ok = true, message = 'Tilganger oppdatert.' }
end

--- NB: kalt "unit" internt (kolonnenavn/eksportnavn) av historiske arsaker, men er "Avdeling" i
--- UI-en (Kripos/Patrulje/osv.) - IKKE etaten (politi/ambulanse), som ikke lenger er enderbar her.
---@param actorSrc number
---@param serial string
---@param unitKey string?
---@return { ok: boolean, message: string }
function SetCardUnit(actorSrc, serial, unitKey)
    local actor = exports.qbx_core:GetPlayer(actorSrc)
    if not actor or not CanManageCards(actor) then
        return { ok = false, message = 'Du har ikke rettigheter til dette.' }
    end

    local row = GetCardBySerial(serial)
    if not row then return { ok = false, message = 'Fant ikke kortet.' } end
    if not CanManageCardOwner(actor, row) then return {ok=false, message='Du kan bare endre kort for lavere rangerte ansatte i egen etat.'} end


    unitKey = unitKey ~= '' and unitKey or nil
    local dept = Config.Departments[row.department]
    local validUnit = not unitKey

    if dept and dept.units and unitKey then
        for _, unit in ipairs(dept.units) do
            if unit.key == unitKey then
                validUnit = true
                break
            end
        end
    end

    if not validUnit then
        return { ok = false, message = 'Ugyldig avdeling for denne etaten.' }
    end

    MySQL.update.await('UPDATE shift_accesscard_cards SET unit = ? WHERE serial_number = ?', { unitKey, serial })
    InvalidateCardCache(serial)
    LogEvent('card_unit_changed', { actorCitizenid = actor.PlayerData.citizenid, targetCitizenid = row.owner_citizenid, serial = serial, reason = tostring(unitKey) })

    return { ok = true, message = 'Avdeling oppdatert.' }
end

---@param serial string
---@return table[] siste 25 logglinjer for dette kortet
function GetCardHistory(serial)
    return MySQL.query.await('SELECT * FROM shift_accesscard_log WHERE serial_number = ? ORDER BY created_at DESC LIMIT 25', { serial }) or {}
end

local function formatDisplayDate(value)
    value = NormalizeDbDate(value)
    if not value then return nil end

    local text = tostring(value)
    local year, month, day = text:match('(%d+)-(%d+)-(%d+)')
    if not year then return text end

    return ('%02d.%02d.%s'):format(tonumber(day), tonumber(month), year)
end

--- Slar opp den lesbare etiketten for en enhets-nokkel (f.eks. 'kripos' -> 'Kripos') innenfor en
--- gitt avdeling. Delt globalt siden bade kort- og tjenestebevis-visningen trenger den.
---@param department string
---@param unitKey string?
---@return string? label
function UnitLabel(department, unitKey)
    if not unitKey then return nil end

    local dept = Config.Departments[department]
    if not dept or not dept.units then return nil end

    for _, unit in ipairs(dept.units) do
        if unit.key == unitKey then return unit.label end
    end

    return nil
end

--- Bygger visningsdata for kort-NUI-en. Slar ALLTID opp ferske data fra databasen - itemets
--- egen metadata brukes kun til a vite HVILKET serienummer som skal slas opp.
---@param serial string
---@return table? payload
function GetCardViewPayload(serial)
    local row = GetCardBySerial(serial)
    if not row then return nil end

    local dept = Config.Departments[row.department] or { label = row.department, color = '#333333' }

    return {
        serial = row.serial_number,
        department = row.department,
        departmentLabel = dept.label,
        departmentShortLabel = dept.shortLabel or dept.label,
        departmentColor = dept.color,
        departmentLogo = dept.logo,
        firstName = row.first_name,
        lastName = row.last_name,
        rankLabel = row.rank_label,
        unit = row.unit,
        unitLabel = UnitLabel(row.department, row.unit) or row.rank_label,
        photoUrl = row.photo_snapshot_url,
        status = row.status,
        deactivationReason = row.deactivation_reason,
        issuedAt = formatDisplayDate(row.issued_at),
        expiresAt = formatDisplayDate(row.expires_at),
        accessLevel = row.access_level,
        -- Brukes kun av web/ sin #hospital-card (se cardStyle-kommentaren i config/shared.lua) -
        -- default 'standard' betyr "bruk det vanlige politikort-oppsettet".
        cardStyle = dept.cardStyle or 'standard',
        cardSubLines = dept.cardSubLines or {},
        cardFooterLogo = dept.cardFooterLogo,
        cardFooterOrg = dept.cardFooterOrg,
    }
end

--- Fodselsdato for EIEREN av kortet - IKKE nodvendigvis den som fysisk holder/bruker det
--- (StrictCardOwner = false lar andre bruke et fysisk kort). Prover online spiller forst,
--- faller tilbake til players-tabellen (charinfo er JSON-tekst der) for offline eiere.
---@param citizenid string
---@return string? birthdate
function GetCitizenBirthdate(citizenid)
    local online = exports.qbx_core:GetPlayerByCitizenId(citizenid)
    if online and online.PlayerData.charinfo then
        return online.PlayerData.charinfo.birthdate
    end

    local raw = MySQL.scalar.await('SELECT charinfo FROM players WHERE citizenid = ?', { citizenid })
    if not raw then return nil end

    local ok, decoded = pcall(json.decode, raw)
    return ok and decoded and decoded.birthdate or nil
end

--- Bygger tjenestebevis-visningen for et GITT kort (brukt nar item brukes fysisk - viser alltid
--- EIERENS data, ikke nodvendigvis holderens). Se GetCardViewPayload for adgangskort-visningen.
---@param serial string
---@return table? payload
function GetServiceCertificatePayload(serial)
    local row = GetCardBySerial(serial)
    if not row then return nil end

    local dept = Config.Departments[row.department] or {}

    return {
        serial = row.serial_number,
        department = row.department,
        departmentLabel = dept.shortLabel or dept.label or row.department,
        departmentColor = dept.color,
        departmentLogo = dept.logo,
        firstName = row.first_name,
        lastName = row.last_name,
        birthdate = GetCitizenBirthdate(row.owner_citizenid),
        serviceNumber = GetOrAssignServiceNumber(row.owner_citizenid),
        photoUrl = row.photo_snapshot_url,
        issuedAt = formatDisplayDate(row.issued_at),
        expiresAt = formatDisplayDate(row.expires_at),
    }
end

exports('IssueCard', IssueCard)
exports('DeactivateCard', DeactivateCard)
exports('ReactivateCard', ReactivateCard)
exports('SetCardUnit', SetCardUnit)
exports('SearchCards', SearchCards)
exports('GetCardHistory', GetCardHistory)
exports('GetPlayerCards', GetPlayerCards)
exports('GetCardBySerial', GetCardBySerial)
exports('GetCardViewPayload', GetCardViewPayload)
exports('GetServiceCertificatePayload', GetServiceCertificatePayload)
exports('GetEmployeeProfile', function(citizenid)
    return { latestPhotoUrl = GetPlayerLatestPhoto(citizenid) }
end)
