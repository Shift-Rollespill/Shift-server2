# cl-map – verktøy for kartfliser og kartdata

## Webkartskaperen (lage kartet + eksportere)
```
node tools/webserver.mjs        →  http://127.0.0.1:5202
```
- **Flere kart:** `data/kart/<id>.json` (velg øverst til venstre, «+» for nytt, blyant for nytt navn).
  «Bruk i spillet» skriver `data/aktivt.txt`; FiveM-serveren leser det aktive kartet på nytt innen
  5 sekunder og sender det til spillerne.
- **Oslo:** `python -I tools/lag_oslo.py` lager `data/kart/oslo.json` på nytt fra bunnen (overskriver).
- Steder (egne navn på GTA-soner, steder i steder), soner av/på, veier (klikk henter hele GTA-gaten,
  eller «Legg til alle GTA-gater»; nummer + skilt fra Wikimedia), punkter (Font Awesome eller eget
  ikon), **bilder** lagt på kartet (bredde i meter, rotasjon, synlighet).
- **Egne ikoner og bilder** lastes opp til `html/egne/`. I spillet trengs `refresh` + restart av
  cl-map før nye filer i `html/egne` kan vises (FiveM sender bare filer som fantes ved oppstart).
- «Kartsider» lager nye shift_kart-sider av kartet som er valgt (`eksporter_shift_kart.py`) i
  `eksport/shift_kart_ny` + `eksport/shift_kart_ny.zip`. Dagens shift_kart endres aldri.

Ingenting her lastes av FiveM. Skriptene lager filene i `html/tiles` og `html/data`.

## Fliser (Apple-atlas, lyst og mørkt)
1. Last ned kildeflisene fra Rockstar (≈ 90 MB, zoom 0–7):
   ```
   STYLE=print python -I fetch_all.py <kilde>/print 7
   STYLE=game  python -I fetch_all.py <kilde>/game 7
   ```
2. Fargelegg (≈ 20 min per tema på hele z7):
   ```
   python -I recolor3.py <kilde>/print <kilde>/game ../html/tiles dark
   python -I recolor3.py <kilde>/print <kilde>/game ../html/tiles light
   ```
   Lyst tema = Rockstar sine originalfliser (urørt JPEG). Mørkt tema fargelegges med `palette.json`
   (ankre med «snap» til faste farger, vanndybde, T-bane/tog beholdt). Fliser som er helt dekkende
   lagres som .jpg, kystfliser med gjennomsiktighet som .webp (lista i `tiles/<tema>/kant.json`).
   Fargene styres av `palette.json` (kildefarge → lys/mørk). Samme palett ligger i Figma-fila
   «cl-map – Atlas (Apple-stil)» (O4UNCLvqXrU2eXPc51D1W3), siden «Palett v2 – lys og mørk».
   Rene havfliser skrives ikke; kartet bruker da `tiles/<tema>/hav.webp`.

## Data for kartskaperen
- `bygg_soner.py zones.json ../html/data/gtasoner.json` – GTA-soner (kode, navn, bokser) fra
  DurtyFree/gta-v-data-dumps `zones.json`.
- `bygg_veier.py nodes.json ../html/data/veier.json` – gatelinjer per GTA-gatenavn fra samme
  repo sin `nodes.zip` (path nodes). Navnløse noder i kryss får naboens navn.
- `html/data/fa-ikoner.json` – navnene på Font Awesome 6.5.2 Free solid-ikoner (ikonvelgeren).

## Kontroll
- `stitch.py <mappe> <z> <x0> <y0> <n> <ut.png>` setter sammen n×n fliser.
- `skjermbilde.mjs <ut.png> <url> [ventMs] [js]` tar skjermbilde i Edge (1440×900). Kjør
  `python -m http.server` i `html/` og åpne `index.html?demo=dark&x=250&y=-850&z=5.5&skaper=1`.
