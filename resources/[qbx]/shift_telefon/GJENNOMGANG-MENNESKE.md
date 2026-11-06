# iFruit gjennomgått som et menneske (2026-10-21)

Telefonen er gått gjennom slik en vanlig spiller tenker: «jeg vil gjøre X, hva gjør jeg, og hva stopper meg?».
Alt under er det som står i veien. Ingenting her er rettet ennå. Det er forslag, og du bestemmer.
Feilene fra feilrunden samme dag er rettet (se slutten).

Merket slik: **[STOPPER]** = personen får ikke gjort det de vil, **[FORVIRRER]** = det går, men folk står fast eller gjør feil,
**[MANGLER]** = noe folk forventer av en telefon som ikke finnes.

---

## 1. «Jeg er i trøbbel, jeg ringer 112»

> **Bygget 2026-10-21:** 112 (politi) og 113 (ambulanse) virker fra tastaturet og fra «Nødsamtale» på PIN-skjermen
> uten kode. Svarer ingen (eller ingen er på vakt), får etaten et varsel i ps-dispatch med posisjonen, og den som ringer
> får vite det. Punktene under er slik det var før.

- **[STOPPER] Nødnumre finnes ikke.** Taster du 112, 113 eller 110 får du opptattsignal og samtalen legges på. Politi og
  ambulanse nås bare via Telefon → Kontakter → Bedrifter → Politi. Det er det første et menneske prøver i en krise, og
  da bør det virke. Forslag: 112 = politi, 113 = ambulanse (110 = brann hvis dere har det), som kortnummer som ringer
  `job:police` / `job:ambulance`. De bør også virke uten PIN (fra låseskjermen) og uten dekning.
- **[FORVIRRER] Ingen på vakt gir bare opptattsignal.** Det er realistisk, men for 112 bør det gå til en «sentral»
  (melding til alle i jobben, eller en dispatch i ps-dispatch) i stedet for å bare legge på.

## 2. «Telefonen ringer!»

- **[STOPPER] Du kan ikke klikke «Svar» når telefonen er lagt bort.** Den titter opp nede til høyre med anropet, men
  telefonen har ikke musa da. Det eneste som virker er Enter (svar) eller Backspace (avvis), og det står ingen steder.
  Folk klikker på den grønne knappen, ingenting skjer, og det slutter å ringe. Forslag: én liten linje på kortet
  («Enter for å svare»), eller la M åpne telefonen rett i samtalen. Regelen om ingen tastehint gjør at dette er
  din beslutning.
- **[FORVIRRER] Backspace avviser også når du er i pausemenyen eller i en annen meny.** Backspace betyr «tilbake» i
  mange menyer i GTA, så det er lett å avvise en samtale ved et uhell.
- **[FORVIRRER] Ikke forstyrr stopper lyden, men samtalen vises fortsatt.** På en ekte telefon går samtalene da rett
  til talepost. Folk tror Ikke forstyrr er av når det fortsatt «ringer» på skjermen.

## 3. «Hvem var det som ringte meg? Jeg vil lagre nummeret»

> **Bygget 2026-10-21:** Et trykk på en rad i Anrop åpner valg (Ring, Send melding, Lagre kontakt, Blokker), og
> telefonknappen på raden ringer. I en tråd med et ukjent nummer står «Ikke i kontaktene dine · Lagre» øverst.

- **[STOPPER] Du kan ikke lagre et nummer fra anropslisten.** Trykker du på en rad i Anrop, ringer telefonen med en
  gang. Det finnes ingen detaljside med «Lagre kontakt» eller «Send melding». Da må folk huske eller skrive ned
  nummeret og taste det inn på nytt i Ny kontakt.
- **[FORVIRRER] Et trykk på en rad i Anrop ringer med en gang.** Det er lett å ringe noen ved et uhell. Forslag: et
  trykk åpner detaljer, og telefonknappen ringer.
- **[STOPPER] I en meldingstråd fra et ukjent nummer er det ingen knapp for å lagre kontakten.** Øverst står bare
  nummeret. Delte kontaktkort kan nå lagres med ett trykk, men ikke den du faktisk skriver med.

## 4. «Jeg vil sende en melding»

- **[MANGLER] Du kan ikke slette en samtale, slette én melding eller gå ut av en gruppe.** Det er noe av det første folk
  prøver å gjøre (spesielt etter RP der de vil «fjerne bevis»). Du kan heller ikke gi en gruppe et navn.
- **[FORVIRRER] Ny melding krever 8 sifre for et nummer som ikke er lagret.** Korte nummer (bedrifter, NPC-er) kan ikke
  skrives inn.
- **[FORVIRRER] «Lest» oppdateres ikke mens samtalen er åpen.** Du ser «Levert» til du går ut og inn igjen.
- **[FORVIRRER] Trykker du på et meldingsvarsel, kommer du til Meldinger-lista, ikke til den samtalen.** Folk forventer
  å komme rett inn i tråden de fikk melding i.
- **[FORVIRRER] «Send melding» fra en Torget-annonse sender annonsekortet med en gang**, før du har bestemt deg.

## 5. «Jeg vil ta et bilde og vise det til noen»

- **[FORVIRRER] Kameraet tar musa, og du kommer bare tilbake til pekeren med Alt.** Uten hint vet ingen det. Folk
  sitter fast i kameraet og trykker Escape (som lukker hele telefonen).
- **[FORVIRRER] Alt er også radiotasten i pma-voice.** Med radiokanal på sender du et kort klikk på radioen hver gang
  du bytter peker. Jeg har ikke endret dette: tasten må du velge. Forslag: sett standardtasten til noe annet enn Alt,
  eller godta det, siden lb-phone gjorde det samme.
- Deling av bilder virker nå: i melding, eller rett inn i Bilder hos noen i nærheten.

## 6. «Jeg vil lukke det jeg holder på med»

- **[STOPPER] Escape lukker hele telefonen**, også når et ark eller en dialog er åpen (bare fullskjermkameraet og PIN-skjermen tar Escape selv).
  Folk bruker Escape som «tilbake» og mister det de skrev. Forslag: Escape lukker det øverste arket eller dialogen,
  så går det ett steg tilbake i appen, og først da lukkes telefonen.
- **[FORVIRRER] Det finnes ingen fast tilbake-knapp.** Noen apper har pil øverst og noen har faner. Hjemstreken nederst
  tar deg helt hjem, og den er usynlig til musa er nær bunnen.

## 7. «Jeg har ikke telefon / den virker ikke»

- **[FORVIRRER] M uten telefon gjør ingenting, helt stille.** Du ville ha det slik, men en ny spiller tror da at tasten
  er feil. Forslag: ett lite varsel «Du har ingen telefon».
- **[FORVIRRER] Våt telefon, ingen dekning og håndjern sier ifra én gang, så er telefonen bare borte.** Det er greit,
  men folk prøver igjen og igjen uten å vite hvor lenge den er våt (60 sekunder).

## 8. «Jeg vil betale noen»

- **[FORVIRRER] I Overfør finner du bare folk på navn, eller på nummer hvis de er lagret som kontakt.** Det er riktig for
  personvernet, men en nordmann tenker «Vipps til nummer». Kjenner du bare nummeret, må du lagre kontakten først.
  Forslag: en knapp «Betal» på kontaktsiden og i meldingstråden, som åpner Overfør med personen ferdig valgt.
- **[FORVIRRER] Gebyret vises først etter at du har sendt** (1 % når du sender over 20 000 kr til samme person samme døgn). Har du akkurat nok
  penger, kommer bare «Ikke nok penger».

## 9. «Jeg vil kjøpe aksjer»

- Kurtasje (1 %), grense per aksje og grense per handel står nå på kjøpsskjermen, og «Maks» stemmer.
- **[FORVIRRER] Prisen vises i hele kroner.** En aksje til 1,37 kr står som «1 kr».
- **[FORVIRRER] Kursen beveger seg bare hvert tiende minutt.** Når appen er åpen, oppdateres den hvert minutt uten at
  det skjer noe, så folk tror den har hengt seg.

## 10. «Jeg vil legge ut noe på Lifeinvader»

- **[STOPPER] Du kan ikke poste bare et bilde.** «Del» er grå uten tekst.
- **[FORVIRRER] Du kan ikke redigere et innlegg**, bare slette det.
- **[FORVIRRER] Bedriftskontoen** kan bare sjefen endre nå (navn, @ og bilde). Andre ansatte får en tydelig beskjed.

## 11. «Jeg vil ha telefonen min slik jeg vil»

- **[MANGLER] Appene kan ikke flyttes på hjemskjermen**, og det finnes ingen mapper.
- **[MANGLER] Notater har faste mapper** (Jobb, Handleliste, Privat). Du kan ikke lage egne.
- **[FORVIRRER] Kalenderen viser bare de neste 60 dagene**, og tidene går i faste steg.
- **[MANGLER] Du kan ikke skjule innholdet i varsler på låseskjermen.** Den som tar telefonen din, ser meldingene uten
  PIN.
- **[FORVIRRER] Ringe- og varselvolum kan ikke stilles.** GTA-lydene har fast styrke. Glidebryterne er fjernet, og det
  som virker er Lydløs (eller volumknappen helt ned).

## 12. «Jeg skal legge igjen en beskjed»

- Talepost virker nå. Svarer ikke personen etter 60 sekunder, eller avviser hen, spilles hilsenen og så tas
  beskjeden opp.
- **[FORVIRRER] Det ringer i 60 sekunder før taleposten tar over.** Vanlig er rundt 25–30 sekunder, og de fleste legger
  på før.
- **[FORVIRRER] Hilsenen tar rundt 15 sekunder** (lb-phone sine klipp med hele nummeret lest opp).
- **[FORVIRRER] Er personen av eller uten dekning, blir det opptattsignal og ingen talepost.** Det var ditt valg, men
  det er nettopp da folk vil legge igjen beskjed.
- Opptaket bruker mikrofonen i telefonen (NUI). Det må testes i spillet før folk stoler på det.

---

## Rettet i feilrunden (samme dag)

PIN kan ikke omgås og sperres lenger for hver runde med feil, skjult nummer holder seg skjult i loggen, og blokkering
virker for anrop, grupper og innboksen. Du hører folk igjen etter at de har slått av demp, lyttere ved høyttaleren
mister ikke sin egen samtale, og det er en grense på antall anrop per minutt. En 1:1-samtale blir en ny gruppe når du
legger til folk. Bilder i meldinger må være fra Fivemanage, og telefonen kan nås uten at den åpnes først. Banksøket
viser ikke fremmedes nummer, og «Del» virker (melding eller i nærheten). Fremmede vises som «Person i nærheten».
Lifeinvader-blokkering virker, og det kommer ikke flere varsler av å like og fjerne like om igjen. Crypto bygger på
laveste saldo siste døgn, flytter seg høyst 2 % per oppdatering og har kurtasje og grense per aksje. Fruitcoin gir
ikke lenger sikker gevinst. Vann slår av telefonen også i lomma, og samtalen slutter når telefonen er borte eller du
dør. PIN-bryteren virker, rask PIN-tasting virker, og «Legg til i samtalen» har søk. Bakgrunn kan velges fra alle
bilder, «Om iFruit» viser ekte tall, samtaletimeren går riktig, og talepost er bygget.
