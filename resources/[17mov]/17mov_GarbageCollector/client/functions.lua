local Core

-- Shift: server-side notifications always come through here (see server/functions.lua).
RegisterNetEvent('17mov_DrawDefaultNotification'..GetCurrentResourceName(), function(msg)
    Notify(msg)
end)

Config.Framework = "STANDALONE"

CreateThread(function()
    Citizen.Wait(2500)
    if Core == nil then
        TriggerEvent("esx:getSharedObject", function(obj)
            Core = obj
            Config.Framework = "ESX"
        end)

        Citizen.Wait(5000)
        if Core == nil then
            InitalizeScript()
        end
    end
end)

TriggerEvent("__cfx_export_qb-core_GetCoreObject", function(getCore)
    Core = getCore()
    Config.Framework = "QBCore"
end)

TriggerEvent("__cfx_export_es_extended_getSharedObject", function(getCore)
    Core = getCore()
    Config.Framework = "ESX"
end)

function OnBagDetach(entity)
    -- Here u can do some custom events on bag detach
end

function OnBagPickup(entity)
    -- Another function for devs
end

function GetClosestVehicle(coords)
    if Config.Framework == "QBCore" then
        return Core.Functions.GetClosestVehicle(coords)
    elseif Config.Framework == "ESX" then
        return Core.Game.GetClosestVehicle(coords)
    else
        local vehicles = GetGamePool('CVehicle')
        local closestDst = 200.0
        local closestVeh = 0
        for k,v in pairs(vehicles) do
            local distance = #(GetEntityCoords(v) - GetEntityCoords(PlayerPedId()))
            if distance < closestDst then
                closestDst = distance
                closestVeh = v
            end
        end

        return closestVeh
    end
end

function GetPlayerData()
    if Config.Framework == "QBCore" then
        return Core.Functions.GetPlayerData()
    elseif Config.Framework == "ESX" then
        return Core.GetPlayerData()
    else
        return {job = {name = "unknown", grade = 0}}
    end
end

function DeleteVehicleByCore(vehicle)
    if Config.Framework == "QBCore" then
        Core.Functions.DeleteVehicle(vehicle)
    elseif Config.Framework == "ESX" then
        Core.Game.DeleteVehicle(vehicle)
    else
        SetEntityAsMissionEntity(vehicle, false, true)
        DeleteVehicle(vehicle)
    end
end

-- Shift: every job notification goes through ox_lib notify so it matches the
-- rest of the server (same look, top-left). "Wrong" messages show as errors.
function Notify(msg)
    exports.ox_lib:notify({
        description = msg,
        type = CheckIfNotificationIsWrong(msg) and 'error' or 'success',
    })
end

local model, plate, vehicle
function SetVehicle(_vehicle)
    vehicle = _vehicle
    model = GetDisplayNameFromVehicleModel(GetEntityModel(vehicle))
    plate = GetVehicleNumberPlateText(vehicle)

    -- Keys Systems
    if GetResourceState("qs-vehiclekeys") == "started" then
        exports["qs-vehiclekeys"]:GiveKeys(plate, model, true)
    end

    TriggerEvent('cd_garage:AddKeys', plate)
    TriggerServerEvent("vehicles_keys:selfGiveVehicleKeys", plate)
    TriggerEvent("vehiclekeys:client:SetOwner", plate)


    -- Fuel systems
    if GetResourceState("LegacyFuel") == "started" then
        exports["LegacyFuel"]:SetFuel(vehicle, 100.0)
    end

    if GetResourceState("cdn-fuel") == "started" then
        exports["cdn-fuel"]:SetFuel(vehicle, 100.0)
    end

    if GetResourceState("ps-fuel") == "started" then
        exports["ps-fuel"]:SetFuel(vehicle, 100.0)
    end

    Entity(vehicle).state.fuel = 100.0
end

function RemoveKeys()
    if GetResourceState("qs-vehiclekeys") == "started" then
        exports["qs-vehiclekeys"]:RemoveKeys(plate, model)
    end
end


function PrepeareVehicle()
    -- Before Vehicle spawn
end

function DrawText3Ds(x, y, z, text)
    local onScreen, _x, _y=World3dToScreen2d(x, y, z)
    SetTextScale(0.32, 0.32)
    SetTextFont(4)
    SetTextProportional(true)
    SetTextColour(255, 255, 255, 255)
    SetTextEntry("STRING")
    SetTextCentre(true)
    AddTextComponentString(text)
    DrawText(_x, _y)
    local factor = string.len(text) / 500
    DrawRect(_x, _y + 0.0125, 0.030 + factor, 0.03, 0, 0, 0, 150)
end

-- Shift: hjelpeteksten ("Trykk E for å avslutte arbeidet" osv.) vises med
-- ox_lib sin textUI i stedet for GTA sin hjelpeboks oppe til venstre.
-- Scriptet kaller denne hver frame mens du står i markøren; når kallene
-- stopper, skjules teksten igjen automatisk.
local HelpInputKeys = {
    INPUT_CONTEXT = "E",
    INPUT_PICKUP = "E",
    INPUT_DETONATE = "G",
    INPUT_VEH_HEADLIGHT = "H",
    INPUT_ENTER = "F",
    INPUT_FRONTEND_ACCEPT = "Enter",
}

local helpText, helpLastCall = nil, 0

local function FormatHelpText(msg)
    msg = tostring(msg or "")
    msg = msg:gsub("~(INPUT_[%w_]+)~", function(input)
        return "[" .. (HelpInputKeys[input] or "E") .. "]"
    end)
    msg = msg:gsub("~[%a]~", "")   -- fargekoder som ~y~ / ~s~
    msg = msg:gsub("%s+", " ")
    msg = (msg:gsub("^%s+", ""):gsub("%s+$", ""))

    -- Samme oppsett som garasjen: "[E] Åpne garasje". Tasten først,
    -- "Trykk ... for å" og punktum fjernes, første bokstav stor.
    local key, rest = msg:match("^[Tt]rykk (%b[]) for å (.+)$")
    if not key then
        key = msg:match("(%b[])")
        rest = key and (msg:gsub("%s*%b[]%s*", " ", 1):gsub("^%s+", "")) or msg
    end
    rest = rest:gsub("%.$", "")
    rest = rest:gsub("^%l", string.upper):gsub("^ø", "Ø"):gsub("^å", "Å"):gsub("^æ", "Æ")
    return key and (key .. " " .. rest) or rest
end

function ShowHelpNotification(msg)
    local text = FormatHelpText(msg)

    -- Tom tekst (scriptet "tømmer" hjelpeteksten når jobben avsluttes):
    -- skjul boksen i stedet for å vise en tom ox_lib-boks.
    if text == "" or text == "[E]" then
        if helpText then
            helpText = nil
            exports.ox_lib:hideTextUI()
        end
        return
    end

    helpLastCall = GetGameTimer()

    if text ~= helpText then
        local first = helpText == nil
        helpText = text
        exports.ox_lib:showTextUI(text, { position = "left-center" })

        if first then
            CreateThread(function()
                while helpText and GetGameTimer() - helpLastCall < 250 do
                    Wait(100)
                end
                if helpText then
                    helpText = nil
                    exports.ox_lib:hideTextUI()
                end
            end)
        end
    end
end

function ChangeClothes(type)
    if Config.Framework ~= "QBCore" and Config.Framework ~= "ESX" then
        return print("CANNOT CHANGE CLOTHES, PLEASE CONFIGURE UR CLOTHES SYSTEM IN /Client/Functions.lua file.")
    end

    Functions.RequestAnimDict("clothingshirt")

    local PlayerPed = PlayerPedId()
    TaskPlayAnim(PlayerPed, "clothingshirt", "try_shirt_positive_d", 8.0, 1.0, -1, 49, 0, false, false, false)
    Citizen.Wait(1000)

    if type == "work" then
        if GetEntityModel(PlayerPedId()) == 1885233650 then
            for k,v in pairs(Config.realClothes.male) do
                SetPedComponentVariation(PlayerPed, v["component_id"], v["drawable"], v["texture"], 0)
            end
        else
            for k,v in pairs(Config.realClothes.female) do
                SetPedComponentVariation(PlayerPed, v["component_id"], v["drawable"], v["texture"], 0)
            end
        end
    else
        if Config.Framework == "QBCore" then
            TriggerServerEvent('qb-clothes:loadPlayerSkin')
        elseif Config.Framework == "ESX" then
            Core.TriggerServerCallback('esx_skin:getPlayerSkin', function(skin)
                TriggerEvent('skinchanger:loadSkin', skin)
            end)
        end

        TriggerEvent("fivem-appearance:client:reloadSkin")
        TriggerEvent("fivem-appearance:ReloadSkin")
        TriggerEvent("illenium-appearance:client:reloadSkin")
        TriggerEvent("illenium-appearance:ReloadSkin")
    end

    Citizen.Wait(1000)
    ClearPedTasks(PlayerPed)
end

function CheckIfNotificationIsWrong(text)
    local arrayName

    for k,v in pairs(Locale[Config.Lang]) do
        if v == text then
            arrayName = k
            break
        end
    end

    return Config.WrongNotifications[arrayName] or false
end

Config.WrongNotifications = {
    ["Lobby.EndJob.NoPermission"] = true,
    ["Lobby.StartJob.AlreadyWorking"] = true,
    ["Job.Gameplay.VehicleFull"] = true,
    ["Lobby.StartJob.NobodyNearby"] = true,
    ["Lobby.StartJob.CantInvite"] = true,
    ["Lobby.StartJob.SpawnpointBusy"] = true,
    ["Lobby.EndJob.DoEverything"] = true,
    ["Lobby.EndJob.NotDriver"] = true,
    ["Lobby.Reward.InvalidPerec"] = true,
    ["Lobby.Reward.TooMuchPerect"] = true,
    ["Lobby.StartJob.PartyFull"] = true,
    ["Lobby.Player.AlreadyHost"] = true,
    ["Lobby.Player.AlreadyInTeam"] = true,
    ["Lobby.Player.AlreadyGotInvite"] = true,
    ["Lobby.Player.AlreadyInvited"] = true,
    ["Lobby.Player.Declined"] = true,
    ["Lobby.Player.InviteError"] = true,
    ["Lobby.Player.Kicked"] = true,
    ["Lobby.StartJob.MemberRequired"] = true,
    ["Job.Gameplay.RewardPenalty"] = true,
    ["Lobby.StartJob.NoItem"] = true,
    ["Lobby.StartJob.NoRequiredJob"] = true,
}


Config.realClothes = {
    male = {},
    female = {},
}

local componentIdTranslation = {
    ["mask"] = 1,
    ["arms"] = 3,
    ["pants"] = 4,
    ["bag"] = 5,
    ["shoes"] = 6,
    ["t-shirt"] = 8,
    ["torso"] = 11,
    ["decals"] = 10,
    ["kevlar"] = 9,
}

for k,v in pairs(Config.Clothes.male) do
    table.insert(Config.realClothes.male, {component_id = componentIdTranslation[k], drawable = v.clotheId, texture = v.variation})
end

for k,v in pairs(Config.Clothes.female) do
    table.insert(Config.realClothes.female, {component_id = componentIdTranslation[k], drawable = v.clotheId, texture = v.variation})
end
-- Shift: ikke la en hjelpetekst henge igjen hvis ressursen stoppes/restartes.
AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() and helpText then
        helpText = nil
        exports.ox_lib:hideTextUI()
    end
end)
