
local originalSkin = nil
local blip = nil

local function AutoDetectFramework()
    if GetResourceState("es_extended") == "started" then
        return "ESX"
    elseif GetResourceState("qb-core") == "started" then
        return "qbcore"
    else
        return "standalone"
    end
end

local function AutoDetectTarget()
    if GetResourceState("qtarget") == "started" then
        return "qtarget"
    elseif GetResourceState("qb-target") == "started" then
        return "qb-target"
    elseif GetResourceState("ox_target") == "started" then
        return "ox_target"
    end
end

local function AutoDetectClothing()
    if GetResourceState("esx_skin") == "started" and GetResourceState("ox_appearance") ~= "started" and GetResourceState("fivem-appearance") ~= "started" then
        return "esx_skin"
    elseif GetResourceState("qb-clothing") == "started" then
        return "qb-clothing"
    elseif GetResourceState("ox_appearance") == "started" then
        return "ox_appearance"
    elseif GetResourceState("fivem-appearance") == "started" then
        return "fivem-appearance"
    end
end

if Config.Framework == "auto-detect" then
    Config.Framework = AutoDetectFramework()
end

if Config.FrameworkTarget == "auto-detect" then
    Config.FrameworkTarget = AutoDetectTarget()
end

if Config.Framework == "ESX" then
    if Config.NewESX then
        ESX = exports["es_extended"]:getSharedObject()
    else
        ESX = nil
        CreateThread(function()
            while ESX == nil do
                TriggerEvent("esx:getSharedObject", function(obj) ESX = obj end)
                Wait(100)
            end
        end)
    end
elseif Config.Framework == "qbcore" then
    QBCore = nil
    QBCore = exports["qb-core"]:GetCoreObject()

elseif Config.Framework == "standalone" then
    -- ADD YOU FRAMEWORK
end

Notify = function(type, title, text)
    if Config.NotificationType == "ESX" then
        ESX.ShowNotification(text)
    elseif Config.NotificationType == "ox_lib" then
        if type == "info" then
            lib.notify({
                title = title,
                description = text,
                type = "inform"
            })
        elseif type == "error" then
            lib.notify({
                title = title,
                description = text,
                type = "error"
            })
        elseif type == "success" then
            lib.notify({
                title = title,
                description = text,
                type = "success"
            })
        elseif Config.NotificationType == "qbcore" then
            if type == "success" then
                QBCore.Functions.Notify(text, "success")
            elseif type == "info" then
                QBCore.Functions.Notify(text, "primary")
            elseif type == "error" then
                QBCore.Functions.Notify(text, "error")
            end
        elseif Config.NotificationType == "custom" then
            print("add your notification system! in cl_Utils.lua")
            -- ADD YOUR NOTIFICATION | TYPES ARE info, error, success
        end
    end
end

ProgressBar = function(duration, label)
    if Config.Progress == "ox_lib" then
        lib.progressBar({
            duration = duration,
            label = label,
            useWhileDead = false,
            canCancel = false
        })
    elseif Config.Progress == "qbcore" then
        QBCore = exports['qb-core']:GetCoreObject()
        QBCore.Functions.Progressbar(label, label, duration - 500, false, true, {
        }, {}, {}, {}, function()
        end)
        Wait(duration)
    elseif Config.Progress == "progressBars" then
        exports['progressBars']:startUI(duration, label)
        Wait(duration)
    end
end

function AddTargetEntity(entity, options, eventOptions)
    if Config.FrameworkTarget == 'qtarget' then
        exports.qtarget:AddTargetEntity(entity, options, eventOptions)
    elseif Config.FrameworkTarget == 'ox_target' then
        exports.ox_target:addLocalEntity(entity, options, eventOptions)
    elseif Config.FrameworkTarget == 'qb-target' then
          exports['qb-target']:AddEntityZone(name, entity, options, eventOptions)
    end
end

function AddCircleZone(name, coords, radius, options, eventOptions)
    if Config.FrameworkTarget == 'qtarget' then
        exports.qtarget:AddCircleZone(name, coords, radius, options, eventOptions)
    elseif Config.FrameworkTarget == 'ox_target' then
        exports.qtarget:AddCircleZone(name, coords, radius, options, eventOptions)
    elseif Config.FrameworkTarget == 'qb-target' then
        exports['qb-target']:AddCircleZone(name, coords, radius, options, eventOptions)
    end
end

function RemoveZone(name)
    if Config.FrameworkTarget == 'qtarget' then
        exports.qtarget:RemoveZone(name)
    elseif Config.FrameworkTarget == 'ox_target' then
        exports.qtarget:RemoveZone(name)
    elseif Config.FrameworkTarget == 'qb-target' then
        exports['qb-target']:RemoveZone(name)
    end
end

function OpenContextMenu(menu)
    local _options = {}

    if menu.header then
        table.insert(_options, { isMenuHeader = true, header = menu.header.title })
    end

    for _, item in pairs(menu.options) do
        table.insert(_options, {
            header = item.title,
            txt = item.description or nil,
            onSelect = item.onSelect,  -- Changed from params.event to direct onSelect
            args = item.args,
            metadata = item.metadata,
            disabled = item.disabled or false,
            icon = item.icon or nil,
            image = item.image or nil,
            arrow = item.arrow or nil,
            data = item.data or nil
        })
    end

    if Config.Menu == 'ox_lib' then
        local oxOptions = {}
        for _, item in pairs(_options) do
            if not item.isMenuHeader then
                table.insert(oxOptions, {
                    title = item.header,
                    description = item.txt,
                    onSelect = function()
                        if item.onSelect then
                            item.onSelect(item.args)
                        end
                    end,
                    icon = item.icon
                })
            end
        end

        lib.registerContext({
            id = menu.id or 'custom_menu',
            title = menu.header and menu.header.title or 'Výběr možností',
            options = oxOptions
        })
        lib.showContext(menu.id or 'custom_menu')

    elseif Config.Menu == 'qbcore' then
        local qbOptions = {}
        for _, item in pairs(_options) do
            if not item.isMenuHeader then
                table.insert(qbOptions, {
                    header = item.header,
                    txt = item.txt,
                    params = {
                        action = function()
                            if item.onSelect then
                                item.onSelect(item.args)
                            end
                        end
                    },
                    icon = item.icon
                })
            end
        end
        exports['qb-menu']:openMenu(qbOptions)

    elseif Config.Menu == 'ESX' then
        local elements = {}
        for _, item in pairs(_options) do
            if not item.isMenuHeader then
                table.insert(elements, { 
                    label = item.header, 
                    action = function()
                        if item.onSelect then
                            item.onSelect(item.args)
                        end
                    end
                })
            end
        end

        ESX.UI.Menu.Open('default', GetCurrentResourceName(), menu.id or 'custom_menu', {
            title = menu.header and menu.header.title or 'Výběr možností',
            align = 'top-left',
            elements = elements
        }, function(data, menu)
            menu.close()
        end, function(data, menu)
            menu.close()
        end)

    else
        print("❌ [ERROR]: Neznámý typ menu v Config.Menu")
    end
end


function AddFuel(vehicle)
    if Config.FuelType == 'legacy_fuel' then
        exports["LegacyFuel"]:SetFuel(vehicle, 100)
    elseif Config.FuelType == 'ps_fuel' then
        exports["ps-fuel"]:SetFuel(vehicle, 100)
    elseif Config.FuelType == 'ox_fuel' then
        Entity(vehicle).state.fuel = 100
    elseif Config.FuelType == 'cdn_fuel' then
        exports["cdn-fuel"]:SetFuel(vehicle, 100) 
    elseif Config.FuelType == 'rcore' then
        exports["rcore_fuel"]:SetVehicleFuel(vehicle, 100)
    end
end


function AddVehicleKeys(vehicle)
    local model = string.lower(GetDisplayNameFromVehicleModel(GetEntityModel(vehicle)))
    local plate = GetVehicleNumberPlateText(vehicle)

    if Config.KeySystem == 'qs' then
        exports['qs-vehiclekeys']:GiveKeys(plate, model)
    elseif Config.KeySystem == 'wasabi' then
        exports.wasabi_carlock:GiveKey(plate)
    elseif Config.KeySystem == 'fivecode' then
        exports.fivecode_carkeys:GiveKey(vehicle, false, false)
    elseif Config.KeySystem == 'qbcore' then
        QBCore = exports["qb-core"]:GetCoreObject()
        TriggerEvent("vehiclekeys:client:SetOwner", QBCore.Functions.GetPlate(vehicle))
    end
end

function RemoveVehicleKeys(vehicle)
    local model = string.lower(GetDisplayNameFromVehicleModel(GetEntityModel(vehicle)))
    local plate = GetVehicleNumberPlateText(vehicle)

    if Config.KeySystem == 'qs' then
    exports['qs-vehiclekeys']:RemoveKeys(plate, model)
    elseif Config.qsKeySystem == 'wasabi' then
        exports.wasabi_carlock:RemoveKey(plate)
    elseif Config.KeySystem == 'fivecode' then
        exports.fivecode_carkeys:GiveKey(vehicle, false, true)
    elseif Config.KeySystem == 'none' then
        
    end
end

function GetPlayerJob()
    if Config.Framework == 'ESX' then
        if ESX and ESX.GetPlayerData and ESX.GetPlayerData().job then
            return ESX.GetPlayerData().job.name
        end
    elseif Config.Framework == 'qbcore' then
        local playerData = QBCore.Functions.GetPlayerData()
        if playerData and playerData.job then
            return playerData.job.name
        end
    end
    return nil
end

local blip = nil

function StartJobBlipThread()
    if jobThreadStarted then return end
    jobThreadStarted = true

    CreateThread(function()
        local lastJob = nil

        while true do
            local playerJob = GetPlayerJob()

            while not playerJob do
                playerJob = GetPlayerJob()
                Wait(500)
            end

            if playerJob ~= lastJob then
                lastJob = playerJob

                if blip then
                    RemoveBlip(blip)
                    blip = nil
                end

                if not Config.RequireJob or playerJob == Config.Job then
                    local blipPos = Config.StartJobLocation.StartJob.coords
                    blip = AddBlipForCoord(blipPos.x, blipPos.y, blipPos.z)

                    SetBlipSprite(blip, Config.StartJobLocation.StartJob.Blip.Sprite)
                    SetBlipDisplay(blip, 4)
                    SetBlipScale(blip, Config.StartJobLocation.StartJob.Blip.Scale)
                    SetBlipColour(blip, Config.StartJobLocation.StartJob.Blip.Colour)
                    SetBlipAsShortRange(blip, true)

                    BeginTextCommandSetBlipName("STRING")
                    AddTextComponentString(Config.StartJobLocation.StartJob.Blip.Text)
                    EndTextCommandSetBlipName(blip)
                end
            end

            Wait(2000)
        end
    end)
end

StartJobBlipThread()




local GarageZone = {}
local GarageBlip = nil

ReturnVehicleFarmerJob = function (Vehicle)
    local blipArgs = {
        coords = Config.StartJobLocation.ReturnVehicleLocation.Location,
        blip = {
            info = {
                id = Config.StartJobLocation.ReturnVehicleLocation.Blip.Sprite,
                size = Config.StartJobLocation.ReturnVehicleLocation.Blip.Scale,
                color = Config.StartJobLocation.ReturnVehicleLocation.Blip.Colour
            },
            title = Config.StartJobLocation.ReturnVehicleLocation.Blip.Text
        }
    }
    GarageBlip = CreateBlip(blipArgs, true)
    GarageZone['Garage'] = lib.zones.sphere({
        coords = Config.StartJobLocation.ReturnVehicleLocation.Location,
        radius = 10.0,
        debug = false,
        onEnter = function ()
            TextUIShow('[E] - Return Vehicle')
        end,
        inside = function()
            if IsPedSittingInVehicle(PlayerPedId(), Vehicle) then
                if IsControlJustReleased(0, 38) then
                    GarageZone['Garage']:remove()
                    TextUIHide()
                    RemoveVehicleKeys(Vehicle)
                    Wait(50)
                    DeleteVehicle(Vehicle)
                    Vehicle = nil
                    RemoveBlip(GarageBlip)
                    SendNUIMessage({
                        action  = 'toggleUI',
                        visible = false
                    })
                end
            else
                print('You must sit in Vehicle')
            end
        end,
    })
end

TextUIShow = function(text)
    if Config.TextUI == "ox_lib" then
        lib.showTextUI(text, {
            position = "top-center",
        })
    elseif Config.TextUI == "ESX" then
        exports["esx_textui"]:TextUI(text)
    elseif Config.TextUI == "luke" then
        TriggerEvent('luke_textui:ShowUI', text)
    elseif Config.TextUI == "custom" then
        print("add your textui system! in cl_Utils.lua")
        -- ADD YOUR TEXTUI | TO SHOW
    end
end

IsTextUIShowed = function()
    if Config.TextUI == "ox_lib" then
        return lib.isTextUIOpen()
    elseif Config.TextUI == "ESX" then
        --exports["esx_textui"]:TextUI(text)
    elseif Config.TextUI == "luke" then
        --TriggerEvent('luke_textui:ShowUI', text)
    elseif Config.TextUI == "custom" then
        print("add your textui system! in cl_Utils.lua")
        -- ADD YOUR TEXTUI | TO SHOW
    end
end

TextUIHide = function()
    if Config.TextUI == "ox_lib" then
        lib.hideTextUI()
    elseif Config.TextUI == "ESX" then
        exports["esx_textui"]:HideUI()
    elseif Config.TextUI == "luke" then
        TriggerEvent('luke_textui:HideUI')
    elseif Config.TextUI == "custom" then
        print("add your textui system! in cl_Utils.lua")
        -- ADD YOUR TEXTUI | TO HIDE
    end
end




function OpenMenu(menuData)
    if Config.Menu == "ox_lib" then
       
        local contextMenu = {}
        
        for i, item in ipairs(menuData.options) do
            table.insert(contextMenu, {
                title = item.title,
                description = item.description or "",
                icon = item.icon or nil,
                onSelect = item.onSelect,
                disabled = item.disabled or false,
                metadata = item.metadata or nil
            })
        end
        
        lib.registerContext({
            id = menuData.id or 'default_menu',
            title = menuData.title or 'Menu',
            options = contextMenu
        })
        
        lib.showContext(menuData.id or 'default_menu')
        
    elseif Config.Menu == "qbcore" then
        local QBCore = exports['qb-core']:GetCoreObject()
        
        if not QBCore then
            return
        end
        
        local qbMenu = {
            {
                header = menuData.title or "Menu",
                isMenuHeader = true
            }
        }
        
        for i, item in ipairs(menuData.options) do
            table.insert(qbMenu, {
                header = item.title,
                txt = item.description or "",
                icon = item.icon or nil,
                params = {
                    event = item.event or nil,
                    args = item.args or {},
                    isServer = item.isServer or false,
                    isCommand = item.isCommand or false,
                    isAction = item.onSelect and true or false,
                    action = item.onSelect
                },
                disabled = item.disabled or false
            })
        end
        
        table.insert(qbMenu, {
            header = "❌ Close",
            params = {
                event = "qb-menu:closeMenu"
            }
        })
        
        exports['qb-menu']:openMenu(qbMenu)
        
    else
        print("^1[ERROR]^7 Nepodporovaný menu systém: " .. tostring(Config.Menu))
    end
end



Draw3DText = function(coords, text)
    local onScreen, _x, _y = World3dToScreen2d(coords.x, coords.y, coords.z)
    
    if onScreen then
        SetTextFont(Config.FontId)
        SetTextScale(0.33, 0.30)
        SetTextDropshadow(10, 100, 100, 100, 255)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 255)
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x,_y)
        local factor = (string.len(text)) / 350
        DrawRect(_x,_y+0.0135, 0.025+ factor, 0.03, 0, 0, 0, 10)
    end
end




function SaveOriginalOutfit()
    local sys = Config.Clothing

    if sys == "esx_skin" then
      TriggerEvent('skinchanger:getSkin', function(skin)
        originalSkin = skin
      end)
  
    elseif sys == "qb-clothing" then
      local pdata = exports['qb-clothing']:GetPlayerData()
      originalSkin = pdata and pdata.skin or nil
  
    elseif sys == "fivem-appearance" then
      originalSkin = exports['fivem-appearance']:requestCurrentSkin()
  
    elseif sys == "ox_appearance" then
      originalSkin = exports['ox_appearance']:GetAppearance()
  
    elseif sys == "illenium-appearance" then
      originalSkin = exports['illenium-appearance']:GetPedAppearance()
    end
  end

  function ApplyJobOutfit(missionName)

    local outfitData = Config.Outfits[missionName]
    if not outfitData then
      print("^1[JobOutfit]^7 Žádný outfit pro misi/job: "..missionName)
      return
    end

    local playerPed = PlayerPedId()
    local isMale = (GetEntityModel(playerPed) == GetHashKey("mp_m_freemode_01"))
  
    local data = isMale and outfitData.male or outfitData.female

  
    local sys = Config.Clothing
    if sys == "esx_skin" then

        TriggerEvent('skinchanger:loadClothes', originalSkin, data)
  
    elseif sys == "qb-clothing" then
      exports['qb-clothing']:setPlayerOutfit({
        outfitData = data,
        type = "job"
      })
  
    elseif sys == "fivem-appearance" then
      exports['fivem-appearance']:setPlayerSkin(data)
  
    elseif sys == "ox_appearance" then
      exports['ox_appearance']:SetAppearance(data)
  
    elseif sys == "illenium-appearance" then
      exports['illenium-appearance']:ApplyPedAppearance(data)
    end
  end
  
  function RestoreOriginalOutfit()
    if not originalSkin then
      print("^1[JobOutfit]^7 Nelze obnovit – žádný uložený outfit.")
      return
    end
  
    local sys = Config.Clothingm
    if sys == "esx_skin" then
      TriggerEvent('skinchanger:loadSkin', originalSkin)
  
    elseif sys == "qb-clothing" then
      exports['qb-clothing']:setPlayerOutfit({
        outfitData = originalSkin,
        type = "saved"
      })
  
    elseif sys == "fivem-appearance" then
      exports['fivem-appearance']:setPlayerSkin(originalSkin)
  
    elseif sys == "ox_appearance" then
      exports['ox_appearance']:SetAppearance(originalSkin)
  
    elseif sys == "illenium-appearance" then
      exports['illenium-appearance']:ApplyPedAppearance(originalSkin)
    end
  
    originalSkin = nil
  end
  
