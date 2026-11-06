-- Mørkt kart om natten og under tak (tunneler, parkeringshus). Laget av cl-map sin kartskaper.
-- De mørke sidene strømmes som kartmrk_<r>_<c>.ytd og legges over de lyse med AddReplaceTexture,
-- så minimap og pausekart bytter uten restart. Tilstanden deles som LocalPlayer.state.kartMork
-- (cl-map bruker den til å velge mørkt tema i sitt kart også).

local NATT_FRA, NATT_TIL = 20, 6      -- klokkeslett (spilltid) for mørkt kart
local TAK_HOYDE = 25.0                -- hvor høyt det letes etter tak over spilleren
local VENT_INN, VENT_UT = 2500, 3000  -- ms under/uten tak før det byttes (broer skal ikke blinke)

local mork = false

local function sider(f)
    for r = 0, 2 do
        for c = 0, 1 do
            f(('minimap_%d_%d'):format(r, c), ('minimap_sea_%d_%d'):format(r, c),
              ('kartmrk_%d_%d'):format(r, c), ('kartmrk_sea_%d_%d'):format(r, c))
        end
    end
end

local function sett(ny)
    if ny == mork then return end
    mork = ny
    if ny then
        sider(function(_, _, txd)
            RequestStreamedTextureDict(txd, false)
        end)
        local frist = GetGameTimer() + 5000
        local alle
        repeat
            alle = true
            sider(function(_, _, txd)
                if not HasStreamedTextureDictLoaded(txd) then alle = false end
            end)
            if not alle then Wait(50) end
        until alle or GetGameTimer() > frist
        if not mork then return end
        sider(function(lys, lysSea, txd, tx)
            AddReplaceTexture(lys, lysSea, txd, tx)
            AddReplaceTexture(lysSea, lysSea, txd, tx)
        end)
    else
        sider(function(lys, lysSea, txd)
            RemoveReplaceTexture(lys, lysSea)
            RemoveReplaceTexture(lysSea, lysSea)
            SetStreamedTextureDictAsNoLongerNeeded(txd)
        end)
    end
    LocalPlayer.state:set('kartMork', ny, false)
end

local function erNatt()
    local h = GetClockHours()
    if NATT_FRA > NATT_TIL then return h >= NATT_FRA or h < NATT_TIL end
    return h >= NATT_FRA and h < NATT_TIL
end

-- Tak over spilleren: stråle rett opp. Treffer den noe innen TAK_HOYDE, er vi under tak.
local function underTak()
    local ped = PlayerPedId()
    local p = GetEntityCoords(ped)
    local test = StartShapeTestLosProbe(p.x, p.y, p.z + 1.0, p.x, p.y, p.z + TAK_HOYDE, 17, ped, 4) -- 1 = verden, 16 = objekter
    local status, treff
    repeat
        Wait(0)
        status, treff = GetShapeTestResult(test)
    until status ~= 1
    return treff == 1
end

CreateThread(function()
    local takSiden, friSiden = nil, nil
    while true do
        local tak = underTak()
        local naa = GetGameTimer()
        if tak then
            takSiden = takSiden or naa
            friSiden = nil
        else
            friSiden = friSiden or naa
            takSiden = nil
        end
        local iTunnel = takSiden and naa - takSiden >= VENT_INN
        local ute = friSiden and naa - friSiden >= VENT_UT
        if erNatt() or iTunnel then
            sett(true)
        elseif ute or not mork then
            sett(false)
        end
        Wait(500)
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() then sett(false) end
end)
