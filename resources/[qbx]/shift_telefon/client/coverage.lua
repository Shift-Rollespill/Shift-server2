-- shift_telefon - dekning. Sonene sier bare fra nar du gar inn eller ut (ox_lib), ingen egen lokke.
local inside = 0

local function update()
    local covered = inside == 0
    if covered == Telefon.coverage then return end
    Telefon.coverage = covered
    SendNUIMessage({ action = 'coverage', data = covered })
    Telefon.SyncReachable()
    if covered then Telefon.FlushQueue() end
end

for _, zone in ipairs(Config.NoCoverage) do
    lib.zones.sphere({
        coords = zone.coords,
        radius = zone.radius,
        onEnter = function()
            inside = inside + 1
            update()
        end,
        onExit = function()
            inside = math.max(0, inside - 1)
            update()
        end,
    })
end
