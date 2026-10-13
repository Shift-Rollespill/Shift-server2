# Shift 2.0 – gjennomgang og arbeidsplan
Dato: 3. oktober 2026

Avklart med deg: lansering 1–2 uker etter høstferien, forventet 5–60 spillere. Hovedran skal låses opp utelukkende av nødvendige gjenstander, uten personlig XP, omdømmekrav eller gjengnivå. Gjenstandene kan dermed gi en ny spiller tilgang direkte. Det er foreløpig ikke identifisert et konkret problem med dagens husran.

## Anbefaling
Fullfør og test den kriminelle grunnsløyfen før dere legger til alle ranene: butikkran → første kontakt og varehus → ett større ran, med husran, eksisterende dopaktiviteter og pengevask tilgjengelig mellom hovedranene. Bygg deretter videre til Fleeca og storbank. Gi hver aktivitet et tydelig formål, og la sideran finansiere forberedelser uten å være obligatoriske steg.

Dette er en gjennomgang av Trello og utvalgte lokale kildefiler/configer. Ingen spilltest er gjennomført. «Ferdig» betyr registrert ferdig i Trello; «finnes» betyr at det finnes lokale filer. Ingen av delene alene bekrefter at funksjonen fungerer på den aktive serveren. Den lokale mappen kan avvike fra produksjon.

Trello: https://trello.com/b/VpfdUsy4/shift-20

## 1. Status
Hele brettet, inkludert arkiverte kort, er lest: 103 kort, 78 aktive, 46 aktive markert fullført, 32 aktive ufullførte og 25 arkiverte. Av de fullførte ligger 44 i FERDIG og to i andre lister. Tallene må ikke tolkes som prosent ferdig: kortene varierer mye i størrelse.

Registrert ferdig:
- Telefon, nettbrett, politiapp, lovdata, Gule sider, Vipps/faktura og bedriftssystem.
- Inventory, handlekurvflyt, flere UI-endringer, ID og førerkortflyt.
- Pengevask, weed, coke, dop-NPC-target og justering av salgspriser.
- Enklere butikkran, våpenrecoil, stress, snus/røyk, rambukk og utstyrslager.
- Radio, helikopteruttak, bilkjøpsvisning, garasjeplassering, reparasjonssett, PDM-interiør og elektronikkbutikk.
Se kortregisteret nederst for alle enkeltkort.

Åpent:
- Ambulanseoppsett, balansert økonomi, custom bilforhandler og airdrop i stedet for våpenbenk.
- Butikkran, varehus, juvel, pengetransport, Fleeca og storbank.
- Husran, tog, ATM og postkasser.
- Laptop med USB-programmer, egen boosting-PC, racing-app og meth.
- Bedriftsavklaringer og forslag om tauing, betalingsautomat, bedriftsopprettelse, fiske og norsk telefonsvarer.

Uklart eller motstridende:
- «ENKLERE BUTIKKRAN» er fullført, men «BUTIKKRAN» er åpent. Mest sannsynlig finnes basisranet, mens den nye progresjonskoblingen mangler; dette er en tolkning.
- Gitter/keypad-oppdateringen er arkivert. Det lokale oppsettdokumentet sier uttrykkelig at gitter, keypad og nøkler er fjernet. Ikke planlegg rundt den gamle mekanikken.
- Radio og ID-kort har testformuleringer i navnene selv om de er markert ferdig. Gjør en kort kontroll.
- Alle 12 kort i TRENGS Å TESTES er arkivert. Tre er fullført, ni er ikke fullført. Testbevis mangler for de ni.
- De fleste kort mangler beskrivelse, ansvarlig, testkrav og avgrensning. Bedriftskort med «Eier:» oppgir ikke eier.
- Arkiverte museum-, stasjon- og andre idé-kort er ikke automatisk ferdige eller aktive krav.

## 2. Lokale funn som påvirker prioriteringen
### Butikkran
Eksisterende flyt: dirke kasse → hacke butikk-PC → fysisk kodelapp → samme butikks safe. Serverkoden kontrollerer blant annet posisjon, ranstatus og safetid, og har vern mot doble kodelapper. Samarbeid og håndtering av avbrudd må prøves i spillet før dette regnes som godkjent.

Konfigurasjonen krever ett politi og har global ventetid på 600 sekunder. Det finnes også sperre knyttet til aktive ran. Dette kan bli en flaskehals når flere grupper vil spille. Vurder reservasjon/ventetid per butikk og per lag, med en egen grense for samtidig politibelastning. Dette krever mer enn å slå av global ventetid.

Kasse gir 750–1250 svarte penger og safe 2000–7000, før tillegg på 10 prosent per politi. Dette er brutto, ikke ferdig beregnet nettoinntekt. Mål tid, kostnader, feilrate og vask før dere balanserer.

### Husran
Rainmad-basert husran finnes allerede med boligtyper, beboerreaksjon, dispatch, samarbeid, bæring og salg/bytte av tyvegods. Kjernelogikken er escrow-beskyttet; en full kildekoderevisjon er derfor ikke mulig fra de åpne filene.

Konfigurasjonen har:
- Ingen politi som krav.
- Ingen ventetid etter fullført oppdrag og ingen global ventetid.
- 30 minutters oppdragsvarighet.
- Rene kontanter i flere belønninger og ved salg.
- 9000 kontanter som mulig belønning i highend-søk og 6000 i safebelønning. Totalt per hus er ikke beregnet.
- Pistol og våpentegning i highend/safebelønning.

Dette kan gi sterk inntekt og våpentilgang uten å følge hovedransprogresjonen. Fjern våpen og tegninger fra husran dersom sideran skal være rene inntektskilder. Avklar også om salg skal gi svarte penger, rene penger med lavere netto, eller en blanding. Rene penger kan ellers gjøre pengevask irrelevant for denne aktiviteten.

### Andre aktiviteter
Juvelran, pengetransport, Route 68-ran, boosting, racing, pantelåner/heler og hackingressurser finnes lokalt. Dette gjør gjenbruk aktuelt, men bekrefter ikke at de er ferdig konfigurert eller integrert. Pengetransport krever to politi i dagens config.

Søket etter ressursnavn bekreftet ikke egne, tydelig navngitte ressurser for alle de planlagte ranene. Kart/interiør eller banking er ikke bevis på at Fleeca-/storbankran er implementert.

Pengevask har allerede egne profiler med mistanke og omdømme. Debug og DebugSeconds står false lokalt. Undersøk om eksisterende profiler kan brukes videre før dere lager et separat system med samme formål.

## 3. Gjør dette i denne rekkefølgen
| Prioritet | Arbeid | Ferdig når |
|---|---|---|
| P0 | Ambulanse, død/gjenoppliving og politi/dispatch | Spillere kan behandles og komme ut av ran/interiør ved død; varsler når riktig etat |
| P0 | Pengevask, betaling og inventory | Ingen doble utbetalinger, utilsiktet tap eller økonomisk omgåelse ved avbrudd |
| P0 | Butikkran fra start til slutt | Kasse, PC, lapp, safe, avbrudd og to grupper fungerer med dokumentert resultat |
| P0 | Husran: belønninger og misbruk | Våpenrollen er avklart, inntekt er målt og samme bytte kan ikke tas flere ganger |
| P0 | Bilkjøp og oppbevaring | Kjøp trekker penger én gang og gir riktig kjøretøy, eier, nøkkel og garasje |
| P1 | Første gjenstandskobling butikk → varehus | Spilleren får riktig gjenstand, og serveren validerer og eventuelt forbruker den |
| P1 | Husran som variert inntektsaktivitet | Flere oppdragsvarianter, fungerende heler og rimelig netto |
| P1 | Ett større ran etter varehus | Velg juvel eller pengetransport ut fra hva som består test først |
| P1 | Tilgang til bedrifter og enkel veiledning | Nødvendige tjenester er tilgjengelige og nye spillere finner dem |
| P2 | Andre gren i hovedransrekken, laptop og boosting/racing-presentasjon | Grunnsløyfen tåler vanlig spillerbelastning |
| P2 | Fleeca og deretter storbank | Tidligere steg er stabile, og utstyr/politi/økonomi er balansert |
| P3 | Togran, flere sideran, meth, airdrop og ekstra systemer | Det er dokumentert behov og kapasitet til utvikling og testing |

Lanser med butikkran, husran, fungerende dopaktivitet/salg/vask og minst én meningsfull videreføring dersom dette er serverens kriminelle hovedtilbud. Større ran som ikke består test kan holdes utilgjengelige. Ikke annonser en komplett kjede før den finnes.

Unngå å lage et helt nytt bilforhandlersystem bare fordi kortet er åpent, dersom dagens kjøpsflyt fungerer. Rett konkrete feil først. Avklar eiere og drift av ambulanse, mekaniker og bilforhandler før ekstra matbedrifter og valgfri virksomhet.

## 4. Forslag til sammenhengende hovedran
Dette er et nytt designforslag, ikke en bekreftelse på dagens implementasjon:

Butikkran → varehus → juvel / pengetransport → Fleeca → storbank.

| Steg | Hva spilleren gjør | Kobling videre |
|---|---|---|
| Butikk | Lærer kasse, PC, kode, safe og flukt | Safe gir et adgangskort til varehus |
| Varehus | Bruker adgangskortet og henter utstyr | Gir juvel-USB eller transportbrikke til to oppdragsgrener |
| Juvel | Bruker juvel-USB/verktøy, koordinerer laget og avsetter verdier | Gir bank-USB som kan brukes ved Fleeca |
| Pengetransport | Skaffer oppdragsinformasjon, stopper transport og tar lasten | Midlertidig banktilgang eller sikkerhetsinformasjon |
| Fleeca | Kombinerer forberedelser og banktilgang | Gir tilgang til storbankens forberedelsesoppdrag |
| Storbank | Fullfører flere forberedelser, fordeler roller og gjennomfører | Sluttinnhold med variasjon og verdier; ingen ny obligatorisk stige nødvendig |

La juvel og pengetransport være alternative innganger til Fleeca i første versjon. Hvis dere senere ønsker begge som krav, la bidragene kunne handles eller deles. Unngå at én sjelden gjenstand fra én aktivitet stopper alle spillere.

Vellykket butikksafe bør gi et adgangskort til varehus i første versjon. Senere ran gir gjenstanden til neste steg. Ikke legg inn skjulte XP- eller omdømmekrav. La sannsynlighet, mengde og forbruk justeres etter prøvekvelden; start med forutsigbar tilgang slik at kjeden faktisk kan testes.

Skill mellom gjenbrukbare verktøy og adgangsgjenstander som forbrukes. Gjenstander kan mistes, beslaglegges og handles mellom spillere. Kjøper en ny spiller riktig item, skal spilleren kunne starte det aktuelle ranet direkte, forutsatt vanlige politi- og stedskrav. Dette er ønsket spilløkonomi, ikke en omgåelse.

Serveren må kontrollere at gjenstanden faktisk finnes i inventaret ved start, reservere ranstedet og forbruke gjenstanden én gang. Hvis starten feiler før ranet opprettes, skal itemet beholdes eller returneres. Etter en vellykket start må avbrudd ha én tydelig regel for tap; reconnect skal ikke gi gratis nye adgangsgjenstander. Lagregistrering brukes kun til samarbeid og sikring av ranet, aldri som progresjonskrav.

Minste første versjon: adgangskort fra butikksafe → varehus med juvel-USB eller transportbrikke → ett eksisterende større ran. Senere: bank-USB fra juvel eller bankkort fra transport → Fleeca → storbank-USB og nødvendig verktøy. Alle navn og koblinger her er forslag; nødvendige integrasjonspunkter i låste scripts må undersøkes før implementasjon.

## 5. Sideran og en travel kriminell hverdag
Husran, ATM, postkasse og tog gir penger eller salgbart tyvegods. De gir ikke obligatoriske nøkler, hackingprogrammer eller våpen til hovedransrekken. Spilleren kan bruke overskuddet på utstyr, transport og forberedelser.

En variert kveld kan inneholde: finne et oppdrag → planlegge med andre → husran → transportere og selge tyvegods → klargjøre utstyr → gjennomføre et hovedran → håndtere pengevask og risiko. Dop, boosting og racing kan være egne valg mellom ranene.

Skap variasjon gjennom oppgaver, steder, salg og samarbeid:
- Et begrenset, skiftende tilbud av oppdrag i flere områder.
- Små oppdrag som kan gjøres alene og større oppdrag som gagner et lag.
- Helere med ulike kjøpsbehov, slik at alt ikke selges ved samme knapp.
- Roller som sjåfør, utkikk, bærer og hacker, uten krav om fullt lag for hver aktivitet.
- Lokale ventetider og flere typer innhold, slik at én gruppes ran ikke stanser alle.
- Begrens mistanke og ekstra risiko til handlinger spilleren kan forstå og påvirke.

Målet er tilgjengelige valg og rollespill. Unngå at hver aktivitet bare blir ventetid etterfulgt av samme minispill.

## 6. Bør dere lage nytt husransystem?
Anbefaling: behold og spilltest eksisterende system først. Du har foreløpig ikke pekt på et konkret problem som begrunner å erstatte det. Det har allerede mye av mekanikken et nytt system trenger. Gjør forbedringene under når prøven viser behov.

Første forbedring:
1. Velg et håndterbart sett av hus i ulike områder og kontroller inngang/utgang.
2. Bruk tre oppdragsvarianter: stille søk, større gjenstander med transport og risikofylt bolig med alarm/beboer.
3. Varier søkepunkter og innhold der det eksisterende systemet tillater det.
4. Gjør belønningen hovedsakelig til salgbart tyvegods; fjern våpen/tegninger.
5. Sett belønning og ventetid ut fra faktisk tid og nettoinntekt.
6. Prøv beboere, varsling, dødsfall, lag, bæring og samtidige oppdrag.

Lag nytt system dersom ønsket oppdragsvariasjon, synkronisering, balansering eller nødvendige feilrettinger ikke lar seg gjøre gjennom de åpne configene og integrasjonspunktene.

Et nytt system bør først bygges som én fungerende bolig med:
- Serverstyrt oppdrag og lag, reservasjon av bolig og engangsutbetaling per søkepunkt.
- Støy/alarm med forståelige årsaker.
- Sikre innganger, utganger og håndtering av dødsfall/avbrudd.
- Transport og salg av tyvegods.
- Konfigurerbare boliger, bytte og risiko.
- Logging av oppdrag, utbetalinger og feil.

Test én bolig med to lag før dere bygger ut kartet. Ikke ha to systemer aktive på samme bolig eller samme belønningsflyt.

## 7. Testplan og hva som kan vente
### Må bestås før lansering
| Område | Konkret prøve | Krav |
|---|---|---|
| Ranbetaling | Gjenta fullføringshendelser, to spillere tar samme bytte, fullt inventory | Én korrekt utbetaling; ingen uregistrert tap |
| Gjenstandstilgang | Manglende/feil/forbrukt item, handel, to samtidige starter | Riktig item gir tilgang også til ny spiller; ett item brukes maksimalt én gang |
| Butikk | Feil kode, feil butikk, tre feil forsøk, død og avbrudd | Riktig sperre og opprydding; ny spiller kan starte senere |
| Hus | To lag, to som søker samme sted, bæring, beboer, død, disconnect | Ingen duplisering, fastlåsing eller feil teleportering |
| Omstart | Restart av ressurs og planlagt serveromstart under ran/vask | Definert gjenoppretting eller kontrollert kansellering |
| Vask | Direkte SMS, utløp, delt/stjålet pakke, reconnect | Ingen doble penger; økten frigjøres; beskjed/tilgang stemmer |
| Politi | Riktig antall i tjeneste, varsel, sted og samtidige hendelser | Krav og varsler virker; belastningen er håndterbar |
| Helse | Skade, død, gjenoppliving i og utenfor interiør | Ingen softlock eller utilsiktet tap |
| Handel | Bilkjøp, faktura, butikk, heler | Riktig betaling, eierskap og lagring |
| Nye spillere | Ny karakter, telefon, ID, førerkort, finne tjenester | Spiller kan komme i gang uten administrator |

Gjør prøvene med minst to spillere, helst to lag og politi/helse. Skriv spillerantall, versjon, forventet resultat, faktisk resultat og feil på testkortet. Statisk gjennomgang og eksisterende testfiler erstatter ikke spilltest.

Pengevaskkortene uten registrert godkjenning: debug før lansering, stash-target, blipp etter henting, reconnect, resource restart, økt etter utløp, SMS uten NPC, deling og stjålet pakke. Debug er allerede av i lokal config; kontroller den aktive serveren. De tre fullførte prøvene er kartblipp, ingen doble varsler og samtidige vasker. Gjør en kort ny kontroll av disse hvis systemet er endret siden testen.

### Kan godtas midlertidig
Små visuelle avvik, engelske tekster som ikke hindrer forståelse, telefonsvarerstemme, manglende betalingsautomat-prop, begrenset antall husvarianter og mindre feil i valgfrie animasjoner. Registrer dem og prioriter senere.

Kosmetiske feil kan likevel være blokkerende dersom de skjuler knapper, lar spillere falle gjennom kartet eller hindrer kommunikasjon. Radio og skjulte nærhetsblipper trenger en funksjonskontroll selv om designet er ferdig.

### Kan utsettes eller holdes deaktivert
Storbank, togran, ekstra sideran, ny meth-kjede, museumran, selvbetjent bedriftsopprettelse, kjøre-XP, mer avhengighetsinnhold, norsk telefonsvarer og ny PC-visning av ellers fungerende boosting/racing.

Ikke godta pengeduplisering, tap av kjøpte biler, fastlåste døde spillere, feil rettigheter, omgåelige ran eller ubegrenset økonomisk uttak. Hold den berørte aktiviteten utilgjengelig til den er rettet.

## 8. Økonomi og gjennomføringsplan
Mål netto per spiller og time:
(utbetaling etter heler/vask − utstyr − øvrige kostnader − forventet tap) / samlet tid, fordelt på deltakere.

Ta med rekognosering, transport, venting, feilforsøk og salg. Mål flere gjennomføringer; ikke balanser bare ut fra maksimal safebelønning. Sammenlign med faktisk lønn/inntekt fra sivile aktiviteter og serverens priser. Ikke fastsett endelige beløp før disse dataene finnes.

Arbeidspakker med tydelige stoppunkter:
1. **Grunnlag:** velg lanseringsinnhold, avklar eiere, dokumenter forventet inntekt og rett P0-feil.
2. **Spillbar start:** godkjenn butikk, hus, dop/salg og vask.
3. **Første kjede:** butikk → varehus → ett større ran, med gjenoppretting og lagtilgang.
4. **Prøvekveld:** flere grupper og nødetater, mål inntekt, politiarbeid og hvor ofte spillere mangler noe å gjøre.
5. **Utvidelse:** juster grunnlaget, legg til neste gren/Fleeca og senere storbank.

Lanseringsmålet er 1–2 uker etter høstferien. Nøyaktig dato avhenger av hvilken høstferieuke du mener. Planlegg bakover fra den datoen: lås omfang nå, bruk første arbeidsperiode på P0 og gjenstandskoblingen, og reserver siste 3–4 dager før lansering til spilltest og feilretting. Dette er en foreslått tidsfordeling, ikke et estimat på utviklingsarbeidet. Hvis tiden ikke strekker til, utsett større ran fremfor å hoppe over testingen.

For 5–60 spillere: kontroller både en liten økt med få politi og en økt med flere samtidige lag. Ikke sett politiantall for større ran før forventet bemanning er kjent. Start med et begrenset antall aktive hovedran og juster etter tilgjengelig politi; hold egnede inntektsaktiviteter tilgjengelige mellom disse. Ikke hev at løsningen tåler 60 spillere før belastningen er prøvd eller observert.

## 9. Trello-opprydding som foreslås
Behold systemlistene som kategorier og bruk tydelig status på kortene: planlagt, under arbeid, klar for test, godkjent og utsatt. Hvert lanseringskort bør ha ansvarlig, avgrensning, avhengigheter og konkrete testkrav. Slå sammen eller forklar overlappende butikk- og radiokort.

Opprett et samlet lanseringskort med P0-testene. Arkiver først som avsluttet når resultatet er dokumentert; bruk «utsatt» for arbeid som bevisst flyttes. Denne gjennomgangen har ikke endret Trello.

## 10. Avklaringer som påvirker neste versjon
- Nøyaktig lanseringsdato/høstferieuke og forventet politi i tjeneste. Spilleranslaget er avklart til 5–60.
- Om adgangsgjenstander skal forbrukes, og om både juvel og transport skal være krav til Fleeca. Gjenstandsbasert tilgang er avklart.
- Resultatet av en prøverunde med dagens husran; foreløpig finnes ingen begrunnelse for full erstatning.
- Nettoinntekt fra sivile jobber og ønsket økonomisk nivå.
- Om alle hovedran skal være obligatoriske, eller om juvel/transport kan være alternative grener.
- Hvem som kan utvikle og teste, og hvilke ran som allerede fungerer i den aktive serveren.

## Vedlegg: alle Trello-kort
Statusen under er hentet fra brettet 3. oktober 2026. Arkivert og fullført er separate egenskaper.

### TRENGS Å TESTES

- [Debug-modus av før lansering](https://trello.com/c/A4Jnl908): arkivert; ikke markert fullført. Sett Config.Debug = false og Config.DebugSeconds = false i shared/config.lua. Med debug på varer en vask 15-25 sekunder og stashen expire etter 30 sekunder.
- [Stash target zone vises når klar](https://trello.com/c/Y8UQszEC): arkivert; ikke markert fullført. Start en vask, vent til stashen er klar, og verifiser at ox_target interact-sone vises på stash-lokasjonen.
- [Blipp vises på kartet](https://trello.com/c/C3rq8hLc): arkivert; markert fullført. Verifiser at område-blipp og senterpunkt vises på kartet når stashen er klar.
- [Blipp forsvinner når stash er hentet](https://trello.com/c/Zh3K7Cxq): arkivert; ikke markert fullført. Hent pakken og verifiser at radius-blipp og senterpunkt-blipp forsvinner fra kartet.
- [Blipp gjenopprettes ved reconnect](https://trello.com/c/AZLTOYSH): arkivert; ikke markert fullført. Ha en aktiv klar stash, disconnect og reconnect, verifiser at blipp vises igjen automatisk.
- [Blipp gjenopprettes ved resource restart](https://trello.com/c/GLuGGFan): arkivert; ikke markert fullført. Ha en aktiv klar stash, gjør restart av ressursen, verifiser at blipp vises igjen for online spillere.
- [Session cleares ved stash expiry](https://trello.com/c/5ZKBPc5G): arkivert; ikke markert fullført. La stashen expire uten å hente den, verifiser at spiller kan starte ny vask fra NPC.
- [SMS-triggerflyt uten NPC-besøk](https://trello.com/c/n4afnNs0): arkivert; ikke markert fullført. Ha kontaktnummeret lagret fra tidligere, send en vaske-melding direkte i meldingsappen, verifiser at session starter innen 30 sekunder.
- [Del pakke med annen spiller](https://trello.com/c/9UjVGh5l): arkivert; ikke markert fullført. Klikk Del pakken med noen i NPC-dialogen, velg en online spiller, verifiser at den andre spilleren får blipp og SMS og at de kan hente pakken.
- [Stolen notification](https://trello.com/c/81KHarDk): arkivert; ikke markert fullført. La en annen spiller tømme stashen din, verifiser at eier får SMS med Noen kom før deg og at blipp fjernes.
- [Ingen doble varsler](https://trello.com/c/2EnTIELR): arkivert; markert fullført. Gå gjennom hele vask-flyten og verifiser at spilleren ikke får doble push-varsler i lb-phone.
- [To samtidige vasker](https://trello.com/c/mjANlEX0): arkivert; markert fullført. To spillere starter vask på samme tid, verifiser at begge får separate stash-lokasjoner uten konflikt.

### KONSEPT

- [LITE OPPE I GOL](https://trello.com/c/aANmsjiN): markert fullført
- [MER BALANSERT ØKONOMI](https://trello.com/c/Ru0f3U8x): ikke markert fullført

### BEDRIFTER

- [POLITI - Eier:](https://trello.com/c/O1pXbI0j): markert fullført
- [AMBULANSE - Eier:](https://trello.com/c/dYmUOmsc): ikke markert fullført
- [AUTO BODY SHOP - Eier:](https://trello.com/c/UaOjHUo7): ikke markert fullført
- [ROUTE 68 MEKANIKER - Eier:](https://trello.com/c/0h6mcj4C): ikke markert fullført
- [KEBAB - Eier:](https://trello.com/c/0diSnD6i): ikke markert fullført
- [PIZZATHIS - Eier:](https://trello.com/c/08hj8X1B): ikke markert fullført
- [ADVOKAT - Eier:](https://trello.com/c/rT2CsQxn): ikke markert fullført
- [EIENDOMSMEGLER - Eier:](https://trello.com/c/8pCMbzS9): ikke markert fullført
- [PDM - Eier:](https://trello.com/c/jmRKYswE): ikke markert fullført
- [LUX - Eier:](https://trello.com/c/d6zl2jA2): arkivert; ikke markert fullført
- [SSV - Eier:](https://trello.com/c/XJo5YOmh): arkivert; ikke markert fullført

### MATBEDRIFTER

- [TILKALLE EN PED FOR Å GI HAN MAT](https://trello.com/c/pgZ6W0kU): arkivert; ikke markert fullført

### POLITI

- [NY STASJON](https://trello.com/c/KW2Ldfdh): arkivert; ikke markert fullført

### HELSE

- [Sett opp ambulanse scriptet](https://trello.com/c/QryM8Cu6): ikke markert fullført

### DRUG

- [Meth](https://trello.com/c/N6SJblQR): ikke markert fullført
- [XP SYSTEM PÅ SALG AV DOP, JO MER DU KJØPER JO MER PENGER FÅR MAN](https://trello.com/c/PoWMfO3K): arkivert; ikke markert fullført

### ITEMS

- [En laptop item som kan ha hacking og racing på seg og installeres ved forskjellige minnepinner man må enten lage eller finne](https://trello.com/c/WjV0S3Ep): ikke markert fullført

### MÅ FIKSES

- [Butikkran oppdatering når butikken ranes går gitter ned og et lite kort spawnes på random plassering inne i butikken, det er to ting som er standard plassert og det er en keypad som åpner porten, for at dette skal fungere krever man kortet som er random plassert](https://trello.com/c/U5Vzl9WG): arkivert; ikke markert fullført
- [CUSTOM CARDEALER SCRIPT](https://trello.com/c/SZhc1ecE): ikke markert fullført
- [AIR DROP ISTENDEFOR VÅPEN BENK](https://trello.com/c/OvDltcKd): ikke markert fullført

### RAN

- [BUTIKKRAN](https://trello.com/c/XIRFWK82): ikke markert fullført
- [VAREHUS RAN](https://trello.com/c/IigdJFdL): ikke markert fullført
- [MUSEUMRAN](https://trello.com/c/PfMGgrO0): arkivert; ikke markert fullført
- [JUVELRAN](https://trello.com/c/6FcJr5Fl): ikke markert fullført
- [PENGETRANSPORT](https://trello.com/c/i5amkefx): ikke markert fullført
- [FLECCA RAN](https://trello.com/c/zJtH1XJD): ikke markert fullført
- [STORBANK RAN](https://trello.com/c/MPX1dBbF): ikke markert fullført

### SIDE RAN

- [HUSRAN](https://trello.com/c/axEBGTQN): ikke markert fullført
- [TOG RAN](https://trello.com/c/UPIbVRXG): ikke markert fullført
- [ATM RAN](https://trello.com/c/b7MVwqc6): ikke markert fullført
- [POSTKASSE RAN](https://trello.com/c/d93l48JV): ikke markert fullført

### BOOSTING

- [Egen pc på en plassering hvor man kan aktivere oppdrag etc for å booste på en dui pc ikke som item](https://trello.com/c/aI3yW62n): ikke markert fullført

### RACING

- [EGEN APP I EN PC SOM INSTALLERES VED Å BRUKE USB](https://trello.com/c/ES98EiUJ): ikke markert fullført

### TELEFON - RADIO

- [Vegvesen app](https://trello.com/c/yT5GsBPm): arkivert; ikke markert fullført
- [Tauefirma app](https://trello.com/c/lzjzBXA1): ikke markert fullført
- [En knapp på vær profil hvor det står tilkall til avhør, når den klikkes sendes det en melding til lb phone «Politiet. Du er innkalt til et avhør på politistasjonen i sentrum»](https://trello.com/c/vfiMxi9S): arkivert; ikke markert fullført
- [Gjør slik at serveren sender en mail til alle nye spillere. "Førerkort får du hos statens vegvesen, sjekk appen for mer info"](https://trello.com/c/rP4oIq5n): arkivert; ikke markert fullført

### FORSLAG

- [Egen prop for betalingsautomat som står rundt om og når noen skal belaste en kunde så tar han å velger kort og tar target på kortautomaten og betaler slik](https://trello.com/c/sGDLZF4h): ikke markert fullført
- [Lage en «undervisning» ui når man er helt ny på serveren. Her skal det stå hvordan man søker jobb, hvor man finner bedrifter når man ikke finner de på kartet, hvor man får førerkort](https://trello.com/c/fVgJBRcx): arkivert; ikke markert fullført
- [Istedenfor at politiet kan taue inn bilen så sender man en melding til tauebil firma som får en dispatch/ melding om at det er en bil som trenger tauing også kan de hente den.](https://trello.com/c/a2d8wHUS): ikke markert fullført
- [Mulighet til å opprette egen bedrift, valg av mat bedrift - du får tilgang til utility kitchen sin kitchens maker og det legges automatisk inn i filene. For andre bedrifter kan personen velge hvor hen ønsker sjefsmeny, et stash, klesskap](https://trello.com/c/iD1tEbj7): ikke markert fullført
- [Fiske script](https://trello.com/c/H21TAKS2): ikke markert fullført
- [Bytte ut telefonsvarer med en norsk stemme](https://trello.com/c/JrdPPFDK): ikke markert fullført

### ANNET

- [XP SYSTEM FOR KJØRING - FÅR MINDRE STRESS NÅR MAN KJØRER](https://trello.com/c/saGkOedL): arkivert; ikke markert fullført

### VÅPEN

Ingen kort.

### TRENGER

- [PDM FRA FM SHOP](https://trello.com/c/g75pBghx): arkivert; ikke markert fullført

### FERDIG

- [SALG SYSTEM - SENKE PRISEN](https://trello.com/c/V96cs10S): markert fullført
- [Politi og helse helikopter samt uttak for dette.](https://trello.com/c/1umOXazr): markert fullført
- [FIKSE AT NÅR MAN KJØPER BIL KOMMER DEN IKKE I EN UKJENT GARASJE MEN I POLITI GARASJEN](https://trello.com/c/s4YnUvU1): markert fullført
- [Ny Radio for nødetat og sivil`? - trenger testing](https://trello.com/c/FpKVoj5m): markert fullført
- [NY UI FOR BILKJØP / BILDER TIL BILENE](https://trello.com/c/KNx2Mka8): markert fullført
- [En ny visning av /Meg meldingene](https://trello.com/c/ggcPVaPI): markert fullført
- [Fiks at target fungerer på npc-er (shift_drugsales)](https://trello.com/c/NylqVMTc): markert fullført
- [Fiks lokasjon på weed](https://trello.com/c/rF55AkRj): markert fullført
- [CUSTOM RECOIL PÅ VÅPNENE SOM SKAL BLI BRUKT PÅ SERVEREN](https://trello.com/c/lojyTo0V): markert fullført
- [Weed](https://trello.com/c/rIozsRJt): markert fullført
- [PDM mlo](https://trello.com/c/AoNWU6rh): markert fullført
- [En elektronikk butikk](https://trello.com/c/kR7hWcHy): markert fullført
- [PENGEVASK](https://trello.com/c/gzBXjGEe): markert fullført
- [Nytt radio script - kan bruke gratis eller custom](https://trello.com/c/X7DcsOcC): markert fullført
- [SJEKK ID SYSTEM - Discord id ikke fivem navn - testing](https://trello.com/c/LPIvtkOm): markert fullført
- [Rep kit fikser kun motor ikke hjul, og karroseri](https://trello.com/c/boCfXbv4): markert fullført
- [EN VIPPS/FAKTURA APP](https://trello.com/c/DQPyXSfJ): markert fullført
- [FUNGERENDE STRESS SYSTEM](https://trello.com/c/YZNfqwj1): markert fullført
- [Custom ui på klesmenyen](https://trello.com/c/OkPTsmsL): markert fullført
- [ENKLERE BUTIKKRAN](https://trello.com/c/eYbG2DMd): markert fullført
- [Fikse at når man trykker "bruk" på telefonen eller tableten til lb-phone/ tablet så åpnes den](https://trello.com/c/bjxLgIX7): markert fullført
- [FIKSE UTSTYRLAGERET](https://trello.com/c/Q83SD07k): markert fullført
- [Fiks de ødelagte delene i ox_lib designet](https://trello.com/c/OpDTAUvV): markert fullført
- [En rambokk](https://trello.com/c/kLaSJCtx): markert fullført
- [Fiks slik at man må ta items fra butikken ned til handle kurven og at man ikke kan dra det direkte inn i inventoryet](https://trello.com/c/ZBMDXPyW): markert fullført
- [LB TABLET](https://trello.com/c/ffJ9ehLp): markert fullført
- [At politimesteren kan sette gjeng til andre spillere fra sjefsmenyen, kun valgte gjenger som kommer fra configen](https://trello.com/c/XYcel57Z): markert fullført
- [SNUS - AVHENGIGHET - FÅR RANDOM BLACKOUTS OG MYE STRESS VED AT DET ER LENGE SIDEN MAN HAR BRUKT DET](https://trello.com/c/8DeRe9dZ): markert fullført
- [RØYK - FÅR RANDOM BLACKOUTS OG MYE STRESS VED AT DET ER LENGE SIDEN MAN HAR BRUKT DET](https://trello.com/c/UwMYhCWw): markert fullført
- [At man får midlertidig førerbevis når man spawner inn for første gang](https://trello.com/c/AMcwOrl6): markert fullført
- [SHIFT PAYMENT - BEDRIFTSSYSTEM REWORK](https://trello.com/c/ibqlD46P): markert fullført. Full rework av Shift Payment til et rent bedriftssystem. Inspirasjon: https://www.youtube.com/watch?v=YpI64iCAjsU (uten management-delen).
- [Gjøre bildet på førerkortet og id-kortet transparent](https://trello.com/c/fXoeksPK): markert fullført
- [NYTT INVENTORY - UTEN KLÆR SOM ITEM](https://trello.com/c/3pATFtUL): markert fullført
- [LB PHONE](https://trello.com/c/JJVpe4d4): markert fullført
- [Endre prisen for å ta teori prøven på de forskjellige klassene](https://trello.com/c/HLcJpcAm): markert fullført
- [LB-TABLET POLITI APPEN](https://trello.com/c/KiBU9ybx): markert fullført
- [Fiks på lovdata på mdt-en](https://trello.com/c/PwoitNi5): markert fullført
- [COKE](https://trello.com/c/5x8rzJhL): markert fullført
- [Gule sider app](https://trello.com/c/0AdqbJXt): markert fullført
- [At man kun får "midlertidig førerbevis" når man har spawnet inn og "midlertidig førerbevis  (utløper)" når "midlertidig førerbevis" har utløpt](https://trello.com/c/vmx9B8jN): markert fullført
- ["id" lisensen blir til "Norsk statsborger"](https://trello.com/c/M8Wl2YiR): markert fullført
- [DMV - AT MAN IKKE FÅR FØRER KORT FØR MAN ER HELT FERDIG MED OPPKJØRING](https://trello.com/c/CCBNxRE6): markert fullført
- [ENDRE BLIP FUNKSJONER PÅ ALT - JO NÆRMERE DU ER DEN BLIPEN SÅ KOMMER DEN OPP](https://trello.com/c/5Te5imAx): markert fullført
- [FJERNE AI LASTEBILJOBB](https://trello.com/c/Yc7i5cIy): markert fullført
