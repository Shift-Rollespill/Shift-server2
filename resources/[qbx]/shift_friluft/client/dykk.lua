-- Dykking: ett vrakfelt er aktivt (blip), kistene er ekte props på bunnen og brytes opp med brekkjern.
local V = Config.Diving
local state = { site = 0, opened = {} }
local chests = {} -- [chestIdx] = object
local blips = {}
local opening = false

local function clearChests()
    for idx, obj in pairs(chests) do
        if DoesEntityExist(obj) then
            exports.ox_target:removeLocalEntity(obj)
            DeleteEntity(obj)
        end
        chests[idx] = nil
    end
end

local function setBlips()
    for _, b in ipairs(blips) do RemoveBlip(b) end
    blips = {}
    local site = V.sites[state.site]
    if not site then return end
    local area = AddBlipForRadius(site.center.x, site.center.y, site.center.z, V.blipRadius)
    SetBlipColour(area, 3)
    SetBlipAlpha(area, 90)
    local blip = AddBlipForCoord(site.center.x, site.center.y, site.center.z)
    SetBlipSprite(blip, 597) -- vrak
    SetBlipColour(blip, 3)
    SetBlipScale(blip, 0.8)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName(('Dykkefelt: %s'):format(site.name))
    EndTextCommandSetBlipName(blip)
    blips = { area, blip }
end

local openErrors = {
    moved = 'Vrakfeltet har flyttet seg.',
    opened = 'Kisten er allerede tom.',
    far = 'Du er for langt unna kisten.',
    crowbar = 'Du trenger et brekkjern.',
    full = 'Du har ikke plass til det som ligger i kisten.',
}

local function openChest(siteIdx, chestIdx)
    if exports.ox_inventory:Search('count', V.crowbar) < 1 then return FriluftNotify(openErrors.crowbar, 'error') end
    opening = true
    FreezeEntityPosition(cache.ped, true)
    local done = lib.progressBar({
        duration = V.openMs,
        label = 'Bryter opp kisten',
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = { dict = 'mini@repair', clip = 'fixing_a_ped', flag = 1 },
        prop = { model = 'w_me_crowbar', bone = 57005, pos = vec3(0.12, 0.0, -0.02), rot = vec3(-80.0, 0.0, 0.0) },
    })
    FreezeEntityPosition(cache.ped, false)
    opening = false
    if not done then return end
    local ok, res = lib.callback.await('shift_friluft:openChest', false, siteIdx, chestIdx)
    if ok then
        PlaySoundFrontend(-1, 'PICK_UP', 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
        FriluftNotify(('Kisten inneholdt %s.'):format(FriluftLootText(res)), 'success')
    else
        FriluftNotify(openErrors[res] or 'Noe gikk galt.', 'error')
    end
end

local function spawnChests()
    local site = V.sites[state.site]
    if not site then return end
    local okModel, model = pcall(lib.requestModel, V.chestModel)
    if not okModel or not model then return end -- prøver igjen neste runde i stedet for å drepe løkka
    for idx, c in ipairs(site.chests) do
        if not state.opened[idx] and not chests[idx] then
            local obj = CreateObject(model, c.x, c.y, c.z, false, false, false)
            SetEntityHeading(obj, (idx * 73) % 360 + 0.0)
            FreezeEntityPosition(obj, true)
            local siteIdx = state.site
            exports.ox_target:addLocalEntity(obj, {
                {
                    name = 'shift_friluft_kiste',
                    icon = 'fa-solid fa-box-open',
                    label = 'Bryt opp kisten',
                    distance = 3.0,
                    onSelect = function() openChest(siteIdx, idx) end,
                },
            })
            chests[idx] = obj
        end
    end
    SetModelAsNoLongerNeeded(model)
end

local function applyState(s)
    local moved = s.site ~= state.site
    state = s
    if moved then
        clearChests()
        setBlips()
    else
        for idx, obj in pairs(chests) do
            if state.opened[idx] then
                exports.ox_target:removeLocalEntity(obj)
                DeleteEntity(obj)
                chests[idx] = nil
            end
        end
    end
end

RegisterNetEvent('shift_friluft:diveSite', applyState)

CreateThread(function()
    applyState(lib.callback.await('shift_friluft:diveState', false) or state)
    while true do
        local site = V.sites[state.site]
        if site then
            local near = #(GetEntityCoords(cache.ped) - site.center) <= V.spawnDistance
            if near then spawnChests() elseif next(chests) then clearChests() end
        end
        Wait(2500)
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    clearChests()
    for _, b in ipairs(blips) do RemoveBlip(b) end
    if opening then FreezeEntityPosition(PlayerPedId(), false) end
end)
