StudioProtection = {}
local saved
function StudioProtection.start()
    if saved then return end
    local ped=PlayerPedId()
    local metadata={}
    if GetResourceState('qbx_core')=='started' then metadata=(exports.qbx_core:GetPlayerData() or {}).metadata or {} end
    if metadata.isdead or metadata.inlaststand or IsEntityDead(ped) or LocalPlayer.state.isDead or LocalPlayer.state.dead or LocalPlayer.state.laststand then
        error('You must be alive before entering the photo studio')
    end
    local original={health=GetEntityHealth(ped),maxHealth=GetEntityMaxHealth(ped),armour=GetPedArmour(ped),
        invincible=GetPlayerInvincible(PlayerId()),damage=GetEntityCanBeDamaged(ped),ragdoll=CanPedRagdoll(ped)}
    saved=original
    local ok,reason=pcall(function()
        LocalPlayer.state:set('uzPhotoStudio',true,false)
        TriggerServerEvent('uz_autoshot:server:protection',true)
        StudioProtection.tick()
    end)
    if not ok then StudioProtection.finish() error(reason) end
end
-- Keep the supporting head intact; isolate the photographed item in the image pipeline.
function StudioProtection.ghostEnabled() return false end
function StudioProtection.active() return saved~=nil end
function StudioProtection.tick()
    if not saved then return end
    local ped=PlayerPedId()
    SetPlayerInvincible(PlayerId(),true)
    SetEntityCanBeDamaged(ped,false)
    SetPedCanRagdoll(ped,false)
    if GetEntityHealth(ped)<GetEntityMaxHealth(ped) then SetEntityHealth(ped,GetEntityMaxHealth(ped)) end
    StopEntityFire(ped)
    RestorePlayerStamina(PlayerId(),1.0)
end
function StudioProtection.finish()
    if not saved then return end
    local original=saved
    saved=nil
    local ped=PlayerPedId()
    SetEntityMaxHealth(ped,original.maxHealth)
    SetEntityHealth(ped,original.health)
    SetPedArmour(ped,original.armour)
    SetPedCanRagdoll(ped,original.ragdoll)
    SetPlayerInvincible(PlayerId(),original.invincible)
    SetEntityCanBeDamaged(ped,original.damage)
    LocalPlayer.state:set('uzPhotoStudio',false,false)
    TriggerServerEvent('uz_autoshot:server:protection',false)

end
CreateThread(function() while true do StudioProtection.tick() Wait(saved and 0 or 250) end end)
