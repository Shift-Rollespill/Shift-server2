if not lib then return end

local shopTypes = {}
local shops = {}
local createBlip = require 'modules.utils.client'.CreateBlip
local Utils = require 'modules.utils.client'
local activeBlips = {}

--- Start en tråd som dynamisk viser/skjuler blip basert på spillerens avstand
---@param id string Unik ID for blip
---@param coords vector3 Koordinat for blippet
---@param blipData table Blip-konfig (sprite, scale, colour osv.)
---@param distance number Radius der blip vises
local function handleShopBlipThread(id, coords, blipData, distance)
    CreateThread(function()
        while true do
            Wait(250)
            local ped = cache.ped
            if not ped then break end

            local playerCoords = GetEntityCoords(ped)
            local dist = #(coords - playerCoords)

            if dist <= distance then
                if not activeBlips[id] then
                    activeBlips[id] = createBlip(blipData, coords)
                end
            elseif activeBlips[id] then
                RemoveBlip(activeBlips[id])
                activeBlips[id] = nil
            end
        end
    end)
end

-- Last inn butikktype-data
for shopType, shopData in pairs(lib.load('data.shops') or {} --[[@as table<string, OxShop>]]) do
    local shop = {
        name = shopData.name,
        groups = shopData.groups or shopData.jobs,
        blip = shopData.blip,
        label = shopData.label,
        icon = shopData.icon
    }

    if shared.target then
        shop.model = shopData.model
        shop.targets = shopData.targets
    else
        shop.locations = shopData.locations
    end

    shopTypes[shopType] = shop
end

---@param point CPoint
local function onEnterShop(point)
    if not point.entity then
        local model = lib.requestModel(point.ped)
        if not model then return end

        local entity = CreatePed(0, model, point.coords.x, point.coords.y, point.coords.z, point.heading, false, true)

        if point.scenario then TaskStartScenarioInPlace(entity, point.scenario, 0, true) end

        SetModelAsNoLongerNeeded(model)
        FreezeEntityPosition(entity, true)
        SetEntityInvincible(entity, true)
        SetBlockingOfNonTemporaryEvents(entity, true)

        exports.ox_target:addLocalEntity(entity, {
            {
                icon = point.icon or 'fas fa-shopping-basket',
                label = point.label,
                groups = point.groups,
                onSelect = function()
                    client.openInventory('shop', { id = point.invId, type = point.type })
                end,
                iconColor = point.iconColor,
                distance = point.shopDistance or 2.0
            }
        })

        point.entity = entity
    end
end

local function onExitShop(point)
    if not point.entity then return end
    exports.ox_target:removeLocalEntity(point.entity)
    Utils.DeleteEntity(point.entity)
    point.entity = nil
end

local function hasShopAccess(shop)
    return not shop.groups or client.hasGroup(shop.groups)
end

local function wipeShops()
    for i = 1, #shops do
        local shop = shops[i]
        if shop.zoneId then
            exports.ox_target:removeZone(shop.zoneId)
            shop.zoneId = nil
        end

        if shop.remove then
            if shop.entity then onExitShop(shop) end
            shop:remove()
        end
    end

    -- Fjern dynamiske blips
    for id, blip in pairs(activeBlips) do
        RemoveBlip(blip)
    end
    activeBlips = {}

    table.wipe(shops)
end

local markerColour = { 30, 150, 30 }

local function refreshShops()
    wipeShops()
    local id = 0

    for type, shop in pairs(shopTypes) do
        local blip = shop.blip
        local label = shop.label or locale('open_label', shop.name)

        if shared.target then
            if shop.model then
                if not hasShopAccess(shop) then goto skipLoop end

                exports.ox_target:removeModel(shop.model, shop.name)
                exports.ox_target:addModel(shop.model, {
                    {
                        name = shop.name,
                        icon = shop.icon or 'fas fa-shopping-basket',
                        label = label,
                        onSelect = function()
                            client.openInventory('shop', { type = type })
                        end,
                        distance = 2
                    }
                })
            elseif shop.targets then
                for i = 1, #shop.targets do
                    local target = shop.targets[i]
                    local shopid = ('%s-%s'):format(type, i)

                    if target.ped then
                        id += 1
                        shops[id] = lib.points.new({
                            coords = target.loc,
                            heading = target.heading,
                            distance = 60,
                            inv = 'shop',
                            invId = i,
                            type = type,
                            ped = target.ped,
                            scenario = target.scenario,
                            label = label,
                            groups = shop.groups,
                            icon = shop.icon or 'fas fa-shopping-basket',
                            iconColor = target.iconColor,
                            onEnter = onEnterShop,
                            onExit = onExitShop,
                            shopDistance = target.distance
                        })
                        if blip then
                            handleShopBlipThread(shopid, target.loc, blip, 150.0)
                        end
                    else
                        if not hasShopAccess(shop) then goto nextShop end
                        id += 1
                        shops[id] = {
                            zoneId = Utils.CreateBoxZone(target, {
                                {
                                    name = shopid,
                                    icon = shop.icon or 'fas fa-shopping-basket',
                                    label = label,
                                    groups = shop.groups,
                                    onSelect = function()
                                        client.openInventory('shop', { id = i, type = type })
                                    end,
                                    iconColor = target.iconColor,
                                    distance = target.distance
                                }
                            })
                        }
                        if blip then
                            handleShopBlipThread(shopid, target.coords, blip, 150.0)
                        end
                    end
                    ::nextShop::
                end
            end
        elseif shop.locations then
            if not hasShopAccess(shop) then goto skipLoop end
            local shopPrompt = { icon = 'fas fa-shopping-basket' }

            for i = 1, #shop.locations do
                local coords = shop.locations[i]
                id += 1

                shops[id] = lib.points.new(coords, 16, {
                    coords = coords,
                    distance = 16,
                    inv = 'shop',
                    invId = i,
                    type = type,
                    marker = markerColour,
                    prompt = {
                        options = shop.icon and { icon = shop.icon } or shopPrompt,
                        message = ('**%s**  \n%s'):format(label, locale('interact_prompt', GetControlInstructionalButton(0, 38, true):sub(3)))
                    },
                    nearby = Utils.nearbyMarker
                })

                if blip then
                    local shopid = ('%s-%s'):format(type, i)
                    handleShopBlipThread(shopid, coords, blip, 150.0)
                end
            end
        end

        ::skipLoop::
    end
end

return {
    refreshShops = refreshShops,
    wipeShops = wipeShops,
}
