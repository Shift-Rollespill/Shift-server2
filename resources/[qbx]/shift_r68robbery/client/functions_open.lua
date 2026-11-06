QBCore = exports['qb-core']:GetCoreObject()

---- Vault Door targets -------
if Config.Target == "ox" or Config.Target == "qtarget" then
for k, v in pairs(Config.Panels) do
    exports.qtarget:AddBoxZone("R68Panels"..k, vector3(v.coords.x, v.coords.y, v.coords.z), v.size.x, v.size.y, {
        name = "R68Panels"..k,
        heading = v.heading,
        debugPoly = false,
        minZ = v.minZ,
        maxZ = v.maxZ,
    }, {
        options = {
            {
                action = function()
                    if Config.inventory == 'ox' then
                        local usb = exports.ox_inventory:Search(2, 'hack_usb')
                        if usb > 0 then
                            PanelsMinigame(k, success)
                        else
                            Notifi({ title = Config.title, text = Text('nousb'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
                        end
                    elseif Config.inventory == 'other' then
                        QBCore.Functions.TriggerCallback('estrp-r68robbery:getitem', function(hasusb)
                            if hasusb then
                                PanelsMinigame(k, success)
                            else
                                Notifi({ title = Config.title, text = Text('nousb'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
                            end
                        end, 'hack_usb')
                    end
                end,
                icon = "fa-brands fa-nfc-directional",
                label = Text("hackpanel").. k,
                canInteract = function()
                    if v.isOpened or v.isBusy then
                        return false
                    end
                    return true
                end,
            },
        },
        distance = 3.5,
    })
end

for k, v in pairs(Config.PCS) do   
exports.qtarget:AddBoxZone("R68PC"..k, vector3(v.coords.x, v.coords.y, v.coords.z), v.size.x, v.size.y, {
    name = "R68PC"..k,
    heading = v.heading,
    debugPoly = false,
    minZ = v.minZ,
    maxZ = v.maxZ
}, {
    options = {
        {
            action = function()
                if Config.inventory == 'ox' then
                    local usb = exports.ox_inventory:Search(2, 'hack_usb')
                    if usb and usb > 0 then
                        R68PCHack(k)
                    else
                        Notifi({ title = Config.title, text = Text('nousb'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
                    end
                elseif Config.inventory == 'other' then
                    QBCore.Functions.TriggerCallback('estrp-r68robbery:getitem', function(hasusb)
                        if hasusb then
                            R68PCHack(k)
                        else
                            Notifi({ title = Config.title, text = Text('nousb'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
                        end
                    end, 'hack_usb')
                end
            end,
            icon = "fa-solid fa-laptop-code",
            label = Text("enablepanel3"),
            canInteract = function()
                if v["isHacked"] or v["isBusy"] then 
                    return false
                end
                return true
            end,
        },
    },
    job = {"all"},
    distance = 3.0
})    
end
----- TARGETS ---------------
    for k, v in pairs(Config.ThermiteLocations) do
        exports.qtarget:AddBoxZone("R68Thermites"..k, vector3(v.coords.x, v.coords.y, v.coords.z), v.size.x, v.size.y, {
            name = "R68Thermites"..k,
            heading = v.heading,
            debugPoly = false,
            minZ = v.minZ,
            maxZ = v.maxZ,
        }, {
            options = {
                {
                    action = function()
                        if Config.inventory == 'ox' then
                            local thermite = exports.ox_inventory:Search(2, 'thermite')
                            if thermite > 0 then
                                R68Thermitedoorminigame(k)
                            else
                                Notifi({ title = Config.title, text = Text('nothermite'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
                            end
                        elseif Config.inventory == 'qs' or Config.inventory == 'other' then
                            QBCore.Functions.TriggerCallback('estrp-r68robbery:getitem', function(thermite)
                                if thermite then
                                    R68Thermitedoorminigame(k)
                                else
                                    Notifi({ title = Config.title, text = Text('nothermite'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
                                end
                            end, 'thermite')
                        end
                    end,
                    icon = "fa-solid fa-bomb",
                    label = Text("plantthermite"),
                    canInteract = function()
                        if v.isPlaced or v.isBusy or not panel3enabled then
                            return false
                        end
                        return true
                    end,
                },
            },
            job = {"all"},
            distance = 1.5,
        })
    end

    if Config.Robtype == "bomb"then
        exports.qtarget:AddBoxZone("PlantC4R68", vector3(967.96, 2645.57, 38.72), 0.25, 1.9, {
            name = "PlantC4R68",
            heading = 270,
            debugPoly = false,
            minZ = 38.0,
            maxZ = 40.0
        }, {
            options = {
                {
                    action = function()
                        if Config.inventory == 'ox' then
                            local c4 = exports.ox_inventory:Search(2, 'c4_bomb')
                            if c4 > 0 then
                                R68BankC4Minigame()
                            else
                                Notifi({ title = Config.title, text = Text('noc4'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
                            end
                        elseif Config.inventory == 'qs' or Config.inventory == 'other' then
                            QBCore.Functions.TriggerCallback('estrp-r68robbery:getitem', function(c4amount)
                                if c4amount then
                                    R68BankC4Minigame()
                                else
                                    Notifi({ title = Config.title, text = Text('noc4'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
                                end
                            end, 'c4_bomb')
                        end
                    end,
                    icon = "fa-solid fa-explosion",
                    label = Text("plantc4"),
                    canInteract = function()
                        -- C4/bor på hvelvdøra først etter at PC-en er hacket
                        if VaultDoorOpen or not panel3enabled then 
                            return false
                        end
                        return true
                    end,
                },
            },
            job = {"all"},
            distance = 3.0
        }) 
    else
end
if Config.Robtype == "drilling"then
        exports.qtarget:AddBoxZone("placedrillR68", vector3(967.96, 2645.57, 38.72), 0.25, 1.9, {
            name = "placedrillR68",
            heading = 270,
            debugPoly = false,
            minZ = 38.0,
            maxZ = 40.0
        }, {
            options = {
                {
                    action = function()
                        if Config.inventory == 'ox' then
                            local tdrill = exports.ox_inventory:Search(2, 'thermaldrill')
                            if tdrill > 0 then
                                R68VaultDrill()
                            else
                                Notifi({ title = Config.title, text = Text('nothermal'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
                            end
                        elseif Config.inventory == 'qs' or Config.inventory == 'other' then
                            QBCore.Functions.TriggerCallback('estrp-r68robbery:getitem', function(highgrade)
                                if highgrade then
                                    R68VaultDrill()
                                else
                                    Notifi({ title = Config.title, text = Text('nothermal'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
                                end
                            end, 'thermaldrill')
                        end
                    end,
                    icon = "fa-solid fa-vault",
                    label = Text("placedrill"),
                    canInteract = function()
                        -- C4/bor på hvelvdøra først etter at PC-en er hacket
                        if VaultDoorOpen or not panel3enabled then 
                            return false
                        end
                        return true
                    end,
                },
            },
            job = {"all"},
            distance = 3.0
        }) 
    else
    end

for k, v in pairs(Config.Targets) do
    exports.qtarget:AddBoxZone("R68Box"..k, vector3(v.coords.x, v.coords.y, v.coords.z), v.size.x, v.size.y, {
        name = "R68Box"..k,
        heading = v.heading,
        debugPoly = false,
        minZ = v.minZ,
        maxZ = v.maxZ,
    }, {
        options = {
            {
                action = function()
                    if Config.inventory == 'ox' then
                        local drill = exports.ox_inventory:Search(2, 'drill')
                            if drill > 0 then
                                Drill(v.bank or 1, k)  
                            else
                                Notifi({ title = Config.title, text = Text('nodrill'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
                            end
                    elseif Config.inventory == 'qs' or Config.inventory == 'other' then
                        QBCore.Functions.TriggerCallback('estrp-r68robbery:getitem', function(drill)
                            if drill then
                                Drill(v.bank or 1, k) 
                            else
                                Notifi({ title = Config.title, text = Text('nodrill'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
                            end
                        end, 'drill')
                    end
                end,
                icon = "fa-solid fa-lock",
                label = Text("drill"),
                canInteract = function()
                    if v.isOpened or v.isBusy or not r68heist or not VaultDoorOpen then
                        return false
                    end
                    return true
                end,
            },
        },
        job = {"all"},
        distance = 1.5,
    })
end

exports.qtarget:AddBoxZone("R68Vitrine", vector3(964.41, 2656.59, 39.72), 1, 1, {
    name = "R68Vitrine",
    heading = 0,
    debugPoly = false,
    minZ = 39.0,
    maxZ = 40.0
}, {
    options = {
        {
            action = function()
                if Config.inventory == 'ox' then
                    local cutter = exports.ox_inventory:Search(2, 'glass_cutter')
                    if cutter > 0 then
                        GlassCuttingScene()
                    else
                        Notifi({ title = Config.title, text = Text('nocutter'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
                    end
                elseif Config.inventory == 'qs' or Config.inventory == 'other' then
                    QBCore.Functions.TriggerCallback('estrp-r68robbery:getitem', function(cutter)
                        if cutter then
                            GlassCuttingScene()
                        else
                            Notifi({ title = Config.title, text = Text('nocutter'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
                        end
                    end, 'glass_cutter')
                end
            end,
            icon = "fa-regular fa-gem",
            label = Text("cutglass"),
            canInteract = function()
                if r68Cutted or not r68heist or not VaultDoorOpen or not GlassCutting or not GlassCutting['globalItem'] then
                    return false
                end
                return true
            end,
        },
    },
    job = {"all"},
    distance = 3.0
})
elseif Config.Target == "qb" then
---- Vault Door targets -------
for k, v in pairs(Config.Panels) do
    exports['qb-target']:AddBoxZone("R68Panels"..k, vector3(v.coords.x, v.coords.y, v.coords.z), v.size.x, v.size.y, {
        name = "R68Panels"..k,
        heading = v.heading,
        debugPoly = false,
        minZ = v.minZ,
        maxZ = v.maxZ,
    }, {
        options = {
            {
                action = function()
                    if Config.inventory == 'ox' then
                        local usb = exports.ox_inventory:Search(2, 'hack_usb')
                        if usb > 0 then
                            PanelsMinigame(k, success)
                        else
                            Notifi({ title = Config.title, text = Text('nousb'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
                        end
                    elseif Config.inventory == 'other' then
                        QBCore.Functions.TriggerCallback('estrp-r68robbery:getitem', function(hasusb)
                            if hasusb then
                                PanelsMinigame(k, success)
                            else
                                Notifi({ title = Config.title, text = Text('nousb'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
                            end
                        end, 'hack_usb')
                    end
                end,
                icon = "fa-brands fa-nfc-directional",
                label = Text("hackpanel").. k,
                canInteract = function()
                    if v.isOpened or v.isBusy then
                        return false
                    end
                    return true
                end,
            },
        },
        distance = 3.5,
    })
end

for k, v in pairs(Config.PCS) do   
exports['qb-target']:AddBoxZone("R68PC"..k, vector3(v.coords.x, v.coords.y, v.coords.z), v.size.x, v.size.y, {
    name = "R68PC"..k,
    heading = v.heading,
    debugPoly = false,
    minZ = v.minZ,
    maxZ = v.maxZ
}, {
    options = {
        {
            action = function()
                if Config.inventory == 'ox' then
                    local usb = exports.ox_inventory:Search(2, 'hack_usb')
                    if usb and usb > 0 then
                        R68PCHack(k)
                    else
                        Notifi({ title = Config.title, text = Text('nousb'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
                    end
                elseif Config.inventory == 'other' then
                    QBCore.Functions.TriggerCallback('estrp-r68robbery:getitem', function(hasusb)
                        if hasusb then
                            R68PCHack(k)
                        else
                            Notifi({ title = Config.title, text = Text('nousb'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
                        end
                    end, 'hack_usb')
                end
            end,
            icon = "fa-solid fa-laptop-code",
            label = Text("enablepanel3"),
            canInteract = function()
                if v["isHacked"] or v["isBusy"] then 
                    return false
                end
                return true
            end,
        },
    },
    job = {"all"},
    distance = 3.0
})    
end
----- TARGETS ---------------
    for k, v in pairs(Config.ThermiteLocations) do
        exports['qb-target']:AddBoxZone("R68Thermites"..k, vector3(v.coords.x, v.coords.y, v.coords.z), v.size.x, v.size.y, {
            name = "R68Thermites"..k,
            heading = v.heading,
            debugPoly = false,
            minZ = v.minZ,
            maxZ = v.maxZ,
        }, {
            options = {
                {
                    action = function()
                        if Config.inventory == 'ox' then
                            local thermite = exports.ox_inventory:Search(2, 'thermite')
                            if thermite > 0 then
                                R68Thermitedoorminigame(k)
                            else
                                Notifi({ title = Config.title, text = Text('nothermite'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
                            end
                        elseif Config.inventory == 'qs' or Config.inventory == 'other' then
                            QBCore.Functions.TriggerCallback('estrp-r68robbery:getitem', function(thermite)
                                if thermite then
                                    R68Thermitedoorminigame(k)
                                else
                                    Notifi({ title = Config.title, text = Text('nothermite'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
                                end
                            end, 'thermite')
                        end
                    end,
                    icon = "fa-solid fa-bomb",
                    label = Text("plantthermite"),
                    canInteract = function()
                        if v.isPlaced or v.isBusy or not panel3enabled then
                            return false
                        end
                        return true
                    end,
                },
            },
            job = {"all"},
            distance = 1.5,
        })
    end

    if Config.Robtype == "bomb"then
        exports['qb-target']:AddBoxZone("PlantC4R68", vector3(967.96, 2645.57, 38.72), 0.25, 1.9, {
            name = "PlantC4R68",
            heading = 270,
            debugPoly = false,
            minZ = 38.0,
            maxZ = 40.0
        }, {
            options = {
                {
                    action = function()
                        if Config.inventory == 'ox' then
                            local c4 = exports.ox_inventory:Search(2, 'c4_bomb')
                            if c4 > 0 then
                                R68BankC4Minigame()
                            else
                                Notifi({ title = Config.title, text = Text('noc4'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
                            end
                        elseif Config.inventory == 'qs' or Config.inventory == 'other' then
                            QBCore.Functions.TriggerCallback('estrp-r68robbery:getitem', function(c4amount)
                                if c4amount then
                                    R68BankC4Minigame()
                                else
                                    Notifi({ title = Config.title, text = Text('noc4'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
                                end
                            end, 'c4_bomb')
                        end
                    end,
                    icon = "fa-solid fa-explosion",
                    label = Text("plantc4"),
                    canInteract = function()
                        -- C4/bor på hvelvdøra først etter at PC-en er hacket
                        if VaultDoorOpen or not panel3enabled then 
                            return false
                        end
                        return true
                    end,
                },
            },
            job = {"all"},
            distance = 3.0
        }) 
    else
end
if Config.Robtype == "drilling"then
        exports['qb-target']:AddBoxZone("placedrillR68", vector3(967.96, 2645.57, 38.72), 0.25, 1.9, {
            name = "placedrillR68",
            heading = 270,
            debugPoly = false,
            minZ = 38.0,
            maxZ = 40.0
        }, {
            options = {
                {
                    action = function()
                        if Config.inventory == 'ox' then
                            local tdrill = exports.ox_inventory:Search(2, 'thermaldrill')
                            if tdrill > 0 then
                                R68VaultDrill()
                            else
                                Notifi({ title = Config.title, text = Text('nothermal'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
                            end
                        elseif Config.inventory == 'qs' or Config.inventory == 'other' then
                            QBCore.Functions.TriggerCallback('estrp-r68robbery:getitem', function(highgrade)
                                if highgrade then
                                    R68VaultDrill()
                                else
                                    Notifi({ title = Config.title, text = Text('nothermal'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
                                end
                            end, 'thermaldrill')
                        end
                    end,
                    icon = "fa-solid fa-vault",
                    label = Text("placedrill"),
                    canInteract = function()
                        -- C4/bor på hvelvdøra først etter at PC-en er hacket
                        if VaultDoorOpen or not panel3enabled then 
                            return false
                        end
                        return true
                    end,
                },
            },
            job = {"all"},
            distance = 3.0
        }) 
    else
    end

for k, v in pairs(Config.Targets) do
    exports['qb-target']:AddBoxZone("R68Box"..k, vector3(v.coords.x, v.coords.y, v.coords.z), v.size.x, v.size.y, {
        name = "R68Box"..k,
        heading = v.heading,
        debugPoly = false,
        minZ = v.minZ,
        maxZ = v.maxZ,
    }, {
        options = {
            {
                action = function()
                    if Config.inventory == 'ox' then
                        local drill = exports.ox_inventory:Search(2, 'drill')
                            if drill > 0 then
                                Drill(v.bank or 1, k)  
                            else
                                Notifi({ title = Config.title, text = Text('nodrill'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
                            end
                    elseif Config.inventory == 'qs' or Config.inventory == 'other' then
                        QBCore.Functions.TriggerCallback('estrp-r68robbery:getitem', function(drill)
                            if drill then
                                Drill(v.bank or 1, k) 
                            else
                                Notifi({ title = Config.title, text = Text('nodrill'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
                            end
                        end, 'drill')
                    end
                end,
                icon = "fa-solid fa-lock",
                label = Text("drill"),
                canInteract = function()
                    if v.isOpened or v.isBusy or not r68heist or not VaultDoorOpen then
                        return false
                    end
                    return true
                end,
            },
        },
        job = {"all"},
        distance = 1.5,
    })
end

exports['qb-target']:AddBoxZone("R68Vitrine", vector3(964.41, 2656.59, 39.72), 1, 1, {
    name = "R68Vitrine",
    heading = 0,
    debugPoly = false,
    minZ = 39.0,
    maxZ = 40.0
}, {
    options = {
        {
            action = function()
                if Config.inventory == 'ox' then
                    local cutter = exports.ox_inventory:Search(2, 'glass_cutter')
                    if cutter > 0 then
                        GlassCuttingScene()
                    else
                        Notifi({ title = Config.title, text = Text('nocutter'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
                    end
                elseif Config.inventory == 'qs' or Config.inventory == 'other' then
                    QBCore.Functions.TriggerCallback('estrp-r68robbery:getitem', function(cutter)
                        if cutter then
                            GlassCuttingScene()
                        else
                            Notifi({ title = Config.title, text = Text('nocutter'), icon = 'fa-solid fa-toolbox', color = '#ff0000' })
                        end
                    end, 'glass_cutter')
                end
            end,
            icon = "fa-regular fa-gem",
            label = Text("cutglass"),
            canInteract = function()
                if r68Cutted or not r68heist or not VaultDoorOpen or not GlassCutting or not GlassCutting['globalItem'] then
                    return false
                end
                return true
            end,
        },
    },
    job = {"all"},
    distance = 3.0
})
end

----- Minigames -----
function R68PCHack(k)
        if not r68heist then
            Notifi({ title = Config.title, text = Text('cantdo'), icon = 'fa-solid fa-laptop-code', color = '#ff0000' })
            return
        end
        TriggerServerEvent('estrp-r68robbery:server:setPCState', 'isBusy', true, k)
        local success = exports['tgg-minigames']:Numbers({
    numberOfStages = 3,           -- Total stages to complete
    instantFail = true,           -- Fail on wrong number
    gridSize = 4,                 -- Grid size
    timePerStage = 30,            -- Time per stage in seconds
    scrambleCount = 3,            -- Grid scrambles during stage
    penaltySeconds = 3,           -- Time penalty for wrong clicks
})
        if success then
            pchacked = true
            lib.progressBar({
                duration = Config.durationenablepanel,
                label = Text("enablingpanel3"),
                useWhileDead = false,
                canCancel = false,
                disable = {
                    car = true,
                    combat = true,
                    move = true,
                },
                anim = {
                    dict = 'anim@heists@ornate_bank@hack_heels',
                    clip = 'hack_loop'
                },
            })
            TriggerServerEvent("estrp-r68robbery:server:synced", "enablepanel3")
            TriggerServerEvent('estrp-r68robbery:server:setPCState', 'isHacked', true, k)
            TriggerServerEvent('estrp-r68robbery:server:setPCState', 'isBusy', false, k)
            SpawnTrolleys()
            VitrineSetup()
            local vehicleModel = 'stockade'
            local spawnCoords = vector3(1007.9371, 2652.0164, 39.7185)
            local spawnHeading = 0.0

            QBCore.Functions.SpawnVehicle(vehicleModel, function(vehicle)
            -- Global slik at main.lua kan slette den ved reset
            spawnedVehicle = vehicle

            -- Set up the vehicle
            FreezeEntityPosition(vehicle, true)
            SetEntityInvincible(vehicle, true)
            SetVehicleDoorsLocked(vehicle, 10)
            SetEntityAsMissionEntity(vehicle, true, true)
            PlaceObjectOnGroundProperly(vehicle)
            SetVehicleDoorOpen(vehicle, 2, false, true)
            SetVehicleDoorOpen(vehicle, 3, false, true)
            end, spawnCoords, true, false)
            Notifi({ title = Config.title, text = Text('panel3enabled'), icon = "fa-solid fa-toggle-on", color = '#32a852' })
        else
            TriggerServerEvent('estrp-r68robbery:server:setPCState', 'isBusy', false, k)
    end
end

function PanelsMinigame(k)
    -- Configuration table for each key (k) with recalculated time limits
    local difficultyConfig = {
        [1] = {keys = math.random(18, 26), timeLimit = 15},
        [2] = {keys = math.random(15, 20), timeLimit = 15},
        [3] = {keys = math.random(15, 20), timeLimit = 15}
    }

    QBCore.Functions.TriggerCallback('estrp-r68robbery:server:checkPoliceCount', function(status)
        if status then
            if k == 1 then
                QBCore.Functions.TriggerCallback('estrp-r68robbery:server:checkTime', function(time)
                    if time then
                        TriggerServerEvent('estrp-r68robbery:server:setPanelState', 'isBusy', true, k)
                        TriggerEvent("estrp-r68robbery:client:PanelAction", k)
                        Wait(3000)

                        local config = difficultyConfig[k] or difficultyConfig[1]
                        local locks = config.keys
                        local timeLimit = config.timeLimit

                        local success = exports['tgg-minigames']:Keys({
    numberOfStages = 3,           -- Total stages to complete
    instantFail = true,           -- Fail on wrong key
    useLetters = true,            -- Enable letter keys
    useNumbers = true,            -- Enable number keys
    timePerStage = 35,            -- Time per stage in seconds
    numberOfKeys = 12,            -- Keys to press per stage
    penaltySeconds = 3,           -- Time penalty for mistakes
})

                        if success then
                            Policenotify()
                            if not guardsspawned then
                                Notifi({ title = Config.title, text = Text("guards"), icon = 'fa-solid fa-person-military-pointing', color = '#ff0000' })
                                guardsspawned = true
                                TriggerServerEvent("estrp-r68robbery:server:spawnguards")
                                SetRelationshipBetweenGroups(5, `guards`, `PLAYER`)
                                SetRelationshipBetweenGroups(5, `PLAYER`, `guards`)
                            end
                            TriggerServerEvent('estrp-r68robbery:server:setPanelState', 'isOpened', true, k)
                            TriggerServerEvent('estrp-r68robbery:server:setPanelState', 'isBusy', false, k)
                            TriggerEvent("estrp-r68robbery:client:OpenDoor", k, success)
                            TriggerServerEvent("estrp-r68robbery:server:bankrefresh")
                        else
                            TriggerEvent("estrp-r68robbery:client:OpenDoor", k)
                            TriggerServerEvent("estrp-r68robbery:server:failedrobbery")
                            TriggerServerEvent('estrp-r68robbery:server:setPanelState', 'isBusy', false, k)
                        end
                    end
                end)
                elseif k == 2 then
                if not r68heist then
                    Notifi({ title = Config.title, text = Text('cantdo'), icon = 'fa-solid fa-toggle-off', color = '#ff0000' })
                    return
                end
                TriggerServerEvent('estrp-r68robbery:server:setPanelState', 'isBusy', true, k)
                TriggerEvent("estrp-r68robbery:client:PanelAction", k)
                Wait(3000)

                local config = difficultyConfig[k] or difficultyConfig[1]
                local locks = config.keys
                local timeLimit = config.timeLimit

                local success = exports['tgg-minigames']:CrackIt({
    numberOfStages = 3,           -- Total stages to complete
    pinSize = 4,                  -- PIN length
    timePerStage = 45,            -- Time per stage in seconds
})

                if success then
                    TriggerServerEvent('estrp-r68robbery:server:setPanelState', 'isOpened', true, k)
                    TriggerServerEvent('estrp-r68robbery:server:setPanelState', 'isBusy', false, k)
                    TriggerEvent("estrp-r68robbery:client:OpenDoor", k, success)
                else
                    TriggerEvent("estrp-r68robbery:client:OpenDoor", k)
                    TriggerServerEvent('estrp-r68robbery:server:setPanelState', 'isBusy', false, k)
                end
            elseif k == 3 then
                if not panel3enabled then
                    Notifi({ title = Config.title, text = Text('panel3notenabled'), icon = 'fa-solid fa-toggle-off', color = '#ff0000' })
                    return
                end

                TriggerServerEvent('estrp-r68robbery:server:setPanelState', 'isBusy', true, k)
                TriggerEvent("estrp-r68robbery:client:PanelAction", k)
                Wait(3000)

                local config = difficultyConfig[k] or difficultyConfig[1]
                local locks = config.keys
                local timeLimit = config.timeLimit

                local success = exports['tgg-minigames']:CrackIt({
    numberOfStages = 3,           -- Total stages to complete
    pinSize = 4,                  -- PIN length
    timePerStage = 45,            -- Time per stage in seconds
})

                if success then
                    TriggerServerEvent('estrp-r68robbery:server:setPanelState', 'isOpened', true, k)
                    TriggerServerEvent('estrp-r68robbery:server:setPanelState', 'isBusy', false, k)
                    TriggerEvent("estrp-r68robbery:client:OpenDoor", k, success)
                    TriggerServerEvent('estrp-r68robbery:server:removeusb')
                else
                    TriggerEvent("estrp-r68robbery:client:OpenDoor", k)
                    TriggerServerEvent('estrp-r68robbery:server:setPanelState', 'isBusy', false, k)
                end
            end
        end
    end)
end

----- MINIGAMES -----
function R68Thermitedoorminigame(k)
    if not r68heist or not panel3enabled then
        Notifi({ title = Config.title, text = Text('cantdo'), icon = 'fa-solid fa-bomb', color = '#ff0000' })
        return
    end
    QBCore.Functions.TriggerCallback('estrp-r68robbery:server:checkPoliceCount', function(status)
        if status then
            TriggerServerEvent('estrp-r68robbery:server:setThermiteState', 'isBusy', true, k)
            -- Ingen minigame for å plassere termitt
            local success = true
            if success then
                TriggerServerEvent('estrp-r68robbery:server:setThermiteState', 'isPlaced', true, k)
                TriggerServerEvent('estrp-r68robbery:server:setThermiteState', 'isBusy', false, k)
                TriggerEvent("estrp-r68robbery:client:placethermite")
            else
                TriggerServerEvent('estrp-r68robbery:server:setThermiteState', 'isBusy', false, k)
            end
        end
    end)
end

function R68BankC4Minigame()
    if not r68heist or not panel3enabled or VaultDoorOpen then
        Notifi({ title = Config.title, text = Text('cantdo'), icon = 'fa-solid fa-explosion', color = '#ff0000' })
        return
    end
    if bombset then return end
    -- Ingen minigame og ingen tidsvalg: C4 eksploderer alltid etter 20 sek
    bombset = true
    bombplant(20000)
    bombset = false
end


---- Animation
function playAnim(animDict, animName, duration, flag)
    RequestAnimDict(animDict)
    while not HasAnimDictLoaded(animDict) do
        Citizen.Wait(0)
    end
    TaskPlayAnim(PlayerPedId(), animDict, animName, -8.0, -8, duration, flag, 0, 0, 0, 0)
end




---- Police Alert

function Policenotify()
    local coords = GetEntityCoords(PlayerPedId())

    -- FleecaBankRobbery tar bare camId og sier "Fleeca", så bruk CustomAlert
    exports['ps-dispatch']:CustomAlert({
        coords = coords,
        message = 'Bankran - Route 68',
        dispatchCode = 'bankrobbery',
        code = '10-90',
        icon = 'fas fa-vault',
        priority = 1,
        information = 'Alarm gått i Route 68-banken.',
        alertTime = 10,
        sprite = 500,
        color = 1,
        scale = 1.2,
        length = 3,
        flash = true,
    })
end
