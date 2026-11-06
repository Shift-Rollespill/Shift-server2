--[[
    Ring-widgeten.

    Tegnes som en DUI-tekstur med DrawSprite, enten fast på skjermen
    (Config.widget.mode = 'screen') eller låst til et punkt i verden ('world').

    SKARPHET: DUI-en tegnes i DOBBEL oppløsning (Config.widget.supersample)
    og vises i halv størrelse på hele piksler - samme triks som ox_target
    bruker på sine prompts. GTA filtrerer teksturen bilineært, så 2:1
    nedskalering gir kantutjevning: buen og sirklene får glatte kanter i
    stedet for hakkete trappetrinn. progress.html er ren SVG med viewBox, så
    den tegnes skarpt i hvilken som helst oppløsning.

    RESPONS: ny verdi sendes til DUI-en samme frame som den endrer seg (ingen
    20 Hz-struping lenger), så ringen følger hvert E-trykk med en gang.
--]]

local TXD = 'shift_minibankran'
-- Ringsenteret ligger på y=112 i det 256-enhets lerretet (viewBox), mens
-- spriten sentreres på y=128. Andel av spritehøyden å skyve ned.
local ANCHOR_Y_FRAC = (128 - 112) / 256
-- Hele tilstanden (inkl. visible=true) sendes jevnlig i tilfelle DUI-siden
-- ikke var ferdig lastet da forrige melding kom.
local FULL_INTERVAL = 400

local dui, textureReady, duiSize, drawSize
local active, drawCoords = false, nil
local sweep, done, stages = 0.0, 0, 0
local lastSweep, lastDone, lastFull, lastSend = -1, -1, 0, 0

Minigame = {}

--- 'screen' tegnes i NUI (keyhint.html -> iframe med progress.html), i
--- skjermens egen oppløsning. 'world' bruker DUI-teksturen under.
local function useNui() return Config.widget.mode == 'screen' end

local function nui(payload)
    payload.action = 'ring'
    SendNUIMessage(payload)
end

--- Pikselstørrelsen spriten skal ha på denne skjermen (partall).
--- @return number
local function spritePixels()
    local _, sh = GetActiveScreenResolution()
    local px = math.floor(Config.widget.size * (sh / 1080) + 0.5)
    if px % 2 == 1 then px = px + 1 end
    return px
end

local function ensureTexture()
    if textureReady then return true end

    if not dui then
        drawSize = spritePixels()
        duiSize = drawSize * (Config.widget.supersample or 2)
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
            size = Config.widget.size, x = Config.widget.screenX, y = Config.widget.screenY,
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
    -- Ytelse: når ringen bare renner tilbake (ingen trykk), sendes den maks
    -- ~30 ganger i sekundet i stedet for hvert bilde; siden tweener selv.
    -- Trykk og ferdige trinn går fortsatt ut samme frame.
    if active and (useNui() or textureReady) and (done ~= lastDone or math.abs(sweep - lastSweep) >= 0.002) then
        local now = GetGameTimer()
        if done ~= lastDone or sweep > lastSweep or now - lastSend >= 33 then
            send({ sweep = sweep, done = done })
            lastSweep, lastDone, lastSend = sweep, done, now
        end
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

            if Config.widget.mode == 'screen' then
                -- Legg spriten på hele piksler, ellers blir den uskarp.
                local cx = math.floor(sw * Config.widget.screenX + 0.5)
                local cy = math.floor(sh * Config.widget.screenY + drawSize * ANCHOR_Y_FRAC + 0.5)
                DrawSprite(TXD, 'progress', cx / sw, cy / sh, w, h, 0.0, 255, 255, 255, 255)
            elseif drawCoords and #(GetEntityCoords(cache.ped) - drawCoords) <= Config.widget.maxDistance then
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
