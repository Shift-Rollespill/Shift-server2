# Ytelsesrapport Shift RP – 2026-10-19

Runde 4. Rundene 1–3 (10.–12.10.) gikk gjennom klientløkker i HUD, sirene, multikarakter, digitalden m.fl. Disse er ikke gjentatt her. Hvert punkt er merket **målt**, **sannsynlig** eller **utestet**.

## 1. Omfang

| | Antall |
|---|---:|
| Ressurser kartlagt (alle fxmanifest under `resources/`) | 237 |
| Startes av server.cfg | 209 |
| … av dem escrow (.fxap) | 68 |
| … med åpen kildekode | 141 (≈285 000 Lua-linjer) |
| Analysert med loggbaseline (alle som skriver til fxserver.log) | 209 |
| Serverside mønsterskanning (løkker, SQL i løkker, broadcast) | 141 |
| Teksturskanning (alle .ytd under `stream/` i startede ressurser) | 100 ressurser, ~10 000 ytd |
| Endret | 1 (shift_fruitos, **kun i dev**) |

Disse kunne ikke analyseres internt, fordi de er escrow-beskyttet (bare config og logger): blant annet WaveShield, luxu_admin, rahe-*, jg-*, shift_garages (jg-advancedgarages), 17mov_*, cfx-mxc-*, kiiya_*, clx_*. Full liste står i `out/inventory.md` (kolonnen Kilde).

## 2. Baseline (målt, fxserver.log 15.–19.10.)

| | Prod (45 oppstarter) | Dev (16 oppstarter) |
|---|---:|---:|
| Server-hitch per oppstart | 5 764 ms | 1 096 ms |
| Største oppstarts-hitch | 9 083 ms | 1 159 ms |
| Server-hitches under drift | 929 stk / 485 s | 9 stk / 1,7 s |
| … av dem uz_AutoShot | 881 stk / 470 s | 0 |

- Resten av drift-hitchene på prod er ~45 stk på 150–550 ms, spredt uten et tydelig mønster.
- Alle trege SQL-spørringer (`luxu_admin` 9 s, `shift_banking` 6 s, `shift_payment` 0,3–1,5 s, `lb-tablet` 0,3 s) skjer **under oppstart**, i kø bak oppstarts-hitchen. Under drift er det bare én: `shift_license_points`, 496 ms, én gang.
- Prod og dev har nesten like ressurser. Den viktigste forskjellen er ekte WaveShield på prod, mot et tomt skall på dev. Hitchen på ~3,9 s ved hver oppstart på prod kommer rett før WaveShield sine første logglinjer.

Kommandoer: `fxopt.py logs` → `out/baseline-prod.json`, `out/baseline-dev.json`.

## 3. Funn, prioritert

### [P1] Klesteksturer er ukomprimerte og for store – **målt**
- `fxopt.py textures` finner totalt **1 648 ukomprimerte teksturer (A8R8G8B8)** og **2 184 over 2048 px** i streamede ressurser.
- `Shift_klear`: 571 ukomprimert, 569 >2048. Eksempel: `LegplateGLOCK` 4096×2048 A8R8G8B8 ≈ 43 MiB.
- `shift_klear2`: 546 ukomprimert, 1 500 >2048.
- FXServer advarer selv om 687 overdimensjonerte assets, ~24,7 GiB til sammen. `Shift_klear` alene står for 317 av dem (90 på 64 MiB og 217 på 32 MiB).
- Effekt: alle klienter i nærheten må strømme klærne til den som bærer dem. Dette passer med teksturtap-saken, der den fastlåste køen inneholdt andre spilleres klær. Sammenhengen er **sannsynlig, ikke bevist**.
- Forslag: konverter til BC3/DXT5 (BC1 der det ikke er alfa) med maks 2048 px, på en kopi, og test på dev. Hvis alt var lastet samtidig, ville det spare ~24 GiB. Per spiller er det mye mindre, men fortsatt 20–40 MiB per plagg.
- Risiko: visuelt (litt mykere detaljer). **Ikke gjort, krever ditt ja.** Liste per tekstur: `out/textures.json`.

### [P1] uz_AutoShot frøs servertråden – **målt**, ikke aktivt nå
- 17.10.: 888 bilder, median 523 ms hitch hver, ~7,8 minutter frys totalt. PNG-behandlingen (pngjs, chroma key, resize) kjører synkront på servertråden.
- Ressursen er flyttet ut av prod (ligger på skrivebordet). `ensure uz_AutoShot` står fortsatt i server.cfg og gir `Couldn't find resource uz_AutoShot` ved hver oppstart. Det er ufarlig.
- Forslag: kjør fotobatcher bare på dev. Alternativet er å flytte behandlingen til en Node worker_thread, men det er tredjepartskode og kan bare testes med en batch i spillet. Ikke gjort.

### [P2] shift_fruitos lastet MLO-indeksen ved hver oppstart – **målt, endret i dev**
- `data/mlo_props.json` (2,6 MB, ~53 000 props) ble dekodet og lagt i rutenett ved hver start og restart, men brukes bare av admin-kommandoen `/fjernprop`.
- Målt i FXServer med en midlertidig måleressurs på dev (5 kjøringer): **58–63 ms CPU** (json.decode 31–34 ms, rutenett 25–27 ms) og **~23 MB Lua-minne**.
- Endring: lat lasting, slik at indeksen bygges ved første `shift_fruitos:mloPropsNear`-kall (bare admin).
- Resultat: dev-oppstart viser ikke lenger `MLO-props lastet`, og det kom ingen SCRIPT ERROR (3 oppstarter). Første oppstarts-hitch var 1 221 / 1 010 / 1 011 ms mot 1 047–1 159 ms før. Det er **innenfor støyen**, fordi første tikk samler alle ressursers oppstart.
- Rettelse til egen hypotese: hitchen på ~300 ms ved fruitos-restart på prod er i hovedsak generell oppstartskostnad for ressursen (WaveShield-include osv.), ikke disse dataene.

### [P2, dataintegritet] shift_nav slår sammen dupliserte bedriftskontoer uten transaksjon – **utestet**
- `resources/[qbx]/shift_nav/server.lua` ~linje 148–172: saldo legges til hovedkontoen, transaksjoner flyttes og duplikatet nullstilles i fire separate `update.await`. Krasjer serveren midt i, kan saldoen telles dobbelt.
- Bare dokumentert, ikke endret (økonomikode).

### [P3] WaveShield er det meste av oppstarts-hitchen på prod – **sannsynlig**
- ~4,7 s ekstra per oppstart mot dev. Rammer bare oppstart, når spillerne uansett er kastet ut. Ikke endret (anticheat-beslutning).

### [P3] Oppstartsspørringer – **målt, ikke endret**
- `shift_payment` kjører én `COUNT(*)` per bedrift ved oppstart. Det kunne vært én `GROUP BY`, men de er trege bare fordi de står i kø bak oppstarts-hitchen. Gevinsten er liten.
- Indekser er **ikke** foreslått på gjetting. Kjør `db-indeksrapport.sql` (se punkt 6).

### Avkreftede hypoteser (ingen endring)
- **shift_streamdebug**: hitch på ~530 ms rett etter `hendelse fra …` (7 stk). Målt: `save()` (json.encode 356 KB + SaveResourceFile) koster 3–4 ms. Hitchen skyldes noe annet som skjer samtidig, sannsynligvis det samme som utløser hendelsen hos klienten.
- **rahe-boosting**: står ofte foran hitches i loggen, men generatoren går hvert 15. minutt og er den vanligste logglinjen. Escrow.
- Serverside `while`-løkker: de korte er vent-til-løkker (waitFor, spawnmanager) eller algoritmer, ikke tunge tråder.
- Nyere Shift-ressurser (shift_telefon, shift_dutygps, shift_streamdebug, shift_minibankran, shift_fruitos, shift_chop, shift_resepsjon): løkker med `Wait(0)` er tilstandsstyrte (sover 500 ms når ingenting skal tegnes).

## 4. Kodeendringer

| Fil | Hvor | Diff | Backup |
|---|---|---|---|
| `resources/[qbx]/shift_fruitos/server/main.lua` | **dev** (`C:\Shift\dev`) | +9 / −2 linjer | `C:\Shift\backup\fxopt-2026-10-19\dev\shift_fruitos-server-main.lua` |
| Samme endring for prod | **brukt 2026-10-19 etter ditt ja** (går live ved neste restart) | patch | `tools/fivem-optimizer/patcher/shift_fruitos-lat-mlo-indeks.patch` (`git apply --check` OK mot prod sin nyere fil) |

Git-tilstand ved start: `C:\Shift\backup\fxopt-2026-10-19\git-tilstand.txt`.

## 5. Tester som faktisk er kjørt
- Lua 5.4-harness, gammel mot ny MLO-seksjon: dev-versjonen og prod-versjonen (med `range`/modellfilter), 600 posisjoner hver, **0 avvik**. Oppstart: json.decode 1 → 0. Ikke-admin trigger ikke lasting.
- `luac -p` på dev-filen og på prod-varianten: OK.
- Dev-server startet 3 ganger med endringen: ingen SCRIPT ERROR, ingen MLO-lasting ved oppstart.
- 2 midlertidige måleressurser på dev (slettet etterpå).
- **Ikke testet i spillet:** `/fjernprop`, `/fruitos erstatt` og `/fruitos erstattalle` som admin etter endringen.

## 6. Hva du må gjøre / bestemme
1. **Prod-patch for fruitos**: si ja, så bruker jeg `git apply` i prod (går live ved neste restart). Test `/fjernprop` i spillet etterpå.
2. **Klesteksturer**: ja/nei til en konverteringsrunde for `Shift_klear` og `shift_klear2`. Det er den største klientgevinsten jeg fant.
3. **DB-indekser**: kjør `tools/fivem-optimizer/db-indeksrapport.sql` i HeidiSQL (bare SELECT) og lim inn resultatet.
4. **Klient-CPU må måles i spillet**, for statisk analyse finner ikke mer her. Gjør dette på et travelt sted med andre spillere:
   - F8: `resmon 1` → ta skjermbilde av de 15 øverste (CPU ms og minne).
   - F8: `profiler record 500` → vent → `profiler saveJSON shift.json` (eller `profiler view`), og send filen.

## 7. Rollback
- Dev: kopier backupfilen over `C:\Shift\dev\resources\[qbx]\shift_fruitos\server\main.lua`, eller kjør `git apply -R` med en patch laget fra backupen.
- Prod: kopier `C:\Shift\backup\fxopt-2026-10-19\prod\shift_fruitos-server-main.lua` tilbake over `resources/[qbx]/shift_fruitos/server/main.lua`. Ellers er bare filer i `tools/fivem-optimizer/*` nye.

## 8. Verktøy og skill
- `tools/fivem-optimizer/fxopt.py`: `inventory`, `logs`, `textures` og `compare`. Bare lesing.
- `tools/fivem-optimizer/db-indeksrapport.sql`: lesende indeksrapport.
- `tools/fivem-optimizer/out/`: inventory.md/json, baseline-prod.json, baseline-dev.json, textures.json.
- Skill: `C:\Users\Administrator\.claude\skills\fivem-server-optimizer\` (SKILL.md, sjekkliste.md, rapportmal.md). Skillen beskriver arbeidsflyten og har ikke optimalisert noe i seg selv.
