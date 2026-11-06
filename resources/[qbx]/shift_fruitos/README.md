# shift_fruitos

Et Mac-inspirert skrivebord («FruitOS») på laptop- og PC-skjermer i verden.
Skjermen på propen viser en DUI ved teksturbytte (AddReplaceTexture).

## Ytelse

- Skrivebordet (DUI) finnes bare mens maskinen er i bruk: hos den som bruker den, og hos
  spillere som står helt ved siden av (`Config.MirrorDistance`, 3 m; ut igjen ved +1 m).
  Tilskuerne får skjermen i lavere oppløsning (`Config.MirrorScale`), ser bare én maskin om
  gangen, og eieren sender mus/taster/vinduer bare når noen faktisk ser på. I tilskuerens
  kopi gjør ingenting noe ekte (NUI-kall svarer tomt); apper sender data med
  `SendAppMessage(app, melding, bareTilskuere)` og lytter på `shift_fruitos:mirrorJoin`
  for å sende tilstanden sin på nytt når noen kommer bort. Spill vises med «Spilles av den
  som sitter ved maskinen», sjefsmenyen er skjult.
- Egne props har en «_on»-kopi (`activeModel`, i `shift_props/stream/fruitos`) med egen
  teksturordbok. Maskinen som brukes byttes til kopien, så skrivebordet bare vises på den
  ene skjermen. GTA-props uten kopi (laptopen, infotabletten) får skrivebordet lagt på
  først når kameraet er framme.
- Ingen tråd kjører hver frame uten en åpen økt. ox_target får «Bruk» først
  når man står ved maskinen (ingen `canInteract` som ox_target må kalle hele tiden).
- Props settes ut nærmest først, én per frame (`Config.SpawnDistance`), og props andre
  scripts setter ut skjules bare innen 80 m.

## Tilgang

Alle spillere kan bruke alle maskiner og ser alle appene på dem. `job` på maskinoppsettet
sier hvem som jobber der: de kommer rett inn i appene. Alle andre får en innloggingsside
som aldri godtar brukernavn/passord, og appen lastes aldri for dem. Mappene vises bare
for de som jobber der. `public = true` på en app slipper alle inn; `job` på appen gir
den et eget krav. `PlayerHasApp` på serveren sjekker det samme, så apper som bruker den
(bilkjøp, Svartverkstedet) er sikret også på serveren.

## Spill

Spill-appen er et arkadebibliotek (`html/apps/arcade`): Shaft Dodger, Dong, Stack,
Snake og 2048, med toppliste (topp 10) per spill i `shift_fruitos_scores`. Nye spill
legges til i `games.js` og i `validGames` i `server/main.lua`. Esc går tilbake til
spillene i stedet for å gå fra maskinen (`FruitOS.captureEscape(true)`).

## Maskiner

Admin-kommandoer (ACE `command.fruitos`, eller alle når `Config.RequireAdmin = false`):

- `/fruitos plasser`: velg prop og maskinoppsett, plasser med musen (scroll roterer,
  Shift+scroll justerer høyde), E lagrer.
- `/fruitos erstatt`: sikt på en prop som står i verden (også faste MLO-props), velg
  FruitOS-prop og oppsett. Den nye propen får nøyaktig originalens koordinater (scroll
  roterer), E bytter ut og originalen skjules for alle.
- Props i veien: under plassering/erstatting/flytting merkes små props som står inne i
  den nye maskinens boks (tastatur, mus, kopper, papir) rødt, og de skjules sammen med
  maskinen. `G` slår det av/på. Store ting (bord, vegger, over 1,2 m) tas aldri med.
- `/fruitos erstattalle`: som erstatt, men når du trykker E byttes også alle andre
  props av samme modell innen `Config.ReplaceAllRange` (80 m) ut, med samme prop,
  oppsett og rotasjon i forhold til originalen. Brukt til PC-skjermene
  (`sm_op_prop_pc_monitor_01`) i NoPixel 4-stasjonen.
- `Config.ReplaceOverlays`: skjermbilder som ligger i en egen modell for hele rommet
  skjules når en prop byttes ut. (De fem i NoPixel 4-stasjonen er fjernet for alle med /fjernprop-tabellen.)
- `mirror = false` på en prop: ingen speiling, ingen andre ser skjermen.
- `/fruitos angre`: sikt på en maskin som erstattet en prop; maskinen slettes og
  originalen og props som stod i veien kommer tilbake.
- `/fruitos flytt` / `/fruitos slett`: sikt på maskinen og trykk E.
- `/fjernprop`: sikt på en prop i verden (rødt omriss) og trykk E, så fjernes den for
  alle (lagres i `shift_fruitos_removed`). `/fjernprop angre` henter tilbake den
  nærmeste fjernede propen innen 10 m.
- Faste MLO-props som spillet ikke lar deg sikte på, finnes likevel av `/fjernprop`
  når de er innenfor siktesonen (`Config.AimRadius`), med navnet vist over propen.
  Listen ligger i `data/mlo_props.json` (bare på serveren). Bygg den på nytt etter at
  nye MLO-er er lagt inn: `python resources/[qbx]/shift_fruitos/tools/build_mlo_index.py`
  (krypterte/escrow-ytyp hoppes over).
- `/fjernprop modell <navn> [radius]`: reserve for props som ikke står i listen. Sikt
  på stedet og trykk E; alle kopier av modellen innenfor radiusen (standard 1 m) skjules.
- ox_target på maskinen har bare «Bruk». Bruker noen andre den, får man en ox_lib-varsling i stedet.
- Maskinoppsett (`Config.Machines`) bestemmer jobbkrav, hvilke apper maskinen har og
  hvilke faste mapper/dokumenter som ligger på skrivebordet. `autostart = { id, fullscreen }`
  på oppsettet åpner en app når maskinen tas i bruk (går foran propens `autostart`).
- Bilutleie: plasser «Infotablett (Pillbox)» med oppsettet «Bilutleie». Tabletten åpner
  utleie-appen (shift_bilutleie) i fullskjerm, og alle spillere kan bruke den.
- Finder, Spill (Slange, 2048) og Søppel finnes på alle maskiner.

## Props

`Config.Props` peker på modell, teksturordbok (`txd`) og skjermtekstur (`txn`).
Skjermteksturen må kunne erstattes; for egne props fra Blender: legg skjermteksturen
i en egen `.ytd`. Teksturbytte gjelder alle kopier av samme modell samtidig.

Egne props ligger i `shift_props/stream/fruitos/` (.ydr/.yft, .ytd og .ytyp; .ytyp-en
både i `files` og som `data_file 'DLC_ITYP_REQUEST'` i shift_props sitt fxmanifest).
De ligger utenfor shift_fruitos så modellene ikke forsvinner når den restartes. Etter
at en ny prop er lagt inn, må spillerne koble til på nytt.

## Lage en app

En app er en HTML-side i din egen ressurs som vises i et vindu. Registrer den på klienten:

```lua
local function register()
    if GetResourceState('shift_fruitos') ~= 'started' then return end
    exports.shift_fruitos:RegisterApp({
        id = 'chop',
        label = 'Chop',
        icon = 'car',                    -- innebygd ikon eller nui://-bilde
        color = { '#2a4d8f', '#10244f' },
        url = ('nui://%s/html/chop.html'):format(GetCurrentResourceName()),
        width = 880, height = 480,       -- vinduets størrelse når det åpnes
        designWidth = nil, designHeight = nil, -- valgfritt: størrelsen appen er laget for (standard = width/height)
        jobs = nil                       -- valgfritt: skjul ikonet for andre jobber
    })
end
AddEventHandler('shift_fruitos:ready', register)
CreateThread(function() Wait(1000) register() end)
```

Legg så appen til på ønskede maskinoppsett i `shift_fruitos/config.lua`
(`apps = { 'chop' }` eller `{ id = 'chop', params = { område = 'nord' } }`).

I HTML-en:

```html
<script src="nui://shift_fruitos/html/sdk/fruitos-app.js"></script>
```

- `FruitOS.params` – parametre fra maskinoppsettet.
- `FruitOS.mirror` – alltid `false` (beholdt for eldre apper).
- `FruitOS.close()` – lukk vinduet. Tema settes på `html[data-theme]`.
- Skalering: SDK-en zoomer appen så designstørrelsen fyller vinduet (tekst og alt blir
  større i fullskjerm, mindre i små vinduer). `FruitOS.zoom` gir faktoren, og hendelsen
  `fruitos:zoom` på `document` kommer når den endres. Apper som skalerer seg selv setter
  `<html data-fruitos-scale="self">`. Alle vinduer åpner som vanlige vinduer.
- Tastatur kommer inn automatisk (tekstfelt eller `keydown` på `document`).

Hent data med vanlige `fetch('https://<din-ressurs>/…')` + `RegisterNUICallback`.
Send data fra Lua til appen:

```lua
exports.shift_fruitos:SendAppMessage('chop', { action = 'orders', payload = orders })
```

Hendelser på klienten: `shift_fruitos:appOpened (appId, params, machineId, profile)`,
`shift_fruitos:appClosed (appId, machineId)`, `shift_fruitos:opened`, `shift_fruitos:closed`.

**Sikkerhet:** alt appen gjør må sjekkes på serveren. Ikonfiltrering på klienten er
bare kosmetikk.
