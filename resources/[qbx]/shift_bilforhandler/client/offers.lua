-- Det kunden ser: tilbud om kjøp, prøvekjøring og innbytte (ox_lib-dialoger),
-- og nedtellingen under prøvekjøringen.

local function kr(n) return Utils.Kr(n) end

RegisterNetEvent('shift_bilforhandler:offer', function(offer)
    if type(offer) ~= 'table' then return end
    local accept, payment = false, 'bank'
    local header, content

    if offer.kind == 'sale' then
        local rows = lib.inputDialog(('Kjøpe %s?'):format(offer.name), {
            { type = 'input', label = 'Selger', default = ('%s · %s'):format(offer.seller, offer.dealer), disabled = true },
            { type = 'input', label = 'Pris', default = kr(offer.price) .. (offer.used and ' (brukt)' or ''), disabled = true },
            { type = 'select', label = 'Betaling', required = true, default = 'bank', options = {
                { value = 'bank', label = 'Bank' },
                { value = 'cash', label = 'Kontant' },
            } },
        }, { allowCancel = true })
        if rows then accept, payment = true, rows[3] or 'bank' end
    else
        if offer.kind == 'testdrive' then
            header = 'Prøvekjøring'
            content = ('**%s** tilbyr deg å prøvekjøre **%s** i %d sekunder.%s'):format(
                offer.seller, offer.name, offer.testSeconds or 90,
                offer.ownBucket and '\n\nDu kjører alene (egen dimensjon), og bilen forsvinner etterpå.' or '')
        else
            header = ('Selge %s til %s?'):format(offer.name, offer.dealer)
            content = ('**Bil:** %s · %s  \n**Tilstand:** motor %d %%, karosseri %d %%  \n**Tilbud:** %s  \n\nPengene settes inn på bankkontoen din, og bilen blir borte fra garasjen din.'):format(
                offer.name, offer.plate or '', offer.engine or 0, offer.body or 0, kr(offer.price))
        end
        local answer = lib.alertDialog({
            header = header, content = content, centered = true, cancel = true,
            labels = { confirm = offer.kind == 'testdrive' and 'Start' or 'Godta tilbudet', cancel = 'Avslå' },
        })
        accept = answer == 'confirm'
    end

    local result = lib.callback.await('shift_bilforhandler:respond', false, accept, payment)
    if result and result.error then
        lib.notify({ type = 'error', title = offer.dealer, description = result.error })
    elseif result and result.message then
        lib.notify({ type = 'success', title = offer.dealer, description = result.message, duration = 7000 })
    end
end)

-- Kjøpt bil er satt ut ved butikken.
RegisterNetEvent('shift_bilforhandler:vehicleReady', function(netId, dealerLabel)
    local veh = lib.waitFor(function()
        local e = NetworkDoesNetworkIdExist(netId) and NetToVeh(netId) or 0
        if e ~= 0 then return e end
    end, nil, 8000)
    if veh then
        local c = GetEntityCoords(veh)
        SetNewWaypoint(c.x, c.y)
    end
end)

-- ---------------------------------------------------------------------------
-- Prøvekjøring
-- ---------------------------------------------------------------------------
local driving = false

RegisterNetEvent('shift_bilforhandler:testDriveStart', function(data)
    driving = true
    local ends = GetGameTimer() + (data.seconds or 90) * 1000
    CreateThread(function()
        while driving do
            local left = math.max(0, math.ceil((ends - GetGameTimer()) / 1000))
            lib.showTextUI(('Prøvekjøring · %s · %d s igjen'):format(data.name or '', left), { position = 'top-center', icon = 'stopwatch' })
            if left <= 0 then break end
            Wait(250)
        end
        lib.hideTextUI()
    end)
end)

RegisterNetEvent('shift_bilforhandler:testDriveEnd', function(returnTo)
    driving = false
    lib.hideTextUI()
    if not returnTo then return end
    DoScreenFadeOut(400)
    Wait(450)
    local ped = cache.ped
    SetEntityCoords(ped, returnTo.x, returnTo.y, returnTo.z, false, false, false, false)
    SetEntityHeading(ped, returnTo.w or 0.0)
    Wait(300)
    DoScreenFadeIn(500)
    lib.notify({ type = 'inform', title = 'Prøvekjøring', description = 'Prøvekjøringen er over.' })
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and driving then lib.hideTextUI() end
end)
