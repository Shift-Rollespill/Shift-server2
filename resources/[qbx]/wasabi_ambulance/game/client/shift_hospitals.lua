local zones, peds, layout = {}, {}, nil
local lying, editing, doctor, pending, previewPed = false, false, nil, false, nil
ShiftHospitalAdmission = false

local function notify(message, kind)
    lib.notify({ description = message, type = kind or 'inform' })
end

local function medic()
    return wsb.hasGroup(Config.ambulanceJobs) and wsb.isOnDuty()
end

local function coords(point)
    return vec3(point.x, point.y, point.z)
end

local function cleanupTargets()
    for _, zone in ipairs(zones) do exports.ox_target:removeZone(zone) end
    for _, ped in ipairs(peds) do if DoesEntityExist(ped) then DeleteEntity(ped) end end
    zones, peds = {}, {}
end

local function receipts()
    local rows = lib.callback.await('wasabi_ambulance:shiftReceipts', false)
    local options = {}
    for _, row in ipairs(rows or {}) do
        options[#options + 1] = {
            title = ('Kvittering #%s – %s'):format(row.id, Config.ShiftHospitals.Hospitals[row.hospital].label),
            description = ('Pris: %s kr | Betalt: %s kr | Gjeld etter besøket: %s kr'):format(row.cost, row.paid, row.debt),
            metadata = { { label = 'Bank', value = row.bank_paid .. ' kr' }, { label = 'Kontanter', value = row.cash_paid .. ' kr' } }
        }
    end
    if #options == 0 then options[1] = { title = 'Ingen kvitteringer ennå', disabled = true } end
    lib.registerContext({ id = 'shift_hospital_receipts', title = 'Mine sykehuskvitteringer', options = options })
    lib.showContext('shift_hospital_receipts')
end

function ShiftRequestCheckIn(hospital, respawn)
    if pending or ShiftHospitalAdmission or lying then return end
    pending = true
    if respawn or lib.progressCircle({ duration = 3000, label = 'Registrerer innsjekking', canCancel = true,
        useWhileDead = true, disable = { move = true, car = true, combat = true },
        anim = { dict = 'missheistdockssetup1clipboard@base', clip = 'base' } }) then
        lib.callback.await('wasabi_ambulance:shiftCheckIn', false, hospital, respawn == true)
    end
    pending = false
end

local function refreshTargets()
    cleanupTargets()
    layout = GlobalState.ShiftHospitalLayout
    if not layout then return end
    for hospital, data in pairs(layout) do
        local id = hospital
        local reception = data.reception
        Config.Locations[id].RespawnPoint.coords = coords(reception.coords)
        Config.Locations[id].RespawnPoint.heading = reception.heading
        lib.requestModel('s_m_m_doctor_01')
        local ped = CreatePed(4, joaat('s_m_m_doctor_01'), reception.coords.x, reception.coords.y, reception.coords.z - 0.95,
            reception.heading, false, true)
        FreezeEntityPosition(ped, true)
        SetEntityInvincible(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        peds[#peds + 1] = ped
        zones[#zones + 1] = exports.ox_target:addSphereZone({ coords = coords(reception.coords), radius = 1.4,
            options = {
                { name = 'shift_checkin_' .. id, label = 'Sjekk inn – 1 200 kr', icon = 'fa-solid fa-stethoscope', distance = 2.5,
                    canInteract = function() return not lying and not ShiftHospitalAdmission and not pending end,
                    onSelect = function() ShiftRequestCheckIn(id, false) end },
                { name = 'shift_receipts_' .. id, label = 'Se mine kvitteringer', icon = 'fa-solid fa-receipt', onSelect = receipts },
                { name = 'shift_cancel_' .. id, label = 'Forlat ventekøen', icon = 'fa-solid fa-xmark',
                    onSelect = function() TriggerServerEvent('wasabi_ambulance:shiftRelease') notify('Du har forlatt ventekøen.') end }
            } })
        zones[#zones + 1] = exports.ox_target:addSphereZone({ coords = coords(data.storage.coords), radius = 1.0,
            options = { { name = 'shift_storage_' .. id, label = 'Åpne sykehuslager', icon = 'fa-solid fa-box',
                groups = { ambulance = 0 }, canInteract = medic,
                onSelect = function() exports.ox_inventory:openInventory('stash', 'shift_hospital_' .. id) end } } })
        for index, bed in ipairs(data.beds) do
            local bedIndex = index
            zones[#zones + 1] = exports.ox_target:addBoxZone({ coords = coords(bed.coords), size = vec3(1.1, 2.2, 1.2),
                rotation = bed.heading, options = { {
                    name = ('shift_bed_%s_%s'):format(id, index), label = 'Legg deg – ' .. bed.label,
                    icon = 'fa-solid fa-bed', distance = 2.5,
                    canInteract = function()
                        local beds = GlobalState.HospitalBeds
                        return not lying and not ShiftHospitalAdmission and not isDead
                            and beds and beds[id] and beds[id][bedIndex] and not beds[id][bedIndex].inUse
                    end,
                    onSelect = function()
                        if not lib.callback.await('wasabi_ambulance:shiftLieDown', false, id, bedIndex) then notify('Liggeplassen er opptatt eller for langt unna.', 'error') end
                    end
                } } })
        end
    end
    SetModelAsNoLongerNeeded(joaat('s_m_m_doctor_01'))
end

RegisterNetEvent('wasabi_ambulance:shiftLieDown', function(hospital, index)
    if lying or ShiftHospitalAdmission then return end
    local bed = layout and layout[hospital] and layout[hospital].beds[index]
    if not bed then return end
    lying = { hospital = hospital, index = index, original = GetEntityCoords(PlayerPedId()) }
    local ped = PlayerPedId()
    lib.requestAnimDict('anim@gangops@morgue@table@')
    SetEntityCoordsNoOffset(ped, bed.coords.x, bed.coords.y, bed.coords.z + 0.02, false, false, false)
    SetEntityHeading(ped, (bed.heading + 180) % 360)
    FreezeEntityPosition(ped, true)
    TaskPlayAnim(ped, 'anim@gangops@morgue@table@', 'body_search', 8.0, -8.0, -1, 1, 0, false, false, false)
    lib.showTextUI('[X] Reis deg – liggeplassen gir ingen automatisk behandling')
    while lying do
        Wait(0)
        DisableControlAction(0, 73, true)
        if IsDisabledControlJustReleased(0, 73) then
            local original = lying.original
            lying = false
            FreezeEntityPosition(ped, false)
            ClearPedTasks(ped)
            SetEntityCoordsNoOffset(ped, original.x, original.y, original.z, false, false, false)
            TriggerServerEvent('wasabi_ambulance:shiftRelease')
        end
    end
    lib.hideTextUI()
end)

RegisterNetEvent('wasabi_ambulance:shiftTreatment', function(hospital)
    if ShiftHospitalAdmission then return end
    ShiftHospitalAdmission = true
    local bed = GlobalState.HospitalBeds[hospital]
    if bed then
        for _, entry in ipairs(bed) do
            if entry.inUse == GetPlayerServerId(PlayerId()) then
                lib.requestModel('s_m_m_doctor_01')
                doctor = CreatePed(4, joaat('s_m_m_doctor_01'), entry.coords.x + 0.8, entry.coords.y,
                    entry.coords.z - 0.9, entry.heading + 90, false, true)
                SetEntityInvincible(doctor, true)
                FreezeEntityPosition(doctor, true)
                SetBlockingOfNonTemporaryEvents(doctor, true)
                TaskStartScenarioInPlace(doctor, 'CODE_HUMAN_MEDIC_KNEEL', 0, true)
                break
            end
        end
    end
    local ok, failure = xpcall(function() AttemptCheckIn(hospital) end, debug.traceback)
    if doctor and DoesEntityExist(doctor) then DeleteEntity(doctor) end
    doctor = nil
    ShiftHospitalAdmission = false
    TriggerServerEvent('wasabi_ambulance:shiftRelease')
    if not ok then
        FreezeEntityPosition(PlayerPedId(), false)
        ClearPedTasks(PlayerPedId())
        if IsCheckedIn and IsCheckedIn.cam then
            RenderScriptCams(false, false, 0, true, true)
            DestroyCam(IsCheckedIn.cam, false)
        end
        IsCheckedIn = false
        notify('Behandlingen ble avbrutt. Kontakt en administrator.', 'error')
        print(('[wasabi_ambulance] Behandlingsfeil: %s'):format(failure))
    end
end)

RegisterNetEvent('wasabi_ambulance:shiftAbort', function()
    lying = false
    if ShiftHospitalAdmission and lib.progressActive() then lib.cancelProgress() end
    FreezeEntityPosition(PlayerPedId(), false)
    ClearPedTasks(PlayerPedId())
end)

RegisterNetEvent('wasabi_ambulance:shiftPlacePatient', function()
    if not medic() or not layout then return end
    local player, _, distance = lib.getClosestPlayer(GetEntityCoords(PlayerPedId()), 3, false)
    if not player or distance > 3 then notify('Ingen pasient i nærheten.', 'error') return end
    local options = {}
    for hospital, data in pairs(layout) do
        for index, bed in ipairs(data.beds) do
            if #(GetEntityCoords(PlayerPedId()) - coords(bed.coords)) <= 4 then
                local id, bedIndex = hospital, index
                options[#options + 1] = { title = bed.label, onSelect = function()
                    if not lib.callback.await('wasabi_ambulance:shiftLieDown', false, id, bedIndex, GetPlayerServerId(player)) then
                        notify('Pasienten eller liggeplassen er ikke tilgjengelig.', 'error')
                    end
                end }
            end
        end
    end
    if #options == 0 then notify('Gå nærmere en registrert liggeplass.', 'error') return end
    lib.registerContext({ id = 'shift_patient_bed', title = 'Legg pasienten på en liggeplass', options = options })
    lib.showContext('shift_patient_bed')
end)

local function preview(data, bed)
    local marker
    if bed then
        lib.requestAnimDict('anim@gangops@morgue@table@')
        marker = ClonePed(PlayerPedId(), 0, false, false)
        previewPed = marker
        SetEntityAlpha(marker, 150, false)
        SetEntityCollision(marker, false, false)
        SetEntityInvincible(marker, true)
        FreezeEntityPosition(marker, true)
        TaskPlayAnim(marker, 'anim@gangops@morgue@table@', 'body_search', 8.0, -8.0, -1, 1, 0, false, false, false)
    end
    editing = true
    lib.showTextUI('Piler: flytt | Page Up/Down: høyde | Q/E: retning | Enter: lagre | Backspace: avbryt')
    local accepted = false
    while editing do
        Wait(0)
        DisableAllControlActions(0)
        EnableControlAction(0, 1, true)
        EnableControlAction(0, 2, true)
        local step = IsDisabledControlPressed(0, 21) and 0.1 or 0.02
        for key, delta in pairs({ [172] = { 'y', step }, [173] = { 'y', -step }, [174] = { 'x', -step }, [175] = { 'x', step },
            [10] = { 'z', step }, [11] = { 'z', -step } }) do
            if IsDisabledControlPressed(0, key) then data.coords[delta[1]] = data.coords[delta[1]] + delta[2] * GetFrameTime() * 30 end
        end
        if IsDisabledControlJustPressed(0, 44) then data.heading = (data.heading - 5) % 360 end
        if IsDisabledControlJustPressed(0, 38) then data.heading = (data.heading + 5) % 360 end
        if marker then
            SetEntityCoordsNoOffset(marker, data.coords.x, data.coords.y, data.coords.z, false, false, false)
            SetEntityHeading(marker, (data.heading + 180) % 360)
        else
            DrawMarker(1, data.coords.x, data.coords.y, data.coords.z - 1, 0.0, 0.0, 0.0, 0.0, 0.0, data.heading,
                0.5, 0.5, 1.0, 30, 180, 255, 180, false, false, 2, false, nil, nil, false)
        end
        if IsDisabledControlJustPressed(0, 191) then accepted = true editing = false end
        if IsDisabledControlJustPressed(0, 177) then editing = false end
    end
    if marker then DeleteEntity(marker) end
    previewPed = nil
    lib.hideTextUI()
    return accepted
end

local function editPoint(hospital, kind, index)
    local existing = kind == 'beds' and index and layout[hospital].beds[index] or kind ~= 'beds' and layout[hospital][kind]
    local position = existing and coords(existing.coords) or GetEntityCoords(PlayerPedId())
    if kind == 'beds' and not existing then
        local origin, rotation = GetGameplayCamCoord(), GetGameplayCamRot(2)
        local pitch, yaw = math.rad(rotation.x), math.rad(rotation.z)
        local direction = vec3(-math.sin(yaw) * math.cos(pitch), math.cos(yaw) * math.cos(pitch), math.sin(pitch))
        local destination = origin + direction * 6
        local ray = StartShapeTestRay(origin.x, origin.y, origin.z, destination.x, destination.y, destination.z, 17, PlayerPedId(), 0)
        local result, hit, hitCoords = GetShapeTestResult(ray)
        while result == 1 do Wait(0) result, hit, hitCoords = GetShapeTestResult(ray) end
        if hit == 1 then position = hitCoords end
    end
    local input = lib.inputDialog('Plasser punkt – finjuster med forhåndsvisning', {
        { type = 'input', label = 'Navn', default = existing and existing.label or 'Seng', required = true },
        { type = 'number', label = 'X', default = position.x, precision = 3, required = true },
        { type = 'number', label = 'Y', default = position.y, precision = 3, required = true },
        { type = 'number', label = 'Z / liggehøyde', default = position.z, precision = 3, required = true },
        { type = 'number', label = 'Retning', default = existing and existing.heading or GetEntityHeading(PlayerPedId()), min = 0, max = 360, required = true },
        { type = 'checkbox', label = 'Kan brukes av NPC-legen', checked = not existing or existing.treatment ~= false }
    })
    if not input then return end
    local data = { label = input[1], coords = { x = input[2], y = input[3], z = input[4] }, heading = input[5], treatment = input[6] }
    if not preview(data, kind == 'beds') then return end
    local saved = lib.callback.await('wasabi_ambulance:shiftSavePoint', false, hospital, kind, data, index)
    notify(saved and 'Punktet er lagret og tilgjengelig for alle spillere.' or 'Kunne ikke lagre. Gå nærmere punktet og kontroller at sykehuset ikke er i bruk.', saved and 'success' or 'error')
end

local function setupHospital(hospital)
    local options = {
        { title = 'Legg til seng eller liggeplass', onSelect = function() editPoint(hospital, 'beds') end },
        { title = 'Flytt resepsjon', onSelect = function() editPoint(hospital, 'reception') end },
        { title = 'Flytt lager', onSelect = function() editPoint(hospital, 'storage') end },
        { title = 'Flytt garderobe', onSelect = function() editPoint(hospital, 'wardrobe') end }
    }
    for index, bed in ipairs(layout[hospital].beds) do
        local bedIndex = index
        options[#options + 1] = { title = bed.label, description = bed.treatment and 'Behandlingsseng' or 'Liggeplass for rollespill',
            onSelect = function()
                lib.registerContext({ id = 'shift_edit_bed', title = bed.label, options = {
                    { title = 'Flytt og rediger', onSelect = function() editPoint(hospital, 'beds', bedIndex) end },
                    { title = 'Slett liggeplassen', onSelect = function()
                        if lib.alertDialog({ header = 'Slett ' .. bed.label .. '?', content = 'Liggeplassen fjernes fra oppsettet.', cancel = true }) ~= 'confirm' then return end
                        local data = { coords = bed.coords, heading = bed.heading, delete = true }
                        local saved = lib.callback.await('wasabi_ambulance:shiftSavePoint', false, hospital, 'beds', data, bedIndex)
                        notify(saved and 'Liggeplassen er slettet.' or 'Kunne ikke slette. Gå nærmere og kontroller at sykehuset ikke er i bruk.', saved and 'success' or 'error')
                    end }
                } })
                lib.showContext('shift_edit_bed')
            end }
    end
    lib.registerContext({ id = 'shift_setup_hospital', title = Config.ShiftHospitals.Hospitals[hospital].label, options = options })
    lib.showContext('shift_setup_hospital')
end

RegisterCommand('sykehusoppsett', function()
    if not layout or editing then return end
    if not lib.callback.await('wasabi_ambulance:shiftSetupAllowed', false) then notify('Du har ikke tilgang til sykehusoppsettet.', 'error') return end
    local options = {}
    for id, hospital in pairs(Config.ShiftHospitals.Hospitals) do
        local hospitalId = id
        options[#options + 1] = { title = hospital.label, onSelect = function() setupHospital(hospitalId) end }
    end
    lib.registerContext({ id = 'shift_hospital_setup', title = 'Sykehusoppsett', options = options })
    lib.showContext('shift_hospital_setup')
end, false)

RegisterCommand('sykehuskvitteringer', receipts, false)

AddStateBagChangeHandler('ShiftHospitalLayout', 'global', function()
    SetTimeout(250, refreshTargets)
end)

CreateThread(function()
    while not GlobalState.ShiftHospitalLayout do Wait(500) end
    refreshTargets()
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    cleanupTargets()
    if doctor and DoesEntityExist(doctor) then DeleteEntity(doctor) end
    if previewPed and DoesEntityExist(previewPed) then DeleteEntity(previewPed) end
    if lying or ShiftHospitalAdmission or editing then
        lying, editing = false, false
        FreezeEntityPosition(PlayerPedId(), false)
        ClearPedTasks(PlayerPedId())
        if IsCheckedIn and IsCheckedIn.cam then
            RenderScriptCams(false, false, 0, true, true)
            DestroyCam(IsCheckedIn.cam, false)
        end
        lib.hideTextUI()
    end
end)
