local hasTabletItem = nil

---@return boolean
function HasTabletItem()
    if hasTabletItem == nil then
        hasTabletItem = HasItem()
    end

    return hasTabletItem
end

---@param hasTablet boolean
function HasItemChanged(hasTablet)
    debugprint("HasItemChanged", hasTablet)

    hasTabletItem = hasTablet

    if Config.Item.Require then
        if not hasTablet then
            ToggleOpen(false)
        end

        SendNUIAction("setHasTablet", hasTablet)
    end

    TriggerServerEvent("tablet:server:hasItemChanged")
end

function ItemCountChanged()
    Wait(500)

    local hasItem = HasItem()

    if hasItem == HasTabletItem() then
        return
    end

    HasItemChanged(hasItem)
end

---ox_inventory calls this directly for the "tablet" item's client.export (see data/items.lua).
---Uses an export instead of TriggerEvent/RegisterNetEvent because WaveShield (injected into
---ox_inventory's fxmanifest, not ours) hooks the local event bus and silently drops cross-resource
---TriggerEvent calls - see the ox_target/ox_lib incident from 2026-08-03 for the same pattern.
exports("toggleOpen", function()
    ToggleOpen(true)
end)

---Kept for the qb/esx/qbox CreateUsableItem fallback in server/custom/functions/misc.lua,
---which reaches the client over the network (TriggerClientEvent), not the local event bus.
RegisterNetEvent("tablet:toggleOpen")
AddEventHandler("tablet:toggleOpen", function()
    ToggleOpen(true)
end)

if Config.MDT.ExportReports.Enabled then
    SetTimeout(1000, function()
        local oxState = GetResourceState("ox_inventory")

        if oxState ~= "started" and oxState ~= "starting" then
            return
        end

        exports.ox_inventory:displayMetadata({ title = "Title" })
    end)
end
