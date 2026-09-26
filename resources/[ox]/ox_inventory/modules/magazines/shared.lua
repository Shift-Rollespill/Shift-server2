local config = lib.load('data.magazines')
local weapons = lib.load('data.weapons')
local M = { config = config, weapons = {}, magazines = {}, boxes = {} }

for name, spec in pairs(config.weapons) do
    local weapon = weapons.Weapons[name]
    if weapon and weapon.ammoname then
        local id = 'magazine_' .. name:gsub('WEAPON_', ''):lower()
        local noun = spec[2] == 'speedloader' and 'Hurtiglader' or 'Magasin'
        local data = {
            name = id, weapon = name, ammo = weapon.ammoname, capacity = spec[1],
            kind = spec[2], label = ('%s: %s (%d)'):format(noun, weapon.label:gsub('%s+$', ''), spec[1]),
            weight = spec[2] == 'rifle' and 180 or 100,
            image = spec[2] == 'rifle' and 'at_clip_extended2.png' or 'at_clip_extended.png',
        }
        M.weapons[name] = data
        M.magazines[id] = data
    end
end

-- Only create boxes for ammunition used by enabled weapons, including fixed-magazine shotguns.
for _, weapon in pairs(weapons.Weapons) do
    local ammo = weapon.ammoname and weapons.Ammo[weapon.ammoname]
    if ammo then
        M.boxes['box_' .. weapon.ammoname] = {
            ammo = weapon.ammoname, label = ('Ammunisjonsboks: %s (35)'):format(ammo.label),
            weight = (ammo.weight or 0) * config.boxCount + 30,
            image = 'ammo_box_35.png',
        }
    end
end

function M.metadata(name, metadata)
    local def = M.magazines[name]
    if def then
        metadata.ammo = math.max(0, math.floor(tonumber(metadata.ammo) or 0))
        metadata.capacity = def.capacity
        metadata.ammoName = def.ammo
    end
    return metadata
end

return M
