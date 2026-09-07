--[[
    https://github.com/overextended/ox_lib

    This file is licensed under LGPL-3.0 or higher <https://www.gnu.org/licenses/lgpl-3.0.en.html>

    Copyright © 2025 Linden <https://github.com/thelindat>
]]

local contextMenus = {}
local openContextMenu = nil

-- TEMPORARY diagnostic (pedmenu/context-menu-click investigation): capture
-- these globals as early as possible in this file's own load and check
-- ~5s later whether anything replaced them at runtime (e.g. WaveShield or
-- another injected script monkey-patching them after ox_lib's own scripts
-- already ran). Safe to delete this whole block once the bug is found.
do
    local _TriggerEvent0         = TriggerEvent
    local _RegisterNUICallback0  = RegisterNUICallback
    local _SendNUIMessage0       = SendNUIMessage
    local _RegisterNetEvent0     = RegisterNetEvent
    local _AddEventHandler0      = AddEventHandler

    CreateThread(function()
        Wait(5000)
        print('^3[ox_lib debug] global-mutation check (ox_lib resource state)^7')
        print(('^3[ox_lib debug] TriggerEvent changed: %s^7'):format(tostring(TriggerEvent ~= _TriggerEvent0)))
        print(('^3[ox_lib debug] RegisterNUICallback changed: %s^7'):format(tostring(RegisterNUICallback ~= _RegisterNUICallback0)))
        print(('^3[ox_lib debug] SendNUIMessage changed: %s^7'):format(tostring(SendNUIMessage ~= _SendNUIMessage0)))
        print(('^3[ox_lib debug] RegisterNetEvent changed: %s^7'):format(tostring(RegisterNetEvent ~= _RegisterNetEvent0)))
        print(('^3[ox_lib debug] AddEventHandler changed: %s^7'):format(tostring(AddEventHandler ~= _AddEventHandler0)))
    end)
end

---@class ContextMenuItem
---@field title? string
---@field menu? string
---@field icon? string | {[1]: IconProp, [2]: string};
---@field iconColor? string
---@field image? string
---@field progress? number
---@field onSelect? fun(args: any)
---@field arrow? boolean
---@field description? string
---@field metadata? string | { [string]: any } | string[]
---@field disabled? boolean
---@field readOnly? boolean
---@field event? string
---@field serverEvent? string
---@field args? any

---@class ContextMenuArrayItem : ContextMenuItem
---@field title string

---@class ContextMenuProps
---@field id string
---@field title string
---@field menu? string
---@field onExit? fun()
---@field onBack? fun()
---@field canClose? boolean
---@field options { [string]: ContextMenuItem } | ContextMenuArrayItem[]

local function closeContext(_, cb, onExit)
    if cb then cb(1) end

    lib.resetNuiFocus()

    if not openContextMenu then return end

    if (cb or onExit) and contextMenus[openContextMenu].onExit then contextMenus[openContextMenu].onExit() end

    if not cb then SendNUIMessage({ action = 'hideContext' }) end

    openContextMenu = nil
end

---@param id string
function lib.showContext(id)
    if not contextMenus[id] then error('No context menu of such id found.') end

    local data = contextMenus[id]
    openContextMenu = id

    lib.setNuiFocus(false)

    SendNuiMessage(json.encode({
        action = 'showContext',
        data = {
            title = data.title,
            canClose = data.canClose,
            menu = data.menu,
            options = data.options
        }
    }, { sort_keys = true }))
end

---@param context ContextMenuProps | ContextMenuProps[]
function lib.registerContext(context)
    for k, v in pairs(context) do
        if type(k) == 'number' then
            contextMenus[v.id] = v
        else
            contextMenus[context.id] = context
            break
        end
    end
end

---@return string?
function lib.getOpenContextMenu() return openContextMenu end

---@param onExit boolean?
function lib.hideContext(onExit) closeContext(nil, nil, onExit) end

RegisterNUICallback('openContext', function(data, cb)
    cb(1)

    local menu = openContextMenu and contextMenus[openContextMenu]
    if data.back and menu and menu.onBack then menu.onBack() end

    lib.showContext(data.id)
end)

RegisterNUICallback('clickContext', function(id, cb)
    -- TEMPORARY diagnostic (pedmenu/context-menu-click investigation).
    -- Safe to revert this whole callback to stock once the bug is found.
    print('^3[ox_lib debug] clickContext ENTER^7')
    print(('^3[ox_lib debug] raw id=%s type=%s tonumber=%s math.type=%s^7'):format(
        tostring(id), type(id), tostring(tonumber(id)),
        tonumber(id) and tostring(math.type(tonumber(id))) or 'nil'))

    cb(1)
    print('^3[ox_lib debug] cb(1) returned^7')

    local rawId = id

    if math.type(tonumber(id)) == 'float' then
        id = math.tointeger(id)
    elseif tonumber(id) then
        id += 1
    end

    print(('^3[ox_lib debug] converted id=%s raw=%s openContextMenu=%s^7'):format(
        tostring(id), tostring(rawId), tostring(openContextMenu)))

    local menu = openContextMenu and contextMenus[openContextMenu]
    print(('^3[ox_lib debug] menu=%s options=%s^7'):format(tostring(menu), tostring(menu and menu.options)))

    if menu and menu.options then
        for k, v in pairs(menu.options) do
            print(('^3[ox_lib debug] option key=%s keytype=%s event=%s onSelect=%s serverEvent=%s^7'):format(
                tostring(k), type(k), tostring(v and v.event), tostring(v and v.onSelect), tostring(v and v.serverEvent)))
        end
    end

    local data = menu and menu.options[id]
    print(('^3[ox_lib debug] selected data=%s event=%s args=%s^7'):format(
        tostring(data), tostring(data and data.event), tostring(data and data.args)))

    if not data then
        print('^1[ox_lib debug] ABORT: data is nil^7')
        return
    end

    if not data.event and not data.serverEvent and not data.onSelect then
        print('^1[ox_lib debug] ABORT: no event/serverEvent/onSelect^7')
        return
    end

    openContextMenu = nil

    SendNUIMessage({ action = 'hideContext' })
    lib.resetNuiFocus()

    if data.onSelect then
        print('^2[ox_lib debug] executing onSelect^7')
        data.onSelect(data.args)
        print('^2[ox_lib debug] onSelect returned^7')
    end
    if data.event then
        print(('^2[ox_lib debug] TriggerEvent %s^7'):format(data.event))
        TriggerEvent(data.event, data.args)
        print('^2[ox_lib debug] TriggerEvent returned^7')
    end
    if data.serverEvent then
        print(('^2[ox_lib debug] TriggerServerEvent %s^7'):format(data.serverEvent))
        TriggerServerEvent(data.serverEvent, data.args)
    end
end)

RegisterNUICallback('closeContext', closeContext)



