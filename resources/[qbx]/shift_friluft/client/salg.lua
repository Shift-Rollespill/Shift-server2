-- Jakthandleren inne i hver Jaktia: kjøper pels, kjøtt og skatter til fast pris, selger jaktkort.
FriluftNotify = function(text, kind) exports.qbx_core:Notify(text, kind or 'inform') end

function FriluftItemLabel(name)
    local item = exports.ox_inventory:Items(name)
    return item and item.label or name
end

function FriluftKr(n) return ('%s kr'):format(lib.math.groupdigits(n, ' ')) end

function FriluftLootText(got)
    local parts = {}
    for _, g in ipairs(got or {}) do parts[#parts + 1] = ('%dx %s'):format(g.count, FriluftItemLabel(g.item)) end
    return table.concat(parts, ', ')
end

local errors = {
    far = 'Du står for langt unna.',
    none = 'Du har ingenting han vil kjøpe.',
    item = 'Det kjøper han ikke.',
    have = 'Du har allerede jaktkort.',
    full = 'Du har ikke plass til jaktkortet.',
    money = 'Du har ikke råd til jaktkort.',
}

local openMenu

local function sell(store, item)
    local ok, res = lib.callback.await('shift_friluft:sell', false, store, item)
    if ok then FriluftNotify(('Solgt for %s.'):format(FriluftKr(res)), 'success') else FriluftNotify(errors[res] or 'Noe gikk galt.', 'error') end
    openMenu(store)
end

openMenu = function(store)
    local data = lib.callback.await('shift_friluft:sellList', false, store)
    if not data then return FriluftNotify(errors.far, 'error') end

    local options, total = {}, 0
    for _, e in ipairs(data.items) do total = total + e.count * e.price end

    if not data.license then
        options[#options + 1] = {
            title = ('Kjøp jaktkort (%s)'):format(FriluftKr(data.licensePrice)),
            description = 'Trengs for å kjøpe jaktrifle og flå dyr.',
            icon = 'id-card',
            onSelect = function()
                local ok, err = lib.callback.await('shift_friluft:buyLicense', false, store)
                if ok then FriluftNotify('Du har fått jaktkort.', 'success') else FriluftNotify(errors[err] or 'Noe gikk galt.', 'error') end
                openMenu(store)
            end,
        }
    end

    if #data.items == 0 then
        options[#options + 1] = { title = 'Ingenting å selge', description = 'Han kjøper pels, viltkjøtt, strandfunn og skatter fra havet.', icon = 'box-open', disabled = true }
    else
        options[#options + 1] = {
            title = ('Selg alt (%s)'):format(FriluftKr(total)),
            icon = 'sack-dollar',
            onSelect = function()
                local ok, res = lib.callback.await('shift_friluft:sellAll', false, store)
                if ok then FriluftNotify(('Solgt alt for %s.'):format(FriluftKr(res)), 'success') else FriluftNotify(errors[res] or 'Noe gikk galt.', 'error') end
                openMenu(store)
            end,
        }
        for _, e in ipairs(data.items) do
            options[#options + 1] = {
                title = FriluftItemLabel(e.item),
                description = ('%d stk × %s = %s'):format(e.count, FriluftKr(e.price), FriluftKr(e.count * e.price)),
                image = ('nui://ox_inventory/web/images/%s.png'):format(e.item),
                onSelect = function() sell(store, e.item) end,
            }
        end
    end

    lib.registerContext({ id = 'shift_friluft_selg', title = 'Jakthandleren', options = options })
    lib.showContext('shift_friluft_selg')
end

local function spawnSeller(store, loc)
    local model = lib.requestModel(Config.Seller.model)
    local ped = CreatePed(4, model, loc.x, loc.y, loc.z, loc.w, false, false)
    SetModelAsNoLongerNeeded(model)
    PlaceObjectOnGroundProperly(ped)
    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    TaskStartScenarioInPlace(ped, Config.Seller.scenario, 0, true)
    exports.ox_target:addLocalEntity(ped, {
        {
            name = 'shift_friluft_selg',
            icon = 'fa-solid fa-paw',
            label = 'Selg jakt- og fangstvarer',
            distance = 2.5,
            onSelect = function() openMenu(store) end,
        },
    })
    return ped
end

for store, loc in ipairs(Config.Seller.locations) do
    local point = lib.points.new({ coords = loc.xyz, distance = 40.0 })
    function point:onEnter() self.ped = spawnSeller(store, loc) end
    function point:onExit()
        if self.ped and DoesEntityExist(self.ped) then
            exports.ox_target:removeLocalEntity(self.ped)
            DeleteEntity(self.ped)
        end
        self.ped = nil
    end
end

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for _, point in pairs(lib.points.getAllPoints()) do
        if point.ped and DoesEntityExist(point.ped) then DeleteEntity(point.ped) end
    end
end)
