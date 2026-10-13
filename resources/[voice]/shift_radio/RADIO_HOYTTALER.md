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
