--[[
    Ring-skillcheck kopiert fra shift_minibankran (client/minigame.lua + keyhint.lua
    + web/keyhint.html, web/progress.html). Brukes når man borer opp bankboksene.
    Spam E for å fylle ringen, ESC avbryter (teller som mislykket).
--]]

-- Samme verdier som Config.minigame / Config.widget i shift_minibankran
R68Ring = {
    minigame = {
        mode = 'tap',
        stages = 3,
        stageSeconds = 7.0,
        tapGain = 0.055,
        decayPerSecond = 0.085,
        tapCooldownMs = 85,
    },
    widget = {
        mode = 'screen',
        screenX = 0.497,
        screenY = 0.816,
        size = 144,
        supersample = 2,
        maxDistance = 14.0,
    },
}

--- Tastehintet nederst til høyre ("[E] TAP / [ESC] STOPP"), slik NoPixel
--- viser det mens man pryer.

local visible = false

--- @param rows { key: string, label: string }[]
function ShowKeyHint(rows)
    visible = true
    SendNUIMessage({ action = 'keyhint', rows = rows, visible = true })
end

function HideKeyHint()
    if not visible then return end
    visible = false
    SendNUIMessage({ action = 'keyhint', visible = false })
end

AddEventHandler('onResourceStop', function(resource)
    if resource == cache.resource then HideKeyHint() end
end)


--[[
    Ring-widgeten.

    Tegnes som en DUI-tekstur med DrawSprite, enten fast på skjermen
    (R68Ring.widget.mode = 'screen') eller låst til et punkt i verden ('world').

    SKARPHET: DUI-en tegnes i DOBBEL oppløsning (R68Ring.widget.supersample)
    og vises i halv størrelse på hele piksler - samme triks som ox_target
    bruker på sine prompts. GTA filtrerer teksturen bilineært, så 2:1
    nedskalering gir kantutjevning: buen og sirklene får glatte kanter i
    stedet for hakkete trappetrinn. progress.html er ren SVG med viewBox, så
    den tegnes skarpt i hvilken som helst oppløsning.

    RESPONS: ny verdi sendes til DUI-en samme frame som den endrer seg (ingen
    20 Hz-struping lenger), så ringen følger hvert E-trykk med en gang.
--]]

local TXD = 'shift_r68robbery_ring'
-- Ringsenteret ligger på y=112 i det 256-enhets lerretet (viewBox), mens
-- spriten sentreres på y=128. Andel av spritehøyden å skyve ned.
local ANCHOR_Y_FRAC = (128 - 112) / 256
-- Hele tilstanden (inkl. visible=true) sendes jevnlig i tilfelle DUI-siden
-- ikke var ferdig lastet da forrige melding kom.
local FULL_INTERVAL = 400

local dui, textureReady, duiSize, drawSize
local active, drawCoords = false, nil
local sweep, done, stages = 0.0, 0, 0
local lastSweep, lastDone, lastFull = -1, -1, 0

Minigame = {}

--- 'screen' tegnes i NUI (keyhint.html -> iframe med progress.html), i
--- skjermens egen oppløsning. 'world' bruker DUI-teksturen under.
local function useNui() return R68Ring.widget.mode == 'screen' end

local function nui(payload)
    payload.action = 'ring'
    SendNUIMessage(payload)
end

--- Pikselstørrelsen spriten skal ha på denne skjermen (partall).
--- @return number
local function spritePixels()
    local _, sh = GetActiveScreenResolution()
    local px = math.floor(R68Ring.widget.size * (sh / 1080) + 0.5)
    if px % 2 == 1 then px = px + 1 end
    return px
end

local function ensureTexture()
    if textureReady then return true end

    if not dui then
        drawSize = spritePixels()
        duiSize = drawSize * (R68Ring.widget.supersample or 2)
        local url = ('https://cfx-nui-%s/web/progress.html?v=%s'):format(cache.resource, GetGameTimer())
        dui = CreateDui(url, duiSize, duiSize)
    end

    if not IsDuiAvailable(dui) then return false end

    local txd = CreateRuntimeTxd(TXD)
    CreateRuntimeTextureFromDuiHandle(txd, 'progress', GetDuiHandle(dui))
    textureReady = true

    return true
end

local function send(payload)
    if useNui() then return nui(payload) end
    if not textureReady then return end
    SendDuiMessage(dui, json.encode(payload))
end

--- @param coords vector3 punktet widgeten låses til (brukes i 'world'-modus)
--- @param stageCount number
function Minigame.show(coords, stageCount)
    drawCoords = coords
    stages = stageCount
    sweep, done = 0.0, 0
    lastSweep, lastDone, lastFull = -1, -1, 0
    active = true

    if useNui() then
        nui({
            visible = true, stages = stages, done = 0, sweep = 0, key = 'E',
            size = R68Ring.widget.size, x = R68Ring.widget.screenX, y = R68Ring.widget.screenY,
        })
        return
    end

    ensureTexture()
end

--- @param newSweep number 0-1
--- @param newDone number antall ferdige trinn
function Minigame.set(newSweep, newDone)
    sweep = newSweep
    done = newDone

    -- Send med en gang, ikke vent på tegnetråden. Da kommer endringen fram
    -- i samme frame som E-trykket.
    if active and (useNui() or textureReady) and (done ~= lastDone or math.abs(sweep - lastSweep) >= 0.002) then
        send({ sweep = sweep, done = done })
        lastSweep, lastDone = sweep, done
    end
end

function Minigame.hide()
    if not active then return end
    active = false
    drawCoords = nil
    send({ visible = false })
end

CreateThread(function()
    while true do
        if active and useNui() then
            -- NUI tegner selv; bare send hele tilstanden av og til i tilfelle
            -- siden lastet på nytt.
            local now = GetGameTimer()
            if now - lastFull >= 1000 then
                send({ visible = true, stages = stages, done = done, sweep = sweep, key = 'E' })
                lastFull, lastSweep, lastDone = now, sweep, done
            end
            Wait(100)
        elseif active and ensureTexture() then
            local now = GetGameTimer()

            if now - lastFull >= FULL_INTERVAL then
                send({ visible = true, stages = stages, done = done, sweep = sweep, key = 'E' })
                lastFull, lastSweep, lastDone = now, sweep, done
            end

            local sw, sh = GetActiveScreenResolution()

            local w, h = drawSize / sw, drawSize / sh

            if R68Ring.widget.mode == 'screen' then
                -- Legg spriten på hele piksler, ellers blir den uskarp.
                local cx = math.floor(sw * R68Ring.widget.screenX + 0.5)
                local cy = math.floor(sh * R68Ring.widget.screenY + drawSize * ANCHOR_Y_FRAC + 0.5)
                DrawSprite(TXD, 'progress', cx / sw, cy / sh, w, h, 0.0, 255, 255, 255, 255)
            elseif drawCoords and #(GetEntityCoords(cache.ped) - drawCoords) <= R68Ring.widget.maxDistance then
                SetDrawOrigin(drawCoords.x, drawCoords.y, drawCoords.z, 0)
                DrawSprite(TXD, 'progress', 0.0, ANCHOR_Y_FRAC * h, w, h, 0.0, 255, 255, 255, 255)
                ClearDrawOrigin()
            end

            Wait(0)
        else
            Wait(200)
        end
    end
end)

-- Lag DUI-en med en gang ressursen starter, så siden er ferdig lastet
-- første gang noen pryer.
CreateThread(function()
    Wait(1000)
    if not useNui() then ensureTexture() end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= cache.resource then return end
    if dui then DestroyDui(dui) end
end)


---------------------------------------------------------------------------
-- Selve skillchecken (samme tap-logikk som minibankranet)
---------------------------------------------------------------------------
local CONTROL_E = 38
local CONTROL_ESC = 200

--- Kjører ringen til alle trinn er fylt eller spilleren avbryter.
--- @param coords vector3
--- @return boolean success
function R68Ring.run(coords)
    local cfg = R68Ring.minigame
    local stages = cfg.stages
    local done, sweep = 0, 0.0
    local lastTap, lastFrame = 0, GetGameTimer()
    local success = false

    Minigame.show(coords, stages)
    ShowKeyHint({
        { key = 'E', label = 'TRYKK' },
        { key = 'ESC', label = 'LUKK' },
    })

    while true do
        Wait(0)
        local now = GetGameTimer()
        local dt = (now - lastFrame) / 1000
        lastFrame = now

        DisableControlAction(0, CONTROL_ESC, true)
        DisableControlAction(0, 199, true)
        for _, c in ipairs({ 30, 31, 32, 33, 34, 35 }) do DisableControlAction(0, c, true) end

        if IsControlJustPressed(0, CONTROL_ESC) or IsDisabledControlJustPressed(0, CONTROL_ESC)
            or IsEntityDead(cache.ped) then
            break
        end

        if cfg.mode == 'tap' then
            sweep = sweep - cfg.decayPerSecond * dt
            if sweep < 0.0 then sweep = 0.0 end
            if (IsControlJustPressed(0, CONTROL_E) or IsDisabledControlJustPressed(0, CONTROL_E))
                and now - lastTap >= cfg.tapCooldownMs then
                lastTap = now
                sweep = sweep + cfg.tapGain
            end
        else
            sweep = sweep + dt / cfg.stageSeconds
        end

        if sweep >= 1.0 then
            sweep = 0.0
            done = done + 1
            Minigame.set(0.0, done)
            if done >= stages then
                Wait(260)
                success = true
                break
            end
        end

        Minigame.set(sweep, done)
    end

    Minigame.hide()
    HideKeyHint()
    return success
end
