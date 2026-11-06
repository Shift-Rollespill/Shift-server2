-- shift_telefon - klient, fase 1: apne/lukke, fokus, rekvisitt, vann og varsler.
-- Ingen lokker nar telefonen er lukket. Mens den er apen gar det en enkel lokke som blokkerer
-- skyting/kamera og sjekker vann, dod og at telefonen fortsatt er i inventaret en gang i sekundet.

local isOpen = false
local openSlot = nil   -- slot til telefonen som er oppe
local wetUntil = 0
local typing = false
local cursor = true    -- Alt slar pekeren av og pa (som i lb-phone); uten peker styrer musa kameraet

Telefon = { coverage = true, queue = {} }

local function notifyPlayer(text, kind)
    lib.notify({ title = 'Telefon', description = text, type = kind or 'error' })
end

-- Antall telefoner: hentes en gang, sa holder ox_inventory oss oppdatert (itemCount) - ingen sok hvert sekund.
local phoneCount = nil
local function hasPhone()
    if phoneCount == nil then phoneCount = exports.ox_inventory:Search('count', Config.Item) or 0 end
    return phoneCount > 0
end

-- Endres antallet (kjopt, fatt, stjalet, lagt i et lager), sier vi fra til serveren, sa anrop og
-- meldinger til telefonen kommer fram uten at den ma apnes forst.
local helloPending = false
AddEventHandler('ox_inventory:itemCount', function(name, count)
    if name ~= Config.Item then return end
    phoneCount = tonumber(count) or 0
    if helloPending or not LocalPlayer.state.isLoggedIn then return end
    helloPending = true
    SetTimeout(2500, function()
        helloPending = false
        TriggerServerEvent('shift_telefon:hello')
    end)
end)

local function blocked()
    local ped = cache.ped
    if IsPedDeadOrDying(ped, true) or LocalPlayer.state.isDead or LocalPlayer.state.dead then
        return 'Du kan ikke bruke telefonen na.'
    end
    if LocalPlayer.state.isCuffed then return 'Du har handjern pa.' end
    if GetGameTimer() < wetUntil then return 'Telefonen er vat. Vent litt.' end
    return nil
end

-- Animasjon og telefonen i handa ligger i client/anim.lua (Telefon.RefreshAnim).

---------------------------------------------------------------------------------------------------
-- Apne og lukke
---------------------------------------------------------------------------------------------------

-- Etter en omstart av ressursen er telefonen lukket (shift_hud viser kartet igjen).
LocalPlayer.state:set('telefonOpen', false, false)

local function setTyping(on)
    if typing == on then return end
    typing = on
    SetNuiFocusKeepInput(not on)
    -- Et felt trenger pekeren.
    if on and not cursor then cursor = true SetNuiFocus(true, true) end
    LocalPlayer.state:set('invBusy', on, false)
    -- Skrive-animasjonen: med en gang du begynner, litt forsinket tilbake (så et nytt felt ikke gir hopp).
    if on then
        Telefon.RefreshAnim()
    else
        SetTimeout(350, function() if not typing then Telefon.RefreshAnim() end end)
    end
end

local function close()
    if not isOpen then return end
    if Telefon.CameraStop then Telefon.CameraStop(true) end
    if Telefon.TorchOff then Telefon.TorchOff() end
    isOpen = false
    LocalPlayer.state:set('telefonOpen', false, false)   -- shift_hud: kartet kommer fram igjen
    cursor = true
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    if typing then setTyping(false) end
    SendNUIMessage({ action = 'setVisible', data = false })
    Telefon.RefreshAnim()   -- legges bort, eller over i samtale-animasjonen hvis du er i en samtale
    TriggerServerEvent('shift_telefon:locked')
end

-- Skyting, sikting, vapenhjul og pause er av mens telefonen er oppe.
local BLOCKED_OPEN = { 24, 25, 37, 140, 141, 142, 199, 200, 257, 263 }

local function watchWhileOpen()
    CreateThread(function()
        local nextCheck = 0
        local disable, timer, cameraActive = DisableControlAction, GetGameTimer, Telefon.CameraActive
        local n = #BLOCKED_OPEN
        while isOpen do
            -- Telefonen far musa: blokker kamera, skyting, pause og vapenhjul mens den er oppe.
            -- Uten peker ser du deg rundt som vanlig (kameraet leser musa selv nar det er apent).
            if cursor or cameraActive() then
                disable(0, 1, true)
                disable(0, 2, true)
            end
            for i = 1, n do disable(0, BLOCKED_OPEN[i], true) end

            local now = timer()
            if now >= nextCheck then
                nextCheck = now + 1000
                if Telefon.CheckWet() then
                    notifyPlayer('Telefonen ble vat og slo seg av.')
                elseif blocked() or not hasPhone() then
                    close()
                    -- Ingen telefon (eller dod/i handjern): samtalen er over.
                    if Telefon.EndCurrentCall then Telefon.EndCurrentCall() end
                end
            end
            Wait(0)
        end
    end)
end

--- Under vann blir telefonen vat og slar seg av, ogsa nar den ligger i lomma. true hvis den ble vat na.
function Telefon.CheckWet()
    local ped = cache.ped
    if not (IsPedSwimmingUnderWater(ped) or (IsEntityInWater(ped) and GetEntitySubmergedLevel(ped) > 0.7)) then return false end
    local now = GetGameTimer()
    local wasDry = now >= wetUntil
    wetUntil = now + Config.WaterOffSeconds * 1000
    if wasDry then
        Telefon.SyncReachable()
        SetTimeout(Config.WaterOffSeconds * 1000 + 100, Telefon.SyncReachable)
    end
    close()
    if Telefon.EndCurrentCall then Telefon.EndCurrentCall() end
    if Telefon.RingStop then Telefon.RingStop() end
    return wasDry
end

Telefon.IsWet = function() return GetGameTimer() < wetUntil end

-- Lukket telefon: en rolig sjekk annethvert sekund, bare mens du har en telefon pa deg eller er i en
-- samtale. Vann slar den av, og samtalen slutter hvis telefonen er borte eller du dor.
CreateThread(function()
    while true do
        local inCall = Telefon.InCall and Telefon.InCall()
        if not isOpen and (inCall or (phoneCount or 0) > 0) and LocalPlayer.state.isLoggedIn then
            if Telefon.CheckWet() then
                notifyPlayer('Telefonen ble vat og slo seg av.')
            elseif inCall and (blocked() or not hasPhone()) then
                Telefon.EndCurrentCall()
            end
        end
        Wait(2000)
    end
end)

--- slot: telefonen du trykket Bruk pa i inventaret. Uten slot (tasten) apnes den du brukte sist.
local function open(slot)
    if isOpen then
        close()
        -- Bruk pa en annen telefon mens en er oppe: bytt til den.
        if not slot or slot == openSlot then return end
        Wait(250)
    end
    if not hasPhone() then return end
    local reason = blocked()
    if reason then return notifyPlayer(reason) end

    local data = lib.callback.await('shift_telefon:open', false, slot)
    if not data or data.error then return end
    openSlot = data.slot

    if Telefon.SoundSettings then Telefon.SoundSettings(data.settings) end
    SendNUIMessage({ action = 'init', data = data })
    SendNUIMessage({ action = 'coverage', data = Telefon.coverage })
    SendNUIMessage({ action = 'setVisible', data = true })
    cursor = true
    SetNuiFocus(true, true)
    SetNuiFocusKeepInput(true)
    isOpen = true
    LocalPlayer.state:set('telefonOpen', true, false)    -- shift_hud: kartet trekker seg inn
    Telefon.RefreshAnim()
    watchWhileOpen()
end

lib.addKeybind({
    name = 'shift_telefon',
    description = 'Apne telefonen',
    defaultKey = Config.OpenKey,
    onPressed = function()
        if IsPauseMenuActive() then return end
        -- Apen telefon: samme tast lukker, men ikke mens du skriver i et felt.
        if isOpen then
            if not typing then close() end
            return
        end
        if IsNuiFocused() then return end
        open()
    end,
})

Telefon.Open = open
Telefon.Close = close
Telefon.Blocked = blocked
Telefon.IsOpen = function() return isOpen end
Telefon.IsTyping = function() return typing end
Telefon.CameraActive = function() return false end   -- erstattes i client/content.lua
Telefon.HasCursor = function() return cursor end

function Telefon.SetCursor(on)
    if not isOpen or typing then return end
    cursor = on
    SetNuiFocus(true, on)
end

-- Alt: pekeren av og pa mens telefonen er oppe, som i lb-phone.
RegisterCommand('+telefon_fokus', function()
    if isOpen and not typing then Telefon.SetCursor(not cursor) end
end, false)
RegisterCommand('-telefon_fokus', function() end, false)
RegisterKeyMapping('+telefon_fokus', 'Telefon: peker av/pa', 'keyboard', Config.Camera.Keys.Focus)

-- Serveren ma vite om telefonen kan na deg (dekning og ikke vat), for anrop og meldinger.
function Telefon.SyncReachable()
    LocalPlayer.state:set('telefonNaa', Telefon.coverage and GetGameTimer() >= wetUntil, true)
end

-- ox_inventory sender gjenstanden og hvilken slot den ligger i.
exports('UsePhoneItem', function(_, item)
    local slot = type(item) == 'table' and tonumber(item.slot) or nil
    CreateThread(function() open(slot) end)
end)
exports('IsOpen', function() return isOpen end)
exports('Close', close)

---------------------------------------------------------------------------------------------------
-- NUI
---------------------------------------------------------------------------------------------------

RegisterNUICallback('close', function(_, cb)
    close()
    cb(1)
end)

RegisterNUICallback('inputFocus', function(data, cb)
    if isOpen then setTyping(data and data.focused == true) end
    cb(1)
end)

RegisterNUICallback('verifyPin', function(data, cb)
    cb(lib.callback.await('shift_telefon:verifyPin', false, data and data.pin))
end)

RegisterNUICallback('setPin', function(data, cb)
    cb(lib.callback.await('shift_telefon:setPin', false, data and data.pin or false) == true)
end)

RegisterNUICallback('finishSetup', function(_, cb)
    cb(lib.callback.await('shift_telefon:finishSetup', false) == true)
end)

RegisterNUICallback('saveSettings', function(data, cb)
    if Telefon.SoundSettings then Telefon.SoundSettings(data) end
    cb(lib.callback.await('shift_telefon:saveSettings', false, data) == true)
end)

RegisterNUICallback('lock', function(_, cb)
    TriggerServerEvent('shift_telefon:locked')
    cb(1)
end)

RegisterNUICallback('dismissNotification', function(data, cb)
    if data and type(data.id) == 'number' then TriggerServerEvent('shift_telefon:dismissNotification', data.id) end
    cb(1)
end)

RegisterNUICallback('clearNotifications', function(_, cb)
    TriggerServerEvent('shift_telefon:clearNotifications')
    cb(1)
end)

---------------------------------------------------------------------------------------------------
-- Varsler
---------------------------------------------------------------------------------------------------

local function deliver(n)
    if GetGameTimer() < wetUntil or not hasPhone() then return end
    if not Telefon.coverage then
        Telefon.queue[#Telefon.queue + 1] = n
        return
    end
    SendNUIMessage({ action = n.kind == 'bank' and 'bank' or 'notify', data = n })
end

RegisterNetEvent('shift_telefon:notify', function(n)
    if type(n) == 'table' then deliver(n) end
end)

function Telefon.FlushQueue()
    local queued = Telefon.queue
    Telefon.queue = {}
    for _, n in ipairs(queued) do deliver(n) end
end

-- lb-phone-kompatibel: SendNotification(data) fra andre klientskript gar til egen telefon.
exports('SendNotification', function(data)
    if type(data) == 'table' then TriggerServerEvent('shift_telefon:selfNotify', data) end
end)

---------------------------------------------------------------------------------------------------
-- Innlogging: fortell serveren hvilke nummer vi har pa oss
---------------------------------------------------------------------------------------------------

local function hello()
    phoneCount = nil   -- ny karakter: tell pa nytt
    if LocalPlayer.state.isLoggedIn then
        Telefon.SyncReachable()
        TriggerServerEvent('shift_telefon:hello')
    end
end

AddStateBagChangeHandler('isLoggedIn', ('player:%s'):format(cache.serverId), function(_, _, value)
    if value then SetTimeout(2000, hello) else close() end
end)

CreateThread(function()
    Wait(2000)
    hello()
end)

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    if isOpen then
        SetNuiFocus(false, false)
        SetNuiFocusKeepInput(false)
    end
end)
