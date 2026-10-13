# Tilbakerulling av v5 (karakterskaper, hint, garderober, jobbantrekk)

Kjør fra roten av serveren (`Shift-server2`). Stopp eller restart ressursene etterpå
i rekkefølgen nederst.

## 1. illenium-appearance

Gammel versjon ligger i den lokale git-taggen `illenium-appearance-v4-react`.

```bash
git checkout illenium-appearance-v4-react -- "resources/[standalone]/illenium-appearance"
git clean -fd -- "resources/[standalone]/illenium-appearance"
```

`git clean -fd` fjerner bare nye, usporede filer i ressursen (for eksempel
`client/hints.lua`, `client/wardrobes.lua`, `server/wardrobes.lua`, `DESIGN.md`,
denne filen). Ignorerte filer som `web/node_modules` blir liggende.

## 2. shift_police, sander-test

Disse var uendret i git før v5, så HEAD er den gamle versjonen. (shift_properties er ikke endret: dens property.lua lastes ikke.)

```bash
git checkout HEAD -- "resources/[qbx]/shift_police/data/locker_rooms.lua" "resources/[sanders-ting]/sander-test/client/extra.lua"
```

## 3. wasabi_ambulance (filen er ikke i git)

`resources/[qbx]/wasabi_ambulance/game/client/shift_hospitals.lua` er ikke sporet i git.
Sett inn igjen disse tre linjene rett etter blokken som lager «Åpne sykehuslager»
(`shift_storage_`), altså før `for index, bed in ipairs(data.beds) do`:

```lua
        zones[#zones + 1] = exports.ox_target:addSphereZone({ coords = coords(data.wardrobe.coords), radius = 1.0,
            options = { { name = 'shift_wardrobe_' .. id, label = 'Åpne garderobe', icon = 'fa-solid fa-shirt',
                groups = { ambulance = 0 }, canInteract = medic, onSelect = function() openOutfits(id) end } } })
```

## 3b. server.cfg (norske varsler)

Linje 82 ble endret fra `setr illenium-appearance:locale "en"` til `"nb"`. Sett den tilbake til `"en"` (den gamle versjonen har ingen `locales/nb.lua`; uten filen faller den tilbake til engelsk uansett).

## 4. Data

Ingen tabeller er endret. v5 skriver bare to nøkler i `players.metadata`
(`jobOutfits` og `civilianClothes`) og vanlige rader i `player_outfits`. Den gamle
versjonen leser ikke metadata-nøklene, så de kan bli liggende.

## 5. Restart

```text
restart illenium-appearance
restart shift_police
restart wasabi_ambulance
restart sander-test
```

Eller restart hele serveren.
