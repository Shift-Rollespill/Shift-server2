-- Felles for server og klient: er et punkt inne i en GTA-kartsone fra data/zones.lua?
function FriluftInZone(key, x, y)
    local boxes = FriluftZones[key]
    if not boxes then return false end
    for i = 1, #boxes do
        local b = boxes[i]
        if x >= b[1] and x <= b[3] and y >= b[2] and y <= b[4] then return true end
    end
    return false
end

-- list = Config.Hunting.zones / Config.Detector.beaches. Gir indeks og oppføring.
function FriluftZoneAt(list, pos)
    if not pos then return nil end
    for i, entry in ipairs(list) do
        if FriluftInZone(entry.zone, pos.x, pos.y) then return i, entry end
    end
end
