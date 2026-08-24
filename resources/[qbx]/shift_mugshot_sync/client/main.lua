local hasCaptured = false

local function captureMugshot()
    local ped = PlayerPedId()
    if not DoesEntityExist(ped) then return end

    local mugshot = exports['MugShotBase64']:GetMugShotBase64(ped, false)
    if not mugshot or mugshot == '' then return end

    TriggerServerEvent('shift_mugshot_sync:server:saveMugshot', mugshot)
end

local function tryCapture()
    if hasCaptured then return end
    hasCaptured = true

    captureMugshot()
end

-- illenium-appearance fires this itself right after the character creation appearance step
-- finishes (see resources/[standalone]/illenium-appearance/client/client.lua InitializeCharacter,
-- and shift_multicharacter's own ZSX flow fires the same event) - by then the ped is wearing
-- the player's actual chosen look, not the default mp_freemode model.
AddEventHandler('ms-itemclothes:illeniumCharCreated', function()
    SetTimeout(Config.CharCreatedDelay, tryCapture)
end)

-- Backfill only: covers characters that already existed before this resource was added, or
-- whose illenium event was missed for some reason. Delayed long enough that it will never
-- win a race against an in-progress character creation.
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    hasCaptured = false

    SetTimeout(Config.LoadedFallbackDelay, tryCapture)
end)
