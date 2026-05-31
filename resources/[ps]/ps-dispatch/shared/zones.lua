local _locationZones = {
    -- Utenfor Oslo (sjekk disse først – mest spesifikke)
    { name = "Rena Leir",     minX = -3509, maxX = -818, minY = 1949, maxY = 4460 },
    { name = "Nystalsvarden", minX =  -535, maxX =  2115, minY = 4384, maxY = 6276 },
    { name = "Ila Fengsel",   minX =  1390, maxX =  2074, minY = 2209, maxY = 2861 },
    { name = "Gol",           minX = -1431, maxX =  1385, minY = 6164, maxY = 6912 },
    { name = "Hønefoss",      minX =  -225, maxX =  3052, minY = 2610, maxY = 3829 },
    { name = "Jevnaker",      minX =  1554, maxX =  2999, minY =  4321, maxY = 5329 },
    { name = "Tyrifjorden",   minX =  -249, maxX =  2401, minY =  3674, maxY = 4420 },
    { name = "Oslo Kraftverk", minX = 2086, maxX =  3162, minY =  1050, maxY = 2153 },
    -- Oslo by
    { name = "Holmenkollen",  minX = -2363, maxX =   488, minY =   115, maxY =  1007 },
    { name = "Oslo Lufthavn", minX =  -538, maxX =  -518, minY = -3772, maxY = -2092 },
    { name = "Oslo Havn",     minX =  -612, maxX =  1515, minY = -3661, maxY = -2348 },
    { name = "Ekeberg",       minX =  1198, maxX =  2261, minY = -2763, maxY = -1180 },
    { name = "Grünerløkka",   minX =  -480, maxX =   608, minY = -2041, maxY =  -1261 },
    { name = "Gamle Oslo",    minX =   592, maxX =  1182, minY = -2480, maxY = -1337 },
    { name = "Sentrum",       minX =  -171, maxX =   503, minY = -1167, maxY =   -700 },
    { name = "Bislett",       minX = -1607, maxX =  -539, minY = -1620, maxY =   -719 },
    { name = "Skøyen",        minX = -1907, maxX =  -667, minY =  -747, maxY =    -74 },
    { name = "Lysaker",       minX = -3738, maxX = -2615, minY =  -224, maxY =    697 },
    { name = "Stabæk",        minX = -3747, maxX = -2725, minY =   820, maxY =   1706 },
    { name = "Ullevål",       minX =  -621, maxX =   532, minY =  -660, maxY =     99 },
    { name = "Østensjø",      minX =   810, maxX =  1547, minY =  -789, maxY =   -185 },
}

---@param coords table
---@return string
function GetStreetAndZone(coords)
    if not coords then return "Ukjent" end
    local x, y = coords.x, coords.y
    if not x or not y then return "Ukjent" end
    for _, zone in ipairs(_locationZones) do
        if x >= zone.minX and x <= zone.maxX and y >= zone.minY and y <= zone.maxY then
            return zone.name
        end
    end
    local nearest, bestDist = nil, math.huge
    for _, zone in ipairs(_locationZones) do
        local cx = (zone.minX + zone.maxX) * 0.5
        local cy = (zone.minY + zone.maxY) * 0.5
        local dist = (x - cx) * (x - cx) + (y - cy) * (y - cy)
        if dist < bestDist then
            bestDist = dist
            nearest = zone.name
        end
    end
    return nearest or "Ukjent"
end
