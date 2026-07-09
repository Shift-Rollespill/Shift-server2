local CUSTOM_ZONE_RESOURCE = 'sander-test'
local CUSTOM_ZONE_FILE = 'zonenavn.json'
local CUSTOM_ROAD_MAX_DISTANCE = 85.0

local _storeRaw = nil
local _storeData = { areas = {}, roads = {} }

local function loadCustomStore()
    local raw = LoadResourceFile(CUSTOM_ZONE_RESOURCE, CUSTOM_ZONE_FILE)
    if not raw or raw == '' then
        return _storeData
    end

    if raw ~= _storeRaw then
        local ok, data = pcall(json.decode, raw)
        if ok and type(data) == 'table' then
            _storeData = {
                areas = type(data.areas) == 'table' and data.areas or {},
                roads = type(data.roads) == 'table' and data.roads or {},
            }
            _storeRaw = raw
        end
    end

    return _storeData
end

local function pointInPoly(px, py, poly)
    local inside, n = false, #poly
    local j = n

    for i = 1, n do
        local xi, yi = poly[i].x, poly[i].y
        local xj, yj = poly[j].x, poly[j].y
        if ((yi > py) ~= (yj > py)) and
           (px < (xj - xi) * (py - yi) / (yj - yi) + xi) then
            inside = not inside
        end
        j = i
    end

    return inside
end

local function polygonArea(poly)
    local sum = 0.0
    local n = #poly

    for i = 1, n do
        local p = poly[i]
        local q = poly[(i % n) + 1]
        sum = sum + (p.x * q.y) - (q.x * p.y)
    end

    return math.abs(sum) * 0.5
end

local function customAreaSize(area)
    if area.poly then return polygonArea(area.poly) end
    if area.r then return math.pi * area.r * area.r end
    return math.huge
end

local function customAreaContains(area, x, y)
    if area.poly then
        return pointInPoly(x, y, area.poly)
    elseif area.r then
        local dx, dy = x - area.cx, y - area.cy
        return (dx * dx + dy * dy) <= (area.r * area.r)
    end

    return false
end

local function findCustomArea(x, y)
    local store = loadCustomStore()
    local best, bestSize = nil, nil

    for _, area in ipairs(store.areas) do
        if customAreaContains(area, x, y) then
            local size = customAreaSize(area)
            if not best or size < bestSize then
                best = area
                bestSize = size
            end
        end
    end

    return best and best.name or nil
end

local function distToSegmentSquared(px, py, ax, ay, bx, by)
    local dx, dy = bx - ax, by - ay
    local lenSq = dx * dx + dy * dy
    local t = 0.0

    if lenSq > 0.0 then
        t = ((px - ax) * dx + (py - ay) * dy) / lenSq
        if t < 0.0 then
            t = 0.0
        elseif t > 1.0 then
            t = 1.0
        end
    end

    local cx, cy = ax + t * dx, ay + t * dy
    local ox, oy = px - cx, py - cy
    return ox * ox + oy * oy
end

local function findCustomRoad(x, y)
    local store = loadCustomStore()
    local bestName, bestDist = nil, CUSTOM_ROAD_MAX_DISTANCE * CUSTOM_ROAD_MAX_DISTANCE

    for _, road in ipairs(store.roads) do
        local points = road.points
        if type(points) == 'table' and #points >= 2 and road.name then
            for i = 1, #points - 1 do
                local a, b = points[i], points[i + 1]
                if a.x and a.y and b.x and b.y then
                    local dist = distToSegmentSquared(x, y, a.x, a.y, b.x, b.y)
                    if dist < bestDist then
                        bestDist = dist
                        bestName = road.name
                    end
                end
            end
        end
    end

    return bestName
end

---@param coords table
---@return string
function GetStreetAndZone(coords)
    if not coords then return 'Ukjent' end

    local x, y = coords.x, coords.y
    if not x or not y then return 'Ukjent' end

    local road = findCustomRoad(x, y)
    local zone = findCustomArea(x, y)

    if road and zone then
        return ('%s, %s'):format(road, zone)
    end

    return road or zone or 'Ukjent'
end
