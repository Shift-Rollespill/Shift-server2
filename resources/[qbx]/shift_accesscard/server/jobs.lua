-- QBCore:Server:OnJobUpdate er et lokalt (ikke-nettverkt) server-event trigget fra qbx_core
-- (server/player.lua) hver gang en spillers jobb ELLER grad endres - derfor AddEventHandler,
-- ikke RegisterNetEvent.
AddEventHandler('QBCore:Server:OnJobUpdate', function(source, job)
    if not Config.DisableCardsOnJobLoss then return end
    if not job or not job.name then return end

    local player = exports.qbx_core:GetPlayer(source)
    if not player then return end

    local citizenid = player.PlayerData.citizenid
    local rows = MySQL.query.await("SELECT serial_number, department FROM shift_accesscard_cards WHERE owner_citizenid = ? AND status = 'active'", { citizenid }) or {}

    for _, row in ipairs(rows) do
        -- Kortet gjelder en avdeling personen ikke lenger jobber i -> deaktiver.
        if row.department ~= job.name then
            MySQL.update.await("UPDATE shift_accesscard_cards SET status = 'inactive', deactivation_reason = 'EMPLOYMENT_TERMINATED', deactivated_at = CURRENT_TIMESTAMP, deactivated_by = 'system' WHERE serial_number = ?", { row.serial_number })
            InvalidateCardCache(row.serial_number)
            LogEvent('card_deactivated', { actorCitizenid = 'system', targetCitizenid = citizenid, serial = row.serial_number, reason = 'EMPLOYMENT_TERMINATED' })
        end
    end
end)

AddEventHandler('shift_management:server:employmentEnded', function(citizenid, jobName)
    if not Config.DisableCardsOnJobLoss then return end
    local rows = MySQL.query.await("SELECT serial_number FROM shift_accesscard_cards WHERE owner_citizenid = ? AND department = ? AND status = 'active'", {citizenid, jobName}) or {}
    for _, row in ipairs(rows) do
        MySQL.update.await("UPDATE shift_accesscard_cards SET status = 'inactive', deactivation_reason = 'EMPLOYMENT_TERMINATED', deactivated_at = CURRENT_TIMESTAMP, deactivated_by = 'system' WHERE serial_number = ?", {row.serial_number})
        InvalidateCardCache(row.serial_number)
        LogEvent('card_deactivated', {actorCitizenid='system', targetCitizenid=citizenid, serial=row.serial_number, reason='EMPLOYMENT_TERMINATED'})
    end
end)
