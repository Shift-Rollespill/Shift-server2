--- Logger et event til (etter config) databasen, konsollen og/eller en Discord-webhook.
--- Kalles fra alle andre server-filer - aldri stille feiling som skjuler hva som skjedde.
---@param eventType string f.eks. 'card_issued', 'access_denied'
---@param data table { actorCitizenid?, targetCitizenid?, serial?, doorId?, reason?, details? }
function LogEvent(eventType, data)
    data = data or {}

    if Config.Logging.console then
        print(('^3[shift_accesscard]^7 %s | actor=%s target=%s serial=%s door=%s reason=%s'):format(
            eventType,
            tostring(data.actorCitizenid),
            tostring(data.targetCitizenid),
            tostring(data.serial),
            tostring(data.doorId),
            tostring(data.reason)
        ))
    end

    if Config.Logging.database then
        MySQL.insert('INSERT INTO shift_accesscard_log (event_type, actor_citizenid, target_citizenid, serial_number, door_id, reason, details) VALUES (?, ?, ?, ?, ?, ?, ?)', {
            eventType,
            data.actorCitizenid,
            data.targetCitizenid,
            data.serial,
            data.doorId,
            data.reason,
            data.details and json.encode(data.details) or nil,
        })
    end

    if Config.Logging.discord and Config.Logging.discord.enabled and Config.Logging.discord.webhookUrl ~= '' then
        PerformHttpRequest(Config.Logging.discord.webhookUrl, function() end, 'POST', json.encode({
            content = ('**%s**\nActor: `%s`\nTarget: `%s`\nSerial: `%s`\nDoor: `%s`\nReason: `%s`'):format(
                eventType,
                tostring(data.actorCitizenid),
                tostring(data.targetCitizenid),
                tostring(data.serial),
                tostring(data.doorId),
                tostring(data.reason)
            ),
        }), { ['Content-Type'] = 'application/json' })
    end
end
