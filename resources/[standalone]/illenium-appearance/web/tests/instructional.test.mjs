import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import fengari from 'fengari';
function run(code) {
 const {lua,lauxlib,lualib,to_luastring,to_jsstring}=fengari;
 const state=lauxlib.luaL_newstate();lualib.luaL_openlibs(state);
 const result=lauxlib.luaL_dostring(state,to_luastring(code));
 const message=result===0?'':to_jsstring(lua.lua_tostring(state,-1));lua.lua_close(state);assert.equal(result,0,message);
}
test('native mouse hints wait for Scaleform then render eight slots and release on close',()=>run(`
 local callback,thread,loaded,config,ready,slots,released=nil,nil,false,{},false,0,false
 client={getConfig=function() return config end}
 function RegisterNUICallback(_,fn) callback=fn end
 function CreateThread(fn) thread=coroutine.create(fn) end
 function Wait() coroutine.yield() end
 function GetGameTimer() return 1000 end
 function RequestScaleformMovieInstance(name) assert(name=='INSTRUCTIONAL_BUTTONS') return 1 end
 function HasScaleformMovieLoaded() return loaded end
 function BeginScaleformMovieMethod(_,name) if name=='SET_DATA_SLOT' then slots=slots+1 end end
 function ScaleformMovieMethodAddParamBool() end
 function ScaleformMovieMethodAddParamInt() end
 function ScaleformMovieMethodAddParamFloat() end
 function ScaleformMovieMethodAddParamPlayerNameString() end
 function EndScaleformMovieMethod() end
 function GetControlInstructionalButton(_,id) return 'b_'..id end
 function SendNUIMessage(data) ready=data.ready end
 function DrawScaleformMovie() assert(loaded and slots==8) end
 function SetScaleformMovieAsNoLongerNeeded() released=true end
 `+readFileSync(new URL('../../game/instructional.lua',import.meta.url),'utf8')+`
 callback({labels={'Pan','Rotate','Zoom','Focus','Move','Select','Exit','Checkout'}},function() end)
 local ok,err=coroutine.resume(thread) assert(ok,err) assert(not ready and slots==0)
 loaded=true ok,err=coroutine.resume(thread) assert(ok,err) assert(ready and slots==8)
 config=nil ok,err=coroutine.resume(thread) assert(ok,err) assert(released and not ready)
`));
test('all stock clothing stores, barbers and tattoo shops remain, without surgeons',()=>run(`
 function vector3(x,y,z) return {x=x,y=y,z=z} end
 function vector4(x,y,z,w) return {x=x,y=y,z=z,w=w} end
 `+readFileSync(new URL('../../shared/config.lua',import.meta.url),'utf8')+'\n'+readFileSync(new URL('../../shared/commerce.lua',import.meta.url),'utf8')+`
 local counts={clothing=0,barber=0,tattoo=0}
 for _,store in ipairs(Config.Stores) do assert(counts[store.type]) counts[store.type]=counts[store.type]+1 assert(store.showBlip) end
 assert(counts.clothing==15 and counts.barber==7 and counts.tattoo==6)
`));
