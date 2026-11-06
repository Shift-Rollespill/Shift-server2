# Radio som fysisk gjenstand

Hver radio har sin egen `metadata.radioId`, `radioChannel` og `radioVolume`. Kanal og volum følger gjenstanden ved dropp, plukking opp, overføring og lagring. Eksisterende metadata beholdes. Radioer er ikke lenger stabelbare; gamle stabler må deles opp i egne plasser før bruk.

En radio på bakken vises som `prop_cs_hand_radio`, og lyden kan høres inntil **8 meter** unna. Modellen vises for spillere innenfor 40 meter og fjernes ved plukking opp eller når droppet forsvinner. Vanlig ox_inventory-dropp brukes fortsatt til å plukke opp gjenstanden. Modellen er lokal på hver klient, så den lager ikke ekstra nettverksobjekter.

En innstilt radio i lomma fungerer også som høyttaler. Høyreklikk radioen i inventaret og velg **Åpne tilbehørslomme**. Dra **`radio_earpiece`** inn i den ene plassen for å koble den til akkurat denne radioen. Lommen godtar bare ørepluggen. En løs øreplugg i inventaret har ingen effekt. Tilbehøret lagres i radioens egen ox_inventory-container og følger med ved overføring, dropp og omstart. Med tilkoblet øreplugg hører bare bæreren radiolyden; på bakken er høyttaleren stille. Ta ørepluggen ut for å bruke høyttaleren igjen. Vanlig bruk av radioen åpner fortsatt radiogrensesnittet. Gjenstanden er definert i ox_inventory; plassering i butikker eller annen utdeling er ikke lagt til.

En innstilt radio som plukkes opp kan fortsatt motta kanalens lyd. Å stille inn en ny begrenset kanal kontrolleres på serveren mot jobb/gjeng. Ved åpning forsøkes vanlig tilkobling for sending, med de eksisterende kanalbegrensningene. Det er mulig å slå av en plukket radio uten å ha tillatelse til å sende på kanalen.

## Lyd og opprydding

Serveren henter radioer fra faktiske spillerinventarer og bakkeinventarer. Radioer i oppbevaring sender ikke ut lyd. Andre spillinstanser holdes atskilt. Pma-voice får mottakere uten sendetilgang; tale sendes dit bare mens senderen bruker radioknappen. Vanlig tale, telefon og aktive radiokanaler beholder prioritet. Muting bevares.

Dette bruker én Mumble-talestream per person. Høyttaleren simuleres med avstandsdemping, stereoretning og radiofilter, med [FiveMs submix-kanaler](https://github.com/citizenfx/fivem/blob/master/ext/native-decls/SetAudioSubmixOutputVolumes.md). Det er ikke en separat kopi av samme stemme fra hvert enkelt objekt. Ved flere hørbare radioer med samme sender velges den sterkeste, for å unngå dobbel lyd. Tale fra en fysisk nær sender prioriteres som vanlig nærhetstale. Vegger gir ikke en egen dempingsberegning i denne versjonen.

Inventar/posisjon oppdateres hvert 500 ms; lydstyrke og retning hvert 100 ms ved aktiv mottaking. Maks fem ekstra submikser gjenbrukes. Utlogging, kanalskifte, plukking opp og ressursstopp rydder opp i mottakere og volumnivåer. Det lagrede kanalvalget nullstilles bare når radioen kobles fra med knappen, ikke når gjenstanden forlater inventaret.

## Aktivering og kontroll

Endringene berører **ox_inventory**, **pma-voice** og **shift_radio**. Gjør en kontrollert serveromstart for å laste item-definisjonen, inventareksporten og stemmekoblingen sammen. Ingen omstart av spillserveren er utført av denne endringen.

Automatiske tester kjøres fra prosjektroten:

```powershell
lua 'resources/[voice]/shift_radio/tests/speakers_test.lua'
lua 'resources/[voice]/shift_radio/tests/voice_bridge_test.lua'
```

69 kontroller dekker kanalminne, metadata, tillatelser, dropp/plukking opp, øreplugg, oppbevaring, rekkevidde, spillinstanser, PTT, volumnivåer og lydprioritet. Native lydkall er erstattet med testfunksjoner. Nettleserforhåndsvisningen tester bare grensesnittet, ikke Mumble eller bakkeobjektene.

Prøv dette med minst to spillere etter omstart:

1. Still en radio på en kanal, legg den på bakken, og la en annen spiller sende på kanalen på avstand. Kontroller modell, lyd uten radio i inventaret, avstand og stereoretning.
2. Plukk opp radioen med en annen spiller. Kanal og volum skal følge gjenstanden, og modellen skal forsvinne.
3. Åpne radioens tilbehørslomme fra høyreklikkmenyen. En løs øreplugg skal ikke endre lyden. Dra den inn mens sending pågår: bare bæreren skal høre radioen. Prøv et annet item; det skal avvises. Ta ørepluggen ut og kontroller at høyttaleren kommer tilbake.
4. Dropp radioen med ørepluggen tilkoblet: den skal være stille. Plukk den opp med en annen spiller og kontroller at ørepluggen følger med og lyden bare høres av den nye bæreren. Prøv også etter lagring og serveromstart.
5. Koble fra, flytt radioen til oppbevaring og prøv separate routing buckets. Det skal ikke komme lyd fra disse kildene.
6. Slipp radioen mens PTT holdes, slipp PTT, og prøv telefon/nærhetstale etterpå. Ingen stemmetarget eller volumoverstyring skal henge igjen.
7. Prøv to radioer på ulike kanaler, samt en radio som er innstilt på en begrenset kanal. Mottak, sendeadgang og av-knappen må kontrolleres separat.

Disse flerspillertestene er fortsatt nødvendige før funksjonen kan regnes som verifisert inne i spillet.

## Oppdatering 19. september

Radioen lar bevegelsestaster gå videre til spillet mens grensesnittet er åpent. Kanalfeltet tar bare heltall. Klokken formateres med Europe/Oslo i grensesnittet, inkludert sommer- og vintertid. Innstillingen for radio- og knappelyd og flyttehjelpeteksten er fjernet.

Ved innlogging gjenopptas den første innstilte radioen i inventaret (laveste plassnummer), dersom kanalen er tillatt. Kanal 0 forblir avslått. Bakkelyden har 1,5 ganger nivået ved kilden, begrenset til 100 %, og lineær avstandsdemping. Samme submiks påføres ikke på nytt ved hver lydoppdatering. Dette må fortsatt kontrolleres med faktisk Mumble-lyd i spillet.

## Flere kanaler samtidig (20. oktober)

Design: Figma «Shift Radio – flerkanal» (`HmPECX5RMcdW2YmPzh3oGI`).

En radio kan stå på opptil **5 kanaler** (`Shared.MaxChannels`). Med flere enn 3 kanaler blir kortene på radioen én linje hver. Den første kanalen er **TX**: radioknappen (PTT) sender alltid her, og det er denne kanalen pma-voice har som radiokanal. De andre er **RX**, altså bare lytting. Bytt TX med mikrofonknappen på kanalsiden eller i overlayet. Da blir den gamle TX-kanalen en RX-kanal.

- Kanalene lagres på gjenstanden: `metadata.radioChannel` (TX), `radioVolume` (TX-volum) og `metadata.radioRx = { {channel, volume}, ... }`. De følger radioen ved dropp, overføring og omstart, akkurat som før.
- RX-lyd bruker den samme høyttalerruten som ørepluggen (`setRadioSpeakerRoutes`). Eieren hører RX-kanalene direkte i øret med eget volum per kanal. Uten øreplugg hører folk i nærheten alle kanalene fra lomma eller fra bakken. Med øreplugg hører bare eieren.
- Private ruter (øreplugg og RX) har nå så lang rekkevidde at de ikke faller ut når eieren kjører fort mellom to oppdateringer.
- Begrensede kanaler sjekkes også for RX. Uten tilgang blir kanalen stille og vises ikke i listene.
- Kanallistene (`server/roster.lua`) bygges på serveren, fra radioen spilleren bruker. Navnet er «Etternavn. F» fra karakteren. Kallesignalet kommer fra lb-tablet via `exports.shift_dutygps:getCallsignInfo`, og fargen fra `Config.CallsignColors` i shift_dutygps, som er samme farge som blipen på kartet. Uten kallesignal vises bare navnet, med grå farge. Hver spiller får bare listene for sine egne kanaler.
- Hvem som snakker, kommer fra pma-voice (`pma-voice:radioTalkingChanged`, lagt til i `pma-voice/server/module/radio.lua`).
- Overlayet på skjermen har ingen bokser: én tekstlinje per person og maks 5 linjer per kanal (`Shared.OverlayMaxRows`). Resten vises som «+N til». Med «Vis alle» står du selv også i lista; med «Kun de som snakker» vises bare de som snakker. Knappene vises bare når radioen er åpen. «Kun de som snakker» lagres per kanal. Under Innstillinger → «Flytt kanallistene» kan listene dras hvor som helst mens radioen er åpen. Plasseringen lagres per karakter som andel av skjermen og festes til nærmeste side, så den treffer likt på alle oppløsninger. «Tilbakestill» flytter dem tilbake til standardplassen.
- Den gamle medlemslista (`addToRadioChannel`/`radioListUpdate`) er fjernet.

Disse må startes på nytt samtidig: **pma-voice**, **shift_radio** og **shift_dutygps**. Test med minst to spillere: TX på én kanal og RX på en annen, bytte av TX mens den andre snakker, volum per kanal, øreplugg sammen med RX, og en begrenset kanal som RX når du går av vakt.

```powershell
lua 'resources/[voice]/shift_radio/tests/multichannel_test.lua'
```

### Kanaloppsett (20. oktober)

| Kanal | Navn | Tilgang |
|---|---|---|
| 1 | OP-SENTRAL | Politi |
| 2 | OP-HOVED | Politi |
| 3 | OP-2 | Politi |
| 4 | OP-3 | Politi |
| 5 | OP-BAPS | Politi og helse |
| 6 | OH-SENTRAL | Helse |
| 7 | OH-HOVED | Helse |
| 8 | OH-2 | Helse |
| 9 | OH-3 | Helse |

Kanalene `Shared.RadioNames` og `Shared.RestrictedChannels` står i `shared/shared.lua`. Tilgangen krever at man er på vakt, og den gjelder både for sending og lytting. Desimaler følger hele tallet: 2.50 har samme regler som 2, men vises uten navn. Kanal 10 (tidligere «TG 10 [SYKEHUS]») er ikke lenger begrenset.
