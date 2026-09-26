local config = require 'qbx_recoils.config'
local weapons = config.weapons
local settings = config.settings

local gripComponents = { `COMPONENT_AT_AR_AFGRIP`, `COMPONENT_AT_AR_AFGRIP_02` }
local compensatorComponents = { `COMPONENT_AT_PI_COMP`, `COMPONENT_AT_PI_COMP_02`, `COMPONENT_AT_PI_COMP_03` }

local function hasAnyComponent(ped, weapon, components)
    for i = 1, #components do
        if HasPedGotWeaponComponent(ped, weapon, components[i]) then
            return true
        end
    end
    return false
end

-- Applies a per-shot camera kick that climbs with sustained fire and settles
-- back to center once the player stops shooting.
local function startRecoil(weapon)
    local cfg = weapons[weapon]
    if not cfg then return end

    local pitchOffset, headingOffset = 0.0, 0.0
    local comboCount = 0
    local lastShotTime = 0
    local lastAmmo = select(2, GetAmmoInClip(cache.ped, weapon)) or 0
    local maxPitch = cfg.vertical * settings.maxKickMultiplier
    local maxHeading = cfg.horizontal * settings.maxKickMultiplier

    CreateThread(function()
        while cache.weapon == weapon do
            local ped = cache.ped
            local now = GetGameTimer()

            if IsPedShooting(ped) and not IsPedDoingDriveby(ped) then
                local success, ammo = GetAmmoInClip(ped, weapon)
                if success then
                    if ammo < lastAmmo then
                        comboCount = (now - lastShotTime > settings.climbResetTime) and 1 or comboCount + 1
                        lastShotTime = now

                        local mult = math.min(1 + (comboCount - 1) * settings.climbStep, settings.climbMax)
                        if IsControlPressed(0, 25) then -- INPUT_AIM
                            mult *= settings.adsMultiplier
                        end
                        if hasAnyComponent(ped, weapon, gripComponents) then
                            mult *= settings.gripReduction
                        end
                        if hasAnyComponent(ped, weapon, compensatorComponents) then
                            mult *= settings.compensatorReduction
                        end

                        pitchOffset = math.min(pitchOffset + cfg.vertical * mult, maxPitch)
                        local kick = cfg.horizontal * mult * (math.random(0, 1) == 0 and -1 or 1)
                        headingOffset = math.max(-maxHeading, math.min(maxHeading, headingOffset + kick))
                    end
                    lastAmmo = ammo
                end
            elseif now - lastShotTime > settings.recoverDelay then
                pitchOffset -= pitchOffset * settings.recoverSpeed
                headingOffset -= headingOffset * settings.recoverSpeed
                if math.abs(pitchOffset) < 0.001 then pitchOffset = 0.0 end
                if math.abs(headingOffset) < 0.001 then headingOffset = 0.0 end
            end

            if pitchOffset ~= 0.0 then
                SetGameplayCamRelativePitch(pitchOffset, 0.15)
            end
            if headingOffset ~= 0.0 then
                SetGameplayCamRelativeHeading(headingOffset)
            end

            Wait(0)
        end

        -- weapon holstered/switched mid-recoil, snap the camera back to center
        if pitchOffset ~= 0.0 then SetGameplayCamRelativePitch(0.0, 0.5) end
        if headingOffset ~= 0.0 then SetGameplayCamRelativeHeading(0.0) end
    end)
end

lib.onCache('weapon', function(weapon)
    if not weapon or not weapons[weapon] then return end
    Wait(5)
    startRecoil(weapon)
end)
