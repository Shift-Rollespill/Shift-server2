import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import fengari from 'fengari';
const root=new URL('../../../uz_AutoShot/',import.meta.url);
function run(code){const {lua,lauxlib,lualib,to_luastring,to_jsstring}=fengari;const L=lauxlib.luaL_newstate();lualib.luaL_openlibs(L);const result=lauxlib.luaL_dostring(L,to_luastring(code));const error=result===0?'':to_jsstring(lua.lua_tostring(L,-1));lua.lua_close(L);assert.equal(result,0,error);}
const protection=readFileSync(new URL('client/protection.lua',root),'utf8');
const setup=`
local health,maxHealth,armour,invincible,damage,ragdoll=145,200,35,false,true,true
local convar='false'
local denyCommand=false
local commands={}
Customize={GhostCapture=true}
LocalPlayer={state={set=function(self,key,value) self[key]=value end}}
function PlayerPedId() return 10 end
function PlayerId() return 1 end
function GetResourceState() return 'missing' end
function IsEntityDead() return health<=0 end
function GetEntityHealth() return health end
function GetEntityMaxHealth() return maxHealth end
function GetPedArmour() return armour end
function GetPlayerInvincible() return invincible end
function GetEntityCanBeDamaged() return damage end
function CanPedRagdoll() return ragdoll end
function GetConvar() return convar end
function ExecuteCommand(command)
 assert(command=='allowEmptyHeadDrawable true' or command=='allowEmptyHeadDrawable false')
 commands[#commands+1]=command
 if not denyCommand then convar=command:match(" (%a+)$") end
end
function SetEntityHealth(_,value) health=value end
function SetEntityMaxHealth(_,value) maxHealth=value end
function SetPedArmour(_,value) armour=value end
function SetPlayerInvincible(_,value) invincible=value end
function SetEntityCanBeDamaged(_,value) damage=value end
function SetPedCanRagdoll(_,value) ragdoll=value end
function StopEntityFire() end
function RestorePlayerStamina() end
function TriggerServerEvent() end
function CreateThread() end
`;
test('studio protection restores original health, armour and flags after model changes',()=>run(setup+protection+`
StudioProtection.start() assert(health==200 and invincible and not damage and not ragdoll and LocalPlayer.state.uzPhotoStudio)
StudioProtection.start() health=120 maxHealth=250 armour=0 StudioProtection.tick() assert(health==250)
StudioProtection.finish() assert(health==145 and maxHealth==200 and armour==35 and not invincible and damage and ragdoll)
assert(not LocalPlayer.state.uzPhotoStudio and convar=='false')
health=130 StudioProtection.finish() assert(health==130)
`));
test('studio refuses entry while dead without granting protection',()=>run(setup+protection+`
health=0 local ok=pcall(StudioProtection.start) assert(not ok and not invincible and not StudioProtection.active())
`));
const client=readFileSync(new URL('client/client.lua',root),'utf8');
const first=client.indexOf('local function SetupCapturePed(');
const last=client.indexOf('-- VEHICLE / OBJECT SPAWN HELPERS',first);
const cameraSetup=client.slice(first,last);
test('capture preserves its supporting head for image isolation and tattoo bodies',()=>run(`
local ped,blends,components=1,0,{}
local ghostActive=false
Customize={GhostCapture=true,StudioCoords={x=0,y=0,z=-150},StudioHeading=180,TextureLoadWait=1}
StudioProtection={tick=function() end,ghostEnabled=function() return false end}
function vector3(x,y,z) return {x=x,y=y,z=z} end
function LoadModel() return true end
function SetPlayerModel() ped=ped+1 components={} end
function PlayerId() return 1 end
function PlayerPedId() return ped end
function GetEntityModel(entity) assert(entity==ped,'Stale ped handle') return 123 end
function SetPedHeadBlendData() blends=blends+1 end
function SetPedComponentVariation(_,slot,value) components[slot]=value end
function GetPedDrawableVariation(_,slot) return components[slot] end
function SetPedDefaultComponentVariation() for i=0,11 do components[i]=0 end end
function SetModelAsNoLongerNeeded() end
function SetEntityCoordsNoOffset() end
function SetEntityHeading() end
function SetEntityVisible() end
function ResetEntityAlpha() end
function ClearPedTasksImmediately() end
function FreezeEntityPosition() end
function SetPlayerControl() end
function ClearPedProp() end
function GetGameTimer() return 0 end
function HasPedHeadBlendFinished() return true end
function Wait() end
function CleanupCapture() error('Unexpected cleanup') end
`+cameraSetup+`
local capture=SetupCapturePed(123)
assert(blends==1)
capture=ResetPedForCategory(capture,{0,3},{[3]=15})
assert(not ghostActive and components[0]==0 and components[3]==15)
SetPedComponentVariation(capture,2,5,0,0) assert(components[2]==5 and components[0]==0)
capture=ResetPedForCategory(capture,{0,3},{[3]=15},true)
assert(not ghostActive and components[0]==0 and components[3]==15)
`));

test('restricted empty-head setting falls back without calling any console command',()=>run(setup+protection+`
denyCommand=true StudioProtection.start()
assert(StudioProtection.active() and not StudioProtection.ghostEnabled() and invincible)
assert(#commands==0 and convar=='false')
StudioProtection.finish() assert(not invincible and health==145)
`));
test('existing empty-head setting is preserved without issuing a command',()=>run(setup+protection+`
convar='true' StudioProtection.start() assert(not StudioProtection.ghostEnabled()) StudioProtection.finish()
assert(convar=='true' and #commands==0 and not invincible)
`));
