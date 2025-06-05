local QBCore = exports['qb-core']:GetCoreObject()
local isTalking = false
local radioProp = nil
local radioModel = `prop_cs_walkie_talkie`

---@desc Laster inn en modell før bruk
local function LoadModel(model)
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(0) end
end

---@desc Fester walkie-talkie til høyre hånd (60309)
local function AttachWT2Prop(ped)
    LoadModel(radioModel)
    local bone = GetPedBoneIndex(ped, 60309)
    local pos = vec3(0.0750, 0.0470, 0.0110)
    local rot = vec3(-97.9442, 3.7058, -23.2367)

    radioProp = CreateObject(radioModel, 1.0, 1.0, 1.0, true, true, false)
    SetEntityAsMissionEntity(radioProp, true, true)
    AttachEntityToEntity(radioProp, ped, bone, pos.x, pos.y, pos.z, rot.x, rot.y, rot.z, true, true, false, true, 2, true)
end

---@desc Fjerner radio-propen
local function RemoveRadioProp()
    if radioProp and DoesEntityExist(radioProp) then
        DeleteEntity(radioProp)
        radioProp = nil
    end
end

---@desc Spiller riktig radioanimasjon basert på jobb og onDuty
function PlayRadioAnimation()
    local ped = PlayerPedId()
    local playerData = QBCore.Functions.GetPlayerData()
    local job = playerData.job
    local onDuty = job and job.onduty

    local animDict, animName
    local useProp = false

    if onDuty and (job.name == 'police' or job.name == 'ambulance') then
        animDict = 'random@arrests'
        animName = 'generic_radio_chatter'
        useProp = false
    else
        animDict = 'ultra@walkie_talkie'
        animName = 'walkie_talkie'
        useProp = true
    end

    RequestAnimDict(animDict)
    while not HasAnimDictLoaded(animDict) do Wait(0) end

    TaskPlayAnim(ped, animDict, animName, 8.0, -8.0, -1, 51, 0, false, false, false)

    if useProp then
        AttachWT2Prop(ped)
    end
end

---@desc Stopper animasjon og fjerner prop
function StopRadioAnimation()
    local ped = PlayerPedId()
    ClearPedTasks(ped)
    RemoveRadioProp()
end

-- === Lytt til Push-To-Talk (pma-voice) ===
RegisterNetEvent('pma-voice:radioActive', function(talking)
    if talking then
        isTalking = true
        PlayRadioAnimation()
    else
        isTalking = false
        StopRadioAnimation()
    end
end)
