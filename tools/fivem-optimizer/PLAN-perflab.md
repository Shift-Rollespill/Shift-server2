# Plan: «perflab», måleverktøy for Shift (2026-10-27)

Bakgrunn: du vil ha et avansert verktøy med UI som kartlegger hvilke script (og bygg) som koster mest,
finner hvor i koden det bør endres, anbefaler hva som bør slettes eller fikses, og gir en rapport du kan
gi videre til Claude. Det skal kjøre bare på dev. I tillegg vil du ha en versjon som kan brukes utenfor
dev, på koden, før og etter at noe skrives.

Fire subagenter har sjekket idéen: hva FiveM faktisk lar oss måle (lest i FiveM-kildekoden), hvilke verktøy
vi har fra før, en full kostnadsanalyse av shift_hud, og en skeptisk vurdering («djevelens advokat»).

## 1. Dom: god idé, men tre deler må endres

| Del av idéen | Går det? | Hvorfor / hva vi gjør i stedet |
|---|---|---|
| Lese resmon-tallene fra et script | **Nei** | FiveM har ingen native eller export som gir resmon-tall til kode (sjekket i kildekoden). I stedet: (a) FiveM sin `profiler` (gir ms per ressurs, per tråd med fil:linje), og (b) vår egen tidtaker inne i utvalgte ressurser (`os.nanotime`), som sender tallene til serveren. |
| Finne bygg/MLO-er som koster | **Ja, men bare ved av/på-testing** | resmon og profiler måler bare script-tid, ikke grafikk. MLO-funnet vårt kom fra av/på-målinger, og det er den metoden som skal automatiseres. |
| «Finn hvilken linje som må endres» automatisk | **Delvis** | Profileren peker på fil og linjeområde for den tunge tråden. Et kodesjekk-verktøy kan peke på kjente feilmønstre. Men en bred «denne linjen er dårlig»-skanner ga nesten bare falske treff sist; derfor bare få regler som er bevist presise. |
| Anbefale sletting | **Endres** | Verktøyet sier «målt kostnad X ± Y, kandidat for av/på-test». Om noe skal slettes er din beslutning (77 ressurser er escrow/betalt, og mange er kjernespill). |
| «Skrive linjen i et annet språk» | **Kuttes** | Lua mot JS/C# betyr nesten aldri noe. Det som koster er hvor ofte en løkke våkner og hvor ofte UI-et tegnes på nytt. |
| Bare på dev | **Ja** | Ressursen legges aldri i prod sin server.cfg, og har ACE-sperre i tillegg. |

Det som gjør dette nødvendig: én kjøring av `/fpsbench` er ikke til å stole på (15–20 % forskjell mellom like
kjøringer, én kjøring falt til 30 fps overalt fordi FiveM-klienten var sliten). Verktøyet må derfor selv
gjenta målinger, sammenligne mot et kontrollsted og nekte å konkludere når tallene er for usikre.

## 2. Hva som finnes fra før (gjenbrukes)
- `shift_fpsbench` (dev): faste steder, låst vær/klokke, 1 %-lav, «% av Skog», spawn-måling. Blir kjernen.
- `fxopt.py`: inventar (hvem startes, escrow, strømming), logger, teksturer. Utvides.
- `nuibench`: NUI-sider i ro. `ymap.py`/`archs.py`/`ymaplod.py`: kartfiler.
- `shift_streamdebug`: strømmeproblemer (ikke CPU per ressurs).
- `shift_fps_watchdog` finnes **ikke** lenger, bare ACE-linjene i cfg. De ville uansett ikke vært nok: hver
  profiler-underkommando trenger egen ACE (`command.record`, `command.saveJSON` …).

## 3. Det som bygges

### Del A: `shift_perflab` (ressurs, bare dev), arvtaker etter shift_fpsbench
1. **Av/på-tester med profiler-oppsett.** Du velger et oppsett (f.eks. «uten MRPD», «uten shift_hud»).
   - Kart/MLO/klær (strømming): perflab skriver `perflab.cfg` som dev sin server.cfg kjører, og ber deg
     restarte dev. Strømmeressurser skal ikke slås av/på mens du er inne (gir teksturfeil).
   - Rene script (f.eks. shift_hud, telefon): slås av og på direkte uten restart.
   - Hver kjøring merkes automatisk med hvilket oppsett som var aktivt (som `kart:`-linjen nå).
2. **Scenarioer, ikke bare stå stille:** de 8 stedene, stå i ro med HUD på/av, kjøre en fast rute med bil
   (styrt av scriptet), telefon åpen, inventar åpent, de første 90 s etter spawn.
3. **Riktig statistikk:** bildetid i ms (median og 99-persentil), normalisert mot Skog, N gjentak (minst 5,
   vekselvis A/B/A/B), 95 %-konfidensintervall. Avbryter kjøringen hvis kontrollstedet avviker mer enn 10 %
   fra normalen («PC-en er sliten, restart FiveM»).
4. **Tid per ressurs (fase 3):** en liten tidtaker (`shared_script '@shift_perflab/shim.lua'`) legges inn i
   en liste av ressurser du godkjenner, bare på dev. Den måler hver tråd og hver event med `os.nanotime()`,
   i ro og i bruk, og sender tallene til serveren. Dette er det nærmeste vi kommer «resmon som kode».
   Escrow-ressurser kan ikke måles innvendig, bare med av/på-test.
5. **Server-profiler automatisk:** `profiler record` + `saveJSON` fra serveren (riktige ACE-er), for
   server-hakk. Klient-profileren må du starte selv i F8, og den krever dev-modus på klienten (se 6).
6. **Rapport:** skrives på serveren (`perflab/rapporter/<dato>.json` + `.md`). Siden serveren er denne
   maskinen, kan Claude lese den direkte, uten at du må sende filer.
7. **UI i spillet (fase 4):** tegnes i Figma først (din faste regel). Fram til da: F8 + rapportfil.

### Del B: kodesjekk utenfor dev (`fxopt.py lint` / `fxopt.py profile`)
Kjører på hvilken som helst mappe (dev, prod lesende, eller ny kode før den tas i bruk). Ingen spill trengs.
- `profile`: leser FiveM profiler-JSON (Chrome trace) og gir ms per ressurs og tråd med fil:linje, og
  forskjellen mellom to målinger.
- `lint`: 3–5 regler, hver bevist presis (minst 80 % riktige treff ved manuell sjekk) før den tas med:
  1. NUI: `requestAnimationFrame`/`setInterval` som aldri stopper (fant `/me`-feilen).
  2. **NUI-meldinger uten mottaker:** Lua sender en `action` som den byggede HUD-siden ikke har noen
     handler for (fant shift_hud sin GPS-løkke, se 4).
  3. NUI-CSS: uendelige animasjoner, `backdrop-filter`, store filter/skygger på elementer som alltid vises.
  4. Løkke hvert bilde uten avstands- eller tilstandssjekk som tegner (DrawMarker/DrawText) eller henter
     `GetGamePool`.
  5. `SendNUIMessage` i en rask løkke uten endringssjekk.
- Treffene får påført målt kostnad fra del A når den finnes, så du ser hva som faktisk betyr noe.

## 4. Funn som allerede er gjort under planleggingen (shift_hud)
Dev-versjonen av shift_hud er ganske lett. **Prod-versjonen har kode som dev ikke har:**
- `client/gpsroute.lua`: 30 ganger i sekundet med veipunkt satt, ~60 rute-oppslag hvert 0,25 s, og
  meldinger (`UPDATE_ROUTE_*`) som HUD-siden prod faktisk laster **ikke har mottaker for**. Ren sløsing, og
  ruten vises trolig ikke på minikartet i prod. Må sjekkes i spillet.
- Kartlås hvert bilde: `SetRadarZoom(1100)` hvert bilde, i strid med kontrakten i `tests/minimap.lua`
  (testen kjører ikke den tråden, derfor består den).
- Begge: kompasset får CEF til å tegne på nytt opptil 20 ganger i sekundet når kameraet snus;
  helikoptermåleren får rå flyttall 10 ganger i sekundet.
- Mistanke som må måles: WaveShield-include (268 KB) ligger i shift_hud og kan pakke inn kall per bilde.
Disse brukes som **testcase** for verktøyet (lint-regel 2 skal finne GPS-løkka) og fikses etterpå med
før/etter-måling, først i dev.

## 5. Testopplegg
1. **Enhetstester** (Python `unittest`): profiler-parser og statistikk med små håndlagde filer
   (tom, én ressurs, nøstede hendelser, manglende fil:linje, escrow-navn).
2. **Golden-filer:** én ekte dev-måling + forventet rapport sjekkes inn; enhver endring i resultatet feiler.
3. **Kanarifugl (viktigste test):** en dev-ressurs `perf_canary` med justerbar kostnad (Lua-løkke som
   bruker X ms per bilde, NUI med rAF av/på). Krav:
   - 0,5 ms/bilde skal havne øverst i lista.
   - 1 ms/bilde skal oppdages med konfidensintervall som ikke krysser null ved N = 5.
   - Avslått skal gi «ingen sikker forskjell» (fanger falske treff).
4. **Lint-presisjon:** hver regel kjøres på hele koden, treffene sjekkes for hånd, beholdes bare ved ≥ 80 %
   riktige. Regel 1 og 2 må finne de to kjente feilene (`/me`, gpsroute).
5. **Egen kostnad:** perflab avslått skal endre bildetiden ved Skog under 1 %. Tidtakeren (shim) måles
   alene og godtas bare under 0,05 ms per bilde per ressurs.
6. **Gjentakbarhet:** samme oppsett to ganger må havne innenfor konfidensintervallet, ellers «usikkert».
7. **Rutiner som før:** `luac -p`, oppstart av dev uten SCRIPT ERROR, shift_hud-testene, ekvivalens-harness
   for hver kodefiks, backup før hver endring, prod bare etter ditt ja.

## 6. Faser
| Fase | Innhold | Ferdig når |
|---|---|---|
| 0 | Rydding: fjern døde ACE-linjer (fps_watchdog, propcollector) i dev, flytt verktøyene i git (ditt valg) | – |
| 1 | perflab del A punkt 1–3 + 6, og `perf_canary` | Kanarifugl-testene består |
| 2 | Del B: `profile` + `lint` (regel 1–2 først) | Enhetstester, golden, presisjon ≥ 80 % |
| 3 | Tidtaker i godkjente ressurser + server-profiler | Egen kostnad under grensene |
| 4 | UI i spillet (Figma først) | Du har godkjent designet |
| Parallelt | shift_hud-fiksene i dev, målt med perflab | Før/etter viser gevinst, ingen endring i oppførsel |

## 7. Det du må bestemme
1. **Dev-modus på test-PC-en** (`+set moo 31337` i FiveM-snarveien) for å kunne bruke klient-profileren
   og resmon. Uten det får vi bare av/på-tester og egen tidtaker.
2. **Tidtaker inne i ressurser** (fase 3): greit at perflab legger én linje inn i fxmanifest på valgte
   ressurser på dev (kan fjernes med ett kommando)?
3. **UI i spillet** nå (fase 4, Figma først) eller senere?
4. Skal shift_hud-funnene i prod fikses i dev parallelt med verktøyet?

---

## 8. Status 2026-10-27 (bygget i dev, ikke testet i spillet)

| Del | Status | Bevis |
|---|---|---|
| shift_hud-fikser (dev) | ferdig | 6/7 HUD-tester som før (vehicle_style feilet også før); hudbench: helikopter 10 → 0 meldinger/s og ~65 → 0,3 ms/s i CEF; kompass-tegning 0,32 → 0,07 ms/s; visuelt likt (nettleser) |
| Figma-design | ferdig, selvgodkjent | «Shift perflab» IzDTIk1lpPKoiPclfAZPRr: Kjør / Resultat / Ressurser, komponenter + variabler |
| `shift_perflab` (dev) | ferdig | stats_test.lua (Welch: 4,2 % falske treff, 100 % styrke for 1 ms ved N = 5), shim_test.lua (2,1 ms målt riktig), luac OK |
| `perf_canary` (dev) | ferdig | `/canary <ms> [raf]`, oppsettet «Uten perf_canary» for akseptansetest |
| tidtaker (shim) | ferdig | ca. 0,6–0,8 µs per trådvekking; `perflab_shim.py add/remove/status` (nekter prod og escrow) |
| server-profiler | ferdig | `/perflabserver [ticks]`, ACE-er i dev sin server.cfg |
| `fxopt profile` / `fxopt lint` | ferdig | 18 Python-tester OK; lint finner begge kjente feil; presisjon: se fxlint.py |

Gjenstår (krever spillet): restart dev, kjør akseptansetesten med kanarifuglen, deretter ekte målinger.
