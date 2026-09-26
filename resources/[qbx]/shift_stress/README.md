# shift_stress

Stressystem for Qbox (`qbx_core`) + `ox_lib`, bygget for å kobles sammen med
`shift_drugs`. Alt av kode, konfigurasjon, varsler og denne READMEen er på
norsk, slik det er bedt om.

## Kort oppsummert

- Stress går fra `0` til `100`, lagres i spillerens **qbx_core-metadata**
  (feltet `metadata.stress` - dette er et innebygd Qbox-felt fra før av, ikke
  noe shift_stress finner på selv. Det betyr at det **ikke trengs noen egen
  SQL-tabell** - stress lagres og lastes akkurat som sult/tørst allerede
  gjør).
- qbx_core klemmer selv verdien mellom 0-100 og synker den til spillerens
  statebag (`playerState.stress`) hver gang den endres.
- `shift_hud` (ressursen som kjører på denne serveren) leser allerede
  `LocalPlayer.state.stress` direkte - så **HUD-en viser stress helt
  automatisk**, uten at shift_stress trenger å gjøre noe ekstra der.
- All faktisk vurdering (kamp, kjøring, cooldowns, min/maks) skjer
  server-side. Klienten oppdager situasjoner og rapporterer små, ferdig
  utregnede mengder - serveren har alltid siste ord.

## Installasjon

1. Ligger allerede i `resources/[qbx]/shift_stress`, og `server.cfg` har
   fra før `ensure [qbx]` (linje ~127), som starter alt i denne mappen
   automatisk. Du trenger **ikke** legge til noen egen `ensure`-linje.
2. Ingen database-migrering trengs (se over).
3. Sett ACE-tilgang for adminkommandoene, f.eks. i `server.cfg`:

   ```
   add_ace group.admin command.settstress allow
   add_ace group.admin command.leggtilstress allow
   add_ace group.admin command.fjernstress allow
   add_ace group.admin command.sjekkstress allow
   ```

   (Tilpass gruppenavnet til det du faktisk bruker på serveren.)
4. Fyll inn ekte koordinater for de "trygge områdene" du vil bruke i
   `config.lua` (`Config.TryggeOmrader`) - de har placeholder-koordinater
   (`0.0, 0.0, 0.0`, merket `SETT INN KOORDINATER`) helt til noen fyller dem
   inn.

## Konfigurasjon

Alt står grundig kommentert i [config.lua](config.lua). Kort om de viktigste
delene:

| Del | Hva den styrer |
|---|---|
| `Config.Kamp` | Skyting (gruppert, ikke per kule), nærkamp, skade, "flere angripere" |
| `Config.FarligKjoring` | Høy hastighet, kollisjoner, mot trafikken, nestenulykker - kan skrus helt av |
| `Config.LavHelse` / `Config.FallSkade` / `Config.LangvarigSprint` / `Config.OmringetAvFiender` | Valgfrie ekstra-kilder, alle av som standard |
| `Config.NaturligReduksjon` | Hvor fort stress synker når spilleren er trygg |
| `Config.TryggeOmrader` | Soner (via `ox_lib` zones) som demper skyting/nærkamp eller gir raskere reduksjon |
| `Config.Effekter` | Lyd/kamera/post-fx per stressnivå, alt justerbart/av-og-på |
| `Config.ShiftDrugs` | Integrasjonen mot shift_drugs |
| `Config.Sikkerhet` | Cooldown og pr-hendelse-tak for de nettverksåpne eventene |
| `Config.Ytelse` | Sjekk-intervaller |
| `Config.Feilsoking` | Skru på for detaljerte konsoll-utskrifter |

Alle terskler/beløp i eksemplene i oppgaveteksten (f.eks. "ett skudd = maks 1
stress") er implementert som en kombinasjon av `stressForsteSkudd` (det
første skuddet i en ny gruppe) + `stressPerSkuddgruppe` (lagt til for hvert
`skuddCooldown`-intervall skytingen fortsetter) + `maksStressPerMinutt`
(taket som gjør at en lang skuddveksling ender rundt 20-30 i stedet for å
fortsette å vokse). Juster de tre sammen om kurven skal føles annerledes.

## Qbox-integrasjon

- Stress leses/skrives via `exports.qbx_core:GetMetadata(src, 'stress')` og
  `exports.qbx_core:SetMetadata(src, 'stress', verdi)` - de samme
  eksportene qbx_core selv bruker internt. Det finnes ingen egen
  shift_stress-tabell å holde synkronisert.
- `QBCore:Server:PlayerLoaded` brukes til å nullstille shift_stress sin
  egen (i minnet) tilstand for spilleren (kamp-tidspunkt, cooldowns) -
  selve stressverdien er allerede lastet av qbx_core før dette eventet
  fyres.
- `playerDropped` rydder opp alt av midlertidig tilstand (kamp-status,
  cooldown-vinduer, sone-status, modifikatorer) for spilleren. Selve
  stress-metadataen lagres av qbx_core som normalt ved utlogging.

## HUD-integrasjon

Ingenting å gjøre! `shift_hud` sin `client/client.lua` leser allerede
`LocalPlayer.state.stress` hver gang den bygger statistikk-dataene sine, og
qbx_core synker `metadata.stress` til nøyaktig den statebag-nøkkelen hver
gang shift_stress endrer den.

Om du likevel bygger en egen HUD, eller vil reagere på stress fra et annet
script, finnes det i tillegg et eget klient-event som bare sendes når
verdien faktisk endrer seg:

```lua
AddEventHandler('shift_stress:klient:stressOppdatert', function(stress)
    -- oppdater din egen HUD/UI
end)
```

Trenger du gjeldende stress synkront (uten å vente på et event), bruk
eksporten:

```lua
local stress = exports.shift_stress:HentStress()
```

## Integrasjon med shift_drugs

`Config.ShiftDrugs.aktivert` styrer om integrasjonen er slått på i det hele
tatt. Er `shift_drugs` ikke startet (`GetResourceState('shift_drugs')`),
fungerer shift_stress helt normalt uansett - ingenting i shift_stress
krever at shift_drugs kjører.

### Eksporter

Eksportene finnes på **begge sider**, med litt ulik signatur siden klienten
alltid mener "meg selv", mens serveren må få oppgitt hvem:

```lua
-- Klient (gjelder alltid den lokale spilleren)
exports['shift_stress']:LeggTilStress(mengde, grunn)
exports['shift_stress']:FjernStress(mengde, grunn)
exports['shift_stress']:HentStress()
exports['shift_stress']:SettStress(mengde, grunn)

-- Server (må selv oppgi hvilken spiller det gjelder)
exports['shift_stress']:LeggTilStress(source, mengde, grunn)
exports['shift_stress']:FjernStress(source, mengde, grunn)
exports['shift_stress']:HentStress(source)
exports['shift_stress']:SettStress(source, mengde, grunn)
```

Siden `shift_drugs` sin egen stress-relevante logikk stort sett kjører i
server-callbacks (nikotin osv.), er det trolig server-varianten som er mest
aktuell derfra - men begge finnes og virker likt.

`SettStress` går internt via de samme rate-begrensede legg til/fjern-veiene
(det finnes bevisst ingen nettverks-event som lar en klient sette stress
til en vilkårlig verdi direkte), så et stort hopp kan i sjeldne tilfeller
bli klippet ned av `Config.Sikkerhet`/`Config.ShiftDrugs.maksEndringPerKall`
- for et vanlig "gi litt/fjern litt stress"-kall fra shift_drugs merkes
dette ikke.

### Events

```lua
-- Klient, lokalt (trigger disse fra hvor som helst på klienten)
TriggerEvent('shift_stress:klient:leggTilStress', 5, 'shift_drugs')
TriggerEvent('shift_stress:klient:fjernStress', 10, 'shift_drugs')

-- Klient -> server, det som faktisk validerer og lagrer
TriggerServerEvent('shift_stress:server:leggTilStress', 5, 'shift_drugs')
TriggerServerEvent('shift_stress:server:fjernStress', 10, 'shift_drugs')
```

Serveren avviser alt som ikke er et gyldig, positivt tall, klipper mengden
til `Config.ShiftDrugs.maksEndringPerKall`, og har en cooldown
(`Config.Sikkerhet.nettverkCooldownMs`) per spiller mellom hvert kall.

### Midlertidige modifikatorer

```lua
exports['shift_stress']:SettStressModifikator('shift_drugs', {
    okning = 1.25,      -- 25 % mer stress fra deteksjon (skyting/kjøring/osv.)
    reduksjon = 0.75,   -- 25 % saktere naturlig reduksjon
    effektStyrke = 1.10,-- litt kraftigere kamera-/lydeffekter
    varighet = 60000,   -- utløper automatisk etter 60 sekunder
})

exports['shift_stress']:FjernStressModifikator('shift_drugs')
```

Disse eksportene finnes kun server-side (modifikatorer er alltid knyttet
til én bestemt spiller, så et `source` må følge med - kall dem derfor fra
server-koden i shift_drugs, evt. via et eget event i shift_drugs om du
trenger å trigge det fra klienten der). Alle felt er valgfrie og faller
tilbake til "ingen effekt" (`1.0`) om de utelates. Modifikatoren fjernes
automatisk når `varighet` er utløpt, og kan aldri dytte stress under 0
eller over 100. Den lagres kun i minnet - se "Kjente begrensninger" under.

### Raskere reduksjon fra andre ressurser (f.eks. boligsystem)

For "trygge områder" som ikke passer som en fast sone i `config.lua` (f.eks.
spillerens EGEN bolig, som flytter seg per spiller), finnes det en enkel
generisk eksport:

```lua
exports['shift_stress']:SettRaskereReduksjon(source, true, 2.0) -- dobbel hastighet
exports['shift_stress']:SettRaskereReduksjon(source, false) -- av igjen
```

## Adminkommandoer

```
/settstress [id] [mengde]
/leggtilstress [id] [mengde]
/fjernstress [id] [mengde]
/sjekkstress [id]
```

Alle sjekker `command.<kommandonavn>` via ACE (samme mønster som resten av
serveren, se f.eks. `uz_AutoShot`). Kjørt fra server-konsollen hopper
ACE-sjekken over.

## Feilsøking

Sett `Config.Feilsoking.aktivert = true` for løpende konsoll-utskrifter
(hvorfor/hvor mye stress endret seg, deteksjoner fra klienten, osv.). For et
øyeblikksbilde av én spiller når som helst, bruk `/sjekkstress [id]` - den
viser gjeldende stress, kamp-status, sone-status, brukte minutt-tak og
aktive modifikatorer uavhengig av om feilsøking er skrudd på.

## Kjente begrensninger / bevisste forenklinger

- **Skyting/nærkamp fra kjøretøy**: deteksjonen for skyting og nærkamp kjører
  kun mens spilleren er til fots (drive-by er ikke dekket). Å bli skadet
  mens man sitter i et kjøretøy fanges derimot fortsatt opp som vanlig -
  det er bare selve "jeg skyter"-deteksjonen som er til fots-only.
- **"Fiendtlig"/"omringet"-deteksjon**: det finnes ingen fiende/venn- eller
  faksjonssystem å bygge videre på i denne oppgaven (og ingen
  politijakt-deteksjon skulle bygges inn), så "flere angripere" og
  "omringet av fiender" teller rett og slett **alle** personer i nærheten
  mens spilleren allerede er i (eller nylig var i) en farlig situasjon. I
  praksis treffer dette godt siden man sjelden er omringet av tilfeldige
  forbipasserende midt i en skuddveksling - men det er verdt å vite om.
- **Kjøring mot trafikken**: bruker `GetClosestVehicleNodeWithHeading`, en
  native med færre gode referanser å bekrefte parameter-rekkefølgen mot enn
  resten av koden. Kallet er derfor pakket i `pcall` - skulle det vise seg å
  ikke virke som forventet, feiler funksjonen stille (ingen krasj), og kan
  eventuelt skrus av med `Config.FarligKjoring.motTrafikkAktivert = false`.
- **Lyd-/post-fx-navn i `Config.Effekter`**: valgt med rimelig, men ikke
  100 % verifisert sikkerhet (ingen live spillklient tilgjengelig for
  testing i denne økten). Feiler et navn spilles bare ingen effekt - FiveM
  sine lyd-/post-fx-natives krasjer ikke på ugyldige navn. Test i spillet
  og bytt ut `lydNavn`/`lydSett`/`postFxNavn` i `config.lua` om noe ikke
  høres eller ser riktig ut.
- **Modifikatorer overlever ikke en restart**: de er ment å vare sekunder
  til minutter (jf. `varighet`), så dette er en bevisst forenkling og ikke
  noe som er forsøkt bygget rundt - en `/restart shift_stress` eller
  server-restart nullstiller dem, akkurat som all annen i-minne-tilstand i
  ressursen (kamp-status, cooldowns).
- **Klient-deteksjon kan i teorien omgås** av en modifisert klient (som med
  alle klient-baserte deteksjonssystemer i FiveM) - verste konsekvens er at
  spilleren selv aldri får stress, som ikke gir noen økonomisk eller
  urettferdig fordel over andre spillere. De nettverksåpne
  legg til/fjern-eventene er derimot fullt validert og rate-begrenset
  server-side, uavhengig av dette.
- **Ingen egen `en.json`**: `ox_lib` sin `lib.locale()` prøver alltid å
  laste `locales/en.json` først, uansett hvilket språk som faktisk brukes.
  Siden denne ressursen bevisst bare leverer `no.json`, laster
  `config.lua` språket sitt med en liten, egen sikring rundt dette (se
  kommentaren der) i stedet for å legge til en engelsk fil.
