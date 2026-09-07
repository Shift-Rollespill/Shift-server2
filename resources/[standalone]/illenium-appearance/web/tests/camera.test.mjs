import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import fengari from "fengari";
const source = readFileSync(
  new URL("../../game/customization.lua", import.meta.url),
  "utf8",
);
function run(body) {
  const { lua, lauxlib, lualib, to_luastring, to_jsstring } = fengari;
  const state = lauxlib.luaL_newstate();
  lualib.luaL_openlibs(state);
  const status = lauxlib.luaL_dostring(
    state,
    to_luastring(setup + "\n" + source + "\n" + body),
  );
  const message = status === 0 ? "" : to_jsstring(lua.lua_tostring(state, -1));
  lua.lua_close(state);
  assert.equal(status, 0, message);
}
const setup = `
local cams, threads, handlers = {}, {}, {}
local nextCam, heading, focus, restored = 0, 90, nil, 0
local visible, alpha, lod, rendering = true,255,1,false
local origin={x=420,y=-810,z=52}
cache={ped=999,playerId=0}
function PlayerPedId() return 67 end
function PlayerId() return 0 end
function DoesEntityExist(ped) return ped==67 end
function GetEntityCoords(ped) assert(ped==67,'stale ped') return origin end
function GetEntityHeading(ped) assert(ped==67) return heading end
function SetEntityHeading(ped,h) assert(ped==67) heading=h end
function IsEntityVisible() return visible end
function GetEntityAlpha() return alpha end
function GetPlayerInvincible() return false end
function SetEntityVisible(_,v) visible=v end
function SetEntityAlpha(_,v) alpha=v end
function SetPedLodMultiplier(_,v) lod=v end
function SetEntityInvincible() end
function SetFocusEntity(ped) assert(ped==67) focus=ped end
function ClearFocus() focus=nil end
function CreateCam(_,active) assert(not active) nextCam=nextCam+1 cams[nextCam]={} return nextCam end
function DoesCamExist(c) return cams[c]~=nil end
function SetCamCoord(c,x,y,z) assert(cams[c]) cams[c].pos={x=x,y=y,z=z} end
function PointCamAtCoord(c,x,y,z) cams[c].target={x=x,y=y,z=z} end
function SetCamFov(c,fov) cams[c].fov=fov end
function SetCamActive(c) assert(cams[c].pos.x~=0) end
function DestroyCam(c) assert(cams[c]) cams[c]=nil end
function RenderScriptCams(on) rendering=on end
function CreateThread(fn) threads[#threads+1]=fn end
function Wait() end
function IsScreenFadedIn() return true end
function IsPlayerTeleportActive() return false end
function IsPlayerSwitchInProgress() return false end
function BackupPlayerStats() end
function RestorePlayerStats() restored=restored+1 end
function SetNuiFocus() end
function SetNuiFocusKeepInput() end
function TaskStandStill() end
function ClearPedTasksImmediately() end
function SendNuiMessage() end
function AddEventHandler(name,fn) handlers[name]=fn end
function GetCurrentResourceName() return 'illenium-appearance' end
function exports() end
Config={HideRadar=false,InvincibleDuringCustomization=true}
json={encode=function() return '{}' end}
constants={CAMERAS={default={{x=0,y=2.2,z=0.2},{x=0,y=0,z=-0.05}},head={{x=0,y=0.9,z=0.65},{x=0,y=0,z=0.6}},bottom={{x=0,y=0.98,z=-0.7},{x=0,y=0,z=-0.9}}},OFFSETS={default={x=1}}}
client={getPedAppearance=function(ped) assert(ped==67) return {model='test',components={},props={}} end,setPlayerAppearance=function() end,setPedTattoos=function() end}
`;
test("camera targets live ped, remains anchored during rotation and pan", () =>
  run(`
client.startPlayerCustomization(function() end,{})
assert(cams[1].target.x==origin.x and cams[1].target.y==origin.y)
local x,y=cams[1].pos.x,cams[1].pos.y
client.adjustAppearanceCamera({mode='rotate',x=90})
assert(cams[1].pos.x==x and cams[1].pos.y==y)
client.adjustAppearanceCamera({mode='pan',y=90})
assert(cams[1].target.x==origin.x and cams[1].pos.x==x)
client.setCamera('head') client.setCamera('bottom')
assert(nextCam==1 and cams[1].target.z<origin.z and focus==67)
`));
test("close and reopen release camera, restore visibility and invalidate old work", () =>
  run(`
client.startPlayerCustomization(function() end,{})
client.setCamera('head') client.exitPlayerCustomization()
assert(not rendering and cams[1]==nil and visible and alpha==255 and lod==1 and restored==1 and focus==nil)
client.adjustAppearanceCamera({mode='pan',y=99})
client.startPlayerCustomization(function() end,{})
threads[1]()
assert(cams[2] and rendering)
handlers.onResourceStop('illenium-appearance')
assert(not rendering and cams[2]==nil and visible and focus==nil)
`));

test("restoring an unchanged model never replaces the live player entity", () => {
  const util = readFileSync(
    new URL("../../game/util.lua", import.meta.url),
    "utf8",
  ).replace(/`([a-zA-Z0-9_]+)`/g, "joaat('$1')");
  run(`
function joaat(name) return name == 'test' and 123 or 456 end
function GetEntityModel(ped) assert(ped==67) return 123 end
function SetPlayerModel() error('unchanged model must not be replaced') end
${util}
client.setPlayerAppearance({model='test',components={},props={}})
`);
});
