-- Satt til true nar databaseskjemaet er klart - server/doorhook.lua venter pa dette for det
-- leser shift_accesscard_doors, slik at det threadet aldri kan rekke a spørre mot en tabell
-- som ikke er opprettet enna.
SchemaReady = false

-- Kjorer databaseskjemaet automatisk ved oppstart, samme monster som ox_doorlock selv bruker
-- for sin egen sql/ox_doorlock.sql (LoadResourceFile + MySQL.query). Idempotent.
--
-- Kjort STATEMENT-FOR-STATEMENT (ikke som en samlet blob): oxmysql sin multipleStatements-flagg
-- er ikke skrudd pa for denne serveren (se ox.cfg / oxmysql-config), sa a sende hele filen som
-- ett MySQL.query-kall ville kun kjort den forste CREATE TABLE-en og stille droppet resten.
MySQL.ready(function()
    local sql = LoadResourceFile(cache.resource, 'sql/install.sql')

    if not sql then
        print('^1[shift_accesscard]^7 Fant ikke sql/install.sql - databasen ble ikke satt opp.')
        return
    end

    for statement in sql:gmatch('[^;]+') do
        statement = statement:gsub('^%s*(.-)%s*$', '%1')

        if statement ~= '' then
            MySQL.query.await(statement)
        end
    end

    print('^2[shift_accesscard]^7 Database klar.')
    SchemaReady = true
end)

-- Registrerer selve item-bruken: viser enten TJENESTEBEVISET (politiets flip-badge, hardkodet
-- med henvisning til politiloven § 20 - gir ingen mening for andre etater) eller selve
-- ADGANGSKORTET (Config.Departments[dept].cardStyle == 'hospital' - per na kun ambulansen sitt
-- sykehus-ID-badge), avhengig av hvilken etat kortet tilhorer. Viser til deg selv, eller til
-- naermeste person hvis Config.AllowShowToOthers er pa og noen star tett innpa (som a fysisk
-- holde opp et ID-kort). Viser alltid EIERENS data, ikke holderens, siden et fysisk kort kan
-- vaere lant/stjalet (StrictCardOwner = false).
--
-- MERK: dette var tidligere den ENESTE veien inn til a vise noe som helst fra dette kortet i
-- spillet - ShowAccessCard/GetCardViewPayload fantes, men ble ALDRI faktisk kalt noe sted (kun
-- tjenestebeviset ble vist), sa den nye sykehus-kortstilen kunne ikke testes i spillet for na.
local function useAccessCard(source, item)
    local serial = item.metadata and item.metadata.serial

    if not serial then
        TriggerClientEvent('ox_lib:notify', source, { title = 'Adgangskort', description = 'Dette kortet mangler et gyldig serienummer.', type = 'error' })
        return
    end

    local cardPayload = GetCardViewPayload(serial)

    if not cardPayload then
        TriggerClientEvent('ox_lib:notify', source, { title = 'Adgangskort', description = 'Fant ikke kortet i registeret.', type = 'error' })
        return
    end

    local viewerSrc = source

    if Config.AllowShowToOthers then
        local closest = lib.callback.await('shift_accesscard:getClosestPlayer', source)

        if closest and closest ~= 0 then
            viewerSrc = closest
            TriggerClientEvent('ox_lib:notify', source, { title = 'Adgangskort', description = 'Du viser kortet til naermeste person.', type = 'inform' })
        end
    end

    if cardPayload.cardStyle == 'hospital' then
        TriggerClientEvent('shift_accesscard:client:showCard', viewerSrc, cardPayload)
        return
    end

    local certPayload = GetServiceCertificatePayload(serial)

    if not certPayload then
        TriggerClientEvent('ox_lib:notify', source, { title = 'Adgangskort', description = 'Fant ikke kortet i registeret.', type = 'error' })
        return
    end

    TriggerClientEvent('shift_accesscard:client:showCertificate', viewerSrc, certPayload)
end

-- Hver etat har sitt eget item (se `item` i config/shared.lua og data/items.lua i
-- ox_inventory), men alle bruker samme visnings-logikk over.
for _, dept in pairs(Config.Departments) do
    if dept.item then
        exports.qbx_core:CreateUseableItem(dept.item, useAccessCard)
    end
end
