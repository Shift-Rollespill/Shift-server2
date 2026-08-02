--[[
    https://github.com/overextended/ox_lib

    This file is licensed under LGPL-3.0 or higher <https://www.gnu.org/licenses/lgpl-3.0.en.html>

    Copyright © 2025 Linden <https://github.com/thelindat>
]]

---@class TextUIOptions
---@field position? 'right-center' | 'left-center' | 'top-center' | 'bottom-center';
---@field icon? string | {[1]: IconProp, [2]: string};
---@field iconColor? string;
---@field style? string | table;
---@field alignIcon? 'top' | 'center';
---@field coords? vector3 Anchors the prompt to a 3D world position instead of a fixed screen edge (`position` is ignored when set) — callers choose per-call whether to use 2D or 3D placement.

local isOpen = false
local currentText
local worldThreadId = 0

---@param text string
---@param options? TextUIOptions
function lib.showTextUI(text, options)
    if currentText == text then return end

    if not options then options = {} end

    options.text = text
    currentText = text

    worldThreadId += 1
    local threadId = worldThreadId
    local coords = options.coords
    options.coords = nil
    options.world = coords ~= nil

    if coords then
        CreateThread(function()
            while currentText == text and threadId == worldThreadId do
                local onScreen, x, y = GetScreenCoordFromWorldCoord(coords.x, coords.y, coords.z)

                SendNUIMessage({
                    action = 'textUiWorldPosition',
                    data = { onScreen = onScreen, x = x, y = y }
                })

                Wait(0)
            end
        end)
    end

    SendNUIMessage({
        action = 'textUi',
        data = options
    })

    isOpen = true
end

function lib.hideTextUI()
    SendNUIMessage({
        action = 'textUiHide'
    })

    worldThreadId += 1
    isOpen = false
    currentText = nil
end

---@return boolean, string | nil
function lib.isTextUIOpen()
    return isOpen, currentText
end
