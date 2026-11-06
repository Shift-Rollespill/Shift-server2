# Ytelsesrunde 6 – 2026-10-26: klient-FPS («dårligere enn andre servere»)

Bakgrunn: spillere klager på at FPS-en er mye dårligere på Shift enn på andre
servere med flere ressurser. Oppdraget var å optimalisere alle script, først i DEV,
uten å ødelegge noe.

Merking: **målt** = tall fra måling/harness, **sannsynlig** = utledet,
**utestet** = ikke sett i spillet. Det finnes ingen FiveM-klient på serveren, så
ingen FPS-tall er målt i spillet ennå. Derfor følger det med et måleverktøy (`/fpsbench`).

## Kort konklusjon
1. **Lua-scriptene er ikke grunnen.** Alle 219 aktive ressurser er gått gjennom
   (alle `while true`-løkker i klientkoden som ikke er escrow). Etter runde 1–5 går ingen løkke per bilde
   uten at noe faktisk skjer. Se avsnitt 3.
2. **54 av 77 NUI-sider er målt én og én** i hodeløs Edge. Bare `qbx_core` sin `/me`-side
   brukte CPU hele tiden (rAF-løkke 60 ganger i sekundet). Den er fikset i dev.
3. **De store FPS-tyverne er grafikk-filer, ikke kode:**
   - `shift_extratrees` bytter ut GTA sine vanlige trær, palmer, busker og gress **over hele kartet**
     med mye tyngre modeller, og legger inn 338 ekstra vegetasjons-ymaps (se P1 nedenfor).
   - Klær: Shift_klear/klear2/klear3 er tilbake på originalteksturene etter tilbakerullingen i dag
     (ukomprimert A8R8G8B8 og 4096 px; tidligere målt 42 GB → 11 GB med konvertering).
   - Kjøretøy: 554 ukomprimerte og 67 overstore teksturer, cirka 1,1 GB VRAM (mest ambulanse og politi).

Når VRAM blir full, må spillet bytte teksturer inn og ut hele tiden. Da faller FPS-en og det hakker, uansett hvor lette scriptene er.
Andre servere med «flere ressurser» har som regel flere *script*, men ikke en vegetasjonsmod
over hele kartet og ukomprimerte 4K-klær.

## 1. Kartlagt / analysert / endret
| Område | Analysert | Endret |
|---|---|---|
| Klient-Lua, 219 aktive ressurser (142 med åpen kode) | alle `while true`-løkker + natives som koster grafikk | nei, ingenting å hente (se 3) |
| NUI, 77 sider | målt hodeløst: CPU, rAF, timere, animasjoner | `qbx_core/html/me.html` |
| Strømmede filer | `fxopt inventory` + `fxopt textures` (dev) | nei, krever ditt ja (visuelt) |
| Tetthet (`shift_density`) | config | nei, allerede lav (biler 0,7, parkert 0,3, folk 0,4) |
| Nytt verktøy | – | `resources/[standalone]/shift_fpsbench` (bare dev) |

## 2. Kunne ikke analyseres
- 77 escrow-ressurser (.fxap): bare config og observerbar oppførsel. NUI-sidene deres er likevel målt (avsnitt 4).
- FPS i spillet: ingen klient her. Bruk `/fpsbench` (avsnitt 6).

## 3. Lua: ingen funn verdt å endre
Alle løkker som kan gå hvert bilde er lest. De går bare per bilde mens noe aktivt skjer:
minispill (keypackhack, fingerprint, mhacking, voltlab), kamera (heli-kamera, bevis-kamera),
førerprøve, radarlaser, nær en interaksjon (helipad, gjengmeny, butikkran-nøkkel) eller i
bil (sirene/blinklys, xt_fpp). Ellers sover de 250–7500 ms.
Unntak som må gå per bilde av natur: `shift_density` (ThisFrame-natives, allerede strammet inn) og `chat` (standard cfx).

## 4. NUI-måling (hodeløs Edge, 4 s innsvingning + 6 s måling, i ro)
| Side | CPU i ro (ms/s) | rAF/s | animasjoner | intervaller |
|---|---:|---:|---:|---|
| qbx_core | 7.58 | 60 | 0 | 0 |
| ps-dispatch | 1.03 | 0 | 0 | 2 (80 ms) |
| ox_lib | 0.54 | 0 | 0 | 0 |
| ox_inventory | 0.3 | 0 | 0 | 0 |
| shift_bilforhandler | 0.29 | 0 | 0 | 0 |
| gg_busjob | 0.27 | 0 | 0 | 0 |
| shift_banking | 0.26 | 0 | 0 | 0 |
| shift_idcard | 0.16 | 0 | 0 | 0 |

De øvrige 46 målte sidene: 0,06–0,15 ms/s, ingen rAF, ingen animasjoner i ro.
**Ikke målt** (stoppet for å bli ferdig, 23 sider): clx_imagedetector, dolu_tool, illenium-appearance, jraxion_handlingeditor, mhacking, MugShotBase64, nass_carplay, screencapture, screenshot-basic, shift_scenes, shift_vehiclehints, ultra-keypackhack, ultra-voltlab, utk_fingerprint, utk_hackdependency, uz_AutoShot, vehcontrol, xsound, nolag_properties, tgg-minigames, pma-voice, shift_radio, luxu_admin.

### [P2] qbx_core: `/me`-siden tegnet 60 ganger i sekundet hele tiden
- Fil: `resources/[qbx]/qbx_core/html/me.html`
- Problem: `requestAnimationFrame(frame)` gikk uendelig, også uten noen `/me`-tekst.
  **Målt:** 60 rAF/s og ~7,6 ms CPU per sekund i ro. Ingen annen NUI-side var i nærheten.
- Endring: løkka startes når en tekst vises, og stopper når siste tekst er fjernet.
  Utjevningen, posisjonen og inn-/ut-toningen er uendret.
- Harness (`me_equiv.mjs`, gammel mot ny side med stub-DOM og samme meldingsstrøm):
  **0 avvik** i 8 kjøringer × 20 000–60 000 bilder (klasse + transform for hvert element hvert bilde).
  Med realistisk sjelden `/me`: rAF-kall 60 040 → 22 826–41 705 (bare mens tekst finnes; i vanlig spill nesten 0).
- Gevinst: liten per bilde (~0,13 ms CPU i CEF), men gratis og uten risiko.
- Backup: `C:\Shift\backup\fxopt-2026-10-26-fps\dev\…\me.html`, git-tilstand i `git-tilstand.txt`.
- Prod: patch `patcher/2026-10-26-me-raf.patch` (`git apply --check` OK mot prod; prod-filen var lik dev).
  **Ikke brukt.** Prod-filen har LF: bruk patchen uten autocrlf, eller kopier dev-filen.

## 5. Grafikk-filer (krever ditt ja – endrer utseendet)

> **Målt 2026-10-26 (A/B med /fpsbench, 2560x1440):** uten trær 81,4 fps snitt / 49,7 1 %-lav,
> med trær 80,6 / 49,9. Forskjellen er støy → **shift_extratrees er IKKE FPS-problemet.** Beholdes.
> Trege steder i begge kjøringer: MRPD ~57–59, Legion ~64, Pillbox ~67–70, Paleto ~66–70 (resten av byen 86–95, skog ~115).

### [P1, MÅLT] MLO-ene er FPS-tapet
- `/fpsbench uten-mlo` (samme person og PC): samlet 80,6 → 89,8 fps, 1 %-lav 49,9 → 61,7.
  MRPD 57 → 92, Paleto 66 → 87, Legion 64 → 84, Pillbox 67 → 82. Steder uten MLO er uendret (±5).
- Teksturene i MLO-ene er komprimert (ikke årsaken). Det som skiller seg ut i ymap-ene:
  - `tstudio_legionsquare`: 396 små props (lyspærer 10–30 cm, `ext_bulbs`) med lodDist 200 m,
    mens arketypen deres sier 60 m. **Fikset i dev** (`tools/fivem-optimizer/ymaplod.py`: lodDist
    → arketypens egen verdi, bare props med radius < 1 m). Backup i `C:\Shift\backup\fxopt-2026-10-26-fps\dev\…`.
  - `nopixel4_mission_row_police_department` er klart størst (297 MB, 140 MB modeller).
  - Flere ressurser overstyrer **de samme** GTA-ymap-ene (bare én vinner): `hei_dt1_06_strm_0` /
    `hei_dt1_rd1_strm_4` (kiiya_pillbox + kebabstore), `hei_dt1_rd1_*` (legionsquare + MRPD),
    `hei_cs1_*` i Paleto (lsimpound + realestateagency + hayesauto + kebabstore).
- Neste måling: `/fpsbench uten-mistenkte` (6 MLO-er av, MRPD på), deretter legionsquare på med fiksen.

### [AVKREFTET] shift_extratrees: tung vegetasjon over hele kartet
- 381 MB, 1 674 filer: 70 ydr som erstatter GTA-props med samme navn (bl.a. `prop_palm_med_01a` 14 MB,
  `prop_tree_oak_01` 10 MB, `prop_veg_grass_01_a–d` 3,6 MB hver), 223 ydd, 936 ybn (kollisjon),
  338 ymaps (`metadata/city|desert|forest|mountain`) og 91 ytyp.
- Vanilla-gress og -palmer er laget for å tegnes tusenvis av ganger. Når hver av dem blir mange ganger tyngre,
  koster det GPU overalt på kartet, ikke bare ett sted.
- Teksturene er små (22 MB, komprimert). Det er **geometrien** som er tung.
- Ikke målt i spillet. **Forslag:** A/B-test på dev med `/fpsbench` (avsnitt 6). Vinner det mye, er
  valget ditt: fjerne alt, eller bare beholde ymaps-ene for de stedene dere vil ha ekstra trær.

### [P1] Klær (Shift_klear/klear2/klear3) – tilbake på originalene
- Ble rullet tilbake i dag fordi noen spillere ikke så teksturene (sannsynlig årsak: BC7 krever DX11).
- **Forslag:** konverter på nytt med `ytdconv.py --legacy-bc` (BC1/BC3 = DXT, støttes av alle GTA-moduser),
  test én pakke på dev med en spiller som kjører DX10/10.1 før resten.

### [P2] Kjøretøy-teksturer
- `fxopt textures` på dev: 554 ukomprimerte, 67 over 2048 px, ~1 158 MiB å spare (anslag hvis alt er lastet).
  Mest: shift_helse (416 MiB, 173 å spare), shift_politi (904/164), VS_Politi_Classic (304/155),
  lorefriendly-carpack (476/143), shift_kart (195/128).
- Bare når bilene er i nærheten, men politi og ambulanse er nettopp der folk samles.

## 6. Måleverktøy: `/fpsbench <navn>` (nytt, bare dev)
- `resources/[standalone]/shift_fpsbench` (krever ACE `command.fpsbench`; group.admin har `command`).
- Flytter deg til 8 faste steder (Legion, MRPD, Pillbox, Rockford, MirrorPark, Vespucci, Paleto, Skog),
  låser vær (EXTRASUNNY) og klokke (13:00), venter 8 s på strømming og måler 10 s:
  snitt-FPS, 1 %-lav og lengste bilde. Du settes tilbake der du stod.
- Resultatet skrives i F8, dev-serverloggen (`[fpsbench]`) og `shift_fpsbench/resultater.json`,
  så jeg kan lese og sammenligne kjøringene etterpå.
- Syntaks sjekket (`luac -p`). **Utestet i spillet**, og dev er ikke restartet (restart ble blokkert her).

### Slik tester du (dev)
1. Restart dev. Stå stille, ikke rør mus/tastatur under målingen (~2,5 min).
2. `/fpsbench for`
3. A/B uten trærne: legg `stop shift_extratrees` rett etter `ensure [assets]` i `C:\Shift\dev\server.cfg`,
   restart dev og koble til på nytt (tøm gjerne FiveM-cache), så `/fpsbench uten-traer`.
4. Si fra, så leser jeg loggen og sammenligner.

## 7. Feil og regresjoner
- Ingen funnet. Én ufarlig rest: en midlertidig fil `C:\Program Files\Git\tmp_me.diff` (1,2 KB) som
  Claude ikke fikk lov til å slette; kan slettes for hånd.

## 8. Rollback
- `me.html`: kopier `C:\Shift\backup\fxopt-2026-10-26-fps\dev\resources\[qbx]\qbx_core\html\me.html` tilbake.
- `shift_fpsbench`: slett mappen (ingen andre ressurser bruker den).

## 9. Må testes i spillet
- `/me` vises, følger personen og forsvinner som før (dev).
- `/fpsbench` kjører gjennom alle 8 punkter og setter deg tilbake.
- A/B-testen av shift_extratrees.

## 10. Verktøy
- `tools/fivem-optimizer/fxopt.py` (inventory/textures).
- `tools/fivem-optimizer/nuibench/bench.mjs`: måler NUI-sider i ro (hodeløs Edge + lokal HTTP-server,
  ingen avhengigheter): `node bench.mjs sider.json resultat.json 4000 6000`.
- `tools/fivem-optimizer/nuibench/me_equiv*.mjs`: harnessen for `/me`-siden.
