
local ped
local showPressE = false

local function CheckPayment()
    local paymentResponse = lib.callback.await('Kibra:SmartPad:BuyTablet', false)
    if not paymentResponse then
        TriggerEvent('SmartPad:Ox:Notification', Shared.LangData.error, Shared.LangData.youdonthaveenoughmoney, Shared.LangData.error)
    end
end

CreateThread(function()
    RequestModel(Shared.SalesmanData.PedHash)
    while not HasModelLoaded(Shared.SalesmanData.PedHash) do Wait(10) end
    local ped = CreatePed(4, Shared.SalesmanData.PedHash, Shared.SalesmanData.PedCoords.x, Shared.SalesmanData.PedCoords.y, Shared.SalesmanData.PedCoords.z-1, Shared.SalesmanData.PedCoords.w, false, true)
    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    local blip = AddBlipForCoord(Shared.SalesmanData.PedCoords.x, Shared.SalesmanData.PedCoords.y, Shared.SalesmanData.PedCoords.z)
    SetBlipSprite(blip, 408)
    SetBlipDisplay(blip, 4)
    SetBlipScale(blip, 0.9)
    SetBlipColour(blip, 2)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(Shared.SalesmanData.Name)
    EndTextCommandSetBlipName(blip)

    if GetResourceState('ox_target') == 'started' then
        exports.ox_target:addLocalEntity(ped, {
            {
                label = Shared.LangData.buyatablet..' - $'..Shared.SalesmanData.TabletPrice,
                icon = 'fa-solid fa-comments',
                onSelect = function()
                    CheckPayment()
                end
            }
        })
    elseif GetResourceState('qb-target') == 'started' then
        exports['qb-target']:AddTargetEntity(ped, {
            options = {
                {
                    label = Shared.LangData.buyatablet..' - $'..Shared.SalesmanData.TabletPrice,
                    icon = 'fas fa-comments',
                    action = function()
                        CheckPayment()
                    end
                }
            },
            distance = 2.0
        })
    else
        CreateThread(function()
            while true do
                Wait(0)
                local playerPed = PlayerPedId()
                local playerCoords = GetEntityCoords(playerPed)
                local dist = #(playerCoords - vector3(Shared.SalesmanData.PedCoords.x, Shared.SalesmanData.PedCoords.y, Shared.SalesmanData.PedCoords.z))
                if dist < 2.0 then
                    showPressE = true
                    DrawText3D(Shared.SalesmanData.PedCoords.x, Shared.SalesmanData.PedCoords.y, Shared.SalesmanData.PedCoords.z+1.0, '[E] '..Shared.LangData.buyatablet..' - $'..Shared.SalesmanData.TabletPrice)
                    if IsControlJustPressed(0, 38) then
                        CheckPayment()
                        Wait(1000)
                    end
                else
                    showPressE = false
                    Wait(500)
                end
            end
        end)
    end
end)

function DrawText3D(x, y, z, text)
    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry("STRING")
    SetTextCentre(true)
    AddTextComponentString(text)
    SetDrawOrigin(x, y, z, 0)
    DrawText(0.0, 0.0)
    ClearDrawOrigin()
end