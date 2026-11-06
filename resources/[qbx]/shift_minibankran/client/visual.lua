--[[
    Det åpne hullet i minibanken og frontpanelet som faller ut.

    I klippet blir minibankens front mørk og tom når den åpnes, og et mørkt
    metallpanel vipper ut og legger seg med baksiden opp på fortauet.
    Basespillet har ingen modell for noe av dette, så begge deler TEGNES
    her med DrawPoly i stedet:

      - hullet er et mørkt felt med "kassetthyller" rett oppå fronten
      - panelet er en tynn boks som hengsles i underkanten, vipper forover
        og blir liggende flatt, med ribber på baksiden

    Størrelsen følger fronten på hver minibankmodell (Config.atmFace), så
    panelet passer alltid hullet det kom fra. Ingenting må streames.
--]]

Visual = {}

local active = {}

--- @param a vector3
--- @param b vector3
--- @param c vector3
--- @param col number[]
local function tri(a, b, c, col)
    DrawPoly(a.x, a.y, a.z, b.x, b.y, b.z, c.x, c.y, c.z, col[1], col[2], col[3], col[4] or 255)
    DrawPoly(c.x, c.y, c.z, b.x, b.y, b.z, a.x, a.y, a.z, col[1], col[2], col[3], col[4] or 255)
end

--- Firkant, tegnet fra begge sider.
local function quad(a, b, c, d, col)
    tri(a, b, c, col)
    tri(a, c, d, col)
end

--- DrawPoly er ulyst, så om natta dempes fargene - ellers lyser panelet.
--- @return number
local function lightFactor()
    local h = GetClockHours()
    if h >= 21 or h < 5 then return Config.visual.nightFactor end
    if h >= 19 or h < 7 then return (1.0 + Config.visual.nightFactor) / 2 end
    return 1.0
end

local function shade(col, k)
    return { math.floor(col[1] * k), math.floor(col[2] * k), math.floor(col[3] * k), col[4] or 255 }
end

local function lerp(a, b, t) return a + (b - a) * t end

--- Hullet i fronten: mørk bakvegg, en litt lysere kant, og noen hyller
--- der kassettene satt.
--- Ytelse: hullet står stille, så hjørnene regnes ut én gang (her) i stedet
--- for hver frame; drawHole tegner bare de ferdige firkantene.
local function bakeHole(v)
    local f = v.face
    local out = v.outward * 0.002
    local quads = {}
    local function add(a, b, c, d, col) quads[#quads + 1] = { a, b, c, d, col } end

    add(f[1], f[2], f[3], f[4], 'hole')

    -- Kant rundt hullet
    local inset = 0.035
    local function inner(p, dx, dz) return p + v.right * dx + vec3(0.0, 0.0, dz) + out end
    local i1, i2 = inner(f[1], inset, inset), inner(f[2], -inset, inset)
    local i3, i4 = inner(f[3], -inset, -inset), inner(f[4], inset, -inset)
    add(f[1] + out, f[2] + out, i2, i1, 'holeEdge')
    add(f[2] + out, f[3] + out, i3, i2, 'holeEdge')
    add(f[3] + out, f[4] + out, i4, i3, 'holeEdge')
    add(f[4] + out, f[1] + out, i1, i4, 'holeEdge')

    -- Hyller (tomme kassettspor)
    for n = 1, 3 do
        local t = n / 4
        local a = lerp(i1, i4, t) + out
        local b = lerp(i2, i3, t) + out
        add(a, b, b + vec3(0.0, 0.0, 0.025), a + vec3(0.0, 0.0, 0.025), 'shelf')
    end
    return quads
end

local function drawHole(v, k)
    if v.holeK ~= k then
        local c = Config.visual.colors
        v.holeK = k
        v.holeCols = { hole = shade(c.hole, k), holeEdge = shade(c.holeEdge, k), shelf = shade(c.shelf, k) }
    end
    local cols = v.holeCols
    for i = 1, #v.hole do
        local q = v.hole[i]
        quad(q[1], q[2], q[3], q[4], cols[q[5]])
    end
end

--- Panelet ved vinkel theta (0 = står i fronten, 1 = ligger flatt).
local function drawPanel(v, t, k)
    local c = Config.visual.colors
    local theta = t * math.pi / 2
    local up = vec3(0.0, 0.0, 1.0)
    local n, r = v.outward, v.right

    -- Lengderetning og tykkelsesretning roterer rundt underkanten.
    local h = up * math.cos(theta) + n * math.sin(theta)
    local th = n * math.cos(theta) - up * math.sin(theta)

    local W, H, T = v.faceWidth + 0.05, v.faceHeight + 0.05, Config.visual.panelThickness

    -- Hengselpunktet glir ut fra fronten og ned til bakken mens det faller.
    local startO = v.faceBottom
    local endO = vec3(v.landing.x, v.landing.y, v.landing.z + T + 0.005)
    local o = lerp(startO, endO, t * t)

    local function P(x, y, z) return o + r * x + h * y + th * z end
    local hw = W / 2

    -- Baksiden (z=0) ender opp øverst når panelet ligger.
    local b1, b2, b3, b4 = P(-hw, 0, 0), P(hw, 0, 0), P(hw, H, 0), P(-hw, H, 0)
    local f1, f2, f3, f4 = P(-hw, 0, T), P(hw, 0, T), P(hw, H, T), P(-hw, H, T)

    quad(b1, b2, b3, b4, shade(c.panelBack, k))
    quad(f1, f2, f3, f4, shade(c.panelFront, k))

    local side = shade(c.panelEdge, k)
    quad(b1, b2, f2, f1, side)
    quad(b2, b3, f3, f2, side)
    quad(b3, b4, f4, f3, side)
    quad(b4, b1, f1, f4, side)

    -- Ribber på baksiden, slik panelet på fortauet har i klippet.
    local rib = shade(c.panelRib, k)
    local lift = th * -0.004
    local ribs = Config.visual.panelRibs
    for i = 1, ribs do
        local y = H * (i / (ribs + 1))
        local a, b = P(-hw * 0.78, y - 0.012, 0) + lift, P(hw * 0.78, y - 0.012, 0) + lift
        local cc, d = P(hw * 0.78, y + 0.012, 0) + lift, P(-hw * 0.78, y + 0.012, 0) + lift
        quad(a, b, cc, d, rib)
    end
end

--- @param entry table
--- @param geo table
--- @param instant? boolean
function Visual.add(entry, geo, instant)
    local landing = geo.panelEnd
    local v = {
        face = geo.face,
        faceBottom = geo.faceBottom,
        faceWidth = geo.faceWidth,
        faceHeight = geo.faceHeight,
        outward = geo.outward,
        -- Fra venstre mot høyre hjørne av fronten, så "innover" alltid
        -- peker inn i hullet uansett hvordan propen er rotert.
        right = norm(geo.face[2] - geo.face[1]),
        -- Hengselkanten lander litt ut fra veggen, og panelet strekker seg
        -- videre utover derfra.
        landing = vec3(
            geo.faceBottom.x + geo.outward.x * Config.visual.panelGap,
            geo.faceBottom.y + geo.outward.y * Config.visual.panelGap,
            landing.z),
        center = (geo.face[1] + geo.face[3]) / 2,
        start = instant and 0 or GetGameTimer(),
        drawPanel = Config.props.panel == 'draw',
        drawHole = Config.visual.hole,
    }
    if v.drawHole then v.hole = bakeHole(v) end
    entry.visual = v
    active[entry] = v
end

--- @param entry table
function Visual.remove(entry)
    active[entry] = nil
    entry.visual = nil
end

CreateThread(function()
    local k, nextLight = 1.0, 0
    while true do
        if next(active) then
            local ped = GetEntityCoords(cache.ped)
            local now = GetGameTimer()
            -- Ytelse: klokka trengs bare av og til.
            if now >= nextLight then k, nextLight = lightFactor(), now + 1000 end
            local dur = Config.visual.fallMs
            local near = false

            for _, v in pairs(active) do
                if #(ped - v.center) < Config.visual.drawDistance then
                    near = true
                    -- Ytelse: 32 DrawPoly per frame for hullet; hopp over når
                    -- minibanken ikke er på skjermen.
                    local c = v.center
                    if v.drawHole and (not IsSphereVisible or IsSphereVisible(c.x, c.y, c.z, 1.0)) then drawHole(v, k) end
                    if v.drawPanel then
                        local t = v.start == 0 and 1.0 or math.min((now - v.start) / dur, 1.0)
                        drawPanel(v, t, k)
                    end
                end
            end
            -- Ytelse: ingen åpen minibank innen tegneavstand -> sjekk igjen om et halvt sekund.
            Wait(near and 0 or 500)
        else
            Wait(500)
        end
    end
end)

-- /mbface viser hvor fronten/hullet havner på nærmeste minibank, så
-- Config.atmFace kan finjusteres. Kun med Config.debug.
if Config.debug then
    RegisterCommand('mbface', function()
        if not LocalPlayer.state.shiftAdmin then return end
        local pos = GetEntityCoords(cache.ped)
        for i = 1, #Config.atmModels do
            local atm = GetClosestObjectOfType(pos.x, pos.y, pos.z, 4.0, Config.atmModels[i], false, false, false)
            if atm ~= 0 then
                local toPed = pos - GetEntityCoords(atm)
                local fwd = GetEntityForwardVector(atm)
                local side = (toPed.x * fwd.x + toPed.y * fwd.y) >= 0 and 1 or -1
                local entry = {}
                Visual.add(entry, Props.geometry(atm, side), false)
                lib.print.info(('mbface: modell %s, side %d - vises i 15 s'):format(GetEntityModel(atm), side))
                SetTimeout(15000, function() Visual.remove(entry) end)
                return
            end
        end
        lib.print.warn('ingen minibank innen 4 m')
    end, false)
end
