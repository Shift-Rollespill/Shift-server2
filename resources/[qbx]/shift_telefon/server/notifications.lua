-- shift_telefon - varsler: lagres pa telefonnummeret og leveres til den som har telefonen pa seg.
if not Telefon then return end

local LIMIT = 50

local function clip(v, max)
    v = tostring(v or ''):gsub('[%c]', ' ')
    return v:sub(1, max)
end

function Telefon.LoadNotifications(number)
    local rows = MySQL.query.await(([[
        SELECT id, app, kind, title, body, UNIX_TIMESTAMP(created_at) AS ts
        FROM telefon_notifications
        WHERE number = ? AND created_at > (NOW() - INTERVAL %d DAY)
        ORDER BY id DESC LIMIT %d
    ]]):format(Config.NotificationDays, LIMIT), { number }) or {}
    return rows
end

--- Finner spilleren som har telefonen med dette nummeret pa seg, og sjekker at det fortsatt stemmer.
function Telefon.CarrierOf(number)
    local src = Telefon.Carriers[number]
    if not src or not GetPlayerName(src) then
        Telefon.Carriers[number] = nil
        return nil
    end
    for _, item in ipairs(Telefon.PhonesOf(src)) do
        local meta = item.metadata
        if meta and (meta.number == number or meta.lbPhoneNumber == number) then return src end
    end
    Telefon.Carriers[number] = nil
    return nil
end

--- Lagrer et varsel og sender det til telefonen hvis noen har den pa seg.
--- data = { app = 'meldinger', kind = 'notif' | 'bank', title = '...', body = '...' }
function Telefon.Notify(number, data)
    if type(number) ~= 'string' or type(data) ~= 'table' then return false end
    local app = Config.KnownApps[data.app] and data.app or 'meldinger'
    local kind = data.kind == 'bank' and 'bank' or 'notif'
    local title, body = clip(data.title, 80), clip(data.body, 255)
    if title == '' and body == '' then return false end

    local id = MySQL.insert.await('INSERT INTO telefon_notifications (number, app, kind, title, body) VALUES (?, ?, ?, ?, ?)',
        { number, app, kind, title, body })

    local src = Telefon.CarrierOf(number)
    if src then
        TriggerClientEvent('shift_telefon:notify', src, { id = id, app = app, kind = kind, title = title, body = body })
    end
    return true
end

--- Nummeret til telefonen en spiller bruker (den som er apen, ellers den forste i inventaret).
function Telefon.NumberOf(src)
    local active = Telefon.Active[src]
    if active then return active.number end
    local item = Telefon.PhonesOf(src)[1]
    local meta = item and item.metadata
    return meta and (meta.number or meta.lbPhoneNumber)
end

RegisterNetEvent('shift_telefon:dismissNotification', function(id)
    local active = Telefon.Active[source]
    if not active or type(id) ~= 'number' then return end
    MySQL.update('DELETE FROM telefon_notifications WHERE id = ? AND number = ?', { id, active.number })
end)

RegisterNetEvent('shift_telefon:clearNotifications', function()
    local active = Telefon.Active[source]
    if not active then return end
    MySQL.update('DELETE FROM telefon_notifications WHERE number = ?', { active.number })
end)

-- Gamle varsler ryddes en gang i timen, ikke ved hver sporring.
CreateThread(function()
    while true do
        Wait(60 * 60 * 1000)
        if Telefon.Ready then
            MySQL.update(('DELETE FROM telefon_notifications WHERE created_at < (NOW() - INTERVAL %d DAY)'):format(Config.NotificationDays))
        end
    end
end)
