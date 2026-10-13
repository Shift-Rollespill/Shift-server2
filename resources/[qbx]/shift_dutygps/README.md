# shift_dutygps

Tjeneste-GPS for politi og helse. Viser live blips mellom tjenestepersoner, med
automatisk gruppering av alle som sitter i samme kjøretøy.

Dette er **ikke** et dispatch-system. Ingen utrykninger, ingen panikknapp, ingen MDT,
ingen patruljemeny, ingen statuser.

## Installasjon

1. Ressursen ligger i `resources/[qbx]/shift_dutygps` og starter automatisk via
   `ensure [qbx]` i `server.cfg`. Ingen endring i `server.cfg` er nødvendig.
2. Itemet `tjeneste_gps` er lagt inn i `ox_inventory/data/items.lua`.
3. Bildet `tjeneste_gps.png` ligger i `ox_inventory/web/images/`.
4. Restart `ox_inventory` (for itemet) og start `shift_dutygps`.

Ingen databasetabell. Ingen SQL å kjøre. GPS-status lever kun i serverens minne.

Gi deg selv itemet for å teste:

```bash
/giveitem 1 tjeneste_gps 1
```

## Slik fungerer det

GPS-en er **av** som utgangspunkt. Bruk `tjeneste_gps` fra sekken for å slå den på,
bruk den igjen for å slå den av. Itemet forbrukes ikke.

Du blir synlig for andre kun når alle disse er oppfylt samtidig:

```
tillatt jobb + på vakt + har tjeneste_gps + GPS slått på + gyldig kallesignal
```

Forsvinner ett av dem, slås GPS-en av og du får et varsel med årsaken.

Sitter flere GPS-aktive i samme kjøretøy, slås de sammen til én blip som heter
`S-32 * 3`. Sjåførens kallesignal navngir gruppen og bestemmer fargen. Finnes ingen
GPS-aktiv sjåfør, beholdes forrige eier så lenge han fortsatt sitter i bilen — det er
det som gjør at navnet ikke flimrer når folk setter seg inn og ut.

Antallet teller **kun** enheter du selv har lov til å se. Det er bygget slik at en
framtidig jobb uten gjensidig synlighet ikke lekker informasjon gjennom tallet.

## Arkitektur

Serveren er autoritativ for alt: jobb, vakt, item, kallesignal, routing bucket,
posisjon, heading, kjøretøy, sjåfør, sete, gruppering og synlighet. Hver 750 ms
validerer den alle GPS-aktive på nytt og sender ferdig state til klientene.

Bygget mot **qbx_core sitt eget API**, ikke QBCore-kompatibilitetslaget. Det betyr:

- Jobb og vakt leses med `exports.qbx_core:GetDutyCountJob(job)` — ett kall per jobb
  per tick som returnerer en liste med server-ID-er. Alternativet, `GetPlayer` per
  spiller per tick, ville serialisert hele `PlayerData` (inkludert `Functions`-
  tabellen) over ressursgrensen 40 ganger i sekundet. `GetPlayer` kalles nå kun når
  noen faktisk bruker itemet, og én gang i overgangsøyeblikket når GPS-en slås av,
  for å kunne si *hvorfor* den ble slått av.
- Utlogging og karakterbytte fanges av statebaggen `Player(src).state.isLoggedIn`,
  som qbx_core selv dokumenterer som gjeldende metode, pluss
  `qbx_core:server:playerLoggedOut` og `playerDropped`.
- To QBCore-navngitte events brukes likevel, fordi qbx_core ikke tilbyr noe
  alternativ: `SetJobDuty` fyrer utelukkende `QBCore:Server:SetDuty`, og
  `SetJob` / `SetPlayerPrimaryJob` fyrer utelukkende `QBCore:Server:OnJobUpdate`.
  Begge fyres fra qbx_core sine egne kjernefiler (`server/player.lua`), ikke fra
  qb-bridgen, så de virker uavhengig av `qbx:enableBridge`.

  De er rene reaksjonstids-snarveier: autoriteten er alltid tikket, som konvergerer
  korrekt innen 750 ms også hvis eventene aldri kom. `OnJobUpdate` fyres også ved
  **grad**endring, så handleren sammenligner jobbnavnet — grad skal ikke påvirke
  GPS-en. `QBCore:Server:OnPlayerUnload` brukes ikke; `isLoggedIn`-statebaggen
  dekker det samme og fanger i tillegg karakterbytte.

Klienten gjør kun fire ting: oppretter og fjerner blips, interpolerer posisjon,
interpolerer heading (korteste vei, så 359° → 1° går 2° riktig vei), og snapper ved
teleport. Den forteller aldri serveren hvem den er.

Arbeidstabellene gjenbrukes mellom tikk, fargeoppslag per kallesignal memoiseres, og
klienten setter bare blip-rotasjon når den avrundede vinkelen faktisk har endret seg.

Payloaden bygges per **scope** — kombinasjonen av routing bucket og settet med jobber
mottakeren får se — og pakkes én gang per scope i stedet for én gang per mottaker.
I dagens oppsett ser politi og helse hverandre, så alle havner i samme scope.

Kallesignal hentes fra lb-tablet (`GetMDTCallsign`, med direkte SQL mot
`lbtablet_mdt_employees` som fallback) og caches i 15 sekunder, slik at synk-tikket
aldri rører databasen.

## Config du bør gå gjennom

| Innstilling | Hvorfor |
|---|---|
| `Config.CallsignColors` | Legg inn deres faktiske prefikser. **Nøklene må være strenger**, også tallprefiks: `['11'] = 1`, ikke `[11] = 1`. Ressursen advarer i konsollen hvis du bommer. |
| `Config.DefaultColor` | Fargen for ukjente prefikser. |
| `Config.DirectionMode` | `'native'` gir sirkel + mellomrom + trekant som i GTA selv, på **én** blip. `'sprite'` legger sprite 443 oppå sirkelen i stedet, som to blips. |
| `Config.ShowOutlineIndicator` / `OutlineColour` | Kontrastkant rundt sirkelen og trekanten. |
| `Config.BlipScale` / `Config.DirectionScale` | `shift_hud` bruker et custom rundt minimap, så 0.85/0.90 kan trenge finjustering. |
| `Config.PositionUpdateInterval` | 750 ms. Lavere gir ikke jevnere bevegelse, bare mer trafikk — klienten interpolerer uansett. |
| `Config.ReceiveRequiresGPSActive` | `true` = du må selv ha GPS-en på for å se andre. |
| `Config.TestPedCallsignFormat` | Kallesignalet test-peder får automatisk. Velg et prefiks som har en farge i `CallsignColors`. |
| `Config.Debug` | Slå på under testing. |

Andre ressurser trenger ingen konfigurasjon. `lb-tablet` sine egne duty blips er
avslått fra før (`Config.DutyBlips.Options.Show = false`) og er ikke rørt.

## Din egen blip

Du ser **ikke** din egen blip i normal drift — spillerpilen din er der allerede. Slår du
på `Config.Debug`, dukker den opp, slik at du kan se nøyaktig hva andre ser av deg.

Dette gjelder bare blipen som representerer deg *alene*. Sitter du i en bil sammen med
andre, vises gruppeblipen alltid — den representerer hele patruljen, ikke bare deg.

## Teste gruppering alene

Med `Config.Debug = true`:

```bash
/dutygps_testped
```

Spawner en ped som oppfører seg som en ekte GPS-aktiv tjenesteperson: den kopierer både
modellen og utseendet (klær, ansikt, hår via `illenium-appearance`) til en faktisk
spiller, arver jobben din så den havner i samme synlighets-scope, får sitt eget
kallesignal, og går gjennom nøyaktig samme gruppering, farge- og blip-logikk som alle
andre enheter. Kopierer du en annen spiller enn deg selv, må vedkommende være streamet
inn hos deg — ellers får peden bare basismodellen.

Sitter du i et kjøretøy når du kjører kommandoen, settes peden rett inn i første ledige
sete — da ser du `S-32 * 2` med én gang.

| Kommando | Hva den gjør |
|---|---|
| `/dutygps_testped` | Ped med autogenerert kallesignal (`T-01`, `T-02`, …) |
| `/dutygps_testped S-33` | Ped med kallesignalet du oppgir |
| `/dutygps_testped S-33 4` | Kopierer modellen til spilleren med server-ID 4 |
| `/dutygps_testped_fjern` | Fjerner alle test-peder |

Pedene fjernes automatisk når ressursen stoppes, og når den som spawnet dem kobler fra.
Maks antall styres av `Config.TestPedLimit`.

## Feilsøking

```bash
/dutygps_debug
```

ACE-beskyttet med `group.admin`. Skriver full runtime-state til serverkonsollen:
aktive enheter med kallesignal, jobb, bucket, kjøretøy, sete og farge — og, viktigst,
hvilke spillere som har slått på GPS-en men **ikke** er synlige, med årsaken
(mangler jobb, av vakt, mangler item, mangler kallesignal). Legg til en server-ID
for å se kun én spiller. Kommandoen endrer ingenting.

`Config.Debug = true` logger tilstandsoverganger: aktivering, deaktivering med årsak,
eierbytte i kjøretøy, nye og fjernede enheter, frosne enheter og duplikate
kallesignal. Aldri per tick.

## Testoppskrift

Med tre spillere — `S-32`, `S-33` (politi) og `11-1111` (helse), alle på vakt med
itemet og GPS-en på:

| Handling | Forventet |
|---|---|
| Alle til fots | `S-32`, `S-33`, `11-1111` |
| S-32 og S-33 i samme bil, S-32 kjører | `S-32 * 2` og `11-1111` |
| 11-1111 setter seg inn | `S-32 * 3` |
| 11-1111 overtar førersetet | `11-1111 * 3`, og fargen bytter til 11-prefikset |
| S-33 går ut | `11-1111 * 2` og `S-33` |
| S-32 slår av GPS | `11-1111` og `S-33` |
| S-32 slår på igjen som passasjer | `11-1111 * 2` og `S-33` |
| 11-1111 går av vakt | `S-32` og `S-33` |

Verdt å teste i tillegg: dropp itemet mens GPS-en er på, få det fjernet av et annet
script, bytt sete uten å gå ut, teleporter deg selv, dø og respawn, `restart
shift_dutygps`, og la en sivil kjøre mens to tjenestepersoner sitter på.

## Blip-utseendet

Standard er `Config.DirectionMode = 'native'`, som gir nøyaktig det utseendet GTA selv
bruker for spillerblips: en sirkel, et mellomrom, og en retningstrekant utenfor
sirkelen. Det er **én** blip — spillet tegner trekanten selv som en del av blipen, og
roterer den etter `SetBlipRotation`. `Config.ShowOutlineIndicator` legger en
kontrastkant rundt begge deler.

Dette krever ingen egendefinert blip-tekstur. Et helt nytt blip-ikon ville betydd å
streame en modifisert versjon av spillets egen blip-teksturordbok, og det ville
fortsatt vært ett flatt ikon uten å kunne rotere retningsdelen uavhengig — altså
dårligere enn det native gir deg gratis.

## Kjente begrensninger

- **`'sprite'`-modus lager to blips per enhet.** Da ligger trekanten *inni* sirkelen
  i stedet for utenfor, og den navnløse ekstrablipen kan gi en tom oppføring i
  pausekartets legende. Modusen er beholdt som et alternativ, men `'native'` er det
  som gir utseendet på referansebildet.
- **Kallesignal-endringer tar inntil 15 sekunder.** lb-tablet er escrowed og sender
  ingen event når et kallesignal endres, så periodisk oppfriskning er eneste vei.
  Styres av `Config.CallsignCacheTTL`.
- **Setenummer server-side.** `GetPedInVehicleSeat` brukes server-side. Skulle den
  mangle i en framtidig fxserver-build, faller ressursen automatisk tilbake på at
  klienten rapporterer sitt eget sete, og skriver en advarsel i konsollen ved
  oppstart. Serveren validerer fortsatt kjøretøyet selv, så konsekvensen er begrenset
  til hvilket kallesignal som navngir en gruppe.
- **Routing buckets.** Spillere i egen bucket (karaktervalg, prøvekjøring hos
  bilforhandleren, admin-instanser) er usynlige for andre og ser ingen selv. Skru av
  med `Config.RespectRoutingBuckets = false`.
