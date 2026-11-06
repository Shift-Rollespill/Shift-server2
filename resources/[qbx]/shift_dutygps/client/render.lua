-- Opptegning og interpolering.
--
-- Klienten tar aldri stilling til hvem som er politi, pa vakt eller hva de heter -
-- den far ferdig state fra serveren og gjor kun to ting: holder blips i live, og
-- glatter bevegelsen mellom serveroppdateringene.

Blips = {}

---@type table<string, table>
local units = {}
local unitCount = 0

local myServerId

-- Korteste vei mellom to vinkler. 359 -> 1 blir +2 grader, ikke -358.
local function shortestDelta(from, to)
    return ((to - from + 180.0) % 360.0) - 180.0
end

local function applyName(blip, name)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName(name or '')
    EndTextCommandSetBlipName(blip)
end

-- Er denne enheten meg? Kjoretoyet jeg sitter i regnes som mitt eget blip ogsa nar
-- makkeren sitter pa (Trello: spilleren skal ikke se sin egen blip).
local function isSelf(id, unit)
    myServerId = myServerId or GetPlayerServerId(PlayerId())

    if id == 'p' .. myServerId then return true end

    if cache.vehicle then
        local netId = VehToNet(cache.vehicle)

        if netId and netId ~= 0 and id == 'v' .. netId then return true end
    end

    return false
end

-- Din egen blip vises kun i debug-modus. Uten den regelen ville den uansett ligget
-- rett oppa spillerpilen din og ikke fortalt deg noe.
local function shouldShow(id, unit)
    if Config.Debug then return true end

    return not isSelf(id, unit)
end

local function debugPrint(fmt, ...)
    if not Config.Debug then return end

    print('[shift_dutygps] ' .. (select('#', ...) > 0 and fmt:format(...) or fmt))
end

-- Outline er en sekundaerfarge pa blipen. Den ma settes pa nytt hver gang
-- hovedfargen endres, ellers forsvinner kanten nar en gruppe bytter eier.
local function applyOutline(blip)
    if not Config.ShowOutlineIndicator then return end

    ShowOutlineIndicatorOnBlip(blip, true)

    if Config.OutlineColour then
        local r, g, b = table.unpack(Config.OutlineColour)
        SetBlipSecondaryColour(blip, r or 0, g or 0, b or 0)
    end
end

local function createBlips(unit, x, y)
    local colour = unit.colour or Config.DefaultColor

    local main = AddBlipForCoord(x, y, 0.0)
    SetBlipSprite(main, Config.MainSprite)
    SetBlipColour(main, colour)
    SetBlipScale(main, Config.BlipScale + 0.0)
    SetBlipAsShortRange(main, Config.ShortRange == true)
    SetBlipDisplay(main, Config.BlipDisplay)
    ShowHeightOnBlip(main, Config.ShowHeightIndicator == true)

    if Config.BlipCategory then SetBlipCategory(main, Config.BlipCategory) end
    if Config.ShowFriendIndicator then ShowFriendIndicatorOnBlip(main, true) end

    -- GTA tegner selv retningstrekanten utenfor sirkelen, med et mellomrom imellom,
    -- og roterer den etter SetBlipRotation. Det er samme blip - ikke to.
    if Config.DirectionMode == 'native' then ShowHeadingIndicatorOnBlip(main, true) end

    applyOutline(main)

    applyName(main, unit.name)
    unit.main = main

    if Config.DirectionMode == 'sprite' then
        local dir = AddBlipForCoord(x, y, 0.0)
        SetBlipSprite(dir, Config.DirectionSprite)
        SetBlipColour(dir, colour)
        SetBlipScale(dir, Config.DirectionScale + 0.0)
        SetBlipAsShortRange(dir, Config.ShortRange == true)
        SetBlipDisplay(dir, Config.DirectionBlipDisplay)
        -- Tomt navn: retningsblippet skal ikke dukke opp som egen oppforing.
        applyName(dir, '')
        unit.dir = dir
    end

    unit.lastRotation = nil

    debugPrint('blip opprettet: "%s" (farge %d, antall %d)', unit.name or '?', colour, unit.count or 1)
end

local function destroyBlips(unit)
    if unit.main then
        RemoveBlip(unit.main)
        unit.main = nil

        debugPrint('blip fjernet: "%s"', unit.name or '?')
    end

    if unit.dir then
        RemoveBlip(unit.dir)
        unit.dir = nil
    end

    unit.lastRotation = nil
end

-- Hvor blippet star akkurat na, midt i en interpolering.
local function currentPosition(unit, now)
    if not unit.tx then return nil end

    local alpha = unit.dur > 0 and (now - unit.t0) / unit.dur or 1.0
    if alpha > 1.0 then alpha = 1.0 elseif alpha < 0.0 then alpha = 0.0 end

    return unit.fx + (unit.tx - unit.fx) * alpha,
        unit.fy + (unit.ty - unit.fy) * alpha,
        unit.fh + shortestDelta(unit.fh, unit.th) * alpha
end

---Navn, farge og antall. Kommer alltid for eller sammen med forste posisjon.
function Blips.meta(id, name, colour, count)
    local unit = units[id]

    if not unit then
        unit = {}
        units[id] = unit
        unitCount = unitCount + 1
    end

    unit.count = count or 1

    if unit.main then
        if unit.name ~= name then applyName(unit.main, name) end

        if unit.colour ~= colour then
            SetBlipColour(unit.main, colour)
            applyOutline(unit.main)

            if unit.dir then SetBlipColour(unit.dir, colour) end
        end
    end

    unit.name = name
    unit.colour = colour
end

---Ny maling fra serveren. Setter nytt interpoleringsmal, eller snapper ved teleport.
function Blips.position(id, x, y, heading, now)
    local unit = units[id]

    -- Posisjon uten metadata skal ikke skje, men vi lager ikke en navnlos blip av det.
    if not unit or not unit.name then return end

    local visible = shouldShow(id, unit)

    if visible and not unit.main then
        createBlips(unit, x, y)
        unit.fx, unit.fy, unit.fh = x, y, heading
        unit.tx, unit.ty, unit.th = x, y, heading
        unit.t0 = now
        unit.dur = Config.PositionUpdateInterval
        unit.lastUpdate = now
        unit.settled = false
        unit.lastStep = 0.0
        return
    elseif not visible and unit.main then
        destroyBlips(unit)
    end

    local curX, curY, curH = currentPosition(unit, now)

    if not curX then
        curX, curY, curH = x, y, heading
    end

    local dx, dy = x - curX, y - curY
    local distance = math.sqrt(dx * dx + dy * dy)

    -- Teleport: snap i stedet for a gli over halve kartet. Den smarte varianten
    -- snapper bare hvis spranget ogsa er mye storre enn forrige bevegelse, slik at
    -- fly og raske helikoptre fortsatt glir jevnt over terskelen.
    local snap = distance > Config.TeleportThreshold

    if snap and Config.SmartTeleport then
        snap = distance > (unit.lastStep or 0.0) * Config.SmartTeleportFactor
    end

    unit.lastStep = distance

    if snap then
        unit.fx, unit.fy, unit.fh = x, y, heading
    else
        unit.fx, unit.fy, unit.fh = curX, curY, curH
    end

    unit.tx, unit.ty, unit.th = x, y, heading
    unit.t0 = now
    unit.dur = Config.PositionUpdateInterval
    unit.lastUpdate = now
    unit.settled = false
    unit.stale = false
end

function Blips.remove(id)
    local unit = units[id]
    if not unit then return end

    destroyBlips(unit)
    units[id] = nil
    unitCount = unitCount - 1
end

function Blips.clear()
    for id, unit in pairs(units) do
        destroyBlips(unit)
        units[id] = nil
    end

    unitCount = 0
end

function Blips.count()
    return unitCount
end

-- Er enheten (spilleren eller kjoretoyet) strommet inn hos oss, folger blippet den ekte
-- posisjonen hver frame. Da henger det ikke etter i fart. Langt unna brukes serverens
-- posisjoner med interpolering som for. Oppslaget gjores pa nytt hvert sekund.
local function resolveEntity(id, unit, now)
    if unit.entityCheck and now - unit.entityCheck < 1000 then return unit.entity end
    unit.entityCheck = now
    local kind, num = id:sub(1, 1), tonumber(id:sub(2))
    local ent = 0
    if num then
        if kind == 'v' then
            if NetworkDoesNetworkIdExist(num) then ent = NetToVeh(num) end
        elseif kind == 'p' then
            local player = GetPlayerFromServerId(num)
            if player ~= -1 then ent = GetPlayerPed(player) end
        end
    end
    unit.entity = ent ~= 0 and DoesEntityExist(ent) and ent or nil
    return unit.entity
end

local function followEntity(unit, ent)
    local c, heading = GetEntityCoords(ent), GetEntityHeading(ent)
    unit.fx, unit.fy, unit.fh = c.x, c.y, heading
    SetBlipCoords(unit.main, c.x, c.y, 0.0)
    local rotation = math.floor(heading + 0.5) % 360
    if rotation ~= unit.lastRotation then
        unit.lastRotation = rotation
        if Config.DirectionMode == 'native' then SetBlipRotation(unit.main, rotation) end
    end
    if unit.dir then
        SetBlipCoords(unit.dir, c.x, c.y, 0.0)
        SetBlipRotation(unit.dir, rotation)
    end
end

-- Interpoleringsloop. Sover sa lenge det ikke finnes noe a tegne, og hopper over
-- enheter som allerede star stille pa malet sitt.
CreateThread(function()
    while true do
        if unitCount == 0 then
            Wait(500)
        else
            local now = GetGameTimer()

            for id, unit in pairs(units) do
                local age = now - (unit.lastUpdate or now)

                if age >= Config.RemoveTimeout then
                    -- Ingen oppdateringer pa lenge: fjern helt i stedet for a la et
                    -- spokelsesblip ligge igjen.
                    destroyBlips(unit)
                    units[id] = nil
                    unitCount = unitCount - 1
                elseif unit.main and resolveEntity(id, unit, now) then
                    followEntity(unit, unit.entity)
                    unit.settled = false -- fortsett interpoleringen herfra hvis enheten strommes ut
                elseif unit.main and unit.tx and not unit.settled then
                    local alpha = unit.dur > 0 and (now - unit.t0) / unit.dur or 1.0

                    if alpha >= 1.0 then
                        alpha = 1.0
                        -- Malet er natt. Vi ekstrapolerer aldri videre - blippet blir
                        -- staende her til neste oppdatering kommer.
                        unit.settled = true

                        if age >= Config.StaleTimeout and not unit.stale then
                            unit.stale = true
                            debugPrint('enhet "%s" er frosset (ingen oppdatering pa %d ms)',
                                unit.name or id, age)
                        end
                    end

                    local x = unit.fx + (unit.tx - unit.fx) * alpha
                    local y = unit.fy + (unit.ty - unit.fy) * alpha
                    local heading = unit.fh + shortestDelta(unit.fh, unit.th) * alpha

                    SetBlipCoords(unit.main, x, y, 0.0)

                    -- Rotasjonen har bare 1 graders opplosning, sa a sette den pa
                    -- nytt hver frame er rene bortkastede native-kall.
                    local rotation = math.floor(heading + 0.5) % 360
                    local rotationChanged = rotation ~= unit.lastRotation

                    if rotationChanged then unit.lastRotation = rotation end

                    if Config.DirectionMode == 'native' then
                        if rotationChanged then SetBlipRotation(unit.main, rotation) end
                    elseif unit.dir then
                        if Config.DirectionOffset ~= 0.0 then
                            -- GTA-heading: 0 = nord, forovervektor er (-sin, cos).
                            local radians = math.rad(heading)
                            SetBlipCoords(unit.dir,
                                x - math.sin(radians) * Config.DirectionOffset,
                                y + math.cos(radians) * Config.DirectionOffset,
                                0.0)
                        else
                            SetBlipCoords(unit.dir, x, y, 0.0)
                        end

                        if rotationChanged then SetBlipRotation(unit.dir, rotation) end
                    end
                end
            end

            Wait(0)
        end
    end
end)
