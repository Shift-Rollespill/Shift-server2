import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import fengari from "fengari";

// server/server.lua outfit storage: 8 per character and model, own outfits only.
const source = readFileSync(new URL("../../server/server.lua", import.meta.url), "utf8");
const setup = `
local callbacks, events = {}, {}
local rows, nextId, codes = {}, 1, {}
local me = 'citizen1'
Config = { MaxOutfits = 8, OutfitCodeLength = 10, EnablePedMenu = false, EnableJobOutfitsCommand = false, NotifyOptions = {} }
json = { encode = function() return '{}' end, decode = function() return {} end }
lib = { callback = { register = function(name, fn) callbacks[name] = fn end }, addCommand = function() end, versionCheck = function() end, notify = function() end }
function RegisterNetEvent(name, fn) events[name] = fn end
RegisterServerEvent = RegisterNetEvent
function AddEventHandler(name, fn) events[name] = fn end
function _L(key) return key end
function GenerateNanoID() return 'CODE' .. nextId end
Framework = { GetPlayerID = function() return me end }
local function add(citizen, name, model) rows[nextId] = { id = nextId, citizenid = citizen, outfitname = name, model = model, components = '{}', props = '{}' } nextId = nextId + 1 return nextId - 1 end
Database = { PlayerOutfits = {
  GetAllByCitizenID = function(c) local out = {} for _, r in pairs(rows) do if r.citizenid == c then out[#out + 1] = r end end return out end,
  GetByID = function(id) return rows[id] end,
  GetByOutfit = function(name, c) for _, r in pairs(rows) do if r.citizenid == c and r.outfitname == name then return r end end end,
  GetByOutfitModel = function(name, c, m) for _, r in pairs(rows) do if r.citizenid == c and r.outfitname == name and r.model == m then return r end end end,
  CountByModel = function(c, m) local n = 0 for _, r in pairs(rows) do if r.citizenid == c and r.model == m then n = n + 1 end end return n end,
  Add = function(c, name, model) return add(c, name, model) end,
  Rename = function(id, c, name) if rows[id] and rows[id].citizenid == c then rows[id].outfitname = name return 1 end return 0 end,
  DeleteByID = function(id) rows[id] = nil end,
}, PlayerOutfitCodes = {
  GetByCode = function(code) return codes[code] end,
  GetByOutfitID = function(id) for _, c in pairs(codes) do if c.outfitid == id then return c end end end,
  Add = function(id, code) codes[code] = { outfitid = id, code = code } return 1 end,
  DeleteByOutfitID = function() end,
} }
local function cb(name, ...) return callbacks['illenium-appearance:server:' .. name](1, ...) end
local M = 'mp_m_freemode_01'
`;
function run(body) {
  const { lua, lauxlib, lualib, to_luastring, to_jsstring } = fengari;
  const state = lauxlib.luaL_newstate();
  lualib.luaL_openlibs(state);
  const status = lauxlib.luaL_dostring(state, to_luastring(setup + "\n" + source + "\n" + body));
  assert.equal(status, lua.LUA_OK, status === lua.LUA_OK ? "" : to_jsstring(lua.lua_tostring(state, -1)));
}

test("the 8th outfit saves, the 9th does not; another model has its own 8", () => run(`
  for i = 1, 8 do assert(cb('saveOutfitV5', 'A' .. i, M, {}, {}).ok) end
  assert(cb('saveOutfitV5', 'A9', M, {}, {}).error == 'full')
  assert(cb('saveOutfitV5', 'F1', 'mp_f_freemode_01', {}, {}).ok)
  assert(cb('saveOutfitV5', 'A1', 'mp_f_freemode_01', {}, {}).ok) -- same name, other model is allowed by the unique key
`));

test("names: trimmed, 1–50 characters, unique per model", () => run(`
  assert(cb('saveOutfitV5', '   ', M, {}, {}).error == 'name')
  assert(cb('saveOutfitV5', string.rep('x', 51), M, {}, {}).error == 'name')
  assert(cb('saveOutfitV5', '  Dress ', M, {}, {}).ok)
  assert(rows[1].outfitname == 'Dress')
  assert(cb('saveOutfitV5', 'Dress', M, {}, {}).error == 'duplicate')
`));

test("rename and delete only your own outfits", () => run(`
  local mine = add('citizen1', 'Mine', M)
  local theirs = add('citizen2', 'Theirs', M)
  assert(cb('renameOutfit', theirs, 'Hacked').error == 'owner')
  assert(rows[theirs].outfitname == 'Theirs')
  assert(cb('renameOutfit', mine, 'Renamed').ok and rows[mine].outfitname == 'Renamed')
  assert(cb('deleteOutfitV5', theirs).error == 'owner' and rows[theirs])
  events['illenium-appearance:server:deleteOutfit'](theirs) -- the old event is protected as well
  assert(rows[theirs])
  assert(cb('deleteOutfitV5', mine).ok and rows[mine] == nil)
`));

test("share codes only for own outfits; import respects the limit", () => run(`
  local theirs = add('citizen2', 'Party', M)
  assert(cb('generateOutfitCode', theirs) == nil)
  me = 'citizen2'
  local code = cb('generateOutfitCode', theirs)
  assert(code)
  me = 'citizen1'
  local ok, err = cb('importOutfitCode', nil, 'nope')
  assert(not ok and err == 'invalid')
  ok = cb('importOutfitCode', nil, code)
  assert(ok == true and cb('importOutfitCode', nil, code) == true) -- second copy gets a numbered name
  local names = {}
  for _, r in pairs(rows) do if r.citizenid == 'citizen1' then names[r.outfitname] = true end end
  assert(names['Party'] and names['Party 2'])
  for i = 1, 6 do add('citizen1', 'X' .. i, M) end
  ok, err = cb('importOutfitCode', nil, code)
  assert(not ok and err == 'full')
`));
