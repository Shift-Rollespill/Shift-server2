# Shift sykehus

Begge sykehus bruker samme ambulansejobb og økonomi. Route 68-kartet heter
`kiiya_r68_p` i denne servermappen; det har beskrivelsen «R68: Sheriff & ER».

## Plassering i spillet

1. Start ressursen og gå til sykehuset.
2. Bruk `/sykehusoppsett` og velg Pillbox eller Route 68.
3. Legg til en seng. Se mot sengens liggeflate for å foreslå startposisjonen.
4. Juster høyde og retning i forhåndsvisningen med en gjennomsiktig figur.
   Piltaster flytter, Page Up/Down endrer høyde, Q/E roterer og Enter lagrer.
   Hold Shift for raskere flytting. Backspace avbryter.
5. Fjern avkrysningen «Kan brukes av NPC-legen» for benker og andre liggeplasser
   som bare skal brukes til rollespill.
6. Flytt resepsjon, lager og garderobe til riktige rom i hvert kart.

Oppsettet lagres i `hospital_layout.json` og sendes til alle spillere.
Ta vare på denne filen ved oppdatering av ressursen. Endringer krever at du står
nær punktet, og sykehuset må være uten aktive pasienter eller ventekø.
Eksisterende sengeposisjoner er beholdt som utgangspunkt. Lager og garderobe
på Route 68 er foreløpige plasseringer som må kontrolleres i spillet.

## Tilgang

`Config.ShiftHospitals.AdminOnly = true`: bare administratorer har tilgang.
ACE-linjen ligger i `server.cfg`:

```cfg
add_ace group.admin shift.hospital.setup allow
```

Innstillingene ligger i `game/configuration/shift_hospitals.lua`.

## Innsjekking og behandling

- Resepsjonen registrerer innsjekking til totalt 1 200 kr.
- Bank brukes først, deretter kontanter. Manglende beløp blir vedvarende gjeld.
- Neste innsjekking inkluderer gammel gjeld. Ekstra gjeldsgebyr er foreløpig 0 kr.
- Betaling skjer først når en behandlingsseng er tildelt.
- NPC-behandling varer 30 sekunder og gjenoppretter helse, skader,
  blødninger, sult, tørst og stress.
- Fulle behandlingssenger gir ventekø. Liggeplasser for rollespill brukes
  ikke av NPC-legen.
- Ved minst tre helsepersonell på vakt varsles ambulansens forespørselsliste.
  NPC-behandling i resepsjonen blir tilgjengelig etter ti minutters venting,
  eller tidligere dersom antallet på vakt faller til to eller færre.
- Respawn kan velges etter ti minutter fra bevisstløshet. Serveren velger
  nærmeste sykehus, og pasienten venter hvis alle behandlingssengene er opptatt.
- Target på sengene er midlertidig slått av (`BedTargets = false`). Sett den
  til `true` for at alle igjen kan legge seg på ledige senger. Reis deg med X.
- Helsepersonell på vakt kan velge «Legg pasient i seng» i radialmenyen.
  Stå nær pasienten og ønsket liggeplass.
- Resepsjonen har bare «Sjekk inn». Kvitteringer og «Forlat ventekøen» er fjernet
  fra menyen; kvitteringer lagres fortsatt i databasen for regnskapet.
- Utstyrslageret (lager-punktet) har en ped (`StoragePed`). Både lageret og
  jobbgarderoben (jobbantrekk fra illenium-appearance) har target for helsepersonell på vakt.
  Pillbox: lager 316.79, -599.32, 43.26 og garderobe 319.956, -600.123, 43.26.

Gjeld og kvitteringer lagres i tabellene `shift_hospital_debt` og
`shift_hospital_receipts`, som opprettes automatisk.

## Inntekter og statlig støtte: avventer avklaring

`RevenueMode = 'pending'` beholder innbetalte beløp i kvitteringsregnskapet uten
å betale dem ut. Dette er valgt fordi hvilke bedrifter som skal få støtte og
fordelingen mellom dem ennå ikke er bestemt.

`RevenueMode = 'nav'` utbetaler hele det faktisk innbetalte beløpet etter
`Config.Tax.distribution.accounts` i `shift_nav`. Nåværende fordeling er
40 % politi, 40 % ambulanse og 20 % NAV. Ikke aktiver denne verdien før
ønsket støtteordning og mottakere er avklart. Tidligere innbetalinger i køen
utbetales også etter den fordelingen som gjelder når utbetaling aktiveres.

Den nye NAV-eksporten `DistributeHospitalReceipt` utbetaler og bokfører en
kvittering i samme databasetransaksjon og beskytter mot gjentatt utbetaling.
Eksisterende `shift_payment`-betalinger og skattefordeling er beholdt.

## Kontroll før bruk

Start eller restart `shift_nav` og deretter `wasabi_ambulance` etter installasjon.
Serveren må ha `ox_lib`, `oxmysql`, `ox_target`, `ox_inventory`, `qbx_core` og
`wasabi_bridge` tilgjengelig. Garderoben bruker eksisterende klesintegrasjon.

De automatiske testene kjøres fra ressursmappen:

```text
lua tests/shift_hospitals_test.lua
lua tests/shift_hospital_distribution_test.lua
```

Prøv begge sykehus i spillet: sengehøyde, retning, NPC-plassering, lager,
garderobe, pasientflytting med en bevisstløs spiller, fulle senger og respawn.
FiveM-animasjoner og kartplasseringer er ikke verifisert av de automatiske testene.
