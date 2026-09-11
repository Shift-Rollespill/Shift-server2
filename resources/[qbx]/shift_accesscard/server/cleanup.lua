-- Rydder automatisk bort kort som har vaert DEAKTIVERT ('inactive') lenger enn konfigurert i
-- Config.DeactivatedCardWipe (config/shared.lua). Kun 'inactive' - IKKE 'expired', som er en egen
-- tilstand personen fortsatt kan fornyes fra. Historikken i shift_accesscard_log slettes ALDRI -
-- kun selve kort-raden fjernes, sa gamle hendelser forblir sporbare selv etter at kortet er borte.

local function wipeOldDeactivatedCards()
    if not Config.DeactivatedCardWipe or not Config.DeactivatedCardWipe.enabled then return end

    local days = math.floor(tonumber(Config.DeactivatedCardWipe.afterDays) or 14)

    local rows = MySQL.query.await([[
        SELECT serial_number, owner_citizenid FROM shift_accesscard_cards
        WHERE status = 'inactive' AND deactivated_at IS NOT NULL AND deactivated_at <= DATE_SUB(NOW(), INTERVAL ? DAY)
    ]], { days }) or {}

    if #rows == 0 then return end

    for _, row in ipairs(rows) do
        MySQL.update.await('DELETE FROM shift_accesscard_cards WHERE serial_number = ?', { row.serial_number })
        InvalidateCardCache(row.serial_number)
        LogEvent('card_wiped', {
            actorCitizenid = 'system',
            targetCitizenid = row.owner_citizenid,
            serial = row.serial_number,
            reason = ('auto_wipe_after_%d_days'):format(days),
        })
    end

    print(('^3[shift_accesscard]^7 Fjernet %d deaktivert(e) kort som var eldre enn %d dager.'):format(#rows, days))
end

CreateThread(function()
    while not SchemaReady do Wait(50) end

    -- Kjor en gang med en gang ved oppstart (fanger opp kort som passerte fristen mens serveren
    -- var nede), deretter periodisk pa det konfigurerte intervallet.
    wipeOldDeactivatedCards()

    local intervalMs = math.floor((Config.DeactivatedCardWipe and Config.DeactivatedCardWipe.checkIntervalMinutes or 60) * 60000)

    while true do
        Wait(intervalMs)
        wipeOldDeactivatedCards()
    end
end)
