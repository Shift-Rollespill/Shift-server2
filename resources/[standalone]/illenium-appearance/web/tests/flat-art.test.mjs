import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import fengari from 'fengari';
const source=readFileSync(new URL('../../../uz_AutoShot/client/client.lua',import.meta.url),'utf8');
const module=source.slice(0,source.indexOf('-- END LOCAL FLAT ART'));
function run(code){const {lua,lauxlib,lualib,to_luastring,to_jsstring}=fengari;const L=lauxlib.luaL_newstate();lualib.luaL_openlibs(L);const status=lauxlib.luaL_dostring(L,to_luastring(code));const error=status?to_jsstring(lua.lua_tostring(L,-1)):'';lua.lua_close(L);assert.equal(status,0,error);}
const setup=`
local released=0
function RequestStreamedTextureDict() end
function HasStreamedTextureDictLoaded() return true end
function GetTextureResolution() return {x=512,y=256} end
function GetGameTimer() return 0 end
function SetStreamedTextureDictAsNoLongerNeeded() released=released+1 end
function CreateThread() end
function AddEventHandler() end
`;
test('portrait camera applies the requested 180 degree correction at every heading',()=>{
 const helper=source.slice(source.indexOf('local function PhotoFrontPosition('),source.indexOf('local function SetupCategoryCamera('));
 run(`
local mt={}
function v(x,y,z) return setmetatable({x=x,y=y,z=z},mt) end
mt.__add=function(a,b) return v(a.x+b.x,a.y+b.y,a.z+b.z) end
mt.__sub=function(a,b) return v(a.x-b.x,a.y-b.y,a.z-b.z) end
local heading=0
function GetEntityCoords() return v(100,200,50) end
function GetOffsetFromEntityInWorldCoords(_,x,y,z)
 return v(100+x*math.cos(heading)-y*math.sin(heading),200+x*math.sin(heading)+y*math.cos(heading),50+z)
end
`+helper+`
for degrees=0,315,45 do
 heading=math.rad(degrees)
 local target=v(100,200,50.7)
 local delta=PhotoFrontPosition(1,target,1.2,25)-target
 local front=delta.x*(-math.sin(heading))+delta.y*math.cos(heading)
 assert(front < -1.0, 'Missing 180 degree studio correction')
 assert(math.abs(math.sqrt(delta.x^2+delta.y^2)-1.2)<0.00001)
end
`);
});
test('flat art initializes in the consuming script without any global module',()=>run(setup+module+`
assert(rawget(_G,'StudioFlatArt')==nil)
assert(StudioFlatArt.open('example','ink'))
assert(StudioFlatArt.active.aspect==2)
StudioFlatArt.close() assert(StudioFlatArt.active==nil and released==1)
StudioFlatArt.close() assert(released==1)
`));
test('failed texture cleanup does not prevent appearance, bucket and focus restoration',()=>{
 const cleanup=source.slice(source.indexOf('CleanupCapture = function()'),source.indexOf('local function ProtectedCapture(run)'));
 run(setup+module+`
local restored,bucket,focus=false,false,false
StudioFlatArt.close=function() error('Renderer unavailable') end
function SendNUIMessage() end
function DestroyCamera() end
function DeleteStudioEntity() end
function HideHUD() end
function PlayerPedId() return 1 end
function IsEntityVisible() return true end
function RestoreFullAppearance() restored=true end
function TriggerServerEvent(event) bucket=event=='uz_autoshot:server:resetBucket' end
function SetNuiFocus(a,b) focus=not a and not b end
`+cleanup+`CleanupCapture() assert(restored and bucket and focus)`);
});

test('photo framing uses ped bone IDs and stays near the ped if a bone is unavailable',()=>{
 const helper=source.slice(source.indexOf('local function PhotoBoneTarget('),source.indexOf('local function SetupCategoryCamera('));
 run(`
local missing=false
function GetEntityCoords() return {x=100,y=200,z=50} end
function GetPedBoneIndex(_,id) assert(id==0x796E) return missing and -1 or 42 end
function GetWorldPositionOfEntityBone(_,index) assert(index==42) return {x=100,y=200,z=50.7} end
function GetOffsetFromEntityInWorldCoords(_,x,y,z) return {x=100+x,y=200+y,z=50+z} end
`+helper+`
local p=PhotoBoneTarget(1,0x796E,{x=0,y=0,z=.7}) assert(p.x==100 and p.z==50.7)
missing=true p=PhotoBoneTarget(1,0x796E,{x=0,y=0,z=.7}) assert(p.x==100 and p.y==200 and p.z==50.7)
missing=false
function GetWorldPositionOfEntityBone() return {x=0,y=0,z=0} end
p=PhotoBoneTarget(1,0x796E,{x=0,y=0,z=.7}) assert(p.x==100 and p.z==50.7)
`);
});
