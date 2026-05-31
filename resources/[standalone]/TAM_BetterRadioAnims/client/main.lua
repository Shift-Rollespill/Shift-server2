--[[------------------------------------------------------
----       For Support - discord.gg/threeamigos       ----
---- Do not edit if you do not know what you"re doing ----
--]]------------------------------------------------------

local function loadConfig()
    local resource = GetCurrentResourceName()
    local file = LoadResourceFile(resource, "data/config.lua")
    if not file then return end

    local chunk, err = load(file, ("@@%s/data/config.lua"):format(resource), "t")
    if not chunk then
        print(("[TAM_BetterRadioAnims] Failed to load config: %s"):format(err))
        return
    end

    local ok, result = pcall(chunk)
    if not ok then
        print(("[TAM_BetterRadioAnims] Failed to execute config: %s"):format(result))
        return
    end

    return result
end

local config <const> = loadConfig()

if not config then return end

local function debugPrint(message)
    if config.debug then
        print(("[TAM_BetterRadioAnims] %s"):format(message))
    end
end

local function notify(title, description)
    if GetResourceState("qbx_core") == "started" then
        exports.qbx_core:Notify(description, "inform", 5000, title)
        return
    end

    BeginTextCommandThefeedPost("STRING")
    AddTextComponentSubstringPlayerName(("%s: %s"):format(title, description))
    EndTextCommandThefeedPostTicker(false, false)
end

local function tableContains(list, value)
    for i = 1, #list do
        if list[i] == value then
            return true
        end
    end

    return false
end

local function hasResource(resource)
    local state = GetResourceState(resource)
    return state == "starting" or state == "started"
end

local function getEmoteProvider()
    local hasScully = hasResource("scully_emotemenu")
    local hasRpEmotes = hasResource("rpemotes-reborn")

    if hasScully then
        return "scully", hasScully, hasRpEmotes
    end

    if hasRpEmotes then
        return exports["rpemotes-reborn"], hasScully, hasRpEmotes
    end
end

local strings = {
    keybind = "Radio Animation Key",
    togglepropsLabel = "toggleprops",
    togglepropsSuggestion = "Toggle whether to use props or clothing in radio animations.",
    togglepropsBoolLabel = "bool",
    togglepropsBoolHelp = "true/false",
    notificationTitle = "Better Radio Animations",
    propsToggled = "Props toggled: %s",
    clothingCopied = "Current clothing copied to clipboard."
}

local registeredCustomEmotes = {}
local currentJob = nil

local function registerCustomRadioEmotes()
    local _, hasScully = getEmoteProvider()
    if not hasScully or not config.customEmotes then return end

    for name, emote in pairs(config.customEmotes) do
        if not registeredCustomEmotes[name] then
            registeredCustomEmotes[name] = {
                Name = name,
                Label = name,
                Dictionary = emote.Dictionary,
                Animation = emote.Animation,
                Options = emote.Options,
            }
        end
    end
end

local function refreshCurrentJob(job)
    if job then
        currentJob = job
        return
    end

    if type(QBX) == "table" and type(QBX.PlayerData) == "table" then
        currentJob = QBX.PlayerData.job
    end
end

local function getPlayerJob()
    if currentJob then
        return currentJob
    end

    refreshCurrentJob()
    return currentJob
end

local function getJobBasedAnimation()
    local settings = config.jobBasedAnimations
    if not settings or not settings.enabled then return end

    local job = getPlayerJob()
    if not job or not job.name then
        return settings.defaultAnimation
    end

    if settings.serviceJobs[job.name] and job.onduty then
        return settings.serviceAnimation
    end

    return settings.defaultAnimation
end

---Get Radio Animations function
---@param ped any
---@return string
local function getRadioAnimation(ped)
    local jobAnimation = getJobBasedAnimation()
    if jobAnimation then
        return jobAnimation
    end

    local props = GetResourceKvpString("TAM_BRA:props") or 'false'
    local vehicle = GetVehiclePedIsIn(ped, false)
    if vehicle ~= 0 then return 'default' end

    local model = GetEntityModel(ped)

    if props == 'true' then goto props end

    if not config.clothing[model] then return 'default' end

    for component, drawables in pairs(config.clothing[model]) do
        local drawable = GetPedDrawableVariation(ped, component)
        local texture = GetPedTextureVariation(ped, component)

        return drawables[drawable] and drawables[drawable][texture] or false
    end

    ::props::

    if not config.props[model] then return 'default' end

    for component, drawables in pairs(config.props[model]) do
        local drawable = GetPedPropIndex(ped, component)
        local texture = GetPedPropTextureIndex(ped, component)

        return drawables[drawable] and drawables[drawable][texture] or false
    end

    return 'default'
end

---Handle Emote function
---@param emote? string
---@param play? boolean
local function handleEmote(emote, play)
    local export = getEmoteProvider()
    local hasScully = export == "scully"
    local hasRpEmotes = export ~= nil and not hasScully
    if not export then return end

    if hasScully and play then
        local customEmote = registeredCustomEmotes[emote]
        if customEmote then
            TriggerEvent("scully_emotemenu:playEmote", customEmote)
            return
        end

        TriggerEvent("scully_emotemenu:playEmoteByCommand", emote)
        return
    elseif hasScully then
        TriggerEvent("scully_emotemenu:cancelEmote")
        return
    elseif hasRpEmotes and play then
        export:EmoteCommandStart(emote)
        return
    elseif hasRpEmotes then
        export:EmoteCancel()
        return
    end
end

---Handle Radio function
---@param bool boolean
local function handleRadio(bool)
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    local class = GetVehicleClass(vehicle)
    local isVehicleBlacklisted = vehicle ~= 0 and tableContains(config.blacklistedClasses, class)
    local isPedBlacklisted = tableContains(config.blacklistedPeds, GetEntityModel(ped))
    if isVehicleBlacklisted then return end
    if isPedBlacklisted then return end

    if not bool then return handleEmote() end

    local animType = getRadioAnimation(ped)

    if not animType then return end

    local isAiming = IsPlayerFreeAiming(PlayerId())
    local aimingVariant =  ("%s_aiming"):format(animType)
    if isAiming and config.animations[aimingVariant] then
        animType = aimingVariant
    end

    local anim = config.animations[animType] or animType

    handleEmote(anim, true)
end

if config.useEvent then
    if hasResource("sonoranradio") then
        AddEventHandler('SonoranRadio::API:Talking', handleRadio)
    end

    AddEventHandler('pma-voice:radioActive', handleRadio)
end

registerCustomRadioEmotes()
refreshCurrentJob()

CreateThread(function()
    while true do
        Wait(5000)
        registerCustomRadioEmotes()
    end
end)

RegisterNetEvent("QBCore:Client:OnJobUpdate", function(job)
    refreshCurrentJob(job)
end)

RegisterNetEvent("QBCore:Player:SetPlayerData", function(playerData)
    currentJob = playerData and playerData.job or nil
end)

RegisterNetEvent("QBCore:Client:SetDuty", function(onDuty)
    if currentJob then
        currentJob.onduty = onDuty
    end
end)

RegisterNetEvent("QBCore:Client:OnPlayerUnload", function()
    currentJob = nil
end)

if config.useKeybind then
    RegisterCommand("+tam_radioAnimKey", function()
        handleRadio(true)
    end, false)

    RegisterCommand("-tam_radioAnimKey", function()
        handleRadio(false)
    end, false)

    RegisterKeyMapping("+tam_radioAnimKey", strings.keybind, "keyboard", config.keybindKey)
end

TriggerEvent('chat:addSuggestion', ('/%s'):format(strings.togglepropsLabel), strings.togglepropsSuggestion, {
    {name = strings.togglepropsBoolLabel, help = strings.togglepropsBoolHelp}
})

RegisterCommand(strings.togglepropsLabel, function(source, args)
    local options = {
        ['true'] = true, 
        ['false'] = true
    }
    local option = string.lower(args[1])

    if not options[option] then return end

    SetResourceKvp("TAM_BRA:props", option)

    notify(strings.notificationTitle, strings.propsToggled:format(option == 'true' and 'ON' or 'OFF'))
end, false)

if config.debug then
    RegisterCommand('getclothing', function()
        local v = [[{
            undershirt = { drawable = ]] .. GetPedDrawableVariation(PlayerPedId(), 8) .. [[, texture = ]] .. GetPedTextureVariation(PlayerPedId(), 8) .. [[ },
            mask = { drawable = ]] .. GetPedDrawableVariation(PlayerPedId(), 1) .. [[, texture = ]] .. GetPedTextureVariation(PlayerPedId(), 1) .. [[ },
            torso = { drawable = ]] .. GetPedDrawableVariation(PlayerPedId(), 3) .. [[, texture = ]] .. GetPedTextureVariation(PlayerPedId(), 3) .. [[ },
            torso2 = { drawable = ]] .. GetPedDrawableVariation(PlayerPedId(), 11).. [[, texture = ]] .. GetPedTextureVariation(PlayerPedId(), 11) .. [[ },
            badge = { drawable = ]] .. GetPedDrawableVariation(PlayerPedId(), 10) .. [[, texture = ]] .. GetPedTextureVariation(PlayerPedId(), 10) .. [[ },
            bag = { drawable = ]] .. GetPedDrawableVariation(PlayerPedId(), 5) .. [[, texture = ]] .. GetPedTextureVariation(PlayerPedId(), 5) .. [[ },
            shoes = { drawable = ]] .. GetPedDrawableVariation(PlayerPedId(), 6) .. [[, texture = ]] .. GetPedTextureVariation(PlayerPedId(), 6) .. [[ },
            accessory = { drawable = ]] .. GetPedDrawableVariation(PlayerPedId(), 7) .. [[, texture = ]] .. GetPedTextureVariation(PlayerPedId(), 7) .. [[ },
            kevlar = { drawable = ]] .. GetPedDrawableVariation(PlayerPedId(), 9) .. [[, texture = ]] .. GetPedTextureVariation(PlayerPedId(), 9) .. [[ },
            leg = { drawable = ]] .. GetPedDrawableVariation(PlayerPedId(), 4) .. [[, texture = ]] .. GetPedTextureVariation(PlayerPedId(), 4) .. [[ },
            watch = { drawable = ]] .. GetPedPropIndex(PlayerPedId(), 6) .. [[, texture = ]] .. GetPedPropTextureIndex(PlayerPedId(), 6) .. [[ },
            hat = { drawable = ]] .. GetPedPropIndex(PlayerPedId(), 0) .. [[, texture = ]] .. GetPedPropTextureIndex(PlayerPedId(), 0) .. [[ },
            glasses = { drawable = ]] .. GetPedPropIndex(PlayerPedId(), 1) .. [[, texture = ]] .. GetPedPropTextureIndex(PlayerPedId(), 1) .. [[ },
            ears = { drawable = ]] .. GetPedPropIndex(PlayerPedId(), 2) .. [[, texture = ]] .. GetPedPropTextureIndex(PlayerPedId(), 2) .. [[ },
            bracelets = { drawable = ]] .. GetPedPropIndex(PlayerPedId(), 7) .. [[, texture = ]] .. GetPedPropTextureIndex(PlayerPedId(), 7) .. [[ },
        }]]

        print(v)

        notify(strings.notificationTitle, strings.clothingCopied)
    end, false)
end
