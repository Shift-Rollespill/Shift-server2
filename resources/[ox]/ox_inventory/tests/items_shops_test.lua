-- ox_inventory data-test (kjøres uten FiveM).
-- Bruk:  lua items_shops_test.lua [ox_inventory-rot] [--strict-images] [--list-missing-images]
--   rot er standard mappen over tests/ (denne filens plassering).
-- Feiler (exit 1) hvis:
--   * en butikk (data/shops.lua) selger et item/våpen/ammo som ikke er definert
--   * en crafting-oppskrift lager eller krever et udefinert item
--   * to definisjoner i data/items.lua har samme nøkkel (siste vinner, ofte en glipp)
--   * et item mangler label, eller weight/stack/close har feil type
--   * et våpen peker på ammoname som ikke finnes i Ammo
--   * et butikk-item mangler bilde (kun med --strict-images)
-- Advarsler (feiler ikke): dupliserte linjer i samme butikk, butikklinje uten pris, items uten bilde.
local BS = string.char(92)
local script = (arg and arg[0] or ''):gsub(BS, '/')
local dir = script:match('^(.*)/[^/]*$') or '.'
local flags, positional = {}, {}
for _, a in ipairs(arg or {}) do
  if a:sub(1, 2) == '--' then flags[a] = true else positional[#positional + 1] = a end
end
local root = (positional[1] or (dir .. '/..')):gsub(BS, '/')
root = root:gsub('/$', '')

local function readfile(p)
  local f = io.open(p, 'rb')
  if not f then error('finner ikke ' .. p) end
  local s = f:read('a'); f:close(); return s
end

-- ---------- last data-filene i en FiveM-lignende sandkasse ----------
local dummy
dummy = setmetatable({}, { __index = function() return dummy end, __call = function() return dummy end, __concat = function() return '' end })
local env, cache = nil, {}
local function libload(mod)
  if cache[mod] ~= nil then return cache[mod] end
  local f = io.open(root .. '/' .. mod:gsub('%.', '/') .. '.lua', 'rb')
  if not f then return nil end
  local src = f:read('a'); f:close()
  src = src:gsub('`([^`]*)`', '"%1"') -- FiveM-hash-literal -> streng
  local chunk, err = load(src, '@' .. mod, 't', env)
  if not chunk then error(err) end
  local r = chunk(); cache[mod] = r; return r
end
local function vec(...) return { ... } end
env = setmetatable({
  lib = { load = libload, table = {} }, shared = setmetatable({}, { __index = function() return dummy end }),
  vec3 = vec, vector3 = vec, vec2 = vec, vector2 = vec, vec4 = vec, vector4 = vec, joaat = function() return 0 end,
  require = function(m) return libload(m) end, GetCurrentResourceName = function() return 'ox_inventory' end,
  print = print, pairs = pairs, ipairs = ipairs, type = type, tostring = tostring, tonumber = tonumber,
  table = table, string = string, math = math, setmetatable = setmetatable, select = select, next = next, pcall = pcall, error = error,
}, { __index = function() return dummy end })

local weapons, items = libload('data.weapons'), libload('data.items')
local magazines = libload('modules.magazines.shared')
local shops, crafting = libload('data.shops'), libload('data.crafting')

local problems, warnings = 0, 0
local function bad(fmt, ...) problems = problems + 1; print(('FEIL: ' .. fmt):format(...)) end
local function warn(fmt, ...) warnings = warnings + 1; print(('ADVARSEL: ' .. fmt):format(...)) end

-- ---------- hva er definert ----------
local defined, image = {}, {}
local function def(name, kind, img) defined[name] = kind; image[name] = img end
for _, sect in ipairs({ 'Weapons', 'Components', 'Ammo', 'Tints' }) do
  for k, v in pairs(weapons[sect] or {}) do def(k, sect, v.client and v.client.image or (k .. '.png')) end
end
for k, v in pairs(items) do def(k, 'item', type(v) == 'table' and v.client and v.client.image or (k .. '.png')) end
for k, v in pairs(magazines.magazines) do def(k, 'magazine', v.image) end
for k, v in pairs(magazines.boxes) do def(k, 'ammobox', v.image) end
def('money', 'item', 'money.png'); def('cash', 'item', 'money.png')

-- ---------- dupliserte nøkler i items.lua (tekst-skanning, siste definisjon vinner i Lua) ----------
local function topLevelKeys(src, targetDepth)
  local keys, order, depth, i, line, n = {}, {}, 0, 1, 1, #src
  local function add(k, l)
    if not keys[k] then keys[k] = {}; order[#order + 1] = k end
    table.insert(keys[k], l)
  end
  while i <= n do
    local c = src:sub(i, i)
    if c == '\n' then
      line = line + 1; i = i + 1
    elseif src:sub(i, i + 3) == '--[[' then
      local e = src:find(']]', i, true) or n
      for _ in src:sub(i, e):gmatch('\n') do line = line + 1 end
      i = e + 2
    elseif src:sub(i, i + 1) == '--' then
      i = src:find('\n', i, true) or (n + 1)
    elseif c == "'" or c == '"' or c == '`' then
      local j = i + 1
      while j <= n and src:sub(j, j) ~= c do
        if src:sub(j, j) == BS then j = j + 1 end
        if src:sub(j, j) == '\n' then line = line + 1 end
        j = j + 1
      end
      if depth == targetDepth then
        local before, after = src:sub(math.max(1, i - 3), i - 1), src:sub(j + 1, j + 10)
        if before:match('%[%s*$') and after:match('^%s*%]%s*=') then add(src:sub(i + 1, j - 1), line) end
      end
      i = j + 1
    elseif depth == targetDepth and c:match('[%a_]') and not src:sub(i - 1, i - 1):match('[%w_%.%]\'"]') then
      local word = src:match('^[%a_][%w_]*', i)
      if src:match('^[ \t]*=[^=]', i + #word) then add(word, line) end
      i = i + #word
    else
      if c == '{' then depth = depth + 1 elseif c == '}' then depth = depth - 1 end
      i = i + 1
    end
  end
  return keys, order
end
local keys, order = topLevelKeys(readfile(root .. '/data/items.lua'), 1)
for _, k in ipairs(order) do
  if #keys[k] > 1 then bad('items.lua definerer "%s" flere ganger (linje %s) - siste vinner', k, table.concat(keys[k], ', ')) end
end

-- ---------- items: label/weight/typer ----------
for name, it in pairs(items) do
  if type(it) ~= 'table' then
    bad('item %s er ikke en tabell', name)
  else
    if type(it.label) ~= 'string' or it.label == '' then bad('item %s mangler label', name) end
    if it.weight == nil then
      warn('item %s mangler weight (blir 0)', name)
    elseif type(it.weight) ~= 'number' or it.weight < 0 then
      bad('item %s har ugyldig weight', name)
    end
    if it.stack ~= nil and type(it.stack) ~= 'boolean' then bad('item %s: stack må være boolean', name) end
    if it.close ~= nil and type(it.close) ~= 'boolean' then bad('item %s: close må være boolean', name) end
    local c = it.client
    if c then
      if c.usetime ~= nil and type(c.usetime) ~= 'number' then bad('item %s: client.usetime må være tall', name) end
      if c.status then
        for sk, sv in pairs(c.status) do
          if type(sk) ~= 'string' or type(sv) ~= 'number' then bad('item %s: client.status.%s ugyldig', name, tostring(sk)) end
        end
      end
      if c.anim and not (c.anim.scenario or (c.anim.dict and c.anim.clip)) then bad('item %s: client.anim mangler dict/clip', name) end
      local p = c.prop
      if p and not (p.model or (p[1] and p[1].model)) then bad('item %s: client.prop mangler model', name) end
    end
  end
end
for name, w in pairs(weapons.Weapons or {}) do
  if w.ammoname and not (weapons.Ammo or {})[w.ammoname] then
    bad('våpen %s peker på ammoname "%s" som ikke finnes i Ammo', name, w.ammoname)
  end
end

-- ---------- butikker ----------
local shopNames = {}
for k in pairs(shops) do shopNames[#shopNames + 1] = k end
table.sort(shopNames)
local shopCount, lineCount, shopItems = 0, 0, {}
for _, sn in ipairs(shopNames) do
  local shop = shops[sn]; shopCount = shopCount + 1
  local seen = {}
  for i, it in ipairs(shop.inventory or {}) do
    lineCount = lineCount + 1
    if not it.name then
      bad('butikk %s linje %d har ikke name', sn, i)
    else
      shopItems[it.name] = sn
      if not defined[it.name] then bad('butikk %s selger udefinert item "%s"', sn, it.name) end
      local sig = it.name .. '|' .. tostring(it.metadata and (it.metadata.type or it.metadata.description) or '')
      if seen[sig] then
        warn('butikk %s har "%s" flere ganger (linje %d og %d)', sn, it.name, seen[sig], i)
      else
        seen[sig] = i
      end
      if it.price == nil and not it.currency then
        warn('butikk %s: %s har ingen price', sn, it.name)
      elseif it.price and (type(it.price) ~= 'number' or it.price < 0) then
        bad('butikk %s: %s har ugyldig price', sn, it.name)
      end
    end
  end
end

-- ---------- crafting ----------
local craftCount = 0
for bi, bench in ipairs(crafting) do
  for _, it in ipairs(bench.items or {}) do
    craftCount = craftCount + 1
    if not defined[it.name] then bad('crafting %s lager udefinert item "%s"', tostring(bench.name or bi), tostring(it.name)) end
    for ing in pairs(it.ingredients or {}) do
      if not defined[ing] then bad('crafting %s krever udefinert ingrediens "%s"', tostring(bench.name or bi), tostring(ing)) end
    end
  end
end

-- ---------- bilder (kun advarsel, med mindre --strict-images) ----------
local function listdir(path)
  local p = io.popen('dir /b "' .. path:gsub('/', BS) .. '" 2>nul')
  local t = {}
  if p then
    for l in p:lines() do t[l] = true end
    p:close()
  end
  return t
end
local files = listdir(root .. '/web/images')
local missing, missingShop = {}, {}
if next(files) ~= nil then
  for name, img in pairs(image) do
    if img and not img:match('^%a+://') and not files[img] and name ~= 'money' and name ~= 'cash' then
      missing[#missing + 1] = name
      if shopItems[name] then
        missingShop[#missingShop + 1] = name
        if flags['--strict-images'] then bad('butikk-item "%s" mangler bilde %s', name, img) end
      end
    end
  end
  table.sort(missing); table.sort(missingShop)
  if #missingShop > 0 and not flags['--strict-images'] then
    warn('%d butikk-items uten bilde: %s', #missingShop, table.concat(missingShop, ', '))
  end
  if flags['--list-missing-images'] then print('Items uten bilde (' .. #missing .. '): ' .. table.concat(missing, ', ')) end
else
  print('(hopper over bildesjekk: fant ikke web/images eller "dir" er ikke tilgjengelig)')
end

local n = 0
for _ in pairs(defined) do n = n + 1 end
print(('Rot: %s'):format(root))
print(('Definerte navn: %d | butikker: %d (%d linjer) | crafting-oppskrifter: %d | items uten bilde: %d | advarsler: %d | FEIL: %d')
  :format(n, shopCount, lineCount, craftCount, #missing, warnings, problems))
os.exit(problems == 0 and 0 or 1)
