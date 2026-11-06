# Radioverksted

Start fra prosjektroten:

```powershell
node 'resources/[voice]/shift_radio/preview/server.cjs'
```

Åpne http://127.0.0.1:4317. Tjenesten er bare tilgjengelig på denne maskinen.

- Radioen bruker det originale vedlagte bildet i `build/radio-shell.png`. CSS plasserer bildet uten å endre det.
- `build/radio.js` er det nye, lesbare grensesnittet. Det bruker ressursens eksisterende NUI-meldinger og callbacks for kanalvalg, volum og innstillinger. Den gamle Svelte-bundlen lastes ikke lenger.
- Radioen kan stå på opptil 3 kanaler: én TX og resten RX. Trykk på et kort for å åpne kanalsiden med medlemmer. De to venstre sideknappene endrer volumet på kanalen som er åpen, ellers på TX-kanalen.
- Fargene følger `ox_lib/web/src/theme/tokens.ts`: bakgrunn `#080C12`, panel `#0c1119`, aksent `#00B4C8` og dyp aksent `#00818F`. Avkrysningsbokser og størrelsesmeny tegnes i grensesnittet; kanalfeltet har én diskret fokusmarkering.
- I FiveM kommer tilkoblingslyden fra radioens eksisterende native lyder, og send-/mottaksklikk og taleeffekt fra pma-voice. Manglende lydinnstilling får nå standardverdien på; et lagret av-valg bevares. Nettleseren simulerer tilkoblingslyd og bruker kopier av pma-voices klikkfiler for taleprøven. Knappelydene genereres lokalt med Web Audio.
- Kanallistene vises også utenfor radioen (overlay til venstre) med demodata. Én demoperson starter og slutter å snakke hvert 2,6. sekund. «Hold for å teste tale» markerer deg selv som talende på TX-kanalen; den bruker ikke mikrofonen.
- De fysiske sideknappene i bildet har usynlige trykkflater. Tilkobling og frakobling bruker én knapp. Ingen rullefelt eller stripete dekor vises på hovedsiden.
- Se `../RADIO_HOYTTALER.md` for kanalminne per gjenstand, radioer på bakken, øreplugg, aktivering og flerspillertest.
- Tilbakeknappen vises uavhengig av batteri og kanalstatus. Den går fra innstillinger til hovedsiden og lukker radioen fra hovedsiden i FiveM.
- Forhåndsvisningen bruker demodata og simulerer tilkobling/frakobling lokalt. Ingen handlinger utføres mot spillserveren. «Test med tomt batteri» lar deg kontrollere tilbakeknappen uten strøm.
- Endringer i build-mappen oppdaterer radioen automatisk. Endringer i selve verkstedsiden krever oppdatering av nettleseren.
- Kommentarer lagres i `preview/comments.json`. Bruk kopierknappen og lim inn i chatten, eller be agenten lese filen.
- Ingen serverressurser startes på nytt av forhåndsvisningen. Endringene må også prøves i FiveM før endelig bruk.
