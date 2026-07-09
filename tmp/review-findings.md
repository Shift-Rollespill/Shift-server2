# Kodegjennomgang Shift-server2 — funn og fikser

## shift_moneywash
- [FIKSET][KRASJ] `server/main.lua`: `getSystemNumber()` ble kalt 4 steder men var kun definert som `local` i `server/phone.lua` → nil-krasj når ingen aktiv kontakt fantes. La til lokal fallback-funksjon i main.lua.
- [FIKSET][EXPLOIT] `shared/config.lua`: `Config.Debug = true` + `Config.DebugSeconds = true` i produksjon → alle vasketimere gikk i sekunder i stedet for minutter. Satt begge til false.

## shift_payment
- [FIKSET][EXPLOIT] `server:sendInvoice`: ingen sjekk på at avsender er ansatt i bedriften — hvem som helst kunne sende fakturaer/spamme kvitteringer. La til getEmployee-sjekk + sjekk at mottaker finnes.
- [FIKSET][EXPLOIT] `server:updateOrderStatus` + `cancelOrder`: ingen autorisasjon i det hele tatt — enhver cheater kunne kansellere alle ordrer. La til jobbsjekk mot ordrens bedrift.
- [FIKSET][BUG] `payReceipt`: kunne dobbelbetales (race) — nå atomisk UPDATE-lås med refusjon. Fjernet også feil kvittering hvis spilleren hadde flere (nå slot-match på orderId).
- [FIKSET][BUG] `generateOrderId`: kolliderte hvis to ordrer samme sekund (PK-duplikat → ordre tapt). Lagt til tilfeldig suffiks.
- [FIKSET][OPPRYDDING] Fjernet ubrukt `exports['qb-core']:GetCoreObject()` i både server og client (unødvendig avhengighet som kan krasje uten qb-bridge).

## shift_storerobbery
- [FIKSET][KRASJ] `IsPlayerNearby`: krasjet med `pairs(nil)` hvis butikkdatasettet manglet lokasjonstypen (f.eks. 'computers'). Lagt til guard.

## shift_pawnshop
- [FIKSET][EXPLOIT] `sellPawnItems` + `meltItemRemove`: `itemAmount` ble aldri validert — negative/ikke-numeriske verdier mulig. Nå heltall 1–1000.
- [FIKSET][EXPLOIT] `meltItemRemove` manglet stedssjekk (kunne trigges hvor som helst på kartet).
- [FIKSET][KRASJ] `pickupMelted`: indekserte `playersMelting[src].itemName` FØR nil-sjekken → server-error hvis ikke i smelting. Sjekker omorganisert.
- [FIKSET][BUG] `Player` ble aldri nil-sjekket i noen handlers.
- [FIKSET][BUG] Smelte-state ble ikke ryddet ved disconnect → ny spiller med gjenbrukt server-ID kunne arve/miste smelting. La til playerDropped-handler.

## shift_scrapyard
- [FIKSET][EXPLOIT] `scrapVehicle`: manglet avstandssjekk (kunne trigges hvor som helst) og eierskapssjekk (kunne slette/skrote andres EIDE biler). Lagt til 15m-sjekk + player_vehicles-oppslag.

## shift_dmv
- [FIKSET][EXPLOIT] `ReplaceLicense`: brukte klient-sendt data (navn/klasser) til å lage førerkort — cheater kunne gi seg selv alle klasser. Bygges nå 100 % server-side.
- [FIKSET][EXPLOIT] Teori/oppkjøring kunne fullføres umiddelbart etter betaling uten å ta testen. Lagt til minstetid (15s teori / 60s oppkjøring).

## shift_recyclejob
- [FIKSET][EXPLOIT] `getItem`: kunne spammes fritt fra hvor som helst → uendelige gratis items. Lagt til 10m-sjekk mot leveringspunkt + 5s cooldown per spiller.

## shift_customs
- [FIKSET][KRASJ] `getModPrice`: ugyldig mod/level fra klient krasjet callback (indeksering av nil). Full typevalidering.
- [FIKSET][BUG] `repair`: klient-styrt bodyHealth kunne gi negativ pris; nå clampet 0–1000. `removeMoney` nil-sjekker player.

## shift_police
- [FIKSET][KRASJ] `deploySpikestrip`: `data.size`/`data.segment` uvalidert → krasj/negativverdier. Nå 1–4 + tabellsjekk.
- [FIKSET][KRASJ] `collectEvidence`: merge mot nil-bevis krasjet handler; manglende nodes-typesjekk.
- [FIKSET][KRASJ] cuff/uncuff: `target` fra klient uten tonumber → streng krasjet sammenligning.

## shift_evidence (r14-evidence, betalt m/åpen kilde — kun minimal endring)
- [FIKSET][YTELSE] Fjernet glemt debug-`print(curbucket, 'here')` som spammet konsollen ved hvert bevis.

## shift_properties (qbx_properties)
- [FIKSET][BUG/KRITISK] `rentProperty` kalte `startRentThread()` uten propertyId → leietråden døde umiddelbart; leie ble aldri trukket.
- [FIKSET][KRASJ] `letRingerIn`: krasjet hvis ingen hadde ringt på (`#ring[propertyId]` på nil).
- [FIKSET][BUG] `playerDropped` ryddet ikke `enteredProperty`/`citizenid` → server-ID-gjenbruk kunne gi feil teleport/state.
- [FIKSET][YTELSE] Leietråd: minimum 60s ventetid (rent_interval=0 ville gitt evig DB-spam-løkke).

## shift_management (qb-bossmenu/gangmenu)
- [FIKSET][KRITISK/SQL-INJEKSJON] `GetEmployees` (boss + gang): `jobname`/`gangname` fra klient ble konkatenert rett inn i SQL (`LIKE '%..%'`). En cheater kunne dumpe/manipulere hele players-tabellen. Nå parameterisert + tvunget til bossens egen jobb/gang.
- [FIKSET][EXPLOIT] `RegisterStash` (bossmenu): hvem som helst kunne registrere vilkårlig stash-id uten autorisasjon. Nå kun boss.
- [FIKSET][EXPLOIT] `GradeUpdate`: `data.grade` uvalidert (string/negativ) → sammenligning kunne omgås. Nå tonumber-validert.
- [FIKSET][KRASJ] Alle handlers manglet nil-sjekk på `Player` (krasj hvis kalt rett etter disconnect). La til overalt.
- [FIKSET][YTELSE] Fjernet debug-`print` ved hver stash-åpning.

## shift_r68robbery (estrp-r68robbery)
- [FIKSET][EXPLOIT/KRITISK] Belønnings-eventene (`rewardItem`, `rewardItemtrolley`, `rewardCash`, `CutrewardItem`) sjekket kun global `start`. Så snart ÉN spiller startet ranet kunne hvem som helst spamme eventet og få uendelig penger/items. La til per-spiller throttle (1s) + flyttet manglende nil-sjekk av xPlayer opp (krasjet før sjekken).
  - MERK: full sikring krever per-boks-sporing (større ombygging). Throttle stopper masse-spam-exploiten, men en tålmodig cheater kan fortsatt hente 1/sek mens et ran er aktivt. Vurder å legge til avstandssjekk mot bank-koordinatene + at kun spilleren som startet ranet kan claime.

## shift_idcard (um-idcard tilpasset)
- [FIKSET][EXPLOIT] `um-idcard:server:sendData` var `RegisterNetEvent` men kun trigget lokalt server-side. En cheater kunne kalle den med vilkårlig `src`/`slot` og fjerne dokumenter fra andre spillere. Endret til `AddEventHandler` (kan ikke trigges over nett).

## shift_drugsales
- [FIKSET][EXPLOIT/KRITISK] `initiatedrug`: serveren betalte klient-oppgitt pris × mengde — uendelig penger med f.eks. price=999999999. Pris slås nå opp server-side fra Config.SellZones med sonesjekk, mengde valideres (1–10, cappet til sonens max).
