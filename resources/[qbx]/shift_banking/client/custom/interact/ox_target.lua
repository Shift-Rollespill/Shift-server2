if Config.InteractOption ~= 'ox_target' then return end

debugPrint('Using ox_target')

--[[
    "Åpne minibank" ligger ikke lenger på hele minibank-modellen, men i en
    egen liten sone midt på skjermen til hver minibank (Config.AtmTarget).
    Da får den sin egen ring og E, og kommer ikke i samme ox_target-punkt
    som "DRILL OPP" fra shift_minibankran (som ellers ble G).
--]]

local atmModels = {}
local zones = {} -- [key] = { coords, id }

local function atmKey(c)
    return ('%d_%d_%d'):format(math.floor(c.x * 10 + 0.5), math.floor(c.y * 10 + 0.5), math.floor(c.z * 10 + 0.5))
end

--- Hvilken side av propen spilleren står på (= fronten).
local function atmSide(atm)
    local toPed = GetEntityCoords(cache.ped) - GetEntityCoords(atm)
    local fwd = GetEntityForwardVector(atm)
    return (toPed.x * fwd.x + toPed.y * fwd.y) >= 0 and 1 or -1
end

--- Midt på skjermen, regnet ut fra modellens mål.
local function screenPoint(atm)
    local cfg = Config.AtmTarget
    local side = atmSide(atm)
    local mn, mx = GetModelDimensions(GetEntityModel(atm))
    local faceY = side > 0 and mx.y or mn.y
    local lx = (mn.x + mx.x) / 2 - (cfg.right or 0.0) * side
    local lz = mn.z + (mx.z - mn.z) * cfg.height
    return GetOffsetFromEntityInWorldCoords(atm, lx, faceY + cfg.forward * side, lz)
end

local function findAtm(coords)
    for i = 1, #atmModels do
        local obj = GetClosestObjectOfType(coords.x, coords.y, coords.z, 1.5, atmModels[i], false, false, false)
        if obj ~= 0 then return obj end
    end
end

--- Er treffpunktet nærmere DRILL OPP-sonen? Da viser vi ikke "Åpne minibank".
local function isDrillSpot(coords)
    if not coords or GetResourceState('shift_minibankran') ~= 'started' then return false end
    local ok, res = pcall(function() return exports.shift_minibankran:isDrillSpot(coords) end)
    return ok and res == true
end

local function openOption(atmCoords)
    return {
        name = 'shift_banking_openui',
        icon = 'fas fa-money-check',
        label = locale('open_atm'),
        atm = true,
        distance = 2.5,
        canInteract = function(_, _, coords)
            return not isDrillSpot(coords)
        end,
        onSelect = function(data)
            data.atm = true
            if not data.entity or data.entity == 0 or not DoesEntityExist(data.entity) then
                data.entity = findAtm(atmCoords)
            end
            OpenBank(data)
        end
    }
end

local running = false

function CreateModelInteract(models)
    atmModels = {}
    for i = 1, #models do
        local m = models[i]
        atmModels[#atmModels + 1] = type(m) == 'string' and joaat(m) or m
    end

    if running then return end
    running = true

    CreateThread(function()
        while running do
            local ped = GetEntityCoords(cache.ped)
            local seen = {}

            for i = 1, #atmModels do
                local atm = GetClosestObjectOfType(ped.x, ped.y, ped.z, 12.0, atmModels[i], false, false, false)
                if atm ~= 0 then
                    local coords = GetEntityCoords(atm)
                    local key = atmKey(coords)
                    seen[key] = true
                    if not zones[key] then
                        zones[key] = {
                            coords = coords,
                            id = exports.ox_target:addSphereZone({
                                coords = screenPoint(atm),
                                radius = Config.AtmTarget.radius,
                                debug = Config.DebugPrint,
                                options = { openOption(coords) },
                            }),
                        }
                    end
                end
            end

            for key, z in pairs(zones) do
                if not seen[key] and #(ped - z.coords) > 20.0 then
                    exports.ox_target:removeZone(z.id)
                    zones[key] = nil
                end
            end

            Wait(1000)
        end
    end)
end

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    running = false
    for _, z in pairs(zones) do
        pcall(function() exports.ox_target:removeZone(z.id) end)
    end
end)

function CreatePedInteract(entity, bankName)
    return exports.ox_target:addLocalEntity(entity, {
        name = 'shift_banking_bankopen',
        label = locale('open_bank'),
        icon = 'fas fa-money-check',
        atm = false,
        onSelect = function(data)
            data.bankName = bankName

            OpenBank(data)
        end,
        distance = 2.5,
    })
end
