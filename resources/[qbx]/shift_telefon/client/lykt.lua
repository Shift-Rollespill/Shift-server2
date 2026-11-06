-- shift_telefon - Lommelykta på låseskjermen. Lyset følger telefonen og synes for alle i nærheten
-- (statebag). Løkka kjører bare mens noen innenfor rekkevidde har lykta på.
local RANGE = 60.0
local lit = {}          -- [serverId] = true
local running = false

local function draw()
    if running then return end
    running = true
    CreateThread(function()
        while next(lit) do
            local me = GetEntityCoords(PlayerPedId())
            local drew = false
            for id in pairs(lit) do
                local player = GetPlayerFromServerId(id)
                local ped = player ~= -1 and GetPlayerPed(player) or 0
                if ped ~= 0 and DoesEntityExist(ped) then
                    local hand = GetPedBoneCoords(ped, 57005, 0.1, 0.0, 0.0)
                    if #(hand - me) < RANGE then
                        local dir = GetEntityForwardVector(ped)
                        DrawSpotLight(hand.x, hand.y, hand.z, dir.x, dir.y, dir.z - 0.25, 255, 255, 245, 22.0, 7.0, 2.0, 24.0, 16.0)
                        drew = true
                    end
                elseif not Player(id).state.telefonLykt then
                    lit[id] = nil   -- logget av
                end
            end
            Wait(drew and 0 or 500)
        end
        running = false
    end)
end

AddStateBagChangeHandler('telefonLykt', nil, function(bag, _, on)
    local id = tonumber(bag:match('^player:(%d+)$'))
    if not id then return end
    lit[id] = on and true or nil
    if on then draw() end
end)

function Telefon.TorchOff()
    if LocalPlayer.state.telefonLykt then LocalPlayer.state:set('telefonLykt', false, true) end
end

RegisterNUICallback('torch', function(data, cb)
    LocalPlayer.state:set('telefonLykt', type(data) == 'table' and data.on == true, true)
    cb(true)
end)

-- Etter en omstart av ressursen er lykta av.
Telefon.TorchOff()
