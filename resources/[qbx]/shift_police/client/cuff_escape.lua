CuffEscape = {}

-- INPUT_LOOK_LR (control 1) reports the raw per-frame mouse look delta, so we
-- can read it without SetNuiFocus — the NUI stays a passive overlay and the
-- player's camera keeps responding normally while they shake the mouse.
local function getMouseX()
    return GetControlNormal(0, 1)
end

-- Same set toggleHandsUp() blocks in cuff.lua — melee light/heavy/alternate,
-- aim, attack, unarmed strong attack — so you can't punch or kick your way
-- out while cuffs are being put on.
local COMBAT_CONTROLS = {140, 141, 142, 25, 24, 257}

--- Runs the "shake the mouse left/right" escape minigame and blocks until it resolves.
--- Two meters race each other: `progress` (the player's struggle bar, filled by
--- shaking) against `cuffPercent` (how close the cuffs are to being fully on).
--- Whichever hits its target first decides the outcome — the player wins once
--- `progress` crosses `progressThreshold` (doesn't need to hit a clean 100).
---
--- `duration` is the TOTAL time from calling this to it resolving (ready phase
--- included), so callers can line it up exactly with a cuffing animation's own
--- length — start the anim and this at the same time and they finish together.
---@param opts { duration?: number, readyDuration?: number, shakeThreshold?: number, gainPerShake?: number, decayPerSecond?: number, progressThreshold?: number }
---@return boolean success
function CuffEscape.start(opts)
    opts = opts or {}
    local duration = opts.duration or 6000
    local readyDuration = math.min(opts.readyDuration or 400, math.max(0, duration - 500))
    local activeDuration = duration - readyDuration
    local shakeThreshold = opts.shakeThreshold or 0.18
    local gainPerShake = opts.gainPerShake or 4.1875
    local decayPerSecond = opts.decayPerSecond or 19.5
    local progressThreshold = opts.progressThreshold or 100.0

    local p = promise.new()

    SendNuiMessage(json.encode({
        action = "cuffEscapeReady",
        readyDuration = readyDuration
    }))

    CreateThread(function()
        lib.disableControls:Add(COMBAT_CONTROLS)

        local readyEnd = GetGameTimer() + readyDuration
        while GetGameTimer() < readyEnd do
            Wait(0)
            lib.disableControls()
        end

        local progress = 0.0
        local lastDir = nil
        local startTime = GetGameTimer()
        local success = false

        SendNuiMessage(json.encode({
            action = "startCuffEscape",
            duration = activeDuration
        }))

        while true do
            Wait(0)
            lib.disableControls()
            local elapsed = GetGameTimer() - startTime
            local cuffPercent = math.min(100, (elapsed / activeDuration) * 100)

            local x = getMouseX()
            local direction = nil
            if math.abs(x) > shakeThreshold then
                direction = x > 0 and "right" or "left"
                if lastDir and direction ~= lastDir then
                    progress = math.min(100, progress + gainPerShake)
                end
                lastDir = direction
            end

            -- Check for success right after a gain lands, before decay gets a
            -- chance to nibble it back down this same tick. With
            -- progressThreshold at the 100 clamp ceiling, checking *after*
            -- decay meant a shake landing exactly on 100 was immediately
            -- pulled back under 100 the same frame — the win could never
            -- actually be observed, no matter how well the player shook.
            if progress >= progressThreshold then
                success = true
                SendNuiMessage(json.encode({
                    action = "updateCuffEscape",
                    progress = progress,
                    cuffPercent = cuffPercent,
                    direction = direction
                }))
                break
            end

            progress = math.max(0, progress - decayPerSecond * GetFrameTime())

            SendNuiMessage(json.encode({
                action = "updateCuffEscape",
                progress = progress,
                cuffPercent = cuffPercent,
                direction = direction
            }))

            if elapsed >= activeDuration then
                success = false
                break
            end
        end

        lib.disableControls:Remove(COMBAT_CONTROLS)

        SendNuiMessage(json.encode({
            action = "stopCuffEscape",
            success = success
        }))

        p:resolve(success)
    end)

    return Citizen.Await(p)
end
