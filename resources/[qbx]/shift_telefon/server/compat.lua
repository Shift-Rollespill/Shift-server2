-- shift_telefon - exports med samme navn og argumenter som lb-phone, sa ressursene som bruker lb-phone
-- i dag (shift_payment, shift_nav, shift_moneywash, shift_bilkjop, shift-faktura, shift_banking,
-- ox_inventory, wasabi_ambulance, luxu_admin) bare trenger a bytte ressursnavn i fase 6.
if not Telefon then return end

local BANK_HINTS = { 'bank', 'faktura', 'fleeca', 'maze', 'ypay' }

--- Gjor et lb-phone-varsel om til vart format.
local function fromLb(data)
    local app = data.app and Config.LbAppMap[data.app] or nil
    local kind = 'notif'
    local hint = ((data.title or '') .. ' ' .. (data.icon or '') .. ' ' .. (data.app or '')):lower()
    for _, word in ipairs(BANK_HINTS) do
        if hint:find(word, 1, true) then app, kind = 'mobilbank', 'bank' break end
    end
    if app == 'mobilbank' then kind = 'bank' end
    return {
        app = app or 'meldinger',
        kind = kind,
        title = data.title or '',
        body = data.content or data.text or data.message or '',
    }
end

--- SendNotification(source eller telefonnummer, { app, title, content, icon, sound })
exports('SendNotification', function(target, data)
    if type(data) ~= 'table' then return false end
    local number = type(target) == 'string' and target or (type(target) == 'number' and Telefon.NumberOf(target))
    if not number then return false end
    return Telefon.Notify(number, fromLb(data))
end)

--- GetEquippedPhoneNumber(source) -> nummeret eller nil
exports('GetEquippedPhoneNumber', function(src)
    if type(src) ~= 'number' then return nil end
    return Telefon.NumberOf(src)
end)

--- SendMessage(fra, til, tekst) -> { channelId, messageId } som lb-phone. Avsenderen kan vaere et
--- NPC-nummer som ikke finnes som telefon (shift_moneywash gjor det).
exports('SendMessage', function(from, to, message)
    from, to = Telefon.CleanNumber(from), Telefon.CleanNumber(to)
    if not from or not to or type(message) ~= 'string' or message == '' then return nil end
    local threadId = Telefon.ThreadBetween(from, to) or Telefon.CreateThread({ from, to }, false)
    local id = Telefon.PostMessage(threadId, from, 'text', message:sub(1, 1000))
    return { channelId = threadId, messageId = id }
end)

-- Varsler fra klienten til egen telefon (klient-exporten SendNotification). Begrenset per minutt.
local recent = {}
RegisterNetEvent('shift_telefon:selfNotify', function(data)
    local src = source
    if type(data) ~= 'table' then return end
    local now = os.time()
    local list = recent[src] or {}
    for i = #list, 1, -1 do
        if now - list[i] > 60 then table.remove(list, i) end
    end
    if #list >= Config.NotificationsPerMinute then return end
    list[#list + 1] = now
    recent[src] = list

    local number = Telefon.NumberOf(src)
    if number then Telefon.Notify(number, fromLb(data)) end
end)

AddEventHandler('playerDropped', function()
    recent[source] = nil
end)
