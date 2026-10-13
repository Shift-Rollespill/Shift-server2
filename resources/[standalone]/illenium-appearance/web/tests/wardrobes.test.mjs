import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import fengari from "fengari";

// server/wardrobes.lua with a minimal qbx_core: job outfits and civilian clothes live in metadata.
const source = readFileSync(new URL("../../server/wardrobes.lua", import.meta.url), "utf8");
const setup = `
local callbacks, events = {}, {}
local ply = { PlayerData = { source = 1, job = { name = 'police', onduty = true }, metadata = {} } }
Config = { Wardrobes = { { type = 'job', job = 'police' } } }
lib = { callback = { register = function(name, fn) callbacks[name] = fn end } }
function GetResourceState() return 'started' end
function RegisterNetEvent(name, fn) events[name] = fn end
function AddEventHandler(name, fn) events[name] = fn end
exports = { qbx_core = {
  GetPlayer = function() return ply end,
  SetMetadata = function(_, _, key, value) ply.PlayerData.metadata[key] = value end,
} }
local function cb(name, ...) return callbacks['illenium-appearance:server:' .. name](1, ...) end
local civ = { model = 'mp_m_freemode_01', components = { { component_id = 2, drawable = 9, texture = 0 }, { component_id = 11, drawable = 5, texture = 1 } }, props = { { prop_id = 0, drawable = -1, texture = 0 } } }
local work = { model = 'mp_m_freemode_01', components = { { component_id = 11, drawable = 55, texture = 0 } }, props = {} }
`;
function run(body) {
  const { lua, lauxlib, lualib, to_luastring, to_jsstring } = fengari;
  const state = lauxlib.luaL_newstate();
  lualib.luaL_openlibs(state);
  const status = lauxlib.luaL_dostring(state, to_luastring(setup + "\n" + source + "\n" + body));
  assert.equal(status, lua.LUA_OK, status === lua.LUA_OK ? "" : to_jsstring(lua.lua_tostring(state, -1)));
}

test("no job outfit yet: swapping to job clothes changes nothing", () => run(`
  local r = cb('putOnJobClothes', 'police', civ)
  assert(not r.ok and r.error == 'noOutfit')
  assert(ply.PlayerData.metadata.civilianClothes == nil)
`));

test("job outfit is saved per job and model, never for another job or off duty", () => run(`
  assert(cb('saveJobOutfit', 'ambulance', work).error == 'job')
  ply.PlayerData.job.onduty = false
  assert(cb('saveJobOutfit', 'police', work).error == 'duty')
  ply.PlayerData.job.onduty = true
  local r = cb('saveJobOutfit', 'police', work, civ)
  assert(r.ok)
  assert(ply.PlayerData.metadata.jobOutfits.police.mp_m_freemode_01.components[1].drawable == 55)
  -- civilian clothes remembered, hair (component 2) never part of it
  local saved = ply.PlayerData.metadata.civilianClothes
  assert(saved and #saved.components == 1 and saved.components[1].component_id == 11)
`));

test("swap to job clothes and back gives exactly the clothes worn before", () => run(`
  cb('saveJobOutfit', 'police', work)
  local on = cb('putOnJobClothes', 'police', civ)
  assert(on.ok and on.outfit.components[1].drawable == 55)
  assert(cb('putOnJobClothes', 'police', civ).error == 'wearing')
  local off = cb('takeCivilianClothes')
  assert(off.ok and off.clothes.components[1].drawable == 5 and off.clothes.components[1].texture == 1)
  assert(ply.PlayerData.metadata.civilianClothes == nil)
  assert(cb('takeCivilianClothes').error == 'notWearing')
`));

test("saving the character while job clothes are worn stores the civilian clothes", () => run(`
  cb('saveJobOutfit', 'police', work)
  cb('putOnJobClothes', 'police', civ)
  local appearance = { model = 'mp_m_freemode_01', components = { { component_id = 11, drawable = 55, texture = 0 }, { component_id = 2, drawable = 3, texture = 0 } }, props = {} }
  ProtectCivilianClothes(1, appearance)
  assert(appearance.components[1].drawable == 5 and appearance.components[1].texture == 1)
  assert(appearance.components[2].drawable == 3) -- hair untouched
`));

test("the memory of civilian clothes ends at login", () => run(`
  cb('saveJobOutfit', 'police', work)
  cb('putOnJobClothes', 'police', civ)
  events["QBCore:Server:PlayerLoaded"](ply)
  assert(ply.PlayerData.metadata.civilianClothes == nil)
  assert(ply.PlayerData.metadata.jobOutfits.police) -- the job outfit itself is kept
`));
