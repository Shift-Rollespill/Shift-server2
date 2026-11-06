# shift_dialog

Karakterer man snakker med: samtale, kjøp (crafting) og jobber for materialer.
Nicklas ved Nitelvasjøen er den første.

## Legge til en ny karakter

1. Kopier `characters/nicklas.lua` til `characters/<id>.lua` og bytt `Config.Characters.nicklas`
   til `Config.Characters.<id>`. Endre navn, sted, modell, koordinater, hva han lager (`recipes`),
   hvilke jobber han har (`jobs`) og hva han sier om dem (`jobPitches`, `lines`).
2. Kopier `web/characters/nicklas.js` til `web/characters/<id>.js` og bytt
   `window.Characters.nicklas` til `window.Characters.<id>`. Skriv om replikkene.
3. `ensure shift_dialog`.

`<id>` må være likt i begge filene (små bokstaver, ingen mellomrom).

## Jobbpunkter

Jobbene bruker skap/objekter som står på kartet. De merkes i spillet (admin):

- `/jobbpunkt kobber`, `/jobbpunkt fyrverkeri`, `/jobbpunkt elektronikk`: sikt på objektet og merk det
- `/jobbpunkt fjern`: sletter punktet nærmest deg (innen 3 m)
- `/jobbpunkt vis` og `/jobbpunkt skjul`: viser eller skjuler punktene rundt deg

Punktene lagres i `data/spots.json` og deles av alle karakterene.

## Items (ox_inventory)

`job_box` (eske i bagasjerommet), `copper_coil`, `firework_crate`, `circuit_board`.
