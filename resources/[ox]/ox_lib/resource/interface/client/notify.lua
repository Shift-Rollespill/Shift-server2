--[[
    https://github.com/overextended/ox_lib

    This file is licensed under LGPL-3.0 or higher <https://www.gnu.org/licenses/lgpl-3.0.en.html>

    Copyright © 2025 Linden <https://github.com/thelindat>
]]

---@alias NotificationPosition 'top' | 'top-right' | 'top-left' | 'bottom' | 'bottom-right' | 'bottom-left' | 'center-right' | 'center-left'
---@alias NotificationType 'info' | 'warning' | 'success' | 'error'
---@alias IconAnimationType 'spin' | 'spinPulse' | 'spinReverse' | 'pulse' | 'beat' | 'fade' | 'beatFade' | 'bounce' | 'shake'

---@class NotifyProps
---@field id? string
---@field title? string
---@field description? string
---@field duration? number
---@field showDuration? boolean
---@field position? NotificationPosition
---@field type? NotificationType
---@field style? { [string]: any }
---@field icon? string | { [1]: IconProp, [2]: string }
---@field iconAnimation? IconAnimationType
---@field iconColor? string
---@field alignIcon? 'top' | 'center'
---@field sound? { bank?: string, set: string, name: string }

local settings = require 'resource.settings'

---`client`
---@param data NotifyProps
---@diagnostic disable-next-line: duplicate-set-field
function lib.notify(data)
    local sound = settings.notification_audio and data.sound
    local payload = table.clone(data)
    payload.sound = nil
    payload.position = payload.position or settings.notification_position

    SendNUIMessage({
        action = 'notify',
        data = payload
    })

    if not sound then return end

    if sound.bank then lib.requestAudioBank(sound.bank) end

    local soundId = GetSoundId()
    PlaySoundFrontend(soundId, sound.name, sound.set, true)
    ReleaseSoundId(soundId)

    if sound.bank then ReleaseNamedScriptAudioBank(sound.bank) end
end

---@class DefaultNotifyProps
---@field title? string
---@field description? string
---@field duration? number
---@field position? NotificationPosition
---@field status? 'info' | 'warning' | 'success' | 'error'
---@field id? number

---@param data DefaultNotifyProps
function lib.defaultNotify(data)
    -- Backwards compat for v3
    data.type = data.status
    if data.type == 'inform' then data.type = 'info' end
    return lib.notify(data --[[@as NotifyProps]])
end

RegisterNetEvent('ox_lib:notify', lib.notify)
RegisterNetEvent('ox_lib:defaultNotify', lib.defaultNotify)

---@class StatusNotifyProps
---@field id? string | number
---@field text string
---@field icon? string | { [1]: IconProp, [2]: string }
---@field iconAnimation? IconAnimationType
---@field duration? number

-- A second, separate notify style — always slides up from the bottom with a
-- fixed neutral look (status toggles like "Seatbelt ON/OFF"). Kept apart
-- from lib.notify so the existing notify behaviour is untouched.
---`client`
---@param data StatusNotifyProps
function lib.statusNotify(data)
    SendNUIMessage({
        action = 'statusNotify',
        data = data
    })
end

RegisterNetEvent('ox_lib:statusNotify', lib.statusNotify)

---@class AchievementNotifyProps
---@field id? string | number
---@field text string
---@field icon? string | { [1]: IconProp, [2]: string }
---@field iconAnimation? IconAnimationType
---@field duration? number

-- A third, separate notify style — same diamond/box shape and phased reveal
-- as lib.statusNotify (AchievementNotify.tsx is its own full copy, not a
-- shared component), recolored gold with a checkmark, e.g. "You broke out of
-- the cuffs". Kept apart from lib.notify and lib.statusNotify so neither is
-- touched.
---`client`
---@param data AchievementNotifyProps
function lib.achievementNotify(data)
    SendNUIMessage({
        action = 'achievementNotify',
        data = data
    })
end

RegisterNetEvent('ox_lib:achievementNotify', lib.achievementNotify)

---@class CancelNotifyProps
---@field id? string | number
---@field text string
---@field icon? string | { [1]: IconProp, [2]: string }
---@field iconAnimation? IconAnimationType
---@field duration? number

-- A fourth, separate notify style — same diamond/box shape and phased reveal
-- as lib.statusNotify (CancelNotify.tsx is its own full copy, not a shared
-- component), recolored red with an X, e.g. "Seat is occupied".
---`client`
---@param data CancelNotifyProps
function lib.cancelNotify(data)
    SendNUIMessage({
        action = 'cancelNotify',
        data = data
    })
end

RegisterNetEvent('ox_lib:cancelNotify', lib.cancelNotify)
