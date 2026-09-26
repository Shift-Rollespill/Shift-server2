# DUI-steder med cr-3dnui

`shift_bilkjop` bruker `cr-3dnui` som primær løsning. Skjermen beskrives med posisjon, retningen flaten peker, opp-retning og fysisk størrelse. Firepunktskalibrering er ikke nødvendig.

## Ny skjerm

Legg dette på den aktuelle laptopblokken i `Config.Laptops`:

```lua
interfaceMode = "cr3d",
dui = {
    id = "shift_bilkjop:politi",
    pos = vec3(-577.0472, -609.8070, 27.5257),
    normal = vec3(-0.5165, -0.8162, 0.2589),
    up = vec3(0.1487, 0.2123, 0.9658),
    width = 0.319,
    height = 0.194,
    resW = 1280,
    resH = 778,
    maxDistance = 3.0,
    faceCamera = true
},
```

- `pos`: midten av skjermflaten.
- `normal`: retningen skjermen peker mot.
- `up`: skjermens opp-retning. Bruk `vec3(0, 0, 1)` på en loddrett skjerm.
- `width` og `height`: størrelse i spillmeter.
- `faceCamera`: snur flaten automatisk dersom normalen vender feil vei.

Ressursen faller tilbake til vanlig NUI dersom `cr-3dnui` ikke kjører.

## Ingame-creator

Administratorer kan lage og justere skjermen direkte i spillet:

- `/duicreator shift_bilkjop:politi`: velg skjermflaten på en eksisterende prop.
- `/duiprop laptop`: opprett `prop_laptop_lester`, velg bilutsalg/jobb og plasser laptopen. Ingen flatekalibrering brukes.
- `/duilist`: vis lagrede plasseringer i F8-konsollen.
- `/duidelete shift_bilkjop:politi`: slett plasseringen.

Du kan også bruke ox_target på en prop og velge **Lag DUI på prop**. Sikt på selve glasset og trykk E. Piltastene flytter flaten, PageUp/PageDown endrer dybden, musehjulet endrer bredden, Shift + PageUp/PageDown endrer høyden, og F bytter mellom fin og grov justering. Enter lagrer.

Når `/duiprop` brukes, følger en gjennomsiktig forhåndsvisning siktepunktet. Musehjulet roterer propen, Shift + PageUp/PageDown finjusterer høyden, E bekrefter plasseringen og Esc avbryter.

## Teksturerstatning på Lester-laptopen

Politiets bilkjøp bruker samme verifiserte oppsett som `cr-3dnui_laptopdemo`: `CreateReplaceTexture` erstatter `prop_laptop_lester / prop_lester_screen` på `prop_laptop_lester` med bilkjøpets DUI. Det rendres ikke en løs flate over laptopen.

Det interne teksturnavnet må bekreftes i spillet. Åpne bilkjøpet og bruk `/duitexscan` i F8-konsollen. Kandidatene prøves automatisk; trykk E når UI-en vises på laptopen. Gjeldende kandidat og nummer vises som varsel og i F8, og valget lagres automatisk.

## Valgfrie fysiske proper

Verktøyene fra `tools.zip` ligger i `tools/` og kan bygge tablet- og kioskmodeller. De krever .NET 8 og PropBuilder-kildene som byggeskriptet etterspør. Legg ferdige `.ydr`, `.ytyp` og `.ytd`-filer i `stream/`.

Propene kan fortsatt brukes med `interfaceMode = "prop_dui"`, men dette er valgfritt. `cr3d` fungerer uten de spesialbygde propene.
