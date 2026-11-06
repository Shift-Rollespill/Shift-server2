-- Midlertidig garderobe utenfor illenium-appearance. Bruker bare illenium sine exports,
-- ingen ox_lib og ingen WaveShield.
local IA = "illenium-appearance"

local function illeniumStarted()
    return GetResourceState(IA) == "started"
end

local function helpText(text)
    BeginTextCommandDisplayHelp("STRING")
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayHelp(0, false, false, -1)
end

-- illenium sitt eget hint (E/G nederst til høyre) hvis det finnes, ellers GTA-hjelpetekst.
local function showHint()
    if not pcall(function() exports[IA]:showHint("wardrobe") end) then
        helpText("~INPUT_PICKUP~ Åpne garderobe  ~INPUT_DETONATE~ Antrekk")
    end
end

local function hideHint()
    pcall(function() exports[IA]:hideHint() end)
end

local function wardrobeConfig()
    return {
        ped = false,
        headBlend = false,
        faceFeatures = false,
        headOverlays = false,
        components = true,
        componentConfig = {
            masks = true, upperBody = true, lowerBody = true, bags = true, shoes = true,
            scarfAndChains = true, bodyArmor = true, shirts = true, decals = true, jackets = true,
        },
        props = true,
        propConfig = { hats = true, glasses = true, ear = true, watches = true, bracelets = true },
        tattoos = false,
        enableExit = true,
    }
end

local function openWardrobe()
    if not illeniumStarted() then return end
    exports[IA]:startPlayerCustomization(function(appearance)
        if appearance then
            TriggerServerEvent("illenium-appearance:server:saveAppearance", appearance)
        end
    end, wardrobeConfig())
end

local function openOutfits()
    if not illeniumStarted() then return end
    if not pcall(function() exports[IA]:openOutfits() end) then
        TriggerEvent("illenium-appearance:client:openOutfitMenu")
    end
end

RegisterNetEvent("shift_garderobe:client:open", openWardrobe)

CreateThread(function()
    local radius = Config.Radius or 1.5
    local wasNear = false
    while true do
        local sleep = 500
        local coords = GetEntityCoords(PlayerPedId())
        local near = false
        for i = 1, #Config.Points do
            if #(coords - Config.Points[i]) < radius then
                near = true
                break
            end
        end
        if near and illeniumStarted() and not IsPedInAnyVehicle(PlayerPedId(), false) then
            sleep = 0
            showHint()
            if IsControlJustReleased(0, 38) then      -- E
                hideHint()
                openWardrobe()
            elseif IsControlJustReleased(0, 47) then  -- G
                hideHint()
                openOutfits()
            end
        elseif wasNear then
            hideHint()
        end
        wasNear = near
        Wait(sleep)
    end
end)
