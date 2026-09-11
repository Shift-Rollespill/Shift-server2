import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import fengari from "fengari";

const source = readFileSync(
  new URL("../../server/react_checkout.lua", import.meta.url),
  "utf8",
);
const setup = `
local callbacks, events = {}, {}
local balance, writes, refunds, refreshed = 1000, 0, 0, 0
local dbOk, duplicate, admin = true, false, false
Config={ClothingCost=100,BarberCost=50,TattooCost=0,SurgeonCost=200}
json={encode=function() return '{}' end}
lib={callback={register=function(name,fn) callbacks[name]=fn end}}
function RegisterNetEvent(name,fn) events[name]=fn end
function AddEventHandler(name,fn) events[name]=fn end
function IsPlayerAceAllowed() return admin end
Framework={GetPlayerID=function() return 'citizen1' end,QBCore=function() return true end,ESX=function() return false end,
 HasMoney=function(_,_,amount) return balance>=amount end,
 RemoveMoney=function(_,_,amount) if balance<amount then return false end balance=balance-amount return true end}
exports={['qb-core']={GetCoreObject=function() return {Functions={GetPlayer=function() return {Functions={AddMoney=function(_,amount) balance=balance+amount refunds=refunds+1 return true end}} end}} end}}
Database={PlayerOutfits={GetByOutfit=function() return duplicate end}}
MySQL={transaction={await=function(queries) writes=writes+1 assert(#queries>=3) return dbOk end}}
function RefreshAppearanceOutfitCache() refreshed=refreshed+1 end
local appearance={model='mp_m_freemode_01',components={{component_id=11,drawable=5,texture=0}},props={}}
local function begin(isAdmin) return callbacks['illenium-appearance:server:beginReactShop'](1,'clothing',isAdmin) end
local function save(name) return callbacks['illenium-appearance:server:checkoutReactShop'](1,appearance,name) end
`;
function run(body) {
  const { lua, lauxlib, lualib, to_luastring, to_jsstring } = fengari;
  const state = lauxlib.luaL_newstate();
  lualib.luaL_openlibs(state);
  const status = lauxlib.luaL_dostring(
    state,
    to_luastring(setup + "\n" + source + "\n" + body),
  );
  const message =
    status === lua.LUA_OK ? "" : to_jsstring(lua.lua_tostring(state, -1));
  lua.lua_close(state);
  assert.equal(status, lua.LUA_OK, message);
}
test("checkout commits once, saves named outfit and rejects duplicate submission", () =>
  run(`
 assert(begin(false).ok)
 assert(save(' Evening ').ok)
 assert(balance==900 and writes==1 and refreshed==1)
 assert(save().error=='session' and balance==900 and writes==1)
`));
test("insufficient funds at checkout leave the session available for retry", () =>
  run(`
 assert(begin(false).ok) balance=0
 assert(save().error=='funds' and writes==0)
 balance=200 assert(save().ok and balance==100)
`));
test("failed database transaction refunds and permits retry", () =>
  run(`
 assert(begin(false).ok) dbOk=false
 assert(save().error=='save' and balance==1000 and refunds==1)
 dbOk=true assert(save().ok and balance==900 and writes==2)
`));
test("duplicate outfit name does not charge or write", () =>
  run(`
 assert(begin(false).ok) duplicate=true
 assert(save('Existing').error=='duplicateOutfit')
 assert(balance==1000 and writes==0)
 duplicate=false assert(save('New').ok)
`));
test("free ped menu requires server permission or a one-use target grant", () =>
  run(`
 assert(begin(true).error=='permission')
 GrantReactPedMenu(1) assert(begin(true).cost==0)
 assert(save().ok and balance==1000)
 assert(begin(true).error=='permission')
 admin=true assert(begin(true).ok)
`));
test("cancelled sessions and malformed appearance cannot be saved", () =>
  run(`
 assert(begin(false).ok)
 appearance.components[1].drawable=1.5
 assert(save().error=='appearance' and writes==0)
 source=1 events['illenium-appearance:server:cancelReactShop']()
 assert(save().error=='session')
`));

const commerce = readFileSync(new URL('../../shared/commerce.lua', import.meta.url),'utf8');
test('item checkout charges drawables, gives free textures and enforces store catalog',()=>run(commerce+`
 local baseline={model=appearance.model,components={{component_id=11,drawable=5,texture=0}},props={}}
 Framework.GetAppearance=function() return baseline end
 assert(begin(false).ok)
 appearance.components[1].texture=2
 assert(save().ok and balance==1000)
 assert(begin(false).ok)
 appearance.components[1].drawable=7
 assert(save().ok and balance==905)
 assert(begin(false).ok)
 appearance.components[1].drawable=8
 balance=0
 assert(save().error=='funds')
 balance=1000
 assert(save().ok and balance==900)
`));
test('catalog and exact price overrides apply while current clothes stay free',()=>run(commerce+`
 local baseline={model=appearance.model,components={{component_id=11,drawable=5,texture=0}},props={}}
 local rules={allowed={components={[11]={7}}},items={components={[11]={[7]=40}}}}
 assert(AppearanceCommerce.total(baseline,appearance,rules)==0)
 appearance.components[1].drawable=6
 local cost,err=AppearanceCommerce.total(baseline,appearance,rules)
 assert(cost==nil and err=='unavailable')
 appearance.components[1].drawable=7
 assert(AppearanceCommerce.total(baseline,appearance,rules)==40)
`));
