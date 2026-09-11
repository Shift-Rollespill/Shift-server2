import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import fengari from 'fengari';
const server=readFileSync(new URL('../../server/server.lua',import.meta.url),'utf8');
const start=server.indexOf('lib.callback.register("illenium-appearance:server:payForTattoo"');
const source=server.slice(start,server.indexOf('lib.callback.register("illenium-appearance:server:getOutfits"',start));
function run(body){const {lua,lauxlib,lualib,to_luastring,to_jsstring}=fengari;const state=lauxlib.luaL_newstate();lualib.luaL_openlibs(state);const status=lauxlib.luaL_dostring(state,to_luastring(`
local callback,charges,account=nil,0,nil
local cash,bank=0,3500
Config={TattooCost=100,Tattoos={ZONE_HEAD={{name='test',cost=125}}}}
lib={callback={register=function(_,fn) callback=fn end}}
Framework={HasMoney=function(_,kind,amount) return (kind=='cash' and cash or bank)>=amount end,RemoveMoney=function(_,kind,amount) charges=charges+amount account=kind return true end}
local tattoo={name='test',zone='ZONE_HEAD',cost=0}
`+source+'\n'+body));const message=status===0?'':to_jsstring(lua.lua_tostring(state,-1));lua.lua_close(state);assert.equal(status,0,message);}
test('tattoo payment falls back to bank and uses server catalog price',()=>run(`assert(callback(1,tattoo)) assert(account=='bank' and charges==125)`));
test('tattoo payment prefers sufficient cash and does not charge unknown tattoos',()=>run(`cash=200 assert(callback(1,tattoo)) assert(account=='cash') tattoo.name='unknown' local ok,reason=callback(1,tattoo) assert(not ok and reason=='tattoo' and charges==125)`));
test('insufficient tattoo funds return a reason without charging',()=>run(`bank=0 local ok,reason=callback(1,tattoo) assert(not ok and reason=='funds' and charges==0)`));
