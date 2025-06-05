local ox_appearance = GetResourceState('ox_appearance'):find('start')
local fivem_appearance = GetResourceState('fivem-appearance'):find('start')
local illenium_appearance = GetResourceState('illenium-appearance'):find('start')
local qb_clothing = GetResourceState('qb-clothing'):find('start')

local mbt_inventory  = exports["ox_inventory"]
local currLang = MBT.Labels[MBT.Language]
local playerSex
local isUiBusy = false
local appearance

if MBT.Framework == 'ESX' then
    ESX = exports['es_extended']:getSharedObject()
elseif MBT.Framework == 'QB' then
    QBCore = exports['qb-core']:GetCoreObject()
elseif MBT.Framework == 'OX' then
    local file = ('imports/%s.lua'):format(IsDuplicityVersion() and 'server' or 'client')
    local import = LoadResourceFile('ox_core', file)
    local chunk = assert(load(import, ('@@ox_core/%s'):format(file)))
    chunk()
end

RegisterNUICallback('handleDress', function(data, cb)
    if data.Index == 8 then handleTorsoUndress() else handleUndress(data.Index) end
    saveOutfitCache()
    cb(1)
end)
 
RegisterNUICallback('handleProps', function(data, cb)
    handleProps(data.Index)
    saveOutfitCache()
    cb(1)
end)
 
RegisterNUICallback('exitUI', function(data, cb)
	SetNuiFocus(false, false)
    cb(1)
end)

RegisterNetEvent('mbt_metaclothes:applyDress')
AddEventHandler('mbt_metaclothes:applyDress', function(data)
    SetPedComponentVariation(cache.ped or PlayerPedId(), data.index, data.drawable, data.texture, data.palette) 
    saveOutfitCache() 
end)

RegisterNetEvent('mbt_metaclothes:applyKitDress')
AddEventHandler('mbt_metaclothes:applyKitDress', function(data)
    for k,v in pairs(data) do
        SetPedComponentVariation(cache.ped or PlayerPedId(), v.index, v.drawable, v.texture, v.palette)
        saveOutfitCache()  
    end
end)

RegisterNetEvent('mbt_metaclothes:applyProps')
AddEventHandler('mbt_metaclothes:applyProps', function(data)
    SetPedPropIndex(cache.ped or PlayerPedId(), data.index, data.drawable, data.texture, true)
    saveOutfitCache()  
end)

function saveOutfitCache()

    local function saveSkinIllenium()
        local pedComponents = exports['illenium-appearance']:getPedComponents(cache.ped)
        local pedProps = exports['illenium-appearance']:getPedProps(cache.ped)
    
        exports['illenium-appearance']:setPedComponents(cache.ped, pedComponents)
        exports['illenium-appearance']:setPedProps(cache.ped,pedProps)
    
        appearance = exports['illenium-appearance']:getPedAppearance(cache.ped)
        TriggerServerEvent("illenium-appearance:server:saveAppearance", appearance)
    end

    if ox_appearance then
        appearance = exports['fivem-appearance']:getPedAppearance(cache.ped)
        TriggerServerEvent('ox_appearance:save', appearance)
    elseif fivem_appearance and MBT.Framework == 'ESX' then
        appearance = exports['fivem-appearance']:getPedAppearance(cache.ped)
        TriggerServerEvent('mbt_metaclothes:saveSkin', appearance)
    elseif illenium_appearance and MBT.Framework == 'ESX' then
        saveSkinIllenium()
    elseif qb_clothing and MBT.Framework == 'QB' then
        -- IMPLEMENT HERE LOGIC FOR SAVE CLOTHING FOR QBCore
    end
end

function handleProps(propIndex)
    local playerSex = getPedSex(cache.ped or PlayerPedId()) 
    local currentProp = GetPedPropIndex(cache.ped or PlayerPedId(), propIndex)
    local propData = {
        Item = MBT.Props[propIndex]["Item"],
        Index = propIndex,
        Sex = playerSex,
        Drawable = currentProp,
        Texture  = GetPedPropTextureIndex(cache.ped or PlayerPedId(), propIndex)
    }

    if isAbleToUndress({Type = "Props", Index = propIndex, Drawable = currentProp}) then
        setDefaultPropVariation({
            Player = cache.ped or PlayerPedId(),
            Sex = playerSex,
            Index = propIndex,
            isAnimated = true
        })
        TriggerServerEvent("mbt_metaclothes:giveProp", propData)
    else
        MBT.NotifyHandler(currLang["nothing_to_unwear"], "error")    
    end
    SendNUIMessage({action = "sendUiState", status = false})
end exports('handleProps', handleProps)

function handleTorsoUndress()
    local playerSex = getPedSex(cache.ped or PlayerPedId()) 
    local Arms = {Index = 3, Drawable = GetPedDrawableVariation(cache.ped or PlayerPedId(), 3)}
    local Bag = {Index = 5, Drawable = GetPedDrawableVariation(cache.ped or PlayerPedId(), 5)}
    local Tshirt = {Index = 8, Drawable = GetPedDrawableVariation(cache.ped or PlayerPedId(), 8)}
    local Jacket = {Index = 11, Drawable = GetPedDrawableVariation(cache.ped or PlayerPedId(), 11)}

    local topDressData = {
        Item = "topdress",
        Sex = playerSex,
        Kit = {
            Arms = {
                Index = Arms.Index,
                Drawable = Arms.Drawable,
                Texture  = GetPedTextureVariation(cache.ped or PlayerPedId(), Arms.Index),
                Palette =  GetPedPaletteVariation(cache.ped or PlayerPedId(), Arms.Index)
            },
            Tshirt = {
                Index = Tshirt.Index,
                Drawable = Tshirt.Drawable,
                Texture  = GetPedTextureVariation(cache.ped or PlayerPedId(), Tshirt.Index),
                Palette =  GetPedPaletteVariation(cache.ped or PlayerPedId(), Tshirt.Index)
            },
            Jacket = {
                Index = Jacket.Index,
                Drawable = Jacket.Drawable,
                Texture  = GetPedTextureVariation(cache.ped or PlayerPedId(), Jacket.Index),
                Palette =  GetPedPaletteVariation(cache.ped or PlayerPedId(), Jacket.Index)
            },
            Bag = {
                Index = Bag.Index,
                Drawable = Bag.Drawable,
                Texture  = GetPedTextureVariation(cache.ped or PlayerPedId(), Bag.Index),
                Palette =  GetPedPaletteVariation(cache.ped or PlayerPedId(), Bag.Index)
            },
        }
    }

    if isAbleToUndress({Type = "Drawables", Index = Tshirt.Index, Drawable = Tshirt.Drawable}) then
        setDefaultVariation({
            isAnimated = true,
            Player = cache.ped or PlayerPedId(),
            Sex = playerSex,
            Index = Tshirt.Index
        })
        setDefaultVariation({
            isAnimated = false,
            Player = cache.ped or PlayerPedId(),
            Sex = playerSex,
            Index = Arms.Index
        })
        setDefaultVariation({
            isAnimated = false,
            Player = cache.ped or PlayerPedId(),
            Sex = playerSex,
            Index = Jacket.Index
        })
        setDefaultVariation({
            isAnimated = false,
            Player = cache.ped or PlayerPedId(),
            Sex = playerSex,
            Index = Bag.Index
        })
        TriggerServerEvent("mbt_metaclothes:giveDressKit", topDressData)
    else
        MBT.NotifyHandler(currLang["nothing_to_unwear"], "error")  
    end
    SendNUIMessage({action = "sendUiState", status = false})
end exports('handleTorsoUndress', handleTorsoUndress)

function handleUndress(dressIndex)
    local playerSex = getPedSex(cache.ped or PlayerPedId()) 
    local currentDrawable = GetPedDrawableVariation(cache.ped or PlayerPedId(), dressIndex)
    local dressData = {
        Item = MBT.Drawables[dressIndex]["Item"],
        Index = dressIndex,
        Sex = playerSex,
        Drawable = currentDrawable,
        Texture  = GetPedTextureVariation(cache.ped or PlayerPedId(), dressIndex),
        Palette =  GetPedPaletteVariation(cache.ped or PlayerPedId(), dressIndex)
    }

    if isAbleToUndress({Type = "Drawables", Index = dressIndex, Drawable = currentDrawable}) then
        setDefaultVariation({
            Player = cache.ped or PlayerPedId(),
            Sex = playerSex,
            Index = dressIndex,
            isAnimated = true
        })
        TriggerServerEvent("mbt_metaclothes:giveDress", dressData)
    else
        MBT.NotifyHandler(currLang["nothing_to_unwear"], "error") 
    end
    SendNUIMessage({action = "sendUiState", status = false})
end exports('handleUndress', handleUndress)

function isAbleToUndress(data)
    local isAble = true
    local playerSex = getPedSex(cache.ped or PlayerPedId()) 
    local isWearingDefault = tableContainsValue({table = MBT[data.Type][data.Index]["Default"][playerSex], value = data.Drawable})
    
    if isTable(MBT[data.Type][data.Index]["Default"][playerSex]) then
        if isWearingDefault then
            if data.Index == 8 then
                local currentJacket = {Index = 11, Drawable = GetPedDrawableVariation(cache.ped or PlayerPedId(), 11)}
                if tableContainsValue({table = MBT[data.Type][currentJacket.Index]["Default"][playerSex], value = currentJacket.Drawable}) then -- Jacket?
                    isAble = false
                end
            else
                isAble = false
            end
        end
    end
    return isAble 
end

function setDefaultVariation(data)
    local drawable = MBT.Drawables[data.Index]["Default"][data.Sex]
    if isTable(MBT.Drawables[data.Index]["Default"][data.Sex]) then
        drawable = randomizeDress(MBT.Drawables[data.Index]["Default"][data.Sex])
    end
    if data.isAnimated then
        playEmote({
            Dict = MBT.Drawables[data.Index]["Animation"]["Dict"],
            Anim = MBT.Drawables[data.Index]["Animation"]["Anim"],
            Flag = MBT.Drawables[data.Index]["Animation"]["Flag"],
            Dur = MBT.Drawables[data.Index]["Animation"]["Duration"]
        }, function()
            SetPedComponentVariation(data.Player, data.Index, drawable, 0, 0)
        end)
    else
        SetPedComponentVariation(data.Player, data.Index, drawable, 0, 0)
    end
end

function setDefaultPropVariation (data)
    if data.isAnimated then
        playEmote({
            Dict = MBT.Props[data.Index]["Animation"]["Dict"],
            Anim = MBT.Props[data.Index]["Animation"]["Anim"],
            Flag = MBT.Props[data.Index]["Animation"]["Flag"],
            Dur = MBT.Props[data.Index]["Animation"]["Duration"]
        }, function()
            ClearPedProp(data.Player, data.Index)
        end)
    else
        ClearPedProp(data.Player, data.Index)
    end
end

function playEmote(data, cb)
	while not HasAnimDictLoaded(data.Dict) do RequestAnimDict(data.Dict) Wait(100) end
	if IsPedInAnyVehicle(cache.ped or PlayerPedId()) then data.Flag = 51 end
	TaskPlayAnim(cache.ped or PlayerPedId(), data.Dict, data.Anim, 3.0, 3.0, data.Dur, data.Flag, 0, false, false, false)
	local Pause = data.Dur-500 if Pause < 500 then Pause = 500 end
	Wait(Pause)
	if cb then cb() end
end

function randomizeDress(t)
    math.randomseed(GetGameTimer() * math.random(30123, 90456))
    return t[math.random(1, #t)]
end

function getPedSex(ped)
    local maleModel, femaleModel = `mp_m_freemode_01`, `mp_f_freemode_01`
    local playerModel = GetEntityModel(ped)
    if playerModel then
        if playerModel == maleModel then 
            return "male" 
        elseif playerModel == femaleModel then
            return "female"
        else  
            return "customSkin"
        end
    end
end

function tableContainsValue(data) 
    for i = 1, #data.table do
        if data.table[i] == data.value then return true end
    end
    return false
end

function isTable(x)
    return type(x) == "table" 
end

if MBT.Debug then
    
    RegisterCommand("setprop", function(source, args) 
        local propToSet = tonumber(args[1]) or 0
        local propDrawToSet = tonumber(args[2]) or 0
        print("Prop check ", propToSet)
        print("Prop check ", propDrawToSet)

        if propToSet == -1 then
            ClearPedProp(cache.ped or PlayerPedId(), 0)
        else
            SetPedPropIndex(cache.ped or PlayerPedId(), 0, propToSet, propDrawToSet, true)
        end
    end, false)

    RegisterCommand("setdraw", function(source, args) 
        local drawToSet = tonumber(args[1])
        local drawIndex = tonumber(args[2])
        local texture = tonumber(args[3]) or 0
        local palette = tonumber(args[4]) or 0
        SetPedComponentVariation(cache.ped or PlayerPedId(), drawToSet, drawIndex, texture, palette) 
    end, false)

    RegisterCommand("getdraw", function(source, args) 
        local drawToCheck = tonumber(args[1]) or 0
        print("Drawable check ", drawToCheck)
    
        print(MBT.Drawables[drawToCheck]["Label"]..": ", GetPedDrawableVariation(cache.ped or PlayerPedId(), drawToCheck))
        print("GetPedTextureVariation ", GetPedTextureVariation(cache.ped or PlayerPedId(), drawToCheck))
        print("GetPedPaletteVariation ", GetPedPaletteVariation(cache.ped or PlayerPedId(), drawToCheck))
    end, false)

    RegisterCommand("getprop", function(source, args) 
        local propToCheck = tonumber(args[1]) or 0
        print("Prop check ", propToCheck)
        
        print(MBT.Props[propToCheck]["Label"]..": ", GetPedPropIndex(cache.ped or PlayerPedId(), propToCheck))
        print("GetPedPropTextureIndex ", GetPedPropTextureIndex(cache.ped or PlayerPedId(), propToCheck))
        print("GetPedPaletteVariation ", GetPedPaletteVariation(cache.ped or PlayerPedId(), propToCheck))
    end, false)
end

local visorHelmets = {
    down = {
        [18] = 67, -- This is a dulpicate of 82
        [50] = 68,
        [51] = 69,
        [52] = 70,
        [53] = 71,
        [62] = 72,
        [73] = 74,
        [78] = 79,
        [80] = 81,
        [82] = 67,
        [116] = 117,
        [118] = 119,
        [123] = 124,
        [125] = 126,
        [128] = 127,
        [147] = 148,
    },
    up = {
        [67] = 82,
        [68] = 50,
        [69] = 51,
        [70] = 52,
        [71] = 53,
        [72] = 62,
        [74] = 73,
        [79] = 78,
        [81] = 80,
        [117] = 116,
        [119] = 118,
        [124] = 123,
        [126] = 125,
        [127] = 128,
        [148] = 147,
    }
}

local function SetVisor(playerPed, newDrawableId)
    local textureId = GetPedPropTextureIndex(playerPed, 0)
    SetPedPropIndex(playerPed, 0, newDrawableId, textureId, true)
end

local function ToggleVisor()
    local playerPed = cache.ped or PlayerPedId()
    local currentProp = GetPedPropIndex(playerPed, 0)

    if visorHelmets.down[currentProp] then
        lib.requestAnimDict("anim@mp_helmets@on_foot")
        TaskPlayAnim(playerPed, "anim@mp_helmets@on_foot", "visor_up", 2.0, 2.0, -1, 48, 0.0, false, false, false)
        Wait(500)
        SetVisor(playerPed, visorHelmets.down[currentProp])
        RemoveAnimDict("anim@mp_helmets@on_foot")
    elseif visorHelmets.up[currentProp] then
        lib.requestAnimDict("anim@mp_helmets@on_foot")
        TaskPlayAnim(playerPed, "anim@mp_helmets@on_foot", "visor_down", 2.0, 2.0, -1, 48, 0.0, false, false, false)
        Wait(500)
        SetVisor(playerPed, visorHelmets.up[currentProp])
        RemoveAnimDict("anim@mp_helmets@on_foot")
    else
        TriggerEvent('QBCore:Notify', 'Denne hjelmen har ikke et visir!', 'error')
    end
end

exports('toggleVisor', ToggleVisor)

local function ToggleClothingPiece(itemName, clothingType, index)
    local currentDrawable = GetPedDrawableVariation(cache.ped or PlayerPedId(), index)
    if isAbleToUndress({Type = clothingType, Index = index, Drawable = currentDrawable}) then
        handleUndress(index)
    else
        local item = exports.ox_inventory:Search('slots', itemName)
        if item[1] then
            exports.ox_inventory:useSlot(item[1].slot)
        end
    end
end

local function TakeOffMask()
    local currentDrawable = GetPedDrawableVariation(cache.ped or PlayerPedId(), 1)
    if isAbleToUndress({Type = "Drawables", Index = 1, Drawable = currentDrawable}) then
        handleUndress(1)
    end
end

exports('TakeOffMask', TakeOffMask)

-- Commands
local commands = {
    ["overdel"] = {
        helpText = "Ta av/på overdel",
        func = function()
            local currentDrawable = GetPedDrawableVariation(cache.ped or PlayerPedId(), 8)
            if isAbleToUndress({Type = "Drawables", Index = 8, Drawable = currentDrawable}) then
                handleTorsoUndress()
            else
                local item = exports.ox_inventory:Search('slots', "topdress")
                if item[1] then
                    exports.ox_inventory:useSlot(item[1].slot)
                end
            end
        end
    },
    ["torso"] = {
        synonym = "overdel"
    },
    ["bukse"] = {
        helpText = "Ta av/på bukse",
        func = function()
            ToggleClothingPiece("trousers", "Drawables", 4)
        end
    },
    ["pants"] = {
        synonym = "bukse"
    },
    ["maske"] = {
        helpText = "Ta av/på maske",
        func = function()
            ToggleClothingPiece("mask", "Drawables", 1)
        end
    },
    ["mask"] = {
        synonym = "maske"
    },
    ["sko"] = {
        helpText = "Ta av/på sko",
        func = function()
            ToggleClothingPiece("shoes", "Drawables", 6)
        end
    },
    ["shoes"] = {
        synonym = "sko"
    },
    ["tilbehør"] = {
        helpText = "Ta av/på tilbehør",
        func = function()
            ToggleClothingPiece("chain", "Drawables", 7)
        end
    },
    ["accessories"] = {
        synonym = "tilbehør"
    },
    ["tshirt"] = {
    synonym = "tskjorte"
    },
    ["tskjorte"] = {
        helpText = "Ta av/på t-skjorte",
        func = function()
            local currentDrawable = GetPedDrawableVariation(cache.ped or PlayerPedId(), 8)
            local playerGender = getPedSex(cache.ped or PlayerPedId())
            if not tableContainsValue({table = MBT["Drawables"][8]["Default"][playerGender], value = currentDrawable}) then
                handleUndress(8)
            else
                local item = exports.ox_inventory:Search('slots', "tshirt")
                if item[1] then
                    exports.ox_inventory:useSlot(item[1].slot)
                end
            end
        end
    },
    ["hansker"] = {
        helpText = "Ta av/på hansker",
        func = function()
            ToggleClothingPiece("arms", "Drawables", 3)
        end
    },
    ["gloves"] = {
        synonym = "hansker"
    },
    ["bag"] = {
        helpText = "Ta av/på bag",
        func = function()
            ToggleClothingPiece("bagvest", "Drawables", 5)
        end
    },
    ["vest"] = {
        helpText = "Ta av/på vest",
        func = function()
            ToggleClothingPiece("bodyarmor_clothing", "Drawables", 9)
        end
    },
    ["hatt"] = {
        helpText = "Ta av/på hatt",
        func = function()
            local currentProp = GetPedPropIndex(cache.ped or PlayerPedId(), 0)
            if isAbleToUndress({Type = "Props", Index = 0, Drawable = currentProp}) then
                handleProps(0)
            else
                local item = exports.ox_inventory:Search('slots', "hat")
                if item[1] then
                    exports.ox_inventory:useSlot(item[1].slot)
                end
            end
        end
    },
    ["hat"] = {
        synonym = "hatt"
    },
    ["briller"] = {
        helpText = "Ta av/på briller",
        func = function()
            local currentProp = GetPedPropIndex(cache.ped or PlayerPedId(), 1)
            if isAbleToUndress({Type = "Props", Index = 1, Drawable = currentProp}) then
                handleProps(1)
            else
                local item = exports.ox_inventory:Search('slots', "glasses")
                if item[1] then
                    exports.ox_inventory:useSlot(item[1].slot)
                end
            end
        end
    },
    ["øredobb"] = {
        synonym = "earrings"
    },
    ["earrings"] = {
        helpText = "Ta av/på øredobb",
        func = function()
            local currentProp = GetPedPropIndex(cache.ped or PlayerPedId(), 2)
            if isAbleToUndress({Type = "Props", Index = 2, Drawable = currentProp}) then
                handleProps(2)
            else
                local item = exports.ox_inventory:Search('slots', "earrings")
                if item[1] then
                    exports.ox_inventory:useSlot(item[1].slot)
                end
            end
        end
    },
    ["glasses"] = {
        synonym = "briller"
    },
    ["watch"] = {
        synonym = "klokke"
    },
    ["klokke"] = {
        helpText = "Ta av/på klokke",
        func = function()
            local currentProp = GetPedPropIndex(cache.ped or PlayerPedId(), 6)
            if isAbleToUndress({Type = "Props", Index = 6, Drawable = currentProp}) then
                handleProps(6)
            else
                local item = exports.ox_inventory:Search('slots', "watch")
                if item[1] then
                    exports.ox_inventory:useSlot(item[1].slot)
                end
            end
        end
    },
    ["visir"] = {
        helpText = "Ta opp/ned visir",
        func = function()
            ToggleVisor()
        end
    },
    ["visor"] = {
        synonym = "visir"
    }
}

for command, data in pairs(commands) do
    local tempData = nil

    if data.synonym then
        tempData = commands[data.synonym]
    else
        tempData = data
    end

    RegisterCommand(command, function()
        tempData.func()
    end, false)

    TriggerEvent('chat:addSuggestion', '/'..command, tempData.helpText)
end
