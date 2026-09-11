import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import fengari from 'fengari';
test('photo chunk transport enforces ACE, ordering and player ownership',()=>{
 const {lua,lauxlib,lualib,to_luastring,to_jsstring}=fengari;
 const L=lauxlib.luaL_newstate();lualib.luaL_openlibs(L);
 const setup=`
local handlers,replies={},{}
local allowed=false
local processed=0
source=42
Customize={AceRestricted=true,Command='shotmaker'}
function RegisterNetEvent(name,fn) handlers[name]=fn end
function AddEventHandler(name,fn) handlers[name]=fn end
function CreateThread() end
function GetGameTimer() return 1 end
function IsPlayerAceAllowed() return allowed end
function TriggerClientEvent(...) replies[#replies+1]={...} end
function TriggerEvent(name,src,payload) assert(src==42 and payload.requestId=='r') processed=processed+1 end
json={decode=function(data) assert(#data==10000) return {requestId='r'} end}
`;
 const body=`
local begin=handlers['uz_autoshot:server:beginUpload']
local chunk=handlers['uz_autoshot:server:uploadChunk']
begin('r',2,10000) assert(replies[#replies][5]==false)
allowed=true begin('r',2,10000) assert(replies[#replies][5]==true)
chunk('r',1,string.rep('x',8192)) assert(processed==0)
chunk('r',2,string.rep('x',1808)) assert(processed==1)
begin('r',2,10000) chunk('r',2,'bad') assert(replies[#replies][5]==false and processed==1)
begin('r',2,10000) source=9 chunk('r',1,'bad') assert(replies[#replies][5]==false)
`;
 const status=lauxlib.luaL_dostring(L,to_luastring(setup+readFileSync(new URL('../../../uz_AutoShot/server/upload.lua',import.meta.url),'utf8').replace(/^\uFEFF/,'')+body));
 const message=status===0?'':to_jsstring(lua.lua_tostring(L,-1));lua.lua_close(L);assert.equal(status,0,message);
});

test('large captures send only bounded latent image events and wait for each acknowledgement',()=>{
 const {lua,lauxlib,lualib,to_luastring,to_jsstring}=fengari;
 const L=lauxlib.luaL_newstate();lualib.luaL_openlibs(L);
 const client=readFileSync(new URL('../../../uz_AutoShot/client/client.lua',import.meta.url),'utf8').split('local isBrowsing')[0];
 const setup=`
local handlers,parts={},{}
local regular,latent=0,0
function RegisterNetEvent(name,fn) handlers[name]=fn end
json={encode=function() return string.rep('x',70000) end}
function GetGameTimer() return 1 end
function Wait() error('Acknowledgement was not received') end
function TriggerServerEvent(name,id,count,bytes)
 assert(name=='uz_autoshot:server:beginUpload','Image used reliable event queue')
 assert(count==9 and bytes==70000) regular=regular+1
 handlers['uz_autoshot:client:uploadAck'](id,0,true)
end
function TriggerLatentServerEvent(name,rate,id,index,data)
 assert(name=='uz_autoshot:server:uploadChunk' and rate==64000)
 assert(#data<=8192 and index==#parts+1)
 parts[index]=data latent=latent+1
 handlers['uz_autoshot:client:uploadAck'](id,index,true)
end
`;
 const status=lauxlib.luaL_dostring(L,to_luastring(setup+client+"\nuploadCapture({requestId='r'}) assert(regular==1 and latent==9 and #table.concat(parts)==70000)"));
 const message=status===0?'':to_jsstring(lua.lua_tostring(L,-1));lua.lua_close(L);assert.equal(status,0,message);
});
